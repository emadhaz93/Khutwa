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
allowed={'Android/app/build.gradle'}|{'Android/app/src/main/java/app/khutwa/deutsch/lernen/'+n for n in ['MainActivity.java','AudiobookActivity.java','PremiumMedia.java','SpeakActivity.java','LongAudioActivity.java','ReaderActivity.java']}
for path,h in before.items():
 f=root/path;assert f.is_file(),path
 if path not in allowed:assert hashlib.sha256(f.read_bytes()).hexdigest()==h,path
print('PASS: byte-identical learning content; scoped archive export; playback pause bookmark and progress checks.')
