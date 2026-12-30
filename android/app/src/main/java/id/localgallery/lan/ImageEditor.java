package id.localgallery.lan;

import android.content.ContentResolver;
import android.content.ContentValues;
import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.ColorMatrix;
import android.graphics.ColorMatrixColorFilter;
import android.graphics.ImageDecoder;
import android.graphics.Matrix;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.RadialGradient;
import android.graphics.Rect;
import android.graphics.Shader;
import android.net.Uri;
import android.provider.MediaStore;
import android.util.Size;
import java.io.OutputStream;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;
import org.json.JSONObject;

/** Renders edits onto the original full-resolution image and saves a new MediaStore copy. */
final class ImageEditor {
  private static final int MAX_SIDE = 4096;

  private ImageEditor() {}

  static double straightenScale(int width, int height, double degrees) {
    double rad = Math.abs(Math.toRadians(degrees));
    double c = Math.cos(rad);
    double s = Math.sin(rad);
    double w = Math.max(1, width);
    double h = Math.max(1, height);
    return Math.max((w * c + h * s) / w, (w * s + h * c) / h);
  }

  private static double asDouble(Object v, double fallback) {
    if (v instanceof Number) return ((Number) v).doubleValue();
    return fallback;
  }

  private static int asInt(Object v, int fallback) {
    if (v instanceof Number) return ((Number) v).intValue();
    return fallback;
  }

  private static boolean asBool(Object v) {
    return Boolean.TRUE.equals(v);
  }

  private static String buildFileName(String originalName) {
    String stem = originalName == null ? "foto" : originalName;
    int dot = stem.lastIndexOf('.');
    if (dot > 0) stem = stem.substring(0, dot);
    stem = stem.replaceAll("[/\\\\:*?\"<>|]", "_").trim();
    if (stem.isEmpty()) stem = "foto";
    if (stem.length() > 64) stem = stem.substring(0, 64);
    String stamp = new SimpleDateFormat("yyyyMMdd_HHmmss", Locale.US).format(new Date());
    return stem + "_edit_" + stamp + ".jpg";
  }

  /** Fast 3-pass separable box blur approximating a smooth Gaussian blur. */
  private static Bitmap blurBitmap(Bitmap src, double strength) {
    int origW = src.getWidth();
    int origH = src.getHeight();
    int maxWork = 960;
    float scale = Math.min(1f, (float) maxWork / Math.max(origW, origH));
    int w = Math.max(16, Math.round(origW * scale));
    int h = Math.max(16, Math.round(origH * scale));
    Bitmap work =
        (w != origW || h != origH)
            ? Bitmap.createScaledBitmap(src, w, h, true)
            : src.copy(Bitmap.Config.ARGB_8888, true);
    int radius = Math.max(2, Math.min(28, (int) Math.round(strength * 24.0)));
    int[] pix = new int[w * h];
    int[] tmp = new int[w * h];
    work.getPixels(pix, 0, w, 0, 0, w, h);
    int win = radius * 2 + 1;
    for (int pass = 0; pass < 3; pass++) {
      // Horizontal pass
      for (int y = 0; y < h; y++) {
        int rowOff = y * w;
        int rSum = 0, gSum = 0, bSum = 0;
        for (int i = -radius; i <= radius; i++) {
          int c = pix[rowOff + Math.max(0, Math.min(w - 1, i))];
          rSum += (c >> 16) & 0xFF;
          gSum += (c >> 8) & 0xFF;
          bSum += c & 0xFF;
        }
        for (int x = 0; x < w; x++) {
          tmp[rowOff + x] =
              0xFF000000 | ((rSum / win) << 16) | ((gSum / win) << 8) | (bSum / win);
          int addX = Math.min(w - 1, x + radius + 1);
          int remX = Math.max(0, x - radius);
          int cAdd = pix[rowOff + addX];
          int cRem = pix[rowOff + remX];
          rSum += ((cAdd >> 16) & 0xFF) - ((cRem >> 16) & 0xFF);
          gSum += ((cAdd >> 8) & 0xFF) - ((cRem >> 8) & 0xFF);
          bSum += (cAdd & 0xFF) - (cRem & 0xFF);
        }
      }
      // Vertical pass
      for (int x = 0; x < w; x++) {
        int rSum = 0, gSum = 0, bSum = 0;
        for (int i = -radius; i <= radius; i++) {
          int c = tmp[Math.max(0, Math.min(h - 1, i)) * w + x];
          rSum += (c >> 16) & 0xFF;
          gSum += (c >> 8) & 0xFF;
          bSum += c & 0xFF;
        }
        for (int y = 0; y < h; y++) {
          pix[y * w + x] =
              0xFF000000 | ((rSum / win) << 16) | ((gSum / win) << 8) | (bSum / win);
          int addY = Math.min(h - 1, y + radius + 1);
          int remY = Math.max(0, y - radius);
          int cAdd = tmp[addY * w + x];
          int cRem = tmp[remY * w + x];
          rSum += ((cAdd >> 16) & 0xFF) - ((cRem >> 16) & 0xFF);
          gSum += ((cAdd >> 8) & 0xFF) - ((cRem >> 8) & 0xFF);
          bSum += (cAdd & 0xFF) - (cRem & 0xFF);
        }
      }
    }
    work.setPixels(pix, 0, w, 0, 0, w, h);
    if (w != origW || h != origH) {
      Bitmap scaled = Bitmap.createScaledBitmap(work, origW, origH, true);
      work.recycle();
      return scaled;
    }
    return work;
  }

