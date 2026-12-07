package app.khutwa.deutsch.lernen;
import android.Manifest;
import android.app.*;
import android.os.*;
import android.content.pm.PackageManager;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.media.*;
import android.text.InputType;
import android.view.*;
import android.widget.*;
import org.json.*;
import java.io.*;
import java.net.*;
import java.util.*;
import javax.net.ssl.HttpsURLConnection;

/** Developer-only private endpoint, real speech turns, no hardcoded secrets. */
public final class PhoneActivity extends Activity {
 final int navy=0xff153c5d,teal=0xff168d91,gold=0xffffc98a;
 final Handler ui=new Handler(Looper.getMainLooper());
 final JSONArray history=new JSONArray(); final ArrayList<String> corrections=new ArrayList<>();
 LinearLayout body;TextView state,answer,report,talk;EditText endpoint,token;Spinner role,level;CheckBox consent;
 MediaRecorder recorder;MediaPlayer player;File input,output;volatile HttpsURLConnection connection;volatile int generation;volatile boolean destroyed;boolean busy=false,active=false;
 String server="",auth="",roleValue="",levelValue="";int turns;long started;
 int dp(int n){return Math.round(n*getResources().getDisplayMetrics().density);}
 GradientDrawable bg(int a,int b,int r){GradientDrawable d=new GradientDrawable(GradientDrawable.Orientation.TL_BR,new int[]{a,b});d.setCornerRadius(dp(r));return d;}
 TextView text(String s,int size,int col,boolean bold){TextView t=new TextView(this);t.setText(s);t.setTextSize(size);t.setTextColor(col);t.setTypeface(Typeface.DEFAULT,bold?1:0);t.setPadding(dp(7),dp(7),dp(7),dp(7));body.addView(t);return t;}
 TextView btn(String s,Runnable r,int color){TextView t=text(s,16,color==gold?navy:Color.WHITE,true);t.setBackground(bg(color,color,17));t.setGravity(Gravity.CENTER);t.setMinHeight(dp(48));t.setFocusable(true);t.setOnClickListener(v->r.run());LinearLayout.LayoutParams lp=(LinearLayout.LayoutParams)t.getLayoutParams();lp.topMargin=dp(8);return t;}
 void page(){ScrollView scroll=new ScrollView(this);body=new LinearLayout(this);body.setOrientation(1);body.setLayoutDirection(View.LAYOUT_DIRECTION_RTL);body.setPadding(dp(18),dp(16),dp(18),dp(24));body.setBackground(bg(navy,0xff0b243a,0));scroll.addView(body);setContentView(scroll);}
 @Override public void onCreate(Bundle b){super.onCreate(b);input=new File(getCacheDir(),"phone221-"+UUID.randomUUID()+".m4a");output=new File(getCacheDir(),"phone221-"+UUID.randomUUID()+".mp3");setup();}
 EditText field(String hint,boolean secret){EditText e=new EditText(this);e.setTextColor(Color.WHITE);e.setHintTextColor(0xffc6dbe6);e.setHint(hint);e.setSingleLine(true);e.setTextDirection(View.TEXT_DIRECTION_LTR);e.setInputType(secret?InputType.TYPE_CLASS_TEXT|InputType.TYPE_TEXT_VARIATION_PASSWORD:InputType.TYPE_CLASS_TEXT|InputType.TYPE_TEXT_VARIATION_URI);body.addView(e);return e;}
 Spinner spinner(String[] values){Spinner s=new Spinner(this);ArrayAdapter<String> ad=new ArrayAdapter<>(this,android.R.layout.simple_spinner_dropdown_item,values);s.setAdapter(ad);s.setBackground(bg(0xffe0edf5,Color.WHITE,10));s.setMinimumHeight(dp(48));body.addView(s);return s;}
 void setup(){page();text("AI Phone | خطوة",26,Color.WHITE,true);text("اتصال تدريبي مع مدرّب مولد بالذكاء الاصطناعي، وليس إنسانًا. هذا الإصدار التجريبي يتطلب خادم المالك الخاص عبر HTTPS. لا يعمل تلقائيًا دون تهيئته.",15,0xffd0e9ee,false);
 text("إعداد اتصال تجريبي خاص",17,Color.WHITE,true);endpoint=field("https://your-server.example/turn",false);token=field("رمز دخول الخادم (ليس مفتاح API)",true);
 text("الموقف",14,Color.WHITE,true);role=spinner(new String[]{"مدرس","صديق","مقابلة عمل","فندق","مطعم","محطة قطار"});text("المستوى",14,Color.WHITE,true);level=spinner(new String[]{"Pre-A1","A1","A2","B1","B2","C1","C2"});level.setSelection(1);
 consent=new CheckBox(this);consent.setText("أوافق على إرسال كل مقطع أسجله ونص الحوار إلى خادم المالك وخدمة الذكاء الاصطناعي لمعالجة الصوت. لا أذكر بيانات شخصية.");consent.setTextColor(Color.WHITE);body.addView(consent);
 state=text("",13,0xffffd6a1,false);btn("بدء مكالمة تجريبية",()->begin(),gold);btn("رجوع",()->finish(),teal);}
 void begin(){try{URI u=new URI(endpoint.getText().toString().trim());String t=token.getText().toString().trim();if(!"https".equals(u.getScheme())||u.getHost()==null||u.getUserInfo()!=null||u.getQuery()!=null||u.getFragment()!=null||!"/turn".equals(u.getPath())||t.length()<32||t.length()>256||!t.matches("[A-Za-z0-9_-]+"))throw new IllegalArgumentException();if(!consent.isChecked()){state.setText("تحتاج الموافقة قبل الاتصال");return;}
 server=u.toString();auth=t;roleValue=new String[]{"teacher","friend","interview","hotel","restaurant","station"}[role.getSelectedItemPosition()];levelValue=level.getSelectedItem().toString();token.setText("");active=true;started=SystemClock.elapsedRealtime();callScreen();
 }catch(Exception e){state.setText("أدخل رابط HTTPS صالحًا ينتهي بـ /turn ورمز الخادم الخاص.");}}
 void callScreen(){page();text("●  Khutwa AI Phone",24,Color.WHITE,true);text("مدرّب ذكي · "+levelValue,15,0xffa8e4df,true);state=text("تحدث بالألمانية، ثم اضغط إرسال. الرد صوتي بعد كل دور.",16,Color.WHITE,false);answer=text("",17,Color.WHITE,false);talk=btn("🎙  تحدث",()->{if(recorder!=null)sendRecording();else record();},gold);btn("إيقاف الرد الصوتي",()->releasePlayer(),teal);btn("إنهاء المكالمة",()->endCall(),0xffb93c46);report=text("",14,0xffe5f5f4,false);}
 void record(){if(!active||busy)return;if(turns>=12){state.setText("انتهى الحد التجريبي لهذه المكالمة (12 دورًا).");return;}releasePlayer();if(checkSelfPermission(Manifest.permission.RECORD_AUDIO)!=PackageManager.PERMISSION_GRANTED){requestPermissions(new String[]{Manifest.permission.RECORD_AUDIO},221);state.setText("اسمح بالميكروفون ثم اضغط مرة أخرى.");return;}
 try{input.delete();MediaRecorder r=new MediaRecorder();recorder=r;r.setAudioSource(MediaRecorder.AudioSource.MIC);r.setOutputFormat(MediaRecorder.OutputFormat.MPEG_4);r.setAudioEncoder(MediaRecorder.AudioEncoder.AAC);r.setAudioSamplingRate(16000);r.setAudioEncodingBitRate(32000);r.setOutputFile(input.getAbsolutePath());r.setMaxDuration(20000);r.setOnInfoListener((m,w,x)->{if(m==recorder&&w==MediaRecorder.MEDIA_RECORDER_INFO_MAX_DURATION_REACHED)sendRecording();});r.prepare();r.start();talk.setText("إرسال الكلام");state.setText("تسجيل · 20 ثانية كحد أقصى");}catch(Exception e){stopRecorder(false);state.setText("تعذر التسجيل");}}
 boolean stopRecorder(boolean keep){MediaRecorder r=recorder;recorder=null;if(r==null)return false;boolean ok=false;try{r.stop();ok=keep;}catch(Exception ignored){}finally{r.release();}if(!ok)input.delete();return ok;}
 static byte[] readBound(InputStream in,int max)throws IOException{try(InputStream src=in;ByteArrayOutputStream out=new ByteArrayOutputStream()){byte[] b=new byte[8192];int n;while((n=src.read(b))!=-1){if(out.size()+n>max)throw new IOException();out.write(b,0,n);}return out.toByteArray();}}
 void sendRecording(){if(!active||busy||!stopRecorder(true)){if(talk!=null)talk.setText("🎙  تحدث");if(active)state.setText("التسجيل قصير أو غير صالح");return;}busy=true;talk.setEnabled(false);talk.setText("جارٍ المعالجة");state.setText("جارٍ فهم الكلام والرد…");
 final File sent=new File(getCacheDir(),"phone-turn-"+UUID.randomUUID()+".m4a");if(!input.renameTo(sent)){input.delete();busy=false;talk.setEnabled(true);talk.setText("🎙  تحدث");state.setText("تعذر تجهيز التسجيل");return;}final int g=++generation;final String host=server,credential=auth;final String old=history.toString();final String l=levelValue,r=roleValue;
 new Thread(()->{HttpsURLConnection c=null;try{byte[] data=readBound(new FileInputStream(sent),1_100_000);sent.delete();JSONObject json=new JSONObject();json.put("audio",android.util.Base64.encodeToString(data,android.util.Base64.NO_WRAP));json.put("consent",true);json.put("level",l);json.put("role",r);json.put("history",new JSONArray(old));byte[] payload=json.toString().getBytes(java.nio.charset.StandardCharsets.UTF_8);
 if(g!=generation||destroyed)return;c=(HttpsURLConnection)new URL(host).openConnection();connection=c;c.setInstanceFollowRedirects(false);c.setRequestMethod("POST");c.setConnectTimeout(15000);c.setReadTimeout(120000);c.setDoOutput(true);c.setRequestProperty("Authorization","Bearer "+credential);c.setRequestProperty("Content-Type","application/json");c.setFixedLengthStreamingMode(payload.length);try(OutputStream os=c.getOutputStream()){os.write(payload);}
 int status=c.getResponseCode();if(status!=200)throw new IOException(status==429?"limit":"unavailable");
 JSONObject result=new JSONObject(new String(readBound(c.getInputStream(),2_000_000),java.nio.charset.StandardCharsets.UTF_8));String heard=result.getString("heard"),reply=result.getString("reply"),fix=result.optString("correction"),why=result.optString("explanation");byte[] sound=android.util.Base64.decode(result.getString("audio"),android.util.Base64.DEFAULT);if(sound.length==0||sound.length>1_000_000)throw new IOException();
 runOnUiThread(()->{if(g!=generation||!active||destroyed)return;busy=false;turns++;talk.setEnabled(true);talk.setText("🎙  تحدث");state.setText("دور "+turns+" · سمعتُ: "+heard);answer.setText(reply);if(!fix.isEmpty()){corrections.add("قلت: "+heard+"\nالأفضل: "+fix+"\n"+why);report.setText("تصحيح آخر دور:\n"+corrections.get(corrections.size()-1));}else report.setText("لم يقترح المدرّب تصحيحًا لهذا الدور.");
 try{while(history.length()>6)history.remove(0);history.put(new JSONObject().put("role","user").put("content",heard));history.put(new JSONObject().put("role","assistant").put("content",reply));releasePlayer();try(FileOutputStream out=new FileOutputStream(output)){out.write(sound);}MediaPlayer m=new MediaPlayer();player=m;m.setDataSource(output.getAbsolutePath());m.setOnPreparedListener(p->{if(p==player&&active)p.start();});m.setOnCompletionListener(p->{if(p==player)releasePlayer();});m.setOnErrorListener((p,x,y)->{releasePlayer();return true;});m.prepareAsync();}catch(Exception e){releasePlayer();state.append("\nتعذر تشغيل الرد؛ النص متاح.");}});
 }catch(Exception e){runOnUiThread(()->{if(g==generation&&active&&!destroyed){busy=false;talk.setEnabled(true);talk.setText("🎙  تحدث");state.setText("تعذر الرد. تحقق من اتصال الخادم أو حد الاستخدام.");}});}finally{sent.delete();if(c!=null)c.disconnect();if(connection==c)connection=null;}}).start();}
 void releasePlayer(){MediaPlayer p=player;player=null;if(p!=null)p.release();output.delete();}
 void stop(){generation++;busy=false;stopRecorder(false);releasePlayer();HttpURLConnection c=connection;if(c!=null)c.disconnect();input.delete();}
 void endCall(){active=false;stop();auth="";server="";while(history.length()>0)history.remove(0);page();text("انتهت المكالمة",25,Color.WHITE,true);text("الأدوار المكتملة: "+turns+" · "+((SystemClock.elapsedRealtime()-started)/1000)+" ثانية",16,Color.WHITE,false);text("ملاحظات لغوية من النموذج وليست تقييمًا للنطق.",14,0xffcde9e6,false);for(String fix:corrections)text(fix,15,Color.WHITE,false);btn("إغلاق وحذف التقرير من الذاكرة",()->{corrections.clear();finish();},teal);}
 @Override protected void onPause(){if(active){stop();if(talk!=null){talk.setEnabled(true);talk.setText("🎙  تحدث");}if(state!=null)state.setText("توقف الصوت عند مغادرة الشاشة.");}super.onPause();}
 @Override protected void onDestroy(){destroyed=true;active=false;stop();auth="";server="";corrections.clear();super.onDestroy();}
 @Override public void onBackPressed(){if(active)endCall();else super.onBackPressed();}
}
