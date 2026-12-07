from pathlib import Path
import hashlib, json, shutil, sys, csv
root=Path(sys.argv[1]).resolve();here=Path(__file__).resolve().parent
java=root/'Android/app/src/main/java/app/khutwa/deutsch/lernen';data=root/'Shared/data'
before={p.relative_to(root).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in root.rglob('*') if p.is_file()}
def patch(p,changes):
 s=p.read_text()
 for a,b in changes:
  assert s.count(a)==1,(p.name,a,s.count(a))
  s=s.replace(a,b,1)
 p.write_text(s,encoding='utf-8')
shutil.copyfile(here/'PremiumMedia.java',java/'PremiumMedia.java')
patch(java/'MainActivity.java',[
 ('    final AcademyHome academyHome=new AcademyHome(this);','    final AcademyHome academyHome=new AcademyHome(this);\n    final PremiumMedia premiumMedia=new PremiumMedia(this);'),
 ('        else if(screen.equals("humanAudio"))humanAudio();','        else if(screen.equals("humanAudio"))premiumMedia.audio();\n        else if(screen.equals("classic-audio"))humanAudio();\n        else if(screen.equals("premium-daily"))academyHome.daily();'),
 ('        else if(screen.equals("library"))library();','        else if(screen.equals("library"))premiumMedia.library();\n        else if(screen.equals("classic-library"))library();'),
 ('    void silence(){\n        academy.stop();','    void silence(){\n        premiumMedia.stop();\n        academy.stop();'),
 ('dock.setPadding(dp(5),dp(7),dp(5),dp(8));','dock.setPadding(dp(5),dp(4),dp(5),dp(4));'),
 ('c.setPadding(dp(2),dp(8),dp(2),dp(7));c.setMinHeight(dp(48));','c.setPadding(dp(2),dp(5),dp(2),dp(5));c.setMinHeight(dp(48));'),
 ('            line(c,ok?"إجابة صحيحة":"جرّب مرّة أخرى",17,ok?green:alertInk,true,false);','''            TextView feedbackView=line(c,ok?"✓  إجابة صحيحة":"جرّب مرّة أخرى",17,ok?green:alertInk,true,false);
            if(!has("v7ReduceMotion")&&android.animation.ValueAnimator.areAnimatorsEnabled()&&ok){feedbackView.setAlpha(.6f);feedbackView.animate().alpha(1f).setDuration(200).start();}''')
])
patch(java/'AcademyHome.java',[
 ('"هدف اليوم","target","go:todayHub"','"هدف اليوم","target","go:premium-daily"'),
 ('        TextView t=text(title,10,muted(),false);t.setGravity(Gravity.CENTER);a.add(p,t,0);','        TextView t=text(title,10,muted(),false);t.setGravity(Gravity.CENTER);a.add(p,t,0);p.setMinimumHeight(a.dp(83));'),
 ('        line(a.body,"إجراءات سريعة",15,pale(),true,3);','        line(a.body,"إجراءات سريعة",15,pale(),true,3);'),
 ('    void tools()throws IOException{','''    void daily()throws IOException{
        LinearLayout top=pane(a.body,0xffdceeea,21,0,12);LinearLayout h=a.stack(0);h.setGravity(Gravity.CENTER_VERTICAL);
        ImageView mascot=new ImageView(a);mascot.setImageResource(R.drawable.kh211_mascot);mascot.setContentDescription("رفيق خطوة، كتاب صغير يحمل نجمة");h.addView(mascot,new LinearLayout.LayoutParams(a.dp(100),a.dp(100)));
        LinearLayout copy=a.stack(1);line(copy,"رفيق خطوة",22,pale(),true,0);line(copy,"تقدّمٌ صغير كل يوم",13,muted(),false,2);a.share(h,copy);a.add(top,h,0);
        int goal=a.dailyGoal(),done=a.dailyCount();
        LinearLayout stats=pane(a.body,0xffe5e4fa,20,9,12);
        line(stats,"تحدّي اليوم",18,pale(),true,0);
        TextView n=text(Math.min(done,goal)+" / "+goal,24,pale(),true);n.setTextDirection(View.TEXT_DIRECTION_LTR);a.add(stats,n,4);
        a.progressBar(stats,Math.min(done,goal),goal);line(stats,done>=goal?"أكملت هدفك اليوم!":"أكمل أنشطة جديدة في مسارك للوصول إلى هدفك.",13,muted(),false,5);
        line(stats,"النقاط المكتسبة: "+a.number("xp")+" · سلسلة التعلم: "+streak(),13,pale(),true,5);
        a.add(stats,action("اختبار اليوم","go:dailyquiz",true),6);a.add(stats,action("إنجازاتي","go:badges",false),5);
        ArrayList<String[]> lex=a.load("lex");ArrayList<Integer> pool=new ArrayList<>();
        for(int i=0;i<lex.size();i++){String[] r=lex.get(i);if(r.length>=6&&r[0].equals("pair")&&r[4].equals(a.level))pool.add(i);}
        if(!pool.isEmpty()){
            int idx=pool.get(Math.floorMod(java.time.LocalDate.now().toEpochDay(),pool.size()));String[] row=lex.get(idx);
            LinearLayout word=pane(a.body,0xffffe5c9,20,9,12);line(word,"كلمة اليوم · "+a.level,16,pale(),true,0);
            TextView german=text(row[1],23,pale(),true);german.setTextDirection(View.TEXT_DIRECTION_LTR);a.add(word,german,5);
            line(word,row[2],16,pale(),false,3);
            boolean saved=(" "+a.get("collection")+" ").contains(" lex/"+idx+" ");
            a.add(word,action(saved?"محفوظة · إزالة":"احفظ في دفتري","collect:lex/"+idx,true),8);
            a.add(word,action("عبارة اليوم","go:dailyphrase",false),5);
        }
        a.add(a.body,action("جلسة مركّزة","go:focusSession",false),9);a.add(a.body,action("العودة إلى المسار","tab:1",false),5);
    }
    void tools()throws IOException{'''),
 ('        h.addView(new Aurora.BookGlass(a),new LinearLayout.LayoutParams(a.dp(112),a.dp(92)));','        h.addView(new Aurora.BookGlass(a),new LinearLayout.LayoutParams(a.dp(112),a.dp(92)));')
])
# Real daily word and prior daily quiz: no fabricated XP or streak.
patch(java/'V7Studio.java',[
 ('if(a.has("v7ReduceMotion"))return;','if(a.has("v7ReduceMotion")||!android.animation.ValueAnimator.areAnimatorsEnabled())return;')
])
patch(java/'TeachingActivity.kt',[
 ('                                item{Link("العودة"){go(mapReturn)}}','''                                item{Panel("شارك الخريطة"){
                                    Text("تشارك الشرح والأمثلة فقط، دون إجاباتك أو تقدمك.")
                                    Link("مشاركة ملخص الخريطة"){val summary=buildString{append("خطوة | "+m.getString("title")+" · "+m.getString("de")+"\\n");nodes.forEach{n->append("\\n"+n.getString("title")+"\\n"+n.getString("explain")+"\\n");n.getJSONArray("examples").strings().forEach{append(it+"\\n")}}};startActivity(Intent.createChooser(Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT,summary),"مشاركة الخريطة"))}
                                }}
                                item{Link("العودة"){go(mapReturn)}}'''),
 ('if(v.isNotEmpty()){Text(if(v==q.getInt("answer").toString())"صحيح" else "أعد المحاولة");Text(q.getString("why"))}','if(v.isNotEmpty()){val right=v==q.getInt("answer").toString();Text(if(right)"✓ صحيح" else "أعد المحاولة",color=if(right)MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.error);Text(q.getString("why"))}')
])
res=root/'Android/app/src/main/res/drawable'
(res/'kh211_mascot.xml').write_text('''<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="120dp" android:height="120dp" android:viewportWidth="120" android:viewportHeight="120">
<path android:fillColor="#D7F3ED" android:pathData="M60,5 A55,55 0,1 0,60 115 A55,55 0,1 0,60 5"/>
<path android:fillColor="#93C9CD" android:pathData="M22,100 Q60,109 98,100 Q60,93 22,100"/>
<path android:fillColor="#153C5D" android:pathData="M18,44 Q18,31 29,30 Q47,28 60,40 Q73,28 91,30 Q102,31 102,44 V83 Q102,92 91,92 Q73,91 60,101 Q47,91 29,92 Q18,92 18,83 Z"/>
<path android:fillColor="#FFFFFF" android:pathData="M24,43 Q24,36 32,36 Q47,36 57,46 V89 Q43,82 25,85 Z M96,43 Q96,36 88,36 Q73,36 63,46 V89 Q77,82 95,85 Z"/>
<path android:fillColor="#147F80" android:pathData="M38,55 A4,5 0,1 0,38 65 A4,5 0,1 0,38 55 M80,55 A4,5 0,1 0,80 65 A4,5 0,1 0,80 55"/>
<path android:strokeColor="#147F80" android:strokeWidth="3" android:strokeLineCap="round" android:fillColor="#00000000" android:pathData="M51,70 Q60,82 69,70"/>
<path android:fillColor="#FFC77F" android:pathData="M60,8 L65,20 L78,21 L68,30 L71,42 L60,35 L49,42 L52,30 L42,21 L55,20 Z"/>
<path android:fillColor="#F6B2A1" android:pathData="M30,67 A6,3 0,1 0,42 67 A6,3 0,1 0,30 67 M78,67 A6,3 0,1 0,90 67 A6,3 0,1 0,78 67"/>
</vector>''',encoding='utf-8')
patch(java/'Academy.java',[('actions/workflows/build-v210.yml','actions/workflows/build-v211.yml')])
patch(root/'Android/app/build.gradle',[('versionCode 30','versionCode 31'),('versionName "21.0"','versionName "21.1"')])
cfg=json.loads((here/'content.json').read_text())
maps=cfg['maps'];lessons=cfg['lessons']
assert len(maps)==7 and len(lessons)==6
for m in maps:
 assert len(m['branches'])==4 and len(m['questions'])==3
 for b in m['branches']:assert b['title'] and len(b['examples'])==2 and b['explain']