  @SuppressWarnings("unchecked")
  static String saveEdited(Context ctx, Media m, Map<String, Object> args) throws Exception {
    ContentResolver cr = ctx.getContentResolver();
    Bitmap src = null;
    Bitmap base = null;
    Bitmap geo = null;
    Bitmap out = null;
    Uri outUri = null;
    try {
      byte[] collage = (byte[])args.get("collage");
      src = collage != null ? BitmapFactory.decodeByteArray(collage,0,collage.length) :
          ImageDecoder.decodeBitmap(
              ImageDecoder.createSource(cr, m.uri),
              (decoder, info, source) -> {
                Size sz = info.getSize();
                int longest = Math.max(sz.getWidth(), sz.getHeight());
                if (longest > MAX_SIDE) {
                  float scale = (float) MAX_SIDE / longest;
                  decoder.setTargetSize(
                      Math.max(1, Math.round(sz.getWidth() * scale)),
                      Math.max(1, Math.round(sz.getHeight() * scale)));
                }
                decoder.setAllocator(ImageDecoder.ALLOCATOR_SOFTWARE);
              });

      boolean flipH = asBool(args.get("flipH"));
      int rotateTurns = ((asInt(args.get("rotateTurns"), 0) % 4) + 4) % 4;
      double straighten = asDouble(args.get("straighten"), 0.0);

      Matrix baseMatrix = new Matrix();
      if (flipH) {
        baseMatrix.postScale(-1f, 1f, src.getWidth() / 2f, src.getHeight() / 2f);
      }
      if (rotateTurns != 0) {
        baseMatrix.postRotate(rotateTurns * 90f);
      }
      if (flipH || rotateTurns != 0) {
        base = Bitmap.createBitmap(src, 0, 0, src.getWidth(), src.getHeight(), baseMatrix, true);
        if (base != src) {
          src.recycle();
          src = null;
        }
      } else {
        base = src;
        src = null;
      }

      if (Math.abs(straighten) > 0.01) {
        int bw = base.getWidth();
        int bh = base.getHeight();
        double scale = straightenScale(bw, bh, straighten);
        geo = Bitmap.createBitmap(bw, bh, Bitmap.Config.ARGB_8888);
        Canvas gCanvas = new Canvas(geo);
        Matrix gm = new Matrix();
        gm.postTranslate(-bw / 2f, -bh / 2f);
        gm.postScale((float) scale, (float) scale);
        gm.postRotate((float) straighten);
        gm.postTranslate(bw / 2f, bh / 2f);
        Paint gp = new Paint(Paint.ANTI_ALIAS_FLAG | Paint.FILTER_BITMAP_FLAG);
        gCanvas.drawBitmap(base, gm, gp);
        base.recycle();
        base = null;
      } else {
        geo = base;
        base = null;
      }

      int gw = geo.getWidth();
      int gh = geo.getHeight();

      double left = Math.max(0.0, Math.min(0.99, asDouble(args.get("cropLeft"), 0.0)));
      double top = Math.max(0.0, Math.min(0.99, asDouble(args.get("cropTop"), 0.0)));
      double right = Math.max(left + 0.01, Math.min(1.0, asDouble(args.get("cropRight"), 1.0)));
      double bottom = Math.max(top + 0.01, Math.min(1.0, asDouble(args.get("cropBottom"), 1.0)));

      int sx = Math.max(0, Math.min(gw - 1, (int) Math.round(left * gw)));
      int sy = Math.max(0, Math.min(gh - 1, (int) Math.round(top * gh)));
      int sw = Math.max(1, Math.min(gw - sx, (int) Math.round((right - left) * gw)));
      int sh = Math.max(1, Math.min(gh - sy, (int) Math.round((bottom - top) * gh)));

      int cw = Math.max(16, sw);
      int ch = Math.max(16, sh);

      out = Bitmap.createBitmap(cw, ch, Bitmap.Config.ARGB_8888);
      Canvas canvas = new Canvas(out);

      Paint imgPaint = new Paint(Paint.ANTI_ALIAS_FLAG | Paint.FILTER_BITMAP_FLAG);
      Object matrixObj = args.get("matrix");
      if (matrixObj instanceof List<?>) {
        List<?> list = (List<?>) matrixObj;
        if (list.size() == 20) {
          float[] values = new float[20];
          for (int i = 0; i < 20; i++) {
            values[i] = (float) asDouble(list.get(i), (i % 6 == 0) ? 1.0 : 0.0);
          }
          imgPaint.setColorFilter(new ColorMatrixColorFilter(new ColorMatrix(values)));
        }
      }
      canvas.drawBitmap(geo, new Rect(sx, sy, sx + sw, sy + sh), new Rect(0, 0, cw, ch), imgPaint);
      geo.recycle();
      geo = null;
      // Each feathered adjustment is sampled from the globally corrected base.
      Object masks = args.get("masks");
      if (masks instanceof List<?> && !((List<?>) masks).isEmpty()) {
        Bitmap original = out.copy(Bitmap.Config.ARGB_8888, false);
        try {
          for (Object entry : (List<?>) masks) {
            Map<?,?> mask = (Map<?,?>) entry;
            float x = cw * ((Number) mask.get("x")).floatValue();
            float y = ch * ((Number) mask.get("y")).floatValue();
            float radius = Math.min(cw,ch) * ((Number) mask.get("radius")).floatValue();
            List<?> matrix = (List<?>) mask.get("matrix");
            float[] values = new float[20];
            for (int i=0; i<20; i++) values[i]=((Number)matrix.get(i)).floatValue();
            Paint local = new Paint();
            local.setColorFilter(new ColorMatrixColorFilter(values));
            Paint feather = new Paint();
            feather.setShader(new RadialGradient(x,y,radius,
                new int[]{Color.WHITE,Color.WHITE,Color.TRANSPARENT},
                new float[]{0f,.55f,1f},Shader.TileMode.CLAMP));
            feather.setBlendMode(android.graphics.BlendMode.DST_IN);
            int layer = canvas.saveLayer(x-radius,y-radius,x+radius,y+radius,null);
            canvas.clipRect(x-radius,y-radius,x+radius,y+radius);
            canvas.drawBitmap(original,0,0,local);
            canvas.drawRect(0,0,cw,ch,feather);
            canvas.restoreToCount(layer);
          }
        } finally {
          original.recycle();
        }
      }


      double vignette = Math.max(0.0, Math.min(1.0, asDouble(args.get("vignette"), 0.0)));
      if (vignette > 0.01) {
        int edgeAlpha = Math.max(0, Math.min(255, (int) Math.round(vignette * 190.0)));
        float radius = (float) (Math.max(cw, ch) * 0.72);
        RadialGradient grad =
            new RadialGradient(
                cw / 2f,
                ch / 2f,
                radius,
                new int[] {Color.TRANSPARENT, Color.TRANSPARENT, Color.argb(edgeAlpha, 0, 0, 0)},
                new float[] {0f, 0.45f, 1f},
                Shader.TileMode.CLAMP);
        Paint vp = new Paint(Paint.ANTI_ALIAS_FLAG);
        vp.setShader(grad);
        canvas.drawRect(0, 0, cw, ch, vp);
      }

      // Optional blur layer (full, radial focus-keep-sharp, or brushed regions)
      Object blurModeObj = args.get("blurMode");
      String blurMode = blurModeObj instanceof String ? (String) blurModeObj : "none";
      double blurStrength = Math.max(0.0, Math.min(1.0, asDouble(args.get("blurStrength"), 0.0)));
      if (!"none".equals(blurMode) && blurStrength > 0.02) {
        Bitmap blurred = blurBitmap(out, blurStrength);
        try {
          if ("full".equals(blurMode)) {
            canvas.drawBitmap(blurred, 0, 0, new Paint(Paint.FILTER_BITMAP_FLAG));
          } else if ("radial".equals(blurMode)) {
            float bx = cw * (float) asDouble(args.get("blurX"), 0.5);
            float by = ch * (float) asDouble(args.get("blurY"), 0.5);
            float br =
                Math.min(cw, ch)
                    * (float) Math.max(0.08, Math.min(0.95, asDouble(args.get("blurRadius"), 0.32)));
            Paint mask = new Paint(Paint.ANTI_ALIAS_FLAG);
            mask.setShader(
                new RadialGradient(
                    bx,
                    by,
                    br * 1.45f,
                    new int[] {Color.TRANSPARENT, Color.TRANSPARENT, Color.WHITE},
                    new float[] {0f, 0.58f, 1f},
                    Shader.TileMode.CLAMP));
            mask.setBlendMode(android.graphics.BlendMode.DST_IN);
            int layer = canvas.saveLayer(0, 0, cw, ch, null);
            canvas.drawBitmap(blurred, 0, 0, new Paint(Paint.FILTER_BITMAP_FLAG));
            canvas.drawRect(0, 0, cw, ch, mask);
            canvas.restoreToCount(layer);
          } else if ("brush".equals(blurMode)) {
            Object bsObj = args.get("blurStrokes");
            if (bsObj instanceof List<?> && !((List<?>) bsObj).isEmpty()) {
              int minSide = Math.min(cw, ch);
              Bitmap maskBmp = Bitmap.createBitmap(cw, ch, Bitmap.Config.ALPHA_8);
              Canvas maskCanvas = new Canvas(maskBmp);
              for (Object item : (List<?>) bsObj) {
                if (!(item instanceof Map<?, ?>)) continue;
                Map<?, ?> stroke = (Map<?, ?>) item;
                Object ptsObj = stroke.get("points");
                if (!(ptsObj instanceof List<?>)) continue;
                List<?> pts = (List<?>) ptsObj;
                if (pts.isEmpty()) continue;
                double wr = Math.max(0.01, Math.min(0.25, asDouble(stroke.get("width"), 0.06)));
                Paint bp = new Paint(Paint.ANTI_ALIAS_FLAG);
                bp.setStyle(Paint.Style.STROKE);
                bp.setStrokeCap(Paint.Cap.ROUND);
                bp.setStrokeJoin(Paint.Join.ROUND);
                bp.setColor(Color.WHITE);
                bp.setStrokeWidth((float) Math.max(8.0, wr * minSide));
                Path p = new Path();
                for (int i = 0; i < pts.size(); i++) {
                  Object pObj = pts.get(i);
                  if (!(pObj instanceof List<?>)) continue;
                  List<?> xy = (List<?>) pObj;
                  if (xy.size() < 2) continue;
                  float px = (float) (asDouble(xy.get(0), 0.0) * cw);
                  float py = (float) (asDouble(xy.get(1), 0.0) * ch);
                  if (i == 0) p.moveTo(px, py);
                  else p.lineTo(px, py);
                }
                if (pts.size() == 1 && pts.get(0) instanceof List<?>) {
                  List<?> xy = (List<?>) pts.get(0);
                  if (xy.size() >= 2) {
                    p.lineTo(
                        (float) (asDouble(xy.get(0), 0.0) * cw) + 0.1f,
                        (float) (asDouble(xy.get(1), 0.0) * ch) + 0.1f);
                  }
                }
                maskCanvas.drawPath(p, bp);
              }
              Paint dstIn = new Paint(Paint.FILTER_BITMAP_FLAG);
              dstIn.setBlendMode(android.graphics.BlendMode.DST_IN);
              int layer = canvas.saveLayer(0, 0, cw, ch, null);
              canvas.drawBitmap(blurred, 0, 0, new Paint(Paint.FILTER_BITMAP_FLAG));
              canvas.drawBitmap(maskBmp, 0, 0, dstIn);
              canvas.restoreToCount(layer);
              maskBmp.recycle();
            }
          }
        } finally {
          blurred.recycle();
        }
      }

      Object strokesObj = args.get("strokes");
      if (strokesObj instanceof List<?>) {
        int minSide = Math.min(cw, ch);
        for (Object item : (List<?>) strokesObj) {
          if (!(item instanceof Map<?, ?>)) continue;
          Map<String, Object> stroke = (Map<String, Object>) item;
          Object ptsObj = stroke.get("points");
          if (!(ptsObj instanceof List<?>)) continue;
          List<?> pts = (List<?>) ptsObj;
          if (pts.isEmpty()) continue;

          int color = asInt(stroke.get("color"), Color.WHITE);
          double widthRatio = Math.max(0.002, Math.min(0.15, asDouble(stroke.get("width"), 0.012)));
          double alphaRatio = Math.max(0.05, Math.min(1.0, asDouble(stroke.get("alpha"), 1.0)));

          Paint sp = new Paint(Paint.ANTI_ALIAS_FLAG);
          sp.setStyle(Paint.Style.STROKE);
          sp.setStrokeCap(Paint.Cap.ROUND);
          sp.setStrokeJoin(Paint.Join.ROUND);
          sp.setColor(color);
          sp.setAlpha((int) Math.round(alphaRatio * 255.0));
          sp.setStrokeWidth((float) Math.max(2.0, widthRatio * minSide));

          Path path = new Path();
          for (int i = 0; i < pts.size(); i++) {
            Object pObj = pts.get(i);
            if (!(pObj instanceof List<?>)) continue;
            List<?> xy = (List<?>) pObj;
            if (xy.size() < 2) continue;
            float px = (float) (asDouble(xy.get(0), 0.0) * cw);
            float py = (float) (asDouble(xy.get(1), 0.0) * ch);
            if (i == 0) path.moveTo(px, py);
            else path.lineTo(px, py);
          }
          if (pts.size() == 1 && pts.get(0) instanceof List<?>) {
            List<?> xy = (List<?>) pts.get(0);
            if (xy.size() >= 2) {
              float px = (float) (asDouble(xy.get(0), 0.0) * cw);
              float py = (float) (asDouble(xy.get(1), 0.0) * ch);
              path.lineTo(px + 0.1f, py + 0.1f);
            }
          }
          canvas.drawPath(path, sp);
        }
      }

      byte[] lettering = (byte[])args.get("lettering");
      if (lettering != null) {
        Bitmap overlay = Objects.requireNonNull(BitmapFactory.decodeByteArray(lettering,0,lettering.length));
        canvas.drawBitmap(overlay, null, new Rect(0,0,cw,ch), new Paint(Paint.FILTER_BITMAP_FLAG));
        overlay.recycle();
      }
      String fileName = buildFileName(m.name);
      String relPath =
          collage == null && m.album != null && !m.album.isEmpty() && !m.album.equals("Lainnya/")
              ? m.album
              : "Pictures/Gapix/";

      ContentValues values = new ContentValues();
      values.put(MediaStore.MediaColumns.DISPLAY_NAME, fileName);
      values.put(MediaStore.MediaColumns.MIME_TYPE, "image/jpeg");
      values.put(MediaStore.MediaColumns.RELATIVE_PATH, relPath);
      values.put(MediaStore.MediaColumns.IS_PENDING, 1);

      outUri =
          Objects.requireNonNull(
              cr.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values),
              "Gagal membuat berkas baru di galeri.");
      try (OutputStream stream = Objects.requireNonNull(cr.openOutputStream(outUri, "w"))) {
        if (!out.compress(Bitmap.CompressFormat.JPEG, 95, stream)) {
          throw new IllegalStateException("Gagal mengodekan JPEG hasil edit.");
        }
        stream.flush();
      }
      ContentValues done = new ContentValues();
      done.put(MediaStore.MediaColumns.IS_PENDING, 0);
      if (cr.update(outUri, done, null, null) != 1) {
        throw new IllegalStateException("Gagal menyelesaikan penyimpanan hasil edit.");
      }
      Uri saved = outUri;
      outUri = null;
      return new JSONObject()
          .put("uri", saved.toString())
          .put("name", fileName)
          .put("album", relPath)
          .toString();
    } finally {
      if (outUri != null) {
        try {
          cr.delete(outUri, null, null);
        } catch (Exception ignored) {
        }
      }
      if (src != null) src.recycle();
      if (base != null) base.recycle();
      if (geo != null) geo.recycle();
      if (out != null) out.recycle();
    }
  }
}
