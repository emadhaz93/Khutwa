from pathlib import Path
import sys,hashlib,shutil,json
root=Path(sys.argv[1]).resolve();here=Path(__file__).resolve().parent
j=root/'Android/app/src/main/java/app/khutwa/deutsch/lernen'
before={p.relative_to(root).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in root.rglob('*') if p.is_file()}
def patch(path,pairs):
 s=path.read_text()
 for a,b in pairs:
  assert s.count(a)==1,(path.name,a,s.count(a))
  s=s.replace(a,b,1)
 path.write_text(s,encoding='utf-8')
for name in ['LongAudioActivity.java','PhoneActivity.java']:shutil.copyfile(here/name,j/name)
patch(j/'MainActivity.java',[
 ('        if(cmd.equals("speak22:open")){silence();startActivity(new Intent(this,SpeakActivity.class));return;}','''        if(cmd.startsWith("speak22:")){
            silence();String entry=cmd.substring(8);
            if(entry.equals("long")||entry.equals("books"))startActivity(new Intent(this,LongAudioActivity.class).putExtra("mode",entry));
            else if(entry.equals("phone"))startActivity(new Intent(this,PhoneActivity.class));
            else startActivity(new Intent(this,SpeakActivity.class).putExtra("entry",entry));
            return;
        }''')
])
patch(j/'PremiumMedia.java',[
 ('        a.button(a.body,"Speak & Live · بودكاست وشادونق","speak22:open",a.brand,a.white);line(a.body,tracks.size()+" تسجيلًا بشريًا · دون اتصال",12,muted(),false,false,2);','''        LinearLayout features=panel(a.body,0xffe0edf4,7);
        line(features,"استمع وتحدث",17,fg(),true,false,0);
        for(String[][] group:new String[][][]{{{"Podcast · بودكاست طويل","headphones","speak22:long"},{"AI Phone · مكالمة حرة","mic","speak22:phone"}},{{"Shadowing · شادونق","refresh","speak22:shadow"},{"كتب مسموعة","book","speak22:books"}},{{"دفتر صوتي","notebook","speak22:notebook"},{"الإملاء وأدوات الصوت","grid","speak22:open"}}}){
            LinearLayout row=a.stack(0);
            for(String[] item:group){TextView v=control(item[0],()->route(item[2]),false);a.symbol(v,item[1],fg(),true);v.setMinHeight(a.dp(70));a.share(row,v);}
            a.add(features,row,5);
        }
        line(features,"المكالمة تحتاج خادمًا خاصًا • البودكاست الطويل يحتاج تنزيلًا",11,muted(),false,false,4);
        line(a.body,tracks.size()+" تسجيلًا بشريًا · دون اتصال",12,muted(),false,false,6);''')
])
patch(j/'SpeakActivity.java',[
 ('int position,episode; float speed=1f; String mode="home"; String recordingClip="";','int position,episode,shadowMode=1,repeatLeft=0; float speed=1f; String mode="home"; String recordingClip="";'),
 ('recording=new File(getCacheDir(),"speak22-private.m4a");recording.delete();home();','''recording=new File(getCacheDir(),"speak221-"+UUID.randomUUID()+".m4a");String entry=getIntent().getStringExtra("entry");
        if("shadow".equals(entry))shadowOptions();else if("podcast".equals(entry))catalog("podcast");else if("notebook".equals(entry))notebook();else home();'''),
 ('button(p,"Podcast · حلقات بشرية قصيرة",()->catalog("podcast"),true);','button(p,"Podcast · حلقات طويلة",()->{stopAll();startActivity(new android.content.Intent(this,LongAudioActivity.class));},true);\n        button(p,"البودكاست القصير السابق",()->catalog("podcast"),false);'),
 ('button(p,"Shadowing · استمع وسجّل بالتزامن",()->catalog("shadow"),false);','button(p,"Shadowing Pro · خمسة أوضاع",()->shadowOptions(),false);\n        button(p,"الدفتر الصوتي",()->notebook(),false);'),
 ('button(p,"Khutwa Live · خدمة مستقبلية",()->live(),false);','button(p,"AI Phone · اتصال بخادم خاص",()->live(),false);'),
 ('    void catalog(String type){','''    void shadowOptions(){stopAll();mode="shadowOptions";page("Shadowing Studio Pro");
        String[][] options={{"البطيء","0.75× · الترديد مع المرجع"},{"المتزامن","1× · استمع وسجّل معًا"},{"التكرار","كرر المرجع 3 مرات قبل التسجيل"},{"دون نص","أخفِ النص وقلّد بالسماع فقط"},{"مع الحلقة","مقاطع الحلقة القصيرة المطابقة للنص"}};
        for(int i=0;i<options.length;i++){final int n=i;LinearLayout p=box(0xffffffff,0xffe1edf4);line(p,options[i][0],18,navy,true,false);line(p,options[i][1],12,navy,false,false);button(p,"ابدأ "+options[i][0],()->{shadowMode=n;catalog("shadow");},true);}
    }
    File notebookDir(){File d=new File(getFilesDir(),"shadow-notebook");d.mkdirs();return d;}
    void saveNote(){
        finishRecording();stopPlayer();if(!recorded||!recording.exists()){state.setText("سجّل الجملة أولًا");return;}
        File d=notebookDir();File[] existing=d.listFiles((dir,name)->name.endsWith(".m4a"));
        if(existing!=null&&existing.length>=20){state.setText("الدفتر ممتلئ: احذف تسجيلًا قبل الحفظ");return;}
        File f=new File(d,System.currentTimeMillis()+".m4a");
        try{java.nio.file.Files.copy(recording.toPath(),f.toPath());getSharedPreferences("voice-notes",0).edit().putString(f.getName(),clips.containsKey(recordingClip)?clips.get(recordingClip)[1]:"تدريب صوتي").apply();state.setText("حُفظ التسجيل في الدفتر الصوتي على جهازك.");}catch(Exception e){f.delete();state.setText("تعذر حفظ التسجيل");}
    }
    void notebook(){stopAll();mode="notebook";page("الدفتر الصوتي");seek=null;clock=null;state=line(body,"تسجيلات الشادونق المحفوظة محليًا، بحد أقصى 20 تسجيلًا. لا تُرسل ولا تدخل في النسخ الاحتياطي الحالي.",14,navy,false,false);
        File[] notes=notebookDir().listFiles((dir,name)->name.matches("[0-9]+\\\\.m4a"));if(notes==null||notes.length==0){line(body,"لا توجد تسجيلات محفوظة بعد.",16,navy,true,false);}
        else {Arrays.sort(notes,Comparator.comparingLong(File::lastModified).reversed());for(File f:notes){LinearLayout p=box(0xffffffff,0xffe2eaf5);line(p,getSharedPreferences("voice-notes",0).getString(f.getName(),"تدريب صوتي"),17,navy,true,true);button(p,"تشغيل التسجيل",()->{stopPlayer();try{MediaPlayer m=new MediaPlayer();player=m;m.setDataSource(f.getAbsolutePath());m.setOnPreparedListener(x->{if(x==player){x.start();state.setText("جارٍ تشغيل التسجيل");}});m.setOnCompletionListener(x->{if(x==player){stopPlayer();state.setText("انتهى التسجيل");}});m.setOnErrorListener((x,y,z)->{stopPlayer();state.setText("تعذر التشغيل");return true;});m.prepareAsync();}catch(Exception e){stopPlayer();state.setText("تعذر التشغيل");}},true);
            button(p,"حذف هذا التسجيل",()->new AlertDialog.Builder(this).setMessage("حذف التسجيل من جهازك؟").setPositiveButton("حذف",(v,w)->{stopPlayer();f.delete();getSharedPreferences("voice-notes",0).edit().remove(f.getName()).apply();notebook();}).setNegativeButton("إلغاء",null).show(),false);}}
        button(body,"إيقاف الصوت",()->stopPlayer(),false);button(body,"تدريب جديد",()->shadowOptions(),true);
    }
    void catalog(String type){'''),
 ('position=0;reveal=!type.equals("dictation");continuous=','position=0;speed=type.equals("shadow")&&shadowMode==0?.75f:1f;repeatLeft=type.equals("shadow")&&shadowMode==2?2:0;reveal=!type.equals("dictation")&&!(type.equals("shadow")&&shadowMode==3);continuous='),
 ('button(p,"تشغيل / إيقاف مؤقت",()->toggle(),true);','button(p,"تشغيل / إيقاف مؤقت",()->{if(player==null&&mode.equals("shadow")&&shadowMode==2)repeatLeft=2;toggle();},true);'),
 ('button(train,"استمع إلى تسجيلك",()->own(),false);','button(train,"استمع إلى تسجيلك",()->own(),false);button(train,"حفظ في الدفتر الصوتي",()->saveNote(),true);'),
 ('if(continuous&&position+1<sequence.size()){position++;refresh();startClip(false);}else state.setText("انتهى المقطع");','if(mode.equals("shadow")&&shadowMode==2&&repeatLeft>0){repeatLeft--;startClip(false);}else if(continuous&&position+1<sequence.size()){position++;refresh();startClip(false);}else state.setText("انتهى المقطع");'),
 ('line(body,"المحادثة الحرة غير متاحة بعد. تحتاج خدمة آمنة وموافقة قبل إرسال الصوت. لا يُرسل صوتك إلى أي خادم من هذه الشاشة.",16,navy,false,false);','line(body,"مكالمة الذكاء الاصطناعي متاحة للتجربة عند إعداد خادم خاص. تتطلب موافقة على إرسال الصوت. لا يعمل الاتصال دون الخادم.",16,navy,false,false);button(body,"إعداد AI Phone",()->startActivity(new android.content.Intent(this,PhoneActivity.class)),true);')
])
patch(j/'Academy.java',[('actions/workflows/build-v220.yml','actions/workflows/build-v221.yml')])
patch(root/'Android/app/src/main/AndroidManifest.xml',[('    <uses-permission android:name="android.permission.RECORD_AUDIO"/>','    <uses-permission android:name="android.permission.RECORD_AUDIO"/>\n    <uses-permission android:name="android.permission.INTERNET"/>'),('        <activity android:name=".SpeakActivity"','        <activity android:name=".LongAudioActivity" android:exported="false"/>\n        <activity android:name=".PhoneActivity" android:exported="false" android:windowSoftInputMode="adjustResize"/>\n        <activity android:name=".SpeakActivity"')])
patch(root/'Android/app/build.gradle',[('versionCode 32','versionCode 33'),('versionName "22.0"','versionName "22.1"')])
d=root/'Shared/data/speak221';d.mkdir()
units=[1,3,5,8,12,18,24]
from urllib.parse import quote
source='https://fsi-languages.yojik.eu/languages/oldfsi/languages/german-basic-course.html'
rows=[]
for u in units:
 v=1 if u<=12 else 2
 url='https://fsi-languages.yojik.eu/languages/oldfsi/languages/German/Basic/'+quote(f'Volume {v}')+'/'+quote(f'FSI - German Basic Course - Volume {v} - Unit {u:02} {u}.1.mp3')
 rows.append({'unit':u,'url':url,'source':source,'license':'Public domain (US government FSI material, as stated by source)','delivery':'explicit download from source; no bundled audio; duration verified at runtime'})
(d/'long-sources.json').write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
shutil.copytree(here/'server',root/'LivePhoneServer')
allowed={'Android/app/src/main/java/app/khutwa/deutsch/lernen/'+n for n in ['MainActivity.java','PremiumMedia.java','SpeakActivity.java','Academy.java']}|{'Android/app/src/main/AndroidManifest.xml','Android/app/build.gradle'}
for path,h in before.items():
 f=root/path;assert f.is_file(),path
 if path not in allowed:assert hashlib.sha256(f.read_bytes()).hexdigest()==h,path
print('PASS: old content preserved byte-for-byte; direct audio hub, five shadow modes, local notebook, seven long FSI source entries, private call client/server.')
