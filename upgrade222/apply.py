from pathlib import Path
import sys,hashlib,shutil,json,csv,urllib.request,urllib.parse,time
root=Path(sys.argv[1]).resolve();here=Path(__file__).resolve().parent
j=root/'Android/app/src/main/java/app/khutwa/deutsch/lernen';d=root/'Shared/data'
before={p.relative_to(root).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in root.rglob('*') if p.is_file()}
def patch(path,pairs):
 s=path.read_text()
 for a,b in pairs:
  assert s.count(a)==1,(path.name,a,s.count(a))
  s=s.replace(a,b,1)
 path.write_text(s,encoding='utf-8')
shutil.copyfile(here/'AudiobookActivity.java',j/'AudiobookActivity.java')
patch(j/'MainActivity.java',[
 ('            if(entry.equals("long")||entry.equals("books"))startActivity(new Intent(this,LongAudioActivity.class).putExtra("mode",entry));\n            else if(entry.equals("phone"))startActivity(new Intent(this,PhoneActivity.class));','''            if(entry.equals("books"))startActivity(new Intent(this,AudiobookActivity.class));
            else if(entry.equals("long"))startActivity(new Intent(this,LongAudioActivity.class).putExtra("mode",entry));
            else if(entry.equals("phone")){open("free");}
            else if(entry.equals("phone-config"))startActivity(new Intent(this,PhoneActivity.class));'''),
 ('        title("محادثة مفتوحة  ·  "+level);','''        title("مكالمة خطوة  ·  "+level);
        if(!liveTalk){
            LinearLayout welcome=card(dark);
            line(welcome,"☎   Deutsch mit Khutwa",22,peach,true,true);
            line(welcome,"تدرّب بالصوت دون إدخال عنوان خادم أو رمز دخول.",16,white,true,false);
            line(welcome,"صوت الجهاز مولّد آليًا. إذا توفّر نموذج توليدي محلي يستخدمه التطبيق، وإلا يختار أسئلة تدريبية محددة. المحادثة السحابية الحرة غير مفعّلة.",13,0xffdce9f7,false,false);
        }'''),
 ('button(body,"ابدأ بالصوت  ·  تكلّم الآن","liveStart",brand,white);','button(body,"☎  بدء المكالمة التدريبية","liveStart",brand,white);'),
 ('        line(c,mic!=null?"●   دورك الآن":speakingBusy?"●   أفكّر في ردّك":"●   المدرّس يتحدث",19,peach,true,false);','''        line(c,"☎   مكالمة خطوة",23,white,true,false);
        line(c,mic!=null?"●   دورك الآن":speakingBusy?"●   أفكّر في ردّك":"●   المدرّس يتحدث",19,peach,true,false);
        line(c,has("engine")?get("engine"):"تدريب صوتي على الجهاز",12,0xffdce9f7,false,false);'''),
 ('        button(c,"إنهاء المحادثة الصوتية","endLive",peach,dark);','        button(c,"إنهاء المكالمة","endLive",peach,dark);'),
 ('        title("إعدادات الدراسة");button(body,"اختر صوت المدرّس وجرّبه","go:speaker",brand,white);toolsMenu();','''        title("إعدادات الدراسة");button(body,"اختر صوت المدرّس وجرّبه","go:speaker",brand,white);toolsMenu();
        heading("إعدادات اختبار المالك");
        line(body,"للمطور أو مالك الخادم فقط. لا يحتاج الطالب إلى هذه البيانات. الخدمة السحابية ليست متصلة افتراضيًا.",14,dim,false,false);
        button(body,"اختبار اتصال خاص بالخادم","speak22:phone-config",lavender,brand);'''),
 ('    @Override public void onActivityResult(int request,int result,Intent data){','''    @Override protected void onNewIntent(Intent intent){
        super.onNewIntent(intent);setIntent(intent);
        if(intent.getBooleanExtra("khutwaLocalCall",false)){
            try{open("free");}catch(Exception e){error(e);}
        }
    }
    @Override public void onActivityResult(int request,int result,Intent data){''')
])
patch(j/'PremiumMedia.java',[
 ('"AI Phone · مكالمة حرة"','"AI Phone · مكالمة تدريبية"'),
 ('المكالمة تحتاج خادمًا خاصًا • البودكاست الطويل يحتاج تنزيلًا','المكالمة التدريبية على الجهاز • البودكاست الطويل يحتاج تنزيلًا')
])
patch(j/'SpeakActivity.java',[
 ('button(p,"AI Phone · اتصال بخادم خاص",()->live(),false);','button(p,"AI Phone · مكالمة تدريبية",()->live(),false);'),
 ('line(body,"مكالمة الذكاء الاصطناعي متاحة للتجربة عند إعداد خادم خاص. تتطلب موافقة على إرسال الصوت. لا يعمل الاتصال دون الخادم.",16,navy,false,false);button(body,"إعداد AI Phone",()->startActivity(new android.content.Intent(this,PhoneActivity.class)),true);','''line(body,"ابدأ تدريبًا صوتيًا على الهاتف. يعتمد التوليد الحر على توفر نموذج الجهاز؛ وإلا تستخدم أسئلة تعليمية محددة. صوت الرد مولد آليًا، وقد تستخدم خدمة التعرف على الكلام الإنترنت.",16,navy,false,false);
        button(body,"ابدأ المكالمة التدريبية",()->{android.content.Intent i=new android.content.Intent(this,MainActivity.class).addFlags(android.content.Intent.FLAG_ACTIVITY_CLEAR_TOP|android.content.Intent.FLAG_ACTIVITY_SINGLE_TOP).putExtra("khutwaLocalCall",true);startActivity(i);finish();},true);''')
])
p=j/'LongAudioActivity.java';s=p.read_text();a=s.index('    void books(){');b=s.index('    void episode(',a)
s=s[:a]+'''    void books(){startActivity(new Intent(this,AudiobookActivity.class));finish();}
'''+s[b:];p.write_text(s,encoding='utf-8')
patch(j/'PhoneActivity.java',[
 ('void setup(){page();text("AI Phone | خطوة",26,Color.WHITE,true);','void setup(){page();text("اختبار اتصال المالك",26,Color.WHITE,true);'),
 ('scroll.addView(body);setContentView(scroll);','''scroll.addView(body);scroll.setFillViewport(true);scroll.setBackground(bg(navy,0xff0b243a,0));scroll.setOnApplyWindowInsetsListener((v,in)->{
 if(Build.VERSION.SDK_INT>=30){android.graphics.Insets x=in.getInsets(WindowInsets.Type.systemBars()|WindowInsets.Type.displayCutout());android.graphics.Insets keyboard=in.getInsets(WindowInsets.Type.ime());v.setPadding(x.left,x.top,x.right,Math.max(x.bottom,keyboard.bottom));}else v.setPadding(in.getSystemWindowInsetLeft(),in.getSystemWindowInsetTop(),in.getSystemWindowInsetRight(),in.getSystemWindowInsetBottom());return in;});setContentView(scroll);scroll.requestApplyInsets();''')
])

