package app.khutwa.deutsch.lernen

import android.app.Activity
import android.content.Intent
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
import org.json.JSONArray
import org.json.JSONObject
import java.time.LocalDate
import java.util.Locale
import java.text.Normalizer
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

class ImmersiveActivity : ComponentActivity(){
    private val prefs by lazy{getSharedPreferences("khutwa-native",0)}
    private val data by lazy{assets.open("data/immersion/content.json").bufferedReader().use{JSONObject(it.readText())}}
    private fun rows(name:String)=data.getJSONArray(name).let{a->(0 until a.length()).map{a.getJSONObject(it)}}
    private fun get(key:String)=prefs.getString(key,"").orEmpty()
    private fun put(key:String,v:String){prefs.edit().putString(key,v).apply()}
    private fun route(id:String){
        setResult(Activity.RESULT_OK,Intent().putExtra("immersiveRoute",id));finish()
    }
    private fun normalize(s:String):String=Normalizer.normalize(s.lowercase(Locale.ROOT),Normalizer.Form.NFD).replace(Regex("\\p{M}+"),"").replace("ß","ss").trim()
    private data class Result(val kind:String,val title:String,val detail:String,val route:String,val index:String)
    private suspend fun loadSearch():List<Result> = withContext(Dispatchers.IO){
        val all=ArrayList<Result>()
        assets.open("data/school/curriculum.json").bufferedReader().use{r->
            val arr=JSONArray(r.readText())
            for(i in 0 until arr.length()){
                val v=arr.getJSONObject(i)
                val title=v.getString("title");val detail=v.getString("level")+" · "+v.getString("subtitle")
                all.add(Result("المناهج والقراءات",title,detail,v.getString("route"),normalize(title+" "+detail)))
            }
        }
        for(name in listOf("lex","phrases")){
            assets.open("data/"+name+".tsv").bufferedReader().useLines{lines->
                lines.forEach{line->
                    val r=line.split('\t')
                    if(r.size>=6&&r[0]=="pair")all.add(Result(if(name=="lex")"المعجم" else "العبارات",r[1],r[2]+" · "+r[4],if(name=="lex")"lex" else "phrases",normalize(r[1]+" "+r[2]+" "+r[5])))
                }
            }
        }
        assets.open("data/books.tsv").bufferedReader().useLines{lines->
            lines.forEach{line->val r=line.split('\t');if(r.size>=3&&r[0]=="pdf")all.add(Result("الكتب",r[2],r[1],"library",normalize(r[1]+" "+r[2])))}
        }
        all
    }
    override fun onCreate(state:Bundle?){
        super.onCreate(state)
        setContent{
            val night=get("night").isNotEmpty()
            MaterialTheme(colorScheme=if(night)darkColorScheme(primary=Color(0xFF82DAD1),surface=Color(0xFF173846),background=Color(0xFF0B1F33))else lightColorScheme(primary=Color(0xFF087E80),background=Color(0xFFF0F7F6),surface=Color.White)){
                CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl){Immersion()}
            }
        }
    }
    @Composable private fun Panel(title:String,content:@Composable ColumnScope.()->Unit){
        Card(Modifier.fillMaxWidth(),shape=RoundedCornerShape(20.dp),colors=CardDefaults.cardColors(containerColor=MaterialTheme.colorScheme.surface)){
            Column(Modifier.padding(16.dp),verticalArrangement=Arrangement.spacedBy(9.dp)){Text(title,style=MaterialTheme.typography.titleLarge);content()}
        }
    }
    @Composable private fun Link(title:String,action:()->Unit){
        OutlinedButton(onClick=action,modifier=Modifier.fillMaxWidth()){Text(title)}
    }
    @Composable private fun German(text:String){
        CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Ltr){Text(text,style=MaterialTheme.typography.titleMedium,modifier=Modifier.fillMaxWidth())}
    }
    @Composable private fun Immersion(){
        var page by rememberSaveable{mutableStateOf(if(intent.getBooleanExtra("cards",false))"cards" else "home")}
        var chosen by rememberSaveable{mutableStateOf("")}
        var node by rememberSaveable{mutableStateOf("start")}
        var feedback by rememberSaveable{mutableStateOf("")}
        var showArabic by rememberSaveable{mutableStateOf(true)}
        var sentence by rememberSaveable{mutableIntStateOf(0)}
        var selected by rememberSaveable{mutableStateOf("")}
        var checked by rememberSaveable{mutableStateOf(false)}
        var revision by remember{mutableIntStateOf(0)}
        var query by rememberSaveable{mutableStateOf("")}
        var searchPage by rememberSaveable{mutableIntStateOf(0)}
        var index by remember{mutableStateOf<List<Result>?>(null)}
        var searchError by remember{mutableStateOf(false)}
        var journalDate by rememberSaveable{mutableStateOf(LocalDate.now().toString())}
        var draft by rememberSaveable{mutableStateOf(get("i13journal/"+journalDate))}
        var journalChecked by rememberSaveable{mutableStateOf(false)}
        var confirmDelete by remember{mutableStateOf(false)}
        var prompt by rememberSaveable{mutableIntStateOf(0)}
        var cardGerman by rememberSaveable{mutableStateOf("")}
        var cardArabic by rememberSaveable{mutableStateOf("")}
        var message by rememberSaveable{mutableStateOf("")}
        var revealCard by rememberSaveable{mutableStateOf("")}
        val dialogues=remember{rows("dialogues")};val tasks=remember{rows("sentences")}
        val families=remember{rows("families")};val culture=remember{rows("culture")};val prompts=remember{rows("prompts")}
        val searchTerm=normalize(query)
        val hits=remember(index,searchTerm){if(searchTerm.length<2)emptyList() else index.orEmpty().filter{r->searchTerm.split(Regex("\\s+")).all{r.index.contains(it)}}}
        val savedCards=remember(revision,page){if(page=="cards")prefs.all.keys.filter{it.startsWith("i13card/")}.sorted().mapNotNull{k->try{Pair(k,JSONObject(get(k)))}catch(e:Exception){null}} else emptyList()}
        val dates=remember(revision,page){if(page=="journal")prefs.all.keys.filter{it.startsWith("i13journal/")&&get(it).isNotBlank()}.map{it.substringAfter("/")}.sortedDescending() else emptyList()}
        val go:(String)->Unit={p->page=p;message=""}
        val back:()->Unit={if(page=="home")finish()else if(page=="dialogue")go("dialogues")else go("home")}
        BackHandler{back()}
        LaunchedEffect(page){if(page=="search"&&index==null){try{index=loadSearch()}catch(e:kotlinx.coroutines.CancellationException){throw e}catch(e:Exception){searchError=true}}}
        Surface(Modifier.fillMaxSize(),color=MaterialTheme.colorScheme.background){
            Column(Modifier.fillMaxSize().safeDrawingPadding().padding(horizontal=14.dp)){
                Row(Modifier.fillMaxWidth().padding(vertical=8.dp),verticalAlignment=Alignment.CenterVertically){
                    TextButton(onClick=back){Text("رجوع")};Text("عِش الألمانية",style=MaterialTheme.typography.headlineSmall,modifier=Modifier.weight(1f))
                }
                key(page,chosen){
                    LazyColumn(Modifier.weight(1f),verticalArrangement=Arrangement.spacedBy(10.dp),contentPadding=PaddingValues(bottom=16.dp)){
                        when(page){
                            "home"->{
                                item{Panel("Immersive German"){
                                    Text("تدرّب على اتخاذ القرارات والتعبير بالألمانية. جميع هذه التدريبات محلية، دون حساب أو خادم.")
                                    Button({go("dialogues")},Modifier.fillMaxWidth()){Text("المحادثات والحكايات المتفرعة")}
                                    Link("مصنع الجمل"){go("sentences")};Link("شبكة المفردات"){go("families")}
                                }}
                                item{Panel("تحدث وفكّر بالألمانية"){
                                    Link("مذكراتي بالألمانية"){go("journal")};Link("التفكير بالألمانية"){go("thinking")};Link("الثقافة والتواصل"){go("culture")};Link("مختبر الأخطاء الشائعة"){go("errors")};Link("المدرس الصوتي المتاح"){route("free")}
                                }}
                                item{Panel("أدواتك الشخصية"){
                                    Link("البحث الشامل"){query="";searchPage=0;go("search")};Link("بطاقاتي الشخصية والكاميرا"){go("cards")};Link("مترجم الكاميرا"){route("v7-camera")};Link("الموارد والتنزيلات"){route("academy-resources")};Link("مدرسة خطوة"){route("school")};Link("الامتحانات والمهن"){route("intelligent-career")};Link("مركز الامتحانات"){route("exams")}
                                }}
                                item{Panel("تقدمك في التدريب الجديد"){
                                    revision
                                    Text("جمل مكتملة: "+tasks.count{get("i13sentence/"+it.getString("id"))=="1"}+" / "+tasks.size)
                                    Text("نهايات زرتها: "+dialogues.sumOf{d->d.getJSONObject("nodes").keys().asSequence().count{n->get("i13end/"+d.getString("id")+"/"+n)=="1"}})
                                    Text("الأرقام تصف الإنجاز الفعلي، لا درجة إتقان CEFR.")
                                }}
                            }
                            "dialogues"->{
                                item{Panel("الحوارات المتفرعة"){Text("اختر ردًا، واقرأ الملاحظة، ثم تابع المسار. هذه محاكاة نصية مؤلفة وليست مكالمات مع أشخاص أو ذكاء اصطناعي.")}}
                                items(dialogues){d->Panel(d.getString("level")+" · "+d.getString("title")){
                                    val n=d.getJSONObject("nodes")
                                    val endings=n.keys().asSequence().filter{n.getJSONObject(it).has("ending")}.toList()
                                    Text("النهايات المستكشفة: "+endings.count{get("i13end/"+d.getString("id")+"/"+it)=="1"}+" / "+endings.size)
                                    Link("ابدأ الموقف"){chosen=d.getString("id");node=d.getString("start");feedback="";go("dialogue")}
                                }}
                            }
                            "dialogue"->{
                                val d=dialogues.firstOrNull{it.getString("id")==chosen}?:dialogues.first()
                                val nodes=d.getJSONObject("nodes");val n=nodes.getJSONObject(node)
                                item{Panel(d.getString("title")){
                                    if(feedback.isNotEmpty())Text(feedback,color=MaterialTheme.colorScheme.primary)
                                    German(n.getString("de"))
                                    if(showArabic)Text(n.getString("ar"))
                                    Link(if(showArabic)"إخفاء الترجمة" else "عرض الترجمة"){showArabic=!showArabic}
                                    if(n.has("ending")){
                                        Text("النهاية: "+n.getString("ending"))
                                        Link("جرب مسارًا آخر"){node=d.getString("start");feedback=""}
                                        Link("المواقف الأخرى"){go("dialogues")}
                                    }else{
                                        val arr=n.getJSONArray("choices")
                                        for(i in 0 until arr.length()){
                                            val c=arr.getJSONObject(i)
                                            Link(c.getString("de")){
                                                feedback=c.getString("feedback");node=c.getString("next")
                                                if(nodes.getJSONObject(node).has("ending")){put("i13end/"+d.getString("id")+"/"+node,"1");revision++}
                                            }
                                        }
                                    }
                                }}
                            }
                            "sentences"->{
                                val i=sentence.coerceIn(tasks.indices);val t=tasks[i]
                                val words=t.getString("de").split(" ")
                                val order=words.indices.shuffled(java.util.Random((i+127).toLong()))
                                val selectedIndices=selected.split(",").mapNotNull{it.toIntOrNull()}.filter{it in words.indices}.distinct()
                                val answer=selectedIndices.map{words[it]}.joinToString(" ")
                                item{Panel("مصنع الجمل · "+t.getString("level")){
                                    Text(t.getString("topic"));Text(t.getString("ar"))
                                    Text((i+1).toString()+" / "+tasks.size)
                                    German(if(answer.isEmpty())"…" else answer)
                                    Text("اضغط الكلمات بالترتيب المطلوب، ثم اضغط تحقق. بعض الجمل تقبل ترتيبًا بديلًا؛ هذا التمرين يستهدف النموذج المحدد.")
                                    order.filter{it !in selectedIndices}.forEach{w->Link(words[w]){selected=(selectedIndices+w).joinToString(",");checked=false}}
                                    Row(horizontalArrangement=Arrangement.spacedBy(8.dp)){
                                        OutlinedButton({selected=selectedIndices.dropLast(1).joinToString(",");checked=false},enabled=selectedIndices.isNotEmpty()){Text("تراجع")}
                                        Button({checked=true;if(answer==t.getString("de")){put("i13sentence/"+t.getString("id"),"1");revision++}},enabled=selectedIndices.size==words.size){Text("تحقق")}
                                    }
                                    if(checked){
                                        Text(if(answer==t.getString("de"))"صحيح" else "قارن ترتيبك بالنموذج")
                                        German(t.getString("de"));Text(t.getString("why"))
                                    }
                                    Row(horizontalArrangement=Arrangement.spacedBy(8.dp)){
                                        OutlinedButton({sentence=i-1;selected="";checked=false},enabled=i>0){Text("السابق")}
                                        Button({sentence=(i+1)%tasks.size;selected="";checked=false}){Text("التالي")}
                                    }
                                }}
                            }
                            "families"->{
                                item{Panel("عائلات المفردات"){Text("علاقات اشتقاقية ومعنوية، لا تعني تطابق جميع المعاني. اضغط حفظ لإضافة كلمة إلى بطاقاتك.")}}
                                items(families){f->Panel(f.getString("word")){
                                    Text(f.getString("ar"));German(f.getString("example"))
                                    val a=f.getJSONArray("related")
                                    for(i in 0 until a.length()){
                                        val r=a.getJSONArray(i);German(r.getString(0));Text(r.getString(1))
                                        Link("حفظ "+r.getString(0)){saveCard(r.getString(0),r.getString(1));message="تم حفظ البطاقة.";revision++}
                                    }
                                }}
                            }
                            "journal"->{
                                item{Panel("مذكراتي بالألمانية"){
                                    Text("تاريخ: "+journalDate)
                                    Text("مسودة محلية خاصة. لا تكتب معلومات سرية؛ لا توجد مزامنة لهذه اليوميات.")
                                    Row(horizontalArrangement=Arrangement.spacedBy(8.dp)){
                                        OutlinedButton({journalDate=LocalDate.parse(journalDate).minusDays(1).toString();draft=get("i13journal/"+journalDate);journalChecked=false}){Text("اليوم السابق")}
                                        OutlinedButton({journalDate=LocalDate.now().toString();draft=get("i13journal/"+journalDate);journalChecked=false}){Text("اليوم")}
                                    }
                                    OutlinedTextField(value=draft,onValueChange={draft=it.take(4000);journalChecked=false},label={Text("Schreibe auf Deutsch")},modifier=Modifier.fillMaxWidth(),minLines=5)
                                    Button({put("i13journal/"+journalDate,draft.trim());journalChecked=true;revision++;message="تم حفظ اليومية محليًا."},Modifier.fillMaxWidth()){Text("حفظ وفحص الأنماط")}
                                    if(journalChecked){val hints=LearningRules.check(draft);Text(if(draft.isBlank())"لا نص للفحص." else if(hints.isEmpty())"لم يرصد الفحص نمطًا معروفًا؛ قد توجد أخطاء." else hints.joinToString("\n• ","• "))}
                                    Link("حذف اليومية المحددة"){confirmDelete=true}
                                }}
                                item{Panel("سجل اليوميات"){if(dates.isEmpty())Text("لا يوميات محفوظة بعد.");dates.take(60).forEach{date->Link(date){journalDate=date;draft=get("i13journal/"+date);journalChecked=false}}}}
                            }
                            "thinking"->{
                                val p=prompts[prompt.coerceIn(prompts.indices)]
                                item{Panel("Auf Deutsch denken · "+p.getString("level")){
                                    German(p.getString("title"));German(p.getString("task"))
                                    Text("فكر في جوابك دون ترجمة، ثم قارن بالنموذج. استخدم دفتر اليوميات لكتابة جواب كامل.")
                                    Link(if(showArabic)"Beispiel zeigen" else "Beispiel ausblenden"){showArabic=!showArabic}
                                    if(!showArabic)German(p.getString("example"))
                                    Button({prompt=(prompt+1)%prompts.size;showArabic=true},Modifier.fillMaxWidth()){Text("Nächste Aufgabe")}
                                    Link("اكتب في دفتر اليوميات"){go("journal")}
                                }}
                            }
                            "culture"->{items(culture){c->Panel(c.getString("title")){German(c.getString("de"));Text(c.getString("explain"));German(c.getString("example"))}}}
                            "errors"->{
                                item{Panel("مختبر أخطاء شائعة"){Text("أنماط مفيدة للناطقين بالعربية، لا تعميم على جميع المتعلمين. جرّب تصحيح الأمثلة قبل فتح المصحح.")}
                                }
                                items(listOf(
                                    listOf("Ich bist müde.","Ich bin müde.","توافق الفاعل والفعل."),
                                    listOf("Heute ich lerne Deutsch.","Heute lerne ich Deutsch.","الفعل في الموقع الثاني."),
                                    listOf("Ich spreche mit den Mann.","Ich spreche mit dem Mann.","mit يأخذ Dativ."),
                                    listOf("Ich möchte lerne Deutsch.","Ich möchte Deutsch lernen.","الفعل الثاني مصدر في النهاية."),
                                    listOf("Ich bleibe zu Hause, weil ich bin krank.","Ich bleibe zu Hause, weil ich krank bin.","الفعل المصرف آخر التابعة."),
                                    listOf("ich lese ein buch.","Ich lese ein Buch.","بداية الجملة والأسماء بحرف كبير.")
                                )){r->Panel("صحّح الجملة"){German(r[0]);var revealed by rememberSaveable(r[0]){mutableStateOf(false)};Link(if(revealed)"إخفاء الحل" else "كشف الحل"){revealed=!revealed};if(revealed){German(r[1]);Text(r[2])}}}
                                item{Link("افتح المصحح المحلي"){route("intelligent-writing")}}
                            }
                            "search"->{
                                val all=index;val q=searchTerm
                                item{Panel("البحث الشامل"){
                                    OutlinedTextField(value=query,onValueChange={query=it.take(100);searchPage=0},label={Text("كلمة عربية أو ألمانية")},modifier=Modifier.fillMaxWidth(),singleLine=true)
                                    Text(if(searchError)"تعذر تحميل الفهرس." else if(all==null)"جاري إعداد الفهرس المحلي…" else if(q.length<2)"اكتب حرفين على الأقل. الفهرس: "+all.size+" مدخلًا." else "النتائج: "+hits.size)
                                }}
                                items(hits.drop(searchPage*20).take(20)){r->Panel(r.title){Text(r.kind+" · "+r.detail);Link("فتح القسم أو الدرس"){route(r.route)};if(r.kind=="المعجم"||r.kind=="العبارات")Link("حفظ بطاقة"){saveCard(r.title,r.detail.substringBefore(" · "));message="تم حفظ البطاقة.";revision++}}}
                                if(hits.isNotEmpty())item{Row(horizontalArrangement=Arrangement.spacedBy(8.dp)){OutlinedButton({searchPage--},enabled=searchPage>0){Text("السابق")};Button({searchPage++},enabled=(searchPage+1)*20<hits.size){Text("التالي")}}}
                            }
                            "cards"->{
                                val saved=savedCards
                                item{Panel("بطاقاتي الشخصية"){
                                    Text("أضف عبارة أو احفظ النص المترجم من الكاميرا. المراجعة محلية؛ تحقق من دقة الترجمة.")
                                    OutlinedTextField(cardGerman,{cardGerman=it.take(4000)},Modifier.fillMaxWidth(),label={Text("Deutsch")})
                                    OutlinedTextField(cardArabic,{cardArabic=it.take(4000)},Modifier.fillMaxWidth(),label={Text("العربية")})
                                    Button({if(cardGerman.isNotBlank()&&cardArabic.isNotBlank()){saveCard(cardGerman.trim(),cardArabic.trim());cardGerman="";cardArabic="";revision++;message="تم الحفظ."}},Modifier.fillMaxWidth(),enabled=cardGerman.isNotBlank()&&cardArabic.isNotBlank()){Text("حفظ البطاقة")}
                                    Link("افتح مترجم الكاميرا"){route("v7-camera")}
                                    Text("عدد البطاقات: "+saved.size)
                                }}
                                items(saved,key={it.first}){(k,c)->Panel(c.optString("de")){
                                    if(revealCard==k)Text(c.optString("ar"))
                                    Link(if(revealCard==k)"إخفاء المعنى" else "كشف المعنى"){revealCard=if(revealCard==k)"" else k}
                                    Link("إزالة البطاقة"){prefs.edit().remove(k).apply();revision++}
                                }}
                            }
                        }
                        if(message.isNotEmpty())item{Text(message,color=MaterialTheme.colorScheme.primary)}
                    }
                }
            }
        }
        if(confirmDelete)AlertDialog(onDismissRequest={confirmDelete=false},title={Text("حذف يومية "+journalDate+"؟")},text={Text("سيحذف النص المحفوظ لهذا التاريخ من الهاتف.")},confirmButton={TextButton({prefs.edit().remove("i13journal/"+journalDate).apply();draft="";confirmDelete=false;journalChecked=false;revision++}){Text("حذف")}},dismissButton={TextButton({confirmDelete=false}){Text("إلغاء")}})
    }
    private fun saveCard(de:String,ar:String){
        ImmersionCards.save(prefs,de,ar)
    }
}
