from pathlib import Path
import sys,hashlib,shutil
root=Path(sys.argv[1]).resolve();here=Path(__file__).resolve().parent
j=root/'Android/app/src/main/java/app/khutwa/deutsch/lernen'
before={p.relative_to(root).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in root.rglob('*') if p.is_file()}
def patch(p,old,new):
 s=p.read_text();assert s.count(old)==1,(p.name,old,s.count(old));p.write_text(s.replace(old,new,1),encoding='utf-8')
for name in ['RebornHome.java','ReaderActivity.java']:shutil.copyfile(here/name,j/name)
p=j/'MainActivity.java'
patch(p,'final AcademyHome academyHome=new AcademyHome(this);','final AcademyHome academyHome=new AcademyHome(this);\n    final RebornHome reborn=new RebornHome(this);')
patch(p,'else if(screen.equals("humanAudio"))premiumMedia.audio();','else if(screen.equals("humanAudio"))reborn.audio();\n        else if(screen.equals("audio-player"))premiumMedia.audio();')
patch(p,'else if(screen.equals("home"))academyHome.home();','else if(screen.equals("home"))reborn.home();\n        else if(screen.equals("aurora-home"))academyHome.home();')
patch(p,'else if(screen.equals("study-tools"))academyHome.tools();','else if(screen.equals("study-tools"))reborn.tools();\n        else if(screen.equals("aurora-tools"))academyHome.tools();')
patch(p,'else if(screen.equals("humanAudio"))activeTab=2;','else if(screen.equals("humanAudio")||screen.equals("audio-player"))activeTab=2;')
patch(p,'if(!trail.isEmpty()&&!screen.equals("home")&&!screen.startsWith("unit-")){','if(!trail.isEmpty()&&!java.util.Arrays.asList("home","humanAudio","study-path","library","study-tools").contains(screen)&&!screen.startsWith("unit-")){')
patch(p,'root.setBackground(new Aurora.Backdrop(screen.equals("aurora-home")?"home":screen.equals("aurora-tools")?"study-tools":screen,nightMode));','''boolean redesigned=java.util.Arrays.asList("home","humanAudio","study-tools","audio-player","library").contains(screen);
        root.setBackground(redesigned?new GradientDrawable(GradientDrawable.Orientation.TOP_BOTTOM,nightMode?new int[]{0xff0d2135,0xff1c3446}:new int[]{0xfff7f8f6,0xffeaf1f0}):new Aurora.Backdrop(screen,nightMode));''')
patch(p,'boolean darkTop=nightMode||screen.equals("home")||screen.equals("study-tools");','boolean darkTop=nightMode||screen.equals("aurora-home")||screen.equals("aurora-tools");')
patch(p,'int fg=selected?0xffffffff:dim;','int fg=selected?(nightMode?0xffc4eee5:0xff096d67):dim;')
patch(p,'c.setBackground(selected?Aurora.selected(this):null);','c.setBackground(selected?Aurora.gradient(this,nightMode?new int[]{0xff25485a,0xff234657}:new int[]{0xffd5eee6,0xffe2f2eb},15,0):null);')
patch(p,'''            Uri uri=Uri.parse("content://app.khutwa.deutsch.lernen.books/"+cmd.substring(5));
            Intent book=new Intent("android.intent.action.VIEW");book.setDataAndType(uri,"application/pdf");book.addFlags(1);
            startActivity(Intent.createChooser(book,"فتح الكتاب"));return;''','''            String name=cmd.substring(5);
            for(String[] row:load("books"))if(row.length>=2&&row[0].equals("pdf")&&row[1].equals(name)){
                silence();startActivity(new Intent(this,ReaderActivity.class).putExtra("book",name));return;
            }
            toast("الكتاب غير موجود في المكتبة.");return;''')
p=j/'PremiumMedia.java';s=p.read_text();a=s.index('        LinearLayout features=panel(a.body,');b=s.index('        line(a.body,tracks.size()+" تسجيلًا بشريًا',a)
s=s[:a]+'''        line(a.body,"استمع للنص وأخفِ المعنى لتختبر فهمك.",12,muted(),false,false,3);
'''+s[b:];p.write_text(s,encoding='utf-8')
patch(p,'if(!a.screen.equals("humanAudio"))return;','if(!a.screen.equals("audio-player")&&!a.screen.equals("humanAudio"))return;')
patch(p,'line(a.body,"مكتبة خطوة",24,fg(),true,false,0);','line(a.body,"مكتبة خطوة",24,fg(),true,false,0);\n        a.add(a.body,control("الكتب المسموعة · استمع داخل خطوة",()->route("speak22:books"),true),6);')
patch(j/'RebornHome.java','a.add(a.body,btn("كل الأدوات السابقة","go:native-tools",false),10);','a.add(a.body,btn("كل الأدوات السابقة","go:native-tools",false),10);\n   a.add(a.body,btn("الواجهة السابقة والأدوات الموسعة","go:aurora-tools",false),6);\n   a.add(a.body,btn("دليل التدريب الصوتي","go:audio-guide",false),6);')
# Keep the previously working in-app guide accessible as a dedicated route.
patch(j/'MainActivity.java','else if(screen.equals("audio-player"))premiumMedia.audio();','''else if(screen.equals("audio-player"))premiumMedia.audio();
        else if(screen.equals("audio-guide")){
            title("كيف أبدأ التدريب الصوتي؟");
            line(body,"١. استمع: اختر تسجيلًا بشريًا قصيرًا أو كتابًا متاحًا دون إنترنت.\\n\\n٢. شادونق: استخدم سماعات، اختر السرعة، سجّل وقارن صوتك.\\n\\n٣. إملاء: أخفِ النص واكتب ما تسمع.\\n\\n٤. مكالمة تدريبية: وافق قبل استخدام الميكروفون. قد تتصل خدمة الإملاء بالإنترنت. عند غياب النموذج المحلي تُستخدم أسئلة محددة.\\n\\n٥. الدفتر الصوتي: تسجيلاتك تبقى على جهازك ولا يشملها النسخ الاحتياطي السابق.",16,ink,false,false);
            button(body,"ابدأ الاستماع","tab:2",brand,white);
        }''')
patch(j/'ReaderActivity.java','generation++;image.setImageDrawable(null);','generation++;if(image!=null)image.setImageDrawable(null);')
patch(j/'Academy.java','actions/workflows/build-v223.yml','actions/workflows/build-v300.yml')
g=root/'Android/app/build.gradle';patch(g,'versionCode 35','versionCode 36');patch(g,'versionName "22.3"','versionName "30.0"')
m=root/'Android/app/src/main/AndroidManifest.xml';patch(m,'        <activity android:name=".AudiobookActivity"','        <activity android:name=".ReaderActivity" android:exported="false"/>\n        <activity android:name=".AudiobookActivity"')
# Old artwork, all original content, credentials configuration and data keys remain untouched.
allowed={(j/n).relative_to(root).as_posix() for n in ['MainActivity.java','PremiumMedia.java','Academy.java']}|{g.relative_to(root).as_posix(),m.relative_to(root).as_posix()}
for path,h in before.items():
 f=root/path;assert f.is_file(),path
 if path not in allowed:assert hashlib.sha256(f.read_bytes()).hexdigest()==h,path
print('PASS: exact previous educational resources retained; new study-first shell, dedicated audio player and internal offline PDF viewer.')
