part of 'main.dart';

/// Independent original written practice, not official or calibrated exams.
class AcademyModuleItem{
  const AcademyModuleItem(this.passage,this.prompt,this.options,this.model,this.why,this.aliases);
  final String passage,prompt,model,why;
  final List<String> options,aliases;
  bool get written=>options.isEmpty;
  bool accepts(String value)=>Exercise({'kind':written?'write':'choose','q':prompt,'answer':model,'why':why,'opts':options,'aliases':aliases}).accepts(value);
}
class AcademyModule{
  const AcademyModule(this.id,this.title,this.band,this.description,this.exam,this.items);
  final String id,title,band,description;
  final bool exam;
  final List<AcademyModuleItem> items;
}
const academyModules=[
  AcademyModule("exam-A1","المواعيد والحياة اليومية","A1","رسائل وإعلانات قصيرة وعبارات أساسية",true,[
    AcademyModuleItem("Der Deutschkurs beginnt am Montag um 9 Uhr. Bitte bringen Sie ein Heft mit.","متى تبدأ الدورة؟",["الاثنين التاسعة","الثلاثاء التاسعة","الاثنين العاشرة"],"الاثنين التاسعة","am Montag يوم الاثنين وum 9 Uhr الساعة التاسعة.",[]),
    AcademyModuleItem("Die Bibliothek ist heute geschlossen. Morgen öffnen wir um zehn Uhr.","متى تفتح المكتبة؟",["اليوم","غدًا الساعة العاشرة","غدًا الساعة التاسعة"],"غدًا الساعة العاشرة","morgen غدًا وöffnen تفتح.",[]),
    AcademyModuleItem("Hallo Lina, ich komme um 18 Uhr. Bis später! Ali","متى يصل علي؟",["السادسة مساءً","الثامنة صباحًا","الثامنة مساءً"],"السادسة مساءً","18 Uhr تعني السادسة مساءً.",[]),
    AcademyModuleItem("","اكتب: أسكن في برلين.",[],"Ich wohne in Berlin.","wohnen in مع المدينة.",[]),
    AcademyModuleItem("","أكمل: Ich ___ eine Frage. (لدي)",[],"habe","مع ich نقول habe.",[]),
    AcademyModuleItem("","اختر طلبًا مهذبًا للماء.",["Ein Wasser, bitte.","Ich bin Wasser.","Wo ist Wasser?"],"Ein Wasser, bitte.","bitte تلطف الطلب.",[]),
  ]),
  AcademyModule("exam-A2","السكن والسفر والمواعيد","A2","فهم تعليمات يومية وكتابة عبارات مترابطة",true,[
    AcademyModuleItem("Die Heizung funktioniert nicht. Der Hausmeister kommt am Donnerstag zwischen 14 und 16 Uhr.","متى يأتي مسؤول المبنى؟",["الخميس بين الثانية والرابعة","الأربعاء الساعة الرابعة","الخميس صباحًا"],"الخميس بين الثانية والرابعة","zwischen تعني بين وقتين.",[]),
    AcademyModuleItem("Wegen Bauarbeiten fährt der Bus 12 heute nicht. Bitte nehmen Sie die Linie 7.","ما البديل؟",["الحافلة 12","الخط 7","القطار 7"],"الخط 7","nehmen Sie die Linie 7 توجيه باستخدام الخط 7.",[]),
    AcademyModuleItem("Liebe Sara, ich habe morgen einen Arzttermin. Können wir uns stattdessen am Freitag treffen?","ماذا تقترح المرسلة؟",["اللقاء غدًا","اللقاء الجمعة بدلًا من الغد","إلغاء اللقاء نهائيًا"],"اللقاء الجمعة بدلًا من الغد","stattdessen تعني بدلًا من ذلك.",[]),
    AcademyModuleItem("","أكمل: Ich bleibe zu Hause, weil ich krank ___.",[],"bin","الفعل في نهاية الجملة التابعة مع weil.",[]),
    AcademyModuleItem("","اكتب: ذهبتُ إلى المنزل. (Perfekt)",[],"Ich bin nach Hause gegangen.","gehen يأخذ sein في Perfekt.",[]),
    AcademyModuleItem("","أكمل: Wir fahren mit ___ Zug.",["der","dem","den"],"dem","mit يطلب الداتيف، der Zug يصبح dem Zug.",[]),
  ]),
  AcademyModule("exam-B1","العمل والمواقف الاجتماعية","B1","فهم مقاصد الرسائل وربط الأسباب والنتائج",true,[
    AcademyModuleItem("Die Firma bietet den Kurs kostenlos an. Wer teilnehmen möchte, muss sich bis Freitag anmelden. Die Plätze sind begrenzt.","ما الشرط للمشاركة؟",["الدفع قبل الجمعة","التسجيل حتى الجمعة","العمل يوم الجمعة"],"التسجيل حتى الجمعة","bis Freitag يحدد آخر موعد للتسجيل.",[]),
    AcademyModuleItem("Ich finde den neuen Arbeitsplan sinnvoll. Allerdings sollten die Pausen länger sein, damit wir uns besser erholen können.","ما موقف الكاتب؟",["يرفض الخطة بالكامل","يؤيدها مع اقتراح تعديل","لا يريد أي استراحة"],"يؤيدها مع اقتراح تعديل","allerdings يقدم تحفظًا بعد الموافقة.",[]),
    AcademyModuleItem("Die Wohnung ist zwar günstig, liegt aber weit vom Arbeitsplatz entfernt. Deshalb überlegt Amir noch, ob er den Vertrag unterschreibt.","لماذا يتردد أمير؟",["السكن غالٍ","بُعد السكن عن العمل","العقد موقّع مسبقًا"],"بُعد السكن عن العمل","zwar ... aber توازن ميزة السعر مع العيب.",[]),
    AcademyModuleItem("","أكمل: Obwohl es regnet, ___ wir spazieren. (gehen)",[],"gehen","بعد الجملة التابعة يأتي الفعل المصرف قبل الفاعل.",[]),
    AcademyModuleItem("","اكتب طلبًا رسميًا مهذبًا: هل يمكنكم مساعدتي؟ (könnten)",[],"Könnten Sie mir helfen?","Könnten Sie صيغة مهذبة.",["Könnten Sie mir bitte helfen?"]),
    AcademyModuleItem("","أكمل: Ich lerne, ___ die Prüfung zu bestehen.",["weil","um","ob"],"um","um ... zu تبين الغرض.",[]),
  ]),
  AcademyModule("exam-B2","الحجج والعمل والدراسة","B2","الاستنتاج من نصوص قصيرة والدقة في الصياغة",true,[
    AcademyModuleItem("Flexible Arbeitszeiten können die Vereinbarkeit von Beruf und Familie verbessern. Damit dieses Modell funktioniert, müssen jedoch Erreichbarkeit und Zuständigkeiten geklärt sein.","ما موقف النص؟",["المرونة مفيدة بشرط تنظيم المسؤوليات","المرونة تلغي المسؤولية","المرونة لا تفيد أحدًا"],"المرونة مفيدة بشرط تنظيم المسؤوليات","jedoch وmüssen يوضحان الشرط التنظيمي.",[]),
    AcademyModuleItem("Die Stadt plant mehr Radwege. Kritiker befürchten zusätzliche Staus während der Bauphase; langfristig könnten jedoch weniger Autofahrten nötig sein.","ما الفرق الذي يطرحه النص؟",["لا توجد آثار مؤقتة","مخاوف قصيرة المدى مقابل فوائد محتملة طويلة المدى","الازدحام سيختفي حتمًا"],"مخاوف قصيرة المدى مقابل فوائد محتملة طويلة المدى","während der Bauphase مقابل langfristig.",[]),
    AcademyModuleItem("Der Antrag kann erst bearbeitet werden, wenn sämtliche Unterlagen vorliegen. Fehlende Nachweise führen nicht automatisch zur Ablehnung.","ماذا يحدث عند نقص الأوراق؟",["رفض تلقائي","لا يبدأ الفحص قبل اكتمالها، وليس الرفض تلقائيًا","موافقة فورية"],"لا يبدأ الفحص قبل اكتمالها، وليس الرفض تلقائيًا","erst wenn يحدد شرط البدء، وnicht automatisch ينفي التلقائية.",[]),
    AcademyModuleItem("","حوّل إلى المجهول: Man prüft den Vertrag.",[],"Der Vertrag wird geprüft.","werden مع اسم المفعول.",[]),
    AcademyModuleItem("","أكمل: Wenn ich mehr Zeit ___, würde ich häufiger lesen.",[],"hätte","Konjunktiv II لشرط افتراضي.",[]),
    AcademyModuleItem("","اختر رابط استدراك: Der Weg ist lang. ___ lohnt er sich.",["Trotzdem","Deshalb","Sobald"],"Trotzdem","trotzdem تعني مع ذلك.",[]),
  ]),
  AcademyModule("exam-C1","النصوص التحليلية","C1","تمييز التحفظ العلمي والحجة ونقل الكلام",true,[
    AcademyModuleItem("Die Untersuchung weist auf einen möglichen Zusammenhang zwischen Schlafdauer und Konzentration hin. Aufgrund der kleinen Stichprobe lassen sich die Ergebnisse jedoch nicht ohne Weiteres verallgemeinern.","ما حدود الاستنتاج؟",["العلاقة مثبتة للجميع","هناك مؤشر يحتاج تحققًا قبل التعميم","لا توجد أي نتيجة"],"هناك مؤشر يحتاج تحققًا قبل التعميم","möglich وkleine Stichprobe يحدان من قوة التعميم.",[]),
    AcademyModuleItem("Der Bericht betont, dass Digitalisierung allein keine Effizienzsteigerung garantiert. Entscheidend sei vielmehr, bestehende Abläufe zu überprüfen, bevor neue Systeme eingeführt werden.","ما الفكرة المحورية؟",["شراء التقنية يكفي","مراجعة الإجراءات قبل اعتماد الأنظمة","إلغاء الرقمنة"],"مراجعة الإجراءات قبل اعتماد الأنظمة","vielmehr يصحح التركيز نحو مراجعة الإجراءات.",[]),
    AcademyModuleItem("Die Autorin räumt ein, dass die Maßnahme zunächst Kosten verursacht. Sie hält diese jedoch angesichts der langfristigen Einsparungen für vertretbar.","ما طبيعة الحجة؟",["تنكر التكاليف","تعترف بالتكاليف وتوازنها بفوائد مستقبلية","لا تقدم تبريرًا"],"تعترف بالتكاليف وتوازنها بفوائد مستقبلية","räumt ein إقرار باعتراض، وangesichts يبين أساس الحكم.",[]),
    AcademyModuleItem("","أكمل صيغة نقل الكلام Konjunktiv I: Er sagt, er ___ den Bericht gelesen.",[],"habe","habe صيغة Konjunktiv I من haben.",[]),
    AcademyModuleItem("","أكمل: Es lässt sich nicht ___. (استبعاد)",[],"ausschließen","التعبير يدل على احتمال لم يُستبعد.",[]),
    AcademyModuleItem("","اختر رابط التباين: Die erste Studie war klein. Die zweite ___ umfasste 500 Personen.",["folglich","hingegen","deswegen"],"hingegen","hingegen تعبر عن التباين.",[]),
  ]),
  AcademyModule("exam-C2","الدلالة والتعبير الدقيق","C2","تحليل المعنى الضمني وحدود الاستدلال",true,[
    AcademyModuleItem("Die Reform ist insofern gelungen, als sie den Verwaltungsaufwand reduziert hat. Ob sie zugleich die Qualität der Entscheidungen verbessert, bleibt offen.","ما نطاق الحكم الإيجابي؟",["كل جوانب الإصلاح ناجحة","النجاح مثبت في تقليل العبء فقط، والجودة غير محسومة","الإصلاح فاشل"],"النجاح مثبت في تقليل العبء فقط، والجودة غير محسومة","insofern ... als يقيّد الحكم، bleibt offen يترك السؤال مفتوحًا.",[]),
    AcademyModuleItem("Dass sich ein Verfahren in der Praxis bewährt hat, bedeutet nicht zwangsläufig, dass es unter veränderten Bedingungen ebenso zuverlässig funktioniert.","ما الذي ينفيه النص؟",["نجاح الإجراء سابقًا","ضرورة انتقال نجاحه إلى ظروف مختلفة","إمكانية نجاحه مستقبلًا"],"ضرورة انتقال نجاحه إلى ظروف مختلفة","nicht zwangsläufig تنفي اللزوم لا الإمكان.",[]),
    AcademyModuleItem("Der Ausschuss nahm den Vorschlag zur Kenntnis, ohne sich dessen Empfehlungen ausdrücklich zu eigen zu machen.","ما الذي فعله المجلس؟",["وافق على كل التوصيات","اطّلع على المقترح دون تبنيه صراحة","لم يطلع على المقترح"],"اطّلع على المقترح دون تبنيه صراحة","zur Kenntnis nehmen لا يعني zu eigen machen.",[]),
    AcademyModuleItem("","أكمل: Nicht alle Befragten stimmen zu. Das heißt nicht, dass ___ zustimmt. (لا أحد)",[],"niemand","نفي العموم يختلف عن نفي كل فرد.",[]),
    AcademyModuleItem("","أكمل التعبير بمعنى قبول عاقبة غير مرغوبة: etwas in ___ nehmen.",[],"Kauf","etwas in Kauf nehmen تعبير اصطلاحي.",[]),
    AcademyModuleItem("","اختر التعبير الذي يدل على تقييد الحكم.",["ausnahmslos","insofern ... als","unter allen Umständen"],"insofern ... als","يقيد الحكم بناحية محددة.",[]),
  ]),
  AcademyModule("career-job","التقديم لوظيفة","A2–B1","مقابلة عمل ورسالة تقديم",false,[
    AcademyModuleItem("Guten Tag. Warum interessieren Sie sich für diese Stelle?","قل: لدي خبرة في خدمة العملاء.",[],"Ich habe Erfahrung im Kundenservice.","Erfahrung im Kundenservice تعبير عملي.",["Ich habe Erfahrung im Kundenservice."]),
    AcademyModuleItem("Wann könnten Sie anfangen?","قل: أستطيع البدء يوم الاثنين.",[],"Ich kann am Montag anfangen.","anfangen في نهاية الجملة بعد kann.",["Am Montag kann ich anfangen."]),
    AcademyModuleItem("Bitte schicken Sie uns Ihren Lebenslauf.","ما المطلوب؟",["السيرة الذاتية","جواز السفر","عقد العمل"],"السيرة الذاتية","Lebenslauf تعني السيرة الذاتية.",[]),
    AcademyModuleItem("","اسأل بأدب عن ساعات العمل.",[],"Wie sind die Arbeitszeiten?","Arbeitszeiten ساعات العمل.",["Wie sind die Arbeitszeiten bei Ihnen?"]),
  ]),
  AcademyModule("career-office","المكتب والاجتماعات","B1–B2","تنسيق المهام والاجتماعات",false,[
    AcademyModuleItem("Könnten Sie mir die Unterlagen bis morgen schicken?","قل: نعم، سأرسلها غدًا.",[],"Ja, ich schicke sie morgen.","sie تعود على Unterlagen.",["Ja, ich werde sie morgen schicken."]),
    AcademyModuleItem("Die Besprechung wurde auf Mittwoch verschoben.","ما الذي تغير؟",["موعد الاجتماع إلى الأربعاء","مكان الاجتماع","إلغاء الاجتماع"],"موعد الاجتماع إلى الأربعاء","verschoben تعني تأجيل أو نقل الموعد.",[]),
    AcademyModuleItem("","اطلب توضيح نقطة بأدب. (diesen Punkt erläutern)",[],"Könnten Sie diesen Punkt erläutern?","Könnten Sie صيغة مهذبة.",["Könnten Sie bitte diesen Punkt erläutern?"]),
    AcademyModuleItem("","أكمل: Ich bin mit diesem Vorschlag einverstanden. ما المعنى؟",["أوافق على الاقتراح","أرفض الاقتراح","لم أفهم الاقتراح"],"أوافق على الاقتراح","einverstanden sein mit تعني الموافقة على.",[]),
  ]),
  AcademyModule("career-nursing","لغة التمريض","B1–B2","تواصل لغوي مع المرضى دون تعليمات طبية",false,[
    AcademyModuleItem("Guten Morgen, ich fühle mich heute nicht gut.","اسأل المريض: أين يؤلمك؟",[],"Wo tut es Ihnen weh?","Ihnen صيغة رسمية للداتيف.",["Wo haben Sie Schmerzen?"]),
    AcademyModuleItem("Seit gestern habe ich Schmerzen.","ما الذي يفهم من الرد؟",["الألم منذ أمس","الألم غدًا","لا يوجد ألم"],"الألم منذ أمس","seit gestern تشير إلى بداية مستمرة.",[]),
    AcademyModuleItem("","قل: سأخبر الطبيبة.",[],"Ich informiere die Ärztin.","informieren تعني إبلاغ.",["Ich werde die Ärztin informieren.","Ich sage der Ärztin Bescheid."]),
    AcademyModuleItem("Könnten Sie das bitte wiederholen?","ما الذي يطلبه المريض؟",["إعادة الكلام","مغادرة الغرفة","تغيير الموعد"],"إعادة الكلام","wiederholen تعني التكرار.",[]),
  ]),
  AcademyModule("career-engineering","الهندسة والتقنية","B1–B2","وصف المشكلات والتنسيق المهني",false,[
    AcademyModuleItem("Die Anlage funktioniert nicht wie vorgesehen.","ما معنى العبارة؟",["تعمل كما هو مخطط","لا تعمل كما هو مقرر","اكتمل التركيب"],"لا تعمل كما هو مقرر","wie vorgesehen تعني كما هو مقرر.",[]),
    AcademyModuleItem("","قل: يجب أن نفحص الوثائق أولًا.",[],"Wir müssen zuerst die Unterlagen prüfen.","müssen يتبعه المصدر في النهاية.",["Zuerst müssen wir die Unterlagen prüfen."]),
    AcademyModuleItem("Die Ursache des Fehlers ist noch unklar.","ما الذي لا يزال مجهولًا؟",["سبب الخلل","اسم المشروع","موعد الاجتماع"],"سبب الخلل","Ursache تعني السبب.",[]),
    AcademyModuleItem("","اطلب مخططًا حديثًا بأدب. (den aktuellen Plan)",[],"Könnten Sie mir den aktuellen Plan schicken?","mir الداتيف وden Plan المفعول به.",["Könnten Sie mir bitte den aktuellen Plan schicken?"]),
  ]),
  AcademyModule("career-service","خدمة العملاء","A2–B1","حل مواقف الخدمة والطلبات",false,[
    AcademyModuleItem("Ich habe die falsche Bestellung erhalten.","ما المشكلة؟",["استلم طلبًا خاطئًا","لم يدفع","يطلب وجبة جديدة"],"استلم طلبًا خاطئًا","falsch هنا تعني غير الصحيح.",[]),
    AcademyModuleItem("","اعتذر: أعتذر عن الإزعاج.",[],"Ich entschuldige mich für die Unannehmlichkeiten.","sich entschuldigen für اعتذار عن.",["Entschuldigen Sie bitte die Unannehmlichkeiten."]),
    AcademyModuleItem("","قل: هل يمكنكم إعطائي رقم الطلب؟",[],"Könnten Sie mir die Bestellnummer geben?","Bestellnummer رقم الطلب.",["Können Sie mir die Bestellnummer geben?"]),
    AcademyModuleItem("Wir melden uns so bald wie möglich bei Ihnen.","ما المقصود؟",["سنتواصل معكم بأقرب وقت ممكن","لن نتواصل","تم الشحن"],"سنتواصل معكم بأقرب وقت ممكن","sich bei jemandem melden تعني التواصل مع شخص.",[]),
  ]),
  AcademyModule("career-study","الدراسة والجامعة","B2–C1","المراسلات الأكاديمية والمناقشات",false,[
    AcademyModuleItem("Die Abgabefrist endet am kommenden Freitag.","ما معنى Abgabefrist؟",["مهلة التسليم","موعد بداية المحاضرة","علامة الامتحان"],"مهلة التسليم","Frist موعد نهائي أو مهلة.",[]),
    AcademyModuleItem("","اطلب تمديد المهلة بأدب. (die Frist verlängern)",[],"Könnten Sie die Frist verlängern?","verlängern تعني تمديد.",["Könnten Sie bitte die Frist verlängern?"]),
    AcademyModuleItem("Die Ergebnisse müssen unter Berücksichtigung der Stichprobengröße interpretiert werden.","ما المقصود؟",["تفسير النتائج مع مراعاة حجم العينة","تجاهل العينة","تأكيد النتائج بلا تحفظ"],"تفسير النتائج مع مراعاة حجم العينة","unter Berücksichtigung تعني مع مراعاة.",[]),
    AcademyModuleItem("","أكمل: Diese Annahme bedarf weiterer ___. (البحث)",[],"Forschung","bedürfen يتطلب المضاف إليه: weiterer Forschung.",[]),
  ]),
];
List<AcademyModule> academyModulesFor(bool exam)=>[...academyModules,...linaNewCareerModules].where((m)=>m.exam==exam).toList();
String academyModuleKey(AcademyModule m)=>'studio.academy.module.v1.${m.id}';
List<bool>? academyModuleMarks(Learning l,AcademyModule m){
  try{
    final raw=jsonDecode(l.prefs.getString(academyModuleKey(m))??'null');
    if(raw is! List||raw.length!=m.items.length||raw.any((v)=>v is! bool))return null;
    return raw.cast<bool>();
  }catch(_){return null;}
}
Future<void> saveAcademyModule(Learning l,AcademyModule m,List<bool> marks)async{
  if(marks.length!=m.items.length)throw StateError('Incomplete module');
  if(!await l.prefs.setString(academyModuleKey(m),jsonEncode(marks)))throw StateError('Save failed');
}
class AcademyModuleHub extends StatefulWidget{
  const AcademyModuleHub({super.key,required this.l,required this.exam});
  final Learning l;
  final bool exam;
  @override State<AcademyModuleHub> createState()=>_AcademyModuleHubState();
}
class _AcademyModuleHubState extends State<AcademyModuleHub>{
  Future<void> open(AcademyModule m)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyModulePage(l:widget.l,module:m)));
    if(mounted)setState((){});
  }
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),child:Builder(builder:(context)=>Scaffold(
    appBar:AppBar(title:Text(widget.exam?'مركز الامتحانات':'اللغة المهنية')),
    body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
      LinaCoach(title:widget.exam?'اختبر فهمك وكتابتك':'تواصل في بيئة العمل',
        message:widget.exam?'نماذج تدريبية أصلية قصيرة. النتيجة والتصحيح بعد الانتهاء، وليست امتحانات Goethe أو telc الرسمية ولا شهادة مستوى.':'مواقف لغوية للتواصل في العمل والدراسة. لا تقدم اعتمادًا مهنيًا أو تعليمات طبية أو هندسية.',mood:'welcome'),
      const SizedBox(height:12),
      if(widget.exam)...[
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          heading('Lina Exam Room'),
          caption('محاكاة مصغّرة بأربع مهارات · مؤقت · تسليم وتصحيح منفصل'),
          const SizedBox(height:8),
          PrismAction(label:'ادخل قاعة الامتحان',icon:Icons.timer_outlined,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>LinaExamHub(l:widget.l)))),
        ])),
        const SizedBox(height:10),
      ],
      if(widget.exam)OutlinedButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyCheckPage(l:widget.l))),icon:const Icon(Icons.assignment_outlined),label:const Text('اختبار الأساسيات A1')),
      for(final m in academyModulesFor(widget.exam))Padding(padding:const EdgeInsets.only(bottom:10),child:GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        Row(children:[Expanded(child:heading(m.title)),badge(m.band)]),
        const SizedBox(height:4),Text(m.description),caption('${m.items.length} تدريبات'),
        if(academyModuleMarks(widget.l,m) case final marks?)Text('آخر نتيجة: ${marks.where((v)=>v).length} / ${m.items.length}'),
        const SizedBox(height:8),PrismAction(label:widget.exam?'ابدأ الاختبار التدريبي':'ابدأ التدريب المهني',onTap:()=>open(m),icon:Icons.play_arrow_rounded),
      ]))),
    ])),
  )));
}
class AcademyModulePage extends StatefulWidget{
  const AcademyModulePage({super.key,required this.l,required this.module});
  final Learning l;
  final AcademyModule module;
  @override State<AcademyModulePage> createState()=>_AcademyModulePageState();
}
class _AcademyModulePageState extends State<AcademyModulePage>{
  final input=TextEditingController();
  final marks=<bool>[];
  final submitted=<String>[];
  final elapsed=Stopwatch();
  Timer? clock;
  int at=0;
  @override void initState(){
    super.initState();
    if(m.exam){elapsed.start();clock=Timer.periodic(const Duration(seconds:1),(_){if(mounted&&!finished)setState((){});});}
  }
  String get elapsedLabel{
    final seconds=elapsed.elapsed.inSeconds;
    return '${(seconds~/60).toString().padLeft(2,'0')}:${(seconds%60).toString().padLeft(2,'0')}';
  }
  String selected='',error='';
  bool checked=false,busy=false,finished=false;
  AcademyModule get m=>widget.module;
  AcademyModuleItem get item=>m.items[at];
  String get response=>item.written?input.text:selected;
  @override void dispose(){clock?.cancel();elapsed.stop();input.dispose();super.dispose();}
  Future<void> next()async{
    if(busy||finished||response.trim().isEmpty)return;
    FocusScope.of(context).unfocus();
    final correct=item.accepts(response);
    if(!m.exam&&!checked){setState(()=>checked=true);return;}
    if(at+1<m.items.length){
      setState((){submitted.add(response.trim());marks.add(correct);at++;selected='';input.clear();checked=false;error='';});
      return;
    }
    setState((){busy=true;error='';});
    try{await saveAcademyModule(widget.l,m,[...marks,correct]);}
    catch(_){if(mounted)setState((){busy=false;error='تعذّر حفظ النتيجة. حاول مرة أخرى.';});return;}
    if(mounted)setState((){submitted.add(response.trim());marks.add(correct);busy=false;finished=true;elapsed.stop();});
  }
  void restart()=>setState((){at=0;marks.clear();submitted.clear();input.clear();selected='';error='';checked=false;finished=false;elapsed.reset();if(m.exam)elapsed.start();});
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),child:Builder(builder:(context)=>Scaffold(
    appBar:AppBar(title:Text(m.title)),
    body:GlassBackdrop(child:ListView(key:ValueKey('$at-$finished'),padding:const EdgeInsets.all(16),children:[
      if(finished)...[
        LinaCoach(title:'أكملت التدريب',message:'هذه نتيجة محاولتك. راجع تفسير الإجابات، ثم أعد التدريب عند الحاجة.',mood:'cheer'),
        const SizedBox(height:12),
        GlassPanel(child:Column(children:[heading('${marks.where((v)=>v).length} / ${m.items.length}'),progress(marks.where((v)=>v).length/m.items.length),caption('نتيجة هذا النموذج القصير فقط.')])),
        if(m.exam)caption('مدة المحاولة: $elapsedLabel · مؤقت تدريبي دون حد زمني رسمي.'),
        for(final entry in m.items.indexed)Padding(padding:const EdgeInsets.only(top:8),child:GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Row(children:[Icon(marks[entry.$1]?Icons.check_circle_outline:Icons.info_outline),const SizedBox(width:8),Expanded(child:Text(marks[entry.$1]?'إجابة صحيحة':'تحتاج مراجعة'))]),
          if(entry.$2.passage.isNotEmpty)german(entry.$2.passage,size:16),Text(entry.$2.prompt),
          caption('إجابتك'),SelectableText(submitted[entry.$1]),caption('النموذج الصحيح'),Text(entry.$2.model),Text(entry.$2.why),
          if(!m.exam&&entry.$2.written)TextButton.icon(onPressed:()=>speak(context,entry.$2.model),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع للجملة')),
        ]))),
        const SizedBox(height:10),PrismAction(label:'أعد التدريب',onTap:restart,icon:Icons.refresh),
      ]else...[
        Row(children:[Expanded(child:progress(at/m.items.length)),const SizedBox(width:8),PrismRatio(done:at+1,total:m.items.length)]),
        if(m.exam)caption('الوقت المنقضي: $elapsedLabel'),
        const SizedBox(height:10),
        if(item.passage.isNotEmpty)GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          caption(m.exam?'اقرأ النص':'الموقف'),const SizedBox(height:8),german(item.passage,size:19),
          if(!m.exam)TextButton.icon(onPressed:()=>speak(context,item.passage),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع بصوت الجهاز')),
        ])),
        const SizedBox(height:10),
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          heading(item.prompt),const SizedBox(height:12),
          if(item.written)TextField(controller:input,enabled:!checked&&!busy,textDirection:TextDirection.ltr,autocorrect:false,enableSuggestions:false,onChanged:(_)=>setState((){}),decoration:const InputDecoration(labelText:'اكتب بالألمانية',border:OutlineInputBorder()))
          else for(final option in item.options)Padding(padding:const EdgeInsets.only(bottom:7),child:OutlinedButton(
            onPressed:checked||busy?null:()=>setState(()=>selected=option),
            style:OutlinedButton.styleFrom(backgroundColor:selected==option?const Color(0xff7250b3):null,foregroundColor:selected==option?Colors.white:null,disabledForegroundColor:selected==option?Colors.white:null),
            child:Text(option))),
          if(checked)...[const Divider(),heading(item.accepts(response)?'إجابة صحيحة':'راجع النموذج'),Text(item.model),Text(item.why),
            if(item.written)TextButton.icon(onPressed:()=>speak(context,item.model),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع إلى النموذج'))],
          if(error.isNotEmpty)Text(error),
        ])),
        const SizedBox(height:8),caption(m.exam?'لا تظهر الإجابات حتى انتهاء النموذج.':'أجب أولًا ثم قارن بالنموذج. قد تكون هناك صياغات صحيحة أخرى لم يتعرف عليها التدريب.'),
      ],
    ])),
    bottomNavigationBar:finished?null:SafeArea(child:Padding(padding:const EdgeInsets.all(12),child:PrismAction(
      label:!m.exam&&!checked?'تحقق من الإجابة':at+1==m.items.length?'عرض النتيجة':'التالي',onTap:busy||response.trim().isEmpty?null:next,icon:Icons.arrow_forward_rounded))),
  )));
}
