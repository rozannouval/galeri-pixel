import fox from "../assets/fox.png";
import React, {
  useState as state,
  useMemo as memo,
  useEffect as effect,
  useRef as ref,
} from "react";
import { createRoot } from "react-dom/client";
import {
  Images,
  Album,
  Film,
  Image as Photo,
  Search,
  Check,
  CheckCircle2,
  Circle,
  Download,
  Upload,
  FolderPlus,
  ArrowLeft,
  ChevronLeft,
  ChevronRight,
  ChevronDown,
  ZoomIn,
  X,
  Wifi,
  Palette,
  RefreshCw,
  Sun,
  Moon,
  Trash2,
  Copy,
  FolderInput,
  Pencil,
  Play,
  SlidersHorizontal,
  LockKeyhole,
  LogOut,
  Info,
  CheckCheck,
  LayoutGrid,
  ArrowUpDown,
  ImageOff,
  Plus,
  Heart,
} from "lucide-react";
const FAV_FOLDER = "__favorit__";
import css from "./design.css";
let style = document.createElement("style");
style.textContent = css;
document.head.append(style);
const fmt = new Intl.DateTimeFormat("id-ID", {
  weekday: "long",
  day: "numeric",
  month: "long",
  year: "numeric",
});
const size = (n) =>
  n >= 1073741824
    ? (n / 1073741824).toFixed(1) + " GB"
    : n >= 1048576
      ? (n / 1048576).toFixed(1) + " MB"
      : Math.ceil(n / 1024) + " KB";
