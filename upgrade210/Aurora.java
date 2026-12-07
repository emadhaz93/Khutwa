package app.khutwa.deutsch.lernen;

import android.graphics.*;
import android.graphics.drawable.Drawable;
import android.graphics.drawable.GradientDrawable;
import android.view.*;
import android.widget.*;

/** Original native drawing primitives for the approved 2027 visual direction.
 * No screenshots as buttons, no fake blur, no animation loop or network dependency. */
final class Aurora {
    static final int NAVY=0xff0f2f54, DEEP=0xff08233f, TEAL=0xff168d91, GOLD=0xffffc98a;
    static GradientDrawable gradient(MainActivity a,int[] colors,int radius,int stroke){
        GradientDrawable d=new GradientDrawable(GradientDrawable.Orientation.TL_BR,colors);
        d.setCornerRadius(a.dp(radius));if(stroke!=0)d.setStroke(a.dp(1),stroke);return d;
    }
    static GradientDrawable glass(MainActivity a,int color,int radius){
        return gradient(a,a.nightMode?new int[]{0xff304459,0xff1d3046}:new int[]{0xfffffdfc,color,0xfff7f6fb},radius,a.nightMode?0xff4b6279:0xfffefefe);
    }
    static GradientDrawable primary(MainActivity a){return gradient(a,new int[]{0xffffe0af,0xffffc582,0xfff3a64f},17,0xffffe9c7);}
    static GradientDrawable selected(MainActivity a){return gradient(a,new int[]{0xffba976e,0xff294a68,0xff102e4f},17,0xffb7aa98);}
    static void lift(View view,MainActivity a,int elevation){
        view.setElevation(a.dp(elevation));view.setOutlineAmbientShadowColor(0xff7384a2);view.setOutlineSpotShadowColor(0xff667b9c);
    }
    static final class Backdrop extends Drawable{
        final Paint p=new Paint(Paint.ANTI_ALIAS_FLAG);final String mode;final boolean dark;
        Backdrop(String mode,boolean dark){this.mode=mode;this.dark=dark;}
        @Override public void draw(Canvas c){
            Rect b=getBounds();float w=b.width(),h=b.height();if(w<=0||h<=0)return;
            c.save();c.translate(b.left,b.top);
            boolean top=mode.equals("home")||mode.equals("study-tools");
            int[] base=dark?new int[]{0xff071d36,0xff132d47,0xff20344d}:top?new int[]{0xff082b50,0xff175568,0xffd9deeb,0xfff8f3f0,0xffeceaf6}:mode.equals("study-path")?new int[]{0xff89cce1,0xffcbe5ed,0xfff1f1f5,0xfff4edf0}:new int[]{0xffe0eaf5,0xfffaf6f1,0xffe9e8f3};
            float[] stops=dark?null:top?new float[]{0f,.30f,.47f,.70f,1f}:mode.equals("study-path")?new float[]{0f,.19f,.40f,1f}:null;
            p.setAlpha(255);p.setShader(new LinearGradient(0,0,w*.38f,h,base,stops,Shader.TileMode.CLAMP));c.drawRect(0,0,w,h,p);p.setShader(null);
            glow(c,w*.15f,h*.20f,w*.68f,top?0x505cc4df:0x65ffffff);
            glow(c,w*.92f,h*.53f,w*.75f,0x50ffc99d);
            glow(c,w*.12f,h*.85f,w*.72f,0x549a9fe0);
            if(top){Path wave=new Path();wave.moveTo(0,h*.08f);wave.cubicTo(w*.30f,h*.22f,w*.64f,h*.01f,w,h*.13f);wave.lineTo(w,0);wave.lineTo(0,0);wave.close();p.setColor(0x227dd9ec);c.drawPath(wave,p);
                Path bottom=new Path();bottom.moveTo(0,h*.37f);bottom.cubicTo(w*.25f,h*.25f,w*.75f,h*.48f,w,h*.30f);bottom.lineTo(w,h*.51f);bottom.cubicTo(w*.58f,h*.62f,w*.3f,h*.38f,0,h*.55f);bottom.close();p.setColor(0x17ffffff);c.drawPath(bottom,p);}
            c.restore();
        }
        void glow(Canvas c,float x,float y,float radius,int col){p.setAlpha(255);p.setShader(new RadialGradient(x,y,Math.max(1,radius),new int[]{col,0},null,Shader.TileMode.CLAMP));c.drawCircle(x,y,radius,p);p.setShader(null);}
        @Override public void setAlpha(int alpha){p.setAlpha(alpha);}
        @Override public void setColorFilter(ColorFilter filter){p.setColorFilter(filter);}
        @Override public int getOpacity(){return PixelFormat.TRANSLUCENT;}
    }
    /** Draw the translucent book-layers emblem from the visual reference as an original vector scene. */
    static final class BookGlass extends View{
        final Paint p=new Paint(3);BookGlass(MainActivity a){super(a);setImportantForAccessibility(IMPORTANT_FOR_ACCESSIBILITY_NO);}
        @Override protected void onDraw(Canvas c){super.onDraw(c);c.save();c.scale(getWidth()/140f,getHeight()/110f);
            for(int i=0;i<3;i++){
                float x=13+i*12,y=43-i*11;Path q=new Path();q.moveTo(x,y+27);q.lineTo(x+73,y+5);q.lineTo(x+114,y+25);q.lineTo(x+38,y+49);q.close();
                p.setShader(new LinearGradient(x,y,x+114,y+49,new int[]{0x609be8ff,0x60a3b8ff,0xaaffbf77},null,Shader.TileMode.CLAMP));p.setStyle(Paint.Style.FILL);c.drawPath(q,p);p.setShader(null);
                p.setStyle(Paint.Style.STROKE);p.setStrokeWidth(1.6f);p.setColor(0xccd6edff);c.drawPath(q,p);
            }
            Path q=new Path();q.moveTo(32,67);q.lineTo(32,24);q.quadTo(32,17,39,15);q.lineTo(104,1);q.quadTo(113,0,113,8);q.lineTo(113,52);q.lineTo(32,73);q.close();
            p.setShader(new LinearGradient(35,12,113,73,new int[]{0x8093deff,0x707b9cf5,0x5098d7ff},null,Shader.TileMode.CLAMP));p.setStyle(Paint.Style.FILL);c.drawPath(q,p);p.setShader(null);p.setStyle(Paint.Style.STROKE);p.setColor(0xffc5eaff);p.setStrokeWidth(1.7f);c.drawPath(q,p);
            Path book=new Path();book.moveTo(50,31);book.quadTo(64,22,75,28);book.quadTo(85,17,99,21);book.lineTo(99,43);book.quadTo(85,40,75,51);book.quadTo(63,44,50,52);book.close();book.moveTo(75,28);book.lineTo(75,51);p.setColor(0xfff4faff);c.drawPath(book,p);p.setStyle(Paint.Style.FILL);c.restore();
        }
    }

