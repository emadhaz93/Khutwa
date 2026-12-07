from pathlib import Path
import hashlib,json,shutil,sys,re
root=Path(sys.argv[1]).resolve();here=Path(__file__).resolve().parent
java=root/'Android/app/src/main/java/app/khutwa/deutsch/lernen';res=root/'Android/app/src/main/res';data=root/'Shared/data'
before={p.relative_to(root).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in root.rglob('*') if p.is_file()}
def patch(p,changes):
 s=p.read_text()
 for a,b in changes:
  assert s.count(a)==1,(p.name,a,s.count(a))
  s=s.replace(a,b,1)
 p.write_text(s,encoding='utf-8')
for n in ['AcademyHome.java','Aurora.java','MemoryMapDiagram.kt']:shutil.copyfile(here/n,java/n)
icons={
'home':'M3,10 L12,3 L21,10 M5,9 V21 H10 V15 H14 V21 H19 V9',
'path':'M3,21 H21 M5,17 V12 H8 V17 Z M11,17 V8 H14 V17 Z M17,17 V3 H20 V17 Z',
'book':'M12,5 Q7,2 3,4 V19 Q7,17 12,20 Q17,17 21,19 V4 Q17,2 12,5 Z M12,5 V20',
'library':'M3,4 H8 V21 H3 Z M10,4 H14 V21 H10 Z M16,5 L19,4 L23,19 L20,20 Z',
'grid':'M3,3 H10 V10 H3 Z M14,3 H21 V10 H14 Z M3,14 H10 V21 H3 Z M14,14 H21 V21 H14 Z',
'headphones':'M3,13 V11 A9,9 0,0 1,21 11 V13 M3,13 H7 V21 H5 Q3,21 3,19 Z M21,13 H17 V21 H19 Q21,21 21,19 Z',
'map':'M12,8 V5 M8,13 L5,17 M16,13 L19,17 M9,10 A3,3 0,1 0,15 10 A3,3 0,1 0,9 10 M10,2 A2,2 0,1 0,14 2 A2,2 0,1 0,10 2 M2,19 A3,3 0,1 0,8 19 A3,3 0,1 0,2 19 M16,19 A3,3 0,1 0,22 19 A3,3 0,1 0,16 19',
'checklist':'M8,5 H5 Q4,5 4,7 V21 H20 V7 Q20,5 18,5 H16 M8,3 H16 V7 H8 Z M8,13 L11,16 L16,10',
'camera':'M3,6 H7 L9,3 H15 L17,6 H21 V20 H3 Z M8,13 A4,4 0,1 0,16 13 A4,4 0,1 0,8 13',
'mic':'M9,5 Q9,2 12,2 Q15,2 15,5 V12 Q15,15 12,15 Q9,15 9,12 Z M5,11 V12 Q5,19 12,19 Q19,19 19,12 V11 M12,19 V22 M8,22 H16',
'notebook':'M6,3 H18 V7 M18,17 V21 H6 Z M3,7 H7 M3,12 H7 M3,17 H7 M10,16 L11,12 L19,4 L22,7 L14,15 Z',
'calendar':'M4,5 H20 V21 H4 Z M8,2 V8 M16,2 V8 M4,10 H20 M8,14 H10 M14,14 H16 M8,18 H10',
'cap':'M2,8 L12,3 L22,8 L12,13 Z M6,10 V17 Q12,21 18,17 V10 M22,8 V17',
'refresh':'M20,10 A8,8 0,0 0,6 6 L3,9 M3,3 V9 H9 M4,14 A8,8 0,0 0,18 18 L21,15 M21,21 V15 H15',
'search':'M3,10 A7,7 0,1 0,17 10 A7,7 0,1 0,3 10 M15,15 L22,22',
'settings':'M10,3 H14 L15,6 L19,7 L21,11 L19,14 L19,18 L15,21 H9 L5,18 V14 L3,11 L5,7 L9,6 Z M9,12 A3,3 0,1 0,15 12 A3,3 0,1 0,9 12',
'flame':'M12,2 Q14,7 18,10 Q22,15 18,20 Q12,25 6,20 Q1,15 7,9 Q7,13 10,13 Q13,9 12,2 Z M12,14 Q8,18 12,21 Q16,18 12,14 Z',
'target':'M12,3 A9,9 0,1 0,21 12 M12,7 A5,5 0,1 0,17 12 M12,12 L22,2 M17,2 H22 V7',
'chat':'M3,4 H21 V17 H10 L5,21 V17 H3 Z M7,9 H17 M7,13 H14',
'user':'M8,7 A4,4 0,1 0,16 7 A4,4 0,1 0,8 7 M4,21 V19 Q4,13 12,13 Q20,13 20,19 V21',
'briefcase':'M3,7 H21 V21 H3 Z M8,7 V3 H16 V7 M3,13 H21 M10,12 H14 V15 H10 Z',
'flag':'M5,22 V3 M5,4 Q9,1 13,4 Q17,7 21,4 V14 Q17,17 13,14 Q9,11 5,14',
'play':'M6,3 L20,12 L6,21 Z',
'volume':'M3,9 H7 L12,4 V20 L7,15 H3 Z M16,8 Q21,12 16,16 M19,4 Q26,12 19,20',
'pause':'M6,4 H10 V20 H6 Z M14,4 H18 V20 H14 Z',
'send':'M2,3 L22,12 L2,21 L6,12 Z M6,12 H22',
'download':'M12,2 V15 M6,9 L12,15 L18,9 M4,16 V21 H20 V16',
'bot':'M5,7 H19 V20 H5 Z M12,7 V3 M9,11 V14 M15,11 V14 M2,10 V16 M22,10 V16',
'speak':'M9,4 H15 V14 H9 Z M5,11 Q5,19 12,19 Q19,19 19,11 M12,19 V22'
}
for name,path in icons.items():
 (res/'drawable'/('kh21_'+name+'.xml')).write_text('<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="24dp" android:height="24dp" android:viewportWidth="24" android:viewportHeight="24"><path android:fillColor="#00000000" android:strokeColor="#102F54" android:strokeWidth="1.65" android:strokeLineCap="round" android:strokeLineJoin="round" android:pathData="'+path+'"/></vector>',encoding='utf-8')
