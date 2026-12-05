package app.khutwa.deutsch.lernen

import android.app.Activity
import android.content.Intent
import android.media.MediaPlayer
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.ui.Alignment
import java.time.LocalDate
import org.json.JSONArray

/** First Compose destination. No network account or simulated community. */
class GlobalActivity : ComponentActivity() {
    private val prefs by lazy { getSharedPreferences("khutwa-native",0) }
    private var player:MediaPlayer?=null
    private var playing by mutableStateOf(false)
    private var audioError by mutableStateOf("")
    private val phrases by lazy {
        assets.open("data/global/phrases.json").bufferedReader().use { r ->
            val arr=JSONArray(r.readText())
            (0 until arr.length()).map { i ->
                val x=arr.getJSONArray(i)
                (0 until x.length()).map { j -> x.getString(j) }
            }
        }
    }
    private val clips by lazy {
        assets.open("data/global/listening.tsv").bufferedReader().useLines { lines ->
            lines.map { it.split('\t') }.filter { it.size>=7 && it[3].startsWith("sound/") && it[3].endsWith(".mp3") }.toList()
        }
    }
    override fun onCreate(savedInstanceState:Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            val dark=prefs.getString("night","")=="1" || isSystemInDarkTheme()
            MaterialTheme(colorScheme=if(dark) darkColorScheme(primary=Color(0xFF82DAD1),background=Color(0xFF0B1F33),surface=Color(0xFF163746)) else lightColorScheme(primary=Color(0xFF087E80),background=Color(0xFFF1F8F7),surface=Color.White)) {
                CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl) { GlobalScreen() }
            }
        }
    }
    private fun route(id:String){
        stopAudio();setResult(Activity.RESULT_OK,Intent().putExtra("route",id));finish()
    }
    private fun share(s:String){
        startActivity(Intent.createChooser(Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT,s),"مشاركة"))
    }
    private fun stopAudio(){player?.release();player=null;playing=false}
    private fun play(path:String){
        stopAudio();audioError=""
        try{
            val m=MediaPlayer();player=m
            assets.openFd("data/"+path).use { m.setDataSource(it.fileDescriptor,it.startOffset,it.length) }
            m.setOnCompletionListener { stopAudio() }
            m.setOnErrorListener { _,_,_ -> audioError="تعذّر تشغيل التسجيل.";stopAudio();true }
            m.setOnPreparedListener { if(player===it){it.start();playing=true} }
            m.prepareAsync()
        }catch(e:Exception){stopAudio();audioError="تعذّر تشغيل التسجيل."}
    }
    override fun onStop(){stopAudio();super.onStop()}
    override fun onDestroy(){stopAudio();super.onDestroy()}
    private fun due(i:Int):Long=prefs.getString("g9due/"+i,"0")?.toLongOrNull()?:0
    private fun stage(i:Int):Int=prefs.getString("g9stage/"+i,"0")?.toIntOrNull()?.coerceIn(0,5)?:0
    private fun today()=LocalDate.now().toEpochDay()
    private fun review(i:Int,remembered:Boolean){
        val next=ReviewSchedule.next(stage(i),remembered)
        prefs.edit().putString("g9stage/"+i,next.toString()).putString("g9due/"+i,ReviewSchedule.due(today(),next).toString()).apply()
    }
    @Composable private fun Panel(title:String,content:@Composable ColumnScope.()->Unit){
        Card(modifier=Modifier.fillMaxWidth(),shape=RoundedCornerShape(20.dp),colors=CardDefaults.cardColors(containerColor=MaterialTheme.colorScheme.surface)){
            Column(Modifier.padding(16.dp),verticalArrangement=Arrangement.spacedBy(10.dp)){
                Text(title,style=MaterialTheme.typography.titleLarge)
                content()
            }
        }
    }
    @Composable private fun GlobalScreen(){
        var page by remember { mutableStateOf("home") }
        var language by remember { mutableIntStateOf((prefs.getString("g9lang","1")?.toIntOrNull()?:1).coerceIn(1,5)) }
        var revision by remember { mutableIntStateOf(0) }
        var reveal by remember { mutableStateOf(false) }
        var card by remember { mutableIntStateOf(-1) }
        var clip by remember { mutableIntStateOf(0) }
        var transcript by remember { mutableStateOf(false) }
        var phrasePage by remember { mutableIntStateOf(0) }
        val names=listOf("العربية","English","Français","Türkçe","Українська")
        val goBack={stopAudio();if(page=="home")finish() else page="home"}
        androidx.activity.compose.BackHandler { goBack() }
        Surface(Modifier.fillMaxSize(),color=MaterialTheme.colorScheme.background){
            Column(Modifier.fillMaxSize().safeDrawingPadding().padding(horizontal=14.dp)){
                Row(Modifier.fillMaxWidth().padding(vertical=8.dp),verticalAlignment=Alignment.CenterVertically){
                    TextButton(onClick=goBack){Text("رجوع")}
                    Text("خطوة العالمية",style=MaterialTheme.typography.headlineSmall,modifier=Modifier.weight(1f))
                }
                LazyColumn(modifier=Modifier.weight(1f),verticalArrangement=Arrangement.spacedBy(10.dp),contentPadding=PaddingValues(bottom=16.dp)){
                    when(page){
                        "home"->{
                            item { Panel("تعلّم الألمانية بطريقتك"){Text("أدوات عالمية تعمل محليًا. المنهج السابق محفوظ بالكامل.");Button({page="languages"},Modifier.fillMaxWidth()){Text("لغات التعلم")};Button({page="memory"},Modifier.fillMaxWidth()){Text("خريطة الذاكرة")};OutlinedButton({page="passport"},Modifier.fillMaxWidth()){Text("جواز المهارات")}} }
                            item { Panel("استماع ومحادثة"){Button({page="audio"},Modifier.fillMaxWidth()){Text("جلسة استماع بشرية")};OutlinedButton({route("free")},Modifier.fillMaxWidth()){Text("المدرّس الصوتي الموجود")};OutlinedButton({page="dialect"},Modifier.fillMaxWidth()){Text("اختلافات إقليمية")}} }
                            item { Panel("الدراسة والعمل"){Button({route("academy-item-story-19")},Modifier.fillMaxWidth()){Text("بداية جديدة · الفصل الأول")};OutlinedButton({route("academy-item-story-20")},Modifier.fillMaxWidth()){Text("الفصل الثاني")};OutlinedButton({route("academy-item-story-21")},Modifier.fillMaxWidth()){Text("الفصل الثالث")};OutlinedButton({page="teacher"},Modifier.fillMaxWidth()){Text("ورقة واجب للمدرس")};OutlinedButton({route("transfer")},Modifier.fillMaxWidth()){Text("نقل التقدم ومزامنته")};OutlinedButton({page="privacy"},Modifier.fillMaxWidth()){Text("الخصوصية وحالة الخدمات")}} }
                        }
                        "languages"->{
                            item { Panel("اختر لغة شرح العبارات"){Text("هذه ترجمة للمسار المصغر فقط؛ بقية التطبيق ما زالت بالعربية.");names.forEachIndexed { i,n -> FilterChip(selected=language==i+1,onClick={language=i+1;prefs.edit().putString("g9lang",language.toString()).apply()},label={Text(n)}) }} }
                            items(phrases.drop(phrasePage*8).take(8)){ x -> Panel(x[0]){Text(x[language],style=MaterialTheme.typography.bodyLarge)} }
                            item { Row(horizontalArrangement=Arrangement.spacedBy(8.dp)){OutlinedButton({phrasePage=(phrasePage-1).coerceAtLeast(0)},enabled=phrasePage>0){Text("السابق")};Button({phrasePage++},enabled=(phrasePage+1)*8<phrases.size){Text("التالي")}} }
                        }
                        "memory"->{
                            val pending=remember(revision){phrases.indices.filter{due(it)<=today()}}
                            val index=if(card in pending) card else pending.firstOrNull()?:-1
                            item { Panel("المراجعة المتباعدة"){Text("مستحق اليوم: "+pending.size+" من "+phrases.size);Text("الكلمات الراسخة: "+phrases.indices.count{stage(it)>=3}+" · مواعيد مراجعة محلية، وليست تنبؤًا بذاكرتك.")} }
                            if(index>=0){
                                item { Panel(phrases[index][0]){
                                    if(reveal){
                                        Text(phrases[index][language],style=MaterialTheme.typography.headlineSmall)
                                        Button({review(index,true);reveal=false;card=-1;revision++},Modifier.fillMaxWidth()){Text("تذكّرت")}
                                        OutlinedButton({review(index,false);reveal=false;card=pending.firstOrNull{it!=index}?:index;revision++},Modifier.fillMaxWidth()){Text("أحتاج مراجعة")}
                                    }else Button({reveal=true},Modifier.fillMaxWidth()){Text("كشف المعنى")}
                                }}
                            }else item{Panel("أكملت مراجعات اليوم"){Text("تعود البطاقات في الموعد المحدد تلقائيًا عند فتح هذا القسم.")}}
                            item { OutlinedButton({route("review")},Modifier.fillMaxWidth()){Text("المراجعة الأصلية الكاملة")} }
                        }
                        "passport"->{
                            val basic=intent.getIntExtra("basic",0)
                            val academy=intent.getIntExtra("academy",0)
                            val total=intent.getIntExtra("academyTotal",0)
                            val report="Khutwa – تقرير إنجاز تدريبي\nالدروس الأساسية: "+basic+"/108\nمواد الأكاديمية: "+academy+"/"+total+"\nXP: "+intent.getIntExtra("xp",0)+"\nليس شهادة معتمدة."
                            item { Panel("جواز المهارات اللغوية"){Text("المستوى المختار: "+(intent.getStringExtra("level")?:"A1"));Text("الدروس الأساسية المكتملة: "+basic+" / 108");LinearProgressIndicator(progress={basic.coerceIn(0,108)/108f},modifier=Modifier.fillMaxWidth());Text("مواد الأكاديمية المكتملة: "+academy+" / "+total);LinearProgressIndicator(progress={academy.coerceAtLeast(0).toFloat()/total.coerceAtLeast(1).coerceAtLeast(academy)},modifier=Modifier.fillMaxWidth());Text("XP: "+intent.getIntExtra("xp",0));Text("إنجاز تدريبي ذاتي وليس اعتماد CEFR.");Button({share(report)},Modifier.fillMaxWidth()){Text("مشاركة تقرير الإنجاز")};OutlinedButton({route("weekly")},Modifier.fillMaxWidth()){Text("تحليل المهارات الأسبوعي")}} }
                        }
                        "audio"->{
                            item { Panel("جلسة استماع بشرية"){Text("مقاطع بشرية موثقة من المكتبة السابقة، مع النص الألماني والترجمة. ليست تسجيلًا جديدًا أو حلقة بودكاست كاملة.")}
                            }
                            if(clips.isNotEmpty()){
                                val x=clips[clip.coerceIn(clips.indices)]
                                item { Panel("المقطع "+(clip+1)+" من "+clips.size){
                                    if(transcript){Text(x[1],style=MaterialTheme.typography.headlineSmall);Text(x[2])}
                                    Button({if(playing)stopAudio() else play(x[3])},Modifier.fillMaxWidth()){Text(if(playing)"إيقاف" else "استمع")}
                                    OutlinedButton({transcript=!transcript},Modifier.fillMaxWidth()){Text(if(transcript)"إخفاء النص" else "عرض النص")}
                                    if(audioError.isNotEmpty())Text(audioError)
                                    Row(horizontalArrangement=Arrangement.spacedBy(8.dp)){OutlinedButton({stopAudio();clip--;transcript=false},enabled=clip>0){Text("السابق")};Button({stopAudio();clip++;transcript=false},enabled=clip+1<clips.size){Text("التالي")}}
                                }}
                            }
                            item { OutlinedButton({route("academy-radio")},Modifier.fillMaxWidth()){Text("مكتبة الصوتيات الكاملة")} }
                        }
                        "dialect"->{
                            item { Panel("ألمانية متعددة المراكز"){Text("هذه فروق مفردات مكتوبة شائعة، وليست قواعد حصرية لكل بلد. تسجيلات اللهجات المتخصصة لم تُضف بعد.")} }
                            items(listOf(listOf("الخبز الصغير","Brötchen","Semmel","Brötli"),listOf("المشمش","Aprikose","Marille","Aprikose"),listOf("الدرج","Treppe","Stiege","Treppe"),listOf("الدراجة","Fahrrad","Fahrrad","Velo"),listOf("شهر يناير","Januar","Jänner","Januar"),listOf("المستشفى","Krankenhaus","Krankenhaus","Spital"))){ x -> Panel(x[0]){Text("Deutschland: "+x[1]);Text("Österreich: "+x[2]);Text("Schweiz: "+x[3])} }
                        }
                        "teacher"->{
                            item { Panel("واجب قابل للمشاركة"){Text("نموذج محلي للمدرس، لا حسابات صفوف أو بيانات طلاب على خادم.");Text("1. اكتب خمس جمل عن يومك.\n2. اشرح الفرق بين weil وdeshalb.\n3. اقرأ قصة من الأكاديمية واكتب ملخصًا.");Button({share("Khutwa – واجب تدريبي\n1. اكتب خمس جمل بالألمانية عن يومك.\n2. اشرح الفرق بين weil وdeshalb.\n3. اقرأ قصة واكتب ملخصًا بالألمانية.")},Modifier.fillMaxWidth()){Text("مشاركة الواجب")}} }
                        }
                        "privacy"->{
                            item { Panel("الخصوصية والخدمات"){Text("مراجعات هذا المركز وتفضيل اللغة محفوظة محليًا. لا يتصل المركز بخادم خاص بنا ولا يرسل التسجيلات. المدرّس الصوتي القديم قد يستخدم خدمات الجهاز وفق إعداداته.");Text("المجتمع العالمي والمكالمات السحابية وحسابات المعاهد غير متاحة في هذه الدفعة. تحتاج إلى خادم وسياسات أمان وإشراف.");OutlinedButton({route("options")},Modifier.fillMaxWidth()){Text("إعدادات التطبيق")};OutlinedButton({route("academy-resources")},Modifier.fillMaxWidth()){Text("الموارد والتراخيص")}} }
                        }
                    }
                }
            }
        }
    }
}
