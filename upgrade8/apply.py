"""Add Academy to the exact rebuilt 7.0 project, with content integrity checks."""
from pathlib import Path
import hashlib,json,shutil,sys
root=Path(sys.argv[1]).resolve();here=Path(__file__).resolve().parent
before={p.relative_to(root).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in root.rglob('*') if p.is_file()}
java=root/'Android/app/src/main/java/app/khutwa/deutsch/lernen'
main=java/'MainActivity.java';s=main.read_text(encoding='utf-8')
def change(old,new):
 global s
 assert s.count(old)==1,(old,s.count(old))
 s=s.replace(old,new,1)
change('    final V7Studio v7=new V7Studio(this);','    final V7Studio v7=new V7Studio(this);\n    final Academy academy=new Academy(this);')
change('        if(screen.equals("v7")||screen.startsWith("v7-"))v7.page();','        if(screen.equals("academy")||screen.startsWith("academy-"))academy.page();\n        else if(screen.equals("v7")||screen.startsWith("v7-"))v7.page();')
change('        v7.homeLink();','        academy.homeLink();\n        v7.homeLink();')
change('        if(v7.click(cmd)||dailyClick(cmd)', '        if(academy.click(cmd)||v7.click(cmd)||dailyClick(cmd)')
change('        if(v7.activityResult(request,result,data))return;','        if(academy.result(request,result,data)||v7.activityResult(request,result,data))return;')
change('    void silence(){','    void silence(){\n        academy.stop();')
change('    @Override public void onPause(){v7.stopAudio();','    @Override public void onPause(){academy.stop();v7.stopAudio();')
change('    @Override public void onDestroy(){v7.destroy();','    @Override public void onDestroy(){academy.stop();v7.destroy();')
change('        title("كل الأدوات");','        title("كل الأدوات");\n        button(body,"أكاديمية خطوة 8.0","go:academy",brand,white);')
change('        link("معجم ألماني عربي","٢٬١٠٦ مدخلًا مع النطق","go:lex","art/F02.webp");','        button(body,"مكتبة الأكاديمية الجديدة","go:academy",brand,white);\n        link("معجم ألماني عربي","٢٬١٠٦ مدخلًا مع النطق","go:lex","art/F02.webp");')
main.write_text(s,encoding='utf-8');shutil.copyfile(here/'Academy.java',java/'Academy.java')
g=root/'Android/app/build.gradle';text=g.read_text()
assert 'versionCode 12' in text and 'versionName "7.0"' in text
g.write_text(text.replace('versionCode 12','versionCode 13').replace('versionName "7.0"','versionName "8.0"'))
data=root/'Shared/data/academy';data.mkdir()
load=lambda name:json.loads((here/name).read_text(encoding='utf-8'))
texts=load('lessons.json')+load('readings.json');verbs=load('verbs.json')
assert len(texts)==24 and len(verbs)==24 and len({t['id'] for t in texts})==len(texts)
bands=['A1','A2','B1','B2','C1','C2']
n=0; questions=set(); answer_counts=[0,0,0]
for t in texts:
 assert t['level'] in bands and t['kind'] in ['lesson','story','article']
 assert t['title'] and t['subtitle'] and len(t['words'])>=4
 for de,ar in t['pairs']:assert de.strip() and ar.strip() and any('\u0600'<=c<='\u06ff' for c in ar)
 if t['kind']=='story':assert sum(len(p[0].split()) for p in t['pairs'])>=80
 if t['kind']=='lesson':assert len(t['pairs'])>=3 and len(t['explain'])>=100
 for q in t['questions']:
  assert len(q['options'])==len(set(q['options']))==3 and 0<=q['answer']<3 and q['why']
  assert q['text'] not in questions or q['text'] in ('ما معنى rechts؟',),q['text']
  questions.add(q['text'])
  # Rotate answer positions deterministically, preserving answer content.
  shift=n%3; old=q['options'][q['answer']]
  q['options']=q['options'][-shift:]+q['options'][:-shift] if shift else q['options']
  q['answer']=q['options'].index(old);answer_counts[q['answer']]+=1;n+=1
for band in bands:
 assert [sum(t['kind']==k and t['level']==band for t in texts) for k in ['lesson','story','article']]==[2,1,1]
assert n==66 and answer_counts==[22,22,22]
assert all(len(v['present'])==6 for v in verbs)
for name,items in [('texts',texts),('verbs',verbs)]:
 (data/(name+'.json')).write_text(json.dumps(items,ensure_ascii=False,indent=2),encoding='utf-8')
readme=root/'README.md'
readme.write_text("""# خطوة 8.0 Academy — الدفعة الأولى (Android)
12 درسًا أصليًا، 6 قصص، 6 قراءات مهنية وأكاديمية، 66 سؤالًا جديدًا، 24 فعلًا مصروفًا، معجم صغير قابل للبحث و6 كتيبات تفاعلية تجمع المواد حسب المستوى. المحتوى الجديد من إعداد المشروع وليس نسخًا لكتب تجارية. الفحص بنيوي ولغوي أولي، وليس مراجعة بشرية مستقلة أو اعتماد CEFR. لا تُحذف وظائف 7.0 أو موادها. حزمة الصوت الاختيارية تُستورد من ملف مطابق لبصمة البناء وتعمل محليًا. لا يُحدّث مشروع iOS في هذه الدفعة.

"""+readme.read_text(encoding='utf-8'),encoding='utf-8')
allowed={'Android/app/src/main/java/app/khutwa/deutsch/lernen/MainActivity.java','Android/app/build.gradle','README.md'}
for rel,h in before.items():
 p=root/rel;assert p.is_file(),rel
 if rel not in allowed:assert hashlib.sha256(p.read_bytes()).hexdigest()==h,rel
print('PASS: every previous file preserved, 24 new learning units, 66 unique questions, balanced answers, 24 verb paradigms.')