(res/'drawable/kh21_mark.xml').write_text('''<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="108dp" android:height="108dp" android:viewportWidth="108" android:viewportHeight="108">
<path android:fillColor="#0F2F54" android:pathData="M25,4 H83 Q104,4 104,25 V83 Q104,104 83,104 H25 Q4,104 4,83 V25 Q4,4 25,4 Z"/>
<path android:fillColor="#FFFFFF" android:pathData="M14,65 Q35,55 51,70 V94 Q35,82 14,87 Z M94,65 Q73,55 57,70 V94 Q73,82 94,87 Z"/>
<path android:fillColor="#FBC984" android:pathData="M30,58 V45 H42 V58 Z M47,58 V33 H59 V58 Z M64,58 V20 H76 V58 Z M82,35 V15 H62 V7 H91 V35 Z"/>
</vector>''',encoding='utf-8')
patch(java/'MainActivity.java',[
 ('root.setBackgroundColor(paper);\n        dock.setBackground(design.gradient(nightMode?new int[]{0xff252b40,0xff252b40}:new int[]{0xffffffff,0xffffffff},20,nightMode?0x33ffffff:0x22394e9b));','root.setBackground(new Aurora.Backdrop(screen,nightMode));\n        dock.setBackground(Aurora.glass(this,0xffe7e6f1,23));Aurora.lift(dock,this,5);'),
 ('        root.setSystemUiVisibility(0);\n        getWindow().setStatusBarColor(0xff182949);\n        getWindow().setNavigationBarColor(0xff182949);','''        boolean darkTop=nightMode||screen.equals("home")||screen.equals("study-tools")||screen.startsWith("unit-");
        root.setSystemUiVisibility((darkTop?0:View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR)|(nightMode?0:View.SYSTEM_UI_FLAG_LIGHT_NAVIGATION_BAR));
        getWindow().setStatusBarColor(darkTop?0xff0f2f54:0xffd8e7f3);
        getWindow().setNavigationBarColor(nightMode?0xff172b41:0xffe8e6ef);
        if(android.os.Build.VERSION.SDK_INT>=30&&getWindow().getInsetsController()!=null){
            int flags=android.view.WindowInsetsController.APPEARANCE_LIGHT_STATUS_BARS|android.view.WindowInsetsController.APPEARANCE_LIGHT_NAVIGATION_BARS;
            getWindow().getInsetsController().setSystemBarsAppearance((darkTop?0:android.view.WindowInsetsController.APPEARANCE_LIGHT_STATUS_BARS)|(nightMode?0:android.view.WindowInsetsController.APPEARANCE_LIGHT_NAVIGATION_BARS),flags);
        }'''),
 ('Drawable d=new android.graphics.drawable.BitmapDrawable(getResources(),cachedBitmap("icons/"+name+".png",64)).mutate();','int id=getResources().getIdentifier("kh21_"+name,"drawable",getPackageName());\n            Drawable d=id!=0?getDrawable(id).mutate():new android.graphics.drawable.BitmapDrawable(getResources(),cachedBitmap("icons/"+name+".png",64)).mutate();'),
 ('dp(above?22:19),dp(above?22:19)','dp(above?24:20),dp(above?24:20)'),
 ('c.setBackground(selected?bg(nightMode?0xff394b6c:0xff283869,15):null);','c.setBackground(selected?Aurora.selected(this):null);'),
 ('nav(1,"مساري","book")','nav(1,"مساري","path")'),
 ('if(col==white)fill=nightMode?0xff252b40:0xffffffff;','if(col==white)return Aurora.glass(this,0xffe9edf5,radius);'),
 ('if(col==brand){fill=nightMode?0xff4659a0:0xff394e9b;edge=nightMode?0x55ffffff:0x22ffffff;}','if(col==brand){fill=nightMode?0xff335c78:0xff0f4363;edge=nightMode?0x55ffffff:0x22ffffff;}'),
 ('brand=nightMode?0xffc5ceff:0xff394e9b;','brand=nightMode?0xffb8e4ff:0xff125b72;'),
 ('if(!trail.isEmpty()&&!screen.equals("home")){','if(!trail.isEmpty()&&!screen.equals("home")&&!screen.startsWith("unit-")){'),
 ('        if(!meta[4].isEmpty())line(body,meta[4]+"  ·  "+meta[5],14,brand,true,false);\n        title(meta[1]);\n        if(!meta[2].isEmpty()&&(!screen.startsWith("hear-")||has("transcript/"+screen)))line(body,meta[2],16,dim,false,unit);','''        if(unit){
            LinearLayout h=stack(1);h.setPadding(dp(12),dp(7),dp(12),dp(12));
            h.setBackground(Aurora.gradient(this,new int[]{0xff082d53,0xff176175,0xff194462},22,0xff46748c));
            LinearLayout r=stack(0);TextView back=control("رجوع","back",dark,0xffffffff,12);back.setBackground(Aurora.gradient(this,new int[]{0x55ffffff,0x22ffffff},12,0x55ffffff));r.addView(back,new LinearLayout.LayoutParams(-2,-2));
            TextView mark=label(meta[4]+"  ·  الدرس",12,0xffd3e7ff,true,false);share(r,mark);
            TextView pin=control(has("pin/"+screen)?"✓":"حفظ","pin",dark,0xffffffff,12);pin.setBackground(Aurora.gradient(this,new int[]{0x55ffffff,0x22ffffff},12,0x55ffffff));r.addView(pin,new LinearLayout.LayoutParams(-2,-2));add(h,r,0);
            line(h,meta[1],23,0xffffffff,true,false);line(h,meta[2],14,0xffdbefff,false,true);
            add(body,h,0);
        }else{
            if(!meta[4].isEmpty())line(body,meta[4]+"  ·  "+meta[5],14,brand,true,false);
            title(meta[1]);if(!meta[2].isEmpty()&&(!screen.startsWith("hear-")||has("transcript/"+screen)))line(body,meta[2],16,dim,false,false);
        }'''),
 ('            LinearLayout h2=row();chip(h2,"التدريب","part:التدريب",tab.equals("التدريب"));chip(h2,"المفردات","part:المفردات",tab.equals("المفردات"));','''            LinearLayout h2=row();chip(h2,"التدريب","part:التدريب",tab.equals("التدريب"));chip(h2,"المفردات","part:المفردات",tab.equals("المفردات"));
            button(body,"خريطة ذهنية · افهم وتذكّر",screen.equals("unit-A1-01")?"teaching:map-intro":"teaching:maps",white,ink);'''),
 ('"teaching:learn","teaching:teach","teaching:library","teaching:plan","teaching:maps"','"teaching:learn","teaching:teach","teaching:library","teaching:plan","teaching:maps","teaching:map-intro"')
])
# Keep dark mode text contrast on pastel path highlights and use frosted native controls.
patch(java/'BrandHome.java',[
 ('return gradient(a.nightMode?new int[]{0xff252b40,0xff252b40}:warm?new int[]{0xffffeee0,0xffffeee0}:new int[]{0xffffffff,0xffffffff},radius,a.nightMode?0x33ffffff:0x22394e9b);','return Aurora.glass(a,warm?0xffffe6ce:0xffe3eaf5,radius);')
])
patch(java/'NativeShell.java',[('a.body.setPadding(a.dp(12),a.dp(8),a.dp(12),a.dp(useFixed||a.screen.equals("home")?6:24));','a.body.setPadding(a.dp(12),a.dp(7),a.dp(12),a.dp(useFixed||a.screen.equals("home")?6:20));')])
for n in ['GlobalActivity.kt','SchoolActivity.kt','MasterActivity.kt','ImmersiveActivity.kt','TeachingActivity.kt']:
 p=java/n;s=p.read_text()
 if 'import androidx.compose.foundation.background\n' not in s:s=s.replace('import androidx.compose.foundation.layout.*','import androidx.compose.foundation.layout.*\nimport androidx.compose.foundation.background')
 s=s.replace('Surface(Modifier.fillMaxSize(),color=MaterialTheme.colorScheme.background){','Surface(Modifier.fillMaxSize().background(auroraBackground()),color=Color.Transparent,contentColor=MaterialTheme.colorScheme.onBackground){')
 s=re.sub(r'Card\((?:modifier=)?Modifier\.fillMaxWidth\(\),shape=RoundedCornerShape\((?:18|20)\.dp\),colors=CardDefaults\.cardColors\(containerColor=MaterialTheme\.colorScheme\.surface\)\)\{','AuroraCard{',s)
 s=s.replace('0xFF394E9B','0xFF125B72').replace('0xFFF9F5ED','0xFFF8F6F2').replace('0xFFC5CEFF','0xFFB8E4FF').replace('0xFF171B2B','0xFF13263E')
 p.write_text(s,encoding='utf-8')
