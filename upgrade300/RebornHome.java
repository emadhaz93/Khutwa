package app.khutwa.deutsch.lernen;
import android.view.*;
import android.widget.*;
import android.graphics.Color;
import android.content.res.ColorStateList;
import java.io.IOException;
import java.util.*;

/** Study-first dashboard. All metrics are derived from existing learner data. */
final class RebornHome {
 final MainActivity a;
 RebornHome(MainActivity a){this.a=a;}
 int ink(){return a.nightMode?0xffe9f2ff:0xff17334e;}
 int muted(){return a.nightMode?0xffc1d0e1:0xff536477;}
 int sea(){return a.nightMode?0xff93e1d3:0xff087a72;}
 TextView label(String s,int sp,int color,boolean bold,boolean de){return a.label(s,sp,color,bold,de);}
 void line(LinearLayout p,String s,int sp,int col,boolean bold,int gap){a.add(p,label(s,sp,col,bold,false),gap);}
 LinearLayout card(LinearLayout parent,int tint,int gap){LinearLayout p=a.stack(1);p.setGravity(Gravity.TOP);p.setPadding(a.dp(12),a.dp(10),a.dp(12),a.dp(10));p.setBackground(Aurora.glass(a,tint,20));a.add(parent,p,gap);return p;}
 TextView btn(String s,String cmd,boolean primary){TextView v=a.control(s,cmd,a.white,primary?0xff15334e:ink(),14);v.setBackground(primary?Aurora.primary(a):Aurora.glass(a,0xffe5eaf4,14));v.setElevation(0);v.setMinHeight(a.dp(48));return v;}
 void tile(LinearLayout row,String title,String sub,String icon,String cmd,int tint){
   LinearLayout p=a.stack(1);p.setGravity(Gravity.TOP);p.setPadding(a.dp(9),a.dp(8),a.dp(9),a.dp(8));p.setBackground(Aurora.glass(a,tint,18));
   TextView mark=label("",14,sea(),true,false);a.symbol(mark,icon,sea(),true);a.add(p,mark,0);line(p,title,14,ink(),true,2);line(p,sub,11,muted(),false,2);
   p.setMinimumHeight(a.dp(91));p.setContentDescription(title+"، "+sub);a.action(p,cmd);a.share(row,p);
 }
 void home()throws IOException{
   LinearLayout h=a.stack(0);ImageView logo=new ImageView(a);logo.setImageResource(R.drawable.kh21_mark);h.addView(logo,new LinearLayout.LayoutParams(a.dp(42),a.dp(42)));
   LinearLayout words=a.stack(1);line(words,"خطوة",24,ink(),true,0);line(words,"Deutsch. Jeden Tag.",12,muted(),false,0);a.share(h,words);h.addView(btn(a.level+" ▾","go:levels",false),new LinearLayout.LayoutParams(a.dp(70),-2));a.add(a.body,h,0);
   String route=a.next();String[] lesson=a.lookup(route);int done=a.levelScore("done/",a.level),total=a.academyHome.units().size();
   LinearLayout hero=a.stack(1);hero.setPadding(a.dp(14),a.dp(12),a.dp(14),a.dp(12));hero.setBackground(Aurora.gradient(a,new int[]{0xff15334f,0xff146d73,0xff15334f},23,0));a.add(a.body,hero,12);
   LinearLayout row=a.stack(0);LinearLayout copy=a.stack(1);line(copy,"درس اليوم · "+a.level,12,0xffb7e8dd,true,0);line(copy,lesson==null?"تابع مسارك":lesson[2],23,Color.WHITE,true,3);if(lesson!=null)a.add(copy,label(lesson[3],13,0xffe0edf5,false,true),2);a.share(row,copy);
   if(lesson!=null&&!lesson[4].isEmpty())try{ImageView art=a.picture(lesson[4],104);art.setScaleType(ImageView.ScaleType.CENTER_CROP);art.setBackground(Aurora.gradient(a,new int[]{0xffe0efed,0xffffe6c5},16,0));art.setClipToOutline(true);art.setElevation(0);row.addView(art,new LinearLayout.LayoutParams(a.dp(94),a.dp(94)));}catch(IOException ignored){}
   a.add(hero,row,0);
   TextView go=btn("تابع التعلّم  ‹","go:"+route,true);a.add(hero,go,10);
   ProgressBar progress=new ProgressBar(a,null,android.R.attr.progressBarStyleHorizontal);progress.setMax(Math.max(total,1));progress.setProgress(Math.min(done,total));progress.setProgressTintList(ColorStateList.valueOf(0xffa1e6d7));progress.setProgressBackgroundTintList(ColorStateList.valueOf(0xff5b8191));a.add(hero,progress,7);line(hero,done+" من "+total+" درسًا أساسيًا",11,0xffe3f0f5,false,1);
   LinearLayout today=card(a.body,0xffe3f0ec,10);LinearLayout top=a.stack(0);LinearLayout copy2=a.stack(1);line(copy2,"خطتك اليوم",16,ink(),true,0);line(copy2,Math.min(a.dailyCount(),a.dailyGoal())+" من "+a.dailyGoal()+" أنشطة مكتملة",12,muted(),false,2);a.share(top,copy2);top.addView(btn("هدف اليوم","go:premium-daily",false),new LinearLayout.LayoutParams(a.dp(105),-2));a.add(today,top,0);
   int due=a.due();line(today,due>0?"لديك "+due+" للمراجعة · ثبّت ما تعلمته":"لا توجد مراجعات مستحقة الآن",12,sea(),true,3);
   line(a.body,"مهارة اليوم",17,ink(),true,9);
   LinearLayout skills=a.stack(0);tile(skills,"استمع","تسجيلات بشرية","headphones","tab:2",0xffd9efea);tile(skills,"تحدّث","تدريب صوتي","mic","speak22:phone",0xffe5e2f8);tile(skills,"راجع",due>0?due+" مستحقة":"تثبيت التعلم","refresh","go:review",0xffffead4);a.add(a.body,skills,5);
   LinearLayout more=a.stack(0);a.share(more,btn("ابحث في خطوة","immersion:search",false));a.share(more,btn("اختبار المستوى","master:open",false));a.add(a.body,more,8);
 }
 void audio(){
   line(a.body,"استمع وتحدّث",25,ink(),true,0);line(a.body,"تدرّب بأصوات بشرية، ثم جرّب التحدث بنفسك.",13,muted(),false,3);
   LinearLayout h=card(a.body,0xffd7efe7,10);line(h,"استوديو الاستماع",19,ink(),true,0);line(h,"87 تسجيلًا قصيرًا · نص وترجمة · دون إنترنت",12,muted(),false,2);a.add(h,btn("افتح المشغل","go:audio-player",true),7);
   LinearLayout r=a.stack(0);tile(r,"Podcast","أشرطة طويلة · تنزيل","headphones","speak22:long",0xffdce8f7);tile(r,"Shadowing","استمع وسجّل","refresh","speak22:shadow",0xffe9e1f8);a.add(a.body,r,8);
   r=a.stack(0);tile(r,"مكالمة تدريبية","حسب إمكانات الهاتف","mic","speak22:phone",0xffd7efe8);tile(r,"كتب مسموعة","تشغيل داخل خطوة","book","speak22:books",0xffffe7d0);a.add(a.body,r,8);
   r=a.stack(0);tile(r,"دفتر صوتي","تسجيلاتك المحلية","notebook","speak22:notebook",0xffe6e9f7);tile(r,"الإملاء وأكثر","تدريبات الصوت","grid","speak22:open",0xffe1eee9);a.add(a.body,r,8);
   a.add(a.body,btn("كيف أبدأ التدريب الصوتي؟","go:audio-guide",false),8);
   line(a.body,"المكالمة الحرة السحابية غير متاحة؛ التدريب يعتمد على خدمات الهاتف. لا نعرض صوتًا مولدًا على أنه تسجيل بشري.",12,muted(),false,5);
 }
 void tools(){
   line(a.body,"أدواتي",25,ink(),true,0);line(a.body,"اختر ما تحتاجه، دون تكرار القوائم.",13,muted(),false,2);
   String[][][] groups={{{"خرائط ذهنية","استرجاع المفاهيم","map","teaching:maps"},{"دفتر الطالب","كلمات وملاحظات","notebook","go:notes"}},{{"اختبارات","تدريب واستعداد","checklist","go:exams"},{"خطة الدراسة","نظّم جلساتك","calendar","teaching:plan"}},{{"الكاميرا","ترجمة النص","camera","go:v7-camera"},{"المدرّس","مواد وأوراق عمل","cap","teaching:teach"}}};
   for(String[][] group:groups){LinearLayout r=a.stack(0);for(String[] v:group)tile(r,v[0],v[1],v[2],v[3],0xffe3eaf4);a.add(a.body,r,8);}
   a.add(a.body,btn("كل الأدوات السابقة","go:native-tools",false),10);
   a.add(a.body,btn("الإعدادات وحفظ تقدمك","go:options",false),6);
 }
}
