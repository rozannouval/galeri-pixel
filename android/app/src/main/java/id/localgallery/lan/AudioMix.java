package id.localgallery.lan;

import android.content.Context;
import android.media.*;
import android.net.Uri;
import java.io.File;
import java.nio.*;
import static android.media.MediaCodec.*;

/** Streaming stereo mix. Decode one PCM buffer per source and align by source PTS. */
final class AudioMix {
  static final int RATE=48000;
  static final int BLOCK=1024;

  static final class Source implements AutoCloseable {
    final MediaExtractor stream=new MediaExtractor();
    final BufferInfo info=new BufferInfo();
    MediaCodec codec;
    ShortBuffer pcm;
    int index=-1,rate,channels;
    boolean fed,done;
    long until;
    final float level;

    Source(double gain){level=(float)(gain/100.0);}

    void open(Context ctx,Uri uri,long start,long end,boolean required) throws Exception {
      if(level==0)return;
      until=end;
      stream.setDataSource(ctx,uri,null);
      int track=VideoEditor.track(stream,"audio/");
      if(track<0){
        if(required)throw new IllegalArgumentException("Musik tidak memiliki trek audio");
        return;
      }
      stream.selectTrack(track);
      stream.seekTo(start,MediaExtractor.SEEK_TO_PREVIOUS_SYNC);
      MediaFormat format=stream.getTrackFormat(track);
      format.setInteger(MediaFormat.KEY_PCM_ENCODING,AudioFormat.ENCODING_PCM_16BIT);
      codec=MediaCodec.createDecoderByType(format.getString(MediaFormat.KEY_MIME));
      codec.configure(format,null,null,0);
      codec.start();
    }

    boolean next() {
      if(index>=0){codec.releaseOutputBuffer(index,false);index=-1;}
      pcm=null;
      long deadline=System.nanoTime()+15000000000L;
      while(!done){
        if(System.nanoTime()>deadline) throw new IllegalStateException("Decoder audio tidak merespons");
        if(!fed)fed=VideoEditor.feed(stream,codec,until);
        index=codec.dequeueOutputBuffer(info,5000);
        if(index<0)continue;
        done=(info.flags&BUFFER_FLAG_END_OF_STREAM)!=0;
        if(info.size>0){
          MediaFormat f=codec.getOutputFormat(index);
          rate=f.getInteger(MediaFormat.KEY_SAMPLE_RATE);
          channels=f.getInteger(MediaFormat.KEY_CHANNEL_COUNT);
          if(f.getInteger(MediaFormat.KEY_PCM_ENCODING,2)!=AudioFormat.ENCODING_PCM_16BIT)
            throw new IllegalStateException("Format PCM tidak didukung");
          pcm=codec.getOutputBuffer(index).order(ByteOrder.LITTLE_ENDIAN).asShortBuffer();
          return true;
        }
        codec.releaseOutputBuffer(index,false);
        index=-1;
      }
      return false;
    }

    void add(long time,float[] dst,int at){
      if(codec==null || time>=until)return;
      while(pcm!=null || next()){
        if(time<info.presentationTimeUs)return;
        double sample=(time-info.presentationTimeUs)*rate/1000000.0;
        int i=(int)sample;
        int count=pcm.limit()/channels;
        if(i>=count){pcm=null;continue;}
        for(int c=0;c<2;c++){
          int channel=channels==1?0:c;
          float a=pcm.get(i*channels+channel);
          float b=pcm.get(Math.min(count-1,i+1)*channels+channel);
          dst[at+c]+=level*(a+(b-a)*(float)(sample-i));
        }
        return;
      }
    }

    public void close(){
      if(codec!=null)codec.release();
      stream.release();
    }
  }

  static boolean render(VideoEditor edit,File output)throws Exception{
    String path=(String)edit.args.get("musicUri");
    try(Source original=new Source(((Number)edit.args.get("volume")).doubleValue());
        Source music=new Source(path==null?0:((Number)edit.args.get("musicVolume")).doubleValue())){
      original.open(edit.ctx,edit.input,edit.start,edit.end,false);
      long offset=path==null?0:edit.time("musicStartMs");
      if(path!=null)music.open(edit.ctx,Uri.parse(path),offset,edit.time("musicEndMs"),true);
      if(original.codec==null&&music.codec==null)return false;
      MediaFormat format=MediaFormat.createAudioFormat("audio/mp4a-latm",RATE,2);
      format.setInteger(MediaFormat.KEY_AAC_PROFILE,MediaCodecInfo.CodecProfileLevel.AACObjectLC);
      format.setInteger(MediaFormat.KEY_BIT_RATE,192000);
      MediaCodec aac=MediaCodec.createEncoderByType("audio/mp4a-latm");
      MediaMuxer mux=null;
      try{
        mux=new MediaMuxer(output.getAbsolutePath(),MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4);
        aac.configure(format,null,null,CONFIGURE_FLAG_ENCODE);
        aac.start();
        int id=-1;
        long pos=0,total=edit.duration*RATE/1000000;
        float[] mix=new float[BLOCK*2];
        float gain=1;
        boolean sent=false,wrote=false;
        BufferInfo info=new BufferInfo();
        long deadline=System.nanoTime()+30000000000L;
        while(true){
          if(System.nanoTime()>deadline)throw new IllegalStateException("Encoder audio tidak merespons");
          int i=sent?-1:aac.dequeueInputBuffer(5000);
          if(i>=0){
            deadline=System.nanoTime()+30000000000L;
            ByteBuffer buffer=aac.getInputBuffer(i).order(ByteOrder.LITTLE_ENDIAN);
            int frames=(int)Math.min(Math.min(BLOCK,buffer.remaining()/4),total-pos);
            java.util.Arrays.fill(mix,0);
            float peak=1;
            for(int k=0;k<frames;k++){
              long t=(pos+k)*1000000/RATE;
              long source=edit.start+t;
              if(source>=edit.left)source+=edit.right-edit.left;
              original.add(source,mix,k*2);
              music.add(offset+t,mix,k*2);
              peak=Math.max(peak,Math.max(Math.abs(mix[k*2]),Math.abs(mix[k*2+1])));
            }
            // Linked stereo peak limiter with headroom for AAC and gradual release.
            float limit=Math.min(1f,29200f/peak);
            gain=Math.min(gain,limit);
            for(int k=0;k<frames;k++){
              gain+=(limit-gain)*0.00012f;
              buffer.putShort((short)Math.round(mix[2*k]*gain));
              buffer.putShort((short)Math.round(mix[2*k+1]*gain));
            }
            sent=frames==0;
            aac.queueInputBuffer(i,0,frames*4,pos*1000000/RATE,sent?BUFFER_FLAG_END_OF_STREAM:0);
            pos+=frames;
          }
          i=aac.dequeueOutputBuffer(info,5000);
          if(i==INFO_OUTPUT_FORMAT_CHANGED){
            id=mux.addTrack(aac.getOutputFormat());
            mux.start();
          }else if(i>=0){
            if(info.size>0 && info.presentationTimeUs>=0 && info.presentationTimeUs<edit.duration &&
                (info.flags&BUFFER_FLAG_CODEC_CONFIG)==0){
              mux.writeSampleData(id,aac.getOutputBuffer(i),info);
              wrote=true;
            }
            aac.releaseOutputBuffer(i,false);
            if((info.flags&BUFFER_FLAG_END_OF_STREAM)!=0)break;
          }
        }
        if(!wrote)throw new IllegalStateException("Audio terlalu pendek");
        mux.stop();
        return true;
      }finally{
        aac.release();
        if(mux!=null)mux.release();
      }
    }
  }
}
