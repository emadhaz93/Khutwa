from pathlib import Path
import json,hashlib,shutil,sys,csv
root=Path(sys.argv[1]).resolve();here=Path(__file__).resolve().parent
before={p.relative_to(root).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in root.rglob('*') if p.is_file()}
java=root/'Android/app/src/main/java/app/khutwa/deutsch/lernen';data=root/'Shared/data'
def change(old,new):
 global s
 assert s.count(old)==1,(old,s.count(old))
 s=s.replace(old,new,1)
p=java/'MainActivity.java';s=p.read_text()
change('    final LearningBackup learningBackup=new LearningBackup(this);','    final LearningBackup learningBackup=new LearningBackup(this);\n    final Intelligent intelligent=new Intelligent(this);')
change('        if(screen.equals("academy")||screen.startsWith("academy-"))academy.page();','        if(screen.equals("intelligent")||screen.startsWith("intelligent-"))intelligent.page();\n        else if(screen.equals("academy")||screen.startsWith("academy-"))academy.page();')
change('if(academy.click(cmd)||v7.click(cmd)','if(intelligent.click(cmd)||academy.click(cmd)||v7.click(cmd)')
change('java.util.Arrays.asList("free","transfer","review","weekly","academy-radio","options","academy-resources","academy-item-story-19","academy-item-story-20","academy-item-story-21")','java.util.Arrays.asList("free","transfer","review","weekly","academy-radio","options","academy-resources","academy-item-story-19","academy-item-story-20","academy-item-story-21","intelligent","intelligent-plan","intelligent-writing","intelligent-audio","intelligent-career","intelligent-news","intelligent-reader","go:exams","exams","world","v7-record")')
change('        title("تدريب الامتحانات");button(body,"خطة حسب موعد امتحاني","go:calendar",brand,white);','''        title("تدريب الامتحانات");button(body,"خطة حسب موعد امتحاني","go:calendar",brand,white);
        heading("اختبارات خطوة المستقلة");
        line(body,"أربعة أسئلة موضوعية ومهمتا كتابة وتحدّث للمراجعة الذاتية لكل مستوى. نماذج أصلية وليست امتحانات اعتماد.",14,dim,false,false);
        for(String l:bands)button(body,"اختبار خطوة · "+l,"go:exam-Khutwa-"+l,lavender,ink);''')
p.write_text(s)
p=java/'NativeShell.java';s=p.read_text()
change('module(quick,"خطوة العالمية","grid","global:open",false);','module(quick,"خطوة الذكية","bot","go:intelligent",false);')
change('        a.title("كل الأدوات");','        a.title("كل الأدوات");\n        a.design.wide("خطوة الذكية","خطة تكيفية وقراءة وإملاء","bot","go:intelligent",false);')
p.write_text(s)
p=java/'Academy.java';s=p.read_text()
change('            a.line(c,p.getString(0),19,a.ink,false,true);','            android.widget.TextView reader=a.line(c,p.getString(0),19,a.ink,false,true);\n            a.intelligent.decorate(reader,p.getString(0));')
change('a.writeInt(key,v);if(done(t))','a.intelligent.record(p[2],v==qs.getJSONObject(n).getInt("answer"));a.writeInt(key,v);if(done(t))')
change('if(id.equals("story-21"))btn(a.body,"الفصل الأول","go:academy-item-story-19");','''if(id.equals("story-21")){btn(a.body,"الفصل الأول","go:academy-item-story-19");btn(a.body,"الفصل الرابع","go:academy-item-story-22");}
        if(id.equals("story-22")){btn(a.body,"الفصل السابق","go:academy-item-story-21");btn(a.body,"الفصل الخامس","go:academy-item-story-23");}
        if(id.equals("story-23"))btn(a.body,"الفصل الأول","go:academy-item-story-19");''')
change('actions/workflows/build-v101.yml','actions/workflows/build-v110.yml')
p.write_text(s)
p=java/'GlobalActivity.kt';s=p.read_text()
change('Text("أدوات عالمية تعمل محليًا. المنهج السابق محفوظ بالكامل.");','Text("أدوات عالمية تعمل محليًا. المنهج السابق محفوظ بالكامل.");Button({route("intelligent")},Modifier.fillMaxWidth()){Text("خطوة الذكية")};')
# Keep previous Compose destination and add a directly useful rule-based Compose writing form.
change('var search by rememberSaveable { mutableStateOf("") }','var search by rememberSaveable { mutableStateOf("") }\n        var draft by rememberSaveable { mutableStateOf(prefs.getString("i11writing","").orEmpty()) }\n        var checked by rememberSaveable { mutableStateOf(false) }')
change('Button({route("intelligent")},Modifier.fillMaxWidth()){Text("خطوة الذكية")};','Button({route("intelligent")},Modifier.fillMaxWidth()){Text("خطوة الذكية")};OutlinedButton({page="writing"},Modifier.fillMaxWidth()){Text("مصحح الكتابة")};')
change('                        "languages"->{','''                        "writing"->{
                            item { Panel("مصحح الكتابة المحلي"){
                                Text("فحص قواعد محددة، وليس تصحيحًا شاملًا أو تقييمًا بالذكاء الاصطناعي.")
                                OutlinedTextField(value=draft,onValueChange={draft=it.take(4000);checked=false},label={Text("النص الألماني")},modifier=Modifier.fillMaxWidth(),minLines=4)
                                Button({prefs.edit().putString("i11writing",draft).apply();checked=true},Modifier.fillMaxWidth()){Text("فحص وحفظ المسودة")}
                                if(checked){
                                    val hints=LearningRules.check(draft)
                                    if(draft.isBlank())Text("اكتب جملة ألمانية أولًا.")
                                    else if(hints.isEmpty())Text("لم تُرصد مخالفة للأنماط المحددة. قد توجد أخطاء أخرى.")
                                    else hints.forEach { Text("• "+it) }
                                }
                                OutlinedButton({route("intelligent-plan")},Modifier.fillMaxWidth()){Text("خطتي الشخصية")}
                            }}
                        }
                        "languages"->{''')
