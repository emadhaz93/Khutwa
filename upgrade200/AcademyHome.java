package app.khutwa.deutsch.lernen;
import android.widget.*;
import android.view.*;
import android.graphics.drawable.GradientDrawable;
import java.io.IOException;

/** Native dashboard using approved navy, warm ivory, teal and apricot design. */
final class AcademyHome {
    final MainActivity a;
    AcademyHome(MainActivity a){this.a=a;}
    final int navy=0xff182949,teal=0xff087d81,apricot=0xffffcc9d;
    int surface(){return a.nightMode?0xff252b40:0xfffffcf7;}
    GradientDrawable solid(int color,int radius,int edge){
        GradientDrawable d=new GradientDrawable();d.setColor(color);d.setCornerRadius(a.dp(radius));d.setStroke(a.dp(1),edge);return d;
    }
    LinearLayout box(LinearLayout parent,int color,int radius,int space){
        LinearLayout b=a.stack(1);b.setPadding(a.dp(12),a.dp(10),a.dp(12),a.dp(10));
        b.setBackground(solid(color,radius,a.nightMode?0x30ffffff:0x18b2a39b));a.add(parent,b,space);return b;
    }
    TextView action(String title,String cmd,int bg,int fg,int size){
        TextView b=a.control(title,cmd,bg,fg,size);b.setBackground(solid(bg,14,0));
        b.setElevation(0);b.setTextColor(fg);b.setMinHeight(a.dp(48));b.setPadding(a.dp(7),a.dp(4),a.dp(7),a.dp(4));return b;
    }
    void tile(LinearLayout row,String title,String icon,String cmd,int color){
        LinearLayout b=a.stack(1);b.setBackground(solid(a.nightMode?0xff293249:color,17,a.nightMode?0x22ffffff:0x16a38b79));b.setPadding(a.dp(5),a.dp(8),a.dp(5),a.dp(7));b.setGravity(Gravity.CENTER);
        TextView t=a.label(title,14,a.ink,true,false);t.setGravity(Gravity.CENTER);a.symbol(t,icon,a.nightMode?0xffd4dfff:0xff263c62,true);
        t.setMinHeight(a.dp(56));a.add(b,t,0);a.action(b,cmd);b.setContentDescription(title);a.share(row,b);
    }
    LinearLayout pair(){LinearLayout r=a.stack(0);a.add(a.body,r,6);return r;}
    void home()throws IOException{
        LinearLayout top=box(a.body,navy,21,0);LinearLayout head=a.stack(0);head.setGravity(Gravity.CENTER_VERTICAL);
        ImageView mark=new ImageView(a);mark.setImageResource(R.drawable.kh20_mark);head.addView(mark,new LinearLayout.LayoutParams(a.dp(43),a.dp(43)));
        LinearLayout words=a.stack(1);a.line(words,"خطوة | Khutwa",19,0xffffffff,true,false);a.line(words,"أكاديميتك لتعلّم الألمانية",11,0xffdce3ff,false,false);a.share(head,words);
        head.addView(action(a.level,"go:levels",0xff354766,0xffffffff,14),new LinearLayout.LayoutParams(a.dp(53),-2));a.add(top,head,0);
        int banner=a.getResources().getConfiguration().screenHeightDp>=760?79:54;
        a.banner(top,"art/brand-berlin.webp",banner);
        int done=a.levelScore("done/",a.level);
        LinearLayout progress=box(a.body,surface(),20,8);LinearLayout pr=a.stack(0);pr.setGravity(Gravity.CENTER_VERTICAL);
        LinearLayout t=a.stack(1);a.line(t,"مسارك الدراسي · "+a.level,16,a.ink,true,false);a.line(t,done+" من 18 درسًا أساسيًا",12,a.dim,false,false);a.share(pr,t);
        pr.addView(a.design.new Ring(a,done,18),new LinearLayout.LayoutParams(a.dp(55),a.dp(55)));a.add(progress,pr,0);a.action(progress,"go:progress");
        String next=a.next();String[] lesson=a.lookup(next);
        LinearLayout resume=box(a.body,surface(),20,8);LinearLayout rr=a.stack(0);rr.setGravity(Gravity.CENTER_VERTICAL);
        if(lesson!=null&&!lesson[4].isEmpty())try{
            ImageView im=a.picture(lesson[4],100);rr.addView(im,new LinearLayout.LayoutParams(a.dp(94),a.dp(90)));
        }catch(IOException ignored){}
        LinearLayout copy=a.stack(1);a.line(copy,"أكمل من حيث توقفت",12,a.dim,true,false);
        a.line(copy,lesson==null?"مسار الدروس":lesson[2],17,a.ink,true,false);
        a.add(copy,action("تابع التعلّم","go:"+next,teal,0xffffffff,14),4);a.share(rr,copy);a.add(resume,rr,0);
        LinearLayout r=pair();tile(r,"تعلّم","book","teaching:learn",0xffd8f3e9);tile(r,"درّس","cap","teaching:teach",0xffeadfff);tile(r,"المكتبة","library","go:library",0xffffe7d5);
        r=pair();tile(r,"خرائط ذهنية","bot","teaching:maps",0xffeadfff);tile(r,"الاستماع","headphones","go:humanAudio",0xffd9eeff);tile(r,"الاختبارات","calendar","go:exams",0xffffe7d5);
        LinearLayout daily=box(a.body,surface(),19,8);LinearLayout dr=a.stack(0);dr.setGravity(Gravity.CENTER_VERTICAL);
        LinearLayout d=a.stack(1);a.line(d,"خطة اليوم",16,a.ink,true,false);a.line(d,Math.min(a.dailyCount(),a.dailyGoal())+" / "+a.dailyGoal()+" نشاطًا · "+a.due()+" مراجعة مستحقة",12,a.dim,false,false);a.share(dr,d);
        dr.addView(action("ابدأ","go:todayHub",apricot,0xff283869,14),new LinearLayout.LayoutParams(a.dp(72),-2));a.add(daily,dr,0);
        r=pair();tile(r,"خطتي","calendar","teaching:plan",0xffd8f3e9);tile(r,"المصادر","download","teaching:library",0xffd9eeff);tile(r,"كل الأدوات","grid","go:native-tools",0xffffe7d5);
    }
}