from pathlib import Path
import hashlib, json, re, shutil, sys
root=Path(sys.argv[1]).resolve()
here=Path(__file__).resolve().parent
before={p.relative_to(root).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in root.rglob('*') if p.is_file()}
java=root/'Android/app/src/main/java/app/khutwa/deutsch/lernen'
main=java/'MainActivity.java';s=main.read_text(encoding='utf-8')
def change(old,new):
 global s
 assert s.count(old)==1,(old,s.count(old))
 s=s.replace(old,new,1)
change('body.setPadding(dp(20),dp(18),dp(20),dp(30));','body.setPadding(dp(14),dp(12),dp(14),dp(24));')
change('p.setPadding(dp(18),dp(16),dp(18),dp(18));p.setBackground(bg(col,28));p.setElevation(dp(8));add(body,p,14);','p.setPadding(dp(13),dp(11),dp(13),dp(13));p.setBackground(bg(col,21));p.setElevation(dp(2));add(body,p,9);')
change('void title(String value){line(body,value,25,ink,true,false);}','void title(String value){line(body,value,24,ink,true,false);}')
change('v.setMinHeight(dp(52));v.setPadding(dp(12),dp(10),dp(12),dp(10));','v.setMinHeight(dp(46));v.setPadding(dp(9),dp(8),dp(9),dp(8));')
change('v.setBackground(bg(col,18));v.setContentDescription(text);v.setElevation(dp(3));','v.setBackground(bg(col,15));v.setContentDescription(text);v.setElevation(dp(1));')
change('add(parent,v,10);return v;','add(parent,v,7);return v;')
change('nav(0,"تعلّم","cap");','nav(0,"الرئيسية","home");')
change('c.setPadding(dp(4),dp(8),dp(4),dp(8));c.setSelected(selected);','c.setPadding(dp(2),dp(5),dp(2),dp(5));c.setSelected(selected);')
change('GradientDrawable d=new GradientDrawable(GradientDrawable.Orientation.TL_BR,new int[]{fill,fill});','int top=col==brand?0xff0c918b:col==dark?0xff135166:col==white?(nightMode?0x32ffffff:0xfaffffff):fill;\n        GradientDrawable d=new GradientDrawable(GradientDrawable.Orientation.TL_BR,new int[]{top,fill});')
change('if(col==white)fill=nightMode?0x24ffffff:0xd9ffffff;','if(col==white)fill=nightMode?0x24ffffff:0xbdffffff;')
change('else if(col==lavender)fill=nightMode?0x18ffffff:0xb8ffffff;','else if(col==lavender)fill=nightMode?0x20ffffff:0xd4edf0ef;')
change('fill=nightMode?0xff08776f:0xff087f78;','fill=nightMode?0xff08635e:0xff08746d;')
change('fill=nightMode?0xe0122b3b:0xf0182d3f;','fill=nightMode?0xff0b1f33:0xff0b1f33;')
change('stroke=nightMode?0x26ffffff:0x1cffffff;','stroke=nightMode?0x40ffffff:0xafffffff;')
change('paper=nightMode?0xff09131d:0xffeef6fb;','paper=nightMode?0xff0b1f33:0xfff8faf6;')
change('ink=nightMode?0xfff1faf9:0xff102634;','ink=nightMode?0xfff1faf9:0xff0b1f33;')
change('new int[]{nightMode?0xff08111b:0xfff5fbff,nightMode?0xff172c43:0xffe8effd,nightMode?0xff0a1723:0xffe5f7f2}','new int[]{nightMode?0xff0b1f33:0xffe3f4f2,nightMode?0xff123d4b:0xfff8faf6,nightMode?0xff0b1f33:0xffe2f2ed}')
change('dock.setPadding(dp(8),dp(9),dp(8),dp(12));','dock.setPadding(dp(5),dp(5),dp(5),dp(7));')
change('LinearLayout h=stack(0);add(body,h,0);share(h,label("خطوة  |  Deutsch",28,ink,true,false));','LinearLayout h=stack(0);add(body,h,0);ImageView mark=new ImageView(this);mark.setImageResource(R.drawable.khutwa_brand);h.addView(mark,new LinearLayout.LayoutParams(dp(46),dp(46)));share(h,label("خطوة  |  Khutwa",25,ink,true,false));')
change('واجهة زجاجية حديثة، وخطوات واضحة تناسب تعلّمك اليومي.','تعلّم الألمانية خطوة بخطوة')
change('line(hero,lookup(key)[2],26,white,true,false);','line(hero,lookup(key)[2],23,white,true,false);')
change('line(hero,"الدرس التالي المقترح لك بناءً على تقدّمك الحالي.",15,0xffd8efed,false,false);','line(hero,"تابع رحلتك التعليمية",14,0xffd8efed,false,false);')
change('        academy.homeLink();\n        v7.homeLink();','        academy.homeLink();')
assert s.count('button(body,"استماع بشري فقط · 27 مقطعًا","go:humanAudio"')==2
s=s.replace('button(body,"استماع بشري فقط · 27 مقطعًا","go:humanAudio"','button(body,"الاستماع البشري","go:humanAudio"')
change('أكاديمية خطوة 8.0','أكاديمية خطوة')
change('استوديو خطوة 7.0','استوديو خطوة')
change('title("المكتبة");link','title("مكتبة خطوة");link')
change('button(body,"مكتبة الأكاديمية الجديدة","go:academy",brand,white);','button(body,"القصص التفاعلية","academy:kind:story",brand,white);button(body,"كتب الأكاديمية","go:academy-books",lavender,ink);button(body,"مركز الموارد","go:academy-resources",lavender,ink);button(body,"الأكاديمية","go:academy",lavender,ink);')
change('        heading("سرعة النطق الآلي");','        heading("حول التطبيق");line(body,"خطوة · "+BuildConfig.VERSION_NAME,16,ink,true,false);\n        heading("سرعة النطق الآلي");')
# A single continuous progress bar when totals are large, to avoid dozens of child views.
change('        int count=Math.max(1,total);','        if(total>20){int safe=Math.max(0,Math.min(done,total));bar.setBackground(bg(lavender,6));if(safe>0){View filled=new View(this);filled.setBackground(bg(0xff18a999,6));bar.addView(filled,new LinearLayout.LayoutParams(0,dp(8),safe));}if(safe<total){View rest=new View(this);bar.addView(rest,new LinearLayout.LayoutParams(0,dp(8),total-safe));}return;}\n        int count=Math.max(1,total);')
main.write_text(s,encoding='utf-8')
v=java/'V7Studio.java';t=v.read_text(encoding='utf-8').replace('استوديو خطوة 7.0','استوديو خطوة').replace('كل أدواتك السابقة محفوظة، وهذه مساحات جديدة للتدريب.','تدرّب على المحادثة والنطق والمهارات اليومية.');v.write_text(t,encoding='utf-8')
p=java/'Academy.java';t=p.read_text(encoding='utf-8')
start=t.index('    void homeLink(){');end=t.index('    void page()',start)
t=t[:start]+'''    void tile(LinearLayout r,String label,String icon,String cmd){
        android.widget.TextView view=a.control(label,cmd,a.white,a.ink,13);
        view.setMinHeight(a.dp(84));view.setPadding(a.dp(3),a.dp(8),a.dp(3),a.dp(8));
        a.symbol(view,icon,a.ink,true);a.share(r,view);
    }
    void homeLink(){
        a.heading("استكشف خطوة");
        LinearLayout r=a.row();tile(r,"الأكاديمية","cap","go:academy");tile(r,"استوديو النطق","mic","go:v7-record");tile(r,"القصص التفاعلية","book","academy:kind:story");
        r=a.row();tile(r,"مكتبة خطوة","library","go:library");tile(r,"مركز الموارد","download","go:academy-resources");tile(r,"مركز الامتحانات","calendar","go:v7-exam");
        r=a.row();tile(r,"المترجم بالكاميرا","camera","go:v7-camera");tile(r,"المدرّس الذكي","bot","go:v7-coach");tile(r,"كل الأدوات","grid","go:v7");
    }
'''+t[end:]
t=t.replace('هذه الدفعة الجديدة تضاف إلى المنهج الأصلي ولا تستبدله.','دروس وقصص وتدريبات تكمل مسارك الأساسي.')
t=t.replace('btn(a.body,"المنهج الأصلي","go:levels");btn(a.body,"استوديو خطوة والأدوات السابقة","go:v7");','btn(a.body,"المسار الأساسي A1–C2","go:levels");btn(a.body,"استوديو خطوة","go:v7");btn(a.body,"محفوظاتي في الأكاديمية","go:academy-saved");')
t=t.replace('else if(s.equals("academy-list"))list();','else if(s.equals("academy-list"))list();\n            else if(s.equals("academy-saved"))saved();')
t=t.replace('    JSONObject find(String id)', '''    void saved()throws JSONException{
        a.title("محفوظاتي في الأكاديمية");int count=0;
        for(int i=0;i<texts.length();i++){JSONObject t=texts.getJSONObject(i);String id=t.getString("id");if(a.has("academySaved/"+id)){btn(a.body,t.getString("level")+" · "+t.getString("title"),"go:academy-item-"+id);count++;}}
        if(count==0)note("احفظ أي درس أو قصة لتعود إليها هنا.");
    }
    JSONObject find(String id)''')
