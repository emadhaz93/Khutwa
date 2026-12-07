package app.khutwa.deutsch.lernen

import android.app.Activity
import android.content.Intent
import android.media.MediaPlayer
import android.net.Uri
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.compose.BackHandler
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.background
import androidx.compose.foundation.border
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
import androidx.compose.ui.unit.sp
import org.json.JSONArray
import org.json.JSONObject
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

class TeachingActivity:ComponentActivity(){
    private val prefs by lazy{getSharedPreferences("khutwa-native",0)}
    private fun read(path:String)=assets.open("data/studio19/"+path).bufferedReader().use{it.readText()}
    private fun JSONArray.objects()=(0 until length()).map{getJSONObject(it)}
    private fun JSONArray.strings()=(0 until length()).map{getString(it)}
    private fun JSONArray.rows()=(0 until length()).map{getJSONArray(it).strings()}
    private val lessons by lazy{JSONArray(read("lessons.json")).objects()}
    private val sources by lazy{JSONArray(read("resources.json")).objects()}
    private val plans by lazy{JSONArray(read("plan.json")).objects()}
    private val audio by lazy{assets.open("data/intelligent-audio.tsv").bufferedReader().useLines{it.map{r->r.split('\t')}.filter{r->r.size>=3}.associateBy{r->r[0]}}}
    private var player:MediaPlayer?=null
    private var playing by mutableStateOf("")
    private var status by mutableStateOf("")
    private var pendingPdf=""
    private val export=registerForActivityResult(ActivityResultContracts.CreateDocument("application/pdf")){uri->
        val name=pendingPdf
        if(uri!=null&&name.matches(Regex("khutwa19-studio-[1-7]-(student|teacher)[.]pdf"))){
            try{assets.open("data/pdf/"+name).use{src->contentResolver.openOutputStream(uri,"wt")?.use{src.copyTo(it)}?:throw java.io.IOException("Output")};status="تم حفظ ملف PDF."}
            catch(e:Exception){status="تعذّر حفظ الملف."}
        }
    }
    private fun get(k:String)=prefs.getString(k,"").orEmpty()
    private fun put(k:String,v:String){prefs.edit().putString(k,v).apply()}
    private fun route(r:String){stop();setResult(Activity.RESULT_OK,Intent().putExtra("teachingRoute",r));finish()}
    private fun stop(){val old=player;player=null;playing="";old?.release()}
    private fun play(path:String){
        stop();status=""
        if(!audio.containsKey(path))return
        try{
            val m=MediaPlayer();player=m
            assets.openFd("data/"+path).use{m.setDataSource(it.fileDescriptor,it.startOffset,it.length)}
            m.setOnCompletionListener{if(player===it)stop()}
            m.setOnErrorListener{p,_,_->if(player===p){stop();status="تعذّر تشغيل التسجيل."};true}
            m.setOnPreparedListener{if(player===it)try{it.start()}catch(e:Exception){stop();status="تعذّر تشغيل التسجيل."}}
            playing=path;m.prepareAsync()
        }catch(e:Exception){stop();status="تعذّر تشغيل التسجيل."}
    }
    private fun launchPdf(name:String){
        stop();pendingPdf=name
        export.launch(name)
    }
    override fun onSaveInstanceState(outState:Bundle){outState.putString("pdf",pendingPdf);super.onSaveInstanceState(outState)}
    override fun onStop(){stop();super.onStop()}
    override fun onDestroy(){stop();super.onDestroy()}
    override fun onCreate(savedInstanceState:Bundle?){
        super.onCreate(savedInstanceState);pendingPdf=savedInstanceState?.getString("pdf").orEmpty()
        val dark=get("night").isNotEmpty()
        setContent{
            MaterialTheme(
                colorScheme=if(dark)darkColorScheme(primary=Color(0xFFC5CEFF),onPrimary=Color(0xFF253568),background=Color(0xFF171B2B),surface=Color(0xFF252B40),secondaryContainer=Color(0xFF44394B),onSecondaryContainer=Color(0xFFFFE1CC))
                else lightColorScheme(primary=Color(0xFF394E9B),onPrimary=Color.White,background=Color(0xFFF9F5ED),surface=Color.White,onSurface=Color(0xFF202941),secondaryContainer=Color(0xFFFFE2C8),onSecondaryContainer=Color(0xFF513324)),
                typography=Typography(bodyLarge=androidx.compose.ui.text.TextStyle(fontSize=17.sp,lineHeight=28.sp),bodyMedium=androidx.compose.ui.text.TextStyle(fontSize=15.sp,lineHeight=24.sp),titleLarge=androidx.compose.ui.text.TextStyle(fontSize=21.sp,lineHeight=30.sp,fontWeight=androidx.compose.ui.text.font.FontWeight.SemiBold))
            ){
                CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl){Teaching()}
            }
        }
    }
    @Composable private fun Panel(title:String,content:@Composable ColumnScope.()->Unit){
        Card(Modifier.fillMaxWidth(),shape=RoundedCornerShape(18.dp),colors=CardDefaults.cardColors(containerColor=MaterialTheme.colorScheme.surface)){
            Column(Modifier.padding(17.dp),verticalArrangement=Arrangement.spacedBy(10.dp)){Text(title,style=MaterialTheme.typography.titleLarge);content()}
        }
    }
    @Composable private fun Link(text:String,action:()->Unit){OutlinedButton(onClick=action,modifier=Modifier.fillMaxWidth().heightIn(min=48.dp)){Text(text)}}
    @Composable private fun German(s:String,large:Boolean=false){
        CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Ltr){
            Text(s,style=if(large)MaterialTheme.typography.titleLarge else MaterialTheme.typography.bodyLarge,modifier=Modifier.fillMaxWidth())
        }
    }
    private fun total(l:JSONObject):Int=l.getJSONArray("questions").length()
    private fun answerKey(l:JSONObject,i:Int)="s19answer/"+l.getString("id")+"/"+i
    private fun correct(l:JSONObject):Int=(0 until total(l)).count{i->get(answerKey(l,i))==l.getJSONArray("questions").getJSONObject(i).getInt("answer").toString()}
    @Composable private fun Teaching(){
        val first=intent.getStringExtra("section")?.takeIf{it in listOf("learn","teach","library","plan")}?: "learn"
        var page by rememberSaveable{mutableStateOf(first)}
        var id by rememberSaveable{mutableStateOf(lessons.first().getString("id"))}
        var step by rememberSaveable{mutableIntStateOf(0)}
        var showTranslation by rememberSaveable{mutableStateOf(false)}
        var showModel by rememberSaveable{mutableStateOf(false)}
        var teacherMode by rememberSaveable{mutableStateOf(false)}
        var sourceFilter by rememberSaveable{mutableStateOf("الكل")}
        var revision by remember{mutableIntStateOf(0)}
        var confirmLink by remember{mutableStateOf("")}
        var confirmTitle by remember{mutableStateOf("")}
        val lesson=lessons.firstOrNull{it.getString("id")==id}?:lessons.first()
        val progress=remember(revision){lessons.sumOf{correct(it)}}
        val go:(String)->Unit={p->stop();status="";page=p}
        val back:()->Unit={if(page=="lesson"||page=="teacherDetail")go(if(teacherMode)"teach" else "learn")else if(page=="plan")go("learn")else finish()}
        fun openLesson(l:JSONObject,teacher:Boolean){stop();id=l.getString("id");step=0;teacherMode=teacher;showTranslation=false;showModel=false;page=if(teacher)"teacherDetail" else "lesson"}
        BackHandler{back()}
        Surface(Modifier.fillMaxSize(),color=MaterialTheme.colorScheme.background){
            Column(Modifier.fillMaxSize().safeDrawingPadding()){
                Row(Modifier.fillMaxWidth().padding(horizontal=12.dp,vertical=7.dp),verticalAlignment=Alignment.CenterVertically){
                    TextButton(onClick=back){Text("رجوع")}
                    Column(Modifier.weight(1f)){Text("خطوة | Academy",style=MaterialTheme.typography.titleLarge);Text(if(page=="teacherDetail"||page=="teach")"دفتر المعلّم" else "تعلّم بوضوح، خطوةً خطوة",style=MaterialTheme.typography.bodySmall)}
                }
                key(page,id,step){
                    LazyColumn(Modifier.weight(1f).padding(horizontal=14.dp),verticalArrangement=Arrangement.spacedBy(12.dp),contentPadding=PaddingValues(bottom=16.dp)){
                        when(page){
                            "learn"->{
                                item{Card(colors=CardDefaults.cardColors(containerColor=Color(0xFF283869),contentColor=Color.White),shape=RoundedCornerShape(22.dp)){
                                    Column(Modifier.padding(20.dp),verticalArrangement=Arrangement.spacedBy(12.dp)){
                                        Text("مسار تعليمي مفصّل",style=MaterialTheme.typography.headlineSmall)
                                        Text("7 وحدات أصلية · من Pre-A1 إلى C2 · 45 دقيقة مقترحة لكل وحدة")
                                        Text("إجابات صحيحة محفوظة: "+progress+" / 56")
                                        LinearProgressIndicator(progress={progress/56f},modifier=Modifier.fillMaxWidth(),color=Color(0xFFFFC5A0),trackColor=Color(0xFF54638B))
                                        Button({openLesson(lessons.firstOrNull{correct(it)<total(it)}?:lessons.first(),false)},Modifier.fillMaxWidth(),colors=ButtonDefaults.buttonColors(containerColor=Color(0xFFFFC5A0),contentColor=Color(0xFF2A2D40))){Text("تابع وحدة دراسية")}
                                    }
                                }}
                                items(lessons,key={it.getString("id")}){l->Panel(l.getString("level")+" · "+l.getString("title")){
                                    German(l.getString("de"));Text(l.getJSONArray("goal").getString(0));Text("الاختبار: "+correct(l)+" / "+total(l));Link("فتح الدرس"){openLesson(l,false)}
                                }}
                                item{Panel("تعلّم أكثر"){Link("خطة 30 جلسة"){go("plan")};Link("المسار الكامل السابق"){route("master:open")};Link("التشخيص والمراجعة"){route("master:open")};Link("كل الدروس السابقة"){route("go:levels")}}}
                            }
                            "teach"->{
                                item{Panel("حصة جاهزة للتدريس"){Text("اختر الوحدة، ثم اعرض خطة الحصة، وأنشطة الثنائيات، وملف الطالب، ودليل المعلم مع الحلول. لا توجد إدارة صفوف سحابية في هذه النسخة.")}}
                                items(lessons,key={it.getString("id")}){l->Panel(l.getString("level")+" · "+l.getString("title")){Text("45 دقيقة · أوراق عمل وإجابات نموذجية");Link("خطة المعلم"){openLesson(l,true)}}}
                                item{Panel("التطوير المهني"){Link("مصادر خارجية للمعلمين"){sourceFilter="معلم";go("library")}}}
                            }
                            "teacherDetail"->{
                                val l=lesson
                                item{Panel(l.getString("title")){German(l.getString("de"));Text("أهداف قابلة للملاحظة");l.getJSONArray("goal").strings().forEach{Text("• "+it)}
                                    Text("قبل الحصة: جهّز ورقة الطالب ووسيلة عرض أو سبورة. لا تعرض الحلول قبل محاولة الطلاب.")
                                }}
                                item{Panel("خطة حصة · 45 دقيقة"){
                                    val labels=listOf("5 د · تهيئة","10 د · شرح ونمذجة","8 د · استماع وفهم","12 د · ممارسة تواصلية","10 د · إنتاج وتقييم")
                                    l.getJSONArray("teacher").strings().forEachIndexed{i,s->Text(labels[i],color=MaterialTheme.colorScheme.primary,style=MaterialTheme.typography.titleMedium);Text(s)}
                                }}
                                item{Panel("نص الاستماع للمعلم"){Text("اقرأ مرتين؛ أخفِ النص عن الطالب أولًا.");German(l.getString("script"));Text(l.getString("listenTask"));Text("الإجابة: "+l.getString("listenAnswer"))}}
                                item{Panel("التمايز والتقييم"){Text(l.getString("support"));Text("مؤشرات أداء (0 = لم يتحقق، 1 = جزئي، 2 = تحقق):");l.getJSONArray("rubric").strings().forEach{Text("• "+it)};Text("واجب منزلي: "+l.getString("homework"))}}
                                item{Panel("مفتاح الإجابات"){
                                    l.getJSONArray("questions").objects().forEachIndexed{i,q->Text((i+1).toString()+". "+q.getJSONArray("options").getString(q.getInt("answer")));Text(q.getString("why"))}
                                    Text("نموذج الكتابة:");German(l.getString("model"))
                                }}
                                item{Panel("ملفات صفية PDF"){Link("حفظ ورقة الطالب بدون الحلول"){launchPdf("khutwa19-"+id+"-student.pdf")};Link("حفظ دليل المعلم والإجابات"){launchPdf("khutwa19-"+id+"-teacher.pdf")};Link("عرض الدرس للطلاب"){openLesson(l,false)}}}
                            }
                            "lesson"->{
                                val l=lesson
                                val stages=listOf("تهيئة ومفردات","الشرح والقواعد","القراءة والحوار","الاستماع والتحدث","الكتابة","اختبار ومراجعة")
                                item{Panel(l.getString("level")+" · "+l.getString("title")){German(l.getString("de"));Text("الخطوة "+(step+1)+" / "+stages.size+" · "+stages[step]);LinearProgressIndicator(progress={(step+1)/stages.size.toFloat()},modifier=Modifier.fillMaxWidth());Text("التقدم في الاختبار: "+correct(l)+" / "+total(l))}}
                                when(step){
                                    0->{
                                        item{Panel("ماذا ستتعلم؟"){Text(l.getString("intro"));l.getJSONArray("goal").strings().forEach{Text("• "+it)}}}
                                        items(l.getJSONArray("words").rows()){w->Panel(w[0]){Text(w[1]);German(w[2])}}
                                    }
                                    1->{
                                        items(l.getJSONArray("grammar").rows()){g->Panel(g[0]){Text(g[1]);German(g[2],true)}}
                                        items(l.getJSONArray("errors").rows()){e->Panel("خطأ شائع"){German(e[0]);Text("الأصح في هذا السياق:");German(e[1]);Text(e[2])}}
                                    }
                                    2->{
                                        item{Panel("اقرأ الحوار"){l.getJSONArray("dialog").rows().forEach{d->German(d[0]);if(showTranslation)Text(d[1])};Link(if(showTranslation)"أخفِ الترجمة" else "أظهر الترجمة"){showTranslation=!showTranslation}}}
                                        item{Panel("قراءة متدرجة"){val r=l.getJSONArray("reading");German(r.getString(0));if(showTranslation)Text(r.getString(1));Link(if(showTranslation)"أخفِ الترجمة" else "أظهر الترجمة"){showTranslation=!showTranslation};Text("حدد الفكرة الرئيسية، ثم استخرج ثلاثة تفاصيل من النص.")}}
                                    }
                                    3->{
                                        item{Panel("الاستماع"){Text(l.getString("listen"));l.getJSONArray("audio").strings().forEach{p->val r=audio[p];if(r!=null){Link(if(playing==p)"إيقاف" else "استمع · تسجيل بشري"){if(playing==p)stop()else play(p)};if(showTranslation){German(r[1]);Text(r[2])}}};Text(l.getString("listenTask"));Link(if(showTranslation)"إخفاء النص والإجابة" else "عرض النص والإجابة"){showTranslation=!showTranslation};if(showTranslation){German(l.getString("script"));Text(l.getString("listenAnswer"))}}}
                                        item{Panel("التحدث"){Text(l.getString("speak"));Link("استوديو تسجيل الصوت والمقارنة"){route("go:v7-record")}}}
                                    }
                                    4->{
                                        item{Panel("اكتب بالألمانية"){Text(l.getString("write"));var draft by rememberSaveable(id){mutableStateOf(get("s19draft/"+id))}
                                            OutlinedTextField(draft,{draft=it.take(6000);showModel=false},Modifier.fillMaxWidth(),minLines=5,label={Text("مسودتك")})
                                            Button({put("s19draft/"+id,draft);showModel=true;status="تم حفظ مسودتك محليًا."},Modifier.fillMaxWidth(),enabled=draft.isNotBlank()){Text("حفظ وقارن بالنموذج")}
                                            if(showModel){German(l.getString("model"));val hints=LearningRules.check(draft);if(hints.isNotEmpty()){Text("ملاحظات آلية محدودة:");hints.forEach{Text(it)}};Text("قيّم إجابتك بنفسك؛ الفحص لا يغطي كل قواعد اللغة.")}
                                            Text("مؤشرات المراجعة:");l.getJSONArray("rubric").strings().forEach{Text("• "+it)}
                                        }}
                                    }
                                    5->{
                                        items(l.getJSONArray("questions").objects().withIndex().toList(),key={it.index}){(i,q)->Panel("سؤال "+(i+1)){
                                            Text(q.getString("text"));val value=get(answerKey(l,i))
                                            q.getJSONArray("options").strings().forEachIndexed{j,o->FilterChip(value==j.toString(),{put(answerKey(l,i),j.toString());revision++},label={Text(o)},modifier=Modifier.fillMaxWidth())}
                                            if(value.isNotEmpty()){val ok=value==q.getInt("answer").toString();Text(if(ok)"إجابة صحيحة" else "أعد المحاولة",color=if(ok)MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.error);Text(q.getString("why"))}
                                        }}
                                        item{Panel("المراجعة"){revision;Text("نتيجتك: "+correct(l)+" / "+total(l));Text(if(correct(l)==total(l))"أكملت أسئلة الوحدة. راجع أداء التحدث والكتابة مع المعلم أو بنفسك." else "أكمل الإجابات الصحيحة، ثم نفذ الواجب.");Text("الواجب: "+l.getString("homework"));Link("حفظ ورقة العمل PDF"){launchPdf("khutwa19-"+id+"-student.pdf")};Link("عودة للوحدات"){go("learn")}}}
                                    }
                                }
                                item{Row(Modifier.fillMaxWidth(),horizontalArrangement=Arrangement.spacedBy(8.dp)){
                                    OutlinedButton({stop();step--;showTranslation=false;showModel=false},enabled=step>0,modifier=Modifier.weight(1f)){Text("السابق")}
                                    Button({stop();step++;showTranslation=false;showModel=false},enabled=step<5,modifier=Modifier.weight(1f)){Text("التالي")}
                                }}
                            }
                            "library"->{
                                val categories=listOf("الكل","طالب","معلم","قواعد","استماع","امتحانات","الحياة")
                                item{Panel("مكتبة المصادر"){Text("روابط خارجية مرتبة؛ ليست مواد منسوخة داخل التطبيق. قد تحتاج إلى اتصال أو حساب، وقد تكون بعض الموارد مدفوعة.")
                                    categories.chunked(3).forEach{group->Row(horizontalArrangement=Arrangement.spacedBy(6.dp)){group.forEach{c->FilterChip(sourceFilter==c,{sourceFilter=c},label={Text(c)})}}}
                                    Link("الكتب الأصلية داخل التطبيق"){route("go:library")};Link("استيراد الصوتيات البشرية"){route("go:academy-resources")}
                                }}
                                items(sources.filter{sourceFilter=="الكل"||it.getString("category")==sourceFilter},key={it.getString("url")}){r->Panel(r.getString("title")){Text(r.getString("level")+" · "+r.getString("category"));Text(r.getString("description"));Link("زيارة المصدر"){confirmLink=r.getString("url");confirmTitle=r.getString("title")}}}
                            }
                            "plan"->{
                                item{Panel("خطة 30 جلسة للمبتدئين"){Text("مقترح للدراسة الذاتية، وليس وعدًا بإتقان A1 خلال شهر. جلسة يومية 20–45 دقيقة. ضع علامة عند إنهاء النشاط، ثم راجع الاختبار.");Text("جلسات أنهيتها: "+plans.count{get("s19plan/"+it.getInt("day"))=="1"}+" / 30")}}
                                items(plans,key={it.getInt("day")}){p->Panel("الجلسة "+p.getInt("day")+" · "+p.getString("title")){
                                    Text(p.getString("task"));Row(verticalAlignment=Alignment.CenterVertically){Checkbox(get("s19plan/"+p.getInt("day"))=="1",{put("s19plan/"+p.getInt("day"),if(it)"1" else "0");revision++});Text("أنهيت النشاط (تقييم ذاتي)")};Link("فتح المادة"){val r=p.getString("route");if(r.startsWith("studio-"))openLesson(lessons.first{it.getString("id")==r},false)else route(r)}
                                }}
                            }
                        }
                        if(status.isNotEmpty())item{Text(status,color=MaterialTheme.colorScheme.primary)}
                    }
                }
                if(page in listOf("learn","teach","library","plan")){
                    NavigationBar(containerColor=MaterialTheme.colorScheme.surface){
                        listOf("learn" to "تعلّم","teach" to "درّس","library" to "المصادر","plan" to "خطتي").forEach{(p,label)->
                            NavigationBarItem(selected=page==p,onClick={go(p)},icon={Text(if(page==p)"●" else "○",fontSize=17.sp)},label={Text(label,fontSize=12.sp)})
                        }
                    }
                }
            }
        }
        if(confirmLink.isNotEmpty())AlertDialog(onDismissRequest={confirmLink=""},title={Text("فتح "+confirmTitle+"؟")},text={Text("سينفتح الموقع الخارجي في المتصفح؛ تطبق شروطه وسياسة خصوصيته.")},confirmButton={TextButton({val url=confirmLink;confirmLink="";if(sources.any{it.getString("url")==url}&&url.startsWith("https://"))try{startActivity(Intent(Intent.ACTION_VIEW,Uri.parse(url)))}catch(e:Exception){status="تعذّر فتح المتصفح."}}){Text("فتح")}},dismissButton={TextButton({confirmLink=""}){Text("إلغاء")}})
    }
}
