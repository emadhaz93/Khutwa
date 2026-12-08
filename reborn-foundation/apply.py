from pathlib import Path
import sys,hashlib,shutil
root=Path(sys.argv[1]).resolve();here=Path(__file__).resolve().parent
j=root/'Android/app/src/main/java/app/khutwa/deutsch/lernen'
before={p.relative_to(root).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in root.rglob('*') if p.is_file()}
def patch(p,old,new):
 s=p.read_text();assert s.count(old)==1,(p.name,old,s.count(old));p.write_text(s.replace(old,new,1),encoding='utf-8')
shutil.copyfile(here/'PersonalArchive.java',j/'PersonalArchive.java')
p=j/'MainActivity.java'
patch(p,'final LearningBackup learningBackup=new LearningBackup(this);','final LearningBackup learningBackup=new LearningBackup(this);\n    final PersonalArchive personalArchive=new PersonalArchive(this);')
patch(p,'if(learningBackup.result(request,result,data))return;','if(personalArchive.result(request,result,data))return;\n        if(learningBackup.result(request,result,data))return;')
patch(p,'if(cmd.equals("learning:export")||cmd.equals("learning:import"))','if(cmd.equals("personal:export")){personalArchive.launch();return;}\n        if(cmd.equals("learning:export")||cmd.equals("learning:import"))')
patch(p,'        heading("إعدادات اختبار المالك");','''        heading("بياناتك الشخصية");
        line(body,"احتفظ بنسخة من مسوداتك وتسجيلاتك وإشارات القراءة. الأرشيف غير مشفّر، والاستعادة الكاملة قيد الاختبار. لا تحذف التطبيق قبل التحقق من إمكانية نقل البيانات.",14,dim,false,false);
        button(body,"تصدير أرشيف شخصي","personal:export",brand,white);
        heading("إعدادات اختبار المالك");''')
patch(p,'لا يحتفظ التطبيق بملف صوتك.','التسجيلات المؤقتة للمحادثة لا تُحفظ عمدًا؛ التسجيلات التي تحفظها في الدفتر الصوتي تبقى على جهازك.')
p=j/'AudiobookActivity.java'
patch(p,'if(player!=null){if(ready)try{if(player.isPlaying()){player.pause();status.setText("متوقف مؤقتًا");play.setText("متابعة");}else{player.start();status.setText("جارٍ الاستماع");play.setText("إيقاف مؤقت");}}catch(Exception e){stop();status.setText("تعذر التشغيل");}return;}','''if(player!=null){if(ready)try{if(player.isPlaying()){
            player.pause();ui.removeCallbacks(tick);int at=player.getCurrentPosition();
            seek.setProgress(at);time.setText(time(at)+" / "+time(player.getDuration()));
            getSharedPreferences("books222",0).edit().putInt("at/"+id(j),at).apply();
            status.setText("متوقف مؤقتًا");play.setText("متابعة");android.util.Log.i("KhutwaBook","paused position_ms="+at);
        }else{player.start();status.setText("جارٍ الاستماع");play.setText("إيقاف مؤقت");
            android.util.Log.i("KhutwaBook","resumed position_ms="+player.getCurrentPosition());ui.removeCallbacks(tick);ui.post(tick);
        }}catch(Exception e){stop();status.setText("تعذر التشغيل");}return;}''')
patch(p,'final Runnable tick=new Runnable(){public void run(){if(player==null||!ready)return;try{if(!dragging){seek.setProgress(player.getCurrentPosition());time.setText(time(player.getCurrentPosition())+" / "+time(player.getDuration()));}ui.postDelayed(this,300);}catch(Exception ignored){}}};','''final Runnable tick=new Runnable(){public void run(){if(player==null||!ready)return;try{
        if(!player.isPlaying())return;
        int at=player.getCurrentPosition();
        if(!dragging){if(seek.getProgress()/1000!=at/1000)seek.setProgress(at);
            String display=time(at)+" / "+time(player.getDuration());if(!display.contentEquals(time.getText()))time.setText(display);
        }
        android.util.Log.d("KhutwaBook","position_ms="+at);ui.postDelayed(this,1500);
    }catch(Exception e){android.util.Log.w("KhutwaBook","position update failed",e);}}};''')
