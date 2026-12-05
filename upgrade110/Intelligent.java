package app.khutwa.deutsch.lernen;

import android.app.AlertDialog;
import android.text.SpannableString;
import android.text.Spanned;
import android.text.TextPaint;
import android.text.method.LinkMovementMethod;
import android.text.style.ClickableSpan;
import android.view.View;
import android.widget.*;
import org.json.*;
import java.io.IOException;
import java.util.*;
import java.util.regex.*;

/** Local adaptive learning. No remote inference, fake speech score or exam accreditation. */
final class Intelligent {
    final MainActivity a;
    Intelligent(MainActivity owner){a=owner;}
    final Map<String,List<Entry>> dictionary=new HashMap<>();
    boolean indexed;
    static final class Entry {
        final String term, meaning, lex;
        Entry(String t,String m,String l){term=t;meaning=m;lex=l;}
    }
    void addWord(String t,String m,String id){
        String key=LearningRules.term(t);
        if(key.isEmpty()||key.contains(" ")||m.isEmpty())return;
        List<Entry> group=dictionary.computeIfAbsent(key,k->new ArrayList<>());
        for(Entry e:group)if(e.term.equals(t)&&e.meaning.equals(m))return;
        group.add(new Entry(t,m,id));
    }
    void index()throws IOException,JSONException{
        if(indexed)return;
        dictionary.clear();
        ArrayList<String[]> lex=a.load("lex");
        for(int i=0;i<lex.size();i++){String[] r=lex.get(i);if(r.length>=3)addWord(r[1],r[2],"lex/"+i);}
        a.academy.init();
        for(int i=0;i<a.academy.texts.length();i++){
            JSONArray words=a.academy.texts.getJSONObject(i).getJSONArray("words");
            for(int j=0;j<words.length();j++){JSONArray w=words.getJSONArray(j);addWord(w.getString(0),w.getString(1),"");}
        }
        indexed=true;
    }
    String savedKey(Entry e){return "reader11/"+LearningRules.term(e.term);}
    void wordDialog(String word,List<Entry> entries){
        StringBuilder text=new StringBuilder();
        for(Entry e:entries){if(text.length()>0)text.append("\n\n");text.append(e.term).append(" — ").append(e.meaning);}
        final Entry first=entries.get(0);
        new AlertDialog.Builder(a).setTitle(word).setMessage(text.toString()+"\n\nالمعاني بحسب القاموس، وليست ترجمة تلقائية للسياق.")
            .setNegativeButton("إغلاق",null)
            .setPositiveButton("حفظ المعاني للمراجعة",(d,w)->{
                a.put(savedKey(first),text.toString());a.toast("حُفظت في مراجعة القارئ.");
            }).show();
    }
    void decorate(TextView view,String text)throws JSONException{
        try{index();}catch(IOException e){return;}
        SpannableString span=new SpannableString(text);
        Matcher m=Pattern.compile("[\\p{L}]+(?:[-’'][\\p{L}]+)*").matcher(text);
        while(m.find()){
            String word=m.group();List<Entry> hits=dictionary.get(LearningRules.term(word));
            if(hits==null||hits.isEmpty())continue;
            span.setSpan(new ClickableSpan(){
                public void onClick(View v){wordDialog(word,hits);}
                public void updateDrawState(TextPaint ds){ds.setColor(a.nightMode?0xff8ce8df:0xff087e80);ds.setUnderlineText(true);}
            },m.start(),m.end(),Spanned.SPAN_EXCLUSIVE_EXCLUSIVE);
        }
        view.setText(span);view.setMovementMethod(LinkMovementMethod.getInstance());view.setLinksClickable(true);
    }
    void record(String id,boolean correct){
        String key="i11/"+id+"/"+(correct?"right":"wrong");
        a.writeInt(key,Math.min(100000,Math.max(0,a.number(key))+1));
    }
    void btn(LinearLayout p,String name,String cmd){a.button(p,name,cmd,a.lavender,a.ink);}
    void note(String t){a.line(a.body,t,14,a.dim,false,false);}
    void page()throws IOException{
        try{
            a.academy.init();
            switch(a.screen){
                case "intelligent": hub();break;
                case "intelligent-plan": plan();break;
                case "intelligent-writing": writing();break;
                case "intelligent-reader": reader();break;
                case "intelligent-news": catalog("news","قراءات على نمط الأخبار");break;
                case "intelligent-career": catalog("career","أكاديمية المهن");break;
                case "intelligent-audio": audio();break;
            }
        }catch(JSONException e){throw new IOException(e);}
    }
    void hub(){
        a.title("خطوة الذكية");
        note("تدريب محلي يعتمد على تقدمك وأخطائك المسجلة. لا يحتاج إلى حساب أو اشتراك ذكاء اصطناعي.");
        a.design.wide("خطة شخصية","ترتيب المواد بحسب المستوى والأخطاء","bot","go:intelligent-plan",false);
        a.design.wide("مصحح الكتابة","قواعد محددة مع تفسير واضح","notebook","go:intelligent-writing",true);
        a.design.wide("القارئ التفاعلي","اضغط الكلمات الملوّنة في مواد الأكاديمية","book","academy:kind:story",false);
        a.design.wide("مراجعة كلمات القارئ","استرجع المعنى قبل كشفه","library","go:intelligent-reader",false);
        a.design.wide("مختبر النطق","تسجيل ومقارنة سمعية ومقاطع موثقة","mic","go:v7-record",true);
        a.design.wide("الاستماع والإملاء","استمع إلى المقاطع البشرية واكتب ما سمعت","headphones","go:intelligent-audio",false);
        a.design.wide("عالم ألمانيا","مواقف تفاعلية موجودة سابقًا","chat","go:world",true);
        a.design.wide("قراءات إخبارية تدريبية","نصوص أصلية افتراضية، ليست أخبارًا حية","book","go:intelligent-news",false);
        a.design.wide("أكاديمية المهن","مفردات وسيناريوهات متخصصة","cap","go:intelligent-career",true);
        a.design.wide("محاكاة الامتحانات","تدريبات أصلية غير رسمية ومؤقتات","calendar","go:exams",false);
        btn(a.body,"مركز خطوة العالمية","global:open");
    }
    static final class Task {
        final JSONObject item;final int priority,wrong,correct,total;
        Task(JSONObject i,int p,int w,int c,int t){item=i;priority=p;wrong=w;correct=c;total=t;}
    }
    void plan()throws JSONException{
        a.title("خطتك الشخصية · "+a.level);
        List<Task> tasks=new ArrayList<>();int right=0,wrong=0,legacy=0;
        for(int i=0;i<a.academy.texts.length();i++){
            JSONObject t=a.academy.texts.getJSONObject(i);
            String id=t.getString("id");
            int w=a.number("i11/"+id+"/wrong"),r=a.number("i11/"+id+"/right");
            right+=r;wrong+=w;JSONArray qs=t.getJSONArray("questions");int correct=0,unresolved=0;
            for(int j=0;j<qs.length();j++){
                String value=a.get("academy/"+id+"/"+j);
                if(value.equals(String.valueOf(qs.getJSONObject(j).getInt("answer"))))correct++;
                else if(!value.isEmpty())unresolved++;
            }
            legacy+=unresolved;
            if(correct<qs.length())tasks.add(new Task(t,LearningRules.priority(Math.max(w,unresolved),correct,qs.length(),a.level.equals(t.getString("level"))),w,correct,qs.length()));
        }
        LinearLayout stat=a.card(a.mint);a.line(stat,"منذ بدء التتبع الجديد",17,a.ink,true,false);
        a.line(stat,right+" إجابة صحيحة · "+wrong+" محاولة خاطئة",16,a.ink,false,false);
        a.line(stat,legacy+" سؤالًا بإجابة غير صحيحة محفوظة حاليًا",14,a.dim,false,false);
        tasks.sort((x,y)->Integer.compare(y.priority,x.priority));
        note("الأولوية للمستوى المختار ثم الأخطاء الفعلية والمواد غير المكتملة. لا تشخيص لمستواك من عدد المحاولات وحده.");
        int n=0;for(Task task:tasks){if(n++>=6)break;JSONObject t=task.item;LinearLayout p=a.card(a.white);
            a.line(p,t.getString("level")+" · "+t.getString("title"),17,a.ink,true,false);
            a.progressBar(p,task.correct,task.total);a.line(p,task.correct+" / "+task.total+" أسئلة صحيحة · "+task.wrong+" محاولة خاطئة مسجلة",13,a.dim,false,false);
            btn(p,"تدرّب الآن","go:academy-item-"+t.getString("id"));
        }
        if(tasks.isEmpty())note("أكملت أسئلة الأكاديمية كلها. تابع المراجعة المتباعدة.");
        btn(a.body,"المراجعة الأصلية","go:review");btn(a.body,"تغيير المستوى","go:levels");btn(a.body,"مدرس الجهاز الصوتي","go:free");
    }
    void writing(){
        a.title("مصحح الكتابة المحلي");
        note("يفحص أنماطًا محددة من توافق الفاعل والفعل وحروف الجر وعلامات الترقيم. لا يصحح كل القواعد ولا يعطي درجة إتقان.");
        String text=a.get("i11writing");
        a.inputBox(a.body,"i11writing",text,"Schreibe einen kurzen Text ...");
        btn(a.body,"فحص النص","intelli:check");
        if(!a.has("i11check"))return;
        if(text.trim().isEmpty()){note("اكتب جملة ألمانية أولًا.");return;}
        List<String> results=LearningRules.check(text);
        LinearLayout p=a.card(a.white);
        if(results.isEmpty())a.line(p,"لم تُرصد مخالفة للأنماط المحددة. قد توجد أخطاء أخرى.",16,a.ink,false,false);
        else for(String r:results)a.line(p,"• "+r,16,a.ink,false,false);
        btn(a.body,"ممارسة القواعد","academy:kind:grammar");
    }
    void reader(){
        a.title("مراجعة كلمات القارئ");
        note("الكلمات التي حفظتها من النصوص. اضغط كشف المعنى بعد محاولة الاسترجاع.");
        List<String> keys=new ArrayList<>();
        for(String key:a.store.getAll().keySet())if(key.startsWith("reader11/")&&!a.get(key).isEmpty())keys.add(key);
        Collections.sort(keys);
        if(keys.isEmpty())note("لا كلمات محفوظة بعد. افتح قصة واضغط كلمة ملوّنة.");
        int start=Math.min(a.pageOffset,Math.max(0,((keys.size()-1)/20)*20));
        for(int i=start;i<Math.min(start+20,keys.size());i++){
            String key=keys.get(i),word=key.substring(9);LinearLayout p=a.card(a.white);a.line(p,word,20,a.ink,true,true);
            if(a.has("face/"+key))a.line(p,a.get(key),16,a.ink,false,false);
            btn(p,a.has("face/"+key)?"إخفاء المعنى":"كشف المعنى","intelli:face:"+key);
            btn(p,"إزالة الكلمة","intelli:remove:"+key);
        }
        if(start>0)btn(a.body,"السابق","intelli:page:-20");
        if(start+20<keys.size())btn(a.body,"التالي","intelli:page:20");
        btn(a.body,"مكتبة القصص","academy:kind:story");
    }
    void catalog(String type,String title)throws JSONException{
        a.title(title);
        note(type.equals("news")?"نصوص تعليمية خيالية مكتوبة للتدرب على أسلوب الأخبار، وليست تقارير عن أحداث واقعية.":"تدريب لغوي مهني، وليس تعليمًا طبيًا أو ترخيصًا مهنيًا.");
        for(int i=0;i<a.academy.texts.length();i++){
            JSONObject t=a.academy.texts.getJSONObject(i);
            if(!type.equals(t.optString("track")))continue;
            LinearLayout p=a.card(a.white);a.line(p,t.getString("level")+" · "+t.getString("title"),18,a.ink,true,false);
            a.line(p,t.getString("subtitle"),14,a.dim,false,true);btn(p,"اقرأ وتدرّب","go:academy-item-"+t.getString("id"));
        }
        if(type.equals("career"))btn(a.body,"بقية القراءات المهنية والجامعية","academy:kind:article");
    }
    void audio()throws IOException{
        a.title("الاستماع البشري والإملاء");
        ArrayList<String[]> list=a.load("intelligent-audio");
        if(list.isEmpty()){note("لا مقاطع متاحة.");return;}
        int i=Math.max(0,Math.min(a.number("i11clip"),list.size()-1));
        String[] item=list.get(i);String key="i11dictation/"+i;
        LinearLayout p=a.card(a.white);a.line(p,"المقطع "+(i+1)+" / "+list.size(),17,a.ink,true,false);
        a.line(p,item[3],13,a.dim,false,false);btn(p,"استمع إلى التسجيل البشري","play:"+item[0]);
        a.inputBox(p,key,a.get(key),"Schreibe, was du hörst ...");
        btn(p,"كشف النص والمقارنة","intelli:listencheck:"+i);
        if(a.has("i11reveal/"+i)){
            a.line(p,item[1],19,a.ink,true,true);
            if(!item[2].isEmpty())a.line(p,item[2],16,a.dim,false,false);
            String[] comparison=a.alignWords(item[1],a.get(key));
            a.line(p,"تطابق الكلمات المكتوبة: "+comparison[0]+"%",16,a.ink,true,false);
            if(!comparison[1].isEmpty())a.line(p,comparison[1],14,a.dim,false,false);
            note("المقارنة نصية للإملاء، وليست قياسًا للنطق.");
        }
        LinearLayout r=a.row();if(i>0)a.chip(r,"السابق","intelli:clip:"+(i-1),false);if(i+1<list.size())a.chip(r,"التالي","intelli:clip:"+(i+1),true);
        btn(a.body,"تسجيل صوتي ومقارنة","go:v7-record");btn(a.body,"الأصوات المتقابلة","go:sound-contrast");
        btn(a.body,"المكتبة الصوتية المستوردة","go:academy-radio");
    }
    boolean click(String cmd)throws IOException{
        if(!cmd.startsWith("intelli:"))return false;
        a.silence();
        if(cmd.equals("intelli:check"))a.put("i11check","1");
        else if(cmd.startsWith("intelli:face:"))a.flip("face/"+cmd.substring(13));
        else if(cmd.startsWith("intelli:remove:")){String key=cmd.substring(15);a.put(key,"");a.put("face/"+key,"");}
        else if(cmd.startsWith("intelli:page:"))a.pageOffset=Math.max(0,a.pageOffset+Integer.parseInt(cmd.substring(13)));
        else if(cmd.startsWith("intelli:clip:"))a.writeInt("i11clip",Integer.parseInt(cmd.substring(13)));
        else if(cmd.startsWith("intelli:listencheck:"))a.put("i11reveal/"+Integer.parseInt(cmd.substring(20)),"1");
        a.scrollTo=a.scroll.getScrollY();a.paint();return true;
    }
}