package app.khutwa.deutsch.lernen;

import android.Manifest;
import android.app.*;
import android.os.*;
import android.content.pm.PackageManager;
import android.content.res.AssetFileDescriptor;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.media.*;
import android.view.*;
import android.widget.*;
import java.io.*;
import java.util.*;
import java.text.Normalizer;

/** Offline practice using the existing, hash-verified human recordings. */
public final class SpeakActivity extends Activity {
    final int navy=0xff153c5d,teal=0xff087b76,gold=0xffffc98a;
    final Handler timer=new Handler(Looper.getMainLooper());
    final Map<String,String[]> clips=new LinkedHashMap<>();
    final ArrayList<String> sequence=new ArrayList<>();
    final String[] titles={"التحية والتعارف","هل تفهمني؟","في المطار","في محطة القطار","السؤال عن المكان","البحث عن المقهى"};
    final int[] lengths={5,2,7,5,4,4};
    LinearLayout body; TextView state,transcript,translation,clock,recordButton; SeekBar seek;
    MediaPlayer player; MediaRecorder recorder; File recording; boolean ready,continuous,reveal=true,recorded,dragging,playingOwn;
    int position,episode; float speed=1f; String mode="home"; String recordingClip="";
    int dp(int n){return Math.round(n*getResources().getDisplayMetrics().density);}
    GradientDrawable bg(int a,int b,int radius){GradientDrawable d=new GradientDrawable(GradientDrawable.Orientation.TL_BR,new int[]{a,b});d.setCornerRadius(dp(radius));return d;}
    TextView line(LinearLayout p,String s,int size,int color,boolean bold,boolean german){
        TextView t=new TextView(this);t.setText(s);t.setTextSize(size);t.setTextColor(color);t.setTypeface(Typeface.DEFAULT,bold?Typeface.BOLD:Typeface.NORMAL);t.setPadding(dp(4),dp(4),dp(4),dp(4));
        if(german){t.setTextDirection(View.TEXT_DIRECTION_LTR);t.setGravity(Gravity.LEFT);}p.addView(t);return t;
    }
    LinearLayout box(int a,int b){LinearLayout p=new LinearLayout(this);p.setOrientation(1);p.setPadding(dp(12),dp(10),dp(12),dp(10));p.setBackground(bg(a,b,20));LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(-1,-2);lp.topMargin=dp(9);body.addView(p,lp);return p;}
    TextView button(LinearLayout p,String s,Runnable r,boolean main){TextView t=line(p,s,15,main?navy:navy,true,false);t.setGravity(Gravity.CENTER);t.setMinHeight(dp(48));t.setBackground(bg(main?0xffffe0af:0xfff9fcff,main?gold:0xffe0e8f3,13));t.setFocusable(true);t.setOnClickListener(v->r.run());LinearLayout.LayoutParams lp=(LinearLayout.LayoutParams)t.getLayoutParams();lp.topMargin=dp(6);return t;}
    @Override public void onCreate(Bundle b){super.onCreate(b);try(BufferedReader r=new BufferedReader(new InputStreamReader(getAssets().open("data/intelligent-audio.tsv"),java.nio.charset.StandardCharsets.UTF_8))){String s;while((s=r.readLine())!=null){String[] v=s.split("\t",-1);if(v.length>=3&&v[0].matches("sound/[a-zA-Z0-9-]+\\.mp3"))clips.put(v[0],v);}}catch(IOException e){finish();return;}recording=new File(getCacheDir(),"speak22-private.m4a");recording.delete();home();}
    void page(String title){getWindow().setStatusBarColor(navy);getWindow().setNavigationBarColor(navy);ScrollView scroll=new ScrollView(this);scroll.setFillViewport(true);body=new LinearLayout(this);body.setOrientation(1);body.setLayoutDirection(View.LAYOUT_DIRECTION_RTL);body.setPadding(dp(14),dp(14),dp(14),dp(24));body.setBackground(bg(0xffe0edf6,0xfff7edf0,0));scroll.addView(body);setContentView(scroll);LinearLayout h=box(navy,0xff17636e);line(h,title,24,Color.WHITE,true,false);button(h,"رجوع",()->{if(mode.equals("home"))finish();else home();},false);}
    void home(){stopAll();mode="home";getWindow().clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);page("Speak & Live | خطوة");line(body,"استمع · قلّد · تحدّث",16,navy,true,false);
        LinearLayout p=box(0xffffffff,0xffe1edf4);
        button(p,"Podcast · حلقات بشرية قصيرة",()->catalog("podcast"),true);
        button(p,"Shadowing · استمع وسجّل بالتزامن",()->catalog("shadow"),false);
        button(p,"مختبر النطق والإيقاع",()->catalog("pronounce"),false);
        button(p,"مشاهد صوتية · حوارات متسلسلة",()->catalog("story"),false);
        button(p,"الإملاء الصوتي",()->catalog("dictation"),false);
        button(p,"وضع المشي · تشغيل متتابع",()->catalog("walk"),false);
        button(p,"محاكاة المكالمة · تدريب مسجل",()->phone(0),false);
        button(p,"Khutwa Live · خدمة مستقبلية",()->live(),false);
        line(body,"التسجيلات الأصلية FSI، وفق سجل الحقوق الموجود. لا نطق اصطناعي داخل هذه التدريبات.",13,navy,false,false);
    }
    void catalog(String type){stopAll();mode=type;getWindow().clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);page(type.equals("podcast")?"Podcast | دروس صوتية قصيرة":type.equals("shadow")?"استوديو Shadowing":type.equals("pronounce")?"مختبر النطق":type.equals("story")?"مشاهد وحوارات صوتية":type.equals("dictation")?"استوديو الإملاء":"وضع المشي");
        line(body,type.equals("walk")?"استمع بالتتابع والهاتف مفتوح. يتوقف عند مغادرة التطبيق أو قفل الشاشة. استخدم السماعات وانتبه لمحيطك.":"ست مجموعات صوتية أصلية للمبتدئين، دون إنترنت. ليست حلقات بودكاست طويلة جديدة.",14,navy,false,false);
        for(int i=0;i<titles.length;i++){final int n=i;LinearLayout p=box(0xffffffff,0xffe6eaf5);line(p,titles[i],18,navy,true,false);line(p,lengths[i]+" مقاطع بشرية · A1",12,navy,false,false);button(p,"فتح التدريب",()->open(type,n),true);}
    }
    void open(String type,int n){stopAll();mode=type;if(type.equals("walk"))getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);else getWindow().clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);episode=n;sequence.clear();for(int i=1;i<=lengths[n];i++){String k=String.format(Locale.ROOT,"sound/fsi-%02d-%02d.mp3",n+1,i);if(clips.containsKey(k))sequence.add(k);}position=0;reveal=!type.equals("dictation");continuous=type.equals("walk")||type.equals("podcast")||type.equals("story");practice();}
    void practice(){recordButton=null;page(titles[episode]);if(sequence.isEmpty()){line(body,"لا تتوفر المقاطع",15,navy,true,false);return;}
        LinearLayout p=box(navy,0xff17636e);state=line(p,"جاهز للاستماع",13,Color.WHITE,true,false);
        transcript=line(p,"",20,Color.WHITE,true,true);translation=line(p,"",14,0xffdcefff,false,false);
        seek=new SeekBar(this);seek.setMax(1);seek.setEnabled(false);p.addView(seek);clock=line(p,"0:00 / 0:00",12,Color.WHITE,false,true);
        seek.setOnSeekBarChangeListener(new SeekBar.OnSeekBarChangeListener(){public void onStartTrackingTouch(SeekBar s){dragging=true;}public void onStopTrackingTouch(SeekBar s){if(player!=null&&ready)try{player.seekTo(s.getProgress());}catch(Exception ignored){}dragging=false;}public void onProgressChanged(SeekBar s,int x,boolean u){}});
        button(p,"تشغيل / إيقاف مؤقت",()->toggle(),true);
        button(p,"التالي",()->move(1),false);button(p,"السابق",()->move(-1),false);
        button(p,"سرعة 0.75 / 1 / 1.25",()->{speed=speed==.75f?1f:speed==1f?1.25f:.75f;if(ready&&player!=null)try{boolean running=player.isPlaying();player.setPlaybackParams(player.getPlaybackParams().setSpeed(speed));if(!running)player.pause();}catch(Exception ignored){}state.setText("السرعة: "+speed+"×");},false);
        button(p,"إظهار / إخفاء النص",()->{reveal=!reveal;refresh();},false);
        if(mode.equals("shadow")||mode.equals("pronounce")){
            LinearLayout train=box(0xffffffff,0xffe2f2ec);line(train,mode.equals("shadow")?"ضع سماعاتك، ثم ردد الكلام بالتزامن.":"انتبه إلى طول الحركات، موضع النبر، ونهاية الجملة. قارن صوتك بالمرجع.",15,navy,false,false);
            recordButton=button(train,"ابدأ التسجيل مع المرجع",()->record(),true);button(train,"استمع إلى تسجيلك",()->own(),false);button(train,"حذف التسجيل",()->{stopAll();recording.delete();recorded=false;state.setText("حُذف التسجيل");},false);
            line(train,"لا تُرفع تسجيلاتك؛ تحفظ مؤقتًا على جهازك. المقارنة ذاتية وليست درجة نطق آلية.",12,navy,false,false);
        }
        if(mode.equals("dictation")){
            LinearLayout d=box(0xffffffff,0xffe5eaf5);EditText e=new EditText(this);e.setHint("اكتب ما تسمعه بالألمانية");e.setTextDirection(View.TEXT_DIRECTION_LTR);e.setInputType(1);d.addView(e);TextView result=line(d,"",14,navy,true,false);
            button(d,"تحقق من الإملاء",()->{String actual=normalize(e.getText().toString()),expected=normalize(clips.get(sequence.get(position))[1]);if(actual.isEmpty()){result.setText("اكتب إجابتك أولًا.");return;}boolean ok=actual.equals(expected);result.setText(ok?"صحيح!":"راجع النص المرجعي: "+clips.get(sequence.get(position))[1]);if(ok)getSharedPreferences("khutwa-native",0).edit().putString("s22dict/"+sequence.get(position),"1").apply();},true);
        }
        if(mode.equals("podcast")||mode.equals("story")){
            LinearLayout d=box(0xffffffff,0xffe2edf6);line(d,"نص الحلقة ومراجعة الفهم",17,navy,true,false);
            LinearLayout full=new LinearLayout(this);full.setOrientation(1);full.setVisibility(View.GONE);
            button(d,"عرض / إخفاء نص الحلقة بالكامل",()->full.setVisibility(full.getVisibility()==View.VISIBLE?View.GONE:View.VISIBLE),false);
            for(String k:sequence){String[] r=clips.get(k);line(full,r[1],15,navy,true,true);line(full,r[2],13,navy,false,false);}d.addView(full);
            String[][] qa={{"بأي عبارة سأل عن الحال؟","Wie geht es Ihnen?","Wo ist der Flughafen?"},{"هل المتحدث الثاني يفهم الأول؟","نعم، يفهمه جيدًا","لا يفهمه"},{"أين المطار؟","Dort drüben.","Hier rechts."},{"أين محطة القطار؟","Dort links.","Dort rechts."},{"أين السفارة؟","Hier rechts.","Dort links."},{"أين المقهى؟","Dort, geradeaus.","Hier links."}};
            String[] q=qa[episode];line(d,q[0],15,navy,true,false);TextView feedback=line(d,"",14,navy,false,false);
            button(d,q[1],()->feedback.setText("صحيح · راجع النص للتثبيت."),false);
            button(d,q[2],()->feedback.setText("أعد الاستماع وحاول مرة أخرى."),false);
            line(d,"لخّص الموقف بالعربية، ثم أعد الحوار بالألمانية دون النظر إلى النص.",13,navy,false,false);
        }
        refresh();
    }
    static String normalize(String s){return Normalizer.normalize(s,Normalizer.Form.NFC).toLowerCase(Locale.GERMAN).replaceAll("[\\p{Punct}\\p{P}]"," ").trim().replaceAll("\\s+"," ");}
    void refresh(){if(sequence.isEmpty())return;String[] r=clips.get(sequence.get(position));transcript.setText(reveal?r[1]:"استمع أولًا");translation.setText(reveal?r[2]:"النص مخفي");state.setText((position+1)+" من "+sequence.size()+" · "+speed+"×");}
    void move(int by){finishRecording();stopPlayer();position=Math.max(0,Math.min(sequence.size()-1,position+by));refresh();}
    void toggle(){if(player==null){startClip(false);return;}if(ready)try{if(player.isPlaying())player.pause();else player.start();}catch(Exception e){stopPlayer();state.setText("تعذر التشغيل");}}
    void startClip(boolean keepRecording){if(!keepRecording)finishRecording();stopPlayer();try{MediaPlayer m=new MediaPlayer();player=m;playingOwn=false;try(AssetFileDescriptor fd=getAssets().openFd("data/"+sequence.get(position))){m.setDataSource(fd.getFileDescriptor(),fd.getStartOffset(),fd.getLength());}prepare(m,false);}catch(Exception e){stopAll();state.setText("تعذر فتح الصوت");}}
    void prepare(MediaPlayer m,boolean own){m.setOnPreparedListener(p->{if(player!=p)return;try{ready=true;seek.setMax(Math.max(1,p.getDuration()));seek.setEnabled(true);p.start();if(!own&&speed!=1f)p.setPlaybackParams(p.getPlaybackParams().setSpeed(speed));state.setText(own?"تسجيلك":"جارٍ التشغيل · "+(position+1));timer.post(tick);}catch(Exception e){stopAll();state.setText("تعذر التشغيل");}});
        m.setOnCompletionListener(p->{if(player!=p)return;stopPlayer();if(own){state.setText("انتهت المقارنة");return;}if(recorder!=null){finishRecording();state.setText("انتهى المرجع، قارن تسجيلك");return;}if(continuous&&position+1<sequence.size()){position++;refresh();startClip(false);}else state.setText("انتهى المقطع");});
        m.setOnErrorListener((p,x,y)->{if(player==p){stopAll();state.setText("تعذر التشغيل");}return true;});m.prepareAsync();}
    final Runnable tick=new Runnable(){public void run(){if(player==null||!ready)return;try{if(!dragging){seek.setProgress(player.getCurrentPosition());clock.setText(seconds(player.getCurrentPosition())+" / "+seconds(player.getDuration()));}timer.postDelayed(this,200);}catch(Exception ignored){}}};
    String seconds(int n){return String.format(Locale.ROOT,"%d:%02d",n/60000,(n/1000)%60);}
    void record(){if(recorder!=null){finishRecording();stopPlayer();state.setText(recorded?"تم التسجيل":"التسجيل قصير جدًا");return;}if(checkSelfPermission(Manifest.permission.RECORD_AUDIO)!=PackageManager.PERMISSION_GRANTED){requestPermissions(new String[]{Manifest.permission.RECORD_AUDIO},220);state.setText("بعد الإذن اضغط التسجيل مرة أخرى");return;}stopAll();recording.delete();recorded=false;try{MediaRecorder r=new MediaRecorder();recorder=r;r.setAudioSource(MediaRecorder.AudioSource.MIC);r.setOutputFormat(MediaRecorder.OutputFormat.MPEG_4);r.setAudioEncoder(MediaRecorder.AudioEncoder.AAC);r.setOutputFile(recording.getAbsolutePath());r.setMaxDuration(30000);r.setOnInfoListener((x,w,z)->{if(recorder==x&&w==MediaRecorder.MEDIA_RECORDER_INFO_MAX_DURATION_REACHED){finishRecording();stopPlayer();}});r.prepare();r.start();recordingClip=sequence.get(position);recordButton.setText("إيقاف وحفظ");startClip(true);}catch(Exception e){stopAll();recording.delete();state.setText("تعذر التسجيل");}}
    void finishRecording(){if(recorder==null)return;MediaRecorder old=recorder;recorder=null;try{old.stop();recorded=true;}catch(Exception e){recorded=false;recording.delete();}finally{old.release();}if(recordButton!=null)recordButton.setText("ابدأ التسجيل مع المرجع");}
    void own(){finishRecording();stopPlayer();if(!recorded||!recording.exists()||!recordingClip.equals(sequence.get(position))){state.setText("سجّل هذه الجملة أولًا");return;}try{MediaPlayer m=new MediaPlayer();player=m;playingOwn=true;m.setDataSource(recording.getAbsolutePath());prepare(m,true);}catch(Exception e){stopPlayer();state.setText("تعذر تشغيل تسجيلك");}}
    void stopPlayer(){timer.removeCallbacks(tick);MediaPlayer old=player;player=null;ready=false;dragging=false;if(old!=null)old.release();if(seek!=null){seek.setEnabled(false);seek.setProgress(0);} }
    void stopAll(){finishRecording();stopPlayer();}
    void phone(int turn){stopAll();mode="phone";page("محاكاة مكالمة تدريبية");LinearLayout p=box(0xffffffff,0xffe0ebf4);line(p,"مكالمة تمثيلية · خيارات محددة، ليست ذكاءً اصطناعيًا.",13,navy,false,false);String[] prompts={"Guten Morgen, Herr Becker.","Wie geht es Ihnen?","Verstehen Sie mich?"};String[] ids={"sound/fsi-01-01.mp3","sound/fsi-01-02.mp3","sound/fsi-02-01.mp3"};if(turn>=3){line(p,"أكملت المكالمة. جرّب نطق الإجابات دون النظر.",18,teal,true,false);button(p,"إعادة المكالمة",()->phone(0),true);return;}sequence.clear();sequence.add(ids[turn]);position=0;continuous=false;state=line(p,"استمع إلى الطرف الآخر",13,navy,false,false);transcript=line(p,prompts[turn],20,navy,true,true);translation=line(p,"",12,navy,false,false);seek=new SeekBar(this);p.addView(seek);clock=line(p,"",12,navy,false,true);button(p,"تشغيل الطرف الآخر",()->startClip(false),true);String[] answers={"Guten Morgen!","Danke, sehr gut.","Ja, ich verstehe Sie gut."};button(p,answers[turn],()->phone(turn+1),true);button(p,"Ich heiße Berlin.",()->state.setText("حاول اختيار رد مناسب للسؤال."),false);}
    void live(){stopAll();mode="live";page("Khutwa Live");line(body,"المحادثة الحرة غير متاحة بعد. تحتاج خدمة آمنة وموافقة قبل إرسال الصوت. لا يُرسل صوتك إلى أي خادم من هذه الشاشة.",16,navy,false,false);button(body,"تدرّب محليًا بالمكالمة",()->phone(0),true);}
    @Override public void onPause(){stopAll();super.onPause();}
    @Override public void onDestroy(){stopAll();if(recording!=null)recording.delete();super.onDestroy();}
    @Override public void onBackPressed(){if(mode.equals("home"))super.onBackPressed();else home();}
}
