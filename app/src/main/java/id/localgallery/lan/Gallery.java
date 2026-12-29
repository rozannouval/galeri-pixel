package id.localgallery.lan;

import android.content.*;
import android.graphics.*;
import android.net.Uri;
import android.util.Base64;
import com.facebook.react.bridge.*;
import com.google.zxing.*;
import com.google.zxing.common.BitMatrix;
import java.util.*;
import java.util.concurrent.*;
import org.json.*;

public class Gallery extends ReactContextBaseJavaModule {
  final ExecutorService worker = Executors.newSingleThreadExecutor();
  volatile Map<String, Media> files = Collections.emptyMap();
  String last = "", qr = "";

  Gallery(ReactApplicationContext c) {
    super(c);
  }

  public String getName() {
    return "Gallery";
  }

  public void invalidate() {
    worker.shutdownNow();
    super.invalidate();
  }

  @ReactMethod
  public void read(Promise p) {
    Main a = (Main) getCurrentActivity();
    if (a == null || a.perms == null) {
      p.reject("wait", "Buka aplikasi kembali");
      return;
    }
    worker.execute(
        () -> {
          try {
            JSONArray rows = new JSONArray();
            Map<String, Media> map = new HashMap<>();
            if (a.allowed())
              for (Media m : Media.read(a)) {
                map.put(m.id, m);
                rows.put(
                    new JSONArray()
                        .put(m.id)
                        .put(m.name)
                        .put(m.type)
                        .put(m.date)
                        .put(m.album)
                        .put(m.uri.toString())
                        .put(m.duration));
              }
            files = map;
            p.resolve(
                new JSONObject()
                    .put("rows", rows)
                    .put("allowed", a.allowed())
                    .put("full", a.full())
                    .toString());
          } catch (Exception e) {
            p.reject("read", e);
          }
        });
  }

  @ReactMethod
  public void permission() {
    Main a = (Main) getCurrentActivity();
    if (a != null) a.runOnUiThread(a::permissions);
  }

  @ReactMethod
  public void server(boolean start, boolean edit) {
    Main a = (Main) getCurrentActivity();
    if (a == null) return;
    Intent i = new Intent(a, Share.class).putExtra("edit", edit);
    if (start && a.allowed()) a.startForegroundService(i);
    else a.stopService(i);
  }

  @ReactMethod
  public void session(Promise p) {
    try {
      String direct = Share.direct;
      if (!last.equals(direct)) {
        last = direct;
        qr = "";
        if (!direct.isEmpty()) {
          BitMatrix m = new MultiFormatWriter().encode(direct, BarcodeFormat.QR_CODE, 360, 360);
          int[] pixels = new int[360 * 360];
          for (int y = 0; y < 360; y++)
            for (int x = 0; x < 360; x++)
              pixels[y * 360 + x] = m.get(x, y) ? 0xff160922 : Color.WHITE;
          Bitmap b = Bitmap.createBitmap(pixels, 360, 360, Bitmap.Config.ARGB_8888);
          java.io.ByteArrayOutputStream out = new java.io.ByteArrayOutputStream();
          b.compress(Bitmap.CompressFormat.PNG, 100, out);
          qr = "data:image/png;base64," + Base64.encodeToString(out.toByteArray(), Base64.NO_WRAP);
        }
      }
      p.resolve(
          new JSONObject()
              .put("url", Share.status)
              .put("pin", Share.pin)
              .put("direct", direct)
              .put("qr", qr)
              .put("write", Share.writable)
              .toString());
    } catch (Exception e) {
      p.reject("session", e);
    }
  }

  @ReactMethod
  public void action(String op, ReadableArray ids, Promise p) {
    Main a = (Main) getCurrentActivity();
    if (a == null) {
      p.reject("activity", "Buka Gapix");
      return;
    }
    ArrayList<Uri> uris = new ArrayList<>();
    Media one = null;
    for (int i = 0; i < ids.size(); i++) {
      Media m = files.get(ids.getString(i));
      if (m != null) {
        uris.add(m.uri);
        one = m;
      }
    }
    if (one == null || uris.size() > 400) {
      p.reject("size", "Pilih 1 sampai 400 item.");
      return;
    }
    String type = one.type;
    a.runOnUiThread(
        () -> {
          try {
            if (op.equals("trash") && android.os.Build.VERSION.SDK_INT >= 30) {
              a.startIntentSenderForResult(
                  android.provider.MediaStore.createTrashRequest(a.getContentResolver(), uris, true)
                      .getIntentSender(),
                  81,
                  null,
                  0,
                  0,
                  0);
            } else if (op.equals("video"))
              a.startActivity(
                  new Intent(Intent.ACTION_VIEW)
                      .setDataAndType(uris.get(0), type)
                      .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION));
            else if (op.equals("send")) {
              Intent i =
                  new Intent(uris.size() == 1 ? Intent.ACTION_SEND : Intent.ACTION_SEND_MULTIPLE)
                      .setType(uris.size() == 1 ? type : "*/*")
                      .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
              if (uris.size() == 1) i.putExtra(Intent.EXTRA_STREAM, uris.get(0));
              else i.putParcelableArrayListExtra(Intent.EXTRA_STREAM, uris);
              a.startActivity(Intent.createChooser(i, "Bagikan media"));
            }
            p.resolve(true);
          } catch (Exception e) {
            p.reject("external", "Tidak ada aplikasi yang dapat membuka file ini.");
          }
        });
  }
}
