from pathlib import Path
import json,hashlib,shutil,sys,csv
root=Path(sys.argv[1]).resolve();here=Path(__file__).resolve().parent
before={p.relative_to(root).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in root.rglob('*') if p.is_file()}
java=root/'Android/app/src/main/java/app/khutwa/deutsch/lernen'
p=java/'MainActivity.java';s=p.read_text()
def change(a,b):
 global s
 assert s.count(a)==1,(a,s.count(a))
 s=s.replace(a,b,1)
change('        if(academy.result(request,result,data)||v7.activityResult(request,result,data))return;','''        if(request==190){
            if(result==RESULT_OK&&data!=null){
                String route=data.getStringExtra("route");
                if(route!=null&&(java.util.Arrays.asList("free","transfer","review","weekly","academy-radio","options","academy-resources","academy-item-story-19","academy-item-story-20","academy-item-story-21").contains(route)))try{open(route);}catch(Exception e){error(e);}
            }
            return;
        }
        if(academy.result(request,result,data)||v7.activityResult(request,result,data))return;''')
change('        if(cmd.equals("back")){onBackPressed();return;}','''        if(cmd.equals("global:open")){
            silence();
            academy.init();
            int complete=0;
            for(int i=0;i<academy.texts.length();i++)if(academy.done(academy.texts.getJSONObject(i)))complete++;
            Intent global=new Intent(this,GlobalActivity.class);
            global.putExtra("level",level).putExtra("basic",score("done/")).putExtra("academy",complete).putExtra("academyTotal",academy.texts.length()).putExtra("xp",number("xp"));
            startActivityForResult(global,190);return;
        }
        if(cmd.equals("back")){onBackPressed();return;}''')
p.write_text(s)
p=java/'NativeShell.java';s=p.read_text()
change('module(quick,"المدرّس الذكي","bot","go:v7-coach",false);','module(quick,"خطوة العالمية","grid","global:open",false);')
change('        a.title("كل الأدوات");','''        a.title("كل الأدوات");
        a.design.wide("خطوة العالمية","لغات متعددة وجواز المهارات والمراجعة","grid","global:open",false);
        a.design.wide("المدرّس الذكي","تدرّب وصحّح","bot","go:v7-coach",true);''')
# Avoid clipped bottom actions on large-font devices, while keeping compact home where it fits.
change('return c.screenHeightDp>=610 && c.screenWidthDp>=320 && c.fontScale<=1.15f;','return c.screenHeightDp>=700 && c.screenWidthDp>=350 && c.fontScale<=1.05f;')
p.write_text(s)
p=java/'Academy.java';s=p.read_text()
s=s.replace('actions/workflows/build-v84.yml','actions/workflows/build-v90.yml')
# The serial story gets next-chapter links in addition to the existing catalog.
change('        a.heading("تطبيق كتابي");','''        if(id.equals("story-19"))btn(a.body,"الفصل الثاني","go:academy-item-story-20");
        if(id.equals("story-20"))btn(a.body,"الفصل الثالث","go:academy-item-story-21");
        if(id.equals("story-21"))btn(a.body,"الفصل الأول","go:academy-item-story-19");
        a.heading("تطبيق كتابي");''')
p.write_text(s)
for name in ['GlobalActivity.kt','ReviewSchedule.kt']:shutil.copyfile(here/name,java/name)
tests=root/'Android/app/src/test/java/app/khutwa/deutsch/lernen';tests.mkdir(parents=True,exist_ok=True);shutil.copyfile(here/'ReviewScheduleTest.kt',tests/'ReviewScheduleTest.kt')
p=root/'Android/build.gradle';s=p.read_text()
change("    id 'com.android.application' version '8.13.2' apply false","    id 'com.android.application' version '8.13.2' apply false\n    id 'org.jetbrains.kotlin.android' version '2.2.21' apply false\n    id 'org.jetbrains.kotlin.plugin.compose' version '2.2.21' apply false")
p.write_text(s)
p=root/'Android/app/build.gradle';s=p.read_text()
change("plugins { id 'com.android.application' }","plugins {\n    id 'com.android.application'\n    id 'org.jetbrains.kotlin.android'\n    id 'org.jetbrains.kotlin.plugin.compose'\n}")
change('versionCode 17','versionCode 18');change('versionName "8.4"','versionName "9.0"')
change('dependencies {','''dependencies {
    implementation "androidx.activity:activity-compose:1.10.1"
    implementation "androidx.compose.material3:material3:1.3.2"
    testImplementation "junit:junit:4.13.2"''')
