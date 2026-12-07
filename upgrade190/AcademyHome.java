package app.khutwa.deutsch.lernen;
import android.widget.*;
import android.view.*;
import android.graphics.drawable.GradientDrawable;

/** A deliberately quiet home: three study destinations, then a short set of shortcuts. */
final class AcademyHome {
    final MainActivity a;
    AcademyHome(MainActivity a){this.a=a;}
    int indigo=0xff394e9b,navy=0xff26366a,apricot=0xffffc5a0;
    GradientDrawable solid(int color,int radius,int edge){
        GradientDrawable d=new GradientDrawable();
        d.setColor(color);d.setCornerRadius(a.dp(radius));d.setStroke(a.dp(1),edge);return d;
    }
    LinearLayout box(LinearLayout parent,int color,int radius,int space){
        LinearLayout b=a.stack(1);b.setPadding(a.dp(16),a.dp(14),a.dp(16),a.dp(16));
        b.setBackground(solid(color,radius,a.nightMode?0x30ffffff:0x160b1f33));a.add(parent,b,space);return b;
    }
    TextView action(String title,String cmd,int bg,int fg){
        TextView b=a.control(title,cmd,bg,fg,15);
        b.setBackground(solid(bg,14,0));b.setElevation(0);b.setTextColor(fg);b.setMinHeight(a.dp(49));return b;
    }
    void tile(LinearLayout row,String title,String sub,String icon,String cmd,boolean warm){
        int bg=a.nightMode?0xff2a3045:(warm?0xffffeee0:0xffffffff);
        LinearLayout b=a.stack(1);b.setBackground(solid(bg,18,a.nightMode?0x22ffffff:0x1b394e9b));
        b.setPadding(a.dp(12),a.dp(13),a.dp(12),a.dp(13));b.setGravity(Gravity.TOP);
        TextView mark=a.label(" ",16,a.brand,true,false);
        a.symbol(mark,icon,a.nightMode?0xffc5ceff:indigo,false);mark.setGravity(Gravity.RIGHT);a.add(b,mark,0);
        a.line(b,title,17,a.ink,true,false);a.line(b,sub,12,a.dim,false,false);
        b.setMinimumHeight(a.dp(130));a.action(b,cmd);a.share(row,b);
    }
    void home(){
        LinearLayout title=a.stack(0);
        ImageView mark=new ImageView(a);mark.setImageResource(R.drawable.kh19_mark);
        title.addView(mark,new LinearLayout.LayoutParams(a.dp(48),a.dp(48)));
        LinearLayout words=a.stack(1);a.line(words,"خطوة | Academy",22,a.ink,true,false);
        a.line(words,"تعلّم بوضوح، خطوةً خطوة",12,a.dim,false,false);a.share(title,words);
        TextView level=action(a.level,"go:levels",a.nightMode?0xff343e5b:0xffe9edff,a.ink);title.addView(level,new LinearLayout.LayoutParams(a.dp(54),-2));
        a.add(a.body,title,2);
        LinearLayout hero=box(a.body,navy,24,14);
        a.line(hero,"مدرستك الألمانية",14,0xffd6defe,true,false);
        a.line(hero,"درس واضح. ممارسة حقيقية.",25,0xffffffff,true,false);
        a.line(hero,"ابدأ من مستواك، وتعلّم في ست خطوات منظمة.",14,0xffecedff,false,false);
        a.add(hero,action("ابدأ التعلّم","teaching:learn",apricot,0xff2a2633),12);
        a.line(a.body,"كيف تحب أن تتعلّم اليوم؟",19,a.ink,true,false);
        LinearLayout r=a.stack(0);a.add(a.body,r,9);
        tile(r,"تعلّم","وحدات مفصلة وتمارين","book","teaching:learn",false);
        tile(r,"درّس","خطط حصص وأوراق عمل","cap","teaching:teach",true);
        r=a.stack(0);a.add(a.body,r,9);
        tile(r,"المكتبة","مصادر وكتب وملفات","library","teaching:library",false);
        tile(r,"خطتي","30 جلسة ومراجعة","calendar","teaching:plan",true);
        LinearLayout resume=box(a.body,a.nightMode?0xff252b40:0xffffffff,20,14);
        a.line(resume,"مسارك السابق محفوظ",17,a.ink,true,false);
        int done=a.levelScore("done/",a.level);
        a.line(resume,a.level+" · "+done+" / 18 درسًا أساسيًا",13,a.dim,false,false);
        a.progressBar(resume,done,18);
        String next=a.next();String[] row=a.lookup(next);
        if(row!=null)a.add(resume,action("تابع: "+row[2],"go:"+next,a.nightMode?0xff343e5b:0xffe9edff,a.ink),10);
        a.add(resume,action("جميع مستويات الأكاديمية","master:open",indigo,0xffffffff),7);
        a.line(a.body,"تدرّب وراجع",19,a.ink,true,false);
        r=a.stack(0);a.add(a.body,r,8);
        tile(r,"استمع وتحدث","نطق وتسجيلات بشرية","mic","go:v7-record",false);
        tile(r,"البحث","كلمة أو درس أو كتاب","grid","immersion:search",false);
        r=a.stack(0);a.add(a.body,r,8);
        tile(r,"الامتحانات","اختبارات ومراجعة","calendar","go:exams",false);
        tile(r,"كل الأدوات","جميع الأقسام السابقة","grid","go:native-tools",false);
        a.add(a.body,action("الواجهة السابقة","go:classic-home",a.nightMode?0xff343e5b:0xffeee9df,a.ink),10);
    }
}