package id.localgallery.lan;

import static android.Manifest.permission.*;

import android.app.*;
import android.content.*;
import android.graphics.*;
import android.net.Uri;
import android.os.*;
import android.provider.MediaStore;
import android.util.*;
import androidx.annotation.NonNull;
import com.google.zxing.*;
import com.google.zxing.common.BitMatrix;
import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import java.io.ByteArrayOutputStream;
import java.util.*;
import java.util.concurrent.*;
import org.json.*;

public class Main extends FlutterActivity {
  private static final String CHANNEL = "id.localgallery.lan/gallery";

  final Handler h = new Handler(Looper.getMainLooper());
  final ExecutorService reader = Executors.newSingleThreadExecutor();
  final ExecutorService imagePool = Executors.newFixedThreadPool(4);
  final LruCache<String, byte[]> thumbCache =
      new LruCache<String, byte[]>(24 * 1024 * 1024) {
        @Override
        protected int sizeOf(String key, byte[] val) {
          return val.length;
        }
      };

  volatile Map<String, Media> files = Collections.emptyMap();
  String lastDirect = "", cachedQr = "";
  boolean active;
  String[] perms;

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
    if (r == 80 && waiting != null) {
      waiting.ok = c == RESULT_OK;
      waiting.latch.countDown();
      waiting = null;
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

    if (!allowed() && !getPreferences(0).getBoolean("asked", false)) ask();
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
      case "permission":
        runOnUiThread(this::permissions);
        result.success(null);
        break;
      case "server":
        boolean start = Boolean.TRUE.equals(call.argument("start"));
        boolean edit = Boolean.TRUE.equals(call.argument("edit"));
        Intent svc = new Intent(this, Share.class).putExtra("edit", edit);
        if (start && allowed()) startForegroundService(svc);
        else stopService(svc);
        result.success(null);
        break;
      case "session":
        handleSession(result);
        break;
      case "action":
        handleAction(call, result);
        break;
      default:
        result.notImplemented();
        break;
    }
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
                        .put(m.size));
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
    int maxSide = maxSideArg != null ? Math.max(512, Math.min(4096, maxSideArg)) : 2048;
    Media m = id == null ? null : files.get(id);
    if (m == null) {
      result.error("missing", "Media tidak ditemukan", null);
      return;
    }
    ContentResolver cr = getContentResolver();
    Uri uri = m.uri;
    imagePool.execute(
        () -> {
          try {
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
              .toString();
      result.success(payload);
    } catch (Exception e) {
      result.error("session", e.getMessage(), null);
    }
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
            if ("trash".equals(op) && Build.VERSION.SDK_INT >= 30) {
              startIntentSenderForResult(
                  MediaStore.createTrashRequest(getContentResolver(), uris, true).getIntentSender(),
                  81,
                  null,
                  0,
                  0,
                  0);
            } else if ("video".equals(op)) {
              startActivity(
                  new Intent(Intent.ACTION_VIEW)
                      .setDataAndType(uris.get(0), type)
                      .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION));
            } else if ("send".equals(op)) {
              Intent i =
                  new Intent(uris.size() == 1 ? Intent.ACTION_SEND : Intent.ACTION_SEND_MULTIPLE)
                      .setType(uris.size() == 1 ? type : "*/*")
                      .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
              if (uris.size() == 1) i.putExtra(Intent.EXTRA_STREAM, uris.get(0));
              else i.putParcelableArrayListExtra(Intent.EXTRA_STREAM, uris);
              startActivity(Intent.createChooser(i, "Bagikan media"));
            }
            result.success(true);
          } catch (Exception e) {
            result.error("external", "Tidak ada aplikasi yang dapat membuka file ini.", null);
          }
        });
  }

  void ask() {
    getPreferences(0).edit().putBoolean("asked", true).apply();
    requestPermissions(perms, 2);
  }

  void permissions() {
    if (!allowed() && !shouldShowRequestPermissionRationale(perms[0])) {
      startActivity(
          new Intent(
              android.provider.Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
              Uri.parse("package:" + getPackageName())));
    } else {
      ask();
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

  @Override
  protected void onDestroy() {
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