s+='\nandroid { buildFeatures { compose true } }\nkotlin { jvmToolchain(17) }\n'
p.write_text(s)
p=root/'Android/app/src/main/AndroidManifest.xml';s=p.read_text()
change('        <activity android:name=".MainActivity"','        <activity android:name=".GlobalActivity" android:exported="false"/>\n        <activity android:name=".MainActivity"')
# Explicitly restrict cleartext network transport without adding a server or permissions.
change('android:allowBackup="false"','android:allowBackup="false" android:usesCleartextTraffic="false"')
p.write_text(s)
data=root/'Shared/data'
p=data/'academy/texts.json';old=json.loads(p.read_text());extra=json.loads((here/'content.json').read_text());all_items=old+extra
assert len(old)==48 and len(extra)==9 and len({x['id'] for x in all_items})==57
assert sum(len(x['questions']) for x in all_items)==165
assert [x['level'] for x in extra if x['kind']=='lesson']==['A1','A2','B1','B2','C1','C2']
for x in extra:
 assert len(x['words'])==4 and len(x['questions'])==3
 assert all(len(y)==2 and all(y) for y in x['pairs'])
 if x['kind']=='lesson':assert len(x['explain'])>=100 and len(x['pairs'])==3
 else:assert len(x['pairs'][0][0].split())>=100
 for q in x['questions']:assert len(set(q['options']))==3 and 0<=q['answer']<3 and q['why']
p.write_text(json.dumps(all_items,ensure_ascii=False,indent=2),encoding='utf-8')
assert json.loads(p.read_text())[:48]==old
globaldata=data/'global';globaldata.mkdir()
phrases=json.loads((here/'phrases.json').read_text())
assert len(phrases)==24 and len({p[0] for p in phrases})==24 and all(len(p)==6 and all(p) for p in phrases)
shutil.copyfile(here/'phrases.json',globaldata/'phrases.json')
# Verify the listening screen references only human audio in the existing rights manifest.
with (data/'legal/audio-manifest.csv').open(encoding='utf-8') as f: manifest={r['path']:r for r in csv.DictReader(f)}
count=0
verified=[]
for line in (data/'echo.tsv').read_text().splitlines():
 row=line.split('\t')
 if len(row)>=7 and row[3].startswith('sound/') and row[3].endswith('.mp3'):
  if row[3] not in manifest:continue
  assert (data/row[3]).is_file()
  assert hashlib.sha256((data/row[3]).read_bytes()).hexdigest()==manifest[row[3]]['sha256']
  count+=1;verified.append(line)
assert count==27
(globaldata/'listening.tsv').write_text('\n'.join(verified)+'\n',encoding='utf-8')
print('PASS:',count,'human listening clips verified against source rights manifest')
readme=root/'README.md';readme.write_text('''# خطوة 9.0 — الدفعة العالمية الأولى
مركز Compose وMaterial 3 داخل التطبيق الأصلي؛ 24 عبارة مترجمة بالعربية والإنجليزية والفرنسية والتركية والأوكرانية، مع جدول مراجعة محلي، وجواز إنجاز، وورقة واجب قابلة للمشاركة، ومقارنة مفردات إقليمية مكتوبة، واستماع بشري من المكتبة السابقة. ستة دروس وثلاثة فصول أصلية (27 سؤالًا). لا تغيير في بقية المحتوى. ليست ترجمة للواجهة كاملة. المجتمع والمكالمات السحابية وحسابات المعاهد وخادم المحتوى غير منفذة. لا اعتماد CEFR أو مراجعة لغوية بشرية مستقلة. APK للتجربة وليس إصدار متجر.
 
'''+readme.read_text(),encoding='utf-8')
allowed={'Android/app/src/main/java/app/khutwa/deutsch/lernen/'+x for x in ['MainActivity.java','NativeShell.java','Academy.java']}|{'Android/build.gradle','Android/app/build.gradle','Android/app/src/main/AndroidManifest.xml','Shared/data/academy/texts.json','README.md'}
for rel,h in before.items():
 p=root/rel;assert p.is_file(),rel
 if rel not in allowed:assert hashlib.sha256(p.read_bytes()).hexdigest()==h,rel
print('PASS: all 8.4 files retained; 57 Academy units, 165 Academy questions, 24 multilingual cards.')
