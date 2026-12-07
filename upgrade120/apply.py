from pathlib import Path
import csv,hashlib,json,shutil,sys
root=Path(sys.argv[1]).resolve();here=Path(__file__).resolve().parent
before={p.relative_to(root).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in root.rglob('*') if p.is_file()}
java=root/'Android/app/src/main/java/app/khutwa/deutsch/lernen';data=root/'Shared/data'
def patch(path,changes):
 s=path.read_text()
 for old,new in changes:
  assert s.count(old)==1,(path.name,old,s.count(old))
  s=s.replace(old,new,1)
 path.write_text(s,encoding='utf-8')
patch(java/'MainActivity.java',[
 ('        if(learningBackup.result(request,result,data))return;', '''        if(request==193){
            if(result==RESULT_OK&&data!=null){
                String route=data.getStringExtra("schoolRoute");
                try{
                    if(route==null)return;
                    boolean allowed=java.util.Arrays.asList("intelligent-plan","v7-record","exams","free","academy","native-tools","weekly","world","lex","v7-games","intelligent-audio","library","academy-books","academy-resources","transfer","options").contains(route);
                    if(route.matches("unit-(A1|A2|B1|B2|C1|C2)-[0-9]{2}"))allowed=lookup(route)!=null;
                    if(route.matches("exam-Khutwa-(A1|A2|B1|B2|C1|C2)"))allowed=true;
                    if(route.matches("academy-item-(lesson|story|article)-[0-9]+")){academy.init();academy.find(route.substring(13));allowed=true;}
                    if(allowed)open(route);
                }catch(Exception e){error(e);}
            }
            return;
        }
        if(learningBackup.result(request,result,data))return;'''),
 ('        if(cmd.equals("global:open")){','''        if(cmd.equals("school:open")){
            silence();startActivityForResult(new Intent(this,SchoolActivity.class),193);return;
        }
        if(cmd.equals("global:open")){''')
])
patch(java/'NativeShell.java',[
 ('module(r,"الأكاديمية","cap","go:academy",false);','module(r,"مدرسة خطوة","cap","school:open",false);'),
 ('        a.title("كل الأدوات");','''        a.title("كل الأدوات");
        a.design.wide("مدرسة خطوة","من الصفر إلى C2، قواعد ومدينة وفيديو","cap","school:open",false);
        a.design.wide("الأكاديمية السابقة","الدروس الموسّعة والقصص والقراءات","book","go:academy",false);''')
])
patch(java/'Academy.java',[
 ('        a.design.section("أكاديمية خطوة","مسار متدرّج من A1 إلى C2","art/F21.webp");','''        a.design.section("أكاديمية خطوة","مسار متدرّج من A1 إلى C2","art/F21.webp");
        main(a.body,"المدرسة الموحدة · Pre-A1 إلى C2","school:open");'''),
 ('actions/workflows/build-v110.yml','actions/workflows/build-v120.yml')
])
patch(java/'LearningBackup.java',[
 ('        return keys;','''        try(InputStream in=a.getAssets().open("data/school/school.json")){
            JSONObject school=new JSONObject(new String(read(in),StandardCharsets.UTF_8));
            for(String group:new String[]{"foundations","grammar","city"}){
                JSONArray items=school.getJSONArray(group);
                for(int i=0;i<items.length();i++){
                    JSONObject item=items.getJSONObject(i);JSONArray qs=item.getJSONArray("questions");
                    for(int j=0;j<qs.length();j++)keys.put("school/"+item.getString("id")+"/"+j,Collections.singleton(String.valueOf(qs.getJSONObject(j).getInt("answer"))));
                }
            }
            JSONArray cards=school.getJSONArray("dict");
            for(int i=0;i<cards.length();i++)keys.put("schoolGame/"+i,Collections.singleton(cards.getJSONArray(i).getString(1)));
        }
        return keys;''')
])
patch(java/'GlobalActivity.kt',[
 ('Text("أدوات عالمية تعمل محليًا. المنهج السابق محفوظ بالكامل.");','Text("أدوات عالمية تعمل محليًا. المنهج السابق محفوظ بالكامل.");Button({route("school")},Modifier.fillMaxWidth()){Text("مدرسة خطوة")};')
])
# Connect the Global Activity to the school via an explicit result branch.
patch(java/'MainActivity.java',[
 ('                String route=data.getStringExtra("route");','''                String route=data.getStringExtra("route");
                if("school".equals(route)){silence();startActivityForResult(new Intent(this,SchoolActivity.class),193);return;}''')
])
patch(root/'Android/app/src/main/AndroidManifest.xml',[
 ('        <activity android:name=".GlobalActivity" android:exported="false"/>','        <activity android:name=".GlobalActivity" android:exported="false"/>\n        <activity android:name=".SchoolActivity" android:exported="false"/>')
])
patch(root/'Android/app/build.gradle',[('versionCode 21','versionCode 22'),('versionName "11.0"','versionName "12.0"')])
shutil.copyfile(here/'SchoolActivity.kt',java/'SchoolActivity.kt')
school=json.loads((here/'school.json').read_text())
folder=data/'school';folder.mkdir()
all_items=[i for g in ('foundations','grammar','city') for i in school[g]]
assert len(school['foundations'])==6 and len(school['grammar'])==12 and len(school['city'])==4
assert len({i['id'] for i in all_items})==len(all_items)
assert sum(len(i['questions']) for i in all_items)==42
for i in all_items:
 for q in i['questions']:
  assert q['text'] and q['why'] and len(set(q['options']))==3 and q['answer'] in range(3)
