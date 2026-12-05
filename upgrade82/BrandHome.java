package app.khutwa.deutsch.lernen;

import android.graphics.*;
import android.graphics.drawable.GradientDrawable;
import android.view.*;
import android.widget.*;
import java.io.IOException;

/** Original native visual implementation of the approved Khutwa dashboard. */
final class BrandHome {
    final MainActivity a;
    BrandHome(MainActivity a){this.a=a;}
    final int teal=0xff087e80, navy=0xff0b3448, sand=0xfff6d7a8;
    GradientDrawable gradient(int[] colors,int radius,int edge){
        GradientDrawable d=new GradientDrawable(GradientDrawable.Orientation.TL_BR,colors);
        d.setCornerRadius(a.dp(radius));if(edge!=0)d.setStroke(a.dp(1),edge);return d;
    }
    GradientDrawable glass(boolean warm,int radius){
        return gradient(a.nightMode?new int[]{0xff28535e,0xff173846}:warm?new int[]{0xfffdf6e8,0xffe8f1ef}:new int[]{0xfff5fdfd,0xffc8e9ec},radius,a.nightMode?0x55ffffff:0xfffaffff);
    }
    LinearLayout panel(LinearLayout parent,boolean warm,int margin){
        LinearLayout p=a.stack(1);p.setGravity(Gravity.TOP);p.setPadding(a.dp(12),a.dp(10),a.dp(12),a.dp(10));p.setBackground(glass(warm,17));p.setElevation(a.dp(2));a.add(parent,p,margin);return p;
    }
    TextView text(String s,int size,int color,boolean bold,boolean de){
        TextView v=a.label(s,size,color,bold,de);v.setIncludeFontPadding(false);v.setLineSpacing(a.dp(1),1.04f);return v;
    }
    void line(LinearLayout p,String s,int size,int color,boolean bold,boolean de,int gap){a.add(p,text(s,size,color,bold,de),gap);}
    TextView button(LinearLayout p,String s,String cmd,boolean primary){
        TextView b=a.control(s,cmd,primary?a.brand:a.lavender,primary?a.white:a.ink,14);
        b.setBackground(primary?gradient(new int[]{0xff07999a,0xff006567},15,0x66ffffff):glass(true,15));
        b.setMinHeight(a.dp(44));b.setPadding(a.dp(6),a.dp(8),a.dp(6),a.dp(8));a.add(p,b,7);return b;
    }
    void header(){
        FrameLayout scene=new FrameLayout(a);scene.setBackground(gradient(new int[]{0xff092e45,0xff096875,0xff74c7cb},22,0x55ffffff));scene.setClipToOutline(true);
        scene.addView(new Skyline(a),new FrameLayout.LayoutParams(-1,-1));
        LinearLayout content=a.stack(1);content.setGravity(Gravity.TOP);content.setPadding(a.dp(13),a.dp(12),a.dp(13),a.dp(10));
        LinearLayout r=a.stack(0);ImageView logo=new ImageView(a);logo.setImageResource(R.drawable.khutwa_brand);
        r.addView(logo,new LinearLayout.LayoutParams(a.dp(44),a.dp(44)));
        LinearLayout word=a.stack(1);word.setGravity(Gravity.RIGHT);
        line(word,"مرحبًا بك في خطوة",22,0xffffffff,true,false,0);
        line(word,"تعلّم الألمانية خطوة بخطوة",12,0xffe2f7f6,false,false,4);
        a.share(r,word);TextView level=a.control(a.level,"go:levels",a.lavender,0xffffffff,13);level.setBackground(gradient(new int[]{0x55ffffff,0x22ffffff},12,0x99ffffff));level.setMinHeight(a.dp(40));r.addView(level,new LinearLayout.LayoutParams(a.dp(43),-2));
        a.add(content,r,0);View space=new View(a);content.addView(space,new LinearLayout.LayoutParams(-1,a.dp(40)));
        scene.addView(content,new FrameLayout.LayoutParams(-1,-2));a.add(a.body,scene,0);
    }
    void dashboard()throws IOException{
        header();
        int complete=a.levelScore("done/",a.level);int total=18;
        LinearLayout p=panel(a.body,false,9);LinearLayout r=a.stack(0);
        LinearLayout copy=a.stack(1);line(copy,"تقدّمك التعليمي",17,a.ink,true,false,0);
        line(copy,"أكملت "+complete+" من "+total+" درسًا أساسيًا",12,a.dim,false,false,5);
        a.progressBar(copy,complete,total);a.share(r,copy);
        Ring ring=new Ring(a,complete,total);r.addView(ring,new LinearLayout.LayoutParams(a.dp(73),a.dp(73)));a.action(r,"go:progress");r.setContentDescription("تقدّمك التعليمي "+complete+" من "+total+" درسًا");
        a.add(p,r,0);
        String key=a.next();LinearLayout next=panel(a.body,true,9);
        LinearLayout lesson=a.stack(0);TextView badge=a.control("","go:"+key,a.brand,0xffffffff,13);badge.setBackground(gradient(new int[]{0xff0b9999,0xff006568},20,0));badge.setContentDescription("متابعة الدرس");badge.setMinHeight(a.dp(40));a.symbol(badge,"play",0xffffffff,false);lesson.addView(badge,new LinearLayout.LayoutParams(a.dp(40),a.dp(40)));
        LinearLayout copy2=a.stack(1);line(copy2,"تابع رحلتك · "+a.level,11,a.dim,true,false,0);line(copy2,a.lookup(key)[2],19,a.ink,true,false,3);a.share(lesson,copy2);a.action(lesson,"go:"+key);a.add(next,lesson,0);
        button(next,"متابعة التعلّم","go:"+key,true);
        a.heading("وحداتك التعليمية");
        LinearLayout row=a.row();tile(row,"الأكاديمية","مسار الدروس","cap","go:academy",false);tile(row,"استوديو النطق","استمع وسجّل","mic","go:v7-record",true);tile(row,"القصص التفاعلية","اقرأ وتدرّب","book","academy:kind:story",false);
        row=a.row();tile(row,"مكتبة خطوة","كتب ومفردات","library","go:library",true);tile(row,"مركز الموارد","محتوى دون اتصال","download","go:academy-resources",false);tile(row,"مركز الامتحانات","اختبارات وجاهزية","calendar","go:v7-exam",false);
        wide("المترجم بالكاميرا","استخرج النص وترجمه","camera","go:v7-camera",true);
        row=a.row();tile(row,"المدرّس الذكي","تدرّب وصحّح","bot","go:v7-coach",false);tile(row,"كل الأدوات","مهارات وأنشطة","grid","go:v7",false);
        LinearLayout stats=a.row();a.chip(stats,"مراجعة "+a.due(),"go:review",false);a.chip(stats,a.number("xp")+" XP","go:badges",false);
    }
    void tile(LinearLayout row,String title,String sub,String icon,String cmd,boolean warm){
        LinearLayout p=a.stack(1);p.setGravity(Gravity.CENTER);p.setPadding(a.dp(3),a.dp(9),a.dp(3),a.dp(8));p.setBackground(glass(warm,15));p.setMinimumHeight(a.dp(91));p.setElevation(a.dp(2));
        TextView iconView=text("",16,teal,true,false);iconView.setGravity(Gravity.CENTER);a.symbol(iconView,icon,a.nightMode?0xff8ce8df:teal,true);iconView.setMinimumHeight(a.dp(29));a.add(p,iconView,0);
        TextView t=text(title,13,a.ink,true,false);t.setGravity(Gravity.CENTER);a.add(p,t,3);
        TextView desc=text(sub,10,a.dim,false,false);desc.setGravity(Gravity.CENTER);a.add(p,desc,4);
        a.action(p,cmd);p.setContentDescription(title+"، "+sub);
        LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(0,-1,1);lp.setMargins(a.dp(2),0,a.dp(2),0);row.addView(p,lp);
    }
    void wide(String title,String sub,String icon,String cmd,boolean warm){
        LinearLayout p=panel(a.body,warm,9);LinearLayout row=a.stack(0);
        TextView i=text("",18,teal,true,false);i.setGravity(Gravity.CENTER);a.symbol(i,icon,a.nightMode?0xff8ce8df:teal,true);row.addView(i,new LinearLayout.LayoutParams(a.dp(36),a.dp(36)));
        LinearLayout c=a.stack(1);line(c,title,16,a.ink,true,false,0);line(c,sub,12,a.dim,false,false,4);a.share(row,c);
        TextView arrow=text("‹",26,a.ink,true,false);arrow.setGravity(Gravity.CENTER);row.addView(arrow,new LinearLayout.LayoutParams(a.dp(27),-2));
        a.add(p,row,0);a.action(p,cmd);
    }
    final class Ring extends View{
        final Paint p=new Paint(3);final int n,total;
        Ring(MainActivity ctx,int n,int total){super(ctx);this.n=n;this.total=total;setImportantForAccessibility(View.IMPORTANT_FOR_ACCESSIBILITY_NO);}
        protected void onDraw(Canvas c){super.onDraw(c);float x=getWidth()/2f,y=getHeight()/2f,r=Math.min(x,y)-a.dp(7);RectF rect=new RectF(x-r,y-r,x+r,y+r);
            p.setStyle(Paint.Style.STROKE);p.setStrokeWidth(a.dp(7));p.setStrokeCap(Paint.Cap.ROUND);p.setColor(a.nightMode?0xff45676f:0xffb1dfe0);c.drawCircle(x,y,r,p);p.setColor(a.nightMode?0xff6fd6cb:teal);c.drawArc(rect,-90,360f*Math.min(n,total)/Math.max(1,total),false,p);
            p.setStyle(Paint.Style.FILL);p.setTextAlign(Paint.Align.CENTER);p.setTypeface(Typeface.create("sans-serif-medium",Typeface.NORMAL));p.setTextSize(a.dp(17));p.setColor(a.ink);c.drawText(Math.round(n*100f/Math.max(1,total))+"%",x,y-(p.ascent()+p.descent())/2,p);
        }
    }
    /** Original vector-like Berlin skyline, drawn once per small header. */
    static final class Skyline extends View{
        Paint p=new Paint(3);Skyline(MainActivity a){super(a);setImportantForAccessibility(View.IMPORTANT_FOR_ACCESSIBILITY_NO);}
        void box(Canvas c,float x,float y,float w,float h,int col){p.setColor(col);c.drawRect(x,y,x+w,y+h,p);}
        protected void onDraw(Canvas c){super.onDraw(c);c.save();c.scale(getWidth()/360f,getHeight()/126f);
            p.setShader(new RadialGradient(38,108,105,new int[]{0xcff6d7a8,0x00f6d7a8},null,Shader.TileMode.CLAMP));c.drawRect(0,34,180,126,p);p.setShader(null);
            int distant=0xff7da9ab,near=0xff426f75,lit=0xffd3bd95;
            for(int j=0;j<9;j++){float x=4+j*14;float h=13+(j*7%15);box(c,x,109-h,12,h,distant);box(c,x+2,108-h,8,2,lit);}
            box(c,22,68,3,47,near);box(c,23,26,1,42,lit);p.setColor(lit);c.drawOval(16,59,31,70,p);box(c,20,70,7,2,near);
            box(c,48,88,29,26,near);p.setColor(lit);c.drawOval(49,76,76,99,p);box(c,61,68,2,11,lit);box(c,53,96,4,13,lit);box(c,63,96,4,13,lit);
            box(c,92,94,27,20,near);for(int j=0;j<4;j++)box(c,95+j*6,97,2,16,lit);
            p.setColor(0x9948a9b0);Path wave=new Path();wave.moveTo(0,118);wave.cubicTo(115,91,246,139,360,66);wave.lineTo(360,126);wave.lineTo(0,126);wave.close();c.drawPath(wave,p);c.restore();
        }
    }
}
