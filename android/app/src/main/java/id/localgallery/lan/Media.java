package id.localgallery.lan;

import static android.provider.MediaStore.MediaColumns.*;

import android.content.*;
import android.database.Cursor;
import android.graphics.*;
import android.net.Uri;
import android.os.*;
import android.provider.MediaStore;
import android.util.*;
import java.io.*;
import java.util.*;

class Media {
  final String id, name, type, album;
  final long size, date, duration;
  final Uri uri;
  final boolean motion;

  Media(Uri u, Cursor c, boolean video, String volume) {
    uri = u;
    id = (video ? "v" : "i") + volume + "_" + c.getLong(0);
    name = c.getString(1);
    type = c.getString(2);
    size = c.getLong(3);
    date = c.getLong(4) > 0 ? c.getLong(4) : c.getLong(5) * 1000;
    album = c.getString(6) == null ? "Lainnya/" : c.getString(6);
    duration = video ? c.getLong(7) / 1000 : 0;
    String lower = name == null ? "" : name.toLowerCase(Locale.ROOT);
    motion =
        !video
            && (lower.endsWith(".mp.jpg")
                || lower.endsWith(".mp.jpeg")
                || lower.startsWith("mvimg_")
                || lower.contains(".mp."));
  }

  static ArrayList<Media> read(Context ctx) {
    ArrayList<Media> all = new ArrayList<>();
    for (String v : MediaStore.getExternalVolumeNames(ctx))
      for (boolean video : new boolean[] {false, true}) {
        Uri table =
            video
                ? MediaStore.Video.Media.getContentUri(v)
                : MediaStore.Images.Media.getContentUri(v);
        String[] fields = {
          _ID,
          DISPLAY_NAME,
          MIME_TYPE,
          SIZE,
          DATE_TAKEN,
          DATE_MODIFIED,
          RELATIVE_PATH,
          video ? DURATION : WIDTH
        };
        try (Cursor c =
            ctx.getContentResolver()
                .query(
                    table,
                    fields,
                    IS_PENDING
                        + "=0 AND "
                        + SIZE
                        + ">0"
                        + (Build.VERSION.SDK_INT >= 30 ? " AND is_trashed=0" : ""),
                    null,
                    null)) {
          while (c != null && c.moveToNext()) {
            Media a = new Media(ContentUris.withAppendedId(table, c.getLong(0)), c, video, v);
            if (a.type != null
                && a.name != null
                && (a.type.startsWith("video/") || a.type.startsWith("image/"))) all.add(a);
          }
        } catch (Exception e) {
          Log.w("Gapix", "Akses media terbatas", e);
        }
      }
    all.sort((a, b) -> Long.compare(b.date, a.date));
    return all;
  }

  static ArrayList<Media> readTrashed(Context ctx) {
    ArrayList<Media> all = new ArrayList<>();
    if (Build.VERSION.SDK_INT < 30) return all;
    for (String v : MediaStore.getExternalVolumeNames(ctx))
      for (boolean video : new boolean[] {false, true}) {
        Uri table =
            video
                ? MediaStore.Video.Media.getContentUri(v)
                : MediaStore.Images.Media.getContentUri(v);
        String[] fields = {
          _ID,
          DISPLAY_NAME,
          MIME_TYPE,
          SIZE,
          DATE_TAKEN,
          DATE_MODIFIED,
          RELATIVE_PATH,
          video ? DURATION : WIDTH
        };
        Bundle args = new Bundle();
        args.putInt(MediaStore.QUERY_ARG_MATCH_TRASHED, MediaStore.MATCH_ONLY);
        args.putString(
            ContentResolver.QUERY_ARG_SQL_SELECTION, IS_PENDING + "=0 AND " + SIZE + ">0");
        try (Cursor c = ctx.getContentResolver().query(table, fields, args, null)) {
          while (c != null && c.moveToNext()) {
            Media a = new Media(ContentUris.withAppendedId(table, c.getLong(0)), c, video, v);
            if (a.type != null
                && a.name != null
                && (a.type.startsWith("video/") || a.type.startsWith("image/"))) all.add(a);
          }
        } catch (Exception e) {
          Log.w("Gapix", "Gagal membaca sampah", e);
        }
      }
    all.sort((a, b) -> Long.compare(b.date, a.date));
    return all;
  }

  static Bitmap thumb(ContentResolver cr, Uri u, int side) throws Exception {
    try {
      return cr.loadThumbnail(u, new Size(side, side), null);
    } catch (Exception e) {
      return ImageDecoder.decodeBitmap(
          ImageDecoder.createSource(cr, u),
          (decoder, info, src) -> {
            Size sz = info.getSize();
            decoder.setTargetSampleSize(
                Math.max(1, Math.max(sz.getWidth(), sz.getHeight()) / side));
            decoder.setAllocator(ImageDecoder.ALLOCATOR_SOFTWARE);
          });
    }
  }
}