patch(j/'MainActivity.java',[
 ('button(body,"☎  بدء المكالمة التدريبية","liveStart",brand,white);','button(body,"☎  بدء المكالمة التدريبية","call222Start",brand,white);'),
 ('        if(cmd.equals("liveStart")||cmd.equals("interruptSpeech")||cmd.equals("echoMic")){saveDraft();requestMic(screen);return true;}','''        if(cmd.equals("call222Start")){
            new android.app.AlertDialog.Builder(this).setTitle("قبل المكالمة")
            .setMessage("الرد بصوت مولّد من جهازك، وليس تسجيلًا بشريًا. يعتمد فهم كلامك على خدمة الإملاء في الهاتف وقد تستخدم الإنترنت. يحفظ التطبيق آخر نصوص الحوار على جهازك، ويمكنك مسحها. لا تذكر بيانات خاصة. عند غياب نموذج توليدي يستخدم التطبيق تدريبًا محدد الأسئلة.")
            .setNegativeButton("إلغاء",null)
            .setPositiveButton("موافق، ابدأ",(dlg,which)->{
                saveDraft();rounds=0;notice="";
                if(checkSelfPermission(android.Manifest.permission.RECORD_AUDIO)!=android.content.pm.PackageManager.PERMISSION_GRANTED){requestMic("free");return;}
                if(!android.speech.SpeechRecognizer.isRecognitionAvailable(this)){voiceError("خدمة التعرّف على الكلام غير متاحة. يمكنك الكتابة بدلًا من ذلك.");return;}
                try{liveTalk=true;paint();speakText("Hallo! Schön, dass du da bist. Wie geht es dir heute?",true);}catch(Exception e){stopSession();error(e);}
            }).show();return true;
        }
        if(cmd.equals("liveStart")||cmd.equals("interruptSpeech")||cmd.equals("echoMic")){saveDraft();requestMic(screen);return true;}'''),
 ('        if(has("spokenHint"))line(c,get("clue"),15,peach,false,false);','''        if(has("spokenHint")){
            line(c,"تصحيح مقترح",14,peach,true,false);
            line(c,get("spokenHint"),19,white,true,true);
            line(c,get("clue"),15,peach,false,false);
        }'''),
 ('        line(body,"لإيقاف الجلسة قل Stopp. تتوقف بعد ١٢ ردًا أو عند مغادرة الشاشة.",15,dim,false,false);','''        line(body,"تبادل أدوار صوتية، وليس اتصالًا هاتفيًا حقيقيًا. قل Stopp أو اضغط إنهاء. تتوقف الجلسة بعد ١٢ ردًا أو عند مغادرة الشاشة.",14,dim,false,false);''')
])
patch(j/'PremiumMedia.java',[
 ('        line(features,"المكالمة التدريبية على الجهاز • البودكاست الطويل يحتاج تنزيلًا",11,muted(),false,false,4);','''        line(features,"المكالمة التدريبية على الجهاز • البودكاست الطويل يحتاج تنزيلًا",11,muted(),false,false,4);
        TextView help=control("كيف أبدأ؟",()->new android.app.AlertDialog.Builder(a).setTitle("دليلك للتدريب الصوتي")
            .setMessage("١. استمع: اختر تسجيلًا بشريًا قصيرًا أو كتابًا متاحًا دون إنترنت.\\n\\n٢. شادونق: استخدم سماعات، اختر السرعة المناسبة، ثم سجّل وقارن صوتك.\\n\\n٣. إملاء: أخفِ النص واكتب ما تسمع.\\n\\n٤. مكالمة: اسمح بالميكروفون وتحدث بالألمانية. إذا لم يدعم هاتفك التوليد المحلي ستستخدم أسئلة محددة. قد تتصل خدمة الإملاء بالإنترنت.\\n\\n٥. الدفتر الصوتي: تسجيلاتك الشخصية تبقى على جهازك. احفظها قبل حذف التطبيق.").setPositiveButton("فهمت",null).show(),false);
        a.add(features,help,5);''')
])
patch(j/'Academy.java',[('actions/workflows/build-v221.yml','actions/workflows/build-v222.yml')])
patch(root/'Android/app/src/main/AndroidManifest.xml',[('        <activity android:name=".LongAudioActivity"','        <activity android:name=".AudiobookActivity" android:exported="false"/>\n        <activity android:name=".LongAudioActivity"')])
patch(root/'Android/app/build.gradle',[('versionCode 33','versionCode 34'),('versionName "22.1"','versionName "22.2"')])
# All four recordings have explicit CC0 tags and pinned original SHA-1 from their Wikimedia file pages.
books=json.loads((here/'books.json').read_text());target=d/'audiobooks222';target.mkdir()
assert len(books)==4 and len({x['id'] for x in books})==4
manifest=d/'legal/audio-manifest.csv'
with manifest.open(encoding='utf-8',newline='') as f:old=list(csv.DictReader(f));fields=list(old[0])
assert len(old)==99
new=[]
for row in books:
 name=row['file'].replace(' ','_');h=hashlib.md5(name.encode('utf-8')).hexdigest()
 url='https://upload.wikimedia.org/wikipedia/commons/'+h[0]+'/'+h[:2]+'/'+urllib.parse.quote(name)
 row['download']=url
 if not row['bundle']:continue
 f=target/(row['id']+'.ogg')
 # Bound file size and reject any redirect to an unapproved host. No changed content can enter APK.
 for attempt in range(3):
  try:
   req=urllib.request.Request(url,headers={'User-Agent':'KhutwaAudio/22.2 (German learning; repository github.com/emadhaz93/Khutwa)'})
   with urllib.request.urlopen(req,timeout=45) as r:
    assert urllib.parse.urlparse(r.geturl()).hostname=='upload.wikimedia.org'
    payload=r.read(row['bytes']+1)
   assert len(payload)==row['bytes'] and hashlib.sha1(payload).hexdigest()==row['sha1'] and payload[:4]==b'OggS'
   f.write_bytes(payload)
   break
  except Exception as e:
   print('Download attempt failed:',row['id'],str(e)[:160])
   if isinstance(e,urllib.error.HTTPError) and e.code==429:raise
   if attempt==2:raise
   time.sleep(5)
 row['sha256']=hashlib.sha256(f.read_bytes()).hexdigest()
 new.append(dict(path=f.relative_to(d).as_posix(),sha256=row['sha256'],license='CC0-1.0',creator=row['author']+' / '+row['reader'],license_source=row['source'],origin_from_project='LibriVox via Wikimedia Commons; original unchanged Ogg recording'))
 assert len(f.read_bytes())==row['bytes']
