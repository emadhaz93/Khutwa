package app.khutwa.deutsch.lernen;

import android.app.Activity;
import android.content.Intent;
import android.graphics.Bitmap;
import android.media.MediaPlayer;
import android.media.MediaRecorder;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.io.File;
import java.io.IOException;
import java.util.*;
import com.google.mlkit.vision.common.InputImage;
import com.google.mlkit.vision.text.TextRecognition;
import com.google.mlkit.vision.text.latin.TextRecognizerOptions;
import com.google.mlkit.nl.translate.*;
import com.google.mlkit.common.model.DownloadConditions;

/** Additive studio: every original MainActivity route remains available. */
final class V7Studio {
    final MainActivity a;
    V7Studio(MainActivity owner){a=owner;}
    final String[] names={"مدرّسي الذكي","استوديو النطق","مدينة ألمانيا","قصص تفاعلية","مترجم الكاميرا","جاهزية الامتحان","تحديات الأسبوع","مختبر القواعد","مكتبة الصوت البشري"};
    final String[] routes={"coach","record","city","stories","camera","exam","games","grammar","audio"};
    String lastRoute="", correction="", cameraText="", translation="", cameraStatus="";
    boolean cameraBusy=false;
    MediaRecorder recorder;
    MediaPlayer player;
    int recordingIndex=-1, recordedIndex=-1;
    File recording;
    void btn(LinearLayout p,String t,String c){a.button(p,t,c,a.lavender,a.ink);}
    void primary(LinearLayout p,String t,String c){a.button(p,t,c,a.brand,a.white);}
    void note(String t){a.line(a.body,t,15,a.dim,false,false);}
    void repaint(){if(!a.isDestroyed())try{a.paint();}catch(Exception e){a.error(e);}}
    void animate(){
        if(lastRoute.equals(a.screen))return;
        lastRoute=a.screen;
        if(!a.screen.equals("v7-record"))stopAudio();
        if(a.has("v7ReduceMotion"))return;
        a.body.animate().cancel();a.body.setAlpha(0.75f);a.body.setTranslationY(a.dp(8));
        a.body.animate().alpha(1f).translationY(0f).setDuration(180).start();
    }
    void homeLink(){
        LinearLayout c=a.card(a.dark);
        a.line(c,"استوديو خطوة 7.0",23,a.white,true,false);
        a.line(c,"تدريب شخصي · مدينة · تصوير وترجمة · تحديات",15,0xffd8efed,false,false);
        primary(c,"اكتشف الأدوات الجديدة","go:v7");
    }
    void page() throws IOException {
        String s=a.screen;
        if(s.equals("v7")){
            a.title("استوديو خطوة 7.0");
            note("كل أدواتك السابقة محفوظة، وهذه مساحات جديدة للتدريب.");
            for(int i=0;i<routes.length;i++)btn(a.body,names[i],"go:v7-"+routes[i]);
            btn(a.body,a.has("v7ReduceMotion")?"تفعيل الحركات":"تقليل الحركات","v7:motion");
        }else if(s.equals("v7-coach"))coach();
        else if(s.equals("v7-record"))recordPage();
        else if(s.equals("v7-city"))city();
        else if(s.equals("v7-stories"))stories();
        else if(s.startsWith("v7-story-"))story(Integer.parseInt(s.substring(9)));
        else if(s.startsWith("v7-mission-"))mission(Integer.parseInt(s.substring(11)));
        else if(s.equals("v7-camera"))camera();
        else if(s.equals("v7-exam"))exam();
        else if(s.equals("v7-games"))games();
        else if(s.equals("v7-grammar"))grammar();
        else if(s.equals("v7-audio"))audio();
    }
    void coach() throws IOException{
        a.title("مدرّسي الذكي · "+a.level);
        note("تصحيح محلي للقواعد الشائعة، مع محادثة مفتوحة عبر نموذج الجهاز عند توفره. لا يمثل تدقيقًا شاملًا.");
        primary(a.body,"المحادثة الذكية والصوتية","go:free");
        primary(a.body,"النشاط الأنسب لتقدّمك","go:"+a.recommendation());
        a.inputBox(a.body,"v7CoachDraft",a.get("v7CoachDraft"),"Ich möchte Deutsch lernen.");
        btn(a.body,"صحّح الجملة واشرحها بالعربية","v7:correct");
        if(!correction.isEmpty())a.line(a.card(a.mint),correction,17,a.ink,false,false);
        btn(a.body,"تمارين أخطائي · "+a.pendingCount(),"go:fixes");
        btn(a.body,"مختبر الدرس المناسب","go:lab-"+a.next());
    }
    int ref() throws IOException {return Math.floorMod(a.number("v7Ref"),27);}
    void recordPage() throws IOException{
        int i=ref();String[] q=a.load("echo").get(i);
        a.title("استوديو النطق · "+(i+1)+" / 27");
        LinearLayout c=a.card(a.white);
        a.line(c,q[1],23,a.ink,true,true);a.line(c,q[2],17,a.dim,false,false);
        btn(c,"استمع إلى المرجع البشري","play:"+q[3]);
        primary(c,recorder==null?"سجّل صوتك (حتى 30 ثانية)":"إيقاف وحفظ التسجيل","v7:record");
        if(recordedIndex==i&&recording!=null&&recording.exists()){
            btn(c,"استمع إلى صوتك","v7:play");
            btn(c,"حذف تسجيلك","v7:delete");
        }
        LinearLayout bar=a.row();a.chip(bar,"السابق","v7:ref:-1",false);a.chip(bar,"التالي","v7:ref:1",true);
        btn(a.body,"تحليل تطابق الكلمات والإيقاع","v7:echo");
        note("تسجيل واحد مؤقت خاص بالتطبيق، لا يُرفع إلى خادم. الاستماع المقارن ليس تقييمًا آليًا لمخارج الحروف.");
    }
    void stopRecording(){
        if(recorder==null)return;
        try{recorder.stop();recordedIndex=recordingIndex;}catch(RuntimeException e){if(recording!=null)recording.delete();recordedIndex=-1;}
        finally{recorder.release();recorder=null;recordingIndex=-1;}
    }
    void stopAudio(){
        stopRecording();
        if(player!=null){player.release();player=null;}
    }
    void destroy(){stopAudio();if(recording!=null)recording.delete();}
    void record() throws IOException{
        if(recorder!=null){stopRecording();repaint();return;}
        if(a.checkSelfPermission("android.permission.RECORD_AUDIO")!=0){a.requestPermissions(new String[]{"android.permission.RECORD_AUDIO"},170);a.toast("بعد السماح اضغط التسجيل مرة أخرى.");return;}
        a.silence();stopAudio();
        if(recording!=null)recording.delete();
        recording=new File(a.getCacheDir(),"khutwa-v7-voice.m4a");recordedIndex=-1;
        try{
            recorder=new MediaRecorder();recorder.setAudioSource(MediaRecorder.AudioSource.MIC);
            recorder.setOutputFormat(MediaRecorder.OutputFormat.MPEG_4);recorder.setAudioEncoder(MediaRecorder.AudioEncoder.AAC);
            recorder.setOutputFile(recording.getAbsolutePath());recorder.setMaxDuration(30000);
            recorder.setOnInfoListener((r,w,x)->{if(w==MediaRecorder.MEDIA_RECORDER_INFO_MAX_DURATION_REACHED){stopRecording();repaint();}});
            recorder.prepare();recorder.start();recordingIndex=ref();repaint();
        }catch(Exception e){if(recorder!=null){recorder.release();recorder=null;}recording.delete();a.toast("تعذّر بدء التسجيل.");}
    }
    void city() throws IOException{
        a.title("مدينة ألمانيا · خريطة المهام");
        note("اختر وجهة وتدرّب على موقف حقيقي. المسارات الأصلية محفوظة.");
        ArrayList<String[]> city=a.load("world");
        for(int i=0;i<12;i++){
            String[] q=city.get(i*3);a.link(q[2],q[1]+" · "+a.branchCount(i)+"/2 مسارات","go:scene-"+i,q[3]);
        }
        primary(a.body,"مهام إضافية: العمل والدوائر والمقابلات","go:jobs");
        btn(a.body,"المطار · الاستفسار عن الطريق","go:hear-fsi-03");
        for(int i=0;i<4;i++)btn(a.body,missionNames[i],"go:v7-mission-"+i);
        btn(a.body,"المحادثات اليومية","go:list:محادثة");
    }
    final String[] missionNames={"البنك · فتح حساب","المستشفى · حجز موعد","السوبرماركت · البحث عن منتج","مكتب الهجرة · المستندات"};
    final String[][] missions={
      {"Guten Tag. Was kann ich für Sie tun?","أريد فتح حساب.","Ich möchte ein Konto eröffnen.","Ich möchte ein Brot kaufen.","Ich bin müde.","Welche Unterlagen brauchen Sie?","ما المستندات التي تحتاجها؟"},
      {"Wie kann ich Ihnen helfen?","أريد حجز موعد مع الطبيب.","Ich möchte einen Arzttermin vereinbaren.","Ich möchte Geld abheben.","Ich fahre mit dem Zug.","Haben Sie morgen Zeit?","هل لديك وقت غدًا؟"},
      {"Kann ich Ihnen helfen?","أين أجد الحليب؟","Wo finde ich die Milch?","Wo ist mein Reisepass?","Ich habe einen Termin.","Die Milch steht hinten links.","الحليب موجود في الخلف جهة اليسار."},
      {"Haben Sie alle Unterlagen dabei?","أحتاج إلى معرفة المستندات المطلوبة.","Welche Unterlagen brauche ich?","Wie viel kostet das Brot?","Ich spiele Fußball.","Bitte bringen Sie Ihren Ausweis mit.","يرجى إحضار هويتك."}
    };
    void mission(int i){
        if(i<0||i>=missions.length)return;
        String[] q=missions[i];a.title(missionNames[i]);note("موقف تدريبي خيالي، لا يمثل إجراءات جهة رسمية.");
        LinearLayout c=a.card(a.white);a.line(c,q[0],22,a.ink,true,true);a.line(c,q[1],17,a.dim,false,false);
        int answer=a.has("v7Mission/"+i)?a.number("v7Mission/"+i):-1;
        for(int j=0;j<3;j++)btn(c,q[2+j],"v7:mission:"+i+":"+j);
        if(answer==0){a.line(a.card(a.mint),q[5]+"\\n"+q[6],18,a.green,true,false);}
        else if(answer>0)note("جرّب صياغة تناسب الموقف.");
    }
    void stories() throws IOException{
        a.title("قصص تفاعلية · A1–C2");
        for(int i=1;i<=8;i++){String[] q=a.load("story-"+i).get(0);a.link(q[1],q[4]+" · "+q[2],"go:v7-story-"+i,q[3]);}
    }
    void story(int n) throws IOException{
        ArrayList<String[]> data=a.load("story-"+n);String[] meta=data.get(0);
        a.title(meta[1]);note(meta[4]+" · "+meta[2]);
        ArrayList<String[]> lex=a.load("lex");
        int count=0;
        for(String[] q:data){
            if(!q[0].equals("pair"))continue;
            LinearLayout c=a.card(a.white);
            a.line(c,q[1],20,a.ink,true,true);
            String id="v7Story/"+n+"/"+count++;
            btn(c,a.has(id)?"أخفِ الترجمة":"اكشف الترجمة","v7:reveal:"+id);
            if(a.has(id))a.line(c,q[2],17,a.ink,false,false);
            Set<String> tokens=new LinkedHashSet<>(Arrays.asList(q[1].toLowerCase(Locale.GERMAN).split("[^\\p{L}]+")));
            int hits=0;
            for(int j=0;j<lex.size()&&hits<4;j++){
                String[] w=lex.get(j);String word=w[1].toLowerCase(Locale.GERMAN);
                if(!tokens.contains(word)||word.length()<3)continue;
                String key="lex/"+j;boolean saved=(" "+a.get("collection")+" ").contains(" "+key+" ");
                btn(c,w[1]+" · "+w[2]+(saved?" ✓":" +"),"collect:"+key);hits++;
            }
        }
        primary(a.body,"تدريبات القصة الأصلية","go:story-"+n);
        btn(a.body,"مفرداتي المحفوظة","go:mywords");
    }
    void camera(){
        a.title("مترجم الكاميرا · ألماني ← عربي");
        note("استخراج النص اللاتيني محليًا من الصورة. الترجمة تحتاج تنزيل نموذج اللغة عبر Wi-Fi أول مرة؛ راجع النص المستخرج.");
        btn(a.body,"التقاط صورة","v7:camera");btn(a.body,"اختيار صورة واضحة من الهاتف","v7:image");
        a.inputBox(a.body,"",cameraText,"اكتب نصًا ألمانيًا أو استخرج النص من صورة");
        if(!cameraStatus.isEmpty())note(cameraStatus);
        if(!cameraBusy)primary(a.body,"ترجم النص إلى العربية","v7:translate");
        if(!translation.isEmpty())a.line(a.card(a.mint),translation,19,a.ink,false,false);
        note("لا تُستخدم الترجمة الآلية وحدها للوثائق القانونية أو الطبية.");
    }
    boolean activityResult(int req,int result,Intent data){
        if(req!=171&&req!=172)return false;
        if(result!=Activity.RESULT_OK||data==null)return true;
        if(!a.screen.equals("v7-camera"))return true;
        try{
            InputImage image;
            if(req==171){Object b=data.getExtras()==null?null:data.getExtras().get("data");if(!(b instanceof Bitmap)){a.toast("اختر صورة من المعرض.");return true;}image=InputImage.fromBitmap((Bitmap)b,0);}
            else {if(data.getData()==null)return true;image=InputImage.fromFilePath(a,data.getData());}
            cameraBusy=true;cameraStatus="جارٍ استخراج النص…";translation="";repaint();
            com.google.mlkit.vision.text.TextRecognizer r=TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS);
            r.process(image).addOnSuccessListener(t->{cameraText=t.getText();cameraStatus=cameraText.isEmpty()?"لم نجد نصًا واضحًا.":"تم استخراج النص. راجعه قبل الترجمة.";})
                .addOnFailureListener(e->{cameraStatus="تعذّر استخراج النص.";})
                .addOnCompleteListener(t->{r.close();cameraBusy=false;if(a.screen.equals("v7-camera"))repaint();});
        }catch(Exception e){cameraBusy=false;a.toast("تعذّر فتح الصورة.");}
        return true;
    }
    void translate(){
        if(cameraBusy||a.input==null)return;
        cameraText=a.input.getText().toString().trim();
        if(cameraText.isEmpty()||cameraText.length()>4000){a.toast("أدخل نصًا من 1 إلى 4000 حرف.");return;}
        final String text=cameraText;cameraBusy=true;cameraStatus="جارٍ تجهيز الترجمة على الجهاز…";translation="";repaint();
        Translator tr=Translation.getClient(new TranslatorOptions.Builder().setSourceLanguage(TranslateLanguage.GERMAN).setTargetLanguage(TranslateLanguage.ARABIC).build());
        tr.downloadModelIfNeeded(new DownloadConditions.Builder().requireWifi().build())
          .onSuccessTask(x->tr.translate(text))
          .addOnSuccessListener(t->{translation=t;cameraStatus="ترجمة آلية · راجع الدقة.";})
          .addOnFailureListener(e->{cameraStatus="تعذّرت الترجمة. اتصل بشبكة Wi-Fi وحاول مجددًا.";})
          .addOnCompleteListener(t->{tr.close();cameraBusy=false;if(a.screen.equals("v7-camera"))repaint();});
    }
    void exam(){
        a.title("مؤشرات الجاهزية · "+a.level);
        note("مؤشرات تدريبية من آخر 7 أيام، وليست درجة رسمية أو تقديرًا معتمدًا لاجتياز الامتحان.");
        int weak=-1,lowest=101;
        for(int i=0;i<a.skills.length;i++){
            int attempts=0,correct=0;
            for(int d=0;d<7;d++){String k="wk/"+java.time.LocalDate.now().minusDays(d)+"/"+i;attempts+=a.number(k);correct+=a.number(k+"+");}
            LinearLayout c=a.card(a.white);a.line(c,a.skills[i],19,a.ink,true,false);
            if(attempts<3)a.line(c,"بيانات غير كافية · "+attempts+" محاولات",15,a.dim,false,false);
            else {int pct=100*correct/attempts;a.line(c,pct+"% · "+correct+" / "+attempts,19,a.green,true,false);a.progressBar(c,pct/10,10);if(pct<lowest){lowest=pct;weak=i;}}
            btn(c,"تدرّب","go:"+a.routes[i]);
        }
        if(weak>=0)primary(a.body,"أولوية التدريب: "+a.skills[weak],"go:"+a.routes[weak]);
        primary(a.body,"محاكاة Goethe وtelc الأصلية","go:exams");
        btn(a.body,"موعد الاختبار وخطة الاستعداد","go:calendar");
    }
    String week(){return java.time.LocalDate.now().with(java.time.DayOfWeek.MONDAY).toString();}
    void games() throws IOException{
        a.title("تحديات الأسبوع");
        String k="v7Week/"+week()+"/";
        int points=0;for(int d=0;d<7;d++)if(a.has(k+d))points++;
        a.line(a.card(a.mint),"أيام التحدي المكتملة: "+points+" / 7",21,a.green,true,false);
        if(a.dailyPosition()>=a.dailyQuestions().size()){
            int day=java.time.LocalDate.now().getDayOfWeek().getValue()-1;
            if(!a.has(k+day))primary(a.body,"استلم نجمة اليوم","v7:claim");
        }else primary(a.body,"أكمل اختبار اليوم لتحصل على نجمة","go:dailyquiz");
        btn(a.body,"تحدي القواعد · 10 أسئلة","go:v7-grammar");
        btn(a.body,"منافسة لاعبين","go:duel");btn(a.body,"الأوسمة والإنجازات","go:badges");
    }
    ArrayList<String[]> grammarQuestions() throws IOException{
        ArrayList<String[]> out=new ArrayList<>();
        for(String[] q:a.load("duel-"+a.level))if(q.length>=7&&q[0].equals("gap"))out.add(q);
        Collections.shuffle(out,new Random((a.today()+a.level).hashCode()));
        return new ArrayList<>(out.subList(0,Math.min(10,out.size())));
    }
    String grammarKey(){return "v7Grammar/"+a.today()+"/"+a.level+"/";}
    int grammarAt(ArrayList<String[]> qs){int i=0;while(i<qs.size()&&a.has(grammarKey()+i))i++;return i;}
    void grammar() throws IOException{
        a.title("مختبر القواعد · "+a.level);
        note("تدريب سياقي على القواعد من بنك المستوى. تتغير الجولة يوميًا.");
        ArrayList<String[]> qs=grammarQuestions();int at=grammarAt(qs),score=0;
        for(int i=0;i<at;i++)if(a.get(grammarKey()+i).equals(qs.get(i)[5]))score++;
        a.progressBar(a.body,at,qs.size());
        if(at>0){String[] q=qs.get(at-1);a.line(a.card(a.mint),"الإجابة السابقة: "+q[2+Integer.parseInt(q[5])]+"\n"+q[6],17,a.ink,false,true);}
        if(at==qs.size()){a.line(a.card(a.white),"النتيجة "+score+" / "+qs.size(),24,a.green,true,false);primary(a.body,"تمارين قواعد إضافية","go:lab-"+a.next());return;}
        a.line(a.body,"السؤال "+(at+1)+" / "+qs.size(),16,a.brand,true,false);
        a.practiceQuestion(qs.get(at),"v7:grammar:");
    }
    void audio() throws IOException{
        a.title("مكتبة الصوت البشري");
        btn(a.body,"التسجيلات البشرية الأصلية","go:humanAudio");
        btn(a.body,"الاستماع المرجعي والنطق","go:v7-record");
        ArrayList<String[]> clips;
        try{clips=a.load("v7-human");}catch(IOException e){note("لم تُضمّن حزمة التسجيلات الجديدة في هذا البناء.");return;}
        note("Thorsten-Voice · CC0 1.0 · "+clips.size()+" تسجيلًا بشريًا جديدًا. النص الألماني من بيانات المصدر.");
        int page=Math.max(0,a.number("v7AudioPage"));int start=Math.min(page*10,Math.max(0,clips.size()-1));
        for(int i=start;i<Math.min(start+10,clips.size());i++){String[] q=clips.get(i);LinearLayout c=a.card(a.white);a.line(c,q[1],18,a.ink,true,true);primary(c,"استمع للتسجيل","play:"+q[0]);}
        if(page>0)btn(a.body,"السابق","v7:audio:-1");
        if(start+10<clips.size())btn(a.body,"التالي","v7:audio:1");
        btn(a.body,"مصدر وترخيص CC0","url:https://huggingface.co/datasets/Thorsten-Voice/TV-24kHz-2025.12-Neutral-FT-Mini");
    }
    boolean click(String cmd) throws IOException{
        if(a.screen.equals("v7-record")&&cmd.startsWith("play:")){stopAudio();return false;}
        if(!cmd.startsWith("v7:"))return false;
        if(cmd.equals("v7:motion")){a.flip("v7ReduceMotion");repaint();}
        else if(cmd.equals("v7:correct")){String s=a.get("v7CoachDraft").trim();if(s.isEmpty()){a.toast("اكتب جملة أولًا.");return true;}String[] hit=a.speechRule(s);String revised=a.correctLetter(s);correction=hit!=null?hit[2]+"\n"+hit[4]:revised.equals(s)?"لم يكتشف الفحص المحلي خطأً معروفًا؛ قد توجد أخطاء أخرى.":revised+"\n"+a.edits;repaint();}
        else if(cmd.equals("v7:record"))record();
        else if(cmd.equals("v7:play")){a.silence();stopAudio();if(recording!=null&&recordedIndex==ref()&&recording.exists()){try{player=new MediaPlayer();player.setDataSource(recording.getAbsolutePath());player.prepare();player.start();}catch(Exception e){stopAudio();a.toast("تعذّر تشغيل التسجيل.");}}}
        else if(cmd.equals("v7:delete")){stopAudio();if(recording!=null)recording.delete();recordedIndex=-1;repaint();}
        else if(cmd.startsWith("v7:ref:")){stopAudio();a.silence();a.writeInt("v7Ref",Math.floorMod(ref()+Integer.parseInt(cmd.substring(7)),27));repaint();}
        else if(cmd.equals("v7:echo")){stopAudio();a.writeInt("echoIndex",ref());a.open("echo");}
        else if(cmd.startsWith("v7:reveal:")){a.flip(cmd.substring(10));repaint();}
        else if(cmd.equals("v7:camera")||cmd.equals("v7:image")){try{if(cmd.endsWith("camera"))a.startActivityForResult(new Intent(android.provider.MediaStore.ACTION_IMAGE_CAPTURE),171);else{Intent in=new Intent(Intent.ACTION_OPEN_DOCUMENT);in.setType("image/*");in.addCategory(Intent.CATEGORY_OPENABLE);a.startActivityForResult(in,172);}}catch(Exception e){a.toast("تعذّر فتح الكاميرا أو الصور.");}}
        else if(cmd.equals("v7:translate"))translate();
        else if(cmd.startsWith("v7:mission:")){String[] p=cmd.split(":");int i=Integer.parseInt(p[2]),v=Integer.parseInt(p[3]);if(i>=0&&i<missions.length&&v>=0&&v<3){a.writeInt("v7Mission/"+i,v);a.record(4,v==0);if(v==0)a.award("v7Mission/"+i,5);}repaint();}
        else if(cmd.equals("v7:claim")){if(a.dailyPosition()>=a.dailyQuestions().size()){String k="v7Week/"+week()+"/"+(java.time.LocalDate.now().getDayOfWeek().getValue()-1);if(!a.has(k)){a.put(k,"1");a.award(k,5);}}repaint();}
        else if(cmd.startsWith("v7:grammar:")){ArrayList<String[]> qs=grammarQuestions();int i=grammarAt(qs);String v=cmd.substring(11);if(i<qs.size()&&v.matches("[0-2]")){a.put(grammarKey()+i,v);a.record(2,v.equals(qs.get(i)[5]));if(i+1==qs.size())a.award(grammarKey()+"finished",8);}repaint();}
        else if(cmd.startsWith("v7:audio:")){a.silence();a.writeInt("v7AudioPage",Math.max(0,a.number("v7AudioPage")+Integer.parseInt(cmd.substring(9))));repaint();}
        return true;
    }
}
