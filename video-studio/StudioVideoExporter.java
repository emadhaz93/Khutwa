package app.khutwa.deutsch.lernen;

import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.media.*;
import android.opengl.*;
import android.view.Surface;
import java.io.*;
import java.nio.*;
import java.util.concurrent.TimeUnit;

/** Encodes AVC + AAC-LC and multiplexes a real MP4 on device. No FFmpeg or internet dependency. */
final class StudioVideoExporter {
    static final int W=StudioRenderer.W,H=StudioRenderer.H,FPS=StudioTimeline.FPS, RATE=StudioTimeline.RATE;
    interface Progress { void update(int value,String stage); }
    static void export(StudioTimeline timeline,boolean music,File target,File cache,StudioAudio.Cancel cancel,Progress progress)throws Exception{
        File video=File.createTempFile("video-track-",".mp4",cache),audio=File.createTempFile("audio-track-",".m4a",cache);
        boolean ok=false;
        try{
            progress.update(8,"جارٍ تحريك الشخصيات…");
            renderVideo(timeline,video,cancel,progress);
            StudioAudio.check(cancel);progress.update(79,"جارٍ ترميز الصوت…");
            short[] pcm=StudioAudio.mix(timeline,music,cancel);
            int peak=0;for(short s:pcm)peak=Math.max(peak,Math.abs((int)s));
            if(peak<20)throw new IOException("لا يوجد صوت مسموع. فعّل الموسيقى أو أضف تعليقًا صوتيًا.");
            encodeAudio(pcm,audio,cancel);
            StudioAudio.check(cancel);progress.update(92,"جارٍ دمج الصورة والصوت…");
            mux(video,audio,target,cancel);verify(target,timeline.frames);
            ok=true;progress.update(100,"الفيديو جاهز");
        }finally{video.delete();audio.delete();if(!ok)target.delete();}
    }
    static void renderVideo(StudioTimeline t,File out,StudioAudio.Cancel cancel,Progress progress)throws Exception{
        MediaCodec codec=null;Surface surface=null;Egl egl=null;Bitmap bmp=null;TrackWriter writer=null;
        try{
            MediaFormat f=MediaFormat.createVideoFormat(MediaFormat.MIMETYPE_VIDEO_AVC,W,H);
            f.setInteger(MediaFormat.KEY_COLOR_FORMAT,MediaCodecInfo.CodecCapabilities.COLOR_FormatSurface);
            f.setInteger(MediaFormat.KEY_BIT_RATE,1800000);f.setInteger(MediaFormat.KEY_FRAME_RATE,FPS);f.setInteger(MediaFormat.KEY_I_FRAME_INTERVAL,1);
            codec=MediaCodec.createEncoderByType(MediaFormat.MIMETYPE_VIDEO_AVC);codec.configure(f,null,null,MediaCodec.CONFIGURE_FLAG_ENCODE);
            surface=codec.createInputSurface();codec.start();writer=new TrackWriter(out);egl=new Egl(surface);
            bmp=Bitmap.createBitmap(W,H,Bitmap.Config.ARGB_8888);Canvas c=new Canvas(bmp);StudioRenderer renderer=new StudioRenderer(t);
            for(int i=0;i<t.frames;i++){
                StudioAudio.check(cancel);writer.drain(codec,false,cancel);renderer.frame(c,i);
                egl.draw(bmp,i*1000000000L/FPS);writer.drain(codec,false,cancel);
                if(i%12==0)progress.update(8+69*i/Math.max(1,t.frames),"جارٍ تحريك الشخصيات… "+(i*100/t.frames)+"%");
            }
            codec.signalEndOfInputStream();writer.drain(codec,true,cancel);
            if(writer.samples==0)throw new IOException("لم ينتج مشفّر الفيديو أي إطارات.");
            writer.finish();
        }finally{
            if(egl!=null)egl.close();if(bmp!=null)bmp.recycle();
            if(codec!=null){try{codec.stop();}catch(Exception ignored){}codec.release();}
            if(surface!=null)surface.release();if(writer!=null)writer.close();
        }
    }
    static void encodeAudio(short[] pcm,File out,StudioAudio.Cancel cancel)throws Exception{
        MediaCodec codec=null;TrackWriter writer=null;
        try{
            MediaFormat f=MediaFormat.createAudioFormat(MediaFormat.MIMETYPE_AUDIO_AAC,RATE,1);
            f.setInteger(MediaFormat.KEY_AAC_PROFILE,MediaCodecInfo.CodecProfileLevel.AACObjectLC);f.setInteger(MediaFormat.KEY_BIT_RATE,128000);f.setInteger(MediaFormat.KEY_MAX_INPUT_SIZE,16384);
            codec=MediaCodec.createEncoderByType(MediaFormat.MIMETYPE_AUDIO_AAC);codec.configure(f,null,null,MediaCodec.CONFIGURE_FLAG_ENCODE);codec.start();writer=new TrackWriter(out);
            int pos=0;boolean eos=false;long deadline=System.nanoTime()+TimeUnit.SECONDS.toNanos(90);
            while(!eos){
                StudioAudio.check(cancel);if(System.nanoTime()>deadline)throw new IOException("انتهت مهلة مشفّر الصوت.");
                writer.drain(codec,false,cancel);
                int idx=codec.dequeueInputBuffer(10000);if(idx<0)continue;
                ByteBuffer b=codec.getInputBuffer(idx);if(b==null)throw new IOException("audio input");b.clear();b.order(ByteOrder.LITTLE_ENDIAN);
                int n=Math.min(pcm.length-pos,b.remaining()/2);long pts=pos*1000000L/RATE;
                if(n>0){for(int i=0;i<n;i++)b.putShort(pcm[pos+i]);codec.queueInputBuffer(idx,0,n*2,pts,0);pos+=n;}
                else{codec.queueInputBuffer(idx,0,0,pts,MediaCodec.BUFFER_FLAG_END_OF_STREAM);eos=true;}
            }
            writer.drain(codec,true,cancel);if(writer.samples==0)throw new IOException("لم ينتج مشفّر الصوت أي عينات.");writer.finish();
        }finally{if(codec!=null){try{codec.stop();}catch(Exception ignored){}codec.release();}if(writer!=null)writer.close();}
    }
    private static final class TrackWriter {
        final MediaMuxer mux;final MediaCodec.BufferInfo info=new MediaCodec.BufferInfo();
        int track=-1,samples=0;boolean started=false,stopped=false,released=false;
        TrackWriter(File file)throws IOException{mux=new MediaMuxer(file.getAbsolutePath(),MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4);}
        void drain(MediaCodec codec,boolean eos,StudioAudio.Cancel cancel)throws Exception{
            long deadline=System.nanoTime()+TimeUnit.SECONDS.toNanos(30);
            while(true){
                StudioAudio.check(cancel);if(eos&&System.nanoTime()>deadline)throw new IOException("انتهت مهلة إغلاق المشفّر.");
                int index=codec.dequeueOutputBuffer(info,eos?10000:0);
                if(index==MediaCodec.INFO_TRY_AGAIN_LATER){if(!eos)return;continue;}
                if(index==MediaCodec.INFO_OUTPUT_FORMAT_CHANGED){
                    if(started)throw new IOException("format changed twice");track=mux.addTrack(codec.getOutputFormat());mux.start();started=true;continue;
                }
                if(index<0)continue;
                boolean end=(info.flags&MediaCodec.BUFFER_FLAG_END_OF_STREAM)!=0;
                try{
                    if((info.flags&MediaCodec.BUFFER_FLAG_CODEC_CONFIG)==0&&info.size>0){
                        if(!started)throw new IOException("output before format");ByteBuffer b=codec.getOutputBuffer(index);if(b==null)throw new IOException("encoder output");
                        b.position(info.offset);b.limit(info.offset+info.size);mux.writeSampleData(track,b,info);samples++;
                    }
                }finally{codec.releaseOutputBuffer(index,false);}
                if(end)return;
            }
        }
        void finish(){if(started&&!stopped){mux.stop();stopped=true;}}
        void close(){if(released)return;try{finish();}catch(Exception ignored){}try{mux.release();}catch(Exception ignored){}released=true;}
    }
    static int track(MediaExtractor e,String prefix)throws IOException{for(int i=0;i<e.getTrackCount();i++){String m=e.getTrackFormat(i).getString(MediaFormat.KEY_MIME);if(m!=null&&m.startsWith(prefix))return i;}throw new IOException("المسار "+prefix+" مفقود.");}
    static void mux(File video,File audio,File out,StudioAudio.Cancel cancel)throws Exception{
        MediaExtractor v=new MediaExtractor(),a=new MediaExtractor();MediaMuxer m=null;boolean started=false,stopped=false;
        try{
            v.setDataSource(video.getAbsolutePath());a.setDataSource(audio.getAbsolutePath());
            int vt=track(v,"video/"),at=track(a,"audio/");v.selectTrack(vt);a.selectTrack(at);
            m=new MediaMuxer(out.getAbsolutePath(),MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4);
            int vOut=m.addTrack(v.getTrackFormat(vt)),aOut=m.addTrack(a.getTrackFormat(at));m.start();started=true;
            ByteBuffer buffer=ByteBuffer.allocateDirect(4*1024*1024);MediaCodec.BufferInfo info=new MediaCodec.BufferInfo();
            while(v.getSampleTime()>=0||a.getSampleTime()>=0){
                StudioAudio.check(cancel);boolean useV=v.getSampleTime()>=0&&(a.getSampleTime()<0||v.getSampleTime()<=a.getSampleTime());
                MediaExtractor e=useV?v:a;buffer.clear();int n=e.readSampleData(buffer,0);
                if(n<0)throw new IOException("ملف مسار غير مكتمل.");
                if(n>buffer.capacity())throw new IOException("عينة أكبر من الحد المسموح.");
                info.set(0,n,e.getSampleTime(),(e.getSampleFlags()&MediaExtractor.SAMPLE_FLAG_SYNC)!=0?MediaCodec.BUFFER_FLAG_KEY_FRAME:0);
                buffer.position(0);buffer.limit(n);m.writeSampleData(useV?vOut:aOut,buffer,info);e.advance();
            }
            m.stop();stopped=true;
        }finally{if(m!=null){if(started&&!stopped)try{m.stop();}catch(Exception ignored){}m.release();}v.release();a.release();}
    }
    static void verify(File f,int frames)throws Exception{
        if(!f.isFile()||f.length()<1024)throw new IOException("ملف الفيديو فارغ.");
        MediaExtractor ex=new MediaExtractor();try{
            ex.setDataSource(f.getAbsolutePath());int v=track(ex,"video/"),a=track(ex,"audio/");
            MediaFormat vf=ex.getTrackFormat(v),af=ex.getTrackFormat(a);
            if(vf.getInteger(MediaFormat.KEY_WIDTH)!=W||vf.getInteger(MediaFormat.KEY_HEIGHT)!=H||!MediaFormat.MIMETYPE_VIDEO_AVC.equals(vf.getString(MediaFormat.KEY_MIME))||!MediaFormat.MIMETYPE_AUDIO_AAC.equals(af.getString(MediaFormat.KEY_MIME)))throw new IOException("صيغة فيديو غير صحيحة.");
            long expected=frames*1000000L/FPS;
            for(MediaFormat fmt:new MediaFormat[]{vf,af})if(!fmt.containsKey(MediaFormat.KEY_DURATION)||Math.abs(fmt.getLong(MediaFormat.KEY_DURATION)-expected)>500000L)throw new IOException("مدة الصوت والصورة غير متطابقة.");
            ByteBuffer sample=ByteBuffer.allocateDirect(4*1024*1024);
            ex.selectTrack(a);ex.seekTo(0,MediaExtractor.SEEK_TO_CLOSEST_SYNC);if(ex.getSampleTime()<0||ex.readSampleData(sample,0)<=0)throw new IOException("مسار الصوت بلا عينات.");ex.unselectTrack(a);sample.clear();ex.selectTrack(v);ex.seekTo(0,MediaExtractor.SEEK_TO_CLOSEST_SYNC);if(ex.getSampleTime()<0||ex.readSampleData(sample,0)<=0)throw new IOException("مسار الفيديو بلا إطارات.");
            android.util.Log.i("KhutwaVideoStudio","MP4 verified video=720x1280 audio=AAC frames="+frames+" bytes="+f.length());
        }finally{ex.release();}
    }
    /** Canvas bitmap -> GLES texture -> recordable MediaCodec input surface with exact timestamps. */
    private static final class Egl {
        EGLDisplay display=EGL14.EGL_NO_DISPLAY;EGLContext context=EGL14.EGL_NO_CONTEXT;EGLSurface surface=EGL14.EGL_NO_SURFACE;
        int program,texture,pos,uv,sampler;boolean uploaded;
        final FloatBuffer vertices=buffer(new float[]{-1,-1, 1,-1, -1,1, 1,1});
        final FloatBuffer coords=buffer(new float[]{0,1, 1,1, 0,0, 1,0});
        Egl(Surface target)throws IOException{
            try{
                display=EGL14.eglGetDisplay(EGL14.EGL_DEFAULT_DISPLAY);if(display==EGL14.EGL_NO_DISPLAY)throw new IOException("EGL display");
                int[] version=new int[2];if(!EGL14.eglInitialize(display,version,0,version,1))throw new IOException("EGL init");
                int[] attrs={EGL14.EGL_RED_SIZE,8,EGL14.EGL_GREEN_SIZE,8,EGL14.EGL_BLUE_SIZE,8,EGL14.EGL_ALPHA_SIZE,8,EGL14.EGL_RENDERABLE_TYPE,EGL14.EGL_OPENGL_ES2_BIT,EGL14.EGL_SURFACE_TYPE,EGL14.EGL_WINDOW_BIT,0x3142,1,EGL14.EGL_NONE};
                EGLConfig[] configs=new EGLConfig[1];int[] num=new int[1];
                if(!EGL14.eglChooseConfig(display,attrs,0,configs,0,1,num,0)||num[0]==0)throw new IOException("لا يدعم الهاتف ترميز الفيديو المطلوب.");
                context=EGL14.eglCreateContext(display,configs[0],EGL14.EGL_NO_CONTEXT,new int[]{EGL14.EGL_CONTEXT_CLIENT_VERSION,2,EGL14.EGL_NONE},0);
                surface=EGL14.eglCreateWindowSurface(display,configs[0],target,new int[]{EGL14.EGL_NONE},0);
                if(context==EGL14.EGL_NO_CONTEXT||surface==EGL14.EGL_NO_SURFACE||!EGL14.eglMakeCurrent(display,surface,surface,context))throw new IOException("EGL surface");
                int vs=shader(GLES20.GL_VERTEX_SHADER,"attribute vec2 aPosition; attribute vec2 aTex; varying vec2 vTex; void main(){gl_Position=vec4(aPosition,0.,1.);vTex=aTex;}");
                int fs=shader(GLES20.GL_FRAGMENT_SHADER,"precision mediump float; varying vec2 vTex; uniform sampler2D tex; void main(){gl_FragColor=texture2D(tex,vTex);}");
                program=GLES20.glCreateProgram();GLES20.glAttachShader(program,vs);GLES20.glAttachShader(program,fs);GLES20.glLinkProgram(program);GLES20.glDeleteShader(vs);GLES20.glDeleteShader(fs);
                int[] status=new int[1];GLES20.glGetProgramiv(program,GLES20.GL_LINK_STATUS,status,0);if(status[0]==0)throw new IOException("GL link");
                pos=GLES20.glGetAttribLocation(program,"aPosition");uv=GLES20.glGetAttribLocation(program,"aTex");sampler=GLES20.glGetUniformLocation(program,"tex");
                int[] tex=new int[1];GLES20.glGenTextures(1,tex,0);texture=tex[0];GLES20.glBindTexture(GLES20.GL_TEXTURE_2D,texture);
                GLES20.glTexParameteri(GLES20.GL_TEXTURE_2D,GLES20.GL_TEXTURE_MIN_FILTER,GLES20.GL_LINEAR);GLES20.glTexParameteri(GLES20.GL_TEXTURE_2D,GLES20.GL_TEXTURE_MAG_FILTER,GLES20.GL_LINEAR);
                GLES20.glTexParameteri(GLES20.GL_TEXTURE_2D,GLES20.GL_TEXTURE_WRAP_S,GLES20.GL_CLAMP_TO_EDGE);GLES20.glTexParameteri(GLES20.GL_TEXTURE_2D,GLES20.GL_TEXTURE_WRAP_T,GLES20.GL_CLAMP_TO_EDGE);
            }catch(Exception e){close();if(e instanceof IOException)throw (IOException)e;throw new IOException("تعذّر تجهيز مشفّر الرسوم.",e);}
        }
        static FloatBuffer buffer(float[] x){FloatBuffer b=ByteBuffer.allocateDirect(x.length*4).order(ByteOrder.nativeOrder()).asFloatBuffer();b.put(x).position(0);return b;}
        static int shader(int type,String s)throws IOException{int n=GLES20.glCreateShader(type);GLES20.glShaderSource(n,s);GLES20.glCompileShader(n);int[] ok=new int[1];GLES20.glGetShaderiv(n,GLES20.GL_COMPILE_STATUS,ok,0);if(ok[0]==0){GLES20.glDeleteShader(n);throw new IOException("GL shader");}return n;}
        void draw(Bitmap b,long ns)throws IOException{
            GLES20.glViewport(0,0,W,H);GLES20.glUseProgram(program);GLES20.glActiveTexture(GLES20.GL_TEXTURE0);GLES20.glBindTexture(GLES20.GL_TEXTURE_2D,texture);
            if(!uploaded){GLUtils.texImage2D(GLES20.GL_TEXTURE_2D,0,b,0);uploaded=true;}else GLUtils.texSubImage2D(GLES20.GL_TEXTURE_2D,0,0,0,b);
            GLES20.glUniform1i(sampler,0);vertices.position(0);coords.position(0);GLES20.glEnableVertexAttribArray(pos);GLES20.glEnableVertexAttribArray(uv);
            GLES20.glVertexAttribPointer(pos,2,GLES20.GL_FLOAT,false,0,vertices);GLES20.glVertexAttribPointer(uv,2,GLES20.GL_FLOAT,false,0,coords);GLES20.glDrawArrays(GLES20.GL_TRIANGLE_STRIP,0,4);
            if(GLES20.glGetError()!=GLES20.GL_NO_ERROR||!EGLExt.eglPresentationTimeANDROID(display,surface,ns)||!EGL14.eglSwapBuffers(display,surface))throw new IOException("تعذّر إرسال إطار إلى مشفّر الفيديو.");
        }
        void close(){
            if(display!=EGL14.EGL_NO_DISPLAY){if(context!=EGL14.EGL_NO_CONTEXT&&surface!=EGL14.EGL_NO_SURFACE){try{GLES20.glDeleteTextures(1,new int[]{texture},0);GLES20.glDeleteProgram(program);}catch(Exception ignored){}}
            EGL14.eglMakeCurrent(display,EGL14.EGL_NO_SURFACE,EGL14.EGL_NO_SURFACE,EGL14.EGL_NO_CONTEXT);
            if(surface!=EGL14.EGL_NO_SURFACE)EGL14.eglDestroySurface(display,surface);if(context!=EGL14.EGL_NO_CONTEXT)EGL14.eglDestroyContext(display,context);EGL14.eglReleaseThread();EGL14.eglTerminate(display);}
            display=EGL14.EGL_NO_DISPLAY;surface=EGL14.EGL_NO_SURFACE;context=EGL14.EGL_NO_CONTEXT;
        }
    }
}
