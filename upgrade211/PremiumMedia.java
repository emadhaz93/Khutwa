package app.khutwa.deutsch.lernen;

import android.content.*;
import android.content.res.ColorStateList;
import android.graphics.*;
import android.graphics.drawable.*;
import android.media.MediaPlayer;
import android.os.*;
import android.view.*;
import android.widget.*;
import android.text.*;
import java.io.IOException;
import java.util.*;

/** Native reading/listening shelves. Uses only licensed bundled audio; no TTS fallback. */
final class PremiumMedia {
    final MainActivity a;
    final Handler handler=new Handler(Looper.getMainLooper());
    ArrayList<String[]> tracks=new ArrayList<>(),books=new ArrayList<>();
    MediaPlayer player;boolean ready=false,repeat=false,reveal=true,dragging=false;
    int current=0,offset=0;float speed=1f;String audioQuery="",bookQuery="",category="الكل";
    TextView title,translation,timer,play,status,repeatBtn,speedBtn,revealBtn;
    final Map<String,TextView> filters=new LinkedHashMap<>();
    SeekBar seek;LinearLayout queue,shelf;
    PremiumMedia(MainActivity a){this.a=a;}
    int fg(){return a.nightMode?0xffeaf2ff:0xff17334e;}
    int muted(){return a.nightMode?0xffb9c9de:0xff5d6e83;}
    TextView label(String s,int size,int color,boolean bold,boolean de){
        TextView v=a.label(s,size,color,bold,de);v.setIncludeFontPadding(false);return v;
    }
    void line(LinearLayout p,String s,int size,int color,boolean bold,boolean de,int gap){a.add(p,label(s,size,color,bold,de),gap);}
    LinearLayout panel(LinearLayout p,int tint,int gap){
        LinearLayout b=a.stack(1);b.setPadding(a.dp(12),a.dp(12),a.dp(12),a.dp(12));b.setBackground(Aurora.glass(a,tint,19));Aurora.lift(b,a,2);a.add(p,b,gap);return b;
    }
    TextView control(String s,Runnable run,boolean main){
        TextView v=label(s,13,main?0xff17334e:fg(),true,false);
        v.setGravity(Gravity.CENTER);v.setPadding(a.dp(6),a.dp(4),a.dp(6),a.dp(4));v.setMinHeight(a.dp(48));v.setBackground(main?Aurora.primary(a):Aurora.glass(a,0xffe3e9f6,13));
        v.setFocusable(true);v.setOnClickListener(w->run.run());return v;
    }
    void route(String cmd){try{a.process(cmd,null);}catch(Exception e){a.error(e);}}
    void edit(LinearLayout p,String hint,String value,java.util.function.Consumer<String> listener){
        EditText e=new EditText(a);e.setSingleLine(true);e.setTextSize(14);e.setTextColor(fg());e.setHintTextColor(muted());e.setHint(hint);e.setText(value);e.setPadding(a.dp(12),a.dp(8),a.dp(12),a.dp(8));e.setMinHeight(a.dp(48));e.setBackground(Aurora.glass(a,0xffe3e9f6,14));a.add(p,e,8);
        e.addTextChangedListener(new TextWatcher(){public void beforeTextChanged(CharSequence s,int st,int c,int after){}public void onTextChanged(CharSequence s,int st,int before,int c){listener.accept(s.toString().substring(0,Math.min(s.length(),200)));}public void afterTextChanged(Editable s){}});
    }
    void initAudio()throws IOException{
        if(!tracks.isEmpty())return;
        HashSet<String> seen=new HashSet<>();
        for(String[] r:a.load("intelligent-audio"))if(r.length>=3&&r[0].startsWith("sound/")&&r[0].endsWith(".mp3")&&seen.add(r[0]))tracks.add(r);
        current=Math.min(Math.max(a.number("p211track"),0),Math.max(0,tracks.size()-1));
    }
    void audio()throws IOException{
        stop();initAudio();
        line(a.body,"استوديو الاستماع",23,fg(),true,false,0);line(a.body,tracks.size()+" تسجيلًا بشريًا · دون اتصال",12,muted(),false,false,2);
        if(tracks.isEmpty()){line(a.body,"لا توجد تسجيلات متاحة.",14,fg(),false,false,5);return;}
        LinearLayout hero=a.stack(1);hero.setPadding(a.dp(13),a.dp(13),a.dp(13),a.dp(13));hero.setBackground(Aurora.gradient(a,new int[]{0xff113455,0xff17636e,0xff274b66},22,0xff80b1c3));Aurora.lift(hero,a,4);a.add(a.body,hero,9);
        LinearLayout heading=a.stack(0);TextView icon=label("",16,0xffd9f4ff,true,false);a.symbol(icon,"headphones",0xffd9f4ff,true);icon.setGravity(Gravity.CENTER);icon.setBackground(Aurora.gradient(a,new int[]{0x6699d9ee,0x2269a7c5},16,0x88d4edff));heading.addView(icon,new LinearLayout.LayoutParams(a.dp(60),a.dp(58)));
        LinearLayout names=a.stack(1);line(names,"المقطع المختار",11,0xffd6e9fa,true,false,0);title=label("",18,0xffffffff,true,true);a.add(names,title,4);translation=label("",13,0xffe0eef5,false,false);a.add(names,translation,3);a.share(heading,names);a.add(hero,heading,0);
        seek=new SeekBar(a);seek.setMax(1);seek.setProgressTintList(ColorStateList.valueOf(0xffffc98a));seek.setThumbTintList(ColorStateList.valueOf(0xffffc98a));seek.setEnabled(false);a.add(hero,seek,8);
        seek.setOnSeekBarChangeListener(new SeekBar.OnSeekBarChangeListener(){public void onStartTrackingTouch(SeekBar s){dragging=true;}public void onStopTrackingTouch(SeekBar s){if(ready&&player!=null)try{player.seekTo(s.getProgress());}catch(Exception ignored){}dragging=false;}public void onProgressChanged(SeekBar s,int p,boolean user){if(user&&ready&&player!=null)timer.setText(time(p)+" / "+time(s.getMax()));}});
        timer=label("0:00 / 0:00",12,0xffe1efff,false,true);timer.setTextDirection(View.TEXT_DIRECTION_LTR);a.add(hero,timer,0);
        LinearLayout buttons=a.stack(0);
        a.share(buttons,control("السابق",()->select(Math.max(0,current-1),true),false));
        play=control("تشغيل",()->toggle(),true);a.share(buttons,play);
        a.share(buttons,control("التالي",()->select(Math.min(tracks.size()-1,current+1),true),false));a.add(hero,buttons,5);
        LinearLayout settings=a.stack(0);
        speedBtn=control("1×",()->{speed=speed==.75f?1f:speed==1f?1.25f:.75f;speedBtn.setText(speed+"×");if(ready&&player!=null)try{boolean running=player.isPlaying();player.setPlaybackParams(player.getPlaybackParams().setSpeed(speed));if(!running)player.pause();}catch(Exception e){status.setText("السرعة غير متاحة لهذا التسجيل.");}},false);
        repeatBtn=control("تكرار: لا",()->{repeat=!repeat;repeatBtn.setText(repeat?"تكرار: نعم":"تكرار: لا");},false);
        revealBtn=control("إخفاء المعنى",()->{reveal=!reveal;refresh();renderQueue();},false);a.share(settings,speedBtn);a.share(settings,repeatBtn);a.share(settings,revealBtn);a.add(hero,settings,5);
        status=label("",11,0xffe4efff,false,false);a.add(hero,status,3);
        edit(a.body,"ابحث بالألمانية أو العربية",audioQuery,q->{audioQuery=q;offset=0;renderQueue();});
        queue=a.stack(1);a.add(a.body,queue,7);renderQueue();refresh();
        a.button(a.body,"استيراد 600 ملف صوتي اختياري","go:academy-resources",a.lavender,a.ink);
        a.button(a.body,"قائمة الاستماع السابقة والمصادر","go:classic-audio",a.lavender,a.ink);
    }
    void renderQueue(){
        if(queue==null)return;queue.removeAllViews();ArrayList<Integer> found=new ArrayList<>();
        for(int i=0;i<tracks.size();i++){String[] r=tracks.get(i);if(SearchText.matches(r[1]+" "+r[2],audioQuery))found.add(i);}
        offset=Math.max(0,Math.min(offset,Math.max(0,found.size()-1)));
        line(queue,"قائمة التشغيل · "+found.size()+" نتيجة",16,fg(),true,false,0);
        for(int i=offset;i<Math.min(offset+10,found.size());i++){
            final int index=found.get(i);String[] r=tracks.get(index);
            LinearLayout row=panel(queue,index==current?0xffd7eee9:0xffe5e9f6,5);
            LinearLayout h=a.stack(0);LinearLayout info=a.stack(1);line(info,r[1],14,fg(),true,true,0);if(reveal)line(info,r[2],12,muted(),false,false,2);a.share(h,info);
            TextView b=control(index==current?"▶":"▷",()->select(index,true),index==current);b.setContentDescription("تشغيل "+r[1]);h.addView(b,new LinearLayout.LayoutParams(a.dp(48),a.dp(48)));a.add(row,h,0);
        }
        if(found.isEmpty())line(queue,"لا توجد نتائج مطابقة.",14,muted(),false,false,6);
        LinearLayout pages=a.stack(0);
        TextView prev=control("السابق",()->{offset=Math.max(0,offset-10);renderQueue();},false);prev.setEnabled(offset>0);a.share(pages,prev);
        TextView next=control("المزيد",()->{offset+=10;renderQueue();},false);next.setEnabled(offset+10<found.size());a.share(pages,next);a.add(queue,pages,4);
    }
    String time(int ms){int s=Math.max(0,ms)/1000;return String.format(Locale.ROOT,"%d:%02d",s/60,s%60);}
    void refresh(){
        if(title==null||tracks.isEmpty())return;String[] r=tracks.get(current);title.setText(r[1]);translation.setText(reveal?r[2]:"المعنى مخفي للتدريب");revealBtn.setText(reveal?"إخفاء المعنى":"عرض المعنى");speedBtn.setText(speed+"×");repeatBtn.setText(repeat?"تكرار: نعم":"تكرار: لا");
        play.setText(player==null?"تشغيل":!ready?"جارٍ التحميل":player.isPlaying()?"إيقاف مؤقت":"استئناف");
        if(player==null){seek.setEnabled(false);seek.setProgress(0);timer.setText("0:00 / 0:00");}
    }
    final Runnable tick=new Runnable(){public void run(){if(!ready||player==null)return;try{if(!dragging){seek.setProgress(player.getCurrentPosition());timer.setText(time(player.getCurrentPosition())+" / "+time(player.getDuration()));}handler.postDelayed(this,250);}catch(Exception ignored){}}};
    void toggle(){
        if(player==null){select(current,true);return;}if(!ready)return;
        try{if(player.isPlaying())player.pause();else player.start();refresh();}catch(Exception e){stop();if(status!=null)status.setText("تعذر تشغيل التسجيل.");}
    }
    void select(int i,boolean start){
        if(i<0||i>=tracks.size())return;
        stop();current=i;a.writeInt("p211track",i);refresh();renderQueue();if(!start)return;
        try{
            MediaPlayer p=new MediaPlayer();player=p;status.setText("جارٍ تجهيز المقطع");
            try(android.content.res.AssetFileDescriptor fd=a.getAssets().openFd("data/"+tracks.get(i)[0])){p.setDataSource(fd.getFileDescriptor(),fd.getStartOffset(),fd.getLength());}
            p.setOnPreparedListener(m->{if(player!=m)return;try{ready=true;seek.setMax(Math.max(1,m.getDuration()));seek.setEnabled(true);m.setPlaybackParams(m.getPlaybackParams().setSpeed(speed));m.start();status.setText((current+1)+" / "+tracks.size());refresh();handler.removeCallbacks(tick);handler.post(tick);}catch(Exception e){stop();status.setText("تعذر تشغيل التسجيل.");}});
            p.setOnCompletionListener(m->{if(player!=m)return;int done=current;stop();a.put("p211heard/"+done,"1");if(!a.screen.equals("humanAudio"))return;if(repeat)select(done,true);else if(done+1<tracks.size())select(done+1,true);else{refresh();status.setText("اكتملت قائمة التشغيل.");}});
            p.setOnErrorListener((m,x,y)->{if(player==m){stop();status.setText("تعذر تشغيل التسجيل.");}return true;});
            p.prepareAsync();refresh();
        }catch(Exception e){stop();if(status!=null)status.setText("تعذر فتح التسجيل.");}
    }
    void stop(){
        handler.removeCallbacks(tick);MediaPlayer old=player;player=null;ready=false;dragging=false;
        if(old!=null)try{old.release();}catch(Exception ignored){}
        if(play!=null&&seek!=null&&timer!=null){play.setText("تشغيل");seek.setEnabled(false);seek.setProgress(0);timer.setText("0:00 / 0:00");}
    }
    void initBooks()throws IOException{if(books.isEmpty())for(String[] r:a.load("books"))if(r.length>=3&&r[0].equals("pdf"))books.add(r);}
    String kind(String file){return file.endsWith("-teacher.pdf")?"المعلم":file.endsWith("-student.pdf")?"أوراق العمل":"الكتب";}
    void library()throws IOException{
        initBooks();
        line(a.body,"مكتبة خطوة",24,fg(),true,false,0);line(a.body,"اقرأ، استكشف، ودرّس · "+books.size()+" ملف PDF",13,muted(),false,false,3);
        LinearLayout banner=panel(a.body,0xffd5eee9,9);line(banner,"رحلة القراءة",18,fg(),true,false,0);line(banner,"قصص متدرجة، كتب، ومعجم بين يديك",12,muted(),false,false,2);
        LinearLayout shortcuts=a.stack(0);a.share(shortcuts,control("القصص",()->route("academy:kind:story"),true));a.share(shortcuts,control("المعجم",()->route("go:lex"),false));a.share(shortcuts,control("العبارات",()->route("go:phrases"),false));a.add(banner,shortcuts,6);
        edit(a.body,"ابحث عن كتاب أو مستوى",bookQuery,q->{bookQuery=q;renderShelf();});
        LinearLayout filter=a.stack(0);
        filters.clear();for(String cat:new String[]{"الكل","الكتب","أوراق العمل","المعلم"}){TextView chip=control(cat,()->{category=cat;updateFilters();renderShelf();},category.equals(cat));filters.put(cat,chip);a.share(filter,chip);}
        a.add(a.body,filter,6);updateFilters();shelf=a.stack(1);a.add(a.body,shelf,7);renderShelf();
        LinearLayout extra=panel(a.body,0xffe2e5f7,8);line(extra,"موارد ومهارات",17,fg(),true,false,0);
        for(String[] item:new String[][]{{"كتب الأكاديمية","go:academy-books"},{"مركز المصادر","teaching:library"},{"الحياة في ألمانيا","go:world"},{"مختبر الجمل","go:workshop"},{"كلماتي","go:mywords"},{"المكتبة السابقة · كل الموارد","go:classic-library"}})a.add(extra,control(item[0],()->route(item[1]),false),4);
    }
    void updateFilters(){for(Map.Entry<String,TextView> e:filters.entrySet()){boolean selected=category.equals(e.getKey());e.getValue().setBackground(selected?Aurora.primary(a):Aurora.glass(a,0xffe3e9f6,13));e.getValue().setTextColor(selected?0xff17334e:fg());e.getValue().setSelected(selected);}}
    void renderShelf(){
        if(shelf==null)return;shelf.removeAllViews();ArrayList<String[]> found=new ArrayList<>();
        for(String[] r:books)if((category.equals("الكل")||category.equals(kind(r[1])))&&SearchText.matches(r[1]+" "+r[2],bookQuery))found.add(r);
        line(shelf,category+" · "+found.size()+" ملفًا",16,fg(),true,false,0);
        for(int i=0;i<found.size();i+=2){
            LinearLayout row=a.stack(0);
            for(int j=i;j<Math.min(i+2,found.size());j++){final String[] r=found.get(j);LinearLayout book=a.stack(1);book.setPadding(a.dp(8),a.dp(8),a.dp(8),a.dp(8));book.setBackground(Aurora.glass(a,0xffe5e8f2,17));Aurora.lift(book,a,2);
                LinearLayout cover=a.stack(1);cover.setPadding(a.dp(10),a.dp(12),a.dp(10),a.dp(12));cover.setGravity(Gravity.CENTER_VERTICAL);
                int color=kind(r[1]).equals("المعلم")?0xff6e4b87:kind(r[1]).equals("أوراق العمل")?0xff137d79:0xff22466e;
                cover.setBackground(Aurora.gradient(a,new int[]{color,0xff17334e},11,0xffaab9c8));cover.setMinimumHeight(a.dp(108));
                TextView glyph=label("",14,0xffffd9a8,true,false);a.symbol(glyph,"book",0xffffd9a8,true);a.add(cover,glyph,0);line(cover,r[2],14,0xffffffff,true,false,5);line(cover,"KHUTWA · PDF",10,0xffd3e4f4,false,true,5);a.add(book,cover,0);
                line(book,kind(r[1])+" · دون اتصال",11,muted(),false,false,5);a.add(book,control("فتح الملف",()->route("book:"+r[1]),false),5);a.share(row,book);
            }
            if(i+1==found.size()){View empty=new View(a);a.share(row,empty);}
            a.add(shelf,row,6);
        }
        if(found.isEmpty())line(shelf,"لا توجد ملفات مطابقة.",14,muted(),false,false,6);
    }
}