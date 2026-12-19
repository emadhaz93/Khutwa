package app.khutwa.deutsch.lernen;

import android.media.*;
import android.os.Bundle;
import android.speech.tts.*;
import java.io.*;
import java.nio.*;
import java.util.*;
import java.util.concurrent.*;

/** Offline-only phone TTS and explicitly selected local voice clips. Never calls a network API. */
final class StudioAudio {
    static final int RATE=StudioTimeline.RATE, MAX_SECONDS=16, MAX_BYTES=16*1024*1024;
    interface Cancel { boolean cancelled(); }
    static void check(Cancel c)throws InterruptedException{if(c.cancelled()||Thread.currentThread().isInterrupted())throw new InterruptedException("أُلغي الإنشاء.");}
    static Voice offlineVoice(TextToSpeech tts,String lang){
        if(tts==null)return null;
        Set<Voice> voices=tts.getVoices();if(voices==null)return null;
        Voice best=null;int score=Integer.MIN_VALUE;
        for(Voice v:voices){
            if(v==null||v.getLocale()==null||!lang.equals(v.getLocale().getLanguage())||v.isNetworkConnectionRequired())continue;
            if(v.getFeatures()!=null&&v.getFeatures().contains("notInstalled"))continue;
            int rank=v.getQuality()-v.getLatency()/4;
            if("de".equals(lang)&&"DE".equals(v.getLocale().getCountry()))rank+=1000;
            if("ar".equals(lang)&&"JO".equals(v.getLocale().getCountry()))rank+=1000;
            if(rank>score){score=rank;best=v;}
        }
        return best;
    }
    static float[] speak(TextToSpeech tts,String text,String lang,File dir,Cancel cancel)throws Exception{
        check(cancel);Voice v=offlineVoice(tts,lang);
        if(v==null)throw new IOException("الصوت المحلي "+("de".equals(lang)?"الألماني":"العربي")+" غير مثبّت. نزّل حزمة الصوت في إعدادات الهاتف أو أرفق تسجيلًا للمشهد.");
        if(tts.setVoice(v)!=TextToSpeech.SUCCESS)throw new IOException("تعذّر اختيار الصوت المحلي.");
        tts.setSpeechRate("de".equals(lang)?.88f:1f);
        String id="khutwa-studio-"+UUID.randomUUID();File wav=File.createTempFile("voice-",".wav",dir);
        CountDownLatch done=new CountDownLatch(1);boolean[] ok={false};
        try{
            tts.setOnUtteranceProgressListener(new UtteranceProgressListener(){
                @Override public void onStart(String utteranceId){}
                @Override public void onDone(String utteranceId){if(id.equals(utteranceId)){ok[0]=true;done.countDown();}}
                @Override public void onError(String utteranceId){if(id.equals(utteranceId))done.countDown();}
            });
            if(tts.synthesizeToFile(text,new Bundle(),wav,id)!=TextToSpeech.SUCCESS)throw new IOException("تعذّر بدء توليد الصوت المحلي.");
            long deadline=System.nanoTime()+TimeUnit.SECONDS.toNanos(35);
            while(!done.await(200,TimeUnit.MILLISECONDS)){check(cancel);if(System.nanoTime()>deadline)throw new IOException("انتهت مهلة توليد الصوت.");}
            if(!ok[0]||wav.length()<44)throw new IOException("لم ينتج محرّك الهاتف ملفًا صوتيًا كاملًا.");
            return read(wav,cancel);
        }finally{tts.stop();wav.delete();}
    }
    static float[] read(File file,Cancel cancel)throws Exception{
        check(cancel);if(!file.isFile()||file.length()<=0||file.length()>MAX_BYTES)throw new IOException("الملف الصوتي فارغ أو يتجاوز 16 MB.");
        byte[] header=new byte[12];
        try(InputStream in=new FileInputStream(file)){
            if(in.read(header)==12&&header[0]=='R'&&header[1]=='I'&&header[2]=='F'&&header[3]=='F'&&header[8]=='W'&&header[9]=='A'&&header[10]=='V'&&header[11]=='E')
                return wave(file);
        }
        return compressed(file,cancel);
    }
    static int le16(byte[] a,int i){return (a[i]&255)|((a[i+1]&255)<<8);}
    static long le32(byte[] a,int i){return (a[i]&255L)|((a[i+1]&255L)<<8)|((a[i+2]&255L)<<16)|((a[i+3]&255L)<<24);}
    static float[] wave(File file)throws IOException{
        byte[] b=java.nio.file.Files.readAllBytes(file.toPath());int rate=0,channels=0,bits=0,format=0,data=-1,length=0;
        for(int i=12;i+8<=b.length;){
            long l=le32(b,i+4);int p=i+8;if(l>b.length-p)throw new IOException("ملف WAV غير مكتمل.");
            if(b[i]=='f'&&b[i+1]=='m'&&b[i+2]=='t'&&l>=16){format=le16(b,p);channels=le16(b,p+2);rate=(int)le32(b,p+4);bits=le16(b,p+14);}
            if(b[i]=='d'&&b[i+1]=='a'&&b[i+2]=='t'&&b[i+3]=='a'){data=p;length=(int)l;}
            i=p+(int)l+((int)l&1);
        }
        if(data<0||channels<1||channels>8||rate<8000||rate>192000||!(format==1&&bits==16||format==3&&bits==32||format==1&&bits==8))throw new IOException("صيغة WAV غير مدعومة؛ استخدم PCM 16-bit أو MP3.");
        int enc=bits==8?AudioFormat.ENCODING_PCM_8BIT:format==3?AudioFormat.ENCODING_PCM_FLOAT:AudioFormat.ENCODING_PCM_16BIT;
        return convert(Arrays.copyOfRange(b,data,data+length),rate,channels,enc);
    }
    static float[] compressed(File file,Cancel cancel)throws Exception{
        MediaExtractor ext=new MediaExtractor();MediaCodec dec=null;
        try{
            ext.setDataSource(file.getAbsolutePath());MediaFormat fmt=null;int tr=-1;
            for(int i=0;i<ext.getTrackCount();i++){MediaFormat f=ext.getTrackFormat(i);String mime=f.getString(MediaFormat.KEY_MIME);if(mime!=null&&mime.startsWith("audio/")){fmt=f;tr=i;break;}}
            if(tr<0)throw new IOException("لم أجد مسارًا صوتيًا في الملف.");
            if(fmt.containsKey(MediaFormat.KEY_DURATION)&&fmt.getLong(MediaFormat.KEY_DURATION)>MAX_SECONDS*1000000L)throw new IOException("ملف المشهد أطول من 16 ثانية.");
            ext.selectTrack(tr);String mime=fmt.getString(MediaFormat.KEY_MIME);
            dec=MediaCodec.createDecoderByType(mime);dec.configure(fmt,null,null,0);dec.start();
            int rate=fmt.getInteger(MediaFormat.KEY_SAMPLE_RATE),ch=fmt.getInteger(MediaFormat.KEY_CHANNEL_COUNT),enc=AudioFormat.ENCODING_PCM_16BIT;
            ByteArrayOutputStream bytes=new ByteArrayOutputStream();MediaCodec.BufferInfo info=new MediaCodec.BufferInfo();boolean inputEnd=false,outputEnd=false;
            long deadline=System.nanoTime()+TimeUnit.SECONDS.toNanos(45);
            while(!outputEnd){
                check(cancel);if(System.nanoTime()>deadline)throw new IOException("انتهت مهلة قراءة ملف الصوت.");
                if(!inputEnd){int idx=dec.dequeueInputBuffer(10000);if(idx>=0){ByteBuffer buf=dec.getInputBuffer(idx);if(buf==null)throw new IOException("decoder buffer");buf.clear();int size=ext.readSampleData(buf,0);if(size<0){dec.queueInputBuffer(idx,0,0,0,MediaCodec.BUFFER_FLAG_END_OF_STREAM);inputEnd=true;}else{dec.queueInputBuffer(idx,0,size,ext.getSampleTime(),0);ext.advance();}}}
                int idx=dec.dequeueOutputBuffer(info,10000);
                if(idx==MediaCodec.INFO_OUTPUT_FORMAT_CHANGED){
                    MediaFormat f=dec.getOutputFormat();rate=f.getInteger(MediaFormat.KEY_SAMPLE_RATE);ch=f.getInteger(MediaFormat.KEY_CHANNEL_COUNT);
                    if(f.containsKey(MediaFormat.KEY_PCM_ENCODING))enc=f.getInteger(MediaFormat.KEY_PCM_ENCODING);
                }else if(idx>=0){
                    try{if(info.size>0&&(info.flags&MediaCodec.BUFFER_FLAG_CODEC_CONFIG)==0){ByteBuffer buf=dec.getOutputBuffer(idx);if(buf==null)throw new IOException("decoder output");buf.position(info.offset);buf.limit(info.offset+info.size);byte[] tmp=new byte[info.size];buf.get(tmp);if(bytes.size()+tmp.length>MAX_BYTES)throw new IOException("التسجيل أكبر من الحد المسموح.");bytes.write(tmp);}
                        outputEnd=(info.flags&MediaCodec.BUFFER_FLAG_END_OF_STREAM)!=0;
                    }finally{dec.releaseOutputBuffer(idx,false);}
                }
            }
            return convert(bytes.toByteArray(),rate,ch,enc);
        }finally{if(dec!=null){try{dec.stop();}catch(Exception ignored){}dec.release();}ext.release();}
    }
    static float[] convert(byte[] b,int rate,int channels,int enc)throws IOException{
        if(rate<8000||rate>192000||channels<1||channels>8)throw new IOException("إعداد صوت غير مدعوم.");
        int unit=enc==AudioFormat.ENCODING_PCM_FLOAT?4:enc==AudioFormat.ENCODING_PCM_16BIT?2:enc==AudioFormat.ENCODING_PCM_8BIT?1:0;
        if(unit==0)throw new IOException("تنسيق PCM غير مدعوم.");
        int n=b.length/(channels*unit);if(n<rate/15||n>(long)rate*MAX_SECONDS)throw new IOException("التسجيل قصير جدًا أو أطول من 16 ثانية.");
        ByteBuffer bb=ByteBuffer.wrap(b).order(ByteOrder.LITTLE_ENDIAN);float[] mono=new float[n];float peak=0;
        for(int i=0;i<n;i++){float sum=0;for(int j=0;j<channels;j++){float x=unit==4?bb.getFloat():unit==2?bb.getShort()/32768f:((bb.get()&255)-128)/128f;if(!Float.isFinite(x))x=0;sum+=x;}mono[i]=sum/channels;peak=Math.max(peak,Math.abs(mono[i]));}
        if(peak<.001f)throw new IOException("الملف الصوتي صامت. اختر تسجيلًا مسموعًا.");
        int resultLength=(int)((long)n*RATE/rate);float[] out=new float[resultLength];
        double mean=0;for(float x:mono)mean+=x*x;float rms=(float)Math.sqrt(mean/n);
        float gain=Math.min(.72f/peak,.15f/Math.max(.00001f,rms));
        for(int i=0;i<out.length;i++){double p=i*(double)rate/RATE;int a=Math.min(n-1,(int)p),z=Math.min(n-1,a+1);float t=(float)(p-a);float fade=Math.min(1f,Math.min(i,out.length-1-i)/(RATE*.012f));out[i]=(mono[a]*(1-t)+mono[z]*t)*gain*fade;}
        return out;
    }
    /** Mix all timed clips with a quiet, locally generated original instrumental loop. */
    static short[] mix(StudioTimeline timeline,boolean music,Cancel cancel)throws InterruptedException{
        int count=timeline.frames*StudioTimeline.SAMPLES_PER_FRAME;float[] out=new float[count];boolean[] active=new boolean[timeline.frames];
        for(StudioTimeline.Part p:timeline.parts)for(StudioTimeline.Clip clip:p.clips){
            int start=p.start+clip.at;int at=start*StudioTimeline.SAMPLES_PER_FRAME;
            Arrays.fill(active,start,Math.min(active.length,start+StudioTimeline.clipFrames(clip.pcm)),true);
            for(int i=0;i<clip.pcm.length&&at+i<count;i++)out[at+i]+=clip.pcm[i];
        }
        short[] pcm=new short[count];double[] notes={261.626,329.628,392.0,440.0,293.665,349.228,440.0,392.0};
        double musicGain=.075;
        for(int i=0;i<count;i++){
            if(i%RATE==0)check(cancel);
            double sec=i/(double)RATE,beat=sec/.60,b=beat-Math.floor(beat);int k=(int)beat;double age=b*.60;
            double wanted=active[i/StudioTimeline.SAMPLES_PER_FRAME]?.022:.075;
            musicGain+=(wanted-musicGain)*.0015;double quiet=musicGain;
            double env=Math.min(1.0,age/.012)*Math.exp(-age*7.5);
            double melody=Math.sin(2*Math.PI*notes[k%notes.length]*age)*env +.18*Math.sin(2*Math.PI*notes[k%notes.length]*2*age)*env;
            double bass=Math.sin(2*Math.PI*notes[(k/4*2)%notes.length]/2*age)*Math.exp(-age*8)*.50;
            double kick=Math.sin(2*Math.PI*(48*age+22*(1-Math.exp(-30*age))/30))*Math.exp(-age*18)*.35;
            double v=out[i]+(music?quiet*(melody+bass+kick):0);
            float fade=Math.min(1f,Math.min(i,count-1-i)/(RATE*.12f));
            pcm[i]=(short)Math.round(Math.max(-.96,Math.min(.96,v))*fade*32767);
        }
        return pcm;
    }
}