t=t.replace('a.title(t.getString("title"));note(t.getString("level")+" · "+t.getString("subtitle"));','a.title(t.getString("title"));note(t.getString("level")+" · "+t.getString("subtitle"));btn(a.body,a.has("academySaved/"+id)?"إزالة من المحفوظات":"حفظ المادة","academy:toggle:academySaved/"+id);')
t=t.replace('void repaint(){if(!a.isDestroyed())try{a.paint();}','void repaint(){if(!a.isDestroyed())try{a.scrollTo=a.scroll.getScrollY();a.paint();}')
t=t.replace('go:library");\n    }\n    void book','go:books");\n    }\n    void book')
t=t.replace('actions/workflows/build-v8.yml','actions/workflows/build-v81.yml')
# Previous imported packs remain playable; completeness is tested against the current index.
t=t.replace('boolean installed(){return new File(packDir(),".ready").isFile();}','boolean installed(){try{ArrayList<String[]> idx=packIndex();if(idx.isEmpty()||!new File(packDir(),".ready").isFile())return false;for(String[] x:idx)if(!new File(packDir(),x[0]).isFile())return false;return true;}catch(IOException e){return false;}}\n    boolean hasPack(){return new File(packDir(),".ready").isFile();}')
t=t.replace('if(!installed())return;','if(!hasPack())return;')
t=t.replace('String[] x=idx.get(i);LinearLayout c=a.card(a.white);','String[] x=idx.get(i);if(!new File(packDir(),x[0]).isFile())continue;LinearLayout c=a.card(a.white);')
t=t.replace('if(installed()&&n>=0&&n<idx.size())','if(hasPack()&&n>=0&&n<idx.size()&&new File(packDir(),idx.get(n)[0]).isFile())')
t=t.replace('File dest=packDir();clean(dest);if(!temp.renameTo(dest))throw new IOException();','File dest=packDir(), backup=new File(a.getFilesDir(),"academy-audio-backup");clean(backup);if(dest.exists()&&!dest.renameTo(backup))throw new IOException();if(!temp.renameTo(dest)){backup.renameTo(dest);throw new IOException();}clean(backup);')
p.write_text(t,encoding='utf-8')
g=root/'Android/app/build.gradle';t=g.read_text();assert 'versionCode 13' in t and 'versionName "8.0"' in t;g.write_text(t.replace('versionCode 13','versionCode 14').replace('versionName "8.0"','versionName "8.1"'))
# Original vector artwork based on the approved staircase/flag identity.
res=root/'Android/app/src/main/res/drawable';res.mkdir(exist_ok=True)
(res/'khutwa_brand.xml').write_text('''<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="108dp" android:height="108dp" android:viewportWidth="108" android:viewportHeight="108">
<path android:fillColor="#0B1F33" android:pathData="M26,4 H82 Q104,4 104,26 V82 Q104,104 82,104 H26 Q4,104 4,82 V26 Q4,4 26,4 Z"/>
<path android:fillColor="#0F8E84" android:pathData="M27,9 H81 Q99,9 99,27 V81 Q99,99 81,99 H27 Q9,99 9,81 V27 Q9,9 27,9 Z"/>
<path android:fillColor="#F6D7A8" android:pathData="M65,23 V46 H69 V23 Z M69,23 L84,30 L69,37 Z"/>
<path android:fillColor="#6FD6CB" android:pathData="M53,44 H78 Q85,44 85,51 V56 Q85,63 78,63 H43 V55 Q43,44 53,44 Z"/>
<path android:fillColor="#E8FCF8" android:pathData="M35,64 H68 Q77,64 77,73 V79 Q77,86 68,86 H22 V77 Q22,64 35,64 Z"/>
</vector>''',encoding='utf-8')
manifest=root/'Android/app/src/main/AndroidManifest.xml';t=manifest.read_text();assert '@drawable/khutwa"' in t;manifest.write_text(t.replace('@drawable/khutwa"','@drawable/khutwa_brand"'))
# Original simple outline icons. Use existing app icons elsewhere.
from PIL import Image,ImageDraw
icons=root/'Shared/data/icons'
for name in ['home','camera','download','grid']:
 im=Image.new('RGBA',(96,96));d=ImageDraw.Draw(im);col=(0,0,0,255)
 def l(points):d.line(points,fill=col,width=7,joint='curve')
 if name=='home':
  l([(12,44),(48,15),(84,44)]);l([(22,37),(22,83),(40,83),(40,59),(56,59),(56,83),(74,83),(74,37)])
 elif name=='camera':
  d.rounded_rectangle((12,28,84,79),radius=10,outline=col,width=7);l([(26,28),(32,16),(58,16),(65,28)]);d.ellipse((34,39,62,67),outline=col,width=7)
 elif name=='download':
  l([(48,13),(48,60)]);l([(29,44),(48,63),(67,44)]);l([(16,62),(16,82),(80,82),(80,62)])
 else:
  for x in (15,55):
   for y in (15,55):d.rounded_rectangle((x,y,x+26,y+26),radius=5,outline=col,width=6)
 im.save(icons/(name+'.png'))
