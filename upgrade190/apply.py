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
 ('    final NativeShell nativeShell=new NativeShell(this);','    final NativeShell nativeShell=new NativeShell(this);\n    final AcademyHome academyHome=new AcademyHome(this);'),
 ('        else if(screen.equals("home"))nativeShell.home();','        else if(screen.equals("home"))academyHome.home();\n        else if(screen.equals("classic-home"))nativeShell.home();'),
 ('        if(request==195){','''        if(request==196){
            if(result==RESULT_OK&&data!=null){
                String route=data.getStringExtra("teachingRoute");
                try{
                    if(route==null)return;
                    boolean allowed=java.util.Arrays.asList("master:open","school:open","immersion:open","immersion:search","go:levels","go:library","go:academy-resources","go:v7-record","go:review","go:exams","go:jobs").contains(route);
                    if(route.matches("go:unit-(A1|A2|B1|B2|C1|C2)-[0-9]{2}"))allowed=lookup(route.substring(3))!=null;
                    if(route.matches("go:academy-item-(lesson|story|article)-[0-9]+")){academy.init();allowed=academy.find(route.substring(16))!=null;}
                    if(allowed)process(route,null);
                }catch(Exception e){error(e);}
            }else try{paint();}catch(Exception e){error(e);}
            return;
        }
        if(request==195){'''),
 ('        if(cmd.equals("master:open")){','''        if(java.util.Arrays.asList("teaching:learn","teaching:teach","teaching:library","teaching:plan").contains(cmd)){
            saveDraft();silence();Intent teaching=new Intent(this,TeachingActivity.class);
            teaching.putExtra("section",cmd.substring(9));
            startActivityForResult(teaching,196);return;
        }
        if(cmd.equals("master:open")){'''),
 ('        paper=nightMode?0xff0b1f33:0xfff8faf6;\n        ink=nightMode?0xfff1faf9:0xff0b1f33;\n        dim=nightMode?0xffa9c2cf:0xff5e7480;\n        brand=nightMode?0xff7ce8da:0xff087f78;','''        paper=nightMode?0xff171b2b:0xfff9f5ed;
        ink=nightMode?0xfff4f4ff:0xff202941;
        dim=nightMode?0xffc1c8e3:0xff59647a;
        brand=nightMode?0xffc5ceff:0xff394e9b;'''),
 ('        root.setBackground(page);','        root.setBackgroundColor(paper);'),
 ('        dock.setBackground(design.gradient(nightMode?new int[]{0xff21434f,0xff143541}:new int[]{0xfff9ffff,0xffe3f3f4},22,0x99ffffff));','        dock.setBackground(design.gradient(nightMode?new int[]{0xff252b40,0xff252b40}:new int[]{0xffffffff,0xffffffff},20,nightMode?0x33ffffff:0x22394e9b));'),
 ('        if(col==white)fill=nightMode?0xff173846:0xffd7eef0;\n        else if(col==lavender)fill=nightMode?0xff254b55:0xffe5f5f5;\n        else if(col==brand){fill=nightMode?0xff08635e:0xff08746d;edge=nightMode?0x55ffffff:0x22ffffff;}','''        if(col==white)fill=nightMode?0xff252b40:0xffffffff;
        else if(col==lavender)fill=nightMode?0xff343e5b:0xffe9edff;
        else if(col==brand){fill=nightMode?0xff4659a0:0xff394e9b;edge=nightMode?0x55ffffff:0x22ffffff;}'''),
 ('int top=col==brand?0xff0c918b:col==dark?0xff135166:col==white?(nightMode?0xff28535e:0xfff4fdfd):fill;','int top=col==brand?fill:col==dark?0xff283869:fill;')
])
patch(java/'NativeShell.java',[
 ('boolean useFixed=(a.screen.equals("home")&&compact())||a.screen.equals("academy-list");','boolean useFixed=a.screen.equals("academy-list");'),
 ('        a.title("كل الأدوات");','        a.title("كل الأدوات");\n        a.design.wide("تعلّم ودرّس","دروس مفصلة وأوراق عمل ومصادر","cap","teaching:learn",false);')
])
patch(java/'BrandHome.java',[
 ('return gradient(a.nightMode?new int[]{0xff28535e,0xff173846}:warm?new int[]{0xfffffaf2,0xffeef4f1}:new int[]{0xfffbffff,0xffe1f1f2},radius,a.nightMode?0x55ffffff:0xfffaffff);','return gradient(a.nightMode?new int[]{0xff252b40,0xff252b40}:warm?new int[]{0xffffeee0,0xffffeee0}:new int[]{0xffffffff,0xffffffff},radius,a.nightMode?0x33ffffff:0x22394e9b);')
])
patch(java/'Academy.java',[('actions/workflows/build-v180.yml','actions/workflows/build-v190.yml')])
patch(java/'LearningBackup.java',[
 ('        return keys;','''        try(InputStream in=a.getAssets().open("data/studio19/lessons.json")){
            JSONArray lessons=new JSONArray(new String(read(in),StandardCharsets.UTF_8));
            for(int i=0;i<lessons.length();i++){
                JSONObject lesson=lessons.getJSONObject(i);JSONArray qs=lesson.getJSONArray("questions");
                for(int j=0;j<qs.length();j++)keys.put("s19answer/"+lesson.getString("id")+"/"+j,Collections.singleton(String.valueOf(qs.getJSONObject(j).getInt("answer"))));
            }
            for(int day=1;day<=30;day++)keys.put("s19plan/"+day,Collections.singleton("1"));
        }
        return keys;''')
])
patch(root/'Android/app/src/main/AndroidManifest.xml',[
 ('android:label="خطوة · ألماني" android:icon="@drawable/khutwa_brand"','android:label="خطوة | Academy" android:icon="@drawable/kh19_mark"'),
 ('        <activity android:name=".MasterActivity" android:exported="false" android:windowSoftInputMode="adjustResize"/>','        <activity android:name=".MasterActivity" android:exported="false" android:windowSoftInputMode="adjustResize"/>\n        <activity android:name=".TeachingActivity" android:exported="false" android:windowSoftInputMode="adjustResize"/>')
])
patch(root/'Android/app/build.gradle',[('versionCode 25','versionCode 26'),('versionName "18.0"','versionName "19.0"')])
(root/'Android/app/src/main/res/drawable/kh19_mark.xml').write_text('''<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="108dp" android:height="108dp" android:viewportWidth="108" android:viewportHeight="108">
<path android:fillColor="#283869" android:pathData="M25,4 H83 Q104,4 104,25 V83 Q104,104 83,104 H25 Q4,104 4,83 V25 Q4,4 25,4 Z"/>
<path android:fillColor="#F9F5ED" android:pathData="M20,36 Q37,28 51,40 V82 Q36,71 20,76 Z M88,36 Q71,28 57,40 V82 Q72,71 88,76 Z"/>
<path android:fillColor="#FFC5A0" android:pathData="M54,17 L60,28 L72,30 L63,39 L65,51 L54,45 L43,51 L45,39 L36,30 L48,28 Z"/>
</vector>''',encoding='utf-8')
for n in ['TeachingActivity.kt','AcademyHome.java']:shutil.copyfile(here/n,java/n)
folder=data/'studio19';folder.mkdir()
lessons=json.loads((here/'lessons.json').read_text());resources=json.loads((here/'resources.json').read_text())
levels=['Pre-A1','A1','A2','B1','B2','C1','C2']
assert [l['level'] for l in lessons]==levels and len({l['id'] for l in lessons})==7
assert len(resources)==16 and len({r['url'] for r in resources})==16 and all(r['url'].startswith('https://') for r in resources)
with (data/'legal/audio-manifest.csv').open(encoding='utf-8') as f:manifest={r['path']:r for r in csv.DictReader(f)}
clips={r[0]:r for r in (l.split('\t') for l in (data/'intelligent-audio.tsv').read_text().splitlines())}
for l in lessons:
 assert len(l['goal'])==3 and len(l['words'])==8 and len(l['grammar'])>=2 and len(l['dialog'])>=5 and len(l['questions'])==8
 assert len(l['teacher'])==5 and len(l['rubric'])==4 and l['minutes']==45
 for k in ['intro','listen','script','listenTask','listenAnswer','speak','write','model','support','homework']:assert len(l[k])>10,(l['id'],k)
 for q in l['questions']:assert q['text'] and q['why'] and len(set(q['options']))==3 and q['answer'] in range(3)
 for path in l['audio']:assert path in clips and path in manifest and hashlib.sha256((data/path).read_bytes()).hexdigest()==manifest[path]['sha256']