patch(java/'TeachingActivity.kt',[
 ('listOf("learn","teach","library","plan","maps")}?: "learn"','listOf("learn","teach","library","plan","maps","map-intro")}?: "learn"'),
 ('var page by rememberSaveable{mutableStateOf(first)}','var page by rememberSaveable{mutableStateOf(if(first=="map-intro")"mapDetail" else first)}'),
 ('var mapId by rememberSaveable{mutableStateOf("map-1")}','var mapId by rememberSaveable{mutableStateOf(if(first=="map-intro")"map-15" else "map-1")}'),
 ('Surface(color=Color(0xFF182949),contentColor=Color.White){','Surface(color=Color(0xFF0F2F54),contentColor=Color.White){'),
 ('Text("14 خريطة ذهنية، أربع نقاط لكل خريطة وأمثلة وأسئلة. اضغط فرعًا لفتح التفاصيل ثم أجب دون الرجوع للشرح.")','Text(maps.size.toString()+" خريطة ذهنية · فروع وأمثلة وأسئلة استرجاع. اضغط فرعًا لفتح التفاصيل.")'),
 ('item{Panel("الخريطة الذهنية"){Text("اضغط على أحد الفروع");MemoryMapDiagram(m,branch){branch=it}','item{Panel("الخريطة الذهنية"){MemoryMapDiagram(m,branch){branch=it};Text("اضغط فرعًا لتوسيع الشرح")'),
 ('                                item{Panel("بطاقات التثبيت"){Text("حاول استرجاع المثال من العنوان ثم اكشفه.");nodes.forEachIndexed{i,n->Link(n.getString("title")){branch=i};if(branch==i){Text(n.getString("explain"));n.getJSONArray("examples").strings().forEach{German(it)}}}}}\n',''),
 ('                                item{Link("العودة"){go(mapReturn)}}','''                                if(m.getString("id")=="map-15")item{Panel("استمع · التحية البشرية"){
                                    German("Guten Morgen, Herr Becker.");Text("تسجيل FSI من المكتبة الأصلية.")
                                    Link(if(playing=="sound/fsi-01-01.mp3")"إيقاف" else "تشغيل التسجيل"){if(playing=="sound/fsi-01-01.mp3")stop()else play("sound/fsi-01-01.mp3")}
                                }}
                                item{Panel("بطاقات التثبيت"){Text("حاول استرجاع المثال من العنوان ثم اكشفه.");nodes.forEachIndexed{i,n->Link(n.getString("title")){branch=i};if(branch==i){Text(n.getString("explain"));n.getJSONArray("examples").strings().forEach{German(it)}}}}}
                                item{Link("العودة"){go(mapReturn)}}'''),
 ('icon={Text(if(page==p)"●" else "○",fontSize=17.sp)}','icon={AuroraIcon(when(p){"learn"->R.drawable.kh21_book;"teach"->R.drawable.kh21_cap;"maps"->R.drawable.kh21_map;"library"->R.drawable.kh21_library;else->R.drawable.kh21_calendar},null,if(page==p)MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.onSurfaceVariant)}')
])
p=data/'studio19/maps.json';old=json.loads(p.read_text());assert len(old)==14
m={'id':'map-15','level':'A1','title':'التعارف','de':'Sich vorstellen','branches':[
 {'title':'التحية','short':'Hallo!','examples':['Hallo! Wie geht es dir?','Guten Tag! Wie geht es Ihnen?'],'explain':'Hallo تحية عامة؛ استخدم Guten Tag في السياق الرسمي. احفظ التحية مع سؤال الحال.'},
 {'title':'الاسم','short':'Ich heiße …','examples':['Ich heiße Samir.','Wie heißen Sie?'],'explain':'Ich heiße + الاسم. مع du نقول Wie heißt du? ومع Sie نقول Wie heißen Sie?'},
 {'title':'العمل','short':'Ich arbeite als …','examples':['Ich arbeite als Lehrer.','Ich arbeite als Verkäuferin.'],'explain':'استخدم als مع المهنة: Ich arbeite als ...؛ عادة دون أداة تعريف في هذا التركيب.'},
 {'title':'الجنسية','short':'Ich komme aus …','examples':['Ich komme aus Jordanien.','Ich komme aus der Schweiz.'],'explain':'لذكر بلد المنشأ استخدم kommen aus. بعض البلدان تأخذ أداة تعريف في حالة Dativ.'},
 {'title':'العمر','short':'Ich bin … Jahre alt.','examples':['Ich bin zwanzig Jahre alt.','Wie alt bist du?'],'explain':'العمر بالألمانية مع sein: Ich bin ... Jahre alt، وليس haben.'}],
 'questions':[{'text':'Ich heiße ___.','options':['Maria','kommt','wohnen'],'answer':0,'why':'بعد Ich heiße يأتي الاسم.'},{'text':'Wie ___ Sie?','options':['heißt','heißen','heiße'],'answer':1,'why':'Sie الرسمية مع heißen.'},{'text':'Ich ___ zwanzig Jahre alt.','options':['habe','komme','bin'],'answer':2,'why':'العمر مع sein: ich bin.'}]}
