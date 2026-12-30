package id.localgallery.lan;

import static android.provider.DocumentsContract.*;
import static java.nio.charset.StandardCharsets.UTF_8;

import android.content.*;
import android.graphics.*;
import android.net.Uri;
import android.webkit.MimeTypeMap;
import java.io.*;
import java.net.*;
import java.util.*;
import java.util.concurrent.*;
import java.util.zip.*;
import org.json.*;

class Server implements Runnable {
  private static final long MAX_UPLOAD_BYTES = 1024L * 1024L * 1024L;
  private static final int MAX_ZIP_ITEMS = 200;
  private static final long MAX_ZIP_BYTES = 2L * 1024L * 1024L * 1024L;

  Context ctx;
  ContentResolver cr;
  String host, pin;
  boolean edit;
  volatile Set<String> hidden = Collections.emptySet();
  volatile Set<String> favorites = Collections.emptySet();
  ServerSocket ss;
  Set<Socket> clients = ConcurrentHashMap.newKeySet();
  ExecutorService pool = Executors.newFixedThreadPool(8);
  volatile Map<String, Media> items = Collections.emptyMap();
  Set<String> albums = ConcurrentHashMap.newKeySet();
  android.util.LruCache<String, byte[]> thumbs =
      new android.util.LruCache<String, byte[]>(12 * 1024 * 1024) {
        protected int sizeOf(String k, byte[] val) {
          return val.length;
        }
      };

  Server(
      Context c,
      InetAddress ip,
      boolean w,
      String p,
      Set<String> locked,
      Set<String> favs)
      throws Exception {
    ctx = c;
    cr = c.getContentResolver();
    edit = w;
    pin = p;
    hidden = locked == null ? Collections.emptySet() : Collections.unmodifiableSet(new HashSet<>(locked));
    favorites = favs == null ? Collections.emptySet() : Collections.unmodifiableSet(new HashSet<>(favs));
    ss = new ServerSocket(0, 16, ip);
    host = ip.getHostAddress() + ":" + ss.getLocalPort();
  }

  void updateMeta(Set<String> locked, Set<String> favs) {
    hidden = locked == null ? Collections.emptySet() : Collections.unmodifiableSet(new HashSet<>(locked));
    favorites = favs == null ? Collections.emptySet() : Collections.unmodifiableSet(new HashSet<>(favs));
  }

  public void run() {
    while (!ss.isClosed())
      try {
        Socket s = ss.accept();
        clients.add(s);
        if (clients.size() > 28 || ss.isClosed()) {
          clients.remove(s);
          s.close();
          continue;
        }
        pool.execute(
            () -> {
              try (Socket sock = s) {
                sock.setSoTimeout(20000);
                new Request(sock).handle();
              } catch (Exception ignored) {
              } finally {
                clients.remove(s);
              }
            });
      } catch (Exception e) {
        break;
      }
  }

  void close() {
    try {
      ss.close();
    } catch (Exception ignored) {
    }
    for (Socket s : clients)
      try {
        s.close();
      } catch (Exception ignored) {
      }
    pool.shutdownNow();
  }

  synchronized String catalogue() throws Exception {
    Map<String, Media> current = new HashMap<>();
    JSONArray arr = new JSONArray();
    Set<String> lockedSnap = hidden;
    Set<String> favSnap = favorites;
    for (Media a : Media.read(ctx)) {
      if (lockedSnap.contains(a.id)) continue;
      current.put(a.id, a);
      albums.add(a.album);
      arr.put(
          new JSONArray()
              .put(a.id)
              .put(a.name)
              .put(a.type)
              .put(a.size)
              .put(a.date)
              .put(a.album)
              .put(a.duration));
    }
    JSONArray favArr = new JSONArray();
    for (String fid : favSnap) {
      if (!lockedSnap.contains(fid) && current.containsKey(fid)) {
        favArr.put(fid);
      }
    }
    items = current;
    return new JSONObject()
        .put("edit", edit)
        .put("trash", android.os.Build.VERSION.SDK_INT >= 30)
        .put("rows", arr)
        .put("albums", new JSONArray(albums))
        .put("favorites", favArr)
        .toString();
  }

  static void copy(InputStream in, OutputStream out, long count) throws Exception {
    byte[] b = new byte[65536];
    while (count > 0) {
      int n = in.read(b, 0, (int) Math.min(count, b.length));
      if (n < 0) {
        throw new EOFException();
      }
      out.write(b, 0, n);
      count -= n;
    }
  }

  void checkName(String n) throws Exception {
    if (n == null
        || n.trim().isEmpty()
        || n.startsWith(".")
        || n.contains("/")
        || n.contains("\\")
        || n.matches("(?s).*\\p{Cntrl}.*")) throw new IOException();
  }

  void insert(String name, String mime, String path, InputStream data, long len) throws Exception {
    checkName(name);
    if (mime == null
        || mime.contains("svg")
        || !(mime.startsWith("video/") || mime.startsWith("image/"))
        || len <= 0
        || len > MAX_UPLOAD_BYTES) throw new IOException();
    boolean video = mime.startsWith("video/");
    Uri table =
        video
            ? android.provider.MediaStore.Video.Media.EXTERNAL_CONTENT_URI
            : android.provider.MediaStore.Images.Media.EXTERNAL_CONTENT_URI;
    ContentValues v = new ContentValues();
    v.put("_display_name", name);
    v.put("mime_type", mime);
    v.put("relative_path", path);
    v.put("is_pending", 1);
    Uri out = Objects.requireNonNull(cr.insert(table, v));
    try {
      try (OutputStream f = cr.openOutputStream(out, "w")) {
        copy(data, f, len);
      }
      v.clear();
      v.put("is_pending", 0);
      if (cr.update(out, v, null, null) != 1) throw new IOException();
    } catch (Exception e) {
      cr.delete(out, null, null);
      throw e;
    }
  }

  synchronized void change(String op, Uri path, InputStream body, long len) throws Exception {
    if (!edit || ss.isClosed()) throw new IOException();
    String name = path.getQueryParameter("name"), dest = path.getQueryParameter("dest");
    if (op.equals("new")) {
      checkName(name);
      albums.add("Pictures/" + name + "/");
      return;
    }
    if (dest == null || dest.isEmpty()) dest = "Pictures/Gapix/";
    if (!(dest.equals("Pictures/Gapix/") || albums.contains(dest))
        || dest.contains("..")
        || dest.startsWith("/")) throw new IOException();
    if (op.equals("upload")) {
      checkName(name);
      int dot = name.lastIndexOf('.');
      if (dot <= 0 || dot == name.length() - 1) throw new IOException("image_only");
      String ext = name.substring(dot + 1).toLowerCase(Locale.ROOT);
      String mime = MimeTypeMap.getSingleton().getMimeTypeFromExtension(ext);
      if (mime == null || !mime.startsWith("image/") || mime.contains("svg")) {
        throw new IOException("image_only");
      }
      insert(name, mime, dest, body, len);
      return;
    }
    ArrayList<Media> selected = new ArrayList<>();
    ArrayList<Uri> uris = new ArrayList<>();
    for (String k : path.getQueryParameter("keys").split(",")) {
      Media a = Objects.requireNonNull(items.get(k));
      selected.add(a);
      uris.add(a.uri);
    }
    if (selected.size() > 400) throw new IOException();
    if (op.equals("copy")) {
      for (Media a : selected)
        try (InputStream f = cr.openInputStream(a.uri)) {
          insert(a.name, a.type, dest, f, a.size);
        }
      return;
    }
    if (op.equals("rename")) {
      checkName(name);
      if (selected.size() != 1) throw new IOException();
    } else if (!op.equals("move") && !op.equals("delete")) throw new IOException();
    if (android.os.Build.VERSION.SDK_INT >= 30) {
      boolean trash = op.equals("delete");
      if (!Main.approve(
          trash
              ? android.provider.MediaStore.createTrashRequest(cr, uris, true)
              : android.provider.MediaStore.createWriteRequest(cr, uris)))
        throw new IOException("approval");
      if (trash) return;
    }
    for (Media a : selected) {
      ContentValues v = new ContentValues();
      if (op.equals("move")) v.put("relative_path", dest);
      else if (op.equals("rename")) v.put("_display_name", name);
      for (int j = 0; j < 2; j++) {
        if (ss.isClosed()) throw new IOException();
        try {
          int count =
              op.equals("delete") ? cr.delete(a.uri, null, null) : cr.update(a.uri, v, null, null);
          if (count != 1) throw new IOException();
          break;
        } catch (android.app.RecoverableSecurityException ex) {
          if (j > 0 || !Main.approve(ex.getUserAction().getActionIntent()))
            throw new IOException("approval");
        }
      }
    }
  }

