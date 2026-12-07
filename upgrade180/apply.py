from pathlib import Path
import sys,hashlib,shutil,json,csv
root=Path(sys.argv[1]).resolve();here=Path(__file__).resolve().parent
java=root/'Android/app/src/main/java/app/khutwa/deutsch/lernen';data=root/'Shared/data'
before={p.relative_to(root).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in root.rglob('*') if p.is_file()}
def patch(p,changes):
 s=p.read_text()
 for a,b in changes:
  assert s.count(a)==1,(p.name,a,s.count(a))
  s=s.replace(a,b,1)
 p.write_text(s,encoding='utf-8')
patch(java/'MainActivity.java',[
 ('        if(request==194){','''        if(request==195){
            if(result==RESULT_OK&&data!=null){
                String route=data.getStringExtra("masterRoute");
                try{
                    if(route==null)return;
                    if(route.equals("school")){process("school:open",null);return;}
                    if(route.equals("immersion")){process("immersion:open",null);return;}
                    if(route.equals("search")){process("immersion:search",null);return;}
                    boolean allowed=java.util.Arrays.asList("free","exams","transfer","academy-resources").contains(route);
                    if(route.matches("unit-(A1|A2|B1|B2|C1|C2)-[0-9]{2}"))allowed=lookup(route)!=null;
                    if(route.matches("academy-item-(lesson|story|article)-[0-9]+")){academy.init();allowed=academy.find(route.substring(13))!=null;}
                    if(allowed)open(route);
                }catch(Exception e){error(e);}
            }
            return;
        }
        if(request==194){'''),
 ('                    if(route.equals("immersion")){silence();startActivityForResult(new Intent(this,ImmersiveActivity.class),194);return;}','''                    if(route.equals("master")){process("master:open",null);return;}
                    if(route.equals("immersion")){silence();startActivityForResult(new Intent(this,ImmersiveActivity.class),194);return;}'''),
 ('        if(cmd.equals("school:open")){','''        if(cmd.equals("master:open")){
            saveDraft();silence();startActivityForResult(new Intent(this,MasterActivity.class),195);return;
        }
        if(cmd.equals("school:open")){''')
])
patch(java/'NativeShell.java',[
 ('module(r,"مدرسة خطوة","cap","school:open",false);','module(r,"أكاديمية خطوة 18","cap","master:open",false);'),
 ('        a.title("كل الأدوات");','        a.title("كل الأدوات");\n        a.design.wide("أكاديمية خطوة 18","تشخيص المستوى ووحدات ومراجعة الأخطاء","cap","master:open",false);')
])
patch(java/'SchoolActivity.kt',[
 ('                                    Link("عِش الألمانية · محادثات وجمل"){route("immersion")}','                                    Link("أكاديمية خطوة 18 · التشخيص والوحدات"){route("master")}\n                                    Link("عِش الألمانية · محادثات وجمل"){route("immersion")}')
])
patch(java/'Academy.java',[('actions/workflows/build-v131.yml','actions/workflows/build-v180.yml')])
patch(java/'LearningBackup.java',[
 ('        return keys;','''        try(InputStream in=a.getAssets().open("data/master/academy.json")){
            JSONObject master=new JSONObject(new String(read(in),StandardCharsets.UTF_8));
            JSONArray units=master.getJSONArray("mastery");
            for(int i=0;i<units.length();i++){
                JSONArray qs=units.getJSONObject(i).getJSONArray("questions");
                for(int j=0;j<qs.length();j++){
                    JSONObject q=qs.getJSONObject(j);
                    keys.put("m18answer/"+q.getString("id"),Collections.singleton(String.valueOf(q.getInt("answer"))));
                }
            }
        }
        return keys;''')
])
patch(root/'Android/app/src/main/AndroidManifest.xml',[
 ('        <activity android:name=".SchoolActivity" android:exported="false"/>','        <activity android:name=".SchoolActivity" android:exported="false"/>\n        <activity android:name=".MasterActivity" android:exported="false" android:windowSoftInputMode="adjustResize"/>')
])
patch(root/'Android/app/build.gradle',[('versionCode 24','versionCode 25'),('versionName "13.1"','versionName "18.0"')])
for n in ['MasterActivity.kt','MasterProgress.java']:shutil.copyfile(here/n,java/n)
tests=root/'Android/app/src/test/java/app/khutwa/deutsch/lernen';shutil.copyfile(here/'MasterProgressTest.java',tests/'MasterProgressTest.java')
cfg=json.loads((here/'academy.json').read_text());levels=['Pre-A1','A1','A2','B1','B2','C1','C2']
ids=set()
for group,count in [('diagnostic',4),('mastery',3)]:
 assert [u['level'] for u in cfg[group]]==levels
 for u in cfg[group]:
  assert len(u['questions'])==count
  for q in u['questions']:
   assert q['id'] not in ids;ids.add(q['id'])
   assert q['text'] and q['why'] and len(set(q['options']))==3 and q['answer'] in range(3)
assert len(ids)==49 and len(cfg['tasks'])==6
folder=data/'master';folder.mkdir()
(folder/'academy.json').write_text(json.dumps(cfg,ensure_ascii=False,indent=2),encoding='utf-8')
curr=json.loads((data/'school/curriculum.json').read_text());assert len(curr)==190 and sum(x['kind']=='lesson' for x in curr)==156
school=json.loads((data/'school/school.json').read_text());assert len(school['foundations'])==6
with (data/'legal/audio-manifest.csv').open(encoding='utf-8') as f:manifest={r['path']:r for r in csv.DictReader(f)}
clips={r[0]:r for r in (l.split('\t') for l in (data/'intelligent-audio.tsv').read_text().splitlines()) if len(r)>=3}
for path in clips:
 assert path in manifest and hashlib.sha256((data/path).read_bytes()).hexdigest()==manifest[path]['sha256'],path
assert len(clips)==87
p=root/'README.md';p.write_text('# خطوة 18.0 — Master Academy / Worldwide Preview\nنسخة تجريبية تجمع 162 درسًا سابقًا في سبع وحدات، اختبارًا تشخيصيًا متدرجًا من 28 سؤالًا و21 سؤال مراجعة، ست مهام وساطة، مراجعة الأخطاء، الاستماع المتتابع إلى 87 تسجيلًا موجودًا، وملف إنجاز محلي قابل للمشاركة. لا اعتماد CEFR، ولا حسابات أو مجتمع أو مكالمات سحابية جديدة. لم يُنتج صوت أو فيديو جديد. المراجعة القانونية والتعليمية واختبار الأجهزة مطلوبة قبل النشر.\n\n'+p.read_text(),encoding='utf-8')
allowed={'Android/app/src/main/java/app/khutwa/deutsch/lernen/'+n for n in ['MainActivity.java','NativeShell.java','SchoolActivity.kt','Academy.java','LearningBackup.java']}|{'Android/app/build.gradle','Android/app/src/main/AndroidManifest.xml','README.md'}
for path,h in before.items():
 f=root/path;assert f.is_file(),path
 if path not in allowed:assert hashlib.sha256(f.read_bytes()).hexdigest()==h,path
print('PASS: all 13.1 files retained; 162 existing lessons, 49 new objective questions, 6 mediation tasks, 87 verified audio references.')