(folder/'lessons.json').write_text(json.dumps(lessons,ensure_ascii=False,indent=2),encoding='utf-8')
(folder/'resources.json').write_text(json.dumps(resources,ensure_ascii=False,indent=2),encoding='utf-8')
curr=json.loads((data/'school/curriculum.json').read_text())
base=[x for x in curr if x['level']=='A1' and x['kind']=='lesson' and x['route'].startswith('unit-')]
extended=[x for x in curr if x['level']=='A1' and x['kind']=='lesson' and x['route'].startswith('academy-item-')]
assert len(base)==18 and len(extended)>=7
plan=[dict(title='التحية والتعارف',route='studio-1',task='أكمل الوحدة التفصيلية واختر عبارة تطبقها اليوم.')]
for i,t in enumerate(base):
 plan.append(dict(title=t['title'],route='go:'+t['route'],task='اقرأ الشرح ثم نفذ التدريب واكتب جملتين من الدرس.'))
 if i in [5,11]:plan.append(dict(title='استرجاع ومراجعة',route='go:review',task='راجع الكلمات المستحقة، وحاول استرجاع ثلاث جمل دون ترجمة.'))
plan.append(dict(title='موعد في المكتبة',route='studio-2',task='أكمل الدرس التفصيلي واكتب رسالة تأكيد موعد.'))
for t in extended[:7]:plan.append(dict(title=t['title'],route='go:'+t['route'],task='اقرأ النص والمفردات، وأجب عن الأسئلة مع تفسير سبب الإجابة.'))
plan.append(dict(title='مراجعة واختبار',route='go:exams',task='اختر تدريب A1 وسجل نقاط الضعف؛ حدد جلسة إضافية للمهارات التي تحتاج إلى مراجعة.'))
assert len(plan)==30
for i,p in enumerate(plan,1):p['day']=i
(folder/'plan.json').write_text(json.dumps(plan,ensure_ascii=False,indent=2),encoding='utf-8')
# Native Compose colors on the preceding major activity hubs; retain the implementation and all old routes.
for n in ['GlobalActivity.kt','SchoolActivity.kt','MasterActivity.kt','ImmersiveActivity.kt']:
 p=java/n;s=p.read_text()
 for a,b in {'0xFF087E80':'0xFF394E9B','0xFF82DAD1':'0xFFC5CEFF','0xFFF0F7F6':'0xFFF9F5ED','0xFF0B1F33':'0xFF171B2B','0xFF173846':'0xFF252B40'}.items():s=s.replace(a,b)
 p.write_text(s,encoding='utf-8')