  class Request {
    InputStream in;
    OutputStream out;
    boolean sent;
    int limit = 32768;

    Request(Socket s) throws Exception {
      in = new BufferedInputStream(s.getInputStream());
      out = s.getOutputStream();
    }

    String line() throws Exception {
      StringBuilder b = new StringBuilder();
      while (--limit > 0) {
        int x = in.read();
        if (x < 0) throw new EOFException();
        if (x == 10) return b.toString();
        if (x != 13) b.append((char) x);
      }
      throw new IOException();
    }

    void header(int code, String type, long size, String extra) throws Exception {
      sent = true;
      out.write(
          ("HTTP/1.1 "
                  + code
                  + " "
                  + (code == 200 ? "OK" : code == 206 ? "Partial Content" : "Error")
                  + "\r\n"
                  + "Connection: close\r\n"
                  + "Cache-Control: no-store\r\n"
                  + "X-Content-Type-Options: nosniff\r\n"
                  + "Content-Security-Policy: default-src 'self'; img-src 'self' data:; style-src 'self' 'unsafe-inline';"
                  + " frame-ancestors 'none'; object-src 'none'; base-uri 'none'\r\n"
                  + "Content-Type: "
                  + type
                  + "\r\n"
                  + (size >= 0 ? "Content-Length: " + size + "\r\n" : "")
                  + extra
                  + "\r\n")
              .getBytes(UTF_8));
    }

    void reply(int code, String s) throws Exception {
      byte[] b = s.getBytes(UTF_8);
      header(code, "text/plain; charset=utf-8", b.length, "");
      out.write(b);
    }

    void handle() throws Exception {
      try {
        process();
      } catch (Exception e) {
        if (!sent)
          reply(
              400,
              "approval".equals(e.getMessage())
                  ? "Persetujuan di HP ditolak atau kedaluwarsa."
                  : "image_only".equals(e.getMessage())
                  ? "Hanya file gambar yang dapat diunggah."
                  : "Operasi gagal. Periksa izin, format, dan album tujuan.");
      }
    }

