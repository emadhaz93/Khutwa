from pathlib import Path
import sys,hashlib,shutil
root=Path(sys.argv[1]).resolve();here=Path(__file__).resolve().parent
java=root/'Android/app/src/main/java/app/khutwa/deutsch/lernen'
before={p.relative_to(root).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in root.rglob('*') if p.is_file()}
def patch(p,changes):
 s=p.read_text()
 for a,b in changes:
  assert s.count(a)==1,(p.name,a,s.count(a))
  s=s.replace(a,b,1)
 p.write_text(s,encoding='utf-8')
shutil.copyfile(here/'AcademyHome.java',java/'AcademyHome.java')
patch(java/'BrandHome.java',[
 ('.setWeight(bold?700:400).build()',".setFontVariationSettings(\"'wght' \"+(bold?720:450)).setWeight(bold?720:450).build()")
])
patch(java/'MainActivity.java',[
 ('        else if(screen.equals("home"))academyHome.home();','        else if(screen.equals("home"))academyHome.home();\n        else if(screen.equals("study-path"))academyHome.path();'),
 ('screen=i==0?"home":i==1?"levels":i==2?"list:استماع":i==3?"library":"notes";paint();','screen=i==0?"home":i==1?"study-path":i==2?"list:استماع":i==3?"library":"notes";paint();'),
 ('nav(0,"الرئيسية","home");nav(1,"الدروس","book");','nav(0,"الرئيسية","home");nav(1,"مساري","book");'),
 ('if(cmd.startsWith("level:")){level=cmd.substring(6);put("level",level);open("list:درس");return;}','if(cmd.startsWith("level:")){level=cmd.substring(6);put("level",level);open("study-path");return;}'),
 ('paper=nightMode?0xff171b2b:0xfffff4e8;','paper=nightMode?0xff171b2b:0xfff5f6f3;'),
 ('v.setTypeface(design.font(german||!isArabic(value),bold));','v.setTypeface(design.font(german||!isArabic(value),bold));\n        v.setIncludeFontPadding(false);v.setLineSpacing(dp(1),1.08f);'),
 ('c.setPadding(dp(2),dp(7),dp(2),dp(6));c.setMinHeight(dp(44));c.setBackground(selected?bg(0xff283869,15):null);','c.setIncludeFontPadding(false);c.setPadding(dp(2),dp(8),dp(2),dp(7));c.setMinHeight(dp(48));c.setBackground(selected?bg(nightMode?0xff394b6c:0xff283869,15):null);'),
 ('        if(!trail.isEmpty()){\n            LinearLayout h=stack(0);add(body,h,0);\n            TextView logo=label("خطوة",22,ink,true,false);share(h,logo);','        if(!trail.isEmpty()){\n            LinearLayout h=stack(0);add(body,h,0);\n            TextView logo=label(screen.startsWith("unit-")?"مسار "+level:"خطوة",17,ink,true,false);share(h,logo);'),
 ('        if(!unit||tab.equals("القراءة"))banner(body,meta[3],172);','        if(!unit||tab.equals("القراءة"))banner(body,meta[3],unit?126:172);'),
 ('        link("الكتب","١١ كتابًا للقراءة دون إنترنت","go:books","art/F32.webp");','        link("الكتب","كتب وأوراق عمل للقراءة دون إنترنت","go:books","art/F32.webp");')
])
patch(java/'NativeShell.java',[
 ('        a.title("كل الأدوات");','        a.title("كل الأدوات");\n        a.design.wide("مسار الدروس","تقدّمك والدروس بالترتيب","book","go:study-path",false);\n        a.design.wide("المصادر وخطة 30 جلسة","مواد خارجية وخطة يومية","calendar","teaching:library",false);')
])
patch(java/'Academy.java',[('actions/workflows/build-v200.yml','actions/workflows/build-v201.yml')])
patch(root/'Android/app/build.gradle',[('versionCode 27','versionCode 28'),('versionName "20.0"','versionName "20.1"')])
(root/'Android/app/src/main/res/drawable/kh201_map.xml').write_text('''<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="24dp" android:height="24dp" android:viewportWidth="24" android:viewportHeight="24">
<path android:strokeColor="#000000" android:strokeWidth="1.8" android:strokeLineCap="round" android:strokeLineJoin="round" android:fillColor="#00000000" android:pathData="M12,8 L12,5 M8,11 L5,7 M16,11 L19,7 M8,14 L5,18 M16,14 L19,18 M9,8 H15 Q17,8 17,10 V14 Q17,16 15,16 H9 Q7,16 7,14 V10 Q7,8 9,8 Z M10,2 H14 V5 H10 Z M2,4 H6 V7 H2 Z M18,4 H22 V7 H18 Z M2,18 H6 V22 H2 Z M18,18 H22 V22 H18 Z"/>
</vector>''',encoding='utf-8')
p=root/'README.md';p.write_text('# خطوة 20.1 — Study-first UI\nواجهة رئيسية محسّنة وفق لقطة 20.0 من الهاتف، ومسار دراسي حقيقي بالدروس الأصلية وحالات الإنجاز، وضبط محور وزن الخط العربي والألماني. لا حذف للمواد ولا ادعاء اختبار بصري قبل تشغيل التطبيق.\n\n'+p.read_text(),encoding='utf-8')
allowed={'Android/app/src/main/java/app/khutwa/deutsch/lernen/'+n for n in ['AcademyHome.java','BrandHome.java','MainActivity.java','NativeShell.java','Academy.java']}|{'Android/app/build.gradle','README.md'}
for path,h in before.items():
 f=root/path;assert f.is_file(),path
 if path not in allowed:assert hashlib.sha256(f.read_bytes()).hexdigest()==h,path
print('PASS: previous 20.0 resources and learning records retained, redesigned native home and study path integrated.')