const time = (n) => Math.floor(n / 60) + ":" + String(n % 60).padStart(2, "0");
const base = (p) => p.split("/").filter(Boolean).at(-1) || p;
const url = (op, params) => "/" + op + "?" + new URLSearchParams(params);
const Icon = ({ icon: I, text, onClick, cls = "", children, disabled }) => (
  <button
    className={cls}
    title={text}
    aria-label={text}
    onClick={onClick}
    disabled={disabled}
  >
    <I size={21} strokeWidth={1.85} />
    {children}
  </button>
);
function flower(n = 10, depth = 0.07) {
  return Array.from({ length: 120 }, (_, i) => {
    const a = (i * Math.PI) / 60;
    const r = 29 * (0.89 + depth * Math.cos(n * a));
    return [32 + r * Math.cos(a), 32 + r * Math.sin(a)].join(",");
  }).join(" ");
}
function Brand() {
  return (
    <div className="brand">
      <img src={fox} width="48" height="48" alt="" />
      Gapix
    </div>
  );
}
function Dropdown({
  icon: I,
  value,
  options,
  onChange,
  label,
  cls = "",
  align = "left",
  name = "",
}) {
  const [openMenu, setOpenMenu] = state(false);
  const boxRef = ref();
  const current = options.find((o) => String(o.value) === String(value)) || options[0];
  effect(() => {
    if (!openMenu) return;
    const onDown = (e) => {
      if (boxRef.current && !boxRef.current.contains(e.target)) setOpenMenu(false);
    };
    const onKey = (e) => {
      if (e.key === "Escape") {
        e.stopPropagation();
        setOpenMenu(false);
      }
    };
    document.addEventListener("pointerdown", onDown);
    document.addEventListener("keydown", onKey, true);
    return () => {
      document.removeEventListener("pointerdown", onDown);
      document.removeEventListener("keydown", onKey, true);
    };
  }, [openMenu]);
  return (
    <div className={"dropdown " + cls + (openMenu ? " open" : "")} ref={boxRef}>
      {name && <input type="hidden" name={name} value={value} />}
      <button
        type="button"
        className="dd-trigger"
        aria-label={label}
        title={label}
        aria-haspopup="listbox"
        aria-expanded={openMenu}
        onClick={() => setOpenMenu((v) => !v)}
      >
        {I && <I size={18} strokeWidth={1.85} />}
        <span className="dd-label">{current?.label ?? ""}</span>
        <ChevronDown size={16} strokeWidth={2} className="dd-chev" />
      </button>
      {openMenu && (
        <div
          className={"menu-pop" + (align === "right" ? " right" : "")}
          role="listbox"
          aria-label={label}
        >
          {options.map((o) => {
            const active = String(o.value) === String(value);
            return (
              <button
                type="button"
                role="option"
                aria-selected={active}
                key={String(o.value)}
                className={"menu-item" + (active ? " active" : "")}
                onClick={() => {
                  onChange(o.value);
                  setOpenMenu(false);
                }}
              >
                <span>{o.label}</span>
                {active && <Check size={16} strokeWidth={2.3} />}
              </button>
            );
          })}
        </div>
      )}
    </div>
  );
}
function Thumb({ a }) {
  const [fail, set] = state(false);
  return fail ? (
    <ImageOff />
  ) : (
    <img
      draggable="false"
      loading="lazy"
      decoding="async"
      src={url("thumb", { id: a[0] })}
      onError={() => set(true)}
      alt={a[1]}
    />
  );
}
// Private browsing can disable storage, but the LAN session still works.
function preference(key, fallback) {
  try { return localStorage.getItem(key) || fallback; }
  catch { return fallback; }
}
function App() {
  const [data, set] = state(null),
    [error, err] = state(""),
    [q, query] = state(""),
    [tab, go] = state("Galeri"),
    [folder, open] = state(""),
    [sort, order] = state(0),
    [tile, zoom] = state(174),
    [picked, select] = state(new Set()),
    [idx, view] = state(-1),
    [big, enlarge] = state(false),
    [dark, theme] = state(() => preference("gapix.mode", "dark") !== "light"),
    [look, changeLook] = state(() => preference("gapix.style", "glass")),
    [notice, toast] = state(""),
    [dialog, modal] = state(""),
    [busy, progress] = state(""),
    [info, details] = state(false),
    [loading, spin] = state(true),
    [w, width] = state(1),
    [y, scroll] = state(0),
    [height, high] = state(800),
    [dest, setDest] = state("Pictures/Gapix/"),
    [dialogTarget, setDialogTarget] = state(null);
  const last = ref(-1),
    timer = ref(),
    files = ref(),
    wrap = ref(),
    generation = ref(0);
  effect(() => {
    try {
      localStorage.setItem("gapix.mode", dark ? "dark" : "light");
      localStorage.setItem("gapix.style", look);
    } catch { /* Preferences only last for this tab. */ }
  }, [dark, look]);
  const rows = data?.rows || [],
    edit = data?.edit;
  const show = (t) => {
    clearTimeout(timer.current);
    toast(t);
    timer.current = setTimeout(() => toast(""), 4900);
  };
  async function api(op, params = {}, body, headers = {}) {
    let r = await fetch(
      url(op, params),
      op === "list"
        ? {}
        : { method: "POST", headers: { "X-Local": "1", ...headers }, body },
    ).catch(() => {
      throw Error(
        "Sesi terputus. Periksa alamat Wi-Fi dan buka kembali dari HP.",
      );
    });
    if (r.status === 401) {
      set(null);
      view(-1);
      modal("");
      throw Error(
        op === "login" ? "PIN keliru. Periksa kembali PIN di HP." : "",
      );
    }
    if (!r.ok) throw Error(await r.text());
    if (op === "list") return r.json();
  }
  async function logout() {
    try {
      await api("logout");
    } catch {
      /* Even if network closed, reset local session state cleanly. */
    }
    set(null);
    select(new Set());
    view(-1);
    modal("");
    open("");
    go("Galeri");
    query("");
    spin(false);
    err("");
    show("Keluar dari sesi Share Live.");
  }
  async function refresh() {
    let n = ++generation.current;
    spin(true);
    try {
      let d = await api("list");
      if (n === generation.current) {
        set(d);
        select(new Set());
        err("");
      }
    } catch (e) {
      err(e.message);
      if (e.message) show(e.message);
    } finally {
      spin(false);
    }
  }
  effect(() => {
    refresh();
  }, []);
  effect(() => {
    if (!data) return;
    let el = wrap.current;
    const resize = () => {
      width(el.clientWidth);
      high(el.clientHeight);
    };
    let observer = new ResizeObserver(resize);
    observer.observe(el);
    resize();
    return () => observer.disconnect();
  }, [!!data]);
  const favSet = memo(() => new Set(data?.favorites || []), [data]);
  const favItems = memo(
    () => rows.filter((a) => favSet.has(a[0])),
    [rows, favSet],
  );
  const albums = memo(() => {
    let map = new Map((data?.albums || []).map((f) => [f, []]));
    for (let a of rows) {
      if (!map.has(a[5])) map.set(a[5], []);
      map.get(a[5]).push(a);
    }
    return [...map].sort((a, b) => b[1].length - a[1].length);
  }, [data]);
  const isAlbum = tab === "Album" && !folder;
  const media = memo(() => {
    const match = (s) => s.toLowerCase().includes(q.toLowerCase().trim());
    if (isAlbum) {
      const list = [[FAV_FOLDER, favItems], ...albums];
      return list.filter(([f]) =>
        match(f === FAV_FOLDER ? "Favorit" : f),
      );
    }
    const source = folder === FAV_FOLDER ? favItems : rows;
    const all = source.filter(
      (a) =>
        (!folder || folder === FAV_FOLDER || a[5] === folder) &&
        (tab !== "Video" || a[2].startsWith("video/")) &&
        (tab !== "Foto" || a[2].startsWith("image/")) &&
        (match(a[1]) || match(a[5])),
    );
    if (sort === 1) all.reverse();
    if (sort === 2) all.sort((a, b) => b[3] - a[3]);
    if (sort === 3) all.sort((a, b) => a[1].localeCompare(b[1]));
    return all;
  }, [data, folder, q, tab, sort, favItems, albums]);
  const move = (i) => {
    enlarge(false);
    details(false);
    view(i < 0 ? -1 : i % Math.max(1, media.length));
  };
  const reset = () => {
    select(new Set());
    last.current = -1;
    wrap.current?.scrollTo(0, 0);
    scroll(0);
  };
  function navigate(t, f = "") {
    go(t);
    open(f);
    query("");
    reset();
  }
  const allPicked = !!media.length && picked.size === media.length;
  const toggleAll = () => {
    last.current = -1;
    select(allPicked ? new Set() : new Set(media.map((a) => a[0])));
  };
  const toggleGroup = (ids) => {
    let next = new Set(picked),
      clear = ids.every((id) => next.has(id));
    for (const id of ids)
      if (clear) next.delete(id);
      else next.add(id);
    select(next);
  };
  const pick = (i, e) => {
    e.stopPropagation();
    let s = new Set(picked);
    if (e.shiftKey && last.current >= 0) {
      for (
        let n = Math.min(i, last.current);
        n <= Math.max(i, last.current);
        n++
      )
        if (media[n]) s.add(media[n][0]);
    } else {
      const id = media[i][0];
      if (s.has(id)) s.delete(id);
      else s.add(id);
    }
    last.current = i;
    select(s);
  };
  function download(keys) {
    if (keys.length > 200) return show("Gunakan maksimal 200 file per ZIP.");
    const a = document.createElement("a");
    a.href =
      keys.length === 1
        ? url("file", { id: keys[0], save: 1 })
        : url("zip", { keys: keys.join(",") });
    a.download = "";
    a.click();
  }
  function openModal(kind, targetIds = null) {
    setDialogTarget(targetIds);
    if (kind === "copy" || kind === "move") {
      setDest(destOptions[0]?.value || "Pictures/Gapix/");
    }
    modal(kind);
  }
  async function run(op, params = {}, uploads = []) {
    if (busy) return;
    const keys = dialogTarget ?? [...picked];
    const deletingViewer =
      op === "delete" && idx >= 0 && viewer && keys.includes(viewer[0]);
    const prevLen = media.length;
    const prevIdx = idx;
    modal("");
    setDialogTarget(null);
    let success = 0;
    try {
      if (uploads.length) {
        for (let f of uploads) {
          progress(
            "Mengunggah " +
              (success + 1) +
              " dari " +
              uploads.length +
              " · " +
              f.name,
          );
          await api("upload", { name: f.name, dest: folder }, f);
          success++;
        }
      } else {
        if (keys.length > 400) throw Error("Pilih maksimal 400 file.");
        progress(
          ["move", "rename", "delete"].includes(op)
            ? "Buka Gapix di HP untuk menyetujui jika diminta…"
            : "Memproses…",
        );
        await api(op, { keys: keys.join(","), ...params });
      }
      show(
        op === "new"
          ? "Album siap. Tambahkan media agar tersimpan di HP."
          : "Selesai",
      );
      if (deletingViewer) {
        if (prevLen <= 1) move(-1);
        else move(Math.min(prevIdx, prevLen - 2));
      }
    } catch (e) {
      show((success ? success + " berhasil. " : "") + e.message);
    } finally {
      progress("");
      await refresh();
    }
  }
  function isAllowedImageFile(file) {
    const extOk = /\.(jpe?g|png|webp|gif|heic|heif|avif|bmp|dng)$/i.test(
      file.name || "",
    );
    const type = (file.type || "").toLowerCase();
    const typeOk = !type || (type.startsWith("image/") && !type.includes("svg"));
    return extOk && typeOk;
  }
  function upload(list) {
    if (!edit || !list.length) return;
    const all = [...list];
    const images = all.filter(isAllowedImageFile);
    const skipped = all.length - images.length;
    if (!images.length) {
      show("Hanya file gambar yang dapat diunggah (bukan PDF atau dokumen lain).");
      return;
    }
    if (skipped > 0) {
      show(skipped + " file non-gambar dilewati. Hanya gambar yang diunggah.");
    }
    if (
      confirm(
        "Unggah " +
          images.length +
          " gambar ke " +
          (folder || "Pictures/Gapix/") +
          "?",
      )
    )
      run("upload", {}, images);
  }
  effect(() => {
    function key(e) {
      if (!data || busy) return;
      if (
        !dialog &&
        idx < 0 &&
        !isAlbum &&
        (e.ctrlKey || e.metaKey) &&
        e.key.toLowerCase() === "a" &&
        !["INPUT", "SELECT", "TEXTAREA"].includes(e.target.tagName)
      ) {
        e.preventDefault();
        toggleAll();
        return;
      }
      if (e.key === "Escape") {
        if (dialog) modal("");
        else if (idx >= 0) move(-1);
        else select(new Set());
      }
      if (idx >= 0 && e.target.tagName !== "VIDEO") {
        if (e.key === "ArrowLeft")
          move((idx + media.length - 1) % media.length);
        if (e.key === "ArrowRight") move(idx + 1);
      }
    }
    window.addEventListener("keydown", key);
    return () => window.removeEventListener("keydown", key);
  });
  const gap = isAlbum ? 16 : 4,
    cols = Math.max(
      1,
      Math.floor(
        (w + gap) /
          (isAlbum
            ? w < 560
              ? 145
              : 215
            : Math.min(tile, w < 560 ? 107 : tile)),
      ),
    ),
    side = (w - (cols - 1) * gap) / cols;
  const layout = memo(() => {
    if (w <= 1) return { lines: [], total: 0 };
    let lines = [],
      top = 0,
      day = "",
      row = [],
      group = null;
    for (let i = 0; i < media.length; i++) {
      let a = media[i],
        d =
          isAlbum || sort > 1
            ? ""
            : a[4]
              ? new Date(a[4]).toDateString()
              : "Tanpa tanggal";
      if (d !== day) {
        day = d;
        row = [];
        group = { top, label: a[4] ? fmt.format(a[4]) : d, ids: [] };
        lines.push(group);
        top += 52;
      }
      if (!row.length || row.length === cols) {
        row = [];
        lines.push({ top, row });
        top += side + gap + (isAlbum ? 60 : 0);
      }
      row.push(i);
      if (group) group.ids.push(a[0]);
    }
    return { lines, total: top };
  }, [media, side, sort, cols, w]);
  const viewer = media[idx];
  const maxY = Math.max(0, layout.total + 98 - height);
  const [sliding, slide] = state(false);
  const dateAt = () => {
    const line = layout.lines.find((l) => l.row && l.top + side > y);
    const a = media[line?.row[0] ?? media.length - 1];
    return a?.[4]
      ? new Date(a[4]).toLocaleDateString("id-ID", {
          month: "long",
          year: "numeric",
        })
      : "";
  };
  effect(() => {
    let el = wrap.current;
    if (!el) return;
    const wheel = (e) => {
      if (e.ctrlKey) {
        e.preventDefault();
        zoom((t) => Math.min(310, Math.max(122, t - Math.sign(e.deltaY) * 16)));
      }
    };
    el.addEventListener("wheel", wheel, { passive: false });
    return () => el.removeEventListener("wheel", wheel);
  }, [!!data]);

  const tabs = [
    ["Galeri", Images],
    ["Foto", Photo],
    ["Video", Film],
    ["Album", Album],
  ];
  const tabIndex = Math.max(0, tabs.findIndex(([t]) => t === tab));
  const lookOptions = [
    { value: "expressive", label: "Expressive" },
    { value: "glass", label: "Liquid Glass" },
    { value: "forest", label: "Hutan" },
  ];
  const sortOptions = [
    { value: 0, label: "Terbaru" },
    { value: 1, label: "Terlama" },
    { value: 2, label: "Terbesar" },
    { value: 3, label: "Nama" },
  ];
  const destOptions = memo(
    () =>
      [...new Set(["Pictures/Gapix/", ...albums.map((a) => a[0])])]
        .filter((f) => f !== FAV_FOLDER)
        .map((f) => ({
          value: f,
          label: f,
        })),
    [albums],
  );
  return (
    <div
      className={"app " + look + (dark ? " dark" : "")}
      onDragOver={(e) => e.preventDefault()}
      onDrop={(e) => {
        e.preventDefault();
        upload(e.dataTransfer.files);
      }}
    >
      {!data ? (
        <div className="login">
          <form
            onSubmit={async (e) => {
              e.preventDefault();
              let pin = e.target.pin.value;
              if (loading) return;
              spin(true);
              err("");
              try {
                await api("login", {}, null, { Pin: pin });
                await refresh();
              } catch (ex) {
                err(ex.message);
                spin(false);
                e.target.pin.select();
              }
            }}
          >
            <Brand />
            <h1>Hubungkan galeri</h1>
            <p>Masukkan PIN 4 digit yang tertera di Share Live pada HP Anda.</p>
            <input
              autoFocus
              required
              name="pin"
              placeholder="0000"
              onInput={(e) => {
                e.target.value = e.target.value.replace(/[^0-9]/g, "");
                if (e.target.value.length === 4 && !loading)
                  e.target.form.requestSubmit();
              }}
              autoComplete="off"
              inputMode="numeric"
              pattern="[0-9]{4}"
              maxLength={4}
              aria-label="PIN"
            />
            <button className="primary" disabled={loading}>
              {loading ? "Menghubungkan…" : "Buka galeri"}
            </button>
            <p className="error">{error}</p>
            <small>Gunakan Wi-Fi pribadi. HTTP tidak terenkripsi.</small>
          </form>
        </div>
      ) : (
        <>
          <header>
            <Brand />
            <label className="search">
              <Search />
              <input
                type="text"
                value={q}
                onChange={(e) => {
                  query(e.target.value);
                  reset();
                }}
                placeholder={
                  isAlbum ? "Cari album" : "Telusuri foto, video, dan album"
                }
              />
              {q && (
                <Icon
                  icon={X}
                  text="Kosongkan"
                  onClick={() => {
                    query("");
                    reset();
                  }}
                />
              )}
            </label>
            <div className="tools">
              <Icon
                icon={RefreshCw}
                text="Muat ulang"
                cls={loading ? "spin" : ""}
                onClick={() => refresh()}
              />
              <Dropdown
                cls="look"
                icon={Palette}
                label="Gaya tampilan"
                align="right"
                value={look}
                options={lookOptions}
                onChange={(v) => changeLook(v)}
              />
              <Icon
                icon={dark ? Sun : Moon}
                text="Ubah tema"
                onClick={() => theme(!dark)}
              />
              <Icon
                icon={LogOut}
                text="Keluar"
                cls="logout-head"
                onClick={logout}
              />
              {edit && (
                <Icon
                  icon={Upload}
                  text="Unggah"
                  cls="primary"
                  onClick={() => files.current.click()}
                >
                  <span>Unggah</span>
                </Icon>
              )}
            </div>
          </header>
          <aside>
            <nav
              role="navigation"
              aria-label="Menu utama"
              style={{ "--tab-index": tabIndex }}
            >
              <span className="nav-pill" aria-hidden="true" />
              {tabs.map(([t, I]) => (
                <Icon
                  key={t}
                  icon={I}
                  text={t}
                  cls={tab === t ? "active" : ""}
                  onClick={() => navigate(t)}
                >
                  <span>{t === "Album" ? "Folder" : t}</span>
                </Icon>
              ))}
            </nav>
            <div className="short">
              <div className="cap">
                Folder di HP{" "}
                {edit && (
                  <Icon
                    icon={Plus}
                    text="Buat album"
                    onClick={() => openModal("new")}
                  />
                )}
              </div>
              <div className="short-list">
                <button
                  title="Favorit"
                  onClick={() => navigate("Album", FAV_FOLDER)}
                  className={folder === FAV_FOLDER ? "selected" : ""}
                >
                  <span className="fav-thumb" aria-hidden="true">
                    <Heart size={16} fill="currentColor" />
                  </span>
                  <span>Favorit</span>
                  <small>{favItems.length}</small>
                </button>
                {albums.map(([f, arr]) => (
                  <button
                    title={f}
                    key={f}
                    onClick={() => navigate("Album", f)}
                    className={folder === f ? "selected" : ""}
                  >
                    {arr[0] ? <Thumb a={arr[0]} /> : <Album />}
                    <span>{base(f)}</span>
                    <small>{arr.length}</small>
                  </button>
                ))}
              </div>
            </div>
            <div className="status">
              <div className="status-row">
                <div>
                  <Wifi size={18} /> Share Live
                </div>
                <small>{edit ? "Mode kelola" : "Hanya lihat & unduh"}</small>
              </div>
              <button
                type="button"
                className="logout-btn"
                onClick={logout}
                title="Keluar dan kembali ke halaman PIN"
              >
                <LogOut size={16} strokeWidth={2} />
                <span>Keluar</span>
              </button>
            </div>
          </aside>
          <main>
            <div className="head">
              <div className="heading">
                {folder && (
                  <Icon
                    icon={ArrowLeft}
                    text="Kembali"
                    onClick={() => navigate("Album")}
                  />
                )}
                <div>
                  <h1>
                    {folder === FAV_FOLDER
                      ? "Favorit"
                      : folder
                        ? base(folder)
                        : q
                          ? "Hasil pencarian"
                          : isAlbum
                            ? "Folder"
                            : tab}
                  </h1>
                  <small>
                    {media.length.toLocaleString("id-ID")}{" "}
                    {isAlbum ? "folder" : "item"}
                    {folder === FAV_FOLDER
                      ? " · Favorit dari HP"
                      : folder
                        ? " · " + folder
                        : ""}
                  </small>
                </div>
              </div>
              <div className="controls">
                {!isAlbum ? (
                  <>
                    <Dropdown
                      cls="sorting"
                      icon={ArrowUpDown}
                      label="Urutan"
                      align="right"
                      value={sort}
                      options={sortOptions}
                      onChange={(v) => {
                        order(+v);
                        reset();
                      }}
                    />
                    <label className="slider">
                      <LayoutGrid size={17} />
                      <input
                        type="range"
                        min="122"
                        max="310"
                        value={tile}
                        onChange={(e) => zoom(+e.target.value)}
                        aria-label="Ukuran foto"
                      />
                    </label>
                    <Icon
                      icon={CheckCheck}
                      text={allPicked ? "Batalkan semua" : "Pilih semua"}
                      disabled={!media.length}
                      cls={allPicked ? "active" : ""}
                      onClick={toggleAll}
                    />
                  </>
                ) : (
                  edit && (
                    <Icon
                      icon={FolderPlus}
                      text="Buat album"
                      onClick={() => modal("new")}
                    >
                      Buat album
                    </Icon>
                  )
                )}
              </div>
            </div>
            <input
              ref={files}
              hidden
              type="file"
              multiple
              accept="image/*"
              onChange={(e) => {
                upload(e.target.files);
                e.target.value = "";
              }}
            />
            <div
              className="scroller"
              ref={wrap}
              onScroll={(e) => scroll(e.target.scrollTop)}
            >
              {!media.length ? (
                <div className="empty">
                  <Images size={50} />
                  <h2>
                    {q
                      ? "Tidak ada hasil"
                      : folder === FAV_FOLDER
                        ? "Belum ada favorit"
                        : "Belum ada media"}
                  </h2>
                  <p>
                    {q
                      ? "Coba nama file atau album lain."
                      : folder === FAV_FOLDER
                        ? "Tandai foto atau video sebagai favorit di aplikasi Gapix di HP."
                        : "Periksa izin foto dan video di HP, lalu muat ulang."}
                  </p>
                </div>
              ) : (
                <div
                  style={{ height: layout.total + 98, position: "relative" }}
                >
                  {layout.lines
                    .filter(
                      (l) => l.top > y - side - 520 && l.top < y + height + 420,
                    )
                    .map((l) =>
                      l.label ? (
                        <h3 key={l.top} style={{ top: l.top }}>
                          {l.label}
                          <Icon
                            icon={
                              l.ids.every((id) => picked.has(id))
                                ? CheckCircle2
                                : Circle
                            }
                            text={"Pilih tanggal " + l.label}
                            onClick={() => toggleGroup(l.ids)}
                          />
                        </h3>
                      ) : (
                        <div
                          key={l.top}
                          className="line"
                          style={{ top: l.top, gap }}
                        >
                          {l.row.map((i) => {
                            let a = media[i];
                            if (isAlbum) {
                              const isFavAlbum = a[0] === FAV_FOLDER;
                              return (
                                <button
                                  className={"album" + (isFavAlbum ? " fav-card" : "")}
                                  key={a[0]}
                                  style={{ width: side }}
                                  onClick={() => navigate("Album", a[0])}
                                >
                                  <div style={{ height: side }}>
                                    {isFavAlbum ? (
                                      <Heart size={42} fill="currentColor" />
                                    ) : a[1].length ? (
                                      <Thumb a={a[1][0]} />
                                    ) : (
                                      <Album />
                                    )}
                                  </div>
                                  <b>{isFavAlbum ? "Favorit" : base(a[0])}</b>
                                  <small>{a[1].length} item</small>
                                </button>
                              );
                            }
                            const on = picked.has(a[0]);
                            return (
                              <div
                                className={"tile" + (on ? " on" : "")}
                                key={a[0]}
                                style={{ width: side, height: side }}
                              >
                                <button
                                  className="open"
                                  title={a[1]}
                                  aria-pressed={on}
                                  onDoubleClick={() => move(i)}
                                  onClick={(e) =>
                                    picked.size ||
                                    e.ctrlKey ||
                                    e.shiftKey ||
                                    e.metaKey
                                      ? pick(i, e)
                                      : move(i)
                                  }
                                >
                                  <Thumb a={a} />
                                  {favSet.has(a[0]) && (
                                    <span className="fav-dot" aria-label="Favorit">
                                      <Heart size={12} fill="currentColor" />
                                    </span>
                                  )}
                                  {a[2].startsWith("video/") && (
                                    <em>
                                      <Play size={12} fill="white" />
                                      {time(a[6])}
                                    </em>
                                  )}
                                </button>
                                <Icon
                                  icon={on ? CheckCircle2 : Circle}
                                  cls={
                                    "check" + (picked.size ? " visible" : "")
                                  }
                                  text={"Pilih " + a[1]}
                                  onClick={(e) => pick(i, e)}
                                />
                              </div>
                            );
                          })}
                        </div>
                      ),
                    )}
                </div>
              )}
            </div>
            {maxY > 0 && media.length > 0 && (
              <div className="rail" style={{ height: height - 26 }}>
                <input
                  aria-label="Gulir linimasa"
                  type="range"
                  min={0}
                  max={Math.ceil(maxY)}
                  value={Math.round(y)}
                  onPointerDown={() => slide(true)}
                  onLostPointerCapture={() => slide(false)}
                  onPointerCancel={() => slide(false)}
                  onPointerUp={() => slide(false)}
                  onChange={(e) => {
                    let top = +e.target.value;
                    wrap.current.scrollTop = top;
                    scroll(top);
                  }}
                />
                {sliding && !isAlbum && (
                  <b style={{ top: Math.min(1, y / maxY) * (height - 76) }}>
                    {dateAt()}
                  </b>
                )}
              </div>
            )}
            {!!picked.size && (
              <div className="bar" role="toolbar" aria-label="Aksi seleksi">
                <Icon
                  icon={X}
                  text="Batal"
                  onClick={() => {
                    last.current = -1;
                    select(new Set());
                  }}
                />
                <b>{picked.size} dipilih</b>
                <Icon
                  icon={Download}
                  text="Unduh"
                  onClick={() => download([...picked])}
                />
                {edit && (
                  <>
                    {picked.size === 1 && (
                      <Icon
                        icon={Pencil}
                        text="Ubah nama"
                        onClick={() => openModal("rename")}
                      />
                    )}
                    <Icon
                      icon={Copy}
                      text="Salin"
                      onClick={() => openModal("copy")}
                    />
                    <Icon
                      icon={FolderInput}
                      text="Pindah"
                      onClick={() => openModal("move")}
                    />
                    <Icon
                      icon={Trash2}
                      text="Hapus"
                      onClick={() => openModal("delete")}
                    />
                  </>
                )}
              </div>
            )}
          </main>
          {dialog && (
            <div className="veil">
              <form
                className="dialog"
                role="dialog"
                aria-modal="true"
                onSubmit={(e) => {
                  e.preventDefault();
                  run(dialog, Object.fromEntries(new FormData(e.target)));
                }}
              >
                <h2>
                  {
                    {
                      rename: "Ubah nama",
                      new: "Buat album",
                      move: "Pindahkan ke album",
                      copy: "Salin ke album",
                      delete: data.trash
                        ? "Pindahkan ke sampah?"
                        : "Hapus permanen?",
                    }[dialog]
                  }
                </h2>
                {dialog === "delete" ? (
                  <p>
                    {(dialogTarget ?? [...picked]).length} file di HP akan{" "}
                    {data.trash
                      ? "dipindahkan ke sampah."
                      : "dihapus permanen. Tindakan ini tidak bisa dibatalkan."}
                  </p>
                ) : dialog === "new" || dialog === "rename" ? (
                  <>
                    <input
                      name="name"
                      autoFocus
                      required
                      placeholder={dialog === "rename" ? "Nama berkas" : "Nama album"}
                      defaultValue={
                        dialog === "rename"
                          ? rows.find((a) =>
                              (dialogTarget ?? [...picked]).includes(a[0]),
                            )?.[1]
                          : ""
                      }
                    />
                    {dialog === "new" && (
                      <p>
                        Album tersimpan di Pictures setelah Anda menambahkan
                        media.
                      </p>
                    )}
                  </>
                ) : (
                  <Dropdown
                    cls="dialog-dd"
                    name="dest"
                    label="Album tujuan"
                    value={dest}
                    options={destOptions}
                    onChange={(v) => setDest(v)}
                  />
                )}
                <div>
                  <button
                    type="button"
                    className="text-btn"
                    onClick={() => {
                      setDialogTarget(null);
                      modal("");
                    }}
                  >
                    Batal
                  </button>
                  <button className="primary">
                    {dialog === "delete" ? "Lanjutkan" : "Simpan"}
                  </button>
                </div>
              </form>
            </div>
          )}
          {viewer && !isAlbum && (
            <div className="viewer">
              <div className="vtop">
                <Icon icon={ArrowLeft} text="Tutup" onClick={() => move(-1)} />
                <span>{viewer[1]}</span>
                <Icon icon={Info} text="Info" onClick={() => details(!info)} />
                <Icon
                  icon={Download}
                  text="Unduh"
                  onClick={() => download([viewer[0]])}
                />
                {edit && (
                  <>
                    <Icon
                      icon={Pencil}
                      text="Ubah nama"
                      onClick={() => openModal("rename", [viewer[0]])}
                    />
                    <Icon
                      icon={Copy}
                      text="Salin"
                      onClick={() => openModal("copy", [viewer[0]])}
                    />
                    <Icon
                      icon={FolderInput}
                      text="Pindah"
                      onClick={() => openModal("move", [viewer[0]])}
                    />
                    <Icon
                      icon={Trash2}
                      text="Hapus"
                      cls="danger"
                      onClick={() => openModal("delete", [viewer[0]])}
                    />
                  </>
                )}
              </div>
              <div className="stage" key={viewer[0]}>
                {viewer[2].startsWith("video/") ? (
                  <video
                    src={url("file", { id: viewer[0] })}
                    controls
                    autoPlay
                  />
                ) : (
                  <img
                    src={url("file", { id: viewer[0] })}
                    alt={viewer[1]}
                    className={big ? "zoom" : ""}
                    onClick={() => enlarge(!big)}
                  />
                )}
              </div>
              <Icon
                icon={ChevronLeft}
                text="Sebelumnya"
                cls="prev"
                onClick={() => move((idx + media.length - 1) % media.length)}
              />
              <Icon
                icon={ChevronRight}
                text="Berikutnya"
                cls="next"
                onClick={() => move(idx + 1)}
              />
              {info && (
                <p>
                  {fmt.format(viewer[4])} · {size(viewer[3])} · {viewer[5]}
                </p>
              )}
            </div>
          )}
          {busy && (
            <div className="veil">
              <div className="dialog" role="status" aria-live="polite">
                {busy}
              </div>
            </div>
          )}
        </>
      )}
      {notice && (
        <div className="notice" role="status" aria-live="polite">
          {notice}
        </div>
      )}
    </div>
  );
}
createRoot(document.querySelector("#root")).render(<App />);