    void process() throws Exception {
      String[] r = line().split(" ");
      Map<String, String> h = new TreeMap<>(String.CASE_INSENSITIVE_ORDER);
      String l;
      while (!(l = line()).isEmpty()) {
        int j = l.indexOf(':');
        h.put(l.substring(0, j), l.substring(j + 1).trim());
      }
      String reqSecret = h.get("X-Gapix");
      if (reqSecret == null
          || !java.security.MessageDigest.isEqual(
              pin.getBytes(UTF_8), reqSecret.getBytes(UTF_8))
          || !host.equals(h.get("Host"))
          || h.containsKey("Origin") && !h.get("Origin").equals("http://" + host)) {
        reply(403, "Ditolak");
        return;
      }
      Uri path = Uri.parse(r[1]);
      String op = path.getPath().substring(1);
      boolean post = r[0].equals("POST") && "1".equals(h.get("X-Local"));
      if (op.equals("") || op.equals("app.js")) {
        try (InputStream f = ctx.getAssets().open(op.isEmpty() ? "index.html" : "app.js")) {
          header(
              200,
              op.isEmpty() ? "text/html; charset=utf-8" : "application/javascript; charset=utf-8",
              f.available(),
              "");
          byte[] data = new byte[f.available()];
          new DataInputStream(f).readFully(data);
          out.write(data);
        }
        return;
      }
      if (op.equals("list")) {
        String json = catalogue();
        if (h.getOrDefault("Accept-Encoding", "").contains("gzip")) {
          header(200, "application/json; charset=utf-8", -1, "Content-Encoding: gzip\r\n");
          GZIPOutputStream zip = new GZIPOutputStream(new BufferedOutputStream(out));
          zip.write(json.getBytes(UTF_8));
          zip.finish();
          zip.flush();
        } else reply(200, json);
        return;
      }
      if (post && edit) {
        change(op, path, in, Long.parseLong(h.getOrDefault("Content-Length", "0")));
        reply(200, "OK");
        return;
      }
      if (op.equals("zip")) {
        ArrayList<Media> files = new ArrayList<>();
        String keysParam = path.getQueryParameter("keys");
        if (keysParam == null || keysParam.isEmpty()) {
          reply(400, "Daftar file kosong.");
          return;
        }
        String[] keys = keysParam.split(",");
        if (keys.length > MAX_ZIP_ITEMS) {
          reply(400, "Maksimal " + MAX_ZIP_ITEMS + " file per ZIP.");
          return;
        }
        long totalBytes = 0;
        for (String k : keys) {
          Media m = items.get(k);
          if (m == null) continue;
          totalBytes += m.size;
          if (totalBytes > MAX_ZIP_BYTES) {
            reply(400, "Ukuran total ZIP melebihi batas 2 GB.");
            return;
          }
          files.add(m);
        }
        if (files.isEmpty()) {
          reply(400, "Tidak ada file yang ditemukan.");
          return;
        }
        header(
            200, "application/zip", -1, "Content-Disposition: attachment; filename=Gapix.zip\r\n");
        ZipOutputStream z = new ZipOutputStream(new BufferedOutputStream(out));
        z.setLevel(0);
        int index = 0;
        for (Media it : files) {
          try (InputStream f = cr.openInputStream(it.uri)) {
            z.putNextEntry(
                new ZipEntry((++index) + "_" + it.name.replace('/', '_').replace((char) 92, '_')));
            copy(f, z, it.size);
            z.closeEntry();
          }
        }
        z.finish();
        z.flush();
        return;
      }
      Media a = items.get(path.getQueryParameter("id"));
      Uri u = a.uri;
      if (op.equals("thumb")) {
        String key = a.id + "-" + a.size + "-" + a.date;
        byte[] data = thumbs.get(key);
        if (data == null) {
          Bitmap b = Media.thumb(cr, u, 440);
          ByteArrayOutputStream buf = new ByteArrayOutputStream();
          b.compress(Bitmap.CompressFormat.JPEG, 82, buf);
          data = buf.toByteArray();
          thumbs.put(key, data);
        }
        header(200, "image/jpeg", data.length, "");
        out.write(data);
        return;
      }
      if (op.equals("file")) {
        long start = 0, end = a.size - 1;
        String range = h.get("Range");
        String extra = "Accept-Ranges: bytes\r\n";
        if (range != null) {
          String[] parts = range.substring(6).split("-", -1);
          start =
              parts[0].isEmpty()
                  ? Math.max(0, a.size - Long.parseLong(parts[1]))
                  : Long.parseLong(parts[0]);
          if (!parts[0].isEmpty() && !parts[1].isEmpty())
            end = Math.min(end, Long.parseLong(parts[1]));
          if (start < 0 || end < start) {
            header(416, "text/plain", 0, "Content-Range: bytes */" + a.size + "\r\n");
            return;
          }
          extra += "Content-Range: bytes " + start + "-" + end + "/" + a.size + "\r\n";
        }
        if (path.getQueryParameter("save") != null || a.type.contains("svg"))
          extra +=
              "Content-Disposition: attachment; filename*=UTF-8''" + Uri.encode(a.name) + "\r\n";
        try (InputStream f = cr.openInputStream(u)) {
          long left = start;
          while (left > 0) {
            long n = f.skip(left);
            if (n <= 0) throw new IOException();
            left -= n;
          }
          header(range == null ? 200 : 206, a.type, end - start + 1, extra);
          if (!r[0].equals("HEAD")) copy(f, out, end - start + 1);
        }
        return;
      }

      reply(403, "Akses ditolak");
    }
  }
}
