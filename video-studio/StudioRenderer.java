package app.khutwa.deutsch.lernen;

import android.graphics.*;
import android.text.*;
import java.util.LinkedHashMap;
import java.util.Map;

/** Original animated vector-like characters rendered directly into the MP4; no remote assets. */
final class StudioRenderer {
    static final int W=720,H=1280;
    private static final int INK=0xff17334a, WHITE=0xfffffcf3, IVORY=0xfffaf6e9,
            TEAL=0xff117c72, MINT=0xffcde8d9, GOLD=0xfff4ce68, CORAL=0xfff48363,
            HAIR=0xff382d32, OUTLINE=0xff102c34;
    final Paint paint=new Paint(Paint.ANTI_ALIAS_FLAG);
    final Map<String,StaticLayout> textCache=new LinkedHashMap<>();
    final StudioTimeline timeline; final boolean preview;
    StudioRenderer(StudioTimeline t){this(t,false);}
    StudioRenderer(StudioTimeline t,boolean preview){timeline=t;this.preview=preview;}
    void frame(Canvas c,int frame){
        StudioTimeline.Part p=timeline.part(frame);float t=frame/(float)StudioTimeline.FPS;
        c.save(); c.scale(c.getWidth()/(float)W,c.getHeight()/(float)H);c.drawColor(IVORY);
        rect(c,0,0,W,15,TEAL);round(c,38,58,105,112,17,TEAL);circle(c,55,84,5,WHITE);circle(c,72,84,5,GOLD);circle(c,89,84,5,WHITE);
        text(c,"خطوة  |  Deutsch",125,48,414,70,34,INK,true,false,2);
        round(c,558,59,680,114,24,MINT);text(c,"A1",565,67,108,38,24,TEAL,false,true,1);
        float y=151;round(c,38,y+7,682,y+295,30,0xffc2cdbf);
        if(p.kind==StudioTimeline.Kind.INTRO){
            round(c,38,y,682,y+295,30,TEAL);text(c,timeline.title,62,y+33,596,170,55,WHITE,true,true,3);
            text(c,"ألماني خطوة بخطوة",70,y+215,580,50,32,GOLD,true,true,1);
        }else if(p.kind==StudioTimeline.Kind.OUTRO){
            round(c,38,y,682,y+295,30,TEAL);text(c,"Sehr gut!",65,y+30,590,88,54,GOLD,false,true,1);
            text(c,"احفظ الفيديو وكرّر الجمل",62,y+134,596,110,42,WHITE,true,true,2);
        }else if(p.kind==StudioTimeline.Kind.QUIZ){
            round(c,38,y,682,y+295,30,GOLD);text(c,"دورك! كيف تقول بالألماني؟",60,y+15,600,69,37,INK,true,true,2);
            text(c,p.scene.ar,65,y+91,590,143,44,INK,true,true,3);
            int count=Math.max(1,4-(frame-p.start)/StudioTimeline.FPS);
            for(int i=0;i<4;i++)circle(c,306+36*i,y+259,9,i<count?TEAL:0xffdfb957);
        }else{
            round(c,38,y,682,y+295,30,INK);
            round(c,59,y+16,209,y+53,17,p.kind==StudioTimeline.Kind.ANSWER?GOLD:0xff365861);
            text(c,p.kind==StudioTimeline.Kind.ANSWER?"الإجابة":p.scene.speaker==0?"آدم":"ليان",62,y+19,144,31,22,p.kind==StudioTimeline.Kind.ANSWER?INK:WHITE,true,true,1);
            text(c,p.scene.de,65,y+64,590,128,53,WHITE,false,true,3);
            line(c,67,y+200,653,y+200,0xff59747a,2);
            text(c,p.scene.ar,65,y+207,590,77,37,GOLD,true,true,2);
        }
        stage(c,t,p,frame);
        String prompt=p.kind==StudioTimeline.Kind.QUIZ?"فكّر قبل ما تظهر الإجابة":p.kind==StudioTimeline.Kind.ANSWER?"ممتاز! كرّرها بصوتك":p.kind==StudioTimeline.Kind.INTRO?"درس قصير من خطوة":p.kind==StudioTimeline.Kind.OUTRO?"الألمانية خطوة بخطوة":"استمع وكرّر بصوتك";
        text(c,prompt,50,1034,620,64,31,INK,true,true,2);
        for(int i=0;i<timeline.totalScenes;i++){
            float w=(610f-(timeline.totalScenes-1)*8)/timeline.totalScenes,x=55+i*(w+8);
            round(c,x,1119,x+w,1130,5,0xffdce1d4);
            if(p.index>=i&&p.kind!=StudioTimeline.Kind.INTRO){
                float v=p.index>i||p.kind!=StudioTimeline.Kind.LINE?1f:(frame-p.start)/(float)(p.end-p.start);
                if(v>.01f)round(c,x,1119,x+Math.max(2,w*v),1130,5,TEAL);
            }
        }
        text(c,"KHUTWA",50,1151,240,38,22,TEAL,false,true,1);
        text(c,"ألماني · عربي",420,1151,250,38,22,TEAL,true,true,1);
        c.restore();
    }
    void stage(Canvas c,float t,StudioTimeline.Part part,int frame){
        c.save();Path clip=new Path();clip.addRoundRect(new RectF(40,478,680,1015),27,27,Path.Direction.CW);c.clipPath(clip);
        int theme=timeline.theme;
        int wall=theme==0?0xffd8e8d8:theme==1?0xffd9e8f4:0xfff2dfc2;
        rect(c,40,478,680,1015,wall);
        if(theme==0){
            round(c,67,516,304,800,83,0xfff6ebcb);
            for(int i=0;i<4;i++){float bx=83+i*52,by=650-(i%2)*43;rect(c,bx,by,bx+44,792,0xffcfbd8e);for(int j=0;j<3;j++)rect(c,bx+9,by+12+j*24,bx+22,by+25+j*24,0xfff4e5bc);}
            rect(c,182,522,187,799,0xffacc6ad);rect(c,68,687,302,693,0xffacc6ad);
            round(c,365,502,650,556,12,TEAL);text(c,"K A F F E E",380,510,255,38,26,WHITE,false,true,1);
            round(c,432,660,635,764,16,0xffe6e0d2);round(c,445,675,618,709,8,0xff526c70);circle(c,468,692,5,GOLD);circle(c,490,692,5,GOLD);
        }else if(theme==1){
            rect(c,56,600,240,875,0xffb1c8dc);rect(c,240,555,410,875,0xffc5d3de);rect(c,413,630,659,875,0xffaec9c2);
            for(int i=0;i<7;i++)for(int j=0;j<4;j++)round(c,74+i*79,636+j*45,102+i*79,661+j*45,4,0xfff7eccd);
            round(c,372,509,650,568,10,0xff225e85);text(c,"STADT",380,518,261,42,28,WHITE,false,true,1);
        }else{
            round(c,70,518,335,722,11,0xff28665d);round(c,79,527,326,712,7,0xff23564f);
            text(c,"DEUTSCH",94,553,220,49,29,WHITE,false,true,1);line(c,103,636,302,636,0xffcbe4d4,3);
            for(int i=0;i<4;i++)rect(c,467+i*28,560,487+i*28,686,new int[]{CORAL,GOLD,TEAL,0xff5884b6}[i]);rect(c,441,682,651,696,0xff94785b);
        }
        rect(c,40,869,680,1015,0xffd4c7a4);
        for(int i=0;i<8;i++)line(c,30+i*97,872,70+i*97,1015,0xffbfb18d,2);
        round(c,286,839,434,971,14,0xffa87959);round(c,267,824,453,846,8,0xffead0ac);
        if(theme==0)cup(c,360,793,t);else if(theme==1){round(c,339,787,381,824,8,0xff457b9e);round(c,350,776,370,792,6,INK);}else{round(c,326,800,393,825,5,TEAL);line(c,359,802,359,822,WHITE,2);}
        float l=timeline.mouth(frame,0),r=timeline.mouth(frame,1);
        boolean left=part.scene!=null&&part.scene.speaker==0&&(part.kind==StudioTimeline.Kind.LINE||part.kind==StudioTimeline.Kind.ANSWER);
        boolean right=part.scene!=null&&part.scene.speaker==1&&(part.kind==StudioTimeline.Kind.LINE||part.kind==StudioTimeline.Kind.ANSWER);
        person(c,196,975,t,false,left,l,part.kind==StudioTimeline.Kind.QUIZ);
        person(c,524,975,t,true,right,r,false);
        round(c,142,979,250,1010,15,WHITE);text(c,"آدم",147,980,98,29,21,INK,true,true,1);
        round(c,470,979,578,1010,15,WHITE);text(c,"ليان",475,980,98,29,21,INK,true,true,1);
        c.restore();
    }
    void cup(Canvas c,float x,float y,float t){oval(c,x+18,y-13,x+42,y+15,OUTLINE);oval(c,x+21,y-9,x+38,y+11,WHITE);round(c,x-29,y-21,x+26,y+30,12,OUTLINE);round(c,x-26,y-18,x+23,y+26,10,WHITE);oval(c,x-26,y-22,x+23,y-7,0xff89583e);
        for(int i=0;i<2;i++){float xx=x-6+i*16;Path p=new Path();p.moveTo(xx,y-27);p.cubicTo(xx+9,y-36,xx-8,y-43,xx+(float)Math.sin(t*3+i)*8,y-53);paint.setStyle(Paint.Style.STROKE);paint.setStrokeWidth(2.5f);paint.setColor(0xff97b4a7);c.drawPath(p,paint);paint.setStyle(Paint.Style.FILL);}
    }
    void person(Canvas c,float x,float floor,float t,boolean woman,boolean active,float mouth,boolean confused){
        c.save();c.translate(x,floor-361+(float)Math.sin(t*3+(woman?1.4:0))*(active?5:2));
        int skin=woman?0xffd58a60:0xffeca97d,shirt=woman?TEAL:CORAL,pants=0xff34515e;
        oval(c,-83,350,83,370,0xffb5c7af);
        round(c,-53,239,-8,334,17,OUTLINE);round(c,-49,240,-11,331,15,pants);
        round(c,8,239,53,334,17,OUTLINE);round(c,11,240,49,331,15,pants);
        round(c,-65,323,-1,350,13,OUTLINE);round(c,-61,327,-5,346,10,WHITE);
        round(c,1,323,65,350,13,OUTLINE);round(c,5,327,61,346,10,WHITE);
        float hand=active?164+(float)Math.sin(t*6)*12:224;
        arm(c,-51,143,-77,190,woman&&active?-92:-82,woman?hand:225,shirt,skin);
        arm(c,51,143,76,185,!woman&&active?91:82,!woman?hand:225,shirt,skin);
        round(c,-64,122,64,270,36,OUTLINE);round(c,-60,126,60,266,33,shirt);
        if(woman){round(c,-37,166,37,261,13,OUTLINE);round(c,-33,169,33,256,10,GOLD);line(c,-39,136,-24,175,GOLD,11);line(c,39,136,24,175,GOLD,11);round(c,-20,215,20,248,7,0xffdcb254);}
        else{line(c,-27,133,0,157,0xffb7574b,8);line(c,0,157,27,133,0xffb7574b,8);line(c,-10,156,-13,183,WHITE,3);line(c,10,156,13,183,WHITE,3);round(c,-31,208,31,246,12,0xffe76f56);}
        round(c,-19,99,19,136,10,OUTLINE);round(c,-15,100,15,134,9,skin);
        if(woman){round(c,-75,-18,75,116,46,HAIR);}
        oval(c,-80,38,-53,73,OUTLINE);oval(c,-77,41,-55,69,skin);oval(c,53,38,80,73,OUTLINE);oval(c,55,41,77,69,skin);
        round(c,-67,-14,67,120,52,OUTLINE);round(c,-63,-10,63,116,49,skin);
        if(woman){Path hair=new Path();hair.moveTo(-65,25);hair.lineTo(-67,-9);hair.quadTo(0,-65,65,-7);hair.lineTo(65,29);hair.lineTo(31,2);hair.quadTo(-10,34,-65,25);hair.close();paint.setColor(HAIR);c.drawPath(hair,paint);circle(c,70,69,5,GOLD);}
        else{for(int i=0;i<5;i++){float bx=-47+i*23,by=-12-(float)Math.sin(i*Math.PI/4)*25;circle(c,bx,by,27,HAIR);}round(c,-61,-14,61,15,13,HAIR);}
        boolean blink=(t+(woman?1.8:.4))%4.4<.12;
        for(int i=-1;i<=1;i+=2){float xx=i*30;line(c,xx-10,31,xx+10,confused?27:31,HAIR,4);
            if(blink)line(c,xx-10,49,xx+10,49,HAIR,4);
            else{oval(c,xx-13,38,xx+13,63,WHITE);circle(c,xx+(woman?-3:3),50,6,INK);circle(c,xx+(woman?-1:5),47,2,WHITE);}
            oval(c,xx-9,70,xx+9,79,0xffe47b6a);}
        circle(c,0,63,4,0xffb3654c);
        if(mouth>.08f){float h=4+mouth*15;oval(c,-13,87-h/2,13,87+h/2,HAIR);}
        else if(confused){line(c,-11,90,0,86,HAIR,4);line(c,0,86,11,90,HAIR,4);}
        else{paint.setColor(HAIR);paint.setStyle(Paint.Style.STROKE);paint.setStrokeWidth(4);c.drawArc(-17,74,17,97,0,180,false,paint);paint.setStyle(Paint.Style.FILL);}
        c.restore();
    }
    void arm(Canvas c,float x,float y,float ex,float ey,float hx,float hy,int color,int skin){line(c,x,y,ex,ey,OUTLINE,27);line(c,ex,ey,hx,hy,OUTLINE,27);line(c,x,y,ex,ey,color,20);line(c,ex,ey,hx,hy,color,20);circle(c,hx,hy,14,OUTLINE);circle(c,hx,hy,11,skin);}
    void text(Canvas c,String value,float x,float y,int width,int height,int size,int col,boolean rtl,boolean bold,int maxLines){
        String key=value+"|"+width+"|"+height+"|"+size+"|"+col+"|"+rtl+"|"+bold+"|"+maxLines;
        StaticLayout layout=textCache.get(key);
        if(layout==null){
            TextPaint text=new TextPaint(Paint.ANTI_ALIAS_FLAG);
            text.setTypeface(Typeface.create("sans-serif",bold?Typeface.BOLD:Typeface.NORMAL));text.setColor(col);
            for(int s=size;s>=14;s-=2){
                text.setTextSize(s);
                layout=StaticLayout.Builder.obtain(value,0,value.length(),text,width).setAlignment(Layout.Alignment.ALIGN_CENTER)
                    .setTextDirection(rtl?TextDirectionHeuristics.RTL:TextDirectionHeuristics.LTR).setIncludePad(false).setLineSpacing(0,1.08f).build();
                if(layout.getLineCount()<=maxLines&&layout.getHeight()<=height)break;
            }
            textCache.put(key,layout);
        }
        c.save();c.clipRect(x,y,x+width,y+height);c.translate(x,y+(height-layout.getHeight())/2f);layout.draw(c);c.restore();
    }
    void rect(Canvas c,float a,float b,float x,float y,int color){paint.setColor(color);c.drawRect(a,b,x,y,paint);}
    void round(Canvas c,float a,float b,float x,float y,float r,int color){paint.setColor(color);c.drawRoundRect(a,b,x,y,r,r,paint);}
    void circle(Canvas c,float x,float y,float r,int color){paint.setColor(color);c.drawCircle(x,y,r,paint);}
    void oval(Canvas c,float a,float b,float x,float y,int color){paint.setColor(color);c.drawOval(a,b,x,y,paint);}
    void line(Canvas c,float a,float b,float x,float y,int color,float w){paint.setColor(color);paint.setStrokeWidth(w);paint.setStrokeCap(Paint.Cap.ROUND);c.drawLine(a,b,x,y,paint);}
}
