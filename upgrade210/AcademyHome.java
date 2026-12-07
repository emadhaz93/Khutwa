package app.khutwa.deutsch.lernen;

import android.view.*;
import android.widget.*;
import android.graphics.drawable.GradientDrawable;
import java.io.IOException;
import java.util.ArrayList;

final class AcademyHome {
    final MainActivity a;
    AcademyHome(MainActivity a){this.a=a;}
    int pale(){return a.nightMode?0xffdae6fa:0xff112a48;}
    int muted(){return a.nightMode?0xffc5d6e7:0xff52627b;}
    TextView text(String v,int size,int color,boolean bold){
        TextView t=a.label(v,size,color,bold,false);t.setIncludeFontPadding(false);t.setLineSpacing(0,1.01f);return t;
    }
    void line(LinearLayout parent,String s,int size,int color,boolean bold,int gap){a.add(parent,text(s,size,color,bold),gap);}
    LinearLayout pane(LinearLayout parent,int color,int radius,int gap,int pad){
        LinearLayout p=a.stack(1);p.setGravity(Gravity.TOP);
        p.setBackground(Aurora.glass(a,color,radius));p.setPadding(a.dp(pad),a.dp(pad),a.dp(pad),a.dp(pad));Aurora.lift(p,a,4);a.add(parent,p,gap);return p;
    }
    TextView action(String title,String cmd,boolean gold){
        TextView t=a.control(title,cmd,a.white,gold?0xff112c49:pale(),13);t.setIncludeFontPadding(false);
        t.setBackground(gold?Aurora.primary(a):Aurora.glass(a,0xffe6e8f7,15));t.setMinHeight(a.dp(48));t.setElevation(0);
        t.setPadding(a.dp(8),a.dp(5),a.dp(8),a.dp(5));return t;
    }
    TextView darkButton(String title,String cmd,String icon){
        TextView t=a.control(title,cmd,a.dark,0xffffffff,12);t.setBackground(Aurora.gradient(a,new int[]{0x556fa7ca,0x226c91b3},16,0x779ac1dc));t.setElevation(0);t.setMinHeight(a.dp(48));t.setMinWidth(a.dp(48));
        if(!icon.isEmpty())a.symbol(t,icon,0xffeef7ff,false);return t;
    }
    ArrayList<String[]> units(){
        ArrayList<String[]> out=new ArrayList<>();
        for(String[] row:a.catalog)if(row.length>=7&&row[1].startsWith("unit-"+a.level+"-"))out.add(row);
        return out;
    }
    void heading(String s,String action,String cmd,boolean dark){
        LinearLayout r=a.stack(0);r.setGravity(Gravity.CENTER_VERTICAL);
        a.share(r,text(s,17,dark?0xffffffff:pale(),true));
        if(!action.isEmpty()){
            TextView go=text(action+"  ‹",12,dark?0xffffd5a1:a.nightMode?0xffb9e8e5:0xff176e80,true);
            go.setGravity(Gravity.CENTER);go.setMinHeight(a.dp(48));go.setPadding(a.dp(6),0,a.dp(6),0);a.action(go,cmd);r.addView(go,new LinearLayout.LayoutParams(-2,-2));
        }a.add(a.body,r,7);
    }
    void homeHeader(){
        LinearLayout r=a.stack(0);r.setGravity(Gravity.CENTER_VERTICAL);
        TextView level=darkButton(a.level+" ▾","go:levels","");r.addView(level,new LinearLayout.LayoutParams(a.dp(69),-2));
        View spacer=new View(a);r.addView(spacer,new LinearLayout.LayoutParams(0,1,1f));
        TextView search=darkButton("","immersion:search","search");search.setContentDescription("البحث الشامل");r.addView(search,new LinearLayout.LayoutParams(a.dp(48),-2));
        TextView settings=darkButton("","go:options","settings");settings.setContentDescription("الإعدادات");r.addView(settings,new LinearLayout.LayoutParams(a.dp(48),-2));a.add(a.body,r,0);
        line(a.body,"مرحبًا بك في خطوة",23,0xffffffff,true,0);
        line(a.body,"مستمرون في رحلتك لتعلّم الألمانية",12,0xffe0efff,false,2);
    }
    void hero(String[] lesson,String next)throws IOException{
        LinearLayout p=a.stack(0);p.setGravity(Gravity.CENTER_VERTICAL);p.setBackground(Aurora.gradient(a,new int[]{0xff275671,0xff0d3f5b,0xff526777},21,0xff88b4c9));
        p.setPadding(a.dp(9),a.dp(9),a.dp(9),a.dp(9));Aurora.lift(p,a,5);
        LinearLayout copy=a.stack(1);line(copy,"مسار "+a.level,11,0xffdbeaf9,true,0);line(copy,"الدرس التالي",12,0xffe4efff,false,2);
        line(copy,lesson==null?"تابع مسارك":lesson[2],21,0xffffffff,true,3);
        if(lesson!=null){TextView de=text(lesson[3],12,0xffe5efff,false);de.setTextDirection(View.TEXT_DIRECTION_LTR);a.add(copy,de,2);}
        TextView go=a.control("▶  تابع التعلّم","go:"+next,a.white,0xff163251,12);go.setBackground(Aurora.primary(a));go.setElevation(0);go.setPadding(a.dp(4),0,a.dp(4),0);go.setMinHeight(a.dp(48));a.add(copy,go,6);a.share(p,copy);
        if(lesson!=null&&!lesson[4].isEmpty())try{ImageView im=a.picture(lesson[4],128);im.setBackground(Aurora.gradient(a,new int[]{0xff9ad5e3,0xffe8d0a9},16,0xffe8f7ff));im.setClipToOutline(true);im.setElevation(0);
            p.addView(im,new LinearLayout.LayoutParams(a.dp(122),a.dp(144)));}catch(IOException ignored){}
        a.add(a.body,p,9);
    }
    void progress(int done,int total){
        LinearLayout p=pane(a.body,0xffe5e8f1,20,8,9);
        LinearLayout r=a.stack(0);r.setGravity(Gravity.CENTER_VERTICAL);
        LinearLayout words=a.stack(1);line(words,"تقدّمك في المستوى "+a.level,14,pale(),true,0);line(words,done+" من "+total+" درسًا",12,muted(),false,2);
        ProgressBar b=new ProgressBar(a,null,android.R.attr.progressBarStyleHorizontal);b.setMax(Math.max(total,1));b.setProgress(Math.min(done,total));b.setProgressTintList(android.content.res.ColorStateList.valueOf(Aurora.TEAL));b.setProgressBackgroundTintList(android.content.res.ColorStateList.valueOf(0xffc9d3e3));a.add(words,b,4);a.share(r,words);
        r.addView(a.design.new Ring(a,done,total),new LinearLayout.LayoutParams(a.dp(59),a.dp(59)));a.add(p,r,0);a.action(p,"go:progress");
        p.setContentDescription("تقدّمك في المستوى "+a.level+" "+done+" من "+total+" درسًا");
    }
    void mini(LinearLayout row,String val,String title,String ico,String command,int color,int tint){
        LinearLayout p=a.stack(1);p.setGravity(Gravity.CENTER);p.setPadding(a.dp(4),a.dp(6),a.dp(4),a.dp(6));p.setBackground(Aurora.glass(a,tint,16));Aurora.lift(p,a,3);
        TextView symbol=text("",12,color,true);symbol.setGravity(Gravity.CENTER);a.symbol(symbol,ico,color,true);a.add(p,symbol,0);
        TextView v=text(val,16,pale(),true);v.setGravity(Gravity.CENTER);v.setTextDirection(View.TEXT_DIRECTION_LTR);a.add(p,v,1);
        TextView t=text(title,10,muted(),false);t.setGravity(Gravity.CENTER);a.add(p,t,0);a.action(p,command);p.setContentDescription(title+" "+val);a.share(row,p);
    }
    void tile(LinearLayout row,String title,String german,String icon,String cmd,int color,int tint,boolean compact){
        LinearLayout p=a.stack(1);p.setGravity(Gravity.CENTER);p.setPadding(a.dp(4),a.dp(compact?5:7),a.dp(4),a.dp(compact?5:7));p.setBackground(Aurora.glass(a,tint,19));Aurora.lift(p,a,4);
        TextView mark=text("",13,color,true);mark.setGravity(Gravity.CENTER);a.symbol(mark,icon,color,true);mark.setBackground(Aurora.gradient(a,new int[]{0xfffafbff,tint},14,0xfffcfcff));p.addView(mark,new LinearLayout.LayoutParams(a.dp(compact?44:56),a.dp(compact?36:42)));
        TextView label=text(title,compact?13:15,pale(),true);label.setGravity(Gravity.CENTER);a.add(p,label,3);
        if(!german.isEmpty()){TextView sub=text(german,11,muted(),false);sub.setGravity(Gravity.CENTER);a.add(p,sub,1);}
        a.action(p,cmd);p.setContentDescription(title+" "+german);p.setMinimumHeight(a.dp(48));a.share(row,p);
    }
    int streak(){String recent=a.get("recent");return a.today().equals(recent)||java.time.LocalDate.now().minusDays(1).toString().equals(recent)?a.number("streak"):0;}
    void home()throws IOException{
        ArrayList<String[]> rows=units();String next=a.next();homeHeader();hero(a.lookup(next),next);progress(a.levelScore("done/",a.level),rows.size());
        LinearLayout stats=a.stack(0);mini(stats,String.valueOf(streak())+" أيام","سلسلة التعلم","flame","go:badges",0xffc36b21,0xffffe5d3);mini(stats,Math.min(a.dailyCount(),a.dailyGoal())+" / "+a.dailyGoal(),"هدف اليوم","target","go:todayHub",0xff5f4bc9,0xffe9e4ff);mini(stats,String.valueOf(a.due()),"للمراجعة","calendar","go:review",0xff078679,0xffd8f3ec);a.add(a.body,stats,8);
        heading("إجراءات سريعة","","",false);
        LinearLayout r=a.stack(0);
        tile(r,"تعلّم","","book","teaching:learn",0xffb5621a,0xffffe7cb,true);
        tile(r,"راجع","","refresh","go:review",0xff5d47c8,0xffe9e3ff,true);
        tile(r,"استمع","","headphones","go:humanAudio",0xff087f77,0xffd6f0e9,true);a.add(a.body,r,2);
    }
    void tools()throws IOException{
        LinearLayout h=a.stack(0);h.setGravity(Gravity.CENTER_VERTICAL);
        LinearLayout copy=a.stack(1);line(copy,"الأدوات",23,0xffffffff,true,0);line(copy,"أدوات ذكية لتعلّم أكثر",12,0xffe4efff,false,3);TextView more=darkButton("المزيد","go:native-tools","grid");a.add(copy,more,5);a.share(h,copy);
        h.addView(new Aurora.BookGlass(a),new LinearLayout.LayoutParams(a.dp(112),a.dp(92)));a.add(a.body,h,0);
        String[][] tiles={{"اختبارات","Quizzes","checklist","go:exams"},{"خرائط ذهنية","Mind Maps","map","teaching:maps"},{"الكاميرا","Camera Learn","camera","go:v7-camera"},{"النطق","Pronunciation","mic","go:v7-record"},{"خطتي","Study Planner","calendar","teaching:plan"},{"دفتري","Notes","notebook","go:notes"},{"درّس","Teaching","cap","teaching:teach"},{"المصادر","Resources","library","teaching:library"}};
        int[] colors={0xffae631d,0xff6044c5,0xff454abf,0xff087b80,0xff087e65,0xff6949bc,0xffb76a1f,0xff5049ae};
        int[] tints={0xffffe7cf,0xffe4dcff,0xffe0e3ff,0xffd9eff5,0xffd7f1e8,0xffe9dfff,0xffffe5ce,0xffe3e4ff};
        for(int i=0;i<tiles.length;i+=2){LinearLayout r=a.stack(0);for(int j=i;j<i+2;j++){String[] v=tiles[j];tile(r,v[0],v[1],v[2],v[3],colors[j],tints[j],false);}a.add(a.body,r,7);}
        a.add(a.body,action("محادثات وأدوات إضافية","immersion:open",false),8);
        a.add(a.body,action("الإعدادات والنسخ الاحتياطي","go:options",false),6);
    }
    void path()throws IOException{
        ArrayList<String[]> rows=units();String next=a.next();
        LinearLayout top=a.stack(0);top.setGravity(Gravity.CENTER_VERTICAL);LinearLayout copy=a.stack(1);
        line(copy,"مسار تعلّمي الألمانية",21,pale(),true,0);line(copy,"من الصفر إلى الاحتراف",12,muted(),false,2);a.share(top,copy);
        top.addView(action(a.level+" ▾","go:levels",false),new LinearLayout.LayoutParams(a.dp(66),-2));a.add(a.body,top,0);
        try{
            ImageView scene=a.picture("art/hero.webp",160);scene.setBackground(Aurora.gradient(a,new int[]{0xffb5d7ea,0xffedf3f9},18,0xffe4edf4));scene.setClipToOutline(true);scene.setElevation(0);LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(-1,a.dp(74));lp.topMargin=a.dp(3);a.body.addView(scene,lp);
        }catch(IOException ignored){}
        progress(a.levelScore("done/",a.level),rows.size());
        int groupSize=5;
        for(int start=0;start<rows.size();start+=groupSize){
            int end=Math.min(rows.size(),start+groupSize),count=0;boolean current=false;
            for(int i=start;i<end;i++){if(a.has("done/"+rows.get(i)[1]))count++;if(rows.get(i)[1].equals(next))current=true;}
            LinearLayout unit=pane(a.body,0xffe8e8f0,20,9,10);LinearLayout header=a.stack(0);header.setGravity(Gravity.CENTER_VERTICAL);
            LinearLayout u=a.stack(1);line(u,"الوحدة "+(start/groupSize+1),15,pale(),true,0);line(u,rows.get(start)[2]+" • "+rows.get(end-1)[2],12,pale(),false,2);line(u,count+" من "+(end-start)+" دروس",11,muted(),false,2);a.share(header,u);
            try{ImageView im=a.picture(rows.get(start)[4],64);im.setElevation(0);header.addView(im,new LinearLayout.LayoutParams(a.dp(54),a.dp(50)));}catch(IOException ignored){}
            a.add(unit,header,0);
            // Expand current group; others can be opened without blocking access to lessons.
            final LinearLayout list=a.stack(1);
            boolean expanded=current||start==0;
            for(int i=start;i<end;i++){
                String[] r=rows.get(i);boolean done=a.has("done/"+r[1]),active=r[1].equals(next)&&!done;
                LinearLayout item=a.stack(0);item.setGravity(Gravity.CENTER_VERTICAL);item.setPadding(a.dp(8),a.dp(3),a.dp(8),a.dp(3));item.setMinimumHeight(a.dp(48));
                item.setBackground(active?Aurora.primary(a):Aurora.glass(a,0xffe8eaf3,11));
                TextView marker=text(done?"✓":active?"▶":"○",16,done?0xff00876e:active?0xff163251:muted(),true);marker.setGravity(Gravity.CENTER);item.addView(marker,new LinearLayout.LayoutParams(a.dp(27),-2));
                a.share(item,text(r[2],13,active?0xff102c49:pale(),true));
                TextView idx=text((start/groupSize+1)+"-"+(i-start+1),11,active?0xff102c49:muted(),true);idx.setTextDirection(View.TEXT_DIRECTION_LTR);item.addView(idx,new LinearLayout.LayoutParams(-2,-2));
                a.action(item,"go:"+r[1]);a.add(list,item,4);
            }
            TextView toggle=text(expanded?"طي الوحدة  ▴":"عرض الدروس  ▾",12,a.nightMode?0xffa2e8e1:0xff176e80,true);toggle.setGravity(Gravity.CENTER);toggle.setMinHeight(a.dp(48));toggle.setFocusable(true);toggle.setOnClickListener(v->{boolean show=list.getVisibility()!=View.VISIBLE;list.setVisibility(show?View.VISIBLE:View.GONE);toggle.setText(show?"طي الوحدة  ▴":"عرض الدروس  ▾");});
            a.add(unit,toggle,1);list.setVisibility(expanded?View.VISIBLE:View.GONE);a.add(unit,list,0);
        }
        heading("مواد إضافية","","",false);a.add(a.body,action("الدروس المفصلة وأوراق العمل","teaching:learn",true),3);a.add(a.body,action("الأكاديمية الكاملة","master:open",false),6);
    }
}