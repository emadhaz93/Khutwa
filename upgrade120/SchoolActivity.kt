package app.khutwa.deutsch.lernen

import android.app.Activity
import android.content.Intent
import android.media.MediaPlayer
import android.os.Bundle
import android.widget.VideoView
import android.widget.MediaController
import android.net.Uri
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.compose.BackHandler
import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import androidx.compose.ui.viewinterop.AndroidView
import android.graphics.BitmapFactory
import org.json.JSONArray
import org.json.JSONObject
import java.io.File

class SchoolActivity : ComponentActivity() {
    private val prefs by lazy { getSharedPreferences("khutwa-native",0) }
    private val data by lazy { assets.open("data/school/school.json").bufferedReader().use { JSONObject(it.readText()) } }
    private val curriculum by lazy { assets.open("data/school/curriculum.json").bufferedReader().use { JSONArray(it.readText()) }.objects() }
    private val clips by lazy { assets.open("data/intelligent-audio.tsv").bufferedReader().useLines { seq -> seq.map { it.split('\t') }.filter { it.size>=3 }.associateBy { it[0] } } }
    private var player:MediaPlayer?=null
    private var video:VideoView?=null
    private var playing by mutableStateOf("")
    private var mediaError by mutableStateOf("")
    private fun JSONArray.objects()=(0 until length()).map{getJSONObject(it)}
    private fun JSONArray.strings()=(0 until length()).map{getString(it)}
    private fun JSONArray.rows()=(0 until length()).map{getJSONArray(it).strings()}
    private fun group(name:String)=data.getJSONArray(name).objects()
    private fun value(key:String)=prefs.getString(key,"").orEmpty()
    private fun put(key:String,v:String){prefs.edit().putString(key,v).apply()}
    private fun completed(item:JSONObject):Boolean{
        val qs=item.optJSONArray("questions")?:return false
        return qs.length()>0 && qs.objects().withIndex().all{(i,q)->value("school/"+item.getString("id")+"/"+i)==q.getInt("answer").toString()}
    }
    private fun previousDone(item:JSONObject):Boolean{
        val route=item.getString("route")
        return if(route.startsWith("unit-"))value("done/"+route).isNotEmpty()
        else item.getJSONArray("answers").let{answers-> answers.length()>0 && (0 until answers.length()).all{value("academy/"+route.removePrefix("academy-item-")+"/"+it)==answers.getInt(it).toString()}}
    }
    private fun stop(){
        val old=player;player=null;playing="";old?.release()
        video?.stopPlayback();video=null
    }
    private fun route(route:String){
        stop();setResult(Activity.RESULT_OK,Intent().putExtra("schoolRoute",route));finish()
    }
    private fun play(path:String){
        stop();mediaError=""
        if(!clips.containsKey(path)){mediaError="التسجيل غير متاح.";return}
        try{
            val m=MediaPlayer();player=m
            assets.openFd("data/"+path).use{m.setDataSource(it.fileDescriptor,it.startOffset,it.length)}
            m.setOnCompletionListener{if(player===it)stop()}
            m.setOnErrorListener{src,_,_->if(player===src){stop();mediaError="تعذر تشغيل التسجيل."};true}
            m.setOnPreparedListener{if(player===it)try{it.start()}catch(e:Exception){stop();mediaError="تعذر تشغيل التسجيل."}}
            playing=path;m.prepareAsync()
        }catch(e:Exception){stop();mediaError="تعذر تشغيل التسجيل."}
    }
    override fun onStop(){stop();super.onStop()}
    override fun onDestroy(){stop();super.onDestroy()}
    override fun onCreate(state:Bundle?){
        super.onCreate(state)
        setContent{
            val night=value("night").isNotEmpty()
            MaterialTheme(colorScheme=if(night)darkColorScheme(primary=Color(0xFF82DAD1),background=Color(0xFF0B1F33),surface=Color(0xFF173846))else lightColorScheme(primary=Color(0xFF087E80),background=Color(0xFFF0F7F6),surface=Color.White)){
                CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl){School()}
            }
        }
    }
    @Composable private fun CardPanel(title:String,content:@Composable ColumnScope.()->Unit){
        Card(Modifier.fillMaxWidth(),shape=RoundedCornerShape(20.dp),colors=CardDefaults.cardColors(containerColor=MaterialTheme.colorScheme.surface)){
            Column(Modifier.padding(16.dp),verticalArrangement=Arrangement.spacedBy(9.dp)){Text(title,style=MaterialTheme.typography.titleLarge);content()}
        }
    }
    @Composable private fun Link(label:String,click:()->Unit){OutlinedButton(onClick=click,modifier=Modifier.fillMaxWidth()){Text(label)}}
    @Composable private fun Art(path:String,description:String){
        val bmp=remember(path){try{assets.open("data/"+path).use{BitmapFactory.decodeStream(it)?.asImageBitmap()}}catch(e:Exception){null}}
        if(bmp!=null)Image(bmp,description,Modifier.fillMaxWidth().height(122.dp),contentScale=ContentScale.Crop)
    }
    @Composable private fun Question(item:JSONObject,index:Int,revision:Int,onChange:()->Unit){
        val q=item.getJSONArray("questions").getJSONObject(index)
        val key="school/"+item.getString("id")+"/"+index
        val selected=remember(revision,key){value(key)};val correct=q.getInt("answer")
        CardPanel("سؤال "+(index+1)){
            Text(q.getString("text"),style=MaterialTheme.typography.bodyLarge)
            q.getJSONArray("options").strings().forEachIndexed{i,opt->
                FilterChip(selected=selected==i.toString(),onClick={
                    put(key,i.toString())
                    val k="schoolAttempts/"+item.getString("id")+"/"+(if(i==correct)"right" else "wrong")
                    put(k,((value(k).toIntOrNull()?:0).coerceIn(0,99999)+1).toString());onChange()
                },label={Text(opt)},modifier=Modifier.fillMaxWidth())
            }
            if(selected.isNotEmpty()){
                Text(if(selected==correct.toString())"إجابة صحيحة" else "حاول مرة أخرى",color=if(selected==correct.toString())MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.error)
                if(selected==correct.toString())Text(q.getString("why"))
            }
        }
    }
    @Composable private fun School(){
        var page by rememberSaveable{mutableStateOf("home")}
        var level by rememberSaveable{mutableStateOf("Pre-A1")}
        var chosen by rememberSaveable{mutableStateOf("")}
        var revision by remember{mutableIntStateOf(0)}
        var query by rememberSaveable{mutableStateOf("")}
        var game by rememberSaveable{mutableIntStateOf(0)}
        var episode by rememberSaveable{mutableIntStateOf(0)}
        var position by rememberSaveable{mutableIntStateOf(0)}
        var hideText by rememberSaveable{mutableStateOf(false)}
        val levels=listOf("Pre-A1","A1","A2","B1","B2","C1","C2")
        val foundations=remember{group("foundations")}
        val grammar=remember{group("grammar")}
        val city=remember{group("city")}
        val episodes=remember{group("episodes")}
        val dict=remember{data.getJSONArray("dict").rows()}
        val progress=remember(revision){levels.associateWith{l->if(l=="Pre-A1") Pair(foundations.count{completed(it)},foundations.size) else curriculum.filter{it.getString("level")==l && it.getString("kind")=="lesson"}.let{Pair(it.count{previousDone(it)},it.size)}}}
        val go:(String)->Unit={p->stop();mediaError="";page=p}
        val back:()->Unit={if(page=="home"){stop();finish()}else if(page=="foundation"||page=="level")go("path")else if(page=="mission")go("city")else if(page=="rule")go("grammar")else if(page=="video")go("tv")else go("home")}
        BackHandler{back()}
        Surface(Modifier.fillMaxSize(),color=MaterialTheme.colorScheme.background){
            Column(Modifier.fillMaxSize().safeDrawingPadding().padding(horizontal=14.dp)){
                Row(Modifier.fillMaxWidth().padding(vertical=8.dp),verticalAlignment=Alignment.CenterVertically){
                    TextButton(onClick=back){Text("رجوع")}
                    Text("مدرسة خطوة",style=MaterialTheme.typography.headlineSmall,modifier=Modifier.weight(1f))
                }
                key(page,chosen,level){
                    LazyColumn(Modifier.weight(1f),verticalArrangement=Arrangement.spacedBy(10.dp),contentPadding=PaddingValues(bottom=14.dp)){
                        when(page){
                            "home"->{
                                item{CardPanel("رحلتك من الصفر إلى C2"){
                                    Art("art/brand-berlin.webp","صورة برلين")
                                    val total=progress.values.sumOf{it.second};val done=progress.values.sumOf{it.first}
                                    Text(done.toString()+" / "+total+" درسًا مكتملة بحسب سجلات التطبيق")
                                    LinearProgressIndicator(progress={done.toFloat()/total.coerceAtLeast(1)},modifier=Modifier.fillMaxWidth())
                                    Button({go("path")},Modifier.fillMaxWidth()){Text("ابدأ مسارك الدراسي")}
                                    Link("خطة التعلم الشخصية"){route("intelligent-plan")}
                                }}
                                item{CardPanel("تعلّم وتدرّب"){Link("موسوعة القواعد"){go("grammar")};Link("المعجم المصور"){query="";go("dictionary")};Link("لعبة الكلمات"){go("game")};Link("مدينة خطوة"){go("city")};Link("مختبر الأصوات"){go("sounds")};Link("التسجيل والمقارنة السمعية"){route("v7-record")}}}
                                item{CardPanel("مكتبة خطوة"){Link("Khutwa TV · ثلاثة دروس مرئية"){go("tv")};Link("جلسات استماع بشرية"){go("audio")};Link("دار نشر خطوة · الكتب والقصص"){go("books")};Link("مركز الامتحانات"){route("exams")}}}
                                item{CardPanel("الإنجاز والموارد"){Link("لوحة التقدم"){go("skills")};Link("إدارة الموارد دون إنترنت"){go("resources")};Link("مدرس الجهاز الصوتي"){route("free")};Link("الأكاديمية السابقة"){route("academy")};Link("كل الأدوات السابقة"){route("native-tools")}}}
                            }
                            "path","skills"->{
                                item{CardPanel("المسار الدراسي الموحد"){Text("Pre-A1 تأسيس جديد. A1–C2 يجمع الدروس الأصلية ودروس الأكاديمية. الإكمال لا يعادل شهادة CEFR.")}}
                                items(levels){l->CardPanel(l){val n=progress.getValue(l);Text(n.first.toString()+" / "+n.second+" درسًا");LinearProgressIndicator(progress={n.first.toFloat()/n.second.coerceAtLeast(1)},modifier=Modifier.fillMaxWidth());Link("فتح المستوى"){level=l;go("level")}}}
                                if(page=="skills")item{CardPanel("الممارسة الجديدة"){revision;Text("قواعد مكتملة: "+grammar.count{completed(it)}+" / "+grammar.size);Text("مهمات مدينة مكتملة: "+city.count{completed(it)}+" / "+city.size);Text("بطاقات كلمات صحيحة: "+dict.indices.count{value("schoolGame/"+it)==dict[it][1]}+" / "+dict.size);Link("تحليل الأداء السابق"){route("weekly")}}}
                            }
                            "level"->{
                                item{CardPanel("مستوى "+level){val n=progress.getValue(level);Text(n.first.toString()+" / "+n.second+" درسًا");Text("المواد متاحة دون قفل؛ يُنصح بإكمالها بالتسلسل.")}}
                                if(level=="Pre-A1")items(foundations){l->CardPanel(l.getString("title")){Text(l.getString("goal"));Text(if(completed(l))"اكتملت الأسئلة" else "غير مكتمل");Link("ابدأ الدرس"){chosen=l.getString("id");go("foundation")}}}
                                else{
                                    val lessons=curriculum.filter{it.getString("level")==level&&it.getString("kind")=="lesson"}
                                    items(lessons,key={it.getString("route")}){l->CardPanel(l.getString("title")){Text(l.getString("subtitle"));Text(if(previousDone(l))"مكتمل" else "غير مكتمل");Link("فتح الدرس"){route(l.getString("route"))}}}
                                    item{CardPanel("قراءة واختبار"){Link("مواد الأكاديمية والقصص"){route("academy")};Link("اختبار خطوة · "+level){route("exam-Khutwa-"+level)};Link("الامتحانات السابقة"){route("exams")}}}
                                }
                            }
                            "foundation"->{
                                val l=foundations.firstOrNull{it.getString("id")==chosen}?:foundations.first()
                                val id=l.getString("id");val aud=l.getJSONArray("audio").strings()
                                item{CardPanel(l.getString("title")){Text(l.getString("goal"));Text(l.getString("explain"))}}
                                items(l.getJSONArray("pairs").rows()){pair->CardPanel(pair[0]){Text(pair[1])}}
                                item{CardPanel("الاستماع والنطق"){
                                    if(aud.isEmpty())Text("لا يتوفر تسجيل بشري مطابق لهذه المادة بعد.")
                                    aud.forEach{path->val row=clips[path];if(row!=null){Text(row[1]);if(row[2].isNotEmpty())Text(row[2]);Link(if(playing==path)"إيقاف" else "استمع"){if(playing==path)stop()else play(path)}}}
                                    Text(l.getString("speak"));Link("افتح استوديو التسجيل"){route("v7-record")}
                                }}
                                item{CardPanel("الكتابة"){
                                    Text(l.getString("write"))
                                    var draft by rememberSaveable(id){mutableStateOf(value("schoolDraft/"+id))}
                                    OutlinedTextField(draft,{draft=it.take(4000);put("schoolDraft/"+id,draft)},Modifier.fillMaxWidth(),minLines=3,label={Text("اكتب بالألمانية")})
                                    Text("يحفظ النص محليًا. لا تصحيح آلي شامل.")
                                }}
                                items(l.getJSONArray("questions").length()){i->Question(l,i,revision){revision++}}
                                item{CardPanel("نتيجة الدرس"){revision;Text(if(completed(l))"أكملت الأسئلة الثلاثة بنجاح." else "أجب عن الأسئلة لتسجيل الإنجاز.");Link("العودة إلى المستوى"){go("level")}}}
                            }
                            "grammar"->{
                                item{CardPanel("موسوعة القواعد"){Text("12 قاعدة مرجعية من Pre-A1 إلى C2، مع أمثلة وتطبيق. ليست موسوعة كاملة بعد.");Link("قواعد الأكاديمية والأفعال السابقة"){route("academy")}}}
                                items(grammar){g->CardPanel(g.getString("level")+" · "+g.getString("title")){Text(g.getString("example"));Link("شرح وتطبيق"){chosen=g.getString("id");go("rule")}}}
                            }
                            "rule"->{
                                val g=grammar.firstOrNull{it.getString("id")==chosen}?:grammar.first()
                                item{CardPanel(g.getString("title")){Text(g.getString("example"));Text(g.getString("explain"))}}
                                item{Question(g,0,revision){revision++}}
                            }
                            "city"->{
                                item{CardPanel("مدينة خطوة"){Text("أربع مهمات لغوية متسلسلة. اختر العبارة المناسبة في كل موقف.");Link("عالم ألمانيا السابق"){route("world")}}}
                                items(city){m->CardPanel(m.getString("title")){Art(m.getString("art"),m.getString("title"));Text(m.getString("explain"));Text(if(completed(m))"مهمة مكتملة" else "مهمة جديدة");Link("ادخل المكان"){chosen=m.getString("id");go("mission")}}}
                            }
                            "mission"->{
                                val m=city.firstOrNull{it.getString("id")==chosen}?:city.first()
                                item{CardPanel(m.getString("title")){Art(m.getString("art"),m.getString("title"));Text(m.getString("explain"))}}
                                items(m.getJSONArray("questions").length()){i->Question(m,i,revision){revision++}}
                                item{CardPanel("المهمة"){revision;Text(if(completed(m))"نجحت في جميع خطوات المهمة." else "أعد المحاولة حتى تتقن العبارات.");Link("العودة للمدينة"){go("city")}}}
                            }
                            "dictionary"->{
                                val results=dict.filter{r->r.any{it.contains(query.trim(),ignoreCase=true)}}
                                item{CardPanel("المعجم البصري"){Text("12 بطاقة مصورة برموز واضحة، مع الجنس والجمع والمثال.");OutlinedTextField(query,{query=it},Modifier.fillMaxWidth(),label={Text("بحث بالعربية أو الألمانية")});Link("القاموس الأصلي الكامل"){route("lex")}}}
                                items(results){r->CardPanel(r[0]+"  "+r[1]){Text(r[3],style=MaterialTheme.typography.titleMedium);Text("الجمع: "+r[2]);Text(r[4]);Text(r[5])}}
                            }
                            "game"->{
                                val n=game.coerceIn(0,dict.lastIndex);val r=dict[n]
                                item{CardPanel("تحدّي المفردات"){Text("بطاقة "+(n+1)+" / "+dict.size);Text(r[0]+"  "+r[3],style=MaterialTheme.typography.headlineMedium)
                                    val choices=remember(n){listOf(r[1],dict[(n+1)%dict.size][1],dict[(n+5)%dict.size][1]).shuffled(java.util.Random(n.toLong()))}
                                    val answer=remember(revision,n){value("schoolGame/"+n)}
                                    choices.forEach{c->Link(c){put("schoolGame/"+n,c);revision++}}
                                    if(answer.isNotEmpty())Text(if(answer==r[1])"صحيح: "+r[4] else "حاول مرة أخرى")
                                    Button({game=(n+1)%dict.size},Modifier.fillMaxWidth()){Text("البطاقة التالية")}
                                    Text("إجابات صحيحة: "+dict.indices.count{value("schoolGame/"+it)==dict[it][1]}+" / "+dict.size)
                                    Link("الألعاب السابقة"){route("v7-games")}
                                }}
                            }
                            "sounds"->{
                                item{CardPanel("مختبر مخارج الحروف"){Text("إرشادات للتدرب السمعي والحركي. لا يحسب التطبيق درجة دقيقة لمخارج الحروف.");Link("استوديو النطق"){route("v7-record")}}}
                                items(data.getJSONArray("sounds").rows()){s->CardPanel(s[0]){Text(s[1],style=MaterialTheme.typography.headlineSmall);Text(s[2]);if(s[3].isNotEmpty()){Text(s[4]);Link(if(playing==s[3])"إيقاف" else "استمع إلى المثال البشري"){if(playing==s[3])stop()else play(s[3])}}else Text("لا يوجد تسجيل مطابق في هذه البطاقة بعد.")}}
                            }
                            "tv"->{
                                item{CardPanel("Khutwa TV"){Text("ثلاثة دروس فيديو قصيرة من شرائح تعليمية أصلية، مع تسجيلات FSI البشرية والنص الألماني. ليست تصويرًا لمدرس حقيقي.")}}
                                items(episodes.size){i->CardPanel(episodes[i].getString("title")){Text("فيديو تدريبي · نص ألماني متزامن");Link("شاهد الفيديو"){episode=i;go("video")}}}
                            }
                            "video"->{
                                val e=episodes[episode.coerceIn(episodes.indices)]
                                item{CardPanel(e.getString("title")){
                                    AndroidView(factory={ctx->
                                        VideoView(ctx).apply{
                                            val file=File(cacheDir,"school-video-"+episode+".mp4")
                                            try{
                                                assets.open("data/school/video/"+episode+".mp4").use{src->file.outputStream().use{src.copyTo(it)}}
                                                setVideoURI(Uri.fromFile(file));val controller=MediaController(ctx);controller.setAnchorView(this);setMediaController(controller)
                                                setOnErrorListener{_,_,_->mediaError="تعذّر تشغيل الفيديو.";true};video=this
                                            }catch(e:Exception){mediaError="تعذّر فتح الفيديو."}
                                        }
                                    },modifier=Modifier.fillMaxWidth().aspectRatio(16f/9f),onRelease={v->v.stopPlayback();if(video===v)video=null})
                                    Text("اضغط على الفيديو لإظهار أدوات التشغيل.")
                                    e.getJSONArray("files").strings().forEach{p->clips[p]?.let{r->Text(r[1]);Text(r[2])}}
                                }}
                            }
                            "audio"->{
                                val e=episodes[episode.coerceIn(episodes.indices)];val paths=e.getJSONArray("files").strings()
                                val p=position.coerceIn(paths.indices);val path=paths[p];val row=clips[path]
                                item{CardPanel("جلسات الاستماع البشرية"){
                                    Text("مقاطع أرشيفية مجمّعة بحسب الموضوع، لا حلقات بودكاست جديدة.")
                                    episodes.forEachIndexed{i,x->Link(x.getString("title")){stop();episode=i;position=0}}
                                    Text(e.getString("title")+" · "+(p+1)+" / "+paths.size)
                                    if(!hideText&&row!=null){Text(row[1],style=MaterialTheme.typography.titleLarge);Text(row[2])}
                                    Link(if(hideText)"كشف النص" else "إخفاء النص"){hideText=!hideText}
                                    Link(if(playing.isNotEmpty())"إيقاف" else "استمع"){if(playing.isNotEmpty())stop()else play(path)}
                                    Row(horizontalArrangement=Arrangement.spacedBy(8.dp)){OutlinedButton({stop();position=(p-1).coerceAtLeast(0)},enabled=p>0){Text("السابق")};Button({stop();position=(p+1).coerceAtMost(paths.lastIndex)},enabled=p<paths.lastIndex){Text("التالي")}}
                                    Link("مكتبة الإملاء السابقة"){route("intelligent-audio")}
                                }}
                            }
                            "books"->{
                                item{CardPanel("دار نشر خطوة"){Text("الكتب السابقة محفوظة. الرواية الأصلية بداية جديدة من خمسة فصول.")}}
                                items(curriculum.filter{it.getString("route").matches(Regex("academy-item-story-(19|20|21|22|23)"))},key={it.getString("route")}){b->CardPanel(b.getString("title")){Text(b.getString("subtitle"));Link("اقرأ الفصل"){route(b.getString("route"))}}}
                                item{CardPanel("مكتبة الكتب"){Link("الكتب الأصلية وملفات PDF"){route("library")};Link("كتب الأكاديمية التفاعلية"){route("academy-books")};Link("القصص والقراءات"){route("academy")}}}
                            }
                            "resources"->{
                                item{CardPanel("موارد دون إنترنت"){Text("الدروس والقصص والفيديوهات الثلاثة داخل التطبيق.")
                                    val folder=File(filesDir,"academy-audio")
                                    val count=if(File(folder,".ready").isFile)folder.listFiles()?.count{it.name.matches(Regex("tv8-[0-9]+[.]mp3"))}?:0 else 0
                                    Text("حزمة التسجيلات الاختيارية: "+count+" / 600 ملفًا محليًا")
                                    Link("استيراد الحزمة والتحقق من بصمتها"){route("academy-resources")}
                                    Link("النسخ الاحتياطي السابق"){route("transfer")}
                                    Link("تفضيلات الخصوصية"){route("options")}
                                    Text("المجتمع العالمي والمكالمات السحابية والحسابات غير متاحة دون خادم آمن. لا يحفظ هذا المركز تسجيلاتك أو يرسلها.")
                                }}
                            }
                        }
                        if(mediaError.isNotEmpty())item{Text(mediaError,color=MaterialTheme.colorScheme.error)}
                    }
                }
            }
        }
    }
}
