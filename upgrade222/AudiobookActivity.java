package app.khutwa.deutsch.lernen;

import android.app.*;
import android.os.*;
import android.content.res.AssetFileDescriptor;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.media.MediaPlayer;
import android.view.*;
import android.widget.*;
import org.json.*;
import java.io.*;
import java.net.*;
import java.security.MessageDigest;
import java.util.*;

public final class AudiobookActivity extends Activity {
    static final int NAVY=0xff153c5d,TEAL=0xff168d91,GOLD=0xffffc98a;
    final Handler ui=new Handler(Looper.getMainLooper());
    final ArrayList<JSONObject> books=new ArrayList<>();
    LinearLayout body; TextView status,time,play,speedLabel; SeekBar seek;
    MediaPlayer player; boolean ready,dragging; volatile boolean closed; volatile int epoch;
    volatile HttpURLConnection network; int selected=-1; float speed=1f; File folder;
    int dp(int n){return Math.round(n*getResources().getDisplayMetrics().density);}
    GradientDrawable bg(int a,int b,int r){GradientDrawable d=new GradientDrawable(GradientDrawable.Orientation.TL_BR,new int[]{a,b});d.setCornerRadius(dp(r));return d;}
    TextView text(LinearLayout p,String s,int size,int color,boolean bold){TextView v=new TextView(this);v.setText(s);v.setTextSize(size);v.setTextColor(color);v.setTypeface(Typeface.DEFAULT,bold?1:0);v.setPadding(dp(4),dp(4),dp(4),dp(4));p.addView(v);return v;}
    TextView button(LinearLayout p,String s,Runnable r,boolean primary){TextView v=text(p,s,14,NAVY,true);v.setMinHeight(dp(48));v.setGravity(Gravity.CENTER);v.setBackground(bg(primary?0xffffe3bd:0xfff9fcff,primary?GOLD:0xffe3e9f6,14));LinearLayout.LayoutParams lp=(LinearLayout.LayoutParams)v.getLayoutParams();lp.topMargin=dp(6);v.setFocusable(true);v.setOnClickListener(w->r.run());return v;}
    LinearLayout card(int a,int b){LinearLayout p=new LinearLayout(this);p.setOrientation(1);p.setPadding(dp(12),dp(10),dp(12),dp(10));p.setBackground(bg(a,b,19));p.setElevation(dp(2));LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(-1,-2);lp.topMargin=dp(9);body.addView(p,lp);return p;}
    void page(String title){ScrollView scroll=new ScrollView(this);scroll.setFillViewport(true);scroll.setBackground(bg(0xffdfeaf4,0xfff8edf1,0));body=new LinearLayout(this);body.setOrientation(1);body.setLayoutDirection(View.LAYOUT_DIRECTION_RTL);body.setPadding(dp(13),dp(10),dp(13),dp(20));scroll.addView(body);scroll.setOnApplyWindowInsetsListener((v,in)->{if(Build.VERSION.SDK_INT>=30){android.graphics.Insets x=in.getInsets(WindowInsets.Type.systemBars()|WindowInsets.Type.displayCutout());v.setPadding(x.left,x.top,x.right,x.bottom);}else v.setPadding(in.getSystemWindowInsetLeft(),in.getSystemWindowInsetTop(),in.getSystemWindowInsetRight(),in.getSystemWindowInsetBottom());return in;});setContentView(scroll);scroll.requestApplyInsets();
        LinearLayout h=card(NAVY,TEAL);text(h,title,24,Color.WHITE,true);button(h,selected<0?"رجوع":"العودة إلى الكتب",()->{if(selected<0)finish();else catalog();},false);}
    @Override protected void onCreate(Bundle b){super.onCreate(b);folder=new File(getFilesDir(),"books222");folder.mkdirs();try(InputStream in=getAssets().open("data/audiobooks222/catalog.json")){ByteArrayOutputStream o=new ByteArrayOutputStream();byte[] buf=new byte[8192];int n;while((n=in.read(buf))!=-1)o.write(buf,0,n);JSONArray arr=new JSONArray(o.toString("UTF-8"));for(int i=0;i<arr.length();i++)books.add(arr.getJSONObject(i));}catch(Exception e){finish();return;}catalog();}
    String id(JSONObject j){return j.optString("id");}
    String asset(JSONObject j){return "data/audiobooks222/"+id(j)+".ogg";}
    File local(JSONObject j){return new File(folder,id(j)+".ogg");}
    boolean bundled(JSONObject j){return j.optBoolean("bundle");}
    boolean available(JSONObject j){return bundled(j)||local(j).length()==j.optLong("bytes");}
    int saved(JSONObject j){return Math.max(0,getSharedPreferences("books222",0).getInt("at/"+id(j),0));}
    String length(JSONObject j){return time(j.optInt("seconds")*1000);}
    String time(int ms){int s=Math.max(0,ms)/1000;return s>=3600?String.format(Locale.ROOT,"%d:%02d:%02d",s/3600,s/60%60,s%60):String.format(Locale.ROOT,"%d:%02d",s/60,s%60);}
    void catalog(){stop();selected=-1;page("مكتبة خطوة المسموعة");text(body,"قراءات بشرية ألمانية أصلية · CC0 · تشغيل وتنزيل داخل التطبيق",14,NAVY,false);
        String last=getSharedPreferences("books222",0).getString("last","");
        for(int k=0;k<books.size();k++){JSONObject j=books.get(k);if(id(j).equals(last)&&available(j)&&saved(j)>0){
            final int resume=k;LinearLayout recent=card(0xffe4f3ed,0xffedf1f9);
            text(recent,"تابع استماعك",17,NAVY,true);
            text(recent,j.optString("title")+" · "+time(saved(j))+" / "+length(j),15,NAVY,false);
            button(recent,"متابعة الكتاب",()->episode(resume),true);break;
        }}
        for(int i=0;i<books.size();i++){final int k=i;JSONObject j=books.get(i);LinearLayout p=card(Color.WHITE,0xffe4e9f6);text(p,j.optString("title"),21,NAVY,true).setTextDirection(View.TEXT_DIRECTION_LTR);text(p,j.optString("arabic")+" · "+j.optString("level"),14,NAVY,true);text(p,j.optString("author")+" · "+length(j)+" · "+(available(j)?"متاح دون إنترنت":"تنزيل داخل التطبيق"),12,NAVY,false);if(saved(j)>0)text(p,"آخر موضع: "+time(saved(j))+" / "+length(j),12,TEAL,true);button(p,"استمع إلى الكتاب",()->episode(k),true);}
        text(body,"المستويات مقترحة للتوجيه فقط. القراءات الأدبية ليست بودكاست حديثًا أو تقييمًا معتمدًا.",12,NAVY,false);
    }
    void episode(int i){stop();selected=i;JSONObject j=books.get(i);page(j.optString("title"));
        LinearLayout p=card(NAVY,TEAL);text(p,j.optString("arabic"),22,Color.WHITE,true);text(p,j.optString("author")+" · "+j.optString("reader"),14,0xffdbedf5,false);status=text(p,available(j)?"جاهز للاستماع دون إنترنت":"يتطلب تنزيلًا داخل التطبيق",14,Color.WHITE,true);
        seek=new SeekBar(this);seek.setMax(Math.max(1,j.optInt("seconds")*1000));seek.setEnabled(false);p.addView(seek);seek.setProgress(Math.min(saved(j),seek.getMax()));time=text(p,time(saved(j))+" / "+length(j),13,Color.WHITE,false);time.setTextDirection(View.TEXT_DIRECTION_LTR);
        seek.setOnSeekBarChangeListener(new SeekBar.OnSeekBarChangeListener(){public void onStartTrackingTouch(SeekBar s){dragging=true;}public void onStopTrackingTouch(SeekBar s){if(ready&&player!=null)player.seekTo(s.getProgress());dragging=false;}public void onProgressChanged(SeekBar s,int n,boolean user){if(user&&ready)time.setText(time(n)+" / "+time(s.getMax()));}});
        play=button(p,available(j)?"تشغيل الكتاب":"تنزيل الكتاب",()->{if(available(j))toggle(j);else new AlertDialog.Builder(this).setTitle("تنزيل داخل خطوة").setMessage("سيتم تنزيل "+String.format(Locale.ROOT,"%.1f",j.optLong("bytes")/1e6)+" MB من Wikimedia إلى جهازك. لن يفتح المتصفح.").setPositiveButton("تنزيل",(d,w)->download(j)).setNegativeButton("إلغاء",null).show();},true);
        LinearLayout row=new LinearLayout(this);row.setOrientation(0);p.addView(row);TextView prev=button(row,"−15 ثانية",()->skip(-15000),false),next=button(row,"+15 ثانية",()->skip(15000),false);prev.setLayoutParams(new LinearLayout.LayoutParams(0,dp(48),1));next.setLayoutParams(new LinearLayout.LayoutParams(0,dp(48),1));
        speedLabel=button(p,"السرعة "+speed+"×",()->{speed=speed==.75f?1f:speed==1f?1.25f:.75f;speedLabel.setText("السرعة "+speed+"×");if(ready&&player!=null)try{boolean playing=player.isPlaying();player.setPlaybackParams(player.getPlaybackParams().setSpeed(speed));if(!playing)player.pause();}catch(Exception e){status.setText("تعذر تغيير السرعة");}},false);
        button(p,"إيقاف وحفظ الموضع",()->{stop();status.setText("تم حفظ موضع الاستماع");},false);
        if(!bundled(j))button(body,"حذف النسخة المنزلة",()->new AlertDialog.Builder(this).setMessage("حذف هذا الكتاب من الجهاز؟").setPositiveButton("حذف",(d,w)->{stop();local(j).delete();getSharedPreferences("books222",0).edit().remove("at/"+id(j)).apply();episode(i);}).setNegativeButton("إلغاء",null).show(),false);
        LinearLayout rights=card(Color.WHITE,0xffe3eee9);text(rights,"المؤلف والقارئ والحقوق",17,NAVY,true);text(rights,j.optString("author")+" · "+j.optString("reader")+(j.has("editor")?" · "+j.optString("editor"):""),14,NAVY,false);text(rights,"LibriVox / Wikimedia Commons · CC0 1.0 · التسجيل الأصلي غير معدل",13,NAVY,false);TextView source=text(rights,j.optString("source"),11,NAVY,false);source.setTextIsSelectable(true);source.setTextDirection(View.TEXT_DIRECTION_LTR);TextView lic=text(rights,j.optString("license_url"),11,NAVY,false);lic.setTextIsSelectable(true);lic.setTextDirection(View.TEXT_DIRECTION_LTR);
    }
    static String hex(byte[] b){StringBuilder s=new StringBuilder();for(byte x:b)s.append(String.format(Locale.ROOT,"%02x",x&255));return s.toString();}
    void download(JSONObject j){stop();final int token=epoch;play.setEnabled(false);status.setText("جارٍ تنزيل الكتاب…");new Thread(()->{File temp=new File(folder,id(j)+"-"+UUID.randomUUID()+".part");HttpURLConnection c=null;try{
        URL u=new URL(j.getString("download"));if(!"https".equals(u.getProtocol())||!"upload.wikimedia.org".equals(u.getHost()))throw new IOException("host");
        c=(HttpURLConnection)u.openConnection();network=c;c.setInstanceFollowRedirects(false);c.setRequestProperty("User-Agent","KhutwaAudio/22.2 (German learning app)");c.setConnectTimeout(15000);c.setReadTimeout(20000);int response=c.getResponseCode();if(response==429)throw new IOException("rate_limit");if(response!=200)throw new IOException("status");long expected=j.getLong("bytes"),total=0;MessageDigest digest=MessageDigest.getInstance("SHA-1");int last=-1;
        try(InputStream in=c.getInputStream();OutputStream out=new FileOutputStream(temp)){byte[] b=new byte[65536];int n;while((n=in.read(b))!=-1){if(closed||token!=epoch)throw new InterruptedIOException();total+=n;if(total>expected)throw new IOException("size");out.write(b,0,n);digest.update(b,0,n);int percent=(int)(total*100/expected);if(percent/5!=last){last=percent/5;final int p=percent;ui.post(()->{if(!closed&&epoch==token)status.setText("التنزيل "+p+"%");});}}}
        if(total!=expected||!hex(digest.digest()).equals(j.getString("sha1"))||token!=epoch||closed||!temp.renameTo(local(j)))throw new IOException("verification");
        ui.post(()->{if(!closed&&epoch==token){play.setEnabled(true);play.setText("تشغيل الكتاب");status.setText("تم التنزيل والتحقق من الملف");toggle(j);}});
      }catch(Exception e){ui.post(()->{if(!closed&&epoch==token){status.setText("rate_limit".equals(e.getMessage())?"المصدر يحدّ التنزيل مؤقتًا. جرّب لاحقًا، أو استمع إلى كتاب متاح دون إنترنت.":"تعذر تنزيل الملف والتحقق منه. حاول مرة أخرى.");play.setEnabled(true);}});}finally{temp.delete();if(c!=null)c.disconnect();if(network==c)network=null;}}).start();}
    void toggle(JSONObject j){if(player!=null){if(ready)try{if(player.isPlaying()){player.pause();status.setText("متوقف مؤقتًا");play.setText("متابعة");}else{player.start();status.setText("جارٍ الاستماع");play.setText("إيقاف مؤقت");}}catch(Exception e){stop();status.setText("تعذر التشغيل");}return;}
        try{MediaPlayer m=new MediaPlayer();player=m;if(bundled(j)){try(AssetFileDescriptor fd=getAssets().openFd(asset(j))){m.setDataSource(fd.getFileDescriptor(),fd.getStartOffset(),fd.getLength());}}else m.setDataSource(local(j).getAbsolutePath());
        m.setOnPreparedListener(p->{if(p!=player)return;try{ready=true;seek.setMax(p.getDuration());seek.setEnabled(true);int at=getSharedPreferences("books222",0).getInt("at/"+id(j),0);p.seekTo(Math.min(at,Math.max(0,p.getDuration()-1000)));p.start();getSharedPreferences("books222",0).edit().putString("last",id(j)).apply();if(speed!=1)p.setPlaybackParams(p.getPlaybackParams().setSpeed(speed));status.setText("جارٍ الاستماع · صوت بشري");play.setText("إيقاف مؤقت");android.util.Log.i("KhutwaBook","human audiobook playback started");ui.post(tick);}catch(Exception e){stop();status.setText("تعذر التشغيل");}});
        m.setOnCompletionListener(p->{if(player==p){stop();getSharedPreferences("books222",0).edit().remove("at/"+id(j)).apply();status.setText("اكتمل الاستماع");}});
        m.setOnErrorListener((p,x,y)->{if(p==player){stop();status.setText("تعذر تشغيل الملف");}return true;});m.prepareAsync();
        }catch(Exception e){stop();status.setText("تعذر فتح التسجيل");}}
    void skip(int ms){if(ready&&player!=null)try{player.seekTo(Math.max(0,Math.min(player.getDuration(),player.getCurrentPosition()+ms)));}catch(Exception ignored){}}
    final Runnable tick=new Runnable(){public void run(){if(player==null||!ready)return;try{if(!dragging){seek.setProgress(player.getCurrentPosition());time.setText(time(player.getCurrentPosition())+" / "+time(player.getDuration()));}ui.postDelayed(this,300);}catch(Exception ignored){}}};
    void stop(){epoch++;HttpURLConnection c=network;if(c!=null)c.disconnect();ui.removeCallbacks(tick);if(player!=null){try{if(ready&&selected>=0)getSharedPreferences("books222",0).edit().putInt("at/"+id(books.get(selected)),player.getCurrentPosition()).apply();}catch(Exception ignored){}player.release();player=null;}ready=false;dragging=false;if(seek!=null)seek.setEnabled(false);if(play!=null){play.setEnabled(true);if(selected>=0)play.setText(available(books.get(selected))?"تشغيل الكتاب":"تنزيل الكتاب");}}
    @Override protected void onPause(){stop();super.onPause();}
    @Override protected void onDestroy(){closed=true;stop();super.onDestroy();}
    @Override public void onBackPressed(){if(selected>=0)catalog();else super.onBackPressed();}
}
