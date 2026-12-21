package app.khutwa.deutsch.lernen;

import android.app.*;
import android.content.*;
import android.content.res.ColorStateList;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.net.Uri;
import android.os.*;
import android.speech.tts.TextToSpeech;
import android.text.*;
import android.view.*;
import android.widget.*;
import androidx.core.content.FileProvider;
import org.json.*;
import java.io.*;
import java.util.*;
import java.util.concurrent.*;

/** Internal, device-local creator studio. Draft data is isolated from learner progress. */
public final class VideoStudioActivity extends Activity {
    private static final int NAVY=0xff17334a,TEAL=0xff117c72,IVORY=0xfffaf6e9,SURFACE=0xfffffcf4,MUTED=0xff52677a;
    private static final int IMPORT=701,EXPORT=702;private static final String PREF="khutwa-video-studio-v1";
    private final ExecutorService worker=Executors.newSingleThreadExecutor();
    private final ArrayList<SceneFields> scenes=new ArrayList<>();private final ArrayList<View> editControls=new ArrayList<>();
    private volatile boolean closed,cancelled;private boolean busy,building,ttsReady,dirty=true;
    private TextToSpeech tts;private ScrollView scroll;private LinearLayout root,body,sceneList;
    private EditText title;private Spinner theme,mode;private CheckBox quiz,repeat,music;
    private TextView status,voiceInfo;private ProgressBar progress;private Button create,save,share,cancel,add,reset;
    private VideoView player;private MediaController mediaController;private File readyFile;private int importIndex=-1,readyFrames;
    int dp(int n){return Math.round(n*getResources().getDisplayMetrics().density);}
    static final class DraftScene {String de,ar,audio;int speaker;DraftScene(String d,String a,int s,String f){de=d;ar=a;speaker=s;audio=f;}}
    static final class SceneFields {EditText de,ar;Spinner speaker;TextView fileLabel;String audio="";LinearLayout panel;final List<View> controls=new ArrayList<>();}
    @Override public void onCreate(Bundle state){
        super.onCreate(state);if(!BuildConfig.DEBUG){finish();return;}
        building=true;
        root=new LinearLayout(this);root.setOrientation(LinearLayout.VERTICAL);root.setBackgroundColor(IVORY);root.setLayoutDirection(View.LAYOUT_DIRECTION_RTL);
        root.setOnApplyWindowInsetsListener((v,in)->{if(Build.VERSION.SDK_INT>=30){android.graphics.Insets bars=in.getInsets(WindowInsets.Type.systemBars()|WindowInsets.Type.displayCutout());v.setPadding(bars.left,bars.top,bars.right,bars.bottom);}else v.setPadding(in.getSystemWindowInsetLeft(),in.getSystemWindowInsetTop(),in.getSystemWindowInsetRight(),in.getSystemWindowInsetBottom());return in;});
        getWindow().setStatusBarColor(NAVY);getWindow().setNavigationBarColor(IVORY);
        LinearLayout head=new LinearLayout(this);head.setOrientation(LinearLayout.HORIZONTAL);head.setGravity(Gravity.CENTER_VERTICAL);head.setBackgroundColor(NAVY);head.setPadding(dp(14),dp(8),dp(14),dp(8));root.addView(head);
        TextView brand=label("استوديو خطوة",23,Color.WHITE,true);head.addView(brand,new LinearLayout.LayoutParams(0,-2,1));
        Button back=button("رجوع",false,()->onBackPressed());head.addView(back,new LinearLayout.LayoutParams(dp(80),dp(48)));
        scroll=new ScrollView(this);scroll.setFillViewport(true);root.addView(scroll,new LinearLayout.LayoutParams(-1,0,1));
        body=new LinearLayout(this);body.setOrientation(LinearLayout.VERTICAL);body.setPadding(dp(15),dp(13),dp(15),dp(30));scroll.addView(body);
        put(body,label("اصنع فيديو تعليميًا",24,NAVY,true),0);
        put(body,label("نسخة تجريبية للمالك · 9:16 · تصدير MP4 مع صوت",14,MUTED,false),2);
        LinearLayout design=panel(body,"هوية الحلقة");
        title=field("عنوان الحلقة","كيف تطلب قهوة بالألماني؟",70,true);put(design,title,4);
        theme=spinner(new String[]{"المقهى · أخضر ومرجاني","المدينة · أزرق","الصف · رملي"});theme.setContentDescription("خلفية الفيديو");put(design,caption("الخلفية"),8);put(design,theme,2);
        mode=spinner(new String[]{"نطق محلي أو تسجيلات مرفقة","موسيقى فقط — دون تعليق صوتي"});mode.setContentDescription("نمط التعليق الصوتي");put(design,caption("التعليق الصوتي"),8);put(design,mode,2);
        voiceInfo=label("جارٍ التحقق من الأصوات المحلية…",13,MUTED,false);put(design,voiceInfo,4);
        music=check("موسيقى أصلية هادئة",true);repeat=check("كرّر النطق الألماني",true);quiz=check("سؤال مراجعة في النهاية",true);
        put(design,music,3);put(design,repeat,0);put(design,quiz,0);
        LinearLayout actions=panel(body,"المعاينة والتصدير");
        status=label("أضف الجمل ثم اضغط إنشاء.",14,MUTED,false);status.setAccessibilityLiveRegion(View.ACCESSIBILITY_LIVE_REGION_POLITE);put(actions,status,0);
        progress=new ProgressBar(this,null,android.R.attr.progressBarStyleHorizontal);progress.setMax(100);progress.setProgressTintList(ColorStateList.valueOf(TEAL));progress.setVisibility(View.GONE);put(actions,progress,4);
        create=button("إنشاء ومعاينة الفيديو",true,this::generate);put(actions,create,8);
        LinearLayout row=new LinearLayout(this);row.setOrientation(LinearLayout.HORIZONTAL);
        save=button("حفظ MP4",false,this::saveVideo);save.setEnabled(false);row.addView(save,new LinearLayout.LayoutParams(0,dp(50),1));
        share=button("مشاركة",false,this::shareVideo);share.setEnabled(false);row.addView(share,new LinearLayout.LayoutParams(0,dp(50),1));
        cancel=button("إلغاء الإنشاء",false,()->{cancelled=true;cancel.setEnabled(false);status.setText("جارٍ الإلغاء…");});cancel.setEnabled(false);row.addView(cancel,new LinearLayout.LayoutParams(0,dp(50),1));put(actions,row,4);
        player=new VideoView(this);player.setContentDescription("معاينة الفيديو مع الصوت");player.setVisibility(View.GONE);put(actions,player,9);
        mediaController=new MediaController(this);player.setMediaController(mediaController);mediaController.setAnchorView(player);
        player.setOnErrorListener((p,w,e)->{status.setText("تعذر تشغيل المعاينة على هذا الهاتف. يمكنك حفظ الملف والتحقق منه في مشغل الجهاز.");return true;});
        reset=button("استعادة مثال المقهى",false,()->new AlertDialog.Builder(this).setTitle("استعادة المثال؟").setMessage("سيحل المثال محل نصوص المسودة الحالية. لن تُحذف ملفات الفيديو المحفوظة.").setNegativeButton("إلغاء",null).setPositiveButton("استعادة",(d,w)->{stopPreview();loadExample();saveDraft();changed();}).show());put(body,reset,8);
        sceneList=new LinearLayout(this);sceneList.setOrientation(LinearLayout.VERTICAL);put(body,sceneList,4);
        add=button("إضافة مشهد",false,()->{if(scenes.size()<StudioTimeline.MAX_SCENES){append(new DraftScene("","",0,""));refreshSceneNames();changed();saveDraft();}});put(body,add,8);
        put(body,label("يُحفظ النص محليًا. لا تُرسل الجمل أو التسجيلات إلى الإنترنت. إذا لم يتوفر صوت الهاتف بالعربية أو الألمانية، أرفق تسجيلًا قصيرًا لكل مشهد.",13,MUTED,false),10);
        setContentView(root);root.requestApplyInsets();
        editControls.addAll(Arrays.asList(title,theme,mode,music,repeat,quiz,reset,add));
        restoreDraft();building=false;refreshSceneNames();watch(title);listen(theme);listen(mode);
        for(CheckBox b:new CheckBox[]{music,repeat,quiz})b.setOnCheckedChangeListener((v,c)->changed());
        tts=new TextToSpeech(this,statusCode->new Handler(Looper.getMainLooper()).post(()->{if(closed)return;ttsReady=statusCode==TextToSpeech.SUCCESS;updateVoiceInfo();}));
        player.setOnPreparedListener(p->{if(closed)return;p.setVolume(1f,1f);player.seekTo(1);player.start();android.util.Log.i("KhutwaVideoStudio","preview prepared duration_ms="+p.getDuration());player.postDelayed(()->{if(!closed&&!dirty&&player.isPlaying())android.util.Log.i("KhutwaVideoStudio","preview playback position_ms="+player.getCurrentPosition());},1800);status.setText("الفيديو جاهز · "+(readyFrames/StudioTimeline.FPS)+" ثانية. شغّل الصوت من الهاتف، واحفظ MP4 عند رضاك.");});
    }
    private void updateVoiceInfo(){
        if(!ttsReady||tts==null){voiceInfo.setText("أصوات الهاتف غير جاهزة. يمكنك إرفاق الملفات أو اختيار الموسيقى فقط.");return;}
        boolean de=StudioAudio.offlineVoice(tts,"de")!=null,ar=StudioAudio.offlineVoice(tts,"ar")!=null;
        voiceInfo.setText("الألماني: "+(de?"محلي جاهز":"غير مثبّت")+" · العربي: "+(ar?"محلي جاهز":"غير مثبّت")+(de&&ar?"":"\nثبّت حزم النطق في إعدادات الهاتف أو أرفق تسجيلات."));
    }
    private TextView label(String s,int sp,int color,boolean bold){TextView t=new TextView(this);t.setText(s);t.setTextSize(sp);t.setTextColor(color);t.setGravity(Gravity.START);if(bold)t.setTypeface(Typeface.DEFAULT,Typeface.BOLD);return t;}
    private TextView caption(String s){return label(s,13,MUTED,true);}
    private GradientDrawable bg(int color,int radius,int border){GradientDrawable d=new GradientDrawable();d.setColor(color);d.setCornerRadius(dp(radius));if(border!=0)d.setStroke(dp(1),border);return d;}
    private void put(LinearLayout p,View v,int top){LinearLayout.LayoutParams params=new LinearLayout.LayoutParams(-1,-2);params.topMargin=dp(top);if(v==player)params.height=dp(352);p.addView(v,params);}
    private LinearLayout panel(LinearLayout parent,String name){LinearLayout p=new LinearLayout(this);p.setOrientation(LinearLayout.VERTICAL);p.setPadding(dp(12),dp(12),dp(12),dp(12));p.setBackground(bg(SURFACE,16,0xffd9e5db));put(parent,p,10);put(p,label(name,18,NAVY,true),0);return p;}
    private Button button(String text,boolean primary,Runnable click){Button b=new Button(this);b.setAllCaps(false);b.setText(text);b.setTextSize(15);b.setMinHeight(dp(48));b.setTextColor(primary?Color.WHITE:NAVY);b.setBackgroundTintList(ColorStateList.valueOf(primary?TEAL:0xffdcece6));b.setOnClickListener(v->click.run());return b;}
    private EditText field(String hint,String value,int limit,boolean rtl){EditText e=new EditText(this);e.setText(value);e.setHint(hint);e.setTextSize(16);e.setTextColor(NAVY);e.setHintTextColor(MUTED);e.setPadding(dp(11),dp(8),dp(11),dp(8));e.setBackground(bg(Color.WHITE,9,0xffc8d8d4));e.setFilters(new InputFilter[]{new InputFilter.LengthFilter(limit)});e.setSingleLine(false);e.setMaxLines(3);e.setInputType(android.text.InputType.TYPE_CLASS_TEXT|android.text.InputType.TYPE_TEXT_FLAG_MULTI_LINE|android.text.InputType.TYPE_TEXT_FLAG_CAP_SENTENCES);e.setTextDirection(rtl?View.TEXT_DIRECTION_RTL:View.TEXT_DIRECTION_LTR);e.setGravity(Gravity.TOP|(rtl?Gravity.RIGHT:Gravity.LEFT));return e;}
    private Spinner spinner(String[] values){Spinner s=new Spinner(this);ArrayAdapter<String> a=new ArrayAdapter<>(this,android.R.layout.simple_spinner_item,values);a.setDropDownViewResource(android.R.layout.simple_spinner_dropdown_item);s.setAdapter(a);s.setMinimumHeight(dp(48));return s;}
    private CheckBox check(String s,boolean value){CheckBox b=new CheckBox(this);b.setText(s);b.setTextColor(NAVY);b.setChecked(value);b.setButtonTintList(ColorStateList.valueOf(TEAL));b.setMinHeight(dp(44));return b;}
    private void watch(EditText e){e.addTextChangedListener(new TextWatcher(){public void beforeTextChanged(CharSequence s,int st,int c,int a){}public void onTextChanged(CharSequence s,int st,int before,int count){changed();}public void afterTextChanged(Editable s){}});}
    private void listen(Spinner s){s.setOnItemSelectedListener(new android.widget.AdapterView.OnItemSelectedListener(){public void onItemSelected(AdapterView<?> p,View v,int n,long id){changed();}public void onNothingSelected(AdapterView<?> p){}});}
    private void changed(){if(building||busy||closed)return;if(!dirty){stopPreview();dirty=true;status.setText("تغيّرت المسودة. أعد إنشاء الفيديو لتطبيق التعديلات.");}save.setEnabled(false);share.setEnabled(false);}
    private void append(DraftScene d){
        SceneFields s=new SceneFields();s.panel=panel(sceneList,"المشهد "+(scenes.size()+1));s.de=field("الجملة بالألماني",d.de,StudioTimeline.MAX_TEXT,false);s.ar=field("الترجمة بالعربي",d.ar,StudioTimeline.MAX_TEXT,true);
        put(s.panel,caption("Deutsch"),7);put(s.panel,s.de,2);put(s.panel,caption("العربي"),7);put(s.panel,s.ar,2);
        s.speaker=spinner(new String[]{"آدم","ليان"});s.speaker.setSelection(d.speaker==1?1:0);put(s.panel,s.speaker,5);s.audio=d.audio;
        s.fileLabel=label(s.audio.isEmpty()?"صوت الهاتف تلقائيًا":"تم إرفاق تسجيل محلي",13,MUTED,false);put(s.panel,s.fileLabel,5);
        LinearLayout r=new LinearLayout(this);r.setOrientation(LinearLayout.HORIZONTAL);
        Button attach=button("إرفاق تسجيل",false,()->chooseAudio(s));Button clear=button("إزالة التسجيل",false,()->{s.audio="";s.fileLabel.setText("صوت الهاتف تلقائيًا");changed();saveDraft();cleanupAudio();});
        r.addView(attach,new LinearLayout.LayoutParams(0,dp(48),1));r.addView(clear,new LinearLayout.LayoutParams(0,dp(48),1));put(s.panel,r,4);
        Button remove=button("حذف المشهد",false,()->{if(scenes.size()>1){sceneList.removeView(s.panel);scenes.remove(s);editControls.removeAll(s.controls);refreshSceneNames();changed();saveDraft();cleanupAudio();}});put(s.panel,remove,3);
        s.controls.addAll(Arrays.asList(s.de,s.ar,s.speaker,attach,clear,remove));editControls.addAll(s.controls);scenes.add(s);watch(s.de);watch(s.ar);listen(s.speaker);
    }
    private void refreshSceneNames(){for(int i=0;i<scenes.size();i++)((TextView)scenes.get(i).panel.getChildAt(0)).setText("المشهد "+(i+1));add.setEnabled(!busy&&scenes.size()<StudioTimeline.MAX_SCENES);}
    private void loadExample(){
        boolean old=building;building=true;for(SceneFields s:scenes)editControls.removeAll(s.controls);sceneList.removeAllViews();scenes.clear();title.setText("كيف تطلب قهوة بالألماني؟");theme.setSelection(0);mode.setSelection(0);music.setChecked(true);quiz.setChecked(true);repeat.setChecked(true);
        append(new DraftScene("Ich hätte gern einen Kaffee.","بدي قهوة، لو سمحت.",0,""));append(new DraftScene("Mit Milch, bitte.","مع حليب، لو سمحت.",0,""));append(new DraftScene("Zum Mitnehmen, bitte.","سفري، لو سمحت.",0,""));append(new DraftScene("Wie viel kostet das?","قديش سعرها؟",0,""));append(new DraftScene("Das macht drei Euro.","الحساب ثلاثة يورو.",1,""));
        building=old;refreshSceneNames();
    }
    private void restoreDraft(){
        try{String raw=getSharedPreferences(PREF,MODE_PRIVATE).getString("draft","");if(raw.isEmpty()){loadExample();return;}JSONObject obj=new JSONObject(raw);title.setText(obj.getString("title"));theme.setSelection(Math.max(0,Math.min(2,obj.optInt("theme"))));mode.setSelection(obj.optInt("mode")==1?1:0);quiz.setChecked(obj.optBoolean("quiz",true));music.setChecked(obj.optBoolean("music",true));repeat.setChecked(obj.optBoolean("repeat",true));JSONArray a=obj.getJSONArray("scenes");if(a.length()<1||a.length()>StudioTimeline.MAX_SCENES)throw new JSONException("scenes");
            for(int i=0;i<a.length();i++){JSONObject x=a.getJSONObject(i);String f=x.optString("audio","");if(!f.isEmpty()&&!validAudio(f))f="";append(new DraftScene(x.getString("de"),x.getString("ar"),x.optInt("speaker"),f));}
        }catch(Exception e){loadExample();}
    }
    private void saveDraft(){if(title==null||building)return;try{JSONObject obj=new JSONObject();obj.put("title",title.getText().toString());obj.put("theme",theme.getSelectedItemPosition());obj.put("mode",mode.getSelectedItemPosition());obj.put("quiz",quiz.isChecked());obj.put("music",music.isChecked());obj.put("repeat",repeat.isChecked());JSONArray a=new JSONArray();
        for(SceneFields s:scenes){a.put(new JSONObject().put("de",s.de.getText().toString()).put("ar",s.ar.getText().toString()).put("speaker",s.speaker.getSelectedItemPosition()).put("audio",s.audio));}obj.put("scenes",a);getSharedPreferences(PREF,MODE_PRIVATE).edit().putString("draft",obj.toString()).apply();}catch(Exception ignored){}}
    private File voiceDir(){File dir=new File(getFilesDir(),"studio-voice-v1");if(!dir.isDirectory())dir.mkdirs();return dir;}
    private boolean validAudio(String f){return f.matches("[a-f0-9-]{36}\\.audio")&&new File(voiceDir(),f).isFile();}
    private void chooseAudio(SceneFields s){if(busy)return;importIndex=scenes.indexOf(s);Intent i=new Intent(Intent.ACTION_OPEN_DOCUMENT).setType("audio/*").addCategory(Intent.CATEGORY_OPENABLE);try{startActivityForResult(i,IMPORT);}catch(Exception e){status.setText("لا يوجد منتقي ملفات صوتية على الهاتف.");importIndex=-1;}}
    @Override protected void onActivityResult(int req,int result,Intent data){super.onActivityResult(req,result,data);if(req==IMPORT){
        int idx=importIndex;importIndex=-1;if(result!=RESULT_OK||data==null||data.getData()==null||idx<0||idx>=scenes.size()||busy)return;Uri src=data.getData();SceneFields target=scenes.get(idx);setBusy(true,"جارٍ التحقق من التسجيل…");
        worker.submit(()->{File local=new File(voiceDir(),UUID.randomUUID()+".audio");boolean ok=false;try{
            try(InputStream in=getContentResolver().openInputStream(src);OutputStream out=new FileOutputStream(local)){if(in==null)throw new IOException("لم أتمكن من فتح الملف.");byte[] buffer=new byte[32768];int n,total=0;while((n=in.read(buffer))!=-1){StudioAudio.check(this::isCancelled);total+=n;if(total>StudioAudio.MAX_BYTES)throw new IOException("التسجيل أكبر من 16 MB.");out.write(buffer,0,n);}}
            StudioAudio.read(local,this::isCancelled);ok=true;runOnUiThread(()->{if(closed)return;target.audio=local.getName();target.fileLabel.setText("تم إرفاق تسجيل محلي");setBusy(false,"تم التحقق من التسجيل.");changed();saveDraft();cleanupAudio();});
        }catch(Exception e){showError(e,"تعذّر إرفاق التسجيل.");}finally{if(!ok)local.delete();}});
    }else if(req==EXPORT&&result==RESULT_OK&&data!=null&&data.getData()!=null&&readyFile!=null&&readyFile.isFile()&&!dirty&&!busy){
        Uri dst=data.getData();File source=readyFile;setBusy(true,"جارٍ حفظ الفيديو…");
        worker.submit(()->{try(InputStream in=new FileInputStream(source);OutputStream out=getContentResolver().openOutputStream(dst,"wt")){if(out==null)throw new IOException("تعذّر فتح مكان الحفظ.");byte[] b=new byte[32768];int n;while((n=in.read(b))!=-1){StudioAudio.check(this::isCancelled);out.write(b,0,n);}out.flush();
            runOnUiThread(()->{if(!closed)setBusy(false,"تم حفظ MP4. افتحه من الاستوديو أو تطبيق الملفات.");});
        }catch(Exception e){showError(e,"تعذّر حفظ الفيديو.");}});
    }}
    private boolean isCancelled(){return cancelled||closed;}
    private void setBusy(boolean value,String message){if(closed)return;busy=value;cancelled=false;getWindow().setFlags(value?WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON:0,WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);for(View v:editControls)v.setEnabled(!value);create.setEnabled(!value);boolean ready=!value&&!dirty&&readyFile!=null&&readyFile.isFile();save.setEnabled(ready);share.setEnabled(ready);cancel.setEnabled(value);progress.setVisibility(value?View.VISIBLE:View.GONE);if(value)progress.setProgress(0);status.setText(message);refreshSceneNames();}
    private void showError(Exception e,String fallback){android.util.Log.w("KhutwaVideoStudio",fallback,e);runOnUiThread(()->{if(closed)return;String m=e instanceof InterruptedException?"أُلغي الإنشاء.":e.getMessage();setBusy(false,m!=null&&m.matches("(?s).*[\\u0600-\\u06ff].*")?m:fallback+" جرّب ملفًا أقصر أو تحقّق من إمكانات الهاتف.");});}
    private void generate(){
        if(busy)return;saveDraft();stopPreview();final List<StudioTimeline.Scene> items=new ArrayList<>();final String episode=title.getText().toString().trim();final int layout=theme.getSelectedItemPosition();final boolean spoken=mode.getSelectedItemPosition()==0,withMusic=music.isChecked(),withQuiz=quiz.isChecked(),again=repeat.isChecked();
        try{if(episode.isEmpty())throw new IllegalArgumentException("اكتب عنوانًا للحلقة.");if(!spoken&&!withMusic)throw new IllegalArgumentException("فعّل الموسيقى في وضع دون تعليق صوتي.");for(SceneFields s:scenes)items.add(new StudioTimeline.Scene(s.de.getText().toString(),s.ar.getText().toString(),s.speaker.getSelectedItemPosition(),s.audio));
            if(spoken&&items.stream().anyMatch(s->s.audio.isEmpty())&&(!ttsReady||StudioAudio.offlineVoice(tts,"de")==null||StudioAudio.offlineVoice(tts,"ar")==null))throw new IllegalArgumentException("الصوت المحلي الألماني أو العربي غير متاح. ثبّت حزم الصوت أو أرفق تسجيلًا لكل مشهد.");
        }catch(Exception e){status.setText(e.getMessage());return;}
        dirty=true;setBusy(true,"جارٍ تحضير الأصوات…");final TextToSpeech localTts=tts;
        worker.submit(()->{File temp=null;boolean ok=false;try{
            List<StudioTimeline.Narration> narration=new ArrayList<>();
            for(int i=0;i<items.size();i++){StudioAudio.check(this::isCancelled);StudioTimeline.Scene s=items.get(i);postProgress(1+6*i/items.size(),"تحضير المشهد "+(i+1)+" من "+items.size()+"…");
                if(!spoken)narration.add(StudioTimeline.Narration.silent());
                else if(!s.audio.isEmpty()){if(!validAudio(s.audio))throw new IOException("أعد إرفاق التسجيل المفقود.");narration.add(new StudioTimeline.Narration(null,null,StudioAudio.read(new File(voiceDir(),s.audio),this::isCancelled)));}
                else{float[] de=StudioAudio.speak(localTts,s.de,"de",getCacheDir(),this::isCancelled);float[] ar=StudioAudio.speak(localTts,s.ar,"ar",getCacheDir(),this::isCancelled);narration.add(new StudioTimeline.Narration(de,ar,null));}
            }
            StudioTimeline timeline=new StudioTimeline(episode,layout,items,narration,withQuiz,again);
            if(spoken&&!timeline.hasSpeech)throw new IOException("لم يتم إنشاء أي تعليق صوتي.");
            File generated=File.createTempFile("khutwa-studio-",".mp4",getCacheDir());temp=generated;
            StudioVideoExporter.export(timeline,withMusic,generated,getCacheDir(),this::isCancelled,this::postProgress);
            StudioAudio.check(this::isCancelled);ok=true;runOnUiThread(()->{if(closed){generated.delete();return;}if(readyFile!=null)readyFile.delete();readyFile=generated;readyFrames=timeline.frames;dirty=false;setBusy(false,timeline.hasSpeech?"تم إنشاء الفيديو مع التعليق الصوتي.":"تم إنشاء الفيديو بالموسيقى فقط، دون تعليق صوتي.");player.setVisibility(View.VISIBLE);player.setVideoURI(Uri.fromFile(readyFile));save.setEnabled(true);share.setEnabled(true);});
        }catch(Exception e){showError(e,"تعذّر إنشاء الفيديو.");}finally{if(!ok&&temp!=null)temp.delete();}});
    }
    private void postProgress(int n,String message){runOnUiThread(()->{if(!closed&&busy&&!cancelled){progress.setProgress(n);status.setText(message);}});}
    private void saveVideo(){if(busy||dirty||readyFile==null||!readyFile.isFile())return;player.pause();Intent i=new Intent(Intent.ACTION_CREATE_DOCUMENT).setType("video/mp4").addCategory(Intent.CATEGORY_OPENABLE).putExtra(Intent.EXTRA_TITLE,"Khutwa-video-"+java.time.LocalDate.now()+".mp4");try{startActivityForResult(i,EXPORT);}catch(Exception e){status.setText("لا يوجد تطبيق لحفظ ملفات الفيديو.");}}
    private void shareVideo(){
        if(busy||dirty||readyFile==null||!readyFile.isFile())return;
        player.pause();
        try{
            Uri uri=FileProvider.getUriForFile(this,getPackageName()+".files",readyFile);
            Intent send=new Intent(Intent.ACTION_SEND).setType("video/mp4").putExtra(Intent.EXTRA_STREAM,uri).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
            startActivity(Intent.createChooser(send,"مشاركة فيديو خطوة"));
        }catch(Exception e){status.setText("تعذّرت المشاركة. احفظ الفيديو ثم شاركه من تطبيق الملفات.");}
    }
    private void stopPreview(){if(player!=null){player.stopPlayback();player.setVisibility(View.GONE);}if(readyFile!=null){readyFile.delete();readyFile=null;}}
    private void cleanupAudio(){Set<String> active=new HashSet<>();for(SceneFields s:scenes)if(!s.audio.isEmpty())active.add(s.audio);File[] files=voiceDir().listFiles();if(files!=null)for(File f:files)if(f.getName().matches("[a-f0-9-]{36}\\.audio")&&!active.contains(f.getName()))f.delete();}
    @Override protected void onPause(){super.onPause();saveDraft();if(player!=null&&player.isPlaying())player.pause();}
    @Override public void onBackPressed(){if(busy)new AlertDialog.Builder(this).setTitle("إلغاء العملية؟").setNegativeButton("متابعة",null).setPositiveButton("إلغاء وخروج",(d,w)->{cancelled=true;finish();}).show();else super.onBackPressed();}
    @Override protected void onDestroy(){closed=true;cancelled=true;stopPreview();TextToSpeech old=tts;worker.submit(()->{if(old!=null){old.stop();old.shutdown();}});worker.shutdown();super.onDestroy();}
}