p.write_text(json.dumps(old+[m],ensure_ascii=False,indent=2),encoding='utf-8');assert json.loads(p.read_text())[:14]==old
patch(java/'Academy.java',[('actions/workflows/build-v202.yml','actions/workflows/build-v210.yml')])
patch(root/'Android/app/build.gradle',[('versionCode 29','versionCode 30'),('versionName "20.2"','versionName "21.0"')])
patch(root/'Android/app/src/main/AndroidManifest.xml',[('android:icon="@drawable/kh20_mark"','android:icon="@drawable/kh21_mark"')])
p=root/'README.md';p.write_text('# خطوة 21.0 — Aurora 2027\\nواجهة أصلية مستوحاة من المرجع المعتمد: تدرجات وإضاءة شبه زجاجية، مجموعة أيقونات متجهية، مسار وحدات، وخريطة تعارف دائرية تفاعلية. بيانات الإنجاز الفعلية فقط. لا مطابقة بكسلية أو ضمان اكتمال كل شاشة قبل الفحص.\\n\\n'.replace('\\n','\n')+p.read_text(),encoding='utf-8')
allowed={'Android/app/src/main/java/app/khutwa/deutsch/lernen/'+n for n in ['AcademyHome.java','MemoryMapDiagram.kt','MainActivity.java','BrandHome.java','NativeShell.java','GlobalActivity.kt','SchoolActivity.kt','MasterActivity.kt','ImmersiveActivity.kt','TeachingActivity.kt','Academy.java']}|{'Android/app/build.gradle','Android/app/src/main/AndroidManifest.xml','Shared/data/studio19/maps.json','README.md'}
for path,h in before.items():
 f=root/path;assert f.is_file(),path
 if path not in allowed:assert hashlib.sha256(f.read_bytes()).hexdigest()==h,path
print('PASS: all previous resources retained; original 14 maps preserved; native Aurora design, 29 vector icons and new introduction map.')
