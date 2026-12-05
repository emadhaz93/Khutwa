from pathlib import Path
import json,hashlib,sys
root=Path(sys.argv[1]).resolve()
before={p.relative_to(root).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in root.rglob('*') if p.is_file()}
java=root/'Android/app/src/main/java/app/khutwa/deutsch/lernen'
p=java/'GlobalActivity.kt';s=p.read_text()
def replace(a,b):
 global s
 assert s.count(a)==1,(a,s.count(a))
 s=s.replace(a,b,1)
replace('import java.time.LocalDate','import java.time.LocalDate\nimport java.io.File\nimport androidx.compose.runtime.saveable.rememberSaveable')
replace('private var playing by mutableStateOf(false)','private var playing by mutableStateOf(false)\n    private var speed by mutableFloatStateOf(1f)')
replace('val dark=prefs.getString("night","")=="1" || isSystemInDarkTheme()','val dark=prefs.getString("night","").orEmpty().isNotEmpty()')
replace('m.setOnPreparedListener { if(player===it){it.start();playing=true} }','m.setOnPreparedListener { if(player===it){it.playbackParams=it.playbackParams.setSpeed(speed);it.start();playing=true} }')
replace('    override fun onStop()','''    private val installedClips by lazy {
        val folder=File(filesDir,"academy-audio")
        if(!File(folder,".ready").isFile) emptyList()
        else assets.open("data/academy-pack-index.tsv").bufferedReader().useLines { lines ->
            lines.map { it.split('\\t') }.filter { it.size>=3 && it[0].matches(Regex("tv8-[0-9]+[.]mp3")) && File(folder,it[0]).isFile }.toList()
        }
    }
    private fun playPack(name:String){
        stopAudio();audioError=""
        try {
            require(name.matches(Regex("tv8-[0-9]+[.]mp3")))
            val m=MediaPlayer();player=m
            m.setDataSource(File(File(filesDir,"academy-audio"),name).absolutePath)
            m.setOnCompletionListener { stopAudio() }
            m.setOnErrorListener { _,_,_ -> audioError="تعذّر تشغيل التسجيل.";stopAudio();true }
            m.setOnPreparedListener { if(player===it){it.playbackParams=it.playbackParams.setSpeed(speed);it.start();playing=true} }
            m.prepareAsync()
        }catch(e:Exception){stopAudio();audioError="تعذّر تشغيل التسجيل."}
    }
    override fun onStop()''')
# The Kotlin source uses a single escaped tab in its character literal.
s=s.replace("it.split('\\\\t')","it.split('\\t')")
replace('var page by remember { mutableStateOf("home") }','var page by rememberSaveable { mutableStateOf("home") }')
replace('var phrasePage by remember { mutableIntStateOf(0) }','''var phrasePage by rememberSaveable { mutableIntStateOf(0) }
        var search by rememberSaveable { mutableStateOf("") }
        var audioSearch by rememberSaveable { mutableStateOf("") }
        var packPage by rememberSaveable { mutableIntStateOf(0) }
        val filtered=phrases.filter { x -> x.any { it.contains(search.trim(),ignoreCase=true) } }
        val filteredAudio=installedClips.filter { it[1].contains(audioSearch.trim(),ignoreCase=true) }''')
replace('OutlinedButton({page="dialect"},Modifier.fillMaxWidth()){Text("اختلافات إقليمية")}','OutlinedButton({page="dialect"},Modifier.fillMaxWidth()){Text("اختلافات إقليمية")};OutlinedButton({page="pack"},Modifier.fillMaxWidth()){Text("مكتبة الاستماع الموسّعة")}')
replace('items(phrases.drop(phrasePage*8).take(8))','item { OutlinedTextField(value=search,onValueChange={search=it;phrasePage=0},label={Text("ابحث بأي لغة")},modifier=Modifier.fillMaxWidth(),singleLine=true);Text("النتائج: "+filtered.size) }\n                            items(filtered.drop(phrasePage*8).take(8))')
replace('(phrasePage+1)*8<phrases.size','(phrasePage+1)*8<filtered.size')
replace('                        "dialect"->{','''                        "pack"->{
                            item { Panel("مكتبة الاستماع الموسّعة"){
                                Text("التسجيلات البشرية المستوردة: "+installedClips.size+" · CC0")
                                Text("تسجيلات أصلية من الحزمة السابقة، وليست حلقات بودكاست جديدة.")
                                OutlinedTextField(value=audioSearch,onValueChange={audioSearch=it;packPage=0},label={Text("ابحث في النص الألماني")},modifier=Modifier.fillMaxWidth(),singleLine=true)
                                Text("السرعة: "+speed+"×")
                                Row(horizontalArrangement=Arrangement.spacedBy(5.dp)){
                                    listOf(.75f,1f,1.25f).forEach { rate -> FilterChip(selected=speed==rate,onClick={stopAudio();speed=rate},label={Text(rate.toString()+"×")}) }
                                }
                                if(playing) Button({stopAudio()},Modifier.fillMaxWidth()){Text("إيقاف")}
                                if(audioError.isNotEmpty())Text(audioError)
                                if(installedClips.isEmpty())OutlinedButton({route("academy-resources")},Modifier.fillMaxWidth()){Text("استيراد الحزمة الأصلية")}
                            }}
                            items(filteredAudio.drop(packPage*12).take(12),key={it[0]}){ x -> Panel(x[1]){Button({playPack(x[0])},Modifier.fillMaxWidth()){Text("استمع")}} }
                            item { Row(horizontalArrangement=Arrangement.spacedBy(8.dp)){OutlinedButton({packPage=(packPage-1).coerceAtLeast(0)},enabled=packPage>0){Text("السابق")};Button({packPage++},enabled=(packPage+1)*12<filteredAudio.size){Text("التالي")}} }
                        }
                        "dialect"->{''')
p.write_text(s)
p=root/'Android/app/build.gradle';s=p.read_text();replace('versionCode 18','versionCode 19');replace('versionName "9.0"','versionName "10.0"');p.write_text(s)
p=java/'Academy.java';s=p.read_text();replace('actions/workflows/build-v90.yml','actions/workflows/build-v100.yml');p.write_text(s)
p=root/'Shared/data/global/phrases.json';old=json.loads(p.read_text())
extra=[
["Wo kann ich mich anmelden?","أين يمكنني التسجيل؟","Where can I register?","Où puis-je m'inscrire ?","Nerede kayıt olabilirim?","Де я можу зареєструватися?"],
["Ich brauche eine Bestätigung.","أحتاج إلى تأكيد.","I need confirmation.","J'ai besoin d'une confirmation.","Bir onaya ihtiyacım var.","Мені потрібне підтвердження."],
["Wie lange dauert die Fahrt?","كم تستغرق الرحلة؟","How long does the journey take?","Combien de temps dure le trajet ?","Yolculuk ne kadar sürüyor?","Скільки триває поїздка?"],
["Ich möchte mich bewerben.","أود التقدم بطلب.","I'd like to apply.","Je voudrais poser ma candidature.","Başvurmak istiyorum.","Я хочу подати заявку."],
["Ist der Platz noch frei?","هل المكان لا يزال شاغرًا؟","Is the seat still free?","La place est-elle encore libre ?","Bu yer hâlâ boş mu?","Це місце ще вільне?"],
["Bitte schicken Sie mir die Unterlagen.","يرجى إرسال الوثائق إلي.","Please send me the documents.","Veuillez m'envoyer les documents.","Lütfen belgeleri bana gönderin.","Будь ласка, надішліть мені документи."],
["Wir haben uns auf einen Termin geeinigt.","اتفقنا على موعد.","We agreed on a date.","Nous avons convenu d'un rendez-vous.","Bir randevu tarihi üzerinde anlaştık.","Ми домовилися про дату зустрічі."],
["Ich kann das genauer erläutern.","يمكنني شرح ذلك بمزيد من الدقة.","I can explain that in more detail.","Je peux expliquer cela plus en détail.","Bunu daha ayrıntılı açıklayabilirim.","Я можу пояснити це докладніше."],
["Welche Alternativen kommen infrage?","ما البدائل الممكنة؟","What alternatives are possible?","Quelles solutions de rechange sont envisageables ?","Hangi alternatifler değerlendirilebilir?","Які альтернативи можна розглянути?"],
["Die Ergebnisse sind vorläufig.","النتائج أولية.","The results are preliminary.","Les résultats sont provisoires.","Sonuçlar geçicidir.","Результати попередні."],
["Diese Frage bleibt offen.","يبقى هذا السؤال مفتوحًا.","This question remains open.","Cette question reste ouverte.","Bu soru açık kalıyor.","Це питання залишається відкритим."],
["Das Argument setzt voraus, dass die Daten stimmen.","تفترض الحجة صحة البيانات.","The argument assumes that the data are correct.","L'argument suppose que les données sont exactes.","Argüman, verilerin doğru olduğunu varsayıyor.","Аргумент передбачає, що дані правильні."]
]
assert len(old)==24 and len({r[0] for r in old+extra})==36 and all(len(r)==6 for r in extra)
p.write_text(json.dumps(old+extra,ensure_ascii=False,indent=2),encoding='utf-8')
p=root/'README.md';p.write_text('# خطوة 10.0 — النسخة التجريبية العالمية\nتصحيح بناء Compose، 36 عبارة بخمس لغات، بحث في العبارات ومكتبة التسجيلات المستوردة، ثلاث سرعات استماع، وحفظ حالة الشاشة. تشمل جميع إضافات 9.0 وموارد 8.4. لا خوادم جديدة أو ادعاء اكتمال خدمات المجتمع والمكالمات السحابية. ليست نسخة متجر معتمدة.\n\n'+p.read_text(),encoding='utf-8')
allowed={'Android/app/src/main/java/app/khutwa/deutsch/lernen/GlobalActivity.kt','Android/app/src/main/java/app/khutwa/deutsch/lernen/Academy.java','Android/app/build.gradle','Shared/data/global/phrases.json','README.md'}
for path,h in before.items():
 p=root/path;assert p.is_file(),path
 if path not in allowed:assert hashlib.sha256(p.read_bytes()).hexdigest()==h,path
print('PASS: 9.0 resources retained; 36 multilingual phrases and searchable imported human audio.')