(target/'catalog.json').write_text(json.dumps(books,ensure_ascii=False,indent=2),encoding='utf-8')
with manifest.open('a',encoding='utf-8',newline='') as f:
 writer=csv.DictWriter(f,fieldnames=fields);writer.writerows(new)
with manifest.open(encoding='utf-8',newline='') as f:assert list(csv.DictReader(f))==old+new
assert len(new)==2
patch(root/'Tests/audio_licenses.py',[('assert len(entries)==len(rows)==99','assert len(entries)==len(rows)==101')])
patch(root/'Tests/check.py',[('assert not list(D.rglob("*.wav")) and not list(D.rglob("*.ogg"))','assert not list(D.rglob("*.wav")) and {p.relative_to(D).as_posix() for p in D.rglob("*.ogg")}=={"audiobooks222/rotkaeppchen.ogg","audiobooks222/haewelmann.ogg"}'),('99 human MP3 files and 25 device speech references; no bundled original WAV/OGG sources.','99 human MP3 files, two verified CC0 OGG audiobooks and 25 device speech references; no unlisted WAV/OGG sources.')])
allowed={'Android/app/src/main/java/app/khutwa/deutsch/lernen/'+n for n in ['MainActivity.java','PremiumMedia.java','SpeakActivity.java','PhoneActivity.java','LongAudioActivity.java','Academy.java']}|{'Android/app/src/main/AndroidManifest.xml','Android/app/build.gradle','Shared/data/legal/audio-manifest.csv','Tests/audio_licenses.py','Tests/check.py'}
for path,h in before.items():
 f=root/path;assert f.is_file(),path
 if path not in allowed:assert hashlib.sha256(f.read_bytes()).hexdigest()==h,path
print('PASS: original content preserved, two original CC0 audiobooks bundled with pinned integrity, two available in-app, local call route and separate developer setup.')
