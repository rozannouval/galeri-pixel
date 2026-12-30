package id.localgallery.lan;

import android.content.*;
import android.media.*;
import android.net.Uri;
import android.os.ParcelFileDescriptor;
import android.provider.MediaStore;
import java.io.File;
import java.nio.ByteBuffer;
import java.util.*;
import org.json.JSONObject;

/** All timestamps are in microseconds. Render only the retained intervals. */
final class VideoEditor {
  final long start, end, left, right, duration;
  final Map<String,Object> args;
  final Context ctx;
  final Uri input;

  long time(String key) {
    return ((Number)args.get(key)).longValue()*1000L;
  }
  VideoEditor(Context ctx, Uri input, Map<String,Object> args) {
    this.ctx=ctx;
    this.input=input;
    this.args=args;
    start=time("startMs");
    end=time("endMs");
    left=args.containsKey("cutStartMs")?time("cutStartMs"):end;
    right=args.containsKey("cutEndMs")?time("cutEndMs"):end;
    duration=end-start-(right-left);
    if (start<0 || left<start || right<left || right>end || duration<=0)
      throw new IllegalArgumentException("Rentang tidak valid");
  }

  static String save(Context ctx,Media media,Map<String,Object> args) throws Exception {
    VideoEditor edit=new VideoEditor(ctx,media.uri,args);
    ContentResolver cr=ctx.getContentResolver();
    String name="Gapix_"+System.currentTimeMillis()+".mp4";
    String album="Movies/Gapix/";
    File audio=File.createTempFile("gapix-mix-",".m4a",ctx.getCacheDir());
    Uri pending=null;
    try {
      boolean sound=AudioMix.render(edit,audio);
      ContentValues values=new ContentValues();
      values.put(MediaStore.MediaColumns.DISPLAY_NAME,name);
      values.put(MediaStore.MediaColumns.MIME_TYPE,"video/mp4");
      values.put(MediaStore.MediaColumns.RELATIVE_PATH,album);
      values.put(MediaStore.MediaColumns.IS_PENDING,1);
      pending=Objects.requireNonNull(cr.insert(MediaStore.Video.Media.EXTERNAL_CONTENT_URI,values));
      try (ParcelFileDescriptor fd=cr.openFileDescriptor(pending,"rw")) {
        MediaMuxer mux=new MediaMuxer(fd.getFileDescriptor(),MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4);
        try { edit.render(mux,sound?audio:null); mux.stop(); }
        finally { mux.release(); }
      }
      values.clear();
      values.put(MediaStore.MediaColumns.IS_PENDING,0);
      if(cr.update(pending,values,null,null)!=1) throw new IllegalStateException("Gagal menyimpan video");
      String result=new JSONObject().put("uri",pending.toString()).put("name",name).put("album",album).toString();
      pending=null;
      return result;
    } finally {
      audio.delete();
      if(pending!=null)cr.delete(pending,null,null);
    }
  }

  static int track(MediaExtractor source,String type) {
    for(int i=0;i<source.getTrackCount();i++)
      if(source.getTrackFormat(i).getString(MediaFormat.KEY_MIME).startsWith(type))return i;
    return -1;
  }

  static boolean feed(MediaExtractor source, MediaCodec codec, long end) {
    int i=codec.dequeueInputBuffer(3000);
    if(i<0)return false;
    long pts=source.getSampleTime();
    int size=pts<0 || pts>=end?-1:source.readSampleData(codec.getInputBuffer(i),0);
    if(size<0){
      codec.queueInputBuffer(i,0,0,0,MediaCodec.BUFFER_FLAG_END_OF_STREAM);
      return true;
    }
    codec.queueInputBuffer(i,0,size,pts,0);
    source.advance();
    return false;
  }

