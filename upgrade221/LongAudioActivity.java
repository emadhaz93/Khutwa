package app.khutwa.deutsch.lernen;

import android.app.*;
import android.os.*;
import android.content.*;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.media.MediaPlayer;
import android.net.Uri;
import android.view.*;
import android.widget.*;
import java.io.*;
import java.net.*;
import java.util.*;

/** Full FSI tapes, fetched only by explicit user action. No generated recordings. */
public final class LongAudioActivity extends Activity {
    static final int NAVY=0xff153c5d, TEAL=0xff147f80, GOLD=0xffffc98a;
    static final String FSI="https://fsi-languages.yojik.eu/languages/oldfsi/languages/german-basic-course.html";
    static final int[] UNITS={1,3,5,8,12,18,24};
    static final String[] LEVELS={"تمهيدي","مبتدئ","مبتدئ+","متوسط","متوسط+","متقدم","متقدم+"};
    final Handler ui=new Handler(Looper.getMainLooper());
    LinearLayout body; MediaPlayer player; SeekBar seek;TextView state,clock,play,rate;
    volatile int generation; boolean ready,dragging; volatile boolean disposed;
    volatile HttpURLConnection connection; float speed=1; int selected=-1;
    File cache; int dp(int i){return Math.round(i*getResources().getDisplayMetrics().density);}
    GradientDrawable bg(int x,int y,int r){GradientDrawable d=new GradientDrawable(GradientDrawable.Orientation.TL_BR,new int[]{x,y});d.setCornerRadius(dp(r));return d;}
    TextView text(LinearLayout p,String v,int size,int col,boolean bold){TextView t=new TextView(this);t.setText(v);t.setTextSize(size);t.setTextColor(col);t.setTypeface(Typeface.DEFAULT,bold?1:0);t.setPadding(dp(4),dp(5),dp(4),dp(5));p.addView(t);return t;}
    TextView btn(LinearLayout p,String v,Runnable r,boolean gold){TextView t=text(p,v,14,NAVY,true);t.setGravity(Gravity.CENTER);t.setMinHeight(dp(48));t.setBackground(bg(gold?0xffffe1b5:Color.WHITE,gold?GOLD:0xffe4ebf6,14));LinearLayout.LayoutParams lp=(LinearLayout.LayoutParams)t.getLayoutParams();lp.topMargin=dp(6);t.setFocusable(true);t.setOnClickListener(w->r.run());return t;}
    LinearLayout card(int c,int d){LinearLayout l=new LinearLayout(this);l.setOrientation(1);l.setPadding(dp(12),dp(10),dp(12),dp(10));l.setBackground(bg(c,d,21));LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(-1,-2);lp.topMargin=dp(9);body.addView(l,lp);return l;}
    void page(String title){ScrollView s=new ScrollView(this);body=new LinearLayout(this);body.setOrientation(1);body.setLayoutDirection(View.LAYOUT_DIRECTION_RTL);body.setPadding(dp(13),dp(12),dp(13),dp(24));body.setBackground(bg(0xffdfebf5,0xfff7eef1,0));s.addView(body);setContentView(s);
      LinearLayout h=card(NAVY,TEAL);text(h,title,25,Color.WHITE,true);btn(h,"رجوع",()->{if(selected>=0){cancel();catalog();}else finish();},false);}
    @Override public void onCreate(Bundle b){super.onCreate(b);cache=new File(getFilesDir(),"fsi-full");cache.mkdirs();if("books".equals(getIntent().getStringExtra("mode")))books();else catalog();}
    static String url(int unit){int vol=unit<=12?1:2;return "https://fsi-languages.yojik.eu/languages/oldfsi/languages/German/Basic/Volume%20"+vol+"/FSI%20-%20German%20Basic%20Course%20-%20Volume%20"+vol+"%20-%20Unit%20"+String.format(Locale.ROOT,"%02d",unit)+"%20"+unit+".1.mp3";}
    File file(int unit){return new File(cache,"fsi-unit-"+unit+".mp3");}
    void catalog(){selected=-1;page("Podcast · الاستماع الطويل");text(body,"أشرطة FSI البشرية الكاملة، مرتبة حسب ترتيب الدورة الأصلية. تصنيف الصعوبة تقريبي وليس اعتماد CEFR. تحتوي بعض الأشرطة على تعليمات إنجليزية وأساليب قديمة؛ ليست حلقات أصلية حديثة.",14,NAVY,false);
        for(int i=0;i<UNITS.length;i++){int n=i;LinearLayout p=card(Color.WHITE,0xffe4eaf6);text(p,"◉   FSI • Einheit "+UNITS[i],19,NAVY,true);text(p,LEVELS[i]+" · الشريط "+UNITS[i]+".1 · "+(file(UNITS[i]).isFile()?"متاح دون إنترنت":"يحتاج تنزيلًا"),13,NAVY,false);btn(p,"فتح الحلقة",()->episode(n),true);}
        btn(body,"البودكاست القصير السابق",()->{startActivity(new Intent(this,SpeakActivity.class).putExtra("entry","podcast"));},false);
        btn(body,"المصدر والترخيص",()->external(FSI),false);
    }
    void external(String u){try{startActivity(new Intent(Intent.ACTION_VIEW,Uri.parse(u)));}catch(Exception e){new AlertDialog.Builder(this).setMessage(u).setPositiveButton("موافق",null).show();}}
    void books(){selected=-1;page("الكتب المسموعة");text(body,"مكتبة استماع خارجية أصلية بالألمانية. LibriVox يصرح بالملكية العامة في الولايات المتحدة فقط؛ تحقق من القانون المحلي قبل التنزيل أو إعادة الاستخدام. لا نعيد توزيع الملفات داخل APK.",14,NAVY,false);
        for(String[] r:new String[][]{{"Märchen 1 • Grimm","4:55:03 · 38 فصلًا","https://librivox.org/maerchen-by-grimm-1/"},{"Märchen 2 • Grimm","مجموعة قصص مسموعة","https://librivox.org/maerchen-by-grimm-2/"},{"Ausgewählte Märchen","مختارات بصوت متطوعين","https://librivox.org/maerchen-der-brueder-grimm-by-jacob-wilhelm-grimm/"}}){LinearLayout p=card(Color.WHITE,0xffe2eee9);text(p,r[0],18,NAVY,true);text(p,r[1],13,NAVY,false);btn(p,"فتح الكتاب والاستماع من المصدر",()->external(r[2]),true);}
    }
    void episode(int n){cancel();selected=n;int unit=UNITS[n];page("Einheit "+unit+" • FSI");
      LinearLayout p=card(NAVY,TEAL);text(p,"الشريط البشري الكامل "+unit+".1",19,Color.WHITE,true);state=text(p,file(unit).isFile()?"متاح محليًا":"نزّل التسجيل أولًا",14,Color.WHITE,false);
      seek=new SeekBar(this);seek.setMax(1);seek.setEnabled(false);p.addView(seek);clock=text(p,"0:00 / —",13,Color.WHITE,false);
      seek.setOnSeekBarChangeListener(new SeekBar.OnSeekBarChangeListener(){public void onStartTrackingTouch(SeekBar s){dragging=true;}public void onStopTrackingTouch(SeekBar s){if(ready&&player!=null)player.seekTo(s.getProgress());dragging=false;}public void onProgressChanged(SeekBar s,int v,boolean from){if(from&&ready)clock.setText(time(v)+" / "+time(s.getMax()));}});
      play=btn(p,"تشغيل / إيقاف",()->{if(file(unit).isFile())toggle(unit);else new AlertDialog.Builder(this).setTitle("تنزيل التسجيل الأصلي").setMessage("سيُنزّل ملف MP3 من FSI إلى مساحة التطبيق. قد يصل حجم الشريط إلى 40 MB. لا يرسل التطبيق بياناتك أو صوتك إلى المصدر.").setPositiveButton("تنزيل",(d,w)->download(unit)).setNegativeButton("إلغاء",null).show();},true);
      rate=btn(p,"السرعة 1×",()->{speed=speed==.75f?1f:speed==1f?1.25f:.75f;rate.setText("السرعة "+speed+"×");if(ready&&player!=null)try{boolean running=player.isPlaying();player.setPlaybackParams(player.getPlaybackParams().setSpeed(speed));if(!running)player.pause();}catch(Exception ignored){}},false);
      btn(p,"رجوع 15 ثانية",()->skip(-15000),false);btn(p,"تقديم 15 ثانية",()->skip(15000),false);
      btn(body,"حذف النسخة المنزلة",()->{cancel();file(unit).delete();getSharedPreferences("fsi221",0).edit().remove("at/"+unit).apply();episode(n);},false);
      text(body,"لا يوجد نص زمني كامل مطابق لهذه الأشرطة. افتح النص الدراسي الأصلي من المصدر أو تدرّب على مقاطع قصيرة موثقة النص.",14,NAVY,false);
      btn(body,"نص الدورة والترخيص من المصدر",()->external(FSI),false);
      btn(body,"Shadowing · المقاطع المطابقة للنص",()->{cancel();startActivity(new Intent(this,SpeakActivity.class).putExtra("entry","shadow"));},true);
    }
    void download(int unit){cancel();int request=generation;state.setText("جارٍ التنزيل…");play.setEnabled(false);
      new Thread(()->{File temp=new File(cache,"fsi-unit-"+unit+"-"+UUID.randomUUID()+".part");HttpURLConnection c=null;try{
         c=(HttpURLConnection)new URL(url(unit)).openConnection();connection=c;c.setInstanceFollowRedirects(false);c.setConnectTimeout(12000);c.setReadTimeout(15000);if(c.getResponseCode()!=200)throw new IOException();
         long size=c.getContentLengthLong();if(size>42_000_000L)throw new IOException();long total=0;try(InputStream in=c.getInputStream();OutputStream out=new FileOutputStream(temp)){byte[] buf=new byte[16384];int k;while((k=in.read(buf))!=-1){if(disposed||request!=generation)throw new InterruptedIOException();total+=k;if(total>42_000_000L)throw new IOException();out.write(buf,0,k);}}
         if(total<100_000||(size>0&&size!=total))throw new IOException();android.media.MediaMetadataRetriever meta=new android.media.MediaMetadataRetriever();try{meta.setDataSource(temp.getAbsolutePath());String dur=meta.extractMetadata(android.media.MediaMetadataRetriever.METADATA_KEY_DURATION);if(dur==null||Long.parseLong(dur)<180000)throw new IOException();}finally{meta.release();}
         if(request!=generation||disposed||!temp.renameTo(file(unit)))throw new IOException();
         runOnUiThread(()->{if(request==generation&&!disposed){state.setText("اكتمل التنزيل · جاهز");play.setEnabled(true);toggle(unit);}});
      }catch(Exception e){runOnUiThread(()->{if(request==generation&&!disposed){state.setText("تعذر التنزيل من المصدر. افتح المصدر أو أعد المحاولة.");play.setEnabled(true);}});}finally{temp.delete();if(c!=null)c.disconnect();if(connection==c)connection=null;}}).start();}
    void toggle(int unit){if(player!=null){if(ready)try{if(player.isPlaying()){player.pause();state.setText("متوقف مؤقتًا");}else{player.start();state.setText("جارٍ التشغيل");}}catch(Exception e){cancel();state.setText("تعذر التشغيل");}return;}
      try{MediaPlayer p=new MediaPlayer();player=p;p.setDataSource(file(unit).getAbsolutePath());p.setOnPreparedListener(m->{if(m!=player)return;try{ready=true;seek.setMax(m.getDuration());seek.setEnabled(true);int saved=getSharedPreferences("fsi221",0).getInt("at/"+unit,0);m.seekTo(Math.min(saved,Math.max(0,m.getDuration()-1000)));m.start();if(speed!=1)m.setPlaybackParams(m.getPlaybackParams().setSpeed(speed));state.setText("جارٍ التشغيل · تسجيل بشري");ui.post(tick);}catch(Exception e){cancel();state.setText("تعذر التشغيل");}});p.setOnCompletionListener(m->{if(player==m){cancel();getSharedPreferences("fsi221",0).edit().remove("at/"+unit).apply();state.setText("انتهت الحلقة");}});p.setOnErrorListener((m,x,y)->{if(player==m){cancel();state.setText("تعذر تشغيل الملف");}return true;});p.prepareAsync();}catch(Exception e){cancel();state.setText("تعذر التشغيل");}}
    void skip(int n){if(ready&&player!=null)player.seekTo(Math.max(0,Math.min(player.getDuration(),player.getCurrentPosition()+n)));}
    final Runnable tick=new Runnable(){public void run(){if(!ready||player==null)return;try{if(!dragging){seek.setProgress(player.getCurrentPosition());clock.setText(time(player.getCurrentPosition())+" / "+time(player.getDuration()));}ui.postDelayed(this,300);}catch(Exception ignored){}}};
    String time(int ms){return String.format(Locale.ROOT,"%d:%02d",ms/60000,ms/1000%60);}
    void cancel(){generation++;HttpURLConnection c=connection;if(c!=null)c.disconnect();ui.removeCallbacks(tick);if(player!=null){try{if(ready&&selected>=0)getSharedPreferences("fsi221",0).edit().putInt("at/"+UNITS[selected],player.getCurrentPosition()).apply();}catch(Exception ignored){}player.release();player=null;}ready=false;dragging=false;if(seek!=null)seek.setEnabled(false);if(play!=null)play.setEnabled(true);}
    @Override protected void onPause(){cancel();super.onPause();}
    @Override protected void onDestroy(){disposed=true;cancel();super.onDestroy();}
    @Override public void onBackPressed(){if(selected>=0){cancel();catalog();}else super.onBackPressed();}
}