for l in lessons:
 assert len(l['pairs'])==4 and len(l['words'])==5 and len(l['questions'])==4 and len(l['explain'])>100
for item in maps+lessons:
 for q in item['questions']:assert len(set(q['options']))==3 and q['answer'] in range(3) and q['why']
p=data/'studio19/maps.json';old=json.loads(p.read_text());assert len(old)==15 and len({m['id'] for m in old+maps})==22
p.write_text(json.dumps(old+maps,ensure_ascii=False,indent=2),encoding='utf-8');assert json.loads(p.read_text())[:15]==old
p=data/'academy/texts.json';old=json.loads(p.read_text());assert len(old)==88 and len({m['id'] for m in old+lessons})==94
p.write_text(json.dumps(old+lessons,ensure_ascii=False,indent=2),encoding='utf-8');assert json.loads(p.read_text())[:88]==old
p=data/'school/curriculum.json';old=json.loads(p.read_text());assert len(old)==196
curr=old+[dict(route='academy-item-'+t['id'],title=t['title'],subtitle=t['subtitle'],level=t['level'],kind=t['kind'],answers=[q['answer'] for q in t['questions']]) for t in lessons]
assert len({t['route'] for t in curr})==202
p.write_text(json.dumps(curr,ensure_ascii=False,indent=2),encoding='utf-8');assert json.loads(p.read_text())[:196]==old
with (data/'legal/audio-manifest.csv').open(encoding='utf-8') as f:manifest={r['path']:r for r in csv.DictReader(f)}
clips={r[0]:r for r in (l.split('\t') for l in (data/'intelligent-audio.tsv').read_text().splitlines()) if len(r)>=3}
assert len(clips)==87
for path in clips:assert path in manifest and hashlib.sha256((data/path).read_bytes()).hexdigest()==manifest[path]['sha256']
assert len([l for l in (data/'books.tsv').read_text().splitlines() if l.startswith('pdf\t')])==25
p=root/'README.md';p.write_text('# خطوة 21.1 — Premium Experience\\nمشغل بشري أصلي مع 87 تسجيلًا موجودًا، بحث وقائمة وتكرار وسرعة وسحب زمني؛ مكتبة 25 PDF بفلاتر وأغلفة مصممة؛ رفيق خطوة وتحدي يومي وكلمة اليوم؛ 7 خرائط و6 دروس و45 سؤالًا جديدًا. المواد السابقة محفوظة. لا تسجيلات جديدة أو خدمات مدفوعة أو مزامنة سحابية جديدة.\\n\\n'.replace('\\n','\n')+p.read_text(),encoding='utf-8')
allowed={'Android/app/src/main/java/app/khutwa/deutsch/lernen/'+n for n in ['MainActivity.java','AcademyHome.java','V7Studio.java','TeachingActivity.kt','Academy.java']}|{'Android/app/build.gradle','Shared/data/studio19/maps.json','Shared/data/academy/texts.json','Shared/data/school/curriculum.json','README.md'}
for path,h in before.items():
 f=root/path;assert f.is_file(),path
 if path not in allowed:assert hashlib.sha256(f.read_bytes()).hexdigest()==h,path
print('PASS: all 21.0 resources retained, 22 maps, 6 new lessons, 45 questions, 87 licensed audio references, 25 PDF resources.')