p.write_text(s)
for name in ['LearningRules.java','Intelligent.java']:shutil.copyfile(here/name,java/name)
tests=root/'Android/app/src/test/java/app/khutwa/deutsch/lernen';tests.mkdir(parents=True,exist_ok=True);shutil.copyfile(here/'LearningRulesTest.java',tests/'LearningRulesTest.java')
p=root/'Android/app/build.gradle';s=p.read_text();change('versionCode 20','versionCode 21');change('versionName "10.1"','versionName "11.0"');p.write_text(s)
p=data/'academy/texts.json';old=json.loads(p.read_text());new=json.loads((here/'content.json').read_text())
assert len(old)==63 and len(new)==13 and len({t['id'] for t in old+new})==76
assert sum(len(t['questions']) for t in new)==39
for t in new:
 assert t['level'] in ['A1','A2','B1','B2','C1','C2']
 assert len(t['words'])==4 and len(t['questions'])==3
 assert all(len(pair)==2 and all(pair) for pair in t['pairs'])
 if t['kind']=='lesson':assert len(t['explain'])>=100 and len(t['pairs'])==3
 else:assert len(t['pairs'][0][0].split())>=65
 for q in t['questions']:assert len(set(q['options']))==3 and q['answer'] in range(3) and q['why']
p.write_text(json.dumps(old+new,ensure_ascii=False,indent=2),encoding='utf-8')
assert json.loads(p.read_text())[:63]==old
exams=json.loads((here/'exams.json').read_text())
assert [e['level'] for e in exams]==['A1','A2','B1','B2','C1','C2']
for e in exams:
 rows=[]
 for i,q in enumerate(e['questions']):
  assert len(set(q['options']))==3 and 0<=q['answer']<3
  rows.append(['read' if i==0 else 'pick',q['text'],*q['options'],str(q['answer']),'راجع صياغة السؤال والإجابة الصحيحة.'])
 rows+=[['write',e['write'],'راجع اكتمال المطلوب وترتيب الأفكار والقواعد والنبرة.',str(20+15*len(rows)),'','',''],['oral',e['oral'],'راجع الوضوح والترابط والاستجابة لكل عناصر المطلوب.','','','','']]
 assert len(rows)==6
 (data/('exam-Khutwa-'+e['level']+'.tsv')).write_text('\n'.join('\t'.join(r) for r in rows)+'\n',encoding='utf-8')
# Build a new catalog from previously licensed human audio. Verify every file against the rights manifest.
with (data/'legal/audio-manifest.csv').open(encoding='utf-8') as f:manifest={r['path']:r for r in csv.DictReader(f)}
clips={}
for line in (data/'global/listening.tsv').read_text().splitlines():
 r=line.split('\t');clips[r[3]]=[r[3],r[1],r[2],'تسجيل بشري من المكتبة الأصلية','','','']
for line in (data/'v7-human.tsv').read_text().splitlines():
 r=line.split('\t');clips[r[0]]=[r[0],r[1],'','Thorsten-Voice · CC0-1.0','','','']
for path in clips:
 assert path in manifest and hashlib.sha256((data/path).read_bytes()).hexdigest()==manifest[path]['sha256'],path
assert len(clips)==87
(data/'intelligent-audio.tsv').write_text('\n'.join('\t'.join(r) for r in clips.values())+'\n',encoding='utf-8')
p=root/'README.md';p.write_text('# خطوة 11.0 — Intelligent Learning (الدفعة الأولى)\nخطة محلية بحسب المستوى والأخطاء، مصحح محدود بالأنماط، قارئ تفاعلي ومراجعة الكلمات، 87 مقطعًا سابقًا موثقًا في مشغل الإملاء، ستة دروس وفصلان وثلاث قراءات مهنية ونصان خبريّان افتراضيان (39 سؤالًا)، وستة اختبارات خطوة الأصلية (24 سؤالًا موضوعيًا و12 مهمة ذاتية). لا خادم أو تقييم آلي للنطق أو اعتماد امتحانات. جميع موارد 10.1 محفوظة.\n\n'+p.read_text(),encoding='utf-8')
allowed={'Android/app/src/main/java/app/khutwa/deutsch/lernen/'+x for x in ['MainActivity.java','NativeShell.java','Academy.java','GlobalActivity.kt']}|{'Android/app/build.gradle','Shared/data/academy/texts.json','README.md'}
for path,h in before.items():
 f=root/path;assert f.is_file(),path
 if path not in allowed:assert hashlib.sha256(f.read_bytes()).hexdigest()==h,path
print('PASS: all 10.1 resources retained; 76 Academy items, 228 Academy questions, 24 new timed questions, 87 verified listening references.')
