//! Public LAN listener. Android's content resolver stays behind a loopback-only adapter.
use axum::{
    body::Body,
    extract::{Request, State},
    http::{HeaderMap, Method, StatusCode},
    response::{IntoResponse, Response},
    Router,
};
use hyper_util::{
    client::legacy::{connect::HttpConnector, Client},
    rt::TokioExecutor,
};
use std::{
    io::Read,
    net::{Ipv4Addr, TcpListener},
    sync::{Arc, Mutex},
    time::{Duration, Instant},
};
use tokio::sync::oneshot;

const IDLE_TIMEOUT: Duration = Duration::from_secs(1800);
const MAX_UPLOAD_BYTES: u64 = 1024 * 1024 * 1024;
const MAX_TOTAL_ERRORS: u8 = 25;

static ACTIVE: Mutex<Option<oneshot::Sender<()>>> = Mutex::new(None);

struct Attempts {
    errors: u8,
    total_errors: u8,
    retry: Instant,
    locked_out: bool,
}

struct Session {
    hosts: [String; 2],
    pin: String,
    secret: String,
    active_token: Mutex<Option<(String, Instant)>>,
    adapter: u16,
    attempts: Mutex<Attempts>,
    client: Client<HttpConnector, Body>,
    write: bool,
}

fn ct_eq(a: &[u8], b: &[u8]) -> bool {
    if a.len() != b.len() {
        return false;
    }
    let mut diff = 0u8;
    for (x, y) in a.iter().zip(b.iter()) {
        diff |= x ^ y;
    }
    diff == 0
}

fn new_token() -> std::io::Result<String> {
    let mut rand = [0u8; 24];
    std::fs::File::open("/dev/urandom")?.read_exact(&mut rand)?;
    let key = rand.iter().map(|v| format!("{v:02x}")).collect::<String>();
    Ok(format!("gx={key}"))
}

fn header<'a>(h: &'a HeaderMap, k: &str) -> &'a str {
    h.get(k).and_then(|v| v.to_str().ok()).unwrap_or("")
}

async fn route(State(s): State<Arc<Session>>, req: Request) -> Response {
    let headers = req.headers();
    let host = header(headers, "host");
    let origin = header(headers, "origin");
    if !s.hosts.iter().any(|name| name.eq_ignore_ascii_case(host))
        || (!origin.is_empty() && origin != format!("http://{host}"))
    {
        return StatusCode::FORBIDDEN.into_response();
    }
    let path = req.uri().path();
    let post = req.method() == Method::POST && header(headers, "x-local") == "1";
    let get = req.method() == Method::GET || req.method() == Method::HEAD;

    if path == "/login" && post {
        let mut a = s.attempts.lock().unwrap();
        if a.locked_out {
            return (
                StatusCode::TOO_MANY_REQUESTS,
                "Sesi dikunci karena terlalu banyak percobaan salah. Mulai ulang Share Live di HP.",
            )
                .into_response();
        }
        if a.retry > Instant::now() {
            return (
                StatusCode::TOO_MANY_REQUESTS,
                "Terlalu banyak percobaan. Tunggu 60 detik.",
            )
                .into_response();
        }
        if !ct_eq(header(headers, "pin").as_bytes(), s.pin.as_bytes()) {
            a.errors += 1;
            a.total_errors = a.total_errors.saturating_add(1);
            if a.total_errors >= MAX_TOTAL_ERRORS {
                a.locked_out = true;
                return (
                    StatusCode::TOO_MANY_REQUESTS,
                    "Sesi dikunci karena terlalu banyak percobaan salah. Mulai ulang Share Live di HP.",
                )
                    .into_response();
            }
            if a.errors >= 5 {
                a.errors = 0;
                a.retry = Instant::now() + Duration::from_secs(60);
                return (
                    StatusCode::TOO_MANY_REQUESTS,
                    "Tunggu 60 detik sebelum mencoba lagi.",
                )
                    .into_response();
            }
            return StatusCode::UNAUTHORIZED.into_response();
        }
        a.errors = 0;
        drop(a);

        let Ok(token) = new_token() else {
            return StatusCode::INTERNAL_SERVER_ERROR.into_response();
        };
        *s.active_token.lock().unwrap() = Some((token.clone(), Instant::now()));
        return (
            [
                (
                    "set-cookie",
                    format!("{token}; Path=/; HttpOnly; SameSite=Strict; Max-Age=7200"),
                ),
                ("cache-control", "no-store".to_string()),
            ],
            "",
        )
            .into_response();
    }

    if path == "/logout" && post {
        // Immediately revoke server-side session token so stolen cookies cannot be reused.
        *s.active_token.lock().unwrap() = None;
        return (
            [
                (
                    "set-cookie",
                    "gx=; Path=/; HttpOnly; SameSite=Strict; Max-Age=0".to_string(),
                ),
                ("cache-control", "no-store".to_string()),
            ],
            "",
        )
            .into_response();
    }

    if !matches!(path, "/" | "/app.js") {
        let mut slot = s.active_token.lock().unwrap();
        let authorized = match slot.as_mut() {
            Some((tok, last_seen)) => {
                if last_seen.elapsed() >= IDLE_TIMEOUT {
                    *slot = None;
                    false
                } else {
                    let ok = header(headers, "cookie")
                        .split(';')
                        .any(|v| ct_eq(v.trim().as_bytes(), tok.as_bytes()));
                    if ok {
                        *last_seen = Instant::now();
                    }
                    ok
                }
            }
            None => false,
        };
        if !authorized {
            return StatusCode::UNAUTHORIZED.into_response();
        }
    }

    let read = matches!(
        path,
        "/" | "/app.js" | "/list" | "/thumb" | "/file" | "/zip"
    );
    let change = matches!(
        path,
        "/copy" | "/new" | "/upload" | "/delete" | "/move" | "/rename"
    );
    if !(get && read || post && s.write && change) {
        return StatusCode::FORBIDDEN.into_response();
    }

    if path == "/upload" {
        let Some(len_str) = headers.get("content-length").and_then(|v| v.to_str().ok()) else {
            return StatusCode::LENGTH_REQUIRED.into_response();
        };
        let Ok(len) = len_str.parse::<u64>() else {
            return StatusCode::BAD_REQUEST.into_response();
        };
        if len == 0 || len > MAX_UPLOAD_BYTES {
            return (
                StatusCode::PAYLOAD_TOO_LARGE,
                "Ukuran berkas melebihi batas 1 GB.",
            )
                .into_response();
        }
    }

    let mut target = axum::http::Request::builder()
        .method(req.method().clone())
        .uri(format!(
            "http://127.0.0.1:{}{}",
            s.adapter,
            req.uri().path_and_query().unwrap()
        ))
        .header("x-gapix", &s.secret)
        .header("connection", "close");
    if post {
        target = target.header("x-local", "1");
    }
    for key in ["range", "accept-encoding", "content-length"] {
        if let Some(value) = headers.get(key) {
            target = target.header(key, value)
        }
    }
    let Ok(request) = target.body(req.into_body()) else {
        return StatusCode::BAD_REQUEST.into_response();
    };
    match s.client.request(request).await {
        Ok(response) => response.map(Body::new),
        Err(_) => (StatusCode::BAD_GATEWAY, "Sesi berakhir. Hubungkan ulang.").into_response(),
    }
}

