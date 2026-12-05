"""Apply additive Khutwa 7 Android changes to the verified 6.4 archive."""
from pathlib import Path
import shutil, sys, hashlib
root=Path(sys.argv[1]).resolve()
here=Path(__file__).resolve().parent
java=root/'Android/app/src/main/java/app/khutwa/deutsch/lernen'
p=java/'MainActivity.java'
before={x.relative_to(root).as_posix():hashlib.sha256(x.read_bytes()).hexdigest() for x in root.rglob('*') if x.is_file()}
s=p.read_text(encoding='utf-8')
def replace(a,b):
 global s
 assert s.count(a)==1, (a,s.count(a))
 s=s.replace(a,b,1)
replace('    LinearLayout root, body, dock;', '    final V7Studio v7=new V7Studio(this);\n    LinearLayout root, body, dock;')
replace('        if(screen.equals("world"))worlds();','        if(screen.equals("v7")||screen.startsWith("v7-"))v7.page();\n        else if(screen.equals("world"))worlds();')
replace('        moveToStart=true;scroll.post(this);','        moveToStart=true;scroll.post(this);\n        v7.animate();')
replace('        heading("هدفك اليومي");','        v7.homeLink();\n        heading("هدفك اليومي");')
replace('        if(dailyClick(cmd)||nextClick(cmd)||trainingClick(cmd)||cloudClick(cmd)||extraClick(cmd)||studioClick(cmd))return;','        if(v7.click(cmd)||dailyClick(cmd)||nextClick(cmd)||trainingClick(cmd)||cloudClick(cmd)||extraClick(cmd)||studioClick(cmd))return;')
replace('        super.onActivityResult(request,result,data);','        super.onActivityResult(request,result,data);\n        if(v7.activityResult(request,result,data))return;')
replace('    @Override public void onPause(){saveDraft();activePage=false;','    @Override public void onPause(){v7.stopAudio();saveDraft();activePage=false;')
replace('    @Override public void onDestroy(){finishedActivity=true;', '    @Override public void onDestroy(){v7.destroy();finishedActivity=true;')
replace('        title("كل الأدوات");toolsMenu();','        title("كل الأدوات");\n        button(body,"استوديو خطوة 7.0","go:v7",brand,white);toolsMenu();')
# Soft glass highlights, retain the contrast-tested palette and existing day/night setting.
replace('new int[]{nightMode?0xff08111b:0xfff5fbff,nightMode?0xff102233:0xffeef6fb,nightMode?0xff0a1723:0xffedf7f5}', 'new int[]{nightMode?0xff08111b:0xfff5fbff,nightMode?0xff172c43:0xffe8effd,nightMode?0xff0a1723:0xffe5f7f2}')
p.write_text(s,encoding='utf-8')
shutil.copyfile(here/'V7Studio.java',java/'V7Studio.java')
gradle=root/'Android/app/build.gradle'
g=gradle.read_text()
assert 'versionCode 11' in g and 'versionName "6.4"' in g
g=g.replace('versionCode 11','versionCode 12').replace('versionName "6.4"','versionName "7.0"')
g=g.replace('dependencies {','dependencies {\n    implementation "com.google.mlkit:text-recognition:16.0.1"\n    implementation "com.google.mlkit:translate:17.0.3"',1)
gradle.write_text(g)
readme=root/'README.md'
readme.write_text("""# خطوة 7.0 — استوديو التعلم (Android)

تحديث إضافي على 6.4، دون إزالة الشاشات أو بيانات الدروس الأصلية. استوديو جديد: تصحيح محلي ومدرّس الجهاز، تسجيل صوت مؤقت ومقارنة بشرية، مدينة ومهام إضافية، قصص مع كشف الترجمة وحفظ المفردات، OCR محلي وترجمة ألماني–عربي (تنزيل النماذج عبر Wi-Fi)، مؤشرات تدريبية للأسبوع، نجوم أسبوعية، مختبر قواعد يومي، مكتبة تسجيلات بشرية وحركة انتقالية قابلة للإيقاف. ليست مؤشرات الجاهزية أو النطق شهادة رسمية. يبقى iOS دون تغيير في هذا التحديث. النسخة debug مخصصة للتجربة.

"""+readme.read_text(encoding='utf-8'),encoding='utf-8')
changed={'Android/app/src/main/java/app/khutwa/deutsch/lernen/MainActivity.java','Android/app/build.gradle','README.md'}
for rel,digest in before.items():
 f=root/rel
 assert f.is_file(),f
 if rel not in changed:assert hashlib.sha256(f.read_bytes()).hexdigest()==digest,rel
print('PASS: all original files preserved; only Android entry point, Gradle and README modified.')
