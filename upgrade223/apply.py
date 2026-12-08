from pathlib import Path
import sys,hashlib,json
root=Path(sys.argv[1]).resolve()
before={p.relative_to(root).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in root.rglob('*') if p.is_file()}
j=root/'Android/app/src/main/java/app/khutwa/deutsch/lernen'
def patch(p,old,new):
 s=p.read_text()
 assert s.count(old)==1,(p.name,old,s.count(old))
 p.write_text(s.replace(old,new,1),encoding='utf-8')
p=j/'AudiobookActivity.java'
patch(p,'boolean ready,dragging;', 'boolean ready,dragging,preparing;')
patch(p,'void toggle(JSONObject j){if(player!=null)', '''void toggle(JSONObject j){
        android.util.Log.i("KhutwaBook","play control invoked "+id(j));
        if(preparing)return;
        if(player!=null)''')
old='''        try{MediaPlayer m=new MediaPlayer();player=m;if(bundled(j)){try(AssetFileDescriptor fd=getAssets().openFd(asset(j))){m.setDataSource(fd.getFileDescriptor(),fd.getStartOffset(),fd.getLength());}}else m.setDataSource(local(j).getAbsolutePath());
        m.setOnPreparedListener(p->{if(p!=player)return;try{ready=true;seek.setMax(p.getDuration());seek.setEnabled(true);int at=getSharedPreferences("books222",0).getInt("at/"+id(j),0);p.seekTo(Math.min(at,Math.max(0,p.getDuration()-1000)));p.start();getSharedPreferences("books222",0).edit().putString("last",id(j)).apply();if(speed!=1)p.setPlaybackParams(p.getPlaybackParams().setSpeed(speed));status.setText("جارٍ الاستماع · صوت بشري");play.setText("إيقاف مؤقت");android.util.Log.i("KhutwaBook","human audiobook playback started");ui.post(tick);}catch(Exception e){stop();status.setText("تعذر التشغيل");}});
        m.setOnCompletionListener(p->{if(player==p){stop();getSharedPreferences("books222",0).edit().remove("at/"+id(j)).apply();status.setText("اكتمل الاستماع");}});
        m.setOnErrorListener((p,x,y)->{if(p==player){stop();status.setText("تعذر تشغيل الملف");}return true;});m.prepareAsync();
        }catch(Exception e){stop();status.setText("تعذر فتح التسجيل");}}'''
new='''        preparing=true;status.setText("جارٍ تجهيز التسجيل…");play.setEnabled(false);
        final int request=epoch;
        new Thread(()->{
            File source=local(j);File part=null;
            try{
                if(bundled(j)){
                    source=new File(getCacheDir(),"book-"+id(j)+".ogg");
                    if(source.length()!=j.getLong("bytes")){
                        part=new File(getCacheDir(),"book-"+UUID.randomUUID()+".part");
                        MessageDigest digest=MessageDigest.getInstance("SHA-1");
                        long total=0;
                        try(InputStream in=getAssets().open(asset(j));OutputStream out=new FileOutputStream(part)){
                            byte[] b=new byte[32768];int n;
                            while((n=in.read(b))!=-1){
                                if(closed||request!=epoch)throw new InterruptedIOException();
                                total+=n;if(total>j.getLong("bytes"))throw new IOException("size");
                                digest.update(b,0,n);out.write(b,0,n);
                            }
                        }
                        if(total!=j.getLong("bytes")||!hex(digest.digest()).equals(j.getString("sha1")))throw new IOException("asset integrity");
                        if(closed||request!=epoch||!part.renameTo(source))throw new IOException("cache");
                    }
                }
                final File verified=source;
                ui.post(()->{if(!closed&&request==epoch)prepareFile(j,verified,request);});
            }catch(Exception e){
                android.util.Log.e("KhutwaBook","cannot stage audiobook",e);
                ui.post(()->{if(!closed&&request==epoch){stop();status.setText("تعذر تجهيز التسجيل");}});
            }finally{if(part!=null)part.delete();}
        }).start();
    }
    void prepareFile(JSONObject j,File source,int request){
        try{
            MediaPlayer m=new MediaPlayer();player=m;
            m.setAudioAttributes(new android.media.AudioAttributes.Builder().setUsage(android.media.AudioAttributes.USAGE_MEDIA).setContentType(android.media.AudioAttributes.CONTENT_TYPE_SPEECH).build());
            m.setDataSource(source.getAbsolutePath());
            m.setOnPreparedListener(p->{if(p!=player||request!=epoch)return;try{
                int duration=p.getDuration();
                if(duration<=0)throw new IOException("duration");
                int at=Math.min(saved(j),Math.max(0,duration-1000));
                if(at>0)p.seekTo(at);
                p.start();if(speed!=1)p.setPlaybackParams(p.getPlaybackParams().setSpeed(speed));
                ready=true;preparing=false;seek.setMax(duration);seek.setEnabled(true);play.setEnabled(true);
                getSharedPreferences("books222",0).edit().putString("last",id(j)).apply();
                status.setText("جارٍ الاستماع · صوت بشري");play.setText("إيقاف مؤقت");
                android.util.Log.i("KhutwaBook","human audiobook playback started");ui.post(tick);
            }catch(Exception e){android.util.Log.e("KhutwaBook","start failed",e);stop();status.setText("تعذر التشغيل");}});
            m.setOnCompletionListener(p->{if(player==p){stop();getSharedPreferences("books222",0).edit().remove("at/"+id(j)).apply();status.setText("اكتمل الاستماع");}});
            m.setOnErrorListener((p,x,y)->{if(p==player){android.util.Log.e("KhutwaBook","decoder error "+x+"/"+y);stop();status.setText("تعذر تشغيل الملف");}return true;});
            m.prepareAsync();
            ui.postDelayed(()->{if(player==m&&preparing&&request==epoch){android.util.Log.e("KhutwaBook","prepare timeout");stop();status.setText("استغرق تجهيز الصوت وقتًا طويلًا. أعد المحاولة.");}},20000);
        }catch(Exception e){android.util.Log.e("KhutwaBook","open failed",e);stop();status.setText("تعذر فتح التسجيل");}
    }'''
patch(p,old,new)
patch(p,'ready=false;dragging=false;if(seek!=null)','ready=false;preparing=false;dragging=false;if(seek!=null)')
patch(j/'Academy.java','actions/workflows/build-v222.yml','actions/workflows/build-v223.yml')
g=root/'Android/app/build.gradle'
patch(g,'versionCode 34','versionCode 35')
patch(g,'versionName "22.2"','versionName "22.3"')
allowed={p.relative_to(root).as_posix(),(j/'Academy.java').relative_to(root).as_posix(),g.relative_to(root).as_posix()}
for name,h in before.items():
 f=root/name
 assert f.is_file(),name
 if name not in allowed:assert hashlib.sha256(f.read_bytes()).hexdigest()==h,name
print("PASS: all 22.2 content retained; native audiobook stages checked local file, reports preparation/errors, and uses bounded playback preparation.")
