package app.khutwa.deutsch.lernen;
import android.app.Activity;
import android.content.Intent;
import android.media.MediaPlayer;
import android.widget.LinearLayout;
import org.json.*;
import java.io.*;
import java.security.MessageDigest;
import java.util.*;
import java.util.zip.ZipInputStream;
import java.util.zip.ZipEntry;

/** Academy is additive. Original routes, preferences and content remain intact. */
final class Academy {
    final MainActivity a;
    JSONArray texts,verbs;
    String band="",kind="lesson",query="";
    int offset=0;
    MediaPlayer extraPlayer;
    boolean importing;
    String importStatus="";
    Academy(MainActivity owner){a=owner;}
    void btn(LinearLayout p,String label,String cmd){a.button(p,label,cmd,a.lavender,a.ink);}
    void main(LinearLayout p,String label,String cmd){a.button(p,label,cmd,a.brand,a.white);}
    void note(String s){a.line(a.body,s,15,a.dim,false,false);}
    void repaint(){if(!a.isDestroyed())try{a.paint();}catch(Exception e){a.error(e);}}
    JSONArray json(String name)throws IOException,JSONException{
        try(InputStream in=a.getAssets().open("data/academy/"+name+".json");ByteArrayOutputStream b=new ByteArrayOutputStream()){
            byte[] buf=new byte[4096];int n;while((n=in.read(buf))!=-1)b.write(buf,0,n);
            return new JSONArray(b.toString("UTF-8"));
        }
    }
    void init() throws IOException,JSONException{if(texts==null)texts=json("texts");if(verbs==null)verbs=json("verbs");}
    void homeLink(){
        LinearLayout c=a.card(a.dark);
        a.line(c,"أكاديمية خطوة · 8.0",25,a.white,true,false);
        a.line(c,"منهج موسّع · قصص · قواعد · كتب تفاعلية",15,0xffd8efed,false,false);
        main(c,"ادخل الأكاديمية","go:academy");
    }
    void page()throws IOException{
        try{
            init();String s=a.screen;
            if(s.equals("academy"))hub();
            else if(s.equals("academy-list"))list();
            else if(s.startsWith("academy-item-"))detail(s.substring(13));
            else if(s.equals("academy-verbs"))verbList();
            else if(s.startsWith("academy-verb-"))verb(Integer.parseInt(s.substring(13)));
            else if(s.equals("academy-words"))words();
            else if(s.equals("academy-books"))books();
            else if(s.startsWith("academy-book-"))book(s.substring(13));
            else if(s.equals("academy-resources"))resources();
            else if(s.equals("academy-radio"))radio();
        }catch(JSONException e){throw new IOException(e);}
    }
    boolean done(JSONObject item)throws JSONException{
        JSONArray qs=item.getJSONArray("questions");String k="academy/"+item.getString("id")+"/";
        for(int i=0;i<qs.length();i++)if(!a.get(k+i).equals(String.valueOf(qs.getJSONObject(i).getInt("answer"))))return false;
        return qs.length()>0;
    }
    void hub()throws JSONException{
        a.title("أكاديمية خطوة");
        int complete=0;for(int i=0;i<texts.length();i++)if(done(texts.getJSONObject(i)))complete++;
        LinearLayout c=a.card(a.mint);a.line(c,"مسارك الموسّع · "+complete+" / "+texts.length(),22,a.green,true,false);
        a.progressBar(c,complete,texts.length());a.line(c,"هذه الدفعة الجديدة تضاف إلى المنهج الأصلي ولا تستبدله.",14,a.ink,false,false);
        main(c,"تابع حسب مستواك","academy:next");
        String[] titles={"الدروس المفصلة","القصص المتدرجة","القراءات المهنية والجامعية","موسوعة القواعد"};
        String[] kinds={"lesson","story","article","grammar"};
        for(int i=0;i<kinds.length;i++)btn(a.body,titles[i],"academy:kind:"+kinds[i]);
        btn(a.body,"كتب الأكاديمية · 6 مستويات","go:academy-books");
        btn(a.body,"الأفعال وتصريفاتها","go:academy-verbs");
        btn(a.body,"معجم الأكاديمية","go:academy-words");
        btn(a.body,"إذاعة التسجيلات البشرية","go:academy-radio");
        btn(a.body,"مركز الموارد دون إنترنت","go:academy-resources");
        btn(a.body,"المنهج الأصلي","go:levels");btn(a.body,"استوديو خطوة والأدوات السابقة","go:v7");
    }
    String actualKind(){return kind.equals("grammar")?"lesson":kind;}
    void list()throws JSONException{
        a.title(kind.equals("story")?"مكتبة القصص":kind.equals("article")?"العمل والجامعة":kind.equals("grammar")?"موسوعة القواعد":"الدروس المفصلة");
        LinearLayout r=a.row();a.chip(r,"الكل","academy:band:",band.isEmpty());a.chip(r,"A1","academy:band:A1",band.equals("A1"));a.chip(r,"A2","academy:band:A2",band.equals("A2"));a.chip(r,"B1","academy:band:B1",band.equals("B1"));
        r=a.row();a.chip(r,"B2","academy:band:B2",band.equals("B2"));a.chip(r,"C1","academy:band:C1",band.equals("C1"));a.chip(r,"C2","academy:band:C2",band.equals("C2"));
        for(int i=0;i<texts.length();i++){JSONObject t=texts.getJSONObject(i);if(!t.getString("kind").equals(actualKind())||(!band.isEmpty()&&!band.equals(t.getString("level"))))continue;
            LinearLayout c=a.card(a.white);a.line(c,t.getString("level")+" · "+(done(t)?"✓ مكتمل":"تدريب"),13,a.brand,true,false);
            a.line(c,t.getString("title"),20,a.ink,true,false);a.line(c,t.getString("subtitle"),16,a.dim,false,true);
            main(c,"افتح المادة","go:academy-item-"+t.getString("id"));
        }
    }
    JSONObject find(String id)throws JSONException{for(int i=0;i<texts.length();i++){JSONObject t=texts.getJSONObject(i);if(t.getString("id").equals(id))return t;}throw new JSONException("Unknown lesson");}
    void detail(String id)throws JSONException{
        JSONObject t=find(id);String key="academy/"+id+"/";
        a.title(t.getString("title"));note(t.getString("level")+" · "+t.getString("subtitle"));
        if(t.has("explain"))a.line(a.card(a.white),t.getString("explain"),18,a.ink,false,false);
        JSONArray pairs=t.getJSONArray("pairs");
        for(int i=0;i<pairs.length();i++){
            JSONArray p=pairs.getJSONArray(i);LinearLayout c=a.card(a.white);
            a.line(c,p.getString(0),19,a.ink,false,true);
            btn(c,a.has(key+"translation/"+i)?"إخفاء الترجمة":"كشف الترجمة","academy:toggle:"+key+"translation/"+i);
            if(a.has(key+"translation/"+i))a.line(c,p.getString(1),17,a.ink,false,false);
        }
        a.heading("مفردات أساسية");JSONArray w=t.getJSONArray("words");
        LinearLayout vc=a.card(a.white);
        for(int i=0;i<w.length();i++){JSONArray p=w.getJSONArray(i);a.line(vc,p.getString(0)+"  ·  "+p.getString(1),17,a.ink,false,false);}
        a.heading("اختبار الفهم");JSONArray qs=t.getJSONArray("questions");int at=0;
        while(at<qs.length()&&a.get(key+at).equals(String.valueOf(qs.getJSONObject(at).getInt("answer"))))at++;
        a.progressBar(a.body,at,qs.length());
        if(at==qs.length()){a.line(a.card(a.mint),"أحسنت! اكتملت المادة.",21,a.green,true,false);btn(a.body,"إعادة الاختبار","academy:reset:"+id);}
        else{
            JSONObject q=qs.getJSONObject(at);LinearLayout c=a.card(a.white);
            a.line(c,"سؤال "+(at+1)+" / "+qs.length(),14,a.brand,true,false);
            a.line(c,q.getString("text"),19,a.ink,true,false);
            JSONArray options=q.getJSONArray("options");
            for(int i=0;i<options.length();i++)btn(c,options.getString(i),"academy:answer:"+id+":"+at+":"+i);
            if(a.has(key+at))a.line(c,"حاول مرة أخرى: "+q.getString("why"),16,a.alertInk,false,false);
            if(at>0)a.line(c,"السؤال السابق: "+qs.getJSONObject(at-1).getString("why"),15,a.green,false,false);
        }
        a.heading("تطبيق كتابي");
        note(t.getString("kind").equals("lesson")?"اكتب ثلاث جمل جديدة باستخدام القاعدة والمفردات.":"لخّص النص بالألمانية، واستخدم كلمتين من مفرداته.");
        a.inputBox(a.body,key+"writing",a.get(key+"writing"),"Schreibe hier ...");
        btn(a.body,"حفظ مسودتي","academy:save");
        note("الكتابة تدريب ذاتي؛ لا تُحتسب درجة تلقائية لها.");
    }
    void verbList()throws JSONException{
        a.title("موسوعة الأفعال");
        note("تصريف الحاضر بالترتيب ich, du, er/sie/es, wir, ihr, sie/Sie، والماضي واسم المفعول.");
        for(int i=0;i<verbs.length();i++){JSONObject v=verbs.getJSONObject(i);btn(a.body,v.getString("de")+" · "+v.getString("ar"),"go:academy-verb-"+i);}
    }
    void verb(int i)throws JSONException{
        JSONObject v=verbs.getJSONObject(i);a.title(v.getString("de"));note(v.getString("ar"));
        LinearLayout c=a.card(a.white);String[] persons={"ich","du","er / sie / es","wir","ihr","sie / Sie"};
        for(int j=0;j<6;j++)a.line(c,persons[j]+"   "+v.getJSONArray("present").getString(j),19,a.ink,false,true);
        a.line(c,"Präteritum: "+v.getString("past")+"   ·   Partizip II: "+v.getString("participle"),17,a.ink,false,true);
        a.line(c,"الفعل المساعد: "+v.getString("aux"),16,a.dim,false,false);
        a.line(c,v.getString("example"),19,a.ink,true,true);a.line(c,v.getString("translation"),17,a.ink,false,false);
        btn(c,"تدريب القواعد","academy:kind:grammar");
    }
    void words()throws JSONException{
        a.title("معجم الأكاديمية");
        a.inputBox(a.body,"academyQuery",query,"ابحث بالعربية أو الألمانية");
        btn(a.body,"بحث","academy:search");
        LinkedHashMap<String,String> all=new LinkedHashMap<>();
        for(int i=0;i<texts.length();i++){JSONArray w=texts.getJSONObject(i).getJSONArray("words");for(int j=0;j<w.length();j++){JSONArray p=w.getJSONArray(j);all.put(p.getString(0),p.getString(1));}}
        for(int i=0;i<verbs.length();i++){JSONObject v=verbs.getJSONObject(i);all.put(v.getString("de"),v.getString("ar"));}
        int count=0, shown=0;String q=query.toLowerCase(Locale.ROOT);
        for(Map.Entry<String,String> e:all.entrySet())if((e.getKey()+" "+e.getValue()).toLowerCase(Locale.ROOT).contains(q)){
            if(count++<offset||shown>=24)continue;
            shown++;LinearLayout c=a.card(a.white);a.line(c,e.getKey(),19,a.ink,true,true);a.line(c,e.getValue(),16,a.ink,false,false);
        }
        note(count+" نتيجة");LinearLayout r=a.row();if(offset>0)a.chip(r,"السابق","academy:offset:-24",false);if(offset+24<count)a.chip(r,"التالي","academy:offset:24",true);
        btn(a.body,"المعجم الأصلي الكامل","go:lex");
    }
    void books(){
        a.title("كتب الأكاديمية التفاعلية");note("ست كتيبات تأسيسية تُجمع من المواد الجديدة، وليست كتب PDF مستقلة.");
        for(String l:new String[]{"A1","A2","B1","B2","C1","C2"})btn(a.body,"كتاب "+l+" · قواعد وقراءة وتدريب","go:academy-book-"+l);
        btn(a.body,"مكتبة الكتب السابقة","go:library");
    }
    void book(String level)throws JSONException{
        a.title("كتاب الأكاديمية · "+level);
        for(int i=0;i<texts.length();i++){JSONObject t=texts.getJSONObject(i);if(t.getString("level").equals(level))btn(a.body,t.getString("title"),"go:academy-item-"+t.getString("id"));}
    }
    ArrayList<String[]> packIndex()throws IOException{
        try{return a.load("academy-pack-index");}catch(IOException e){return new ArrayList<>();}
    }
    File packDir(){return new File(a.getFilesDir(),"academy-audio");}
    boolean installed(){return new File(packDir(),".ready").isFile();}
    void resources()throws IOException{
        a.title("مركز الموارد");
        note("الدروس والقصص الجديدة والقواعد متاحة دون اتصال فور تثبيت التطبيق.");
        ArrayList<String[]> idx=packIndex();
        if(idx.isEmpty()){note("حزمة صوتية إضافية لم تتوفر في هذا البناء.");return;}
        LinearLayout c=a.card(a.white);a.line(c,"حزمة صوت بشري إضافية · "+idx.size()+" تسجيلًا",19,a.ink,true,false);
        a.line(c,installed()?"مُثبّتة · دون اتصال":"تنزيل منفصل لتقليل حجم APK",15,a.dim,false,false);
        if(importing)note("جارٍ التحقق من الحزمة…");
        else{
            btn(c,"صفحة تنزيل الحزمة من GitHub","url:https://github.com/emadhaz93/Khutwa/actions/workflows/build-v8.yml");
            btn(c,"استيراد ملف Academy-Human-Audio.zip","academy:import");
            if(installed())main(c,"استمع الآن","go:academy-radio");
        }
        if(!importStatus.isEmpty())note(importStatus);
    }
    void radio()throws IOException{
        a.title("إذاعة الأكاديمية · أصوات بشرية");
        btn(a.body,"مكتبة التسجيلات البشرية الأصلية","go:v7-audio");
        btn(a.body,"التسجيلات الإضافية · إدارة الحزمة","go:academy-resources");
        if(!installed())return;
        ArrayList<String[]> idx=packIndex();
        int start=Math.min(Math.max(0,a.number("academyAudioOffset")),Math.max(0,idx.size()-1));
        for(int i=start;i<Math.min(idx.size(),start+12);i++){String[] x=idx.get(i);LinearLayout c=a.card(a.white);a.line(c,x[1],18,a.ink,false,true);main(c,"استمع","academy:play:"+i);}
        LinearLayout r=a.row();if(start>0)a.chip(r,"السابق","academy:audio:-12",false);if(start+12<idx.size())a.chip(r,"التالي","academy:audio:12",true);
        btn(a.body,"إيقاف التشغيل","academy:stop");
        note("Thorsten-Voice، تسجيل بشري CC0. النصوص الألمانية من المصدر؛ لا توجد ترجمة بشرية معتمدة لهذه الحزمة بعد.");
    }
    void stop(){if(extraPlayer!=null){extraPlayer.release();extraPlayer=null;}}
    static String hex(byte[] b){StringBuilder s=new StringBuilder();for(byte v:b)s.append(String.format(Locale.ROOT,"%02x",v&255));return s.toString();}
    static void clean(File f){if(f.isDirectory()){File[] files=f.listFiles();if(files!=null)for(File x:files)clean(x);}f.delete();}
    void loadPack(android.net.Uri uri){
        if(importing)return;importing=true;importStatus="";repaint();
        new Thread(()->{
            File zip=new File(a.getCacheDir(),"academy-pack.tmp"), temp=new File(a.getFilesDir(),"academy-audio-stage");
            String message;
            try{
                ArrayList<String[]> idx=packIndex();String expected=a.load("academy-pack-hash").get(0)[0];
                MessageDigest md=MessageDigest.getInstance("SHA-256");
                try(InputStream in=a.getContentResolver().openInputStream(uri);OutputStream out=new FileOutputStream(zip)){
                    if(in==null)throw new IOException();byte[] b=new byte[8192];int n;long total=0;
                    while((n=in.read(b))!=-1){total+=n;if(total>100_000_000)throw new IOException("too large");md.update(b,0,n);out.write(b,0,n);}
                }
                if(!hex(md.digest()).equals(expected))throw new IOException("wrong pack hash");
                HashMap<String,String> allowed=new HashMap<>();for(String[] x:idx)allowed.put(x[0],x[2]);
                clean(temp);if(!temp.mkdir())throw new IOException();Set<String> seen=new HashSet<>();
                try(ZipInputStream z=new ZipInputStream(new FileInputStream(zip))){ZipEntry e;while((e=z.getNextEntry())!=null){
                    String name=e.getName();if(name.equals("LICENSE.txt")||name.equals("manifest.tsv"))continue;
                    if(!allowed.containsKey(name)||!name.matches("tv8-[0-9]+[.]mp3")||!seen.add(name))throw new IOException("invalid file");
                    md.reset();try(OutputStream o=new FileOutputStream(new File(temp,name))){byte[] b=new byte[8192];int n,total=0;while((n=z.read(b))!=-1){total+=n;if(total>2_000_000)throw new IOException();md.update(b,0,n);o.write(b,0,n);}}
                    if(!hex(md.digest()).equals(allowed.get(name)))throw new IOException("wrong audio hash");
                }}
                if(seen.size()!=allowed.size())throw new IOException("missing audio");
                if(!new File(temp,".ready").createNewFile())throw new IOException();
                File dest=packDir();clean(dest);if(!temp.renameTo(dest))throw new IOException();
                message="تم تثبيت الحزمة والتحقق من جميع ملفاتها.";
            }catch(Exception e){message="تعذّر الاستيراد. اختر حزمة هذا الإصدار الأصلية دون فك ضغطها.";}
            finally{zip.delete();clean(temp);}
            final String msg=message;a.runOnUiThread(()->{importing=false;importStatus=msg;if(a.screen.equals("academy-resources"))repaint();});
        }).start();
    }
    boolean result(int request,int result,Intent data){if(request!=181)return false;if(result==Activity.RESULT_OK&&data!=null&&data.getData()!=null)loadPack(data.getData());return true;}
    boolean click(String cmd)throws IOException{
        if(!cmd.startsWith("academy:"))return false;
        try{
            init();
            if(cmd.equals("academy:next")){kind="lesson";band=a.level;for(int i=0;i<texts.length();i++){JSONObject t=texts.getJSONObject(i);if(t.getString("level").equals(band)&&t.getString("kind").equals("lesson")&&!done(t)){a.open("academy-item-"+t.getString("id"));return true;}}a.open("academy-list");}
            else if(cmd.startsWith("academy:kind:")){kind=cmd.substring(13);band="";a.open("academy-list");}
            else if(cmd.startsWith("academy:band:")){band=cmd.substring(13);repaint();}
            else if(cmd.startsWith("academy:toggle:")){a.flip(cmd.substring(15));repaint();}
            else if(cmd.startsWith("academy:answer:")){String[] p=cmd.split(":");JSONObject t=find(p[2]);int n=Integer.parseInt(p[3]),v=Integer.parseInt(p[4]);JSONArray qs=t.getJSONArray("questions");if(n>=0&&n<qs.length()&&v>=0&&v<3){String key="academy/"+p[2]+"/"+n;if(!a.get(key).equals(String.valueOf(qs.getJSONObject(n).getInt("answer")))){a.writeInt(key,v);if(done(t))a.award("academyDone/"+p[2],8);}}repaint();}
            else if(cmd.startsWith("academy:reset:")){String id=cmd.substring(14);JSONArray qs=find(id).getJSONArray("questions");for(int i=0;i<qs.length();i++)a.put("academy/"+id+"/"+i,"");repaint();}
            else if(cmd.equals("academy:save")){a.saveDraft();a.toast("تم حفظ المسودة على الهاتف.");}
            else if(cmd.equals("academy:search")){query=a.get("academyQuery");offset=0;repaint();}
            else if(cmd.startsWith("academy:offset:")){offset=Math.max(0,offset+Integer.parseInt(cmd.substring(15)));repaint();}
            else if(cmd.equals("academy:import")){if(!importing){stop();Intent in=new Intent(Intent.ACTION_OPEN_DOCUMENT);in.setType("*/*");in.addCategory(Intent.CATEGORY_OPENABLE);a.startActivityForResult(in,181);}}
            else if(cmd.startsWith("academy:play:")){stop();a.silence();int n=Integer.parseInt(cmd.substring(13));ArrayList<String[]> idx=packIndex();if(installed()&&n>=0&&n<idx.size()){extraPlayer=new MediaPlayer();extraPlayer.setDataSource(new File(packDir(),idx.get(n)[0]).getAbsolutePath());extraPlayer.prepare();extraPlayer.start();}}
            else if(cmd.startsWith("academy:audio:")){stop();a.writeInt("academyAudioOffset",Math.max(0,a.number("academyAudioOffset")+Integer.parseInt(cmd.substring(14))));repaint();}
            else if(cmd.equals("academy:stop"))stop();
        }catch(JSONException e){throw new IOException(e);}
        return true;
    }
}
