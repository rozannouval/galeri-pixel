package id.localgallery.lan;

import static android.Manifest.permission.*;

import android.app.*;
import android.content.*;
import android.content.pm.PackageInfo;
import android.graphics.*;
import android.hardware.biometrics.BiometricManager;
import android.hardware.biometrics.BiometricPrompt;
import android.media.MediaMetadataRetriever;
import android.net.Uri;
import android.os.*;
import android.provider.MediaStore;
import android.util.LruCache;
import android.util.Size;
import androidx.annotation.NonNull;
import androidx.core.content.FileProvider;
import androidx.exifinterface.media.ExifInterface;
import com.google.zxing.*;
import com.google.zxing.common.BitMatrix;
import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.text.SimpleDateFormat;
import java.util.*;
import java.util.concurrent.*;
import org.json.*;

public class Main extends FlutterActivity {
  private static final String CHANNEL = "id.localgallery.lan/gallery";
  private static final Locale ID = new Locale("id", "ID");

  /** Newest request first, so tiles currently on screen load before the ones scrolled past. */
  static final class LifoQueue extends LinkedBlockingDeque<Runnable> {
    @Override
    public boolean offer(Runnable r) {
      return offerFirst(r);
    }
  }

  final Handler h = new Handler(Looper.getMainLooper());
  final ExecutorService reader = Executors.newSingleThreadExecutor();
  final ExecutorService imagePool =
      new ThreadPoolExecutor(4, 4, 0L, TimeUnit.MILLISECONDS, new LifoQueue());
  final LruCache<String, byte[]> thumbCache =
      new LruCache<String, byte[]>(24 * 1024 * 1024) {
        @Override
        protected int sizeOf(String key, byte[] val) {
          return val.length;
        }
      };

  volatile Map<String, Media> files = Collections.emptyMap();
  volatile Map<String, Media> trashedFiles = Collections.emptyMap();
  String lastDirect = "", cachedQr = "";
  boolean active;
  String[] perms;
  MethodChannel.Result musicResult,
      trashResult,
      legacyResult,
      moveResult,
      restoreResult,
      deleteForeverResult;
  final ArrayDeque<Uri> legacyQueue = new ArrayDeque<>();
  final ArrayList<Uri> pendingMoveUris = new ArrayList<>();
  String pendingMoveDest = "";
  final ArrayDeque<Uri> legacyMoveQueue = new ArrayDeque<>();
  String legacyMoveDest = "";

  static class Approval {
    PendingIntent prompt;
    CountDownLatch latch = new CountDownLatch(1);
    boolean ok, launched;

    Approval(PendingIntent p) {
      prompt = p;
    }
  }

  static volatile Approval pending;

  static synchronized void cancelRequest() {
    if (pending != null) pending.latch.countDown();
    pending = null;
  }

  static boolean approve(PendingIntent p) throws Exception {
    Approval a = new Approval(p);
    synchronized (Main.class) {
      if (pending != null) return false;
      pending = a;
    }
    try {
      return a.latch.await(65, TimeUnit.SECONDS) && a.ok;
    } finally {
      synchronized (Main.class) {
        if (pending == a) pending = null;
      }
    }
  }

  Approval waiting;

  @Override
  protected void onActivityResult(int r, int c, Intent i) {
    super.onActivityResult(r, c, i);
    if (r == 85 && musicResult != null) {
      MethodChannel.Result callback = musicResult;
      musicResult = null;
      Uri uri = c == RESULT_OK && i != null ? i.getData() : null;
      callback.success(uri == null ? null : uri.toString());
      return;
    }
    if (r == 80 && waiting != null) {
      waiting.ok = c == RESULT_OK;
      waiting.latch.countDown();
      waiting = null;
    } else if (r == 81 && trashResult != null) {
      trashResult.success(c == RESULT_OK);
      trashResult = null;
    } else if (r == 82 && legacyResult != null) {
      if (c == RESULT_OK) deleteLegacy();
      else {
        legacyQueue.clear();
        legacyResult.success(false);
        legacyResult = null;
      }
    } else if (r == 83 && moveResult != null) {
      MethodChannel.Result res = moveResult;
      ArrayList<Uri> uris = new ArrayList<>(pendingMoveUris);
      String dest = pendingMoveDest;
      moveResult = null;
      pendingMoveUris.clear();
      pendingMoveDest = "";
      if (c == RESULT_OK && !uris.isEmpty() && !dest.isEmpty()) {
        reader.execute(
            () -> {
              boolean ok = applyMove(uris, dest);
              h.post(() -> res.success(ok));
            });
      } else {
        res.success(false);
      }
    } else if (r == 84 && moveResult != null) {
      if (c == RESULT_OK) moveLegacy();
      else {
        legacyMoveQueue.clear();
        legacyMoveDest = "";
        moveResult.success(false);
        moveResult = null;
      }
    } else if (r == 86 && restoreResult != null) {
      restoreResult.success(c == RESULT_OK);
      restoreResult = null;
    } else if (r == 87 && deleteForeverResult != null) {
      deleteForeverResult.success(c == RESULT_OK);
      deleteForeverResult = null;
    }
  }

  boolean has(String p) {
    return checkSelfPermission(p) == 0;
  }

  boolean full() {
    return Build.VERSION.SDK_INT >= 33
        ? has(READ_MEDIA_IMAGES) && has(READ_MEDIA_VIDEO)
        : has(READ_EXTERNAL_STORAGE);
  }

  boolean allowed() {
    if (perms == null) return false;
    for (String p : perms) if (has(p)) return true;
    return false;
  }

  @Override
  protected void onCreate(Bundle b) {
    super.onCreate(b);
    clearDir(new File(getCacheDir(), "clipboard"));
    // Drop the folder grant left by version 1. Only MediaStore is used now.
    for (UriPermission u : getContentResolver().getPersistedUriPermissions()) {
      try {
        getContentResolver()
            .releasePersistableUriPermission(
                u.getUri(), (u.isReadPermission() ? 1 : 0) | (u.isWritePermission() ? 2 : 0));
      } catch (SecurityException ignored) {
      }
    }
    perms =
        Build.VERSION.SDK_INT >= 34
            ? new String[] {READ_MEDIA_IMAGES, READ_MEDIA_VIDEO, READ_MEDIA_VISUAL_USER_SELECTED}
            : Build.VERSION.SDK_INT >= 33
                ? new String[] {READ_MEDIA_IMAGES, READ_MEDIA_VIDEO}
                : new String[] {READ_EXTERNAL_STORAGE};
  }

  @Override
  public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
    super.configureFlutterEngine(flutterEngine);
    new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), CHANNEL)
        .setMethodCallHandler(this::handleCall);
  }

  private void handleCall(@NonNull MethodCall call, @NonNull MethodChannel.Result result) {
    switch (call.method) {
      case "read":
        handleRead(result);
        break;
      case "thumb":
        handleThumb(call, result);
        break;
      case "file":
        handleFile(call, result);
        break;
      case "details":
        handleDetails(call, result);
        break;
      case "permission":
        String kind = call.argument("kind");
        if (kind == null || kind.equals("media")) {
          requestMedia(result);
        } else {
          requestKind(kind, result);
        }
        break;
      case "permissionStatus":
        handlePermissionStatus(result);
        break;
      case "server":
        boolean start = Boolean.TRUE.equals(call.argument("start"));
        Intent svc =
            new Intent(this, Share.class)
                .putExtra("edit", Boolean.TRUE.equals(call.argument("edit")))
                .putExtra("host", (String) call.argument("host"))
                .putExtra("mdns", !Boolean.FALSE.equals(call.argument("mdns")))
                .putExtra("networkMode", (String) call.argument("networkMode"));
        Integer port = call.argument("port"), minutes = call.argument("minutes");
        svc.putExtra("port", port == null ? 0 : port);
        svc.putExtra("minutes", minutes == null ? 30 : minutes);
        List<String> locked = call.argument("locked");
        if (locked != null && !locked.isEmpty()) {
          svc.putStringArrayListExtra("locked", new ArrayList<>(locked));
        }
        List<String> favs = call.argument("favorites");
        if (favs != null && !favs.isEmpty()) {
          svc.putStringArrayListExtra("favorites", new ArrayList<>(favs));
        }
        if (start && allowed()) startForegroundService(svc);
        else stopService(svc);
        result.success(null);
        break;
      case "syncSessionMeta":
        List<String> syncLocked = call.argument("locked");
        List<String> syncFavs = call.argument("favorites");
        Share.syncMeta(
            syncLocked == null ? Collections.emptySet() : new HashSet<>(syncLocked),
            syncFavs == null ? Collections.emptySet() : new HashSet<>(syncFavs));
        result.success(null);
        break;
      case "setSecureScreen":
        boolean secure = Boolean.TRUE.equals(call.argument("enabled"));
        runOnUiThread(
            () -> {
              if (secure) {
                getWindow().addFlags(android.view.WindowManager.LayoutParams.FLAG_SECURE);
              } else {
                getWindow().clearFlags(android.view.WindowManager.LayoutParams.FLAG_SECURE);
              }
            });
        result.success(null);
        break;
      case "readTrash":
        handleReadTrash(result);
        break;
      case "restoreTrash":
        handleTrashManage(call, result, false);
        break;
      case "deleteForever":
        handleTrashManage(call, result, true);
        break;
      case "purgeMotionCache":
        List<String> purgeIds = call.argument("ids");
        if (purgeIds != null && !purgeIds.isEmpty()) {
          File motionDir = new File(getCacheDir(), "motion");
          for (String pid : purgeIds) {
            if (pid != null && !pid.contains("/") && !pid.contains("..")) {
              File f = new File(motionDir, pid + ".mp4");
              if (f.exists()) f.delete();
            }
          }
        }
        result.success(null);
        break;
      case "pickMusic":
        if (musicResult != null) {
          result.error("busy", "Pemilih audio sedang terbuka.", null);
          return;
        }
        musicResult = result;
        try {
          startActivityForResult(new Intent(Intent.ACTION_OPEN_DOCUMENT)
              .addCategory(Intent.CATEGORY_OPENABLE).setType("audio/*")
              .putExtra(Intent.EXTRA_LOCAL_ONLY, true)
              .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION), 85);
        } catch (RuntimeException e) {
          musicResult = null;
          result.error("audio", "Tidak dapat membuka pemilih musik.", null);
        }
        return;
      case "saveEdited":
        handleSaveEdited(call, result);
        break;
      case "move":
        handleMove(call, result);
        break;
      case "openUrl":
        handleOpenUrl(call, result);
        break;
      case "session":
        handleSession(result);
        break;
      case "action":
        handleAction(call, result);
        break;
      case "geo":
        handleGeo(call, result);
        break;
      case "clearCache":
        int freed = thumbCache.size();
        thumbCache.evictAll();
        result.success(freed);
        break;
      case "appInfo":
        handleAppInfo(result);
        break;
      case "canAuthenticate":
        result.success(canAuthenticateDevice());
        break;
      case "authenticate":
        handleAuthenticate(call, result);
        break;
      case "shareApp":
        handleShareApp(call, result);
        break;
      case "canCopyImage":
        result.success(getSystemService(ClipboardManager.class) != null);
        break;
      case "copyImageToClipboard":
        handleCopyImage(call, result);
        break;
      case "captureVideoFrame":
        handleCaptureVideoFrame(call, result);
        break;
      case "extractMotionVideo":
        handleExtractMotionVideo(call, result);
        break;
      default:
        result.notImplemented();
        break;
    }
  }

  private void handleReadTrash(MethodChannel.Result result) {
    reader.execute(
        () -> {
          try {
            JSONArray rows = new JSONArray();
            Map<String, Media> map = new HashMap<>();
            if (allowed() && Build.VERSION.SDK_INT >= 30) {
              for (Media m : Media.readTrashed(this)) {
                map.put(m.id, m);
                rows.put(
                    new JSONArray()
                        .put(m.id)
                        .put(m.name)
                        .put(m.type)
                        .put(m.date)
                        .put(m.album)
                        .put(m.uri.toString())
                        .put(m.duration)
                        .put(m.size)
                        .put(m.motion));
              }
            }
            trashedFiles = map;
            String payload =
                new JSONObject()
                    .put("rows", rows)
                    .put("supported", Build.VERSION.SDK_INT >= 30)
                    .toString();
            h.post(() -> result.success(payload));
          } catch (Exception e) {
            h.post(() -> result.error("trash", e.getMessage(), null));
          }
        });
  }

  private void handleTrashManage(
      MethodCall call, MethodChannel.Result result, boolean permanent) {
    if (Build.VERSION.SDK_INT < 30) {
      result.error("unsupported", "Sampah hanya tersedia di Android 11 ke atas.", null);
      return;
    }
    List<String> ids = call.argument("ids");
    if (ids == null || ids.isEmpty()) {
      result.error("size", "Pilih minimal 1 item.", null);
      return;
    }
    ArrayList<Uri> uris = new ArrayList<>();
    for (String id : ids) {
      Media m = trashedFiles.get(id);
      if (m != null) uris.add(m.uri);
    }
    if (uris.isEmpty() || uris.size() > 400) {
      result.error("size", "Pilih 1 sampai 400 item.", null);
      return;
    }
    runOnUiThread(
        () -> {
          try {
            if (permanent) {
              deleteForeverResult = result;
              startIntentSenderForResult(
                  MediaStore.createDeleteRequest(getContentResolver(), uris).getIntentSender(),
                  87,
                  null,
                  0,
                  0,
                  0);
            } else {
              restoreResult = result;
              startIntentSenderForResult(
                  MediaStore.createTrashRequest(getContentResolver(), uris, false)
                      .getIntentSender(),
                  86,
                  null,
                  0,
                  0,
                  0);
            }
          } catch (Exception e) {
            if (permanent) deleteForeverResult = null;
            else restoreResult = null;
            result.error("trash", "Gagal membuka konfirmasi sistem.", null);
          }
        });
  }

  private void handleRead(MethodChannel.Result result) {
    if (perms == null) {
      result.error("wait", "Buka aplikasi kembali", null);
      return;
    }
    reader.execute(
        () -> {
          try {
            JSONArray rows = new JSONArray();
            Map<String, Media> map = new HashMap<>();
            if (allowed()) {
              for (Media m : Media.read(this)) {
                map.put(m.id, m);
                rows.put(
                    new JSONArray()
                        .put(m.id)
                        .put(m.name)
                        .put(m.type)
                        .put(m.date)
                        .put(m.album)
                        .put(m.uri.toString())
                        .put(m.duration)
                        .put(m.size)
                        .put(m.motion));
              }
            }
            files = map;
            String payload =
                new JSONObject()
                    .put("rows", rows)
                    .put("allowed", allowed())
                    .put("full", full())
                    .put("sdkInt", Build.VERSION.SDK_INT)
                    .toString();
            h.post(() -> result.success(payload));
          } catch (Exception e) {
            h.post(() -> result.error("read", e.getMessage(), null));
          }
        });
  }

  private void handleThumb(MethodCall call, MethodChannel.Result result) {
    String id = call.argument("id");
    Integer sideArg = call.argument("side");
    int side = sideArg != null ? Math.max(120, Math.min(800, sideArg)) : 400;
    Media m = id == null ? null : files.get(id);
    if (m == null && id != null) m = trashedFiles.get(id);
    if (m == null) {
      result.error("missing", "Media tidak ditemukan", null);
      return;
    }
    String cacheKey = m.id + "_" + side + "_" + m.date;
    byte[] cached = thumbCache.get(cacheKey);
    if (cached != null) {
      result.success(cached);
      return;
    }
    ContentResolver cr = getContentResolver();
    Uri uri = m.uri;
    imagePool.execute(
        () -> {
          try {
            Bitmap b = Media.thumb(cr, uri, side);
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            b.compress(Bitmap.CompressFormat.JPEG, 82, out);
            byte[] bytes = out.toByteArray();
            thumbCache.put(cacheKey, bytes);
            h.post(() -> result.success(bytes));
          } catch (Exception e) {
            h.post(() -> result.error("thumb", e.getMessage(), null));
          }
        });
  }

  private void handleFile(MethodCall call, MethodChannel.Result result) {
    String id = call.argument("id");
    Integer maxSideArg = call.argument("maxSide");
    boolean raw = Boolean.TRUE.equals(call.argument("raw"));
    int maxSide = maxSideArg != null ? Math.max(512, Math.min(4096, maxSideArg)) : 2048;
    Media m = id == null ? null : files.get(id);
    if (m == null && id != null) m = trashedFiles.get(id);
    if (m == null) {
      result.error("missing", "Media tidak ditemukan", null);
      return;
    }
    ContentResolver cr = getContentResolver();
    Uri uri = m.uri;
    imagePool.execute(
        () -> {
          try {
            if (raw) {
              try (InputStream in = cr.openInputStream(uri)) {
                if (in == null) throw new IllegalStateException("Berkas tidak dapat dibuka");
                ByteArrayOutputStream out = new ByteArrayOutputStream();
                byte[] buf = new byte[32768];
                int n;
                int total = 0;
                while ((n = in.read(buf)) >= 0) {
                  total += n;
                  if (total > 25 * 1024 * 1024) {
                    throw new IllegalStateException("Berkas terlalu besar");
                  }
                  out.write(buf, 0, n);
                }
                byte[] bytes = out.toByteArray();
                h.post(() -> result.success(bytes));
              }
              return;
            }
            Bitmap b =
                ImageDecoder.decodeBitmap(
                    ImageDecoder.createSource(cr, uri),
                    (decoder, info, src) -> {
                      Size sz = info.getSize();
                      int longest = Math.max(sz.getWidth(), sz.getHeight());
                      if (longest > maxSide) {
                        float scale = (float) maxSide / longest;
                        decoder.setTargetSize(
                            Math.max(1, Math.round(sz.getWidth() * scale)),
                            Math.max(1, Math.round(sz.getHeight() * scale)));
                      }
                      decoder.setAllocator(ImageDecoder.ALLOCATOR_SOFTWARE);
                    });
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            b.compress(Bitmap.CompressFormat.JPEG, 90, out);
            byte[] bytes = out.toByteArray();
            h.post(() -> result.success(bytes));
          } catch (Exception e) {
            h.post(() -> result.error("file", e.getMessage(), null));
          }
        });
  }

  // ---------- Detail lengkap (MediaStore + EXIF / metadata video) ----------

  private String col(Uri uri, String column) {
    try (android.database.Cursor c =
        getContentResolver().query(uri, new String[] {column}, null, null, null)) {
      if (c != null && c.moveToFirst() && !c.isNull(0)) return c.getString(0);
    } catch (Exception ignored) {
    }
    return null;
  }

  private long num(Uri uri, String column) {
    try {
      String v = col(uri, column);
      return v == null ? 0 : Long.parseLong(v);
    } catch (Exception e) {
      return 0;
    }
  }

  private static String fmtSize(long n) {
    if (n >= 1073741824L) return String.format(ID, "%.2f GB", n / 1073741824.0);
    if (n >= 1048576L) return String.format(ID, "%.2f MB", n / 1048576.0);
    return String.format(ID, "%.1f KB", n / 1024.0);
  }

  private static String fmtDate(long ms) {
    return ms <= 0 ? null : new SimpleDateFormat("EEEE, d MMMM yyyy · HH:mm:ss", ID).format(new Date(ms));
  }

  private static String fmtDuration(long ms) {
    long s = ms / 1000;
    return s >= 3600
        ? String.format(ID, "%d:%02d:%02d", s / 3600, (s / 60) % 60, s % 60)
        : String.format(ID, "%d:%02d", s / 60, s % 60);
  }

  private static int gcd(int a, int b) {
    return b == 0 ? a : gcd(b, a % b);
  }

  private static void row(JSONArray rows, String label, String value) {
    if (value == null || value.trim().isEmpty()) return;
    rows.put(new JSONArray().put(label).put(value.trim()));
  }

  private static void section(JSONArray out, String title, JSONArray rows) throws JSONException {
    if (rows.length() > 0) out.put(new JSONObject().put("title", title).put("rows", rows));
  }

  private static final String[] METERING = {
    "Tidak diketahui", "Rata-rata", "Berpusat", "Titik", "Multi-titik", "Pola", "Sebagian"
  };
  private static final String[] PROGRAM = {
    "Tidak ditentukan", "Manual", "Normal", "Prioritas bukaan", "Prioritas rana", "Kreatif",
    "Aksi", "Potret", "Lanskap"
  };

  private String buildDetails(Media m) throws Exception {
    Uri uri = m.uri;
    boolean video = m.type.startsWith("video/");
    JSONArray out = new JSONArray();
    double[] geo = null;

    JSONArray f = new JSONArray();
    row(f, "Nama berkas", m.name);
    String title = col(uri, "title");
    if (title != null && !title.equals(m.name)) row(f, "Judul", title);
    row(f, "Jenis", m.type);
    row(f, "Ukuran", fmtSize(m.size) + " (" + String.format(ID, "%,d", m.size) + " byte)");
    row(f, "Folder", col(uri, "relative_path"));
    row(f, "Jalur lengkap", col(uri, "_data"));
    String volume = col(uri, "volume_name");
    row(f, "Penyimpanan", volume == null ? null : volume.equals("external_primary") ? "Penyimpanan internal" : "Kartu SD / " + volume);
    row(f, "Dimiliki oleh", col(uri, "owner_package_name"));
    row(f, "ID media", m.id);
    row(f, "URI", uri.toString());
    section(out, "Berkas", f);

    JSONArray t = new JSONArray();
    row(t, "Diambil", fmtDate(num(uri, "datetaken")));
    row(t, "Diubah", fmtDate(num(uri, "date_modified") * 1000));
    row(t, "Ditambahkan", fmtDate(num(uri, "date_added") * 1000));
    section(out, "Waktu", t);

    int w = (int) num(uri, "width"), hgt = (int) num(uri, "height");

    if (!video) {
      ExifInterface ex = null;
      boolean loc = has(ACCESS_MEDIA_LOCATION);
      for (int attempt = 0; attempt < 2 && ex == null; attempt++) {
        Uri source = attempt == 0 && loc ? MediaStore.setRequireOriginal(uri) : uri;
        try (InputStream in = getContentResolver().openInputStream(source)) {
          if (in != null) ex = new ExifInterface(in);
        } catch (Exception ignored) {
        }
      }
      if (ex != null) {
        if (w <= 0) w = ex.getAttributeInt(ExifInterface.TAG_IMAGE_WIDTH, 0);
        if (hgt <= 0) hgt = ex.getAttributeInt(ExifInterface.TAG_IMAGE_LENGTH, 0);
      }
      JSONArray img = new JSONArray();
      if (w > 0 && hgt > 0) {
        row(img, "Resolusi", w + " × " + hgt + " piksel");
        row(img, "Megapiksel", String.format(ID, "%.1f MP", w * (double) hgt / 1_000_000.0));
        int g = gcd(w, hgt);
        row(img, "Rasio aspek", (w / g) <= 32 ? (w / g) + ":" + (hgt / g) : String.format(ID, "%.2f:1", w / (double) hgt));
      }
      if (ex != null) {
        row(img, "Rotasi", ex.getRotationDegrees() + "°");
        row(img, "Ruang warna", ex.getAttribute(ExifInterface.TAG_COLOR_SPACE) == null ? null : "1".equals(ex.getAttribute(ExifInterface.TAG_COLOR_SPACE)) ? "sRGB" : "Lainnya");
      }
      section(out, "Gambar", img);
      if (ex != null) {
        JSONArray cam = new JSONArray();
        row(cam, "Merek", ex.getAttribute(ExifInterface.TAG_MAKE));
        row(cam, "Model", ex.getAttribute(ExifInterface.TAG_MODEL));
        row(cam, "Lensa", ex.getAttribute(ExifInterface.TAG_LENS_MODEL));
        row(cam, "Perangkat lunak", ex.getAttribute(ExifInterface.TAG_SOFTWARE));
        row(cam, "Waktu pengambilan", ex.getAttribute(ExifInterface.TAG_DATETIME_ORIGINAL));
        section(out, "Kamera", cam);

        JSONArray exp = new JSONArray();
        double et = ex.getAttributeDouble(ExifInterface.TAG_EXPOSURE_TIME, 0);
        if (et > 0) row(exp, "Waktu rana", et < 1 ? "1/" + Math.round(1 / et) + " dtk" : String.format(ID, "%.1f dtk", et));
        double fn = ex.getAttributeDouble(ExifInterface.TAG_F_NUMBER, 0);
        if (fn > 0) row(exp, "Bukaan", String.format(ID, "f/%.1f", fn));
        row(exp, "ISO", ex.getAttribute(ExifInterface.TAG_PHOTOGRAPHIC_SENSITIVITY));
        double fl = ex.getAttributeDouble(ExifInterface.TAG_FOCAL_LENGTH, 0);
        if (fl > 0) row(exp, "Panjang fokus", String.format(ID, "%.1f mm", fl));
        String f35 = ex.getAttribute(ExifInterface.TAG_FOCAL_LENGTH_IN_35MM_FILM);
        if (f35 != null) row(exp, "Setara 35 mm", f35 + " mm");
        String bias = ex.getAttribute(ExifInterface.TAG_EXPOSURE_BIAS_VALUE);
        if (bias != null) row(exp, "Kompensasi eksposur", String.format(ID, "%+.1f EV", ex.getAttributeDouble(ExifInterface.TAG_EXPOSURE_BIAS_VALUE, 0)));
        int mm = ex.getAttributeInt(ExifInterface.TAG_METERING_MODE, -1);
        if (mm >= 0 && mm < METERING.length) row(exp, "Pengukuran cahaya", METERING[mm]);
        int pg = ex.getAttributeInt(ExifInterface.TAG_EXPOSURE_PROGRAM, -1);
        if (pg >= 0 && pg < PROGRAM.length) row(exp, "Program eksposur", PROGRAM[pg]);
        int fh = ex.getAttributeInt(ExifInterface.TAG_FLASH, -1);
        if (fh >= 0) row(exp, "Flash", (fh & 1) == 1 ? "Menyala" : "Tidak menyala");
        int wb = ex.getAttributeInt(ExifInterface.TAG_WHITE_BALANCE, -1);
        if (wb >= 0) row(exp, "Keseimbangan putih", wb == 0 ? "Otomatis" : "Manual");
        section(out, "Eksposur", exp);

        double[] ll = ex.getLatLong();
        if (ll != null) {
          geo = ll;
          JSONArray lk = new JSONArray();
          row(lk, "Lintang", String.format(Locale.US, "%.6f", ll[0]));
          row(lk, "Bujur", String.format(Locale.US, "%.6f", ll[1]));
          double alt = ex.getAltitude(Double.NaN);
          if (!Double.isNaN(alt)) row(lk, "Ketinggian", String.format(ID, "%.0f m", alt));
          section(out, "Lokasi", lk);
        } else if (!loc) {
          JSONArray lk = new JSONArray();
          row(lk, "Lokasi", "Izin lokasi media belum diberikan. Aktifkan di Pengaturan > Izin.");
          section(out, "Lokasi", lk);
        }
      }
    } else {
      JSONArray vid = new JSONArray();
      MediaMetadataRetriever r = new MediaMetadataRetriever();
      try {
        r.setDataSource(this, uri);
        String vw = r.extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_WIDTH);
        String vh = r.extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_HEIGHT);
        if (vw != null && vh != null) {
          w = Integer.parseInt(vw);
          hgt = Integer.parseInt(vh);
        }
        if (w > 0 && hgt > 0) row(vid, "Resolusi", w + " × " + hgt + " piksel");
        row(vid, "Durasi", m.duration > 0 ? fmtDuration(m.duration * 1000) : null);
        String br = r.extractMetadata(MediaMetadataRetriever.METADATA_KEY_BITRATE);
        if (br != null) row(vid, "Bitrate", String.format(ID, "%.1f Mbps", Long.parseLong(br) / 1_000_000.0));
        String fps = r.extractMetadata(MediaMetadataRetriever.METADATA_KEY_CAPTURE_FRAMERATE);
        if (fps != null) row(vid, "Frame rate", String.format(ID, "%.0f fps", Double.parseDouble(fps)));
        row(vid, "Rotasi", r.extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_ROTATION) == null ? null : r.extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_ROTATION) + "°");
        row(vid, "Format kontainer", r.extractMetadata(MediaMetadataRetriever.METADATA_KEY_MIMETYPE));
        row(vid, "Audio", "yes".equals(r.extractMetadata(MediaMetadataRetriever.METADATA_KEY_HAS_AUDIO)) ? "Ada" : "Tidak ada");
        String loc = r.extractMetadata(MediaMetadataRetriever.METADATA_KEY_LOCATION);
        if (loc != null) {
          java.util.regex.Matcher mt = java.util.regex.Pattern.compile("([+-][0-9.]+)([+-][0-9.]+)").matcher(loc);
          if (mt.find()) {
            geo = new double[] {Double.parseDouble(mt.group(1)), Double.parseDouble(mt.group(2))};
            row(vid, "Lintang", String.format(Locale.US, "%.6f", geo[0]));
            row(vid, "Bujur", String.format(Locale.US, "%.6f", geo[1]));
          }
        }
      } catch (Exception ignored) {
      } finally {
        try {
          r.release();
        } catch (Exception ignored) {
        }
      }
      section(out, "Video", vid);
    }

    JSONObject root = new JSONObject().put("sections", out);
    if (geo != null) root.put("lat", geo[0]).put("lon", geo[1]);
    return root.toString();
  }

  private void handleDetails(MethodCall call, MethodChannel.Result result) {
    String id = call.argument("id");
    Media m = id == null ? null : files.get(id);
    if (m == null) {
      result.error("missing", "Media tidak ditemukan", null);
      return;
    }
    imagePool.execute(
        () -> {
          try {
            String json = buildDetails(m);
            h.post(() -> result.success(json));
          } catch (Exception e) {
            h.post(() -> result.error("details", e.getMessage(), null));
          }
        });
  }

  private void handleGeo(MethodCall call, MethodChannel.Result result) {
    Double lat = call.argument("lat"), lon = call.argument("lon");
    if (lat == null || lon == null) {
      result.error("geo", "Koordinat tidak valid", null);
      return;
    }
    try {
      startActivity(
          new Intent(Intent.ACTION_VIEW, Uri.parse(String.format(Locale.US, "geo:%f,%f?q=%f,%f", lat, lon, lat, lon))));
      result.success(true);
    } catch (Exception e) {
      result.error("geo", "Tidak ada aplikasi peta.", null);
    }
  }

  private void handleAppInfo(MethodChannel.Result result) {
    try {
      PackageInfo pi = getPackageManager().getPackageInfo(getPackageName(), 0);
      result.success(
          new JSONObject()
              .put("version", pi.versionName)
              .put("build", pi.getLongVersionCode())
              .put("package", getPackageName())
              .put("sdk", Build.VERSION.SDK_INT)
              .put("android", Build.VERSION.RELEASE)
              .put("device", Build.MANUFACTURER + " " + Build.MODEL)
              .toString());
    } catch (Exception e) {
      result.error("info", e.getMessage(), null);
    }
  }

  private void handlePermissionStatus(MethodChannel.Result result) {
    try {
      boolean notif =
          Build.VERSION.SDK_INT < 33
              ? getSystemService(NotificationManager.class).areNotificationsEnabled()
              : has(POST_NOTIFICATIONS);
      result.success(
          new JSONObject()
              .put("allowed", allowed())
              .put("full", full())
              .put("location", has(ACCESS_MEDIA_LOCATION))
              .put("notifications", notif)
              .toString());
    } catch (Exception e) {
      result.error("perm", e.getMessage(), null);
    }
  }

  private void handleSession(MethodChannel.Result result) {
    try {
      String direct = Share.direct == null ? "" : Share.direct;
      if (!lastDirect.equals(direct)) {
        lastDirect = direct;
        cachedQr = "";
        if (!direct.isEmpty()) {
          BitMatrix m = new MultiFormatWriter().encode(direct, BarcodeFormat.QR_CODE, 360, 360);
          int[] pixels = new int[360 * 360];
          for (int y = 0; y < 360; y++) {
            for (int x = 0; x < 360; x++) {
              pixels[y * 360 + x] = m.get(x, y) ? 0xff160922 : Color.WHITE;
            }
          }
          Bitmap bmp = Bitmap.createBitmap(pixels, 360, 360, Bitmap.Config.ARGB_8888);
          ByteArrayOutputStream out = new ByteArrayOutputStream();
          bmp.compress(Bitmap.CompressFormat.PNG, 100, out);
          cachedQr = android.util.Base64.encodeToString(out.toByteArray(), android.util.Base64.NO_WRAP);
        }
      }
      String payload =
          new JSONObject()
              .put("url", Share.status == null ? "" : Share.status)
              .put("pin", Share.pin == null ? "" : Share.pin)
              .put("direct", direct)
              .put("qrBase64", cachedQr)
              .put("write", Share.writable)
              .put("mode", Share.mode == null ? "" : Share.mode)
              .put("startedAtMs", Share.startedAtMs)
              .put("durationMs", Share.durationMs)
              .toString();
      result.success(payload);
    } catch (Exception e) {
      result.error("session", e.getMessage(), null);
    }
  }

  @SuppressWarnings("unchecked")
  private void handleSaveEdited(MethodCall call, MethodChannel.Result result) {
    Map<String, Object> args = call.arguments();
    if (args == null) {
      result.error("args", "Parameter edit tidak valid.", null);
      return;
    }
    Object idObj = args.get("id");
    String id = idObj instanceof String ? (String) idObj : null;
    Media m = id == null ? null : files.get(id);
    if (m == null) {
      result.error("missing", "Media tidak ditemukan.", null);
      return;
    }
    boolean video = m.type != null && m.type.startsWith("video/");
    imagePool.execute(
        () -> {
          try {
            String json = video ? VideoEditor.save(this, m, args) : ImageEditor.saveEdited(this, m, args);
            h.post(() -> result.success(json));
          } catch (Exception e) {
            String msg =
                e.getMessage() != null && !e.getMessage().isEmpty()
                    ? e.getMessage()
                    : "Gagal menyimpan hasil edit.";
            h.post(() -> result.error("save", msg, null));
          }
        });
  }

  private boolean applyMove(List<Uri> uris, String dest) {
    ContentResolver cr = getContentResolver();
    ContentValues v = new ContentValues();
    v.put(MediaStore.MediaColumns.RELATIVE_PATH, dest);
    boolean anyOk = false;
    for (Uri u : uris) {
      try {
        if (cr.update(u, v, null, null) > 0) anyOk = true;
      } catch (Exception ignored) {
      }
    }
    return anyOk;
  }

  private void moveLegacy() {
    ContentResolver cr = getContentResolver();
    ContentValues v = new ContentValues();
    v.put(MediaStore.MediaColumns.RELATIVE_PATH, legacyMoveDest);
    while (!legacyMoveQueue.isEmpty()) {
      Uri u = legacyMoveQueue.peek();
      try {
        cr.update(u, v, null, null);
        legacyMoveQueue.poll();
      } catch (RecoverableSecurityException e) {
        try {
          startIntentSenderForResult(
              e.getUserAction().getActionIntent().getIntentSender(), 84, null, 0, 0, 0);
          return;
        } catch (Exception ex) {
          break;
        }
      } catch (Exception e) {
        legacyMoveQueue.poll();
      }
    }
    boolean ok = legacyMoveQueue.isEmpty();
    legacyMoveQueue.clear();
    legacyMoveDest = "";
    if (moveResult != null) moveResult.success(ok);
    moveResult = null;
  }

  private void handleMove(MethodCall call, MethodChannel.Result result) {
    List<String> ids = call.argument("ids");
    String rawDest = call.argument("dest");
    if (ids == null || ids.isEmpty() || rawDest == null) {
      result.error("args", "Tujuan atau berkas tidak valid.", null);
      return;
    }
    String dest = rawDest.trim();
    if (dest.isEmpty() || dest.startsWith("/") || dest.contains("..") || dest.contains("\\")) {
      result.error("dest", "Nama folder tidak valid.", null);
      return;
    }
    if (!dest.endsWith("/")) dest += "/";
    ArrayList<Uri> uris = new ArrayList<>();
    for (String id : ids) {
      Media m = files.get(id);
      if (m != null) uris.add(m.uri);
    }
    if (uris.isEmpty() || uris.size() > 400) {
      result.error("size", "Pilih 1 sampai 400 item.", null);
      return;
    }
    final String finalDest = dest;
    runOnUiThread(
        () -> {
          try {
            if (Build.VERSION.SDK_INT >= 30) {
              moveResult = result;
              pendingMoveUris.clear();
              pendingMoveUris.addAll(uris);
              pendingMoveDest = finalDest;
              startIntentSenderForResult(
                  MediaStore.createWriteRequest(getContentResolver(), uris).getIntentSender(),
                  83,
                  null,
                  0,
                  0,
                  0);
            } else {
              legacyMoveQueue.clear();
              legacyMoveQueue.addAll(uris);
              legacyMoveDest = finalDest;
              moveResult = result;
              moveLegacy();
            }
          } catch (Exception e) {
            moveResult = null;
            pendingMoveUris.clear();
            pendingMoveDest = "";
            result.error("move", "Gagal memindahkan berkas.", null);
          }
        });
  }

  private boolean canAuthenticateDevice() {
    KeyguardManager km = getSystemService(KeyguardManager.class);
    if (km != null && km.isDeviceSecure()) return true;
    if (Build.VERSION.SDK_INT >= 30) {
      BiometricManager bm = getSystemService(BiometricManager.class);
      if (bm != null) {
        return bm.canAuthenticate(
                BiometricManager.Authenticators.BIOMETRIC_WEAK
                    | BiometricManager.Authenticators.DEVICE_CREDENTIAL)
            == BiometricManager.BIOMETRIC_SUCCESS;
      }
    }
    return false;
  }

  @SuppressWarnings("deprecation")
  private void handleAuthenticate(MethodCall call, MethodChannel.Result result) {
    if (!canAuthenticateDevice()) {
      result.error(
          "not_enrolled",
          "Aktifkan kunci layar atau biometrik di Pengaturan HP terlebih dahulu.",
          null);
      return;
    }
    String title = call.argument("title");
    String subtitle = call.argument("subtitle");
    runOnUiThread(
        () -> {
          try {
            BiometricPrompt.Builder builder =
                new BiometricPrompt.Builder(this)
                    .setTitle(title == null || title.isEmpty() ? "Verifikasi identitas" : title);
            if (subtitle != null && !subtitle.isEmpty()) builder.setSubtitle(subtitle);
            if (Build.VERSION.SDK_INT >= 30) {
              builder.setAllowedAuthenticators(
                  BiometricManager.Authenticators.BIOMETRIC_STRONG
                      | BiometricManager.Authenticators.BIOMETRIC_WEAK
                      | BiometricManager.Authenticators.DEVICE_CREDENTIAL);
            } else {
              builder.setDeviceCredentialAllowed(true);
            }
            final boolean[] replied = {false};
            CancellationSignal cancel = new CancellationSignal();
            builder
                .build()
                .authenticate(
                    cancel,
                    getMainExecutor(),
                    new BiometricPrompt.AuthenticationCallback() {
                      @Override
                      public void onAuthenticationSucceeded(
                          BiometricPrompt.AuthenticationResult res) {
                        if (!replied[0]) {
                          replied[0] = true;
                          result.success(true);
                        }
                      }

                      @Override
                      public void onAuthenticationError(int errorCode, CharSequence errString) {
                        if (!replied[0]) {
                          replied[0] = true;
                          result.success(false);
                        }
                      }
                    });
          } catch (Exception e) {
            result.error("auth", "Autentikasi gagal dimulai.", null);
          }
        });
  }

  private void handleShareApp(MethodCall call, MethodChannel.Result result) {
    String text = call.argument("text");
    if (text == null || text.isEmpty()) {
      result.error("args", "Teks kosong.", null);
      return;
    }
    try {
      Intent send =
          new Intent(Intent.ACTION_SEND)
              .setType("text/plain")
              .putExtra(Intent.EXTRA_TEXT, text);
      startActivity(Intent.createChooser(send, "Bagikan Gapix"));
      result.success(null);
    } catch (Exception e) {
      result.error("share", "Tidak dapat membuka menu bagikan.", null);
    }
  }

  private void handleCopyImage(MethodCall call, MethodChannel.Result result) {
    String id = call.argument("id");
    Media m = id == null ? null : files.get(id);
    if (m == null || (m.type != null && m.type.startsWith("video/"))) {
      result.error("missing", "Gambar tidak ditemukan.", null);
      return;
    }
    ClipboardManager cm = getSystemService(ClipboardManager.class);
    if (cm == null) {
      result.success(false);
      return;
    }
    imagePool.execute(
        () -> {
          try {
            File dir = new File(getCacheDir(), "clipboard");
            if (!dir.exists()) dir.mkdirs();
            String safeName =
                m.name == null ? "gapix_copy.jpg" : m.name.replaceAll("[^a-zA-Z0-9._-]", "_");
            File target = new File(dir, safeName);
            try (InputStream in = getContentResolver().openInputStream(m.uri);
                OutputStream out = new FileOutputStream(target)) {
              if (in == null) throw new IllegalStateException("Gagal membaca gambar.");
              byte[] buf = new byte[32768];
              int n;
              while ((n = in.read(buf)) >= 0) out.write(buf, 0, n);
            }
            Uri shareUri =
                FileProvider.getUriForFile(this, getPackageName() + ".fileprovider", target);
            h.post(
                () -> {
                  try {
                    cm.setPrimaryClip(ClipData.newUri(getContentResolver(), m.name, shareUri));
                    result.success(true);
                  } catch (Exception ex) {
                    result.error("clip", "Gagal menyalin gambar ke clipboard.", null);
                  }
                });
          } catch (Exception e) {
            h.post(() -> result.error("clip", e.getMessage(), null));
          }
        });
  }

  private void handleCaptureVideoFrame(MethodCall call, MethodChannel.Result result) {
    String id = call.argument("id");
    Number posNum = call.argument("positionMs");
    long posMs = posNum == null ? 0L : Math.max(0L, posNum.longValue());
    Media m = id == null ? null : files.get(id);
    if (m == null) {
      result.error("missing", "Video tidak ditemukan.", null);
      return;
    }
    imagePool.execute(
        () -> {
          MediaMetadataRetriever r = new MediaMetadataRetriever();
          Uri outUri = null;
          Bitmap frame = null;
          try {
            r.setDataSource(this, m.uri);
            frame = r.getFrameAtTime(posMs * 1000L, MediaMetadataRetriever.OPTION_CLOSEST);
            if (frame == null) {
              frame = r.getFrameAtTime(posMs * 1000L, MediaMetadataRetriever.OPTION_CLOSEST_SYNC);
            }
            if (frame == null) throw new IllegalStateException("Gagal mengambil frame video.");
            String name = "Gapix_Frame_" + System.currentTimeMillis() + ".jpg";
            String album = "Pictures/Gapix/";
            ContentResolver cr = getContentResolver();
            ContentValues v = new ContentValues();
            v.put(MediaStore.MediaColumns.DISPLAY_NAME, name);
            v.put(MediaStore.MediaColumns.MIME_TYPE, "image/jpeg");
            v.put(MediaStore.MediaColumns.RELATIVE_PATH, album);
            v.put(MediaStore.MediaColumns.IS_PENDING, 1);
            outUri =
                Objects.requireNonNull(cr.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, v));
            try (OutputStream os = Objects.requireNonNull(cr.openOutputStream(outUri, "w"))) {
              if (!frame.compress(Bitmap.CompressFormat.JPEG, 96, os)) {
                throw new IllegalStateException("Gagal mengodekan frame JPEG.");
              }
              os.flush();
            }
            v.clear();
            v.put(MediaStore.MediaColumns.IS_PENDING, 0);
            if (cr.update(outUri, v, null, null) != 1) {
              throw new IllegalStateException("Gagal menyimpan frame.");
            }
            Uri saved = outUri;
            outUri = null;
            String json =
                new JSONObject()
                    .put("uri", saved.toString())
                    .put("name", name)
                    .put("album", album)
                    .toString();
            h.post(() -> result.success(json));
          } catch (Exception e) {
            if (outUri != null) {
              try {
                getContentResolver().delete(outUri, null, null);
              } catch (Exception ignored) {
              }
            }
            h.post(() -> result.error("capture", e.getMessage(), null));
          } finally {
            if (frame != null) frame.recycle();
            try {
              r.release();
            } catch (Exception ignored) {
            }
          }
        });
  }

  private static boolean isMp4Brand(byte[] data, int offset) {
    if (offset + 4 > data.length) return false;
    String b = new String(data, offset, 4, java.nio.charset.StandardCharsets.US_ASCII);
    return b.equals("mp41")
        || b.equals("mp42")
        || b.equals("isom")
        || b.equals("M4V ")
        || b.equals("avc1")
        || b.equals("MSNV")
        || b.equals("qt  ");
  }

  private void handleExtractMotionVideo(MethodCall call, MethodChannel.Result result) {
    String id = call.argument("id");
    Media m = id == null ? null : files.get(id);
    if (m == null || (m.type != null && !m.type.equals("image/jpeg") && !m.type.equals("image/jpg"))) {
      result.success(null);
      return;
    }
    imagePool.execute(
        () -> {
          try {
            File dir = new File(getCacheDir(), "motion");
            if (!dir.exists()) dir.mkdirs();
            File cached = new File(dir, m.id + ".mp4");
            if (cached.exists() && cached.length() > 1024) {
              h.post(() -> result.success(cached.getAbsolutePath()));
              return;
            }
            if (m.size > 24 * 1024 * 1024L || m.size < 4096L) {
              h.post(() -> result.success(null));
              return;
            }
            byte[] all;
            try (InputStream in = getContentResolver().openInputStream(m.uri)) {
              if (in == null) {
                h.post(() -> result.success(null));
                return;
              }
              ByteArrayOutputStream bos = new ByteArrayOutputStream();
              byte[] buf = new byte[32768];
              int n;
              while ((n = in.read(buf)) >= 0) {
                bos.write(buf, 0, n);
                if (bos.size() > 24 * 1024 * 1024) {
                  h.post(() -> result.success(null));
                  return;
                }
              }
              all = bos.toByteArray();
            }
            int found = -1;
            for (int i = 1024; i < all.length - 16; i++) {
              if (all[i] == 0
                  && all[i + 1] == 0
                  && all[i + 2] == 0
                  && (all[i + 3] >= 16 && all[i + 3] <= 64)
                  && all[i + 4] == 'f'
                  && all[i + 5] == 't'
                  && all[i + 6] == 'y'
                  && all[i + 7] == 'p'
                  && isMp4Brand(all, i + 8)) {
                found = i;
                break;
              }
            }
            if (found < 0 || all.length - found < 2048) {
              h.post(() -> result.success(null));
              return;
            }
            try (OutputStream out = new FileOutputStream(cached)) {
              out.write(all, found, all.length - found);
            }
            h.post(() -> result.success(cached.getAbsolutePath()));
          } catch (Exception e) {
            h.post(() -> result.success(null));
          }
        });
  }

  private void handleOpenUrl(MethodCall call, MethodChannel.Result result) {
    String url = call.argument("url");
    if (url == null || !url.startsWith("https://")) {
      result.error("url", "Hanya tautan HTTPS yang diizinkan.", null);
      return;
    }
    try {
      startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse(url)));
      result.success(null);
    } catch (Exception e) {
      result.error("open", "Tidak ada browser untuk membuka tautan.", null);
    }
  }

  // ---------- Aksi: bagikan, edit, hapus, dll ----------

  private void deleteLegacy() {
    ContentResolver cr = getContentResolver();
    while (!legacyQueue.isEmpty()) {
      Uri u = legacyQueue.peek();
      try {
        cr.delete(u, null, null);
        legacyQueue.poll();
      } catch (RecoverableSecurityException e) {
        try {
          startIntentSenderForResult(e.getUserAction().getActionIntent().getIntentSender(), 82, null, 0, 0, 0);
          return;
        } catch (Exception ex) {
          break;
        }
      } catch (Exception e) {
        legacyQueue.poll();
      }
    }
    boolean ok = legacyQueue.isEmpty();
    legacyQueue.clear();
    if (legacyResult != null) legacyResult.success(ok);
    legacyResult = null;
  }

  private void handleAction(MethodCall call, MethodChannel.Result result) {
    String op = call.argument("op");
    List<String> ids = call.argument("ids");
    if (op == null || ids == null || ids.isEmpty()) {
      result.error("size", "Pilih 1 sampai 400 item.", null);
      return;
    }
    ArrayList<Uri> uris = new ArrayList<>();
    Media one = null;
    for (String id : ids) {
      Media m = files.get(id);
      if (m != null) {
        uris.add(m.uri);
        one = m;
      }
    }
    if (one == null || uris.size() > 400) {
      result.error("size", "Pilih 1 sampai 400 item.", null);
      return;
    }
    String type = one.type;
    runOnUiThread(
        () -> {
          try {
            switch (op) {
              case "trash":
              case "delete":
                if (Build.VERSION.SDK_INT >= 30) {
                  trashResult = result;
                  startIntentSenderForResult(
                      MediaStore.createTrashRequest(getContentResolver(), uris, true).getIntentSender(),
                      81, null, 0, 0, 0);
                } else {
                  legacyQueue.clear();
                  legacyQueue.addAll(uris);
                  legacyResult = result;
                  deleteLegacy();
                }
                return;
              case "video":
                startActivity(
                    new Intent(Intent.ACTION_VIEW)
                        .setDataAndType(uris.get(0), type)
                        .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION));
                break;
              case "open_with":
                startActivity(
                    Intent.createChooser(
                        new Intent(Intent.ACTION_VIEW)
                            .setDataAndType(uris.get(0), type)
                            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION),
                        "Buka dengan"));
                break;
              case "edit":
                startActivity(
                    Intent.createChooser(
                        new Intent(Intent.ACTION_EDIT)
                            .setDataAndType(uris.get(0), type)
                            .addFlags(
                                Intent.FLAG_GRANT_READ_URI_PERMISSION
                                    | Intent.FLAG_GRANT_WRITE_URI_PERMISSION),
                        "Edit dengan"));
                break;
              case "wallpaper":
                startActivity(
                    Intent.createChooser(
                        new Intent(Intent.ACTION_ATTACH_DATA)
                            .setDataAndType(uris.get(0), type)
                            .putExtra("mimeType", type)
                            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION),
                        "Jadikan wallpaper"));
                break;
              case "send":
                Intent i =
                    new Intent(uris.size() == 1 ? Intent.ACTION_SEND : Intent.ACTION_SEND_MULTIPLE)
                        .setType(uris.size() == 1 ? type : "*/*")
                        .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
                if (uris.size() == 1) i.putExtra(Intent.EXTRA_STREAM, uris.get(0));
                else i.putParcelableArrayListExtra(Intent.EXTRA_STREAM, uris);
                startActivity(Intent.createChooser(i, "Bagikan media"));
                break;
              default:
                result.error("op", "Aksi tidak dikenal", null);
                return;
            }
            result.success(true);
          } catch (Exception e) {
            trashResult = null;
            legacyResult = null;
            result.error("external", "Tidak ada aplikasi yang dapat menangani aksi ini.", null);
          }
        });
  }

  // ---------- Izin ----------

  private MethodChannel.Result mediaPermissionResult;
  private MethodChannel.Result kindPermissionResult;

  private void requestMedia(MethodChannel.Result result) {
    if (mediaPermissionResult != null) {
      result.error("busy", "Permintaan izin masih berlangsung.", null);
      return;
    }
    boolean asked = getPreferences(0).getBoolean("asked", false);
    boolean canRetry = false;
    for (String permission : perms) {
      canRetry |= shouldShowRequestPermissionRationale(permission);
    }
    // A fresh install and a permanently refused permission both return false.
    // Only fall back to Settings after a previous request, never on first launch.
    if (full() || (asked && !allowed() && !canRetry)) {
      openAppSettings();
      result.success(null);
      return;
    }
    mediaPermissionResult = result;
    try {
      requestPermissions(perms, 2);
    } catch (RuntimeException ex) {
      mediaPermissionResult = null;
      result.error("permission", "Dialog izin tidak dapat dibuka.", null);
    }
  }

  @Override
  public void onRequestPermissionsResult(int code, String[] permissions, int[] grants) {
    super.onRequestPermissionsResult(code, permissions, grants);
    if (code == 2) {
      if (grants.length > 0) getPreferences(0).edit().putBoolean("asked", true).apply();
      MethodChannel.Result result = mediaPermissionResult;
      mediaPermissionResult = null;
      if (result != null) result.success(null);
    } else if (code == 3) {
      MethodChannel.Result result = kindPermissionResult;
      kindPermissionResult = null;
      if (result != null) result.success(null);
    }
  }

  void openAppSettings() {
    startActivity(
        new Intent(
            android.provider.Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
            Uri.parse("package:" + getPackageName())));
  }

  void requestKind(String kind, MethodChannel.Result result) {
    String p = kind.equals("location") ? ACCESS_MEDIA_LOCATION : POST_NOTIFICATIONS;
    if (kind.equals("notifications") && Build.VERSION.SDK_INT < 33) {
      startActivity(
          new Intent(android.provider.Settings.ACTION_APP_NOTIFICATION_SETTINGS)
              .putExtra(android.provider.Settings.EXTRA_APP_PACKAGE, getPackageName()));
      result.success(null);
      return;
    }
    String key = "asked_" + kind;
    if (has(p) || (getPreferences(0).getBoolean(key, false) && !shouldShowRequestPermissionRationale(p))) {
      openAppSettings();
      result.success(null);
      return;
    }
    if (kindPermissionResult != null) {
      result.error("busy", "Permintaan izin masih berlangsung.", null);
      return;
    }
    kindPermissionResult = result;
    getPreferences(0).edit().putBoolean(key, true).apply();
    try {
      requestPermissions(new String[] {p}, 3);
    } catch (RuntimeException ex) {
      kindPermissionResult = null;
      result.error("permission", "Dialog izin tidak dapat dibuka.", null);
    }
  }

  @Override
  protected void onResume() {
    super.onResume();
    active = true;
    tick.run();
  }

  @Override
  protected void onPause() {
    active = false;
    h.removeCallbacks(tick);
    super.onPause();
  }

  private void clearDir(File dir) {
    if (dir == null || !dir.exists()) return;
    File[] children = dir.listFiles();
    if (children == null) return;
    for (File f : children) {
      if (f.isDirectory()) clearDir(f);
      else f.delete();
    }
  }

  @Override
  protected void onDestroy() {
    clearDir(new File(getCacheDir(), "clipboard"));
    reader.shutdownNow();
    imagePool.shutdownNow();
    super.onDestroy();
  }

  Runnable tick =
      new Runnable() {
        public void run() {
          Approval a = pending;
          if (a != null && !a.launched && waiting == null && active) {
            a.launched = true;
            waiting = a;
            try {
              startIntentSenderForResult(a.prompt.getIntentSender(), 80, null, 0, 0, 0);
            } catch (Exception e) {
              a.latch.countDown();
              waiting = null;
            }
          }
          h.postDelayed(this, 450);
        }
      };
}
