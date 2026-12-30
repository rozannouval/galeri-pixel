package id.localgallery.lan;

import android.content.ContentResolver;
import android.content.ContentValues;
import android.content.Context;
import android.media.MediaCodec;
import android.media.MediaExtractor;
import android.media.MediaFormat;
import android.media.MediaMuxer;
import android.net.Uri;
import android.os.ParcelFileDescriptor;
import android.provider.MediaStore;
import java.nio.ByteBuffer;
import java.util.HashMap;
import java.util.Map;
import org.json.JSONObject;

/** Copy compressed samples, starting at a decodable video sync frame. */
final class VideoEditor {
  static String save(Context context, Media media, Map<String,Object> args) throws Exception {
    long start = ((Number) args.get("startMs")).longValue() * 1000;
    long end = ((Number) args.get("endMs")).longValue() * 1000;
    if (start < 0 || end <= start) throw new IllegalArgumentException("Rentang tidak valid");
    ContentResolver resolver = context.getContentResolver();
    MediaExtractor source = new MediaExtractor();
    Uri pending = null;
    try {
      source.setDataSource(context, media.uri, null);
      int video = -1, audio = -1;
      for (int i=0; i<source.getTrackCount(); i++) {
        String mime = source.getTrackFormat(i).getString(MediaFormat.KEY_MIME);
        if (mime == null) continue;
        if (video < 0 && mime.startsWith("video/")) video=i;
        if (audio < 0 && mime.startsWith("audio/")) audio=i;
      }
      if (video < 0) throw new IllegalArgumentException("Trek video tidak ditemukan");
      source.selectTrack(video);
      source.seekTo(start, MediaExtractor.SEEK_TO_PREVIOUS_SYNC);
      long base = source.getSampleTime();
      if (base < 0 || base >= end) throw new IllegalArgumentException("Potongan terlalu pendek");
      String name = "Gapix_" + System.currentTimeMillis() + ".mp4";
      String album = "Movies/Gapix/";
      ContentValues values = new ContentValues();
      values.put(MediaStore.MediaColumns.DISPLAY_NAME, name);
      values.put(MediaStore.MediaColumns.MIME_TYPE, "video/mp4");
      values.put(MediaStore.MediaColumns.RELATIVE_PATH, album);
      values.put(MediaStore.MediaColumns.IS_PENDING, 1);
      pending = resolver.insert(MediaStore.Video.Media.EXTERNAL_CONTENT_URI, values);
      if (pending == null) throw new IllegalStateException("Tidak dapat membuat video");
      try (ParcelFileDescriptor fd = resolver.openFileDescriptor(pending, "rw")) {
        MediaMuxer mux = new MediaMuxer(fd.getFileDescriptor(), MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4);
        try {
          Map<Integer,Integer> tracks = new HashMap<>();
          MediaFormat format = source.getTrackFormat(video);
          tracks.put(video, mux.addTrack(format));
          if (format.containsKey(MediaFormat.KEY_ROTATION))
            mux.setOrientationHint(format.getInteger(MediaFormat.KEY_ROTATION));
          if (audio >= 0 && !Boolean.TRUE.equals(args.get("mute"))) {
            source.selectTrack(audio);
            tracks.put(audio, mux.addTrack(source.getTrackFormat(audio)));
            source.seekTo(base, MediaExtractor.SEEK_TO_PREVIOUS_SYNC);
          }
          mux.start();
          MediaCodec.BufferInfo info = new MediaCodec.BufferInfo();
          ByteBuffer buffer = ByteBuffer.allocateDirect(1024*1024);
          boolean wroteVideo = false;
          while (source.getSampleTrackIndex() >= 0) {
            long time = source.getSampleTime();
            int track = source.getSampleTrackIndex();
            if (time >= end) break;
            if (time >= base) {
              long size = source.getSampleSize();
              if (size > 64*1024*1024) throw new IllegalArgumentException("Frame terlalu besar");
              if (size > buffer.capacity()) buffer = ByteBuffer.allocateDirect((int)size);
              buffer.clear();
              int count = source.readSampleData(buffer, 0);
              if (count < 0) break;
              int flags = (source.getSampleFlags() & MediaExtractor.SAMPLE_FLAG_SYNC) != 0
                  ? MediaCodec.BUFFER_FLAG_KEY_FRAME : 0;
              info.set(0, count, time-base, flags);
              mux.writeSampleData(tracks.get(track), buffer, info);
              if (track == video) wroteVideo = true;
            }
            if (!source.advance()) break;
          }
          if (!wroteVideo) throw new IllegalStateException("Potongan video kosong");
          mux.stop();
        } finally {
          mux.release();
        }
      }
      values.clear();
      values.put(MediaStore.MediaColumns.IS_PENDING, 0);
      if (resolver.update(pending, values, null, null)!=1) throw new IllegalStateException("Gagal menyimpan video");
      Uri saved = pending;
      pending = null;
      return new JSONObject().put("uri", saved.toString()).put("name", name).put("album",album).toString();
    } finally {
      source.release();
      if (pending != null) resolver.delete(pending, null, null);
    }
  }
}