assert len(school['dict'])==12 and len(school['sounds'])==6
assert all(len(r)==6 and all(r) for r in school['dict'])
clips={r[0]:r for r in (data/'intelligent-audio.tsv').read_text().splitlines() if False}
clips={r[0]:r for r in (line.split('\t') for line in (data/'intelligent-audio.tsv').read_text().splitlines())}
with (data/'legal/audio-manifest.csv').open(encoding='utf-8') as f:manifest={r['path']:r for r in csv.DictReader(f)}
paths={p for l in school['foundations'] for p in l['audio']}|{s[3] for s in school['sounds'] if s[3]}|{p for e in school['episodes'] for p in e['files']}
for p in paths:
 assert p in clips and p in manifest and hashlib.sha256((data/p).read_bytes()).hexdigest()==manifest[p]['sha256'],p
for s in school['sounds']:
 if s[3]:assert s[4]==clips[s[3]][1],s
for e in school['episodes']:assert e['files'] and all(clips[p][2] for p in e['files'])
for m in school['city']:assert (data/m['art']).is_file()
(folder/'school.json').write_text(json.dumps(school,ensure_ascii=False,indent=2),encoding='utf-8')
catalog=[r for r in (line.split('\t') for line in (data/'catalog.tsv').read_text().splitlines()) if r[6]=='درس']
curr=[dict(route=r[1],title=r[2],subtitle=r[3],level=r[5],kind='lesson') for r in catalog]
assert len(curr)==108
academy=json.loads((data/'academy/texts.json').read_text())
assert len(academy)==76
curr.extend(dict(route='academy-item-'+t['id'],title=t['title'],subtitle=t['subtitle'],level=t['level'],kind=t['kind'],answers=[q['answer'] for q in t['questions']]) for t in academy)
assert len({t['route'] for t in curr})==184
assert sum(t['kind']=='lesson' for t in curr)==150
(folder/'curriculum.json').write_text(json.dumps(curr,ensure_ascii=False,indent=2),encoding='utf-8')
p=root/'README.md';p.write_text('# خطوة 12.0 — المدرسة الموحدة (الدفعة الأولى)\nمسار موحد من Pre-A1 إلى C2، 6 دروس تأسيسية جديدة و12 قاعدة و4 مهمات مدينة و42 سؤالًا، 12 بطاقة بصرية ولعبة مفردات و6 بطاقات نطق و3 جلسات استماع و3 دروس فيديو من شرائح أصلية وتسجيلات بشرية مرخصة سابقًا. حساب تقدم حقيقي من سجلات الدروس الأصلية والأكاديمية والمدرسة. لا خادم أو حسابات أو مجتمع أو ذكاء اصطناعي سحابي جديد. لا تسجيلات بشرية جديدة أو اعتماد تعليمي. النسخة للاختبار.\n\n'+p.read_text(),encoding='utf-8')
allowed={'Android/app/src/main/java/app/khutwa/deutsch/lernen/'+n for n in ['MainActivity.java','NativeShell.java','Academy.java','LearningBackup.java','GlobalActivity.kt']}|{'Android/app/build.gradle','Android/app/src/main/AndroidManifest.xml','README.md'}
for path,h in before.items():
 f=root/path;assert f.is_file(),path
 if path not in allowed:assert hashlib.sha256(f.read_bytes()).hexdigest()==h,path
print('PASS: 11.0 files retained; 150 prior lessons + 6 foundations; 42 additional questions, verified references, new school backup keys.')
