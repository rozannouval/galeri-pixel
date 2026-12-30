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