data=root/'Shared/data/academy';old=json.loads((data/'texts.json').read_text())
extra=json.loads((here/'lessons.json').read_text())+json.loads((here/'stories.json').read_text())
assert len(old)==24 and len(extra)==12 and len({x['id'] for x in old+extra})==36
assert sum(len(x['questions']) for x in extra)==36
assert len({q['text'] for x in old+extra for q in x['questions']})==102
for x in extra:
 assert len(x['words'])>=4 and x['level'] in ['A1','A2','B1','B2','C1','C2']
 assert all(len(p)==2 and all(p) for p in x['pairs'])
 assert all(len(set(q['options']))==3 and 0<=q['answer']<3 and q['why'] for q in x['questions'])
 if x['kind']=='story':assert len(x['pairs'][0][0].split())>=80
(data/'texts.json').write_text(json.dumps(old+extra,ensure_ascii=False,indent=2),encoding='utf-8')
assert json.loads((data/'texts.json').read_text())[:24]==old
readme=root/'README.md';readme.write_text('# خطوة 8.1 — هوية موحدة\nشعار متجهي أصلي، شبكة أقسام مدمجة، تدرجات زجاجية خفيفة، أسماء بلا أرقام إصدار، محفوظات الأكاديمية، 6 دروس و6 قصص إضافية و36 سؤالًا. لا حذف لموارد 8.0. مراجعة لغوية أولية غير مستقلة.\n\n'+readme.read_text(),encoding='utf-8')
allowed={'Android/app/src/main/java/app/khutwa/deutsch/lernen/'+x for x in ['MainActivity.java','Academy.java','V7Studio.java']}|{'Android/app/build.gradle','Android/app/src/main/AndroidManifest.xml','README.md','Shared/data/academy/texts.json'}
for rel,h in before.items():
 f=root/rel;assert f.is_file(),rel
 if rel not in allowed:assert hashlib.sha256(f.read_bytes()).hexdigest()==h,rel
print('PASS: 8.0 files preserved; 36 Academy units, 102 questions, new unified identity and saved items.')
