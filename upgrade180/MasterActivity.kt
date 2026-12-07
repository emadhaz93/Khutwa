package app.khutwa.deutsch.lernen

import android.app.Activity
import android.content.Intent
import android.media.MediaPlayer
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.compose.BackHandler
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Modifier
import androidx.compose.ui.Alignment
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import org.json.JSONObject
import org.json.JSONArray
import java.time.LocalDate

/** Local master academy and assessment hub. No network service or proficiency accreditation. */
class MasterActivity:ComponentActivity(){
    private val prefs by lazy{getSharedPreferences("khutwa-native",0)}
    private fun read(path:String)=assets.open("data/"+path).bufferedReader().use{it.readText()}
    private val data by lazy{JSONObject(read("master/academy.json"))}
    private fun JSONArray.rows()=(0 until length()).map{getJSONObject(it)}
    private val diagnostic by lazy{data.getJSONArray("diagnostic").rows()}
    private val mastery by lazy{data.getJSONArray("mastery").rows()}
    private val tasks by lazy{data.getJSONArray("tasks").rows()}
    private val curriculum by lazy{JSONArray(read("school/curriculum.json")).rows()}
    private val foundations by lazy{JSONObject(read("school/school.json")).getJSONArray("foundations").rows()}
    private val levels=listOf("Pre-A1","A1","A2","B1","B2","C1","C2")
    private val audio by lazy{read("intelligent-audio.tsv").lineSequence().map{it.split('\t')}.filter{it.size>=3}.distinctBy{it[0]}.toList()}
    private var player:MediaPlayer?=null
    private var playing by mutableStateOf(false)
    private var error by mutableStateOf("")
    private fun get(key:String)=prefs.getString(key,"").orEmpty()
    private fun put(key:String,v:String){prefs.edit().putString(key,v).apply()}
    private fun questions(o:JSONObject)=o.getJSONArray("questions").rows()
    private fun correct(q:JSONObject,key:String)=get(key+q.getString("id"))==q.getInt("answer").toString()
    private fun lessonDone(o:JSONObject):Boolean{
        val r=o.getString("route")
        if(r.startsWith("unit-"))return get("done/"+r).isNotEmpty()
        val a=o.getJSONArray("answers")
        return a.length()>0&&(0 until a.length()).all{get("academy/"+r.removePrefix("academy-item-")+"/"+it)==a.getInt(it).toString()}
    }
    private fun foundationDone(o:JSONObject)=questions(o).withIndex().all{(i,q)->get("school/"+o.getString("id")+"/"+i)==q.getInt("answer").toString()}
    private fun route(r:String){stop();setResult(Activity.RESULT_OK,Intent().putExtra("masterRoute",r));finish()}
    private fun stop(){val old=player;player=null;playing=false;old?.release()}
    private fun play(index:Int,speed:Float,onEnd:()->Unit){
        stop();error=""
        if(index !in audio.indices)return
        try{
            val m=MediaPlayer();player=m
            assets.openFd("data/"+audio[index][0]).use{m.setDataSource(it.fileDescriptor,it.startOffset,it.length)}
            m.setOnCompletionListener{if(player===it){stop();onEnd()}}
            m.setOnErrorListener{p,_,_->if(player===p){stop();error="تعذر تشغيل التسجيل."};true}
            m.setOnPreparedListener{if(player===it)try{it.playbackParams=it.playbackParams.setSpeed(speed);it.start()}catch(e:Exception){stop();error="تعذر تشغيل التسجيل."}}
            playing=true;m.prepareAsync()
        }catch(e:Exception){stop();error="تعذر تشغيل التسجيل."}
    }
    override fun onStop(){stop();super.onStop()}
    override fun onDestroy(){stop();super.onDestroy()}
    override fun onCreate(saved:Bundle?){
        super.onCreate(saved)
        setContent{
            MaterialTheme(colorScheme=if(get("night").isNotEmpty())darkColorScheme(primary=Color(0xFF82DAD1),background=Color(0xFF0B1F33),surface=Color(0xFF173846))else lightColorScheme(primary=Color(0xFF087E80),background=Color(0xFFF0F7F6),surface=Color.White)){
                CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl){Screen()}
            }
        }
    }
    @Composable private fun Panel(title:String,content:@Composable ColumnScope.()->Unit){
        Card(Modifier.fillMaxWidth(),shape=RoundedCornerShape(18.dp),colors=CardDefaults.cardColors(containerColor=MaterialTheme.colorScheme.surface)){
            Column(Modifier.padding(16.dp),verticalArrangement=Arrangement.spacedBy(9.dp)){Text(title,style=MaterialTheme.typography.titleLarge);content()}
        }
    }
    @Composable private fun Link(label:String,click:()->Unit){OutlinedButton(click,Modifier.fillMaxWidth()){Text(label)}}
    @Composable private fun Question(q:JSONObject,selected:String,feedback:Boolean,choose:(Int)->Unit){
        Panel(q.getString("text")){
            val a=q.getJSONArray("options")
            for(i in 0 until a.length())FilterChip(selected==i.toString(),{choose(i)},label={Text(a.getString(i))},modifier=Modifier.fillMaxWidth())
            if(feedback&&selected.isNotEmpty()){
                Text(if(selected==q.getInt("answer").toString())"إجابة صحيحة" else "راجع الإجابة",color=if(selected==q.getInt("answer").toString())MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.error)
                Text(q.getString("why"));Text(a.getString(q.getInt("answer")))
            }
        }
    }
    @Composable private fun Screen(){
        var page by rememberSaveable{mutableStateOf("home")}
        var level by rememberSaveable{mutableIntStateOf(0)}
        var stage by rememberSaveable{mutableIntStateOf(0)}
        var step by rememberSaveable{mutableIntStateOf(0)}
        var revision by remember{mutableIntStateOf(0)}
        var choice by rememberSaveable{mutableStateOf("")}
        var submitted by rememberSaveable{mutableStateOf(false)}
        var diagnosticDone by rememberSaveable{mutableStateOf(false)}
        var score by rememberSaveable{mutableIntStateOf(0)}
        var result by rememberSaveable{mutableStateOf("")}
        var showModel by rememberSaveable{mutableStateOf(false)}
        var taskIndex by rememberSaveable{mutableIntStateOf(0)}
        var clip by rememberSaveable{mutableIntStateOf(0)}
        var repeat by rememberSaveable{mutableStateOf(false)}
        var speed by rememberSaveable{mutableFloatStateOf(1f)}
        var showText by rememberSaveable{mutableStateOf(true)}
        var confirmShare by remember{mutableStateOf(false)}
        val allQuestions=remember{(diagnostic+mastery).flatMap{questions(it)}}
        val mistakes=remember(revision){allQuestions.filter{get("m18wrong/"+it.getString("id"))=="1"}}
        val progress=remember(revision){levels.map{l->if(l=="Pre-A1")Pair(foundations.count{foundationDone(it)},foundations.size)else curriculum.filter{it.getString("kind")=="lesson"&&it.getString("level")==l}.let{Pair(it.count{lessonDone(it)},it.size)}}}
        val go:(String)->Unit={p->stop();error="";page=p}
        fun startDiagnostic(){stage=0;step=0;score=0;choice="";submitted=false;diagnosticDone=false;result="";go("diagnostic")}
        fun startClip(i:Int){
            clip=i
            play(i,speed){
                val n=MasterProgress.next(i,audio.size,repeat)
                if(n>=0&&page=="media")startClip(n)
            }
        }
        val back:()->Unit={if(page=="home"){stop();finish()}else go("home")}
        BackHandler{back()}
        Surface(Modifier.fillMaxSize(),color=MaterialTheme.colorScheme.background){
            Column(Modifier.fillMaxSize().safeDrawingPadding().padding(horizontal=14.dp)){
                Row(Modifier.fillMaxWidth().padding(vertical=8.dp),verticalAlignment=Alignment.CenterVertically){
                    TextButton(onClick=back){Text("رجوع")}
                    Text("خطوة 18 · Master Academy",style=MaterialTheme.typography.titleLarge,modifier=Modifier.weight(1f))
                }
                key(page){
                    LazyColumn(Modifier.weight(1f),verticalArrangement=Arrangement.spacedBy(10.dp),contentPadding=PaddingValues(bottom=18.dp)){
                        when(page){
                            "home"->{
                                item{Panel("مسارك نحو إتقان الألمانية"){
                                    Text("Pre-A1 — C2 · "+progress.sumOf{it.first}+" / "+progress.sumOf{it.second}+" درسًا مكتملًا")
                                    LinearProgressIndicator(progress={progress.sumOf{it.first}.toFloat()/progress.sumOf{it.second}.coerceAtLeast(1)},modifier=Modifier.fillMaxWidth())
                                    Text("المستوى المقترح: "+get("m18level").ifEmpty{"لم يجر الاختبار بعد"})
                                    Button({startDiagnostic()},Modifier.fillMaxWidth()){Text("اختبار تشخيصي متدرج")}
                                    Link("الأكاديمية ومسار الوحدات"){go("units")}
                                    Link("مراجعة الأخطاء · "+mistakes.size){go("mistakes")}
                                }}
                                item{Panel("المهارات والتدريب"){Link("تمارين الوساطة والترجمة"){go("mediation")};Link("الاستماع المستمر"){go("media")};Link("المدرس المتاح على الجهاز"){route("free")};Link("الامتحانات والمهن"){route("exams")}}}
                                item{Panel("ملف الإنجاز والموارد"){Link("ملف الإنجاز الشخصي"){go("portfolio")};Link("النسخ الاحتياطي"){route("transfer")};Link("استيراد الصوتيات"){route("academy-resources")};Link("مدرسة خطوة السابقة"){route("school")};Link("عِش الألمانية"){route("immersion")};Link("البحث والمراجعة"){route("search")}}}
                            }
                            "diagnostic"->{
                                if(diagnosticDone){
                                    item{Panel("توصية دراسية"){Text("ابدأ من: "+result,style=MaterialTheme.typography.headlineSmall);Text("هذه نتيجة اختبار محلي قصير، لا شهادة مستوى ولا قياس لنطقك أو استماعك أو كتابتك.");Link("راجع الأخطاء"){go("mistakes")};Link("افتح المسار"){level=levels.indexOf(result).coerceAtLeast(0);go("units")};Link("أعد الاختبار"){startDiagnostic()}}}
                                }else{
                                    val q=questions(diagnostic[stage])[step]
                                    item{Panel("التشخيص · "+levels[stage]){Text("السؤال "+(step+1)+" / 4");Text("تنتقل للمجموعة التالية عند حل 3 من 4. اختر إجابة ثم أكدها.")}}
                                    item{Question(q,choice,false){if(!submitted)choice=it.toString()}}
                                    item{Button({
                                        val right=choice==q.getInt("answer").toString()
                                        if(right)score++
                                        put("m18wrong/"+q.getString("id"),if(right)"0" else "1")
                                        submitted=true;revision++
                                        if(step==3&&(!MasterProgress.advance(score,4)||stage==6)){
                                            result=levels[MasterProgress.recommended(stage,score)]
                                            put("m18level",result);put("m18date",LocalDate.now().toString());diagnosticDone=true
                                        }else if(step==3){stage++;step=0;score=0}else step++
                                        choice="";submitted=false
                                    },Modifier.fillMaxWidth(),enabled=choice.isNotEmpty()&&!submitted){Text("تأكيد ومتابعة")}}
                                }
                            }
                            "units"->{
                                item{Panel("وحدات الأكاديمية"){Text("اختر مستوى. إكمال الدروس محسوب من سجل خطوة الأصلي، والاختبار القصير لا يغلق المواد.")}}
                                items(levels.indices.toList()){i->Panel(levels[i]+" · "+mastery[i].getString("title")){
                                    Text(mastery[i].getString("goal"))
                                    val p=progress[i];Text(p.first.toString()+" / "+p.second+" درسًا")
                                    Text(if(questions(mastery[i]).all{correct(it,"m18answer/")})"اجتزت مراجعة الوحدة" else "مراجعة الوحدة غير مكتملة")
                                    Link("متابعة الوحدة"){level=i;go("unit")}
                                }}
                            }
                            "unit"->{
                                val l=levels[level]
                                item{Panel(l+" · "+mastery[level].getString("title")){Text(mastery[level].getString("goal"));Link("اختبار مراجعة الوحدة"){go("mastery")};if(level==0)Link("دروس التأسيس"){route("school")}}}
                                if(level!=0)items(curriculum.filter{it.getString("level")==l&&it.getString("kind")=="lesson"},key={it.getString("route")}){o->Panel(o.getString("title")){Text(o.getString("subtitle"));Text(if(lessonDone(o))"مكتمل" else "غير مكتمل");Link("افتح الدرس"){route(o.getString("route"))}}}
                            }
                            "mastery"->{
                                val qs=questions(mastery[level])
                                item{Panel("اختبار الوحدة · "+levels[level]){Text("الإجابات الصحيحة: "+qs.count{correct(it,"m18answer/")}+" / "+qs.size);Text(if(MasterProgress.mastered(qs.count{correct(it,"m18answer/")},qs.size))"اكتملت مراجعة الوحدة." else "أجب عن الأسئلة الثلاثة.")}}
                                items(qs,key={it.getString("id")}){q->val id=q.getString("id");Question(q,get("m18answer/"+id),true){v->put("m18answer/"+id,v.toString());put("m18wrong/"+id,if(v==q.getInt("answer"))"0" else "1");revision++}}
                                item{Link("العودة للوحدة"){go("unit")}}
                            }
                            "mistakes"->{
                                item{Panel("مراجعة الأخطاء"){Text("أسئلة تحتاج إلى تدريب: "+mistakes.size);if(mistakes.isEmpty())Text("لا توجد أخطاء معلقة من الاختبارات الجديدة.")}}
                                items(mistakes,key={it.getString("id")}){q->Question(q,"",false){v->val id=q.getString("id");if(v==q.getInt("answer")){put("m18wrong/"+id,"0");revision++;error="تم تصحيح الخطأ."}else error=q.getString("why")}}
                            }
                            "mediation"->{
                                val t=tasks[taskIndex.coerceIn(tasks.indices)]
                                item{Panel("الوساطة · "+t.getString("level")){Text(t.getString("title"));Text(t.getString("de"),style=MaterialTheme.typography.titleMedium);Text(t.getString("task"));var draft by rememberSaveable(taskIndex){mutableStateOf(get("m18draft/"+taskIndex))}
                                    OutlinedTextField(draft,{draft=it.take(4000)},Modifier.fillMaxWidth(),label={Text("إجابتك")},minLines=3)
                                    Button({put("m18draft/"+taskIndex,draft);showModel=true;revision++},Modifier.fillMaxWidth(),enabled=draft.isNotBlank()){Text("حفظ وقارن بالنموذج")}
                                    if(showModel){Text(t.getString("example"));Text("مراجعة ذاتية: هل حافظت على المعنى والشرط والوقت؟ لا تصحيح آلي للترجمة.")}
                                    Link("المهمة التالية"){taskIndex=(taskIndex+1)%tasks.size;showModel=false}
                                }}
                            }
                            "media"->{
                                val row=audio[clip.coerceIn(audio.indices)]
                                item{Panel("الاستماع البشري المتتابع"){
                                    Text((clip+1).toString()+" / "+audio.size+" · تسجيلات موجودة سابقًا، لا أصوات مولدة جديدة.")
                                    if(showText){Text(row[1],style=MaterialTheme.typography.headlineSmall);if(row[2].isNotEmpty())Text(row[2])}
                                    Link(if(showText)"إخفاء النص" else "إظهار النص"){showText=!showText}
                                    Row(horizontalArrangement=Arrangement.spacedBy(6.dp)){
                                        OutlinedButton({stop();clip=(clip-1).coerceAtLeast(0)},enabled=clip>0){Text("السابق")}
                                        Button({if(playing)stop()else startClip(clip)}){Text(if(playing)"إيقاف" else "تشغيل")}
                                        OutlinedButton({stop();clip=(clip+1).coerceAtMost(audio.lastIndex)},enabled=clip<audio.lastIndex){Text("التالي")}
                                    }
                                    Row(verticalAlignment=Alignment.CenterVertically){Switch(repeat,{repeat=it});Text("تكرار المقطع الحالي")}
                                    Row(horizontalArrangement=Arrangement.spacedBy(5.dp)){listOf(.75f,1f,1.25f).forEach{rate->FilterChip(speed==rate,{stop();speed=rate},label={Text(rate.toString()+"×")})}}
                                    Text("عند انتهاء المقطع يبدأ التالي تلقائيًا، ويتوقف في نهاية القائمة. الصوت يتوقف عند مغادرة الشاشة.")
                                    Link("الحزمة الصوتية الاختيارية"){route("academy-resources")}
                                }}
                            }
                            "portfolio"->{
                                item{Panel("ملف الإنجاز"){
                                    Text("مؤشرات إكمال فعلية وليست درجات كفاءة معيارية.")
                                    Text("توصية التشخيص: "+get("m18level").ifEmpty{"غير متاحة"}+" · "+get("m18date"))
                                    levels.forEachIndexed{i,l->val p=progress[i];Text(l+": "+p.first+" / "+p.second+" دروس")}
                                    Text("اختبارات وحدات مكتملة: "+mastery.count{m->questions(m).all{correct(it,"m18answer/")}}+" / 7")
                                    Text("مهام وساطة محفوظة: "+tasks.indices.count{get("m18draft/"+it).isNotBlank()}+" / 6")
                                    Text("أخطاء معلقة: "+mistakes.size)
                                    Link("مشاركة تقرير الإنجاز"){confirmShare=true}
                                    Text("التقرير لا يتضمن اليوميات أو المسودات أو تسجيلاتك الصوتية.")
                                }}
                            }
                        }
                        if(error.isNotEmpty())item{Text(error,color=MaterialTheme.colorScheme.primary)}
                    }
                }
            }
        }
        if(confirmShare)AlertDialog(onDismissRequest={confirmShare=false},title={Text("مشاركة تقرير الإنجاز؟")},text={Text("سيُشارك عدد الدروس المكتملة وتوصية التشخيص ونتائج مراجعات الوحدات فقط. اختر بنفسك المستلم.")},confirmButton={TextButton({
            confirmShare=false
            val report=buildString{append("Khutwa 18 — تقرير تعلم\n");append("التوصية: "+get("m18level").ifEmpty{"غير متاحة"}+"\n");levels.forEachIndexed{i,l->append(l+": "+progress[i].first+"/"+progress[i].second+"\n")};append("مراجعات الوحدات المكتملة: "+mastery.count{m->questions(m).all{correct(it,"m18answer/")}}+"/7\n");append("مؤشرات تدريب محلية، ليست شهادة لغة.")}
            startActivity(Intent.createChooser(Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT,report),"مشاركة الإنجاز"))
        }){Text("مشاركة")}},dismissButton={TextButton({confirmShare=false}){Text("إلغاء")}})
    }
}