    /** Compact original vector landscape inspired by the approved mountain/castle scene. */
    static final class Landscape extends View {
        final Paint p=new Paint(3);
        Landscape(MainActivity a){super(a);setImportantForAccessibility(IMPORTANT_FOR_ACCESSIBILITY_NO);}
        void shape(Canvas c,int col,float... xy){Path q=new Path();q.moveTo(xy[0],xy[1]);for(int i=2;i<xy.length;i+=2)q.lineTo(xy[i],xy[i+1]);q.close();p.setColor(col);c.drawPath(q,p);}
        void rect(Canvas c,int col,float x,float y,float w,float h){p.setColor(col);c.drawRect(x,y,x+w,y+h,p);}
        @Override protected void onDraw(Canvas c){super.onDraw(c);c.save();c.scale(getWidth()/360f,getHeight()/100f);
            p.setShader(new LinearGradient(0,0,0,100,new int[]{0xff9bd9ee,0xffe2f0f2},null,Shader.TileMode.CLAMP));c.drawRect(0,0,360,100,p);p.setShader(null);
            p.setColor(0x70ffffff);c.drawOval(20,10,85,23,p);c.drawOval(230,12,310,23,p);
            shape(c,0xffa0c1db,0,66,42,36,80,54,124,20,167,52,218,29,257,61,311,22,360,56,360,100,0,100);
            shape(c,0xff759ebc,0,82,47,57,97,72,154,42,201,76,260,47,312,66,360,43,360,100,0,100);
            shape(c,0xff437d91,0,82,50,70,108,86,180,63,235,80,286,64,360,83,360,100,0,100);
            shape(c,0xff367c6c,0,91,44,81,83,84,126,74,177,94,230,84,290,93,360,81,360,100,0,100);
            rect(c,0xffe7d9b8,37,43,58,34);rect(c,0xffbba993,33,49,10,32);rect(c,0xfff1e6cb,92,37,12,44);
            rect(c,0xffeedfc4,47,32,14,45);rect(c,0xfff3e4cb,74,26,12,51);
            shape(c,0xff31566d,29,48,38,32,46,48);shape(c,0xff31566d,44,33,54,16,64,33);shape(c,0xff31566d,70,27,80,10,90,27);shape(c,0xff31566d,89,38,98,20,107,38);
            for(int i=0;i<4;i++)rect(c,0xff718395,43+i*13,54,4,8);
            rect(c,0xff64768b,51,41,4,8);rect(c,0xff64768b,78,33,4,8);rect(c,0xff64768b,96,44,4,8);rect(c,0xff657c84,62,64,7,13);
            for(int i=0;i<20;i++){int x=(i*37)%360,y=87+(i%3)*3;shape(c,i%2==0?0xff3b7166:0xff285f5c,x-5,y+4,x,y-10,x+6,y+4);}
            c.restore();}
    }
}