  private void render(MediaMuxer mux, File audio) throws Exception {
    MediaExtractor src=new MediaExtractor(), music=new MediaExtractor();
    MediaCodec encoder=null,decoder=null;
    FrameSurface gl=new FrameSurface();
    try {
      src.setDataSource(ctx,input,null);
      int video=track(src,"video/");
      if(video<0)throw new IllegalStateException("Video tidak ditemukan");
      src.selectTrack(video);
      src.seekTo(start,MediaExtractor.SEEK_TO_PREVIOUS_SYNC);
      MediaFormat fmt=src.getTrackFormat(video);
      int srcW = fmt.getInteger(MediaFormat.KEY_WIDTH);
      int srcH = fmt.getInteger(MediaFormat.KEY_HEIGHT);
      int rotation = fmt.getInteger(MediaFormat.KEY_ROTATION, 0);
      int userTurns = args.get("rotateTurns") instanceof Number ? ((Number) args.get("rotateTurns")).intValue() : 0;
      int totalTurns = (((rotation / 90) + userTurns) % 4 + 4) % 4;
      boolean flipH = Boolean.TRUE.equals(args.get("flipH"));
      float cropL = args.get("cropLeft") instanceof Number ? ((Number) args.get("cropLeft")).floatValue() : 0f;
      float cropT = args.get("cropTop") instanceof Number ? ((Number) args.get("cropTop")).floatValue() : 0f;
      float cropR = args.get("cropRight") instanceof Number ? ((Number) args.get("cropRight")).floatValue() : 1f;
      float cropB = args.get("cropBottom") instanceof Number ? ((Number) args.get("cropBottom")).floatValue() : 1f;
      cropL = Math.max(0f, Math.min(0.9f, cropL));
      cropT = Math.max(0f, Math.min(0.9f, cropT));
      cropR = Math.max(cropL + 0.08f, Math.min(1f, cropR));
      cropB = Math.max(cropT + 0.08f, Math.min(1f, cropB));
      float straighten = args.get("straighten") instanceof Number ? ((Number) args.get("straighten")).floatValue() : 0f;
      float vignette = args.get("vignette") instanceof Number ? ((Number) args.get("vignette")).floatValue() : 0f;
      byte[] lettering = args.get("lettering") instanceof byte[] ? (byte[]) args.get("lettering") : null;

      fmt.setInteger(MediaFormat.KEY_ROTATION, 0);
      // FrameSurface bakes rotation, flip, straighten, crop, and lettering upright into pixels.
      mux.setOrientationHint(0);

      int dispW = (totalTurns % 2 == 1) ? srcH : srcW;
      int dispH = (totalTurns % 2 == 1) ? srcW : srcH;
      double rad = Math.toRadians(Math.abs(straighten));
      double cosA = Math.cos(rad);
      double sinA = Math.sin(rad);
      float sScale = (float) Math.max(
          (dispW * cosA + dispH * sinA) / Math.max(1.0, dispW),
          (dispW * sinA + dispH * cosA) / Math.max(1.0, dispH));
      float rotAspect = (float) dispW / Math.max(1f, (float) dispH);

      int audioId = -1;
      if (audio != null) {
        music.setDataSource(audio.getAbsolutePath());
        music.selectTrack(0);
        audioId = mux.addTrack(music.getTrackFormat(0));
      }
      double cw = dispW * (cropR - cropL);
      double ch = dispH * (cropB - cropT);
      double scale = Math.min(1.0, 1920.0 / Math.max(cw, ch));
      int w = Math.max(16, (int) (cw * scale / 2) * 2);
      int h = Math.max(16, (int) (ch * scale / 2) * 2);
      MediaFormat out = MediaFormat.createVideoFormat("video/avc", w, h);
      out.setInteger(MediaFormat.KEY_COLOR_FORMAT, MediaCodecInfo.CodecCapabilities.COLOR_FormatSurface);
      out.setInteger(MediaFormat.KEY_BIT_RATE, Math.max(1500000, Math.min(20000000, w * h * 6)));
      out.setInteger(MediaFormat.KEY_FRAME_RATE, Math.min(60, Math.max(1, fmt.getInteger(MediaFormat.KEY_FRAME_RATE, 30))));
      out.setInteger(MediaFormat.KEY_I_FRAME_INTERVAL, 1);
      encoder = MediaCodec.createEncoderByType("video/avc");
      encoder.configure(out, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE);
      gl.init(
          encoder.createInputSurface(),
          w,
          h,
          (List<?>) args.get("matrix"),
          cropL,
          cropT,
          cropR,
          cropB,
          totalTurns,
          flipH,
          straighten,
          sScale,
          rotAspect,
          vignette,
          lettering);
      encoder.start();
      decoder=MediaCodec.createDecoderByType(fmt.getString(MediaFormat.KEY_MIME));
      decoder.configure(fmt,gl.input,null,0);
      decoder.start();
      MediaCodec.BufferInfo info=new MediaCodec.BufferInfo(), soundInfo=new MediaCodec.BufferInfo();
      ByteBuffer samples=ByteBuffer.allocateDirect(65536);
      int videoId=-1;
      long last=-1;
      boolean fed=false,decoded=false,wrote=false;
      long deadline=System.nanoTime()+30000000000L;
      while(true) {
        if(System.nanoTime()>deadline) throw new IllegalStateException("Codec video tidak merespons");
        int idx=encoder.dequeueOutputBuffer(info,decoded?10000:0);
        if(idx==MediaCodec.INFO_OUTPUT_FORMAT_CHANGED){
          videoId=mux.addTrack(encoder.getOutputFormat());
          mux.start();
          continue;
        }
        if(idx>=0) {
          deadline=System.nanoTime()+30000000000L;
          if(info.size>0 && (info.flags&MediaCodec.BUFFER_FLAG_CODEC_CONFIG)==0){
            while(audioId>=0 && music.getSampleTime()>=0 && music.getSampleTime()<=info.presentationTimeUs+100000){
              samples.clear();
              int count=music.readSampleData(samples,0);
              if(count<0)break;
              soundInfo.set(0,count,music.getSampleTime(),MediaCodec.BUFFER_FLAG_KEY_FRAME);
              mux.writeSampleData(audioId,samples,soundInfo);
              music.advance();
            }
            mux.writeSampleData(videoId,encoder.getOutputBuffer(idx),info);
            wrote=true;
          }
          encoder.releaseOutputBuffer(idx,false);
          if((info.flags&MediaCodec.BUFFER_FLAG_END_OF_STREAM)!=0)break;
          continue;
        }
        if(decoded)continue;
        if(!fed)fed=feed(src,decoder,end+1000000L);
        idx=decoder.dequeueOutputBuffer(info,5000);
        if(idx<0)continue;
        deadline=System.nanoTime()+30000000000L;
        long t=info.presentationTimeUs;
        long pts=t-start-(t>=right?right-left:0);
        boolean keep=info.size>0 && t>=start && t<end && (t<left || t>=right) && pts>last;
        decoder.releaseOutputBuffer(idx,keep);
        if(keep){ gl.draw(pts);last=pts; }
        if(t>=end || (info.flags&MediaCodec.BUFFER_FLAG_END_OF_STREAM)!=0){
          decoded=true;
          encoder.signalEndOfInputStream();
        }
      }
      if(!wrote)throw new IllegalStateException("Potongan terlalu pendek");
    } finally {
      if(decoder!=null)decoder.release();
      if(encoder!=null)encoder.release();
      gl.close();
      src.release();
      music.release();
    }
  }
}
