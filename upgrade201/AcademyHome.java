package app.khutwa.deutsch.lernen;

import android.view.*;
import android.widget.*;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import java.io.IOException;
import java.util.ArrayList;

/** Native home focused on a real lesson journey, with no decorative header banner. */
final class AcademyHome {
    final MainActivity a;
    AcademyHome(MainActivity a){this.a=a;}
    final int navy=0xff162b47, teal=0xff087b76, gold=0xffffc482;
    int surface(){return a.nightMode?0xff252e43:0xffffffff;}
    int muted(){return a.nightMode?0xffc2cbe1:0xff647187;}
    GradientDrawable fill(int color,int radius,int edge){
        GradientDrawable d=new GradientDrawable();d.setColor(color);d.setCornerRadius(a.dp(radius));if(edge!=0)d.setStroke(a.dp(1),edge);return d;
    }
    TextView text(String value,int size,int color,boolean bold){
        TextView v=a.label(value,size,color,bold,false);v.setIncludeFontPadding(false);v.setLineSpacing(0,1.06f);
        return v;
    }
    void line(LinearLayout parent,String value,int size,int color,boolean bold,int gap){a.add(parent,text(value,size,color,bold),gap);}
    LinearLayout panel(LinearLayout parent,int color,int radius,int gap){
        LinearLayout b=a.stack(1);b.setGravity(Gravity.TOP);b.setBackground(fill(color,radius,a.nightMode?0xff39445b:0xffe8e8e7));b.setPadding(a.dp(13),a.dp(12),a.dp(13),a.dp(12));a.add(parent,b,gap);return b;
    }
    TextView button(String title,String command,int bg,int fg){
        TextView b=a.control(title,command,bg,fg,14);b.setIncludeFontPadding(false);b.setBackground(fill(bg,13,0));b.setElevation(0);b.setMinHeight(a.dp(46));b.setPadding(a.dp(8),a.dp(7),a.dp(8),a.dp(7));return b;
    }
    void icon(TextView t,String name,int color){
        if(name.equals("map")){
            android.graphics.drawable.Drawable d=a.getDrawable(R.drawable.kh201_map).mutate();d.setTint(color);d.setBounds(0,0,a.dp(25),a.dp(25));t.setCompoundDrawables(null,d,null,null);t.setCompoundDrawablePadding(a.dp(4));
        }else a.symbol(t,name,color,true);
    }
    void section(String title,String more,String cmd){
        LinearLayout r=a.stack(0);r.setGravity(Gravity.CENTER_VERTICAL);TextView label=text(title,19,a.ink,true);a.share(r,label);
        if(!more.isEmpty()){TextView go=text(more+"  ‹",12,a.nightMode?0xff9ce1d6:teal,true);go.setGravity(Gravity.CENTER);go.setMinHeight(a.dp(44));go.setPadding(a.dp(8),0,a.dp(8),0);a.action(go,cmd);r.addView(go,new LinearLayout.LayoutParams(-2,-2));}
        a.add(a.body,r,12);
    }
    ArrayList<String[]> units(){
        ArrayList<String[]> out=new ArrayList<>();
        for(String[] row:a.catalog)if(row.length>=7&&row[1].startsWith("unit-"+a.level+"-"))out.add(row);
        return out;
    }
    void header(){
        LinearLayout row=a.stack(0);row.setGravity(Gravity.CENTER_VERTICAL);
        ImageView mark=new ImageView(a);mark.setImageResource(R.drawable.kh20_mark);row.addView(mark,new LinearLayout.LayoutParams(a.dp(40),a.dp(40)));
        LinearLayout words=a.stack(1);line(words,"خطوة",23,a.ink,true,0);line(words,"KHUTWA ACADEMY",10,muted(),true,1);a.share(row,words);
        TextView search=button("بحث","immersion:search",surface(),a.ink);search.setContentDescription("البحث الشامل");search.setMinWidth(a.dp(48));row.addView(search,new LinearLayout.LayoutParams(-2,-2));
        TextView lv=button(a.level+" ▾","go:levels",a.nightMode?0xff3b4968:0xffe9edf9,a.ink);LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(a.dp(65),-2);lp.setMarginStart(a.dp(6));row.addView(lv,lp);
        a.add(a.body,row,0);
    }
    void hero(String[] lesson,int complete,int total,String next)throws IOException{
        LinearLayout card=a.stack(1);card.setGravity(Gravity.TOP);card.setBackground(a.design.gradient(new int[]{0xff19324f,0xff123b46},22,0));card.setPadding(a.dp(14),a.dp(13),a.dp(14),a.dp(13));a.add(a.body,card,12);
        LinearLayout top=a.stack(0);top.setGravity(Gravity.CENTER_VERTICAL);
        TextView eyebrow=text("مسار "+a.level+"  •  الدرس التالي",12,0xffc0e6e3,true);a.share(top,eyebrow);
        TextView counter=text(complete+" / "+total,12,0xffffd4a0,true);top.addView(counter,new LinearLayout.LayoutParams(-2,-2));a.add(card,top,0);
        LinearLayout content=a.stack(0);content.setGravity(Gravity.CENTER_VERTICAL);
        LinearLayout copy=a.stack(1);line(copy,lesson==null?"مسار التعلم":lesson[2],24,0xffffffff,true,0);
        if(lesson!=null){TextView german=text(lesson[3],13,0xffd5e6ed,false);german.setTextDirection(View.TEXT_DIRECTION_LTR);a.add(copy,german,4);}
        a.share(content,copy);
        if(lesson!=null&&lesson.length>4&&!lesson[4].isEmpty()){
            try{ImageView picture=a.picture(lesson[4],64);picture.setBackground(fill(0xff34566a,16,0));picture.setElevation(0);picture.setClipToOutline(true);
                content.addView(picture,new LinearLayout.LayoutParams(a.dp(102),a.dp(96)));}catch(IOException ignored){}
        }
        a.add(card,content,9);
        ProgressBar bar=new ProgressBar(a,null,android.R.attr.progressBarStyleHorizontal);bar.setMax(Math.max(1,total));bar.setProgress(complete);bar.setProgressTintList(android.content.res.ColorStateList.valueOf(gold));bar.setProgressBackgroundTintList(android.content.res.ColorStateList.valueOf(0xff456074));a.add(card,bar,8);
        TextView play=button("تابع التعلّم  ›","go:"+next,gold,0xff1c2c42);a.add(card,play,8);
    }
    void stat(LinearLayout row,String number,String title,String command,int tint){
        LinearLayout b=a.stack(1);b.setPadding(a.dp(10),a.dp(10),a.dp(10),a.dp(9));b.setBackground(fill(surface(),16,a.nightMode?0xff39445b:0xffe8e8e7));
        line(b,number,22,tint,true,0);line(b,title,11,muted(),false,2);b.setMinimumHeight(a.dp(69));a.action(b,command);a.share(row,b);
    }
    void tile(LinearLayout r,String title,String sub,String ico,String cmd,int tint,int bg){
        LinearLayout b=a.stack(1);b.setGravity(Gravity.TOP);b.setPadding(a.dp(9),a.dp(10),a.dp(9),a.dp(10));b.setBackground(fill(surface(),17,a.nightMode?0xff39445b:0xffe8e8e7));
        TextView mark=text("",14,tint,true);mark.setGravity(Gravity.CENTER);icon(mark,ico,tint);
        mark.setBackground(fill(bg,12,0));b.addView(mark,new LinearLayout.LayoutParams(a.dp(44),a.dp(42)));
        line(b,title,15,a.ink,true,6);line(b,sub,11,muted(),false,2);a.action(b,cmd);b.setContentDescription(title+"، "+sub);
        a.share(r,b);
    }
    void pathRow(LinearLayout parent,String[] r,int position,String next){
        boolean done=a.has("done/"+r[1]),current=r[1].equals(next)&&!done;
        int tint=done?0xff188272:current?0xff394e9b:0xff778598;
        LinearLayout row=a.stack(0);row.setGravity(Gravity.CENTER_VERTICAL);row.setPadding(a.dp(4),a.dp(7),a.dp(4),a.dp(7));row.setMinimumHeight(a.dp(64));
        TextView n=text(done?"✓":String.valueOf(position+1),15,current?0xffffffff:done?0xff137461:a.ink,true);n.setGravity(Gravity.CENTER);n.setBackground(fill(current?0xff394e9b:done?0xffd7f3e8:a.nightMode?0xff3a455b:0xffeef1f6,21,0));row.addView(n,new LinearLayout.LayoutParams(a.dp(41),a.dp(41)));
        LinearLayout copy=a.stack(1);line(copy,r[2],15,a.ink,true,0);line(copy,done?"مكتمل":current?"تابع الآن":"متاح للدراسة",11,a.nightMode?0xffc6d4e9:tint,false,2);a.share(row,copy);
        TextView arrow=text("‹",22,muted(),true);row.addView(arrow,new LinearLayout.LayoutParams(a.dp(20),-2));a.action(row,"go:"+r[1]);a.add(parent,row,0);
    }
    void divider(LinearLayout p){View line=new View(a);line.setBackgroundColor(a.nightMode?0xff39445b:0xffeceef1);LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(-1,a.dp(1));lp.setMarginStart(a.dp(48));p.addView(line,lp);}
    void home()throws IOException{
        header();ArrayList<String[]> rows=units();String next=a.next();int complete=a.levelScore("done/",a.level);
        hero(a.lookup(next),complete,rows.size(),next);
        LinearLayout stats=a.stack(0);stat(stats,Math.min(a.dailyCount(),a.dailyGoal())+" / "+a.dailyGoal(),"هدف اليوم","go:todayHub",a.nightMode?0xff90ded3:teal);stat(stats,String.valueOf(a.due()),"بطاقات للمراجعة","go:review",a.nightMode?0xffffd1a1:0xff956137);a.add(a.body,stats,9);
        section("مسارك الدراسي","عرض الكل","go:study-path");
        LinearLayout path=panel(a.body,surface(),19,2);
        int start=0;for(int i=0;i<rows.size();i++)if(rows.get(i)[1].equals(next))start=i;
        for(int i=start;i<Math.min(start+3,rows.size());i++){if(i>start)divider(path);pathRow(path,rows.get(i),i,next);}
        section("تعلّم بطريقتك","كل الأدوات","go:native-tools");
        LinearLayout r=a.stack(0);tile(r,"خرائط ذهنية","افهم وتذكّر","map","teaching:maps",0xff5c4798,0xffeae1ff);tile(r,"الاستماع","صوتيات بشرية","headphones","go:humanAudio",0xff087b76,0xffd6f1e9);tile(r,"تعلّم","دروس مفصلة","book","teaching:learn",0xff394e9b,0xffdfe8ff);a.add(a.body,r,4);
        r=a.stack(0);tile(r,"درّس","خطط وأوراق عمل","cap","teaching:teach",0xff965721,0xffffe5cb);tile(r,"المكتبة","قصص وكتب","library","go:library",0xff394e9b,0xffdfe8ff);tile(r,"الاختبارات","تدريب ومراجعة","calendar","go:exams",0xff965721,0xffffe5cb);a.add(a.body,r,7);
        a.add(a.body,button("خطة الدراسة ومصادر التعلم","teaching:plan",surface(),a.ink),8);
    }
    void path()throws IOException{
        section("مسار "+a.level,"تغيير المستوى","go:levels");
        ArrayList<String[]> rows=units();int done=a.levelScore("done/",a.level);
        LinearLayout intro=panel(a.body,surface(),18,3);line(intro,done+" من "+rows.size()+" درسًا أساسيًا",17,a.ink,true,0);a.progressBar(intro,done,rows.size());line(intro,"جميع الدروس متاحة. ابدأ من الدرس التالي أو راجع درسًا سابقًا.",12,muted(),false,6);
        LinearLayout list=panel(a.body,surface(),18,9);String next=a.next();
        for(int i=0;i<rows.size();i++){if(i>0)divider(list);pathRow(list,rows.get(i),i,next);}
        section("مواد إضافية","","");a.add(a.body,button("الدروس التفصيلية مع أوراق العمل","teaching:learn",0xff394e9b,0xffffffff),2);a.add(a.body,button("الأكاديمية الكاملة والاختبار التشخيصي","master:open",surface(),a.ink),6);
    }
}