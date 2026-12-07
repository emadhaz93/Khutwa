from pathlib import Path
import sys,hashlib
root=Path(sys.argv[1]).resolve()
java=root/'Android/app/src/main/java/app/khutwa/deutsch/lernen'
before={p.relative_to(root).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in root.rglob('*') if p.is_file()}
def patch(p,changes):
 s=p.read_text()
 for a,b in changes:
  assert s.count(a)==1,(p.name,a,s.count(a))
  s=s.replace(a,b,1)
 p.write_text(s,encoding='utf-8')
p=java/'AcademyHome.java'
s=p.read_text()
start=s.index('    void home()throws IOException{')
end=s.index('    void path()throws IOException{',start)
s=s[:start]+'''    // The home is deliberately a short decision screen, not a scrolling catalog.
    // ScrollView is retained as a safety fallback for unusually small windows and large fonts.
    void home()throws IOException{
        header();ArrayList<String[]> rows=units();String next=a.next();int complete=a.levelScore("done/",a.level);
        hero(a.lookup(next),complete,rows.size(),next);
        LinearLayout stats=a.stack(0);
        stat(stats,Math.min(a.dailyCount(),a.dailyGoal())+" / "+a.dailyGoal(),"هدف اليوم","go:todayHub",a.nightMode?0xff90ded3:teal);
        stat(stats,String.valueOf(a.due()),"بطاقات للمراجعة","go:review",a.nightMode?0xffffd1a1:0xff956137);
        a.add(a.body,stats,8);
        section("ماذا تريد أن تفعل؟","","");
        LinearLayout r=a.stack(0);
        tile(r,"تعلّم","شرح وتمارين","book","teaching:learn",0xff394e9b,0xffdfe8ff);
        tile(r,"راجع","ثبّت حفظك","map","go:review",0xff5c4798,0xffeae1ff);
        tile(r,"استمع","صوت بشري","headphones","go:humanAudio",0xff087b76,0xffd6f1e9);
        a.add(a.body,r,3);
    }
    void tools()throws IOException{
        line(a.body,"أدوات خطوة",23,a.ink,true,0);
        line(a.body,"اختر ما يناسب هدفك اليوم",13,muted(),false,3);
        section("تعلّم وتمرّن","","");
        LinearLayout r=a.stack(0);
        tile(r,"خرائط ذهنية","افهم وتذكّر","map","teaching:maps",0xff5c4798,0xffeae1ff);
        tile(r,"اختبارات","قياس ومراجعة","calendar","go:exams",0xff956137,0xffffe5cb);
        tile(r,"محادثات","مواقف واقعية","chat","immersion:open",0xff087b76,0xffd6f1e9);a.add(a.body,r,2);
        r=a.stack(0);
        tile(r,"النطق","سجّل وقارن","mic","go:v7-record",0xff087b76,0xffd6f1e9);
        tile(r,"الكاميرا","ترجمة النص","camera","go:v7-camera",0xff394e9b,0xffdfe8ff);
        tile(r,"دفتري","كلمات ويوميات","notebook","go:notes",0xff5c4798,0xffeae1ff);a.add(a.body,r,7);
        section("خطّط ودرّس","","");
        r=a.stack(0);
        tile(r,"درّس","خطط وملفات","cap","teaching:teach",0xff956137,0xffffe5cb);
        tile(r,"خطتي","30 جلسة","calendar","teaching:plan",0xff087b76,0xffd6f1e9);
        tile(r,"المصادر","روابط التعلم","library","teaching:library",0xff394e9b,0xffdfe8ff);a.add(a.body,r,2);
        a.add(a.body,button("جميع المراكز والأدوات السابقة","go:native-tools",surface(),a.ink),9);
        a.add(a.body,button("الإعدادات والخصوصية والنسخ الاحتياطي","go:options",surface(),a.ink),6);
    }
''' +s[end:]
p.write_text(s,encoding='utf-8')
patch(p,[
 ('b.setMinHeight(a.dp(46));','b.setMinHeight(a.dp(48));'),
 ('line(words,"خطوة",23,a.ink,true,0);line(words,"KHUTWA ACADEMY",10,muted(),true,1);','line(words,"خطوة",21,a.ink,true,0);line(words,"KHUTWA ACADEMY",9,muted(),true,0);'),
 ('a.add(a.body,card,12);','a.add(a.body,card,8);'),
 ('TextView counter=text(complete+" / "+total,12,0xffffd4a0,true);','TextView counter=text(complete+" / "+total,12,0xffffd4a0,true);counter.setTextDirection(View.TEXT_DIRECTION_LTR);counter.setContentDescription(complete+" من "+total+" درسًا");'),
 ('line(copy,lesson==null?"مسار التعلم":lesson[2],24,0xffffffff,true,0);','line(copy,lesson==null?"مسار التعلم":lesson[2],22,0xffffffff,true,0);'),
 ('new LinearLayout.LayoutParams(a.dp(102),a.dp(96))','new LinearLayout.LayoutParams(a.dp(76),a.dp(70))'),
 ('a.add(card,content,9);','a.add(card,content,6);'),
 ('a.add(card,bar,8);','a.add(card,bar,4);'),
 ('a.add(card,play,8);','a.add(card,play,5);'),
 ('line(b,number,22,tint,true,0);','TextView value=text(number,20,tint,true);value.setTextDirection(View.TEXT_DIRECTION_LTR);a.add(b,value,0);'),
 ('b.setMinimumHeight(a.dp(69));','b.setMinimumHeight(a.dp(64));'),
 ('line(b,title,15,a.ink,true,6);line(b,sub,11,muted(),false,2);','line(b,title,14,a.ink,true,4);line(b,sub,11,muted(),false,1);')
])
patch(java/'MainActivity.java',[
 ('nav(3,"المكتبة","library");nav(4,"دفتري","notebook");','nav(3,"المكتبة","library");nav(4,"الأدوات","grid");'),
 ('else if(screen.equals("study-path"))academyHome.path();','else if(screen.equals("study-path"))academyHome.path();\n        else if(screen.equals("study-tools"))academyHome.tools();'),
 ('screen=i==0?"home":i==1?"study-path":i==2?"list:استماع":i==3?"library":"notes";paint();','screen=i==0?"home":i==1?"study-path":i==2?"humanAudio":i==3?"library":"study-tools";paint();'),
 ('boolean selected=activeTab==index;','boolean selected=activeTab==index;'),
 ('        theme();nativeShell.beforePaint();body.removeAllViews();input=null;typingKey="";playback=null;nativeShell.tabs();','''        // Keep the selected destination synchronized with the actual top-level page.
        if(screen.equals("home"))activeTab=0;
        else if(screen.equals("study-path"))activeTab=1;
        else if(screen.equals("humanAudio"))activeTab=2;
        else if(screen.equals("library"))activeTab=3;
        else if(screen.equals("study-tools"))activeTab=4;
        theme();nativeShell.beforePaint();body.removeAllViews();input=null;typingKey="";playback=null;nativeShell.tabs();'''),
 ('if(!trail.isEmpty()){\n            LinearLayout h=stack(0);','if(!trail.isEmpty()&&!screen.equals("home")){\n            LinearLayout h=stack(0);')
])
# Compact default home, with scrolling still enabled when actual measured content exceeds viewport.
patch(java/'NativeShell.java',[
 ('a.body.setPadding(a.dp(12),a.dp(8),a.dp(12),a.dp(useFixed?6:24));','a.body.setPadding(a.dp(12),a.dp(8),a.dp(12),a.dp(useFixed||a.screen.equals("home")?6:24));'),
 ('        a.title("كل الأدوات");','        a.title("كل الأدوات");\n        a.design.wide("دفتري","كلمات محفوظة وإنجازات","notebook","go:notes",false);\n        a.design.wide("مركز أدوات خطوة","الاختصارات المنظمة","grid","tab:4",false);')
])
patch(java/'Academy.java',[('actions/workflows/build-v201.yml','actions/workflows/build-v202.yml')])
patch(root/'Android/app/build.gradle',[('versionCode 28','versionCode 29'),('versionName "20.1"','versionName "20.2"')])
p=root/'README.md';p.write_text('# خطوة 20.2 — Compact Home & Navigation\\nالرئيسية للدرس التالي والهدف والمراجعة وثلاثة اختصارات فقط. المسار والاستماع والمكتبة والأدوات وجهات مستقلة، والدفتَر وجميع الأدوات القديمة متاحة من الأدوات. التمرير متاح عند ضرورة حجم الشاشة أو تكبير الخط؛ لا قص للمحتوى. لا تغيير في المواد التعليمية.\\n\\n'.replace('\\n','\n')+p.read_text(),encoding='utf-8')
allowed={'Android/app/src/main/java/app/khutwa/deutsch/lernen/'+n for n in ['AcademyHome.java','MainActivity.java','NativeShell.java','Academy.java']}|{'Android/app/build.gradle','README.md'}
for path,h in before.items():
 f=root/path;assert f.is_file(),path
 if path not in allowed:assert hashlib.sha256(f.read_bytes()).hexdigest()==h,path
print('PASS: original 20.1 resources retained byte-for-byte; compact home and separate destinations integrated.')
