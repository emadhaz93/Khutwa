from pathlib import Path
import hashlib,csv,shutil,sys
root=Path(sys.argv[1]).resolve();here=Path(__file__).resolve().parent
java=root/'Android/app/src/main/java/app/khutwa/deutsch/lernen';data=root/'Shared/data'
before={p.relative_to(root).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in root.rglob('*') if p.is_file()}
def patch(p,changes):
 s=p.read_text()
 for a,b in changes:
  assert s.count(a)==1,(p.name,a,s.count(a))
  s=s.replace(a,b,1)
 p.write_text(s,encoding='utf-8')
shutil.copyfile(here/'SpeakActivity.java',java/'SpeakActivity.java')
patch(java/'SpeakActivity.java',[
 ('position=Math.max(0,Math.min(sequence.size()-1,position+by));refresh();','position=Math.max(0,Math.min(sequence.size()-1,position+by));if(mode.equals("dictation"))practice();else refresh();'),
 ('p.start();if(!own&&speed!=1f)','p.start();android.util.Log.i("KhutwaSpeak","reference playback started");if(!own&&speed!=1f)'),
 ('button(p,"التالي",()->move(1),false);button(p,"السابق",()->move(-1),false);','LinearLayout nav=new LinearLayout(this);nav.setOrientation(0);p.addView(nav);TextView prev=button(nav,"السابق",()->move(-1),false),next=button(nav,"التالي",()->move(1),false);prev.setLayoutParams(new LinearLayout.LayoutParams(0,dp(48),1));next.setLayoutParams(new LinearLayout.LayoutParams(0,dp(48),1));')
])
patch(java/'MainActivity.java',[
 ('        if(cmd.equals("master:open")){','        if(cmd.equals("speak22:open")){silence();startActivity(new Intent(this,SpeakActivity.class));return;}\n        if(cmd.equals("master:open")){')
])
patch(java/'PremiumMedia.java',[
 ('        initAudio();','        initAudio();'),
 ('line(a.body,"استوديو الاستماع",23,fg(),true,false,0);','line(a.body,"استوديو الاستماع",23,fg(),true,false,0);\n        a.button(a.body,"Speak & Live · بودكاست وشادونق","speak22:open",a.brand,a.white);'),
 ('m.setPlaybackParams(m.getPlaybackParams().setSpeed(speed));m.start();','m.start();if(speed!=1f)m.setPlaybackParams(m.getPlaybackParams().setSpeed(speed));android.util.Log.i("KhutwaMedia","playback started");')
])
patch(java/'AcademyHome.java',[
 ('    void tools()throws IOException{','    void tools()throws IOException{'),
 ('        a.add(a.body,action("محادثات وأدوات إضافية","immersion:open",false),8);','        a.add(a.body,action("Speak & Live · مركز التدريب الصوتي","speak22:open",true),8);\n        a.add(a.body,action("محادثات وأدوات إضافية","immersion:open",false),8);')
])
patch(java/'Academy.java',[('actions/workflows/build-v211.yml','actions/workflows/build-v220.yml')])
patch(root/'Android/app/src/main/AndroidManifest.xml',[('        <activity android:name=".GlobalActivity"','        <activity android:name=".SpeakActivity" android:exported="false" android:windowSoftInputMode="adjustResize"/>\n        <activity android:name=".GlobalActivity"')])
patch(root/'Android/app/build.gradle',[('versionCode 31','versionCode 32'),('versionName "21.1"','versionName "22.0"')])
with (data/'legal/audio-manifest.csv').open(encoding='utf-8') as f:manifest={r['path']:r for r in csv.DictReader(f)}
tracks={r[0]:r for r in (l.split('\t') for l in (data/'intelligent-audio.tsv').read_text().splitlines()) if len(r)>=3}
paths=[f'sound/fsi-{n:02d}-{i:02d}.mp3' for n,count in enumerate([5,2,7,5,4,4],1) for i in range(1,count+1)]
assert len(paths)==27
for p in paths:
 assert p in tracks and p in manifest and tracks[p][1] and tracks[p][2]
 assert hashlib.sha256((data/p).read_bytes()).hexdigest()==manifest[p]['sha256']
 assert manifest[p]['license'].startswith('Public domain')
out=data/'speak22';out.mkdir()
import json
(out/'audio-sources.json').write_text(json.dumps([dict(manifest[p],german=tracks[p][1],arabic=tracks[p][2]) for p in paths],ensure_ascii=False,indent=2),encoding='utf-8')
p=root/'README.md';p.write_text('# خطوة 22.0 — Speak & Live\\nست مجموعات حوار FSI من 27 تسجيلًا سابقًا، استماع متسلسل، شادونق وتسجيل محلي، مقارنة ذاتية، إملاء، مشاهد صوتية، وضع مشي أثناء فتح الشاشة، ومحاكاة مكالمة محددة. المحادثة الحية غير مفعلة. لا صوت اصطناعي جديد.\\n\\n'.replace('\\n','\n')+p.read_text(),encoding='utf-8')
allowed={'Android/app/src/main/java/app/khutwa/deutsch/lernen/'+n for n in ['MainActivity.java','PremiumMedia.java','AcademyHome.java','Academy.java']}|{'Android/app/src/main/AndroidManifest.xml','Android/app/build.gradle','README.md'}
for path,h in before.items():
 f=root/path;assert f.is_file(),path
 if path not in allowed:assert hashlib.sha256(f.read_bytes()).hexdigest()==h,path
print('PASS: all previous educational assets retained; 27 existing human audio clips verified; six sequences.')
