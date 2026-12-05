package app.khutwa.deutsch.lernen;

import android.view.*;
import android.widget.*;
import android.graphics.Color;
import android.content.res.Configuration;
import android.graphics.drawable.GradientDrawable;
import androidx.recyclerview.widget.RecyclerView;
import androidx.recyclerview.widget.LinearLayoutManager;
import org.json.*;
import java.io.IOException;
import java.util.ArrayList;

/** Native, compact home and recycled Academy catalog. All actions use the existing engine. */
final class NativeShell {
    final MainActivity a;
    FrameLayout host, fixed;
    int navTab=-1;
    boolean navNight;
    String listKey="";
    int listPosition=0,listTop=0;
    RecyclerView listView;
    NativeShell(MainActivity owner){a=owner;}

    void attach(){
        host=new FrameLayout(a);fixed=new FrameLayout(a);fixed.setVisibility(View.GONE);
        host.addView(a.scroll,new FrameLayout.LayoutParams(-1,-1));
        host.addView(fixed,new FrameLayout.LayoutParams(-1,-1));
        a.root.addView(host,new LinearLayout.LayoutParams(-1,0,1f));
    }
    boolean compact(){
        Configuration c=a.getResources().getConfiguration();
        return c.screenHeightDp>=610 && c.screenWidthDp>=320 && c.fontScale<=1.15f;
    }
    void beforePaint(){
        if(listView!=null){
            LinearLayoutManager lm=(LinearLayoutManager)listView.getLayoutManager();
            if(lm!=null){listPosition=Math.max(0,lm.findFirstVisibleItemPosition());View v=lm.findViewByPosition(listPosition);listTop=v==null?0:v.getTop()-listView.getPaddingTop();}
            listView=null;
        }
        boolean useFixed=(a.screen.equals("home")&&compact())||a.screen.equals("academy-list");
        ViewGroup want=useFixed?fixed:a.scroll;
        if(a.body.getParent()!=want){
            if(a.body.getParent() instanceof ViewGroup)((ViewGroup)a.body.getParent()).removeView(a.body);
            if(useFixed)fixed.addView(a.body,new FrameLayout.LayoutParams(-1,-1));
            else a.scroll.addView(a.body,new ScrollView.LayoutParams(-1,-2));
        }
        fixed.setVisibility(useFixed?View.VISIBLE:View.GONE);
        a.scroll.setVisibility(useFixed?View.GONE:View.VISIBLE);
        a.body.setPadding(a.dp(12),a.dp(8),a.dp(12),a.dp(useFixed?6:24));
    }
    void tabs(){
        if(navTab==a.activeTab&&navNight==a.nightMode&&a.dock.getChildCount()==5)return;
        a.tabs();navTab=a.activeTab;navNight=a.nightMode;
    }
    void panelTitle(LinearLayout p,String value,int size){a.design.line(p,value,size,a.ink,true,false,0);}
    void small(LinearLayout p,String value,int size){a.design.line(p,value,size,a.dim,false,false,2);}
    void module(LinearLayout r,String title,String symbol,String cmd,boolean warm){
        TextView t=a.control(title,cmd,a.white,a.ink,13);
        t.setBackground(a.design.glass(warm,15));t.setElevation(a.dp(1));
        t.setPadding(a.dp(5),a.dp(3),a.dp(5),a.dp(3));t.setMinHeight(a.dp(49));
        a.symbol(t,symbol,a.nightMode?0xff8ce8df:0xff087e80,false);a.share(r,t);
    }
    LinearLayout pair(){
        LinearLayout r=a.stack(0);a.add(a.body,r,6);return r;
    }
    void home()throws IOException{
        LinearLayout top=a.stack(0);
        ImageView mark=new ImageView(a);mark.setImageResource(R.drawable.khutwa_brand);
        top.addView(mark,new LinearLayout.LayoutParams(a.dp(38),a.dp(38)));
        LinearLayout words=a.stack(1);a.design.line(words,"خطوة",23,a.ink,true,false,0);
        small(words,"رحلتك لتعلّم الألمانية",11);a.share(top,words);
        TextView level=a.control(a.level,"go:levels",a.lavender,a.ink,13);
        level.setMinHeight(a.dp(44));top.addView(level,new LinearLayout.LayoutParams(a.dp(48),-2));
        a.add(a.body,top,0);

        int done=a.levelScore("done/",a.level),total=18;
        LinearLayout hero=a.design.panel(a.body,false,8);
        LinearLayout row=a.stack(0);LinearLayout info=a.stack(1);
        panelTitle(info,"مسارك التعليمي · "+a.level,15);small(info,done+" من "+total+" درسًا أساسيًا",12);
        a.progressBar(info,done,total);a.share(row,info);
        row.addView(a.design.new Ring(a,done,total),new LinearLayout.LayoutParams(a.dp(57),a.dp(57)));
        a.action(row,"go:progress");a.add(hero,row,0);
        String next=a.next();LinearLayout lesson=a.stack(0);
        try{ImageView art=a.picture(a.lookup(next)[4],64);lesson.addView(art,new LinearLayout.LayoutParams(a.dp(44),a.dp(44)));}catch(Exception ignored){}
        LinearLayout title=a.stack(1);small(title,"تابع من حيث توقفت",11);panelTitle(title,a.lookup(next)[2],16);a.share(lesson,title);
        TextView play=a.control("","go:"+next,a.brand,a.white,13);play.setContentDescription("متابعة التعلّم");a.symbol(play,"play",a.white,false);play.setPadding(0,0,0,0);play.setMinHeight(a.dp(44));
        lesson.addView(play,new LinearLayout.LayoutParams(a.dp(44),a.dp(44)));a.action(lesson,"go:"+next);a.add(hero,lesson,8);

        a.design.line(a.body,"تعلّم بطريقتك",18,a.ink,true,false,8);
        LinearLayout r=pair();module(r,"الأكاديمية","cap","go:academy",false);module(r,"استوديو النطق","mic","go:v7-record",true);
        r=pair();module(r,"القصص التفاعلية","book","academy:kind:story",true);module(r,"مركز الامتحانات","calendar","go:v7-exam",false);
        r=pair();module(r,"مركز الموارد","download","go:academy-resources",false);module(r,"كل الأدوات","grid","go:native-tools",true);

        LinearLayout today=a.design.panel(a.body,true,8);
        LinearLayout daily=a.stack(0);LinearLayout dailyText=a.stack(1);
        panelTitle(dailyText,"خطة اليوم",15);small(dailyText,Math.min(a.dailyCount(),a.dailyGoal())+" / "+a.dailyGoal()+" أنشطة  ·  "+a.due()+" مراجعة",11);a.share(daily,dailyText);
        TextView go=a.control("ابدأ","go:todayHub",a.brand,a.white,13);go.setMinHeight(a.dp(44));daily.addView(go,new LinearLayout.LayoutParams(a.dp(74),-2));
        a.add(today,daily,0);a.action(daily,"go:todayHub");
        if(compact()){
            View spacer=new View(a);a.body.addView(spacer,new LinearLayout.LayoutParams(-1,0,1f));
        }
        LinearLayout quick=pair();module(quick,"المدرّس الذكي","bot","go:v7-coach",false);module(quick,"ترجمة بالكاميرا","camera","go:v7-camera",false);
    }
    void tools()throws IOException{
        a.title("كل الأدوات");
        a.design.wide("استوديو خطوة","النطق والمحادثة ومدينة ألمانيا","mic","go:v7",false);
        a.design.wide("التدريب اليومي","الأهداف والاقتراحات والجلسات المركزة","calendar","go:todayHub",true);
        a.design.wide("مركز الامتحانات","محاكاة الاختبارات ومؤشرات الجاهزية","cap","go:v7-exam",false);
        a.design.wide("المترجم بالكاميرا","التقط نصًا ألمانيًا وترجمه","camera","go:v7-camera",true);
        a.design.wide("مكتبة خطوة","الكتب والقصص والمفردات","library","go:library",false);
        a.design.wide("الأدوات المتقدمة","المزامنة والإعدادات وبقية الأدوات","grid","go:toolbox",false);
    }
    void academyList(Academy academy)throws JSONException{
        String category=academy.actualKind(),band=academy.band;
        String key=category+"/"+band;
        if(!key.equals(listKey)){listKey=key;listPosition=0;listTop=0;}
        ArrayList<JSONObject> items=new ArrayList<>();
        for(int i=0;i<academy.texts.length();i++){
            JSONObject item=academy.texts.getJSONObject(i);
            if(item.getString("kind").equals(category)&&(band.isEmpty()||item.getString("level").equals(band)))items.add(item);
        }
        TextView count=a.label(items.size()+" مادة · "+(band.isEmpty()?"جميع المستويات":band),12,a.dim,false,false);a.add(a.body,count,5);
        if(items.isEmpty())return;
        RecyclerView rv=new RecyclerView(a);listView=rv;rv.setLayoutDirection(View.LAYOUT_DIRECTION_RTL);
        rv.setClipToPadding(false);rv.setPadding(0,a.dp(5),0,a.dp(6));
        rv.setLayoutManager(new LinearLayoutManager(a));rv.setItemAnimator(null);rv.setHasFixedSize(false);
        rv.setAdapter(new CatalogAdapter(academy,items));
        a.body.addView(rv,new LinearLayout.LayoutParams(-1,0,1f));
        ((LinearLayoutManager)rv.getLayoutManager()).scrollToPositionWithOffset(Math.min(listPosition,items.size()-1),listTop);
    }
    final class CatalogAdapter extends RecyclerView.Adapter<CatalogHolder>{
        final Academy academy;final ArrayList<JSONObject> items;
        CatalogAdapter(Academy ac,ArrayList<JSONObject> data){academy=ac;items=data;setHasStableIds(true);}
        public long getItemId(int position){return items.get(position).optString("id").hashCode();}
        public int getItemCount(){return items.size();}
        public CatalogHolder onCreateViewHolder(ViewGroup parent,int type){
            LinearLayout row=a.stack(0);row.setPadding(a.dp(10),a.dp(8),a.dp(10),a.dp(8));row.setMinimumHeight(a.dp(78));
            row.setBackground(a.design.glass(false,16));
            RecyclerView.LayoutParams lp=new RecyclerView.LayoutParams(-1,-2);lp.bottomMargin=a.dp(7);row.setLayoutParams(lp);
            ImageView image=new ImageView(a);image.setScaleType(ImageView.ScaleType.CENTER_CROP);image.setBackground(a.design.glass(true,12));image.setClipToOutline(true);
            row.addView(image,new LinearLayout.LayoutParams(a.dp(62),a.dp(62)));
            LinearLayout copy=a.stack(1);
            TextView meta=a.label("",11,a.dim,false,false),title=a.label("",16,a.ink,true,false),sub=a.label("",13,a.dim,false,true);
            a.add(copy,meta,0);a.add(copy,title,2);a.add(copy,sub,1);a.share(row,copy);
            TextView arrow=a.label("‹",23,a.brand,true,false);arrow.setGravity(Gravity.CENTER);row.addView(arrow,new LinearLayout.LayoutParams(a.dp(23),-2));
            return new CatalogHolder(row,image,meta,title,sub);
        }
        public void onBindViewHolder(CatalogHolder h,int position){
            JSONObject item=items.get(position);String id=item.optString("id");
            boolean completed=false;try{completed=academy.done(item);}catch(JSONException ignored){}
            h.meta.setText(item.optString("level")+(completed?" · مكتمل ✓":" · تدريب"));
            h.title.setText(item.optString("title"));h.sub.setText(item.optString("subtitle"));
            String path=item.optString("kind").equals("story")?academy.coverArt(id):"art/"+item.optString("level")+"-01.webp";
            try{h.image.setImageBitmap(a.cachedBitmap(path,64));}catch(IOException e){h.image.setImageResource(R.drawable.khutwa_brand);}
            a.action(h.itemView,"go:academy-item-"+id);
        }
    }
    static final class CatalogHolder extends RecyclerView.ViewHolder{
        final ImageView image;final TextView meta,title,sub;
        CatalogHolder(View row,ImageView image,TextView meta,TextView title,TextView sub){super(row);this.image=image;this.meta=meta;this.title=title;this.sub=sub;}
    }
}