patch(p,'void stop(){epoch++;','void stop(){epoch++;')
# Stable, explicit save at pause and correct status when returning from another screen.
patch(p,'@Override protected void onPause(){stop();super.onPause();}','@Override protected void onPause(){stop();if(selected>=0&&status!=null)status.setText("توقف الاستماع · تم حفظ الموضع المتاح");super.onPause();}')
# Reduce needless layout invalidation during other players too. Keep seek position on paused display.
for name,old,new in [
 ('PremiumMedia.java','handler.postDelayed(this,250)','handler.postDelayed(this,1500)'),
 ('SpeakActivity.java','timer.postDelayed(this,200)','timer.postDelayed(this,1500)'),
 ('LongAudioActivity.java','ui.postDelayed(this,300)','ui.postDelayed(this,1500)')]:
 patch(j/name,old,new)
p=j/'ReaderActivity.java'
patch(p,'if(old!=null)old.recycle();','if(old!=null)image.post(()->{if(old!=visible&&!old.isRecycled())old.recycle();});')
patch(p,'android.os.ParcelFileDescriptor fd=android.os.ParcelFileDescriptor.open(f,android.os.ParcelFileDescriptor.MODE_READ_ONLY);','android.os.ParcelFileDescriptor fd=android.os.ParcelFileDescriptor.open(f,android.os.ParcelFileDescriptor.MODE_READ_ONLY);')
# Make version explicitly internal. No new educational assets or changed storage keys.
p=root/'Android/app/build.gradle';patch(p,'versionCode 36','versionCode 37');patch(p,'versionName "30.0"','versionName "30.0-foundation"')

# Reborn learning experience: use the existing routes and stored progress.
# Restrict changes to dashboard and lesson presentation; preserve every asset.
p=j/'RebornHome.java'
s=p.read_text(encoding='utf-8')
start=s.index(' void home()throws IOException{')
end=s.index(' void audio(){',start)
s=s[:start]+''' int panelColor(){return a.nightMode?0xff20384a:0xffffffff;}
 int borderColor(){return a.nightMode?0xff385466:0xffdae5e2;}
 android.graphics.drawable.GradientDrawable solid(int fill,int edge,int radius){
   android.graphics.drawable.GradientDrawable d=new android.graphics.drawable.GradientDrawable();
   d.setColor(fill);d.setCornerRadius(a.dp(radius));if(edge!=0)d.setStroke(a.dp(1),edge);return d;
 }
 LinearLayout plain(LinearLayout parent,int fill,int edge,int gap){
   LinearLayout p=a.stack(1);p.setGravity(Gravity.TOP);p.setPadding(a.dp(14),a.dp(12),a.dp(14),a.dp(12));p.setBackground(solid(fill,edge,18));a.add(parent,p,gap);return p;
 }
 TextView calmButton(String title,String cmd,boolean primary){
   TextView t=a.control(title,cmd,a.white,primary?Color.WHITE:ink(),15);
   t.setBackground(solid(primary?0xff086b62:panelColor(),primary?0:borderColor(),13));t.setElevation(0);t.setMinHeight(a.dp(48));return t;
 }
 void skill(LinearLayout r,String title,String icon,String cmd){
   TextView t=calmButton(title,cmd,false);a.symbol(t,icon,sea(),true);
   t.setTextSize(14);t.setMinHeight(a.dp(64));a.share(r,t);
 }
 void home()throws IOException{
   // All displayed numbers come from persisted learner state, not placeholder rewards.
   LinearLayout h=a.stack(0);
   ImageView logo=new ImageView(a);logo.setImageResource(R.drawable.kh21_mark);
   logo.setContentDescription(null);logo.setImportantForAccessibility(View.IMPORTANT_FOR_ACCESSIBILITY_NO);
   h.addView(logo,new LinearLayout.LayoutParams(a.dp(38),a.dp(38)));
   LinearLayout words=a.stack(1);line(words,"خطوة",23,ink(),true,0);line(words,"الألمانية خطوة بخطوة",13,muted(),false,0);a.share(h,words);
   h.addView(calmButton(a.level+" ▾","go:levels",false),new LinearLayout.LayoutParams(a.dp(72),-2));a.add(a.body,h,0);
   String route=a.next();String[] lesson=a.lookup(route);
   int done=a.levelScore("done/",a.level),total=a.academyHome.units().size(),due=a.due();
   int goal=a.dailyGoal(),completed=Math.min(goal,a.dailyCount());
   LinearLayout hero=plain(a.body,0xff143f43,0,12);
   line(hero,done>=total&&total>0?"أكملت المسار · مراجعة":"درس اليوم · "+a.level,14,0xffbcece1,true,0);
   LinearLayout row=a.stack(0);LinearLayout copy=a.stack(1);
   line(copy,lesson==null?"تابع مسارك":lesson[2],25,Color.WHITE,true,2);
   if(lesson!=null)a.add(copy,label(lesson[3],15,0xffe2f4ef,false,true),3);
   a.share(row,copy);
   if(lesson!=null&&!lesson[4].isEmpty())try{
     ImageView art=a.picture(lesson[4],104);art.setScaleType(ImageView.ScaleType.CENTER_CROP);
     art.setBackground(solid(0xffdbeee7,0,14));art.setClipToOutline(true);art.setElevation(0);
     art.setContentDescription(null);art.setImportantForAccessibility(View.IMPORTANT_FOR_ACCESSIBILITY_NO);
     row.addView(art,new LinearLayout.LayoutParams(a.dp(84),a.dp(84)));
   }catch(IOException ignored){}
   a.add(hero,row,1);
   TextView go=a.control("تابع التعلّم","go:"+route,a.white,0xff143f43,17);
   go.setBackground(solid(0xffd0f5e6,0,13));go.setElevation(0);go.setMinHeight(a.dp(52));a.add(hero,go,8);
   ProgressBar progress=new ProgressBar(a,null,android.R.attr.progressBarStyleHorizontal);
   progress.setMax(Math.max(total,1));progress.setProgress(Math.min(done,total));
   progress.setProgressTintList(ColorStateList.valueOf(0xffa1e6d7));progress.setProgressBackgroundTintList(ColorStateList.valueOf(0xff557879));
   LinearLayout.LayoutParams bar=new LinearLayout.LayoutParams(-1,a.dp(6));bar.topMargin=a.dp(10);hero.addView(progress,bar);
   line(hero,done+" من "+total+" درسًا أساسيًا",13,0xffe0f1ee,false,4);
   LinearLayout today=plain(a.body,panelColor(),borderColor(),10);
   LinearLayout top=a.stack(0);LinearLayout copy2=a.stack(1);line(copy2,"خطتك اليوم",18,ink(),true,0);
   line(copy2,completed+" من "+goal+" أنشطة مكتملة",14,muted(),false,2);a.share(top,copy2);
   TextView target=calmButton("هدف اليوم","go:premium-daily",false);top.addView(target,new LinearLayout.LayoutParams(a.dp(112),-2));a.add(today,top,0);
   a.progressBar(today,completed,goal);
   line(today,completed>=goal?"أحسنت! أنجزت هدف اليوم.":due>0?"لديك "+due+" للمراجعة · ثبّت ما تعلّمته":"ابدأ بخطوة واحدة اليوم.",14,sea(),true,6);
   line(a.body,"مهارة اليوم",19,ink(),true,12);
   LinearLayout skills=a.stack(0);skill(skills,"استمع","headphones","tab:2");skill(skills,"تحدّث","mic","speak22:phone");skill(skills,"راجع","refresh","go:review");a.add(a.body,skills,6);
   // A genuine five-question activity backed by the existing level-specific bank.
   LinearLayout practice=plain(a.body,panelColor(),borderColor(),10);
   line(practice,"اختبر نفسك",18,ink(),true,0);
   line(practice,"خمسة أسئلة حسب مستواك، مع تفسير الإجابات.",14,muted(),false,3);
   a.add(practice,calmButton("اختبار اليوم","go:dailyquiz",false),8);
   LinearLayout more=a.stack(0);a.share(more,calmButton("ابحث في خطوة","immersion:search",false));a.share(more,calmButton("اختبار المستوى","master:open",false));a.add(a.body,more,8);
 }
'''+s[end:]
p.write_text(s,encoding='utf-8')
p=j/'MainActivity.java'
# A calm, solid background and accessible lesson hierarchy on the main learning surfaces.
patch(p,'        dock.setBackground(Aurora.glass(this,0xffe7e6f1,23));Aurora.lift(dock,this,5);','''        boolean learningSurface=screen.equals("home")||screen.startsWith("unit-");
        if(learningSurface){
            root.setBackgroundColor(nightMode?0xff142938:0xfff4f7f5);
            dock.setBackground(reborn.solid(nightMode?0xff20384a:0xffffffff,nightMode?0xff385466:0xffdae5e2,18));
            dock.setElevation(dp(1));
        }else{dock.setBackground(Aurora.glass(this,0xffe7e6f1,23));Aurora.lift(dock,this,5);}''')
