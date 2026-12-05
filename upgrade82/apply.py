from pathlib import Path
import hashlib, shutil, sys
root=Path(sys.argv[1]).resolve(); here=Path(__file__).resolve().parent
before={p.relative_to(root).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in root.rglob('*') if p.is_file()}
java=root/'Android/app/src/main/java/app/khutwa/deutsch/lernen'
p=java/'MainActivity.java';s=p.read_text(encoding='utf-8')
def change(old,new):
 global s
 assert s.count(old)==1,(old,s.count(old))
 s=s.replace(old,new,1)
change('    final Academy academy=new Academy(this);','    final Academy academy=new Academy(this);\n    final BrandHome design=new BrandHome(this);')
start=s.index('        LinearLayout h=stack(0);',s.index('    void home() throws IOException{'))
end=s.index('        heading("هدفك اليومي");',start)
s=s[:start]+'        design.dashboard();\n\n'+s[end:]
# Match the visual concept throughout the app, with legibility in both themes.
change('if(col==white)fill=nightMode?0x24ffffff:0xbdffffff;','if(col==white)fill=nightMode?0xff173846:0xffd7eef0;')
change('else if(col==lavender)fill=nightMode?0x20ffffff:0xd4edf0ef;','else if(col==lavender)fill=nightMode?0xff254b55:0xffe5f5f5;')
change('col==white?(nightMode?0x32ffffff:0xfaffffff):fill','col==white?(nightMode?0xff28535e:0xfff4fdfd):fill')
change('new int[]{nightMode?0xff0b1f33:0xffe3f4f2,nightMode?0xff123d4b:0xfff8faf6,nightMode?0xff0b1f33:0xffe2f2ed}','new int[]{nightMode?0xff0b1f33:0xffb6e0e4,nightMode?0xff123d4b:0xffe2f5f6,nightMode?0xff0b1f33:0xffb6dfe4}')
change('c.setPadding(dp(2),dp(5),dp(2),dp(5));c.setSelected(selected);symbol(c,name,fg,true);share(dock,c);','c.setPadding(dp(2),dp(7),dp(2),dp(6));c.setMinHeight(dp(49));c.setBackground(selected?bg(brand,15):null);c.setElevation(0);c.setSelected(selected);symbol(c,name,fg,true);share(dock,c);')
change('dock.setBackground(bg(white,28));','dock.setBackground(design.gradient(nightMode?new int[]{0xff21434f,0xff143541}:new int[]{0xfff9ffff,0xffe3f3f4},22,0x99ffffff));')
change('dock.setPadding(dp(5),dp(5),dp(5),dp(7));','dock.setPadding(dp(5),dp(5),dp(5),dp(5));')
p.write_text(s,encoding='utf-8');shutil.copyfile(here/'BrandHome.java',java/'BrandHome.java')
# Make the studio faithful to the reference without fake waveforms or scores.
v=java/'V7Studio.java';t=v.read_text(encoding='utf-8')
start=t.index('    void recordPage()');end=t.index('    void stopRecording()',start)
t=t[:start]+'''    void recordPage() throws IOException{
        int i=ref();String[] q=a.load("echo").get(i);
        a.title("استوديو النطق");
        note("استمع إلى المرجع ثم سجّل صوتك وقارن التسجيلين.");
        LinearLayout tabs=a.row();a.chip(tabs,"التدريب","go:v7-record",true);a.chip(tabs,"مكتبة النطق","go:v7-audio",false);a.chip(tabs,"الأصوات","go:sound-contrast",false);
        LinearLayout c=a.design.panel(a.body,false,10);
        a.line(c,"تدرّب الآن · "+(i+1)+" / 27",13,a.dim,true,false);
        TextView word=a.label(q[1],27,a.ink,true,true);word.setGravity(17);a.add(c,word,8);
        TextView ar=a.label(q[2],17,a.dim,false,false);ar.setGravity(17);a.add(c,ar,4);
        LinearLayout bar=a.stack(0);a.chip(bar,"السابق","v7:ref:-1",false);a.chip(bar,"التالي","v7:ref:1",false);a.add(c,bar,8);
        LinearLayout ref=a.design.panel(a.body,false,9);
        a.line(ref,"النطق المرجعي",15,a.ink,true,false);
        a.design.button(ref,"▶  استمع إلى المرجع","play:"+q[3],true);
        LinearLayout capture=a.design.panel(a.body,true,9);capture.setGravity(17);
        TextView mic=a.control("", "v7:record",a.brand,a.white,18);mic.setBackground(a.design.gradient(new int[]{0xff0ca9a9,0xff006366},42,0xffefffff));mic.setMinHeight(a.dp(76));mic.setElevation(a.dp(4));a.symbol(mic,"mic",a.white,false);
        mic.setContentDescription(recorder==null?"ابدأ التسجيل":"إيقاف وحفظ التسجيل");
        LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(a.dp(76),a.dp(76));lp.gravity=17;lp.topMargin=a.dp(8);capture.addView(mic,lp);
        TextView state=a.label(recorder==null?"اضغط للتسجيل · حتى 30 ثانية":"جارٍ التسجيل · اضغط للإيقاف",15,a.ink,true,false);state.setGravity(17);a.add(capture,state,8);
        LinearLayout comp=a.design.panel(a.body,false,9);a.line(comp,"مقارنة النطق",18,a.ink,true,false);
        a.design.button(comp,"المرجع البشري","play:"+q[3],false);
        if(recordedIndex==i&&recording!=null&&recording.exists()){a.design.button(comp,"استمع إلى تسجيلك","v7:play",true);btn(comp,"حذف التسجيل","v7:delete");}
        else a.line(comp,"سجّل صوتك لإتاحة المقارنة.",14,a.dim,false,false);
        btn(a.body,"تدريب تطابق الكلمات","v7:echo");
        note("المقارنة سمعية؛ لا تُعرض نسبة دقة نطق غير مقاسة. التسجيل مؤقت ومحلي.");
    }
'''+t[end:]
v.write_text(t,encoding='utf-8')
# Give Academy and resources the same visual components and keep previous actions.
p=java/'Academy.java';t=p.read_text(encoding='utf-8')
t=t.replace('LinearLayout c=a.card(a.mint);a.line(c,"مسارك الموسّع','LinearLayout c=a.design.panel(a.body,false,10);a.line(c,"مسارك الموسّع',1)
t=t.replace('for(int i=0;i<kinds.length;i++)btn(a.body,titles[i],"academy:kind:"+kinds[i]);','LinearLayout r=a.row();a.design.tile(r,"الدروس","شرح وتمارين","cap","academy:kind:lesson",false);a.design.tile(r,"القواعد","أمثلة وتطبيق","notebook","academy:kind:grammar",true);r=a.row();a.design.tile(r,"القصص","قراءة واستيعاب","book","academy:kind:story",false);a.design.tile(r,"العمل والجامعة","قراءات متدرجة","library","academy:kind:article",false);')
t=t.replace('a.title("مركز الموارد");','a.title("مركز الموارد والتنزيلات");\n        a.design.wide("الكتب والقصص","المحتوى المدمج متاح دون إنترنت","book","go:academy-books",false);\n        a.design.wide("مكتبة الصوت البشري","التسجيلات المدمجة والمستوردة","headphones","go:academy-radio",true);')
t=t.replace('actions/workflows/build-v81.yml','actions/workflows/build-v82.yml')
p.write_text(t,encoding='utf-8')
g=root/'Android/app/build.gradle';s=g.read_text();assert 'versionCode 14' in s and 'versionName "8.1"' in s;g.write_text(s.replace('versionCode 14','versionCode 15').replace('versionName "8.1"','versionName "8.2"'))
readme=root/'README.md';readme.write_text('# خطوة 8.2 — إعادة بناء الواجهة الرئيسية واستوديو النطق\nرسم برلين أصلي متجهي مرسوم بالكود، مؤشر تقدم دائري من البيانات الفعلية، بطاقات زجاجية مصغرة ذات وصف، تنقل موحد. لا تغيير في المحتوى التعليمي أو تراخيص الصوتيات. لا درجات نطق أو موجات صوتية وهمية.\n\n'+readme.read_text(),encoding='utf-8')
allowed={'Android/app/src/main/java/app/khutwa/deutsch/lernen/'+x for x in ['MainActivity.java','Academy.java','V7Studio.java']}|{'Android/app/build.gradle','README.md'}
for rel,h in before.items():
 f=root/rel;assert f.is_file(),rel
 if rel not in allowed:assert hashlib.sha256(f.read_bytes()).hexdigest()==h,rel
print('PASS: all 8.1 resources preserved; native visual dashboard and studio applied.')
