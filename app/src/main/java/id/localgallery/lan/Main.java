package id.localgallery.lan;

import static android.Manifest.permission.*;

import android.app.*;
import android.content.*;
import android.graphics.*;
import android.graphics.drawable.*;
import android.net.Uri;
import android.os.*;
import android.util.*;
import android.view.*;
import android.widget.*;
import com.google.zxing.*;
import java.text.*;
import java.util.*;
import java.util.concurrent.*;

public class Main extends com.facebook.react.ReactActivity {
  protected String getMainComponentName() {
    return "Gapix";
  }

  final Handler h = new Handler(Looper.getMainLooper());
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

  public void onActivityResult(int r, int c, Intent i) {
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
    for (String p : perms) if (has(p)) return true;
    return false;
  }

  public void onCreate(Bundle b) {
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

  void ask() {
    getPreferences(0).edit().putBoolean("asked", true).apply();
    requestPermissions(perms, 2);
  }

  void permissions() {
    if (!allowed() && !shouldShowRequestPermissionRationale(perms[0]))
      startActivity(
          new Intent(
              android.provider.Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
              Uri.parse("package:" + getPackageName())));
    else ask();
  }

  protected void onResume() {
    super.onResume();
    active = true;
    tick.run();
  }

  protected void onPause() {
    active = false;
    h.removeCallbacks(tick);
    super.onPause();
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