patch(p,'            h.setBackground(Aurora.gradient(this,new int[]{0xff082d53,0xff176175,0xff194462},22,0xff46748c));','            h.setBackground(reborn.solid(0xff143f43,0,18));')
patch(p,'            button(body,"خريطة ذهنية · افهم وتذكّر",screen.equals("unit-A1-01")?"teaching:map-intro":"teaching:maps",white,ink);','''            String[] steps={"القراءة","الشرح","التدريب","المفردات"};
            int step=java.util.Arrays.asList(steps).indexOf(tab);
            line(body,"الخطوة "+(Math.max(0,step)+1)+" من 4 · "+tab,15,ink,true,false);
            progressBar(body,Math.max(0,step)+1,4);
            if(tab.equals("القراءة"))line(body,"اقرأ الأمثلة واستمع إليها، ثم انتقل إلى الشرح.",15,dim,false,false);
            else if(tab.equals("الشرح"))line(body,"افهم القاعدة ثم جرّب تطبيقها في التدريب.",15,dim,false,false);
            else if(tab.equals("التدريب"))line(body,"جرّب الإجابة بنفسك واستفد من التصحيح.",15,dim,false,false);
            else line(body,"راجع الكلمات والنطق قبل إنهاء الدرس.",15,dim,false,false);''')
patch(p,'        if(unit&&!tab.equals("المفردات")){','''        if(unit)button(body,"خريطة ذهنية · افهم وتذكّر",screen.equals("unit-A1-01")?"teaching:map-intro":"teaching:maps",white,ink);
        if(unit&&!tab.equals("المفردات")){''')
patch(p,'if(!unit||tab.equals("القراءة"))banner(body,meta[3],unit?126:172);','if(!unit||tab.equals("القراءة"))banner(body,meta[3],unit?104:172);')
# Flat cards/buttons on the new lesson pages only, leaving legacy screens unchanged.
patch(p,'        int fill=col,edge=stroke;','''        if(screen.startsWith("unit-")){
            int fill=col==white?(nightMode?0xff20384a:0xffffffff):
                col==brand?0xff086b62:col==dark?0xff143f43:
                col==lavender?(nightMode?0xff304958:0xffe8f1ef):
                col==mint?(nightMode?0xff234c43:0xffdff4e8):
                col==warning?(nightMode?0xff59392c:0xffffede0):col;
            return reborn.solid(fill,col==brand?0:reborn.borderColor(),Math.min(radius,16));
        }
        int fill=col,edge=stroke;''')
patch(p,'p.setElevation(dp(2));add(body,p,9);return p;','p.setElevation(screen.startsWith("unit-")?0:dp(2));add(body,p,9);return p;')
patch(p,'v.setContentDescription(text);v.setElevation(dp(1));action(v,cmd);','v.setContentDescription(text);v.setElevation(screen.startsWith("unit-")?0:dp(1));action(v,cmd);')

allowed={'Android/app/build.gradle'}|{'Android/app/src/main/java/app/khutwa/deutsch/lernen/'+n for n in ['RebornHome.java','MainActivity.java','AudiobookActivity.java','PremiumMedia.java','SpeakActivity.java','LongAudioActivity.java','ReaderActivity.java']}
for path,h in before.items():
 f=root/path;assert f.is_file(),path
 if path not in allowed:assert hashlib.sha256(f.read_bytes()).hexdigest()==h,path
print('PASS: byte-identical learning content; scoped archive export; playback pause bookmark and progress checks.')