fn valid_host(n: &str) -> bool {
    !n.is_empty()
        && n.len() <= 32
        && !n.starts_with('-')
        && !n.ends_with('-')
        && n.bytes()
            .all(|b| b.is_ascii_lowercase() || b.is_ascii_digit() || b == b'-')
}

fn start(ip: Ipv4Addr, adapter: u16, pin: i32, secret: i64, write: bool) -> std::io::Result<u16> {
    let mut slot = ACTIVE.lock().unwrap();
    if let Some(stop) = slot.take() {
        let _ = stop.send(());
    }
    let preferred = std::env::var("GAPIX_PORT")
        .ok()
        .and_then(|v| v.parse::<u16>().ok())
        .filter(|p| *p >= 1024);
    let name = std::env::var("GAPIX_HOST")
        .ok()
        .filter(|n| valid_host(n))
        .unwrap_or_else(|| "gapix".to_string());
    let listener = match preferred {
        Some(p) => TcpListener::bind((ip, p)).ok(),
        None => None,
    }
    .map(Ok)
    .unwrap_or_else(|| {
        TcpListener::bind((ip, 80))
            .or_else(|_| TcpListener::bind((ip, 2026)))
            .or_else(|_| TcpListener::bind((ip, 0)))
    })?;
    listener.set_nonblocking(true)?;
    let port = listener.local_addr()?.port();
    let suffix = if port == 80 {
        String::new()
    } else {
        format!(":{port}")
    };
    let session = Session {
        hosts: [format!("{name}.local{suffix}"), format!("{ip}{suffix}")],
        pin: format!("{pin:04}"),
        secret: secret.to_string(),
        active_token: Mutex::new(None),
        adapter,
        write,
        attempts: Mutex::new(Attempts {
            errors: 0,
            total_errors: 0,
            retry: Instant::now(),
            locked_out: false,
        }),
        client: Client::builder(TokioExecutor::new()).build_http(),
    };
    let runtime = tokio::runtime::Builder::new_multi_thread()
        .worker_threads(2)
        .enable_all()
        .build()?;
    let (tx, rx) = oneshot::channel();
    *slot = Some(tx);
    std::thread::Builder::new().spawn(move || {
        runtime.block_on(async move {
            if let Ok(sock) = tokio::net::TcpListener::from_std(listener) {
                let app = Router::new().fallback(route).with_state(Arc::new(session));
                tokio::select! {_ = rx=>{},_ = async{let _=axum::serve(sock,app).await;}=>{}}
            }
        })
    })?;
    Ok(port)
}

#[no_mangle]
pub extern "system" fn Java_id_localgallery_lan_Share_startLan(
    _: usize,
    _: usize,
    ip: i32,
    port: i32,
    pin: i32,
    secret: i64,
    edit: i32,
) -> i32 {
    start(
        Ipv4Addr::from(ip as u32),
        port as u16,
        pin,
        secret,
        edit != 0,
    )
    .unwrap_or(0) as i32
}

#[no_mangle]
pub extern "system" fn Java_id_localgallery_lan_Share_stopLan(_: usize, _: usize) {
    if let Some(tx) = ACTIVE.lock().unwrap().take() {
        let _ = tx.send(());
    }
}
