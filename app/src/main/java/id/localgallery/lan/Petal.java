package id.localgallery.lan;

import android.animation.*;
import android.graphics.*;
import android.net.Uri;
import android.view.*;
import com.facebook.react.uimanager.*;
import com.facebook.react.uimanager.annotations.ReactProp;
import java.util.concurrent.*;

public class Petal extends View {
  static final ExecutorService pool = Executors.newFixedThreadPool(4);
  static final android.util.LruCache<String, Bitmap> cache =
      new android.util.LruCache<String, Bitmap>(24000000) {
        protected int sizeOf(String key, Bitmap b) {
          return b.getByteCount();
        }
      };
  String src;
  Bitmap image;
  float progress;
  ValueAnimator animator;
  final Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG | Paint.FILTER_BITMAP_FLAG);
  final Path mask = new Path();
  final RectF bounds = new RectF();

  Petal(ThemedReactContext context) {
    super(context);
  }

  void load(String key) {
    src = key;
    image = key == null ? null : cache.get(key);
    invalidate();
    if (image != null || key == null) return;
    android.content.ContentResolver resolver = getContext().getContentResolver();
    pool.execute(
        () -> {
          try {
            Bitmap b = Media.thumb(resolver, Uri.parse(key), 400);
            cache.put(key, b);
            post(
                () -> {
                  if (key.equals(src)) {
                    image = b;
                    invalidate();
                  }
                });
          } catch (Exception ignored) {
          }
        });
  }

  void mark(boolean on) {
    if (animator != null) animator.cancel();
    if (on) performHapticFeedback(HapticFeedbackConstants.CLOCK_TICK);
    animator = ValueAnimator.ofFloat(progress, on ? 1f : 0f);
    animator.setDuration(260);
    animator.setInterpolator(new android.view.animation.PathInterpolator(.18f, .88f, .24f, 1f));
    animator.addUpdateListener(
        v -> {
          progress = (float) v.getAnimatedValue();
          invalidate();
        });
    animator.start();
  }

  protected void onDraw(Canvas c) {
    int w = getWidth(), h = getHeight();
    float r = Math.min(w, h) * .5f;
    if (progress > 0) {
      c.drawColor(0xffbda2ff);
      mask.reset();
      for (int i = 0; i < 160; i++) {
        double a = i * Math.PI / 80, x = Math.cos(a), y = Math.sin(a);
        double t =
            r
                * ((1 - progress) / Math.max(Math.abs(x), Math.abs(y))
                    + progress * (.79 + .063 * Math.cos(10 * a)));
        float px = (float) (w * .5 + x * t), py = (float) (h * .5 + y * t);
        if (i == 0) mask.moveTo(px, py);
        else mask.lineTo(px, py);
      }
      mask.close();
      c.save();
      c.clipPath(mask);
    }
    if (image != null) {
      float k =
          Math.max((float) w / image.getWidth(), (float) h / image.getHeight())
              * (1 - .10f * progress);
      float dx = (w - image.getWidth() * k) / 2, dy = (h - image.getHeight() * k) / 2;
      bounds.set(dx, dy, w - dx, h - dy);
      c.drawBitmap(image, null, bounds, paint);
    } else c.drawColor(0xff352747);
    if (progress > 0) c.restore();
  }

  public static class Manager extends SimpleViewManager<Petal> {
    public String getName() {
      return "GapixPetal";
    }

    protected Petal createViewInstance(ThemedReactContext c) {
      return new Petal(c);
    }

    @ReactProp(name = "sourceUri")
    public void uri(Petal v, String src) {
      v.load(src);
    }

    @ReactProp(name = "marked")
    public void selected(Petal v, boolean on) {
      v.mark(on);
    }
  }
}