p=root/'README.md';p.write_text('# خطوة 19.0 | Academy — إعادة تأسيس الهوية والتدريس\nواجهة أصلية جديدة، 7 وحدات مفصلة و56 سؤالًا و56 مدخلًا معجميًا سياقيًا، دليل معلم وورقة طالب لكل وحدة، 16 مصدرًا خارجيًا، خطة 30 جلسة. تحفظ المواد السابقة ومراجعاتها. المواد الجديدة أصلية ومراجعة أولية وليست تدقيقًا لغويًا مستقلًا. لا إعادة نشر للمواد الخارجية ولا تسجيلات بشرية جديدة.\n\n'+p.read_text(),encoding='utf-8')
allowed={'Android/app/src/main/java/app/khutwa/deutsch/lernen/'+n for n in ['MainActivity.java','NativeShell.java','BrandHome.java','Academy.java','LearningBackup.java','GlobalActivity.kt','SchoolActivity.kt','MasterActivity.kt','ImmersiveActivity.kt']}|{'Android/app/build.gradle','Android/app/src/main/AndroidManifest.xml','README.md'}
for path,h in before.items():
 f=root/path;assert f.is_file(),path
 if path not in allowed:assert hashlib.sha256(f.read_bytes()).hexdigest()==h,path
print('PASS: all original 18.0 assets retained; 7 deep bilingual lessons; 56 original questions, 56 vocabulary entries, 16 external references and 30-session plan.')
