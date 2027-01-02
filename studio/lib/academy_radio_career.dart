part of 'main.dart';

// New vocational practice is separate from the original six tracks.
const linaNewCareerModules=[
  AcademyModule('career-logistics','النقل والمستودعات','A2–B1','لغة استلام الطرود وتسليمها',false,[
    AcademyModuleItem('Die Lieferung kommt am Dienstag.','متى تصل الشحنة؟',['الاثنين','الثلاثاء','الخميس'],'الثلاثاء','Lieferung = شحنة؛ Dienstag = الثلاثاء.',[]),
    AcademyModuleItem('Bitte prüfen Sie den Lieferschein.','ما المطلوب؟',['فحص وثيقة التسليم','تغيير العنوان','إلغاء الطلب'],'فحص وثيقة التسليم','Lieferschein = وثيقة التسليم.',[]),
    AcademyModuleItem('','اكتب: أين المستودع؟',[],'Wo ist das Lager?','das Lager = المستودع.',[]),
  ]),
  AcademyModule('career-kitchen','المطاعم والمطبخ','A2–B1','استقبال الطلبات والتواصل مع الزملاء',false,[
    AcademyModuleItem('Der Gast möchte die Suppe ohne Sahne.','ما الذي لا يريده الضيف؟',['الملح','الكريمة','الخبز'],'الكريمة','ohne Sahne = دون كريمة.',[]),
    AcademyModuleItem('Die Bestellung ist fertig.','ما معنى الجملة؟',['الطلب جاهز','الطلب ملغى','المطعم مغلق'],'الطلب جاهز','fertig = جاهز.',[]),
    AcademyModuleItem('','اكتب: هل يمكنني أخذ طلبكم؟',[],'Darf ich Ihre Bestellung aufnehmen?','Bestellung aufnehmen = أخذ الطلب.',['Kann ich Ihre Bestellung aufnehmen?']),
  ]),
  AcademyModule('career-craft','الحرف والصيانة','A2–B1','وصف الأدوات ومواعيد الصيانة لغويًا',false,[
    AcademyModuleItem('Das Werkzeug liegt im Schrank.','أين الأداة؟',['في الخزانة','في السيارة','على الأرض'],'في الخزانة','Schrank = خزانة.',[]),
    AcademyModuleItem('Der Termin muss verschoben werden.','ما الذي يحدث للموعد؟',['يتأجل','يبدأ الآن','يُدفع ثمنه'],'يتأجل','verschieben = يؤجل.',[]),
    AcademyModuleItem('','اكتب: أحتاج إلى مفك براغي.',[],'Ich brauche einen Schraubendreher.','Schraubendreher اسم مذكر.',['Ich benötige einen Schraubendreher.']),
  ]),
  AcademyModule('career-care','الاستقبال والرعاية','B1–B2','التواصل الإداري، دون تشخيص أو تعليمات علاجية',false,[
    AcademyModuleItem('Bitte bringen Sie Ihre Unterlagen zur Anmeldung mit.','ما المطلوب إحضاره؟',['الوثائق','دواء','وجبة'],'الوثائق','Unterlagen = وثائق.',[]),
    AcademyModuleItem('Die Anmeldung erfolgt am Empfang.','أين يتم التسجيل؟',['عند الاستقبال','في المطبخ','في المختبر'],'عند الاستقبال','Empfang = استقبال.',[]),
    AcademyModuleItem('','اكتب: هل يمكنكم تأكيد الموعد؟',[],'Können Sie den Termin bestätigen?','bestätigen = يؤكد.',['Könnten Sie den Termin bestätigen?']),
  ]),
];
const linaDrivingModules=[
  AcademyModule('drive-words','المركبة والطريق','A1–A2','أسماء أجزاء السيارة والطريق',false,[
    AcademyModuleItem('das Lenkrad','ما معنى الكلمة؟',['المقود','المرآة','الباب'],'المقود','Lenkrad = مقود.',[]),
    AcademyModuleItem('der Kofferraum','ما معنى الكلمة؟',['حزام الأمان','صندوق السيارة','المحرك'],'صندوق السيارة','Kofferraum = صندوق الأمتعة.',[]),
    AcademyModuleItem('','اكتب الاسم الألماني للسيارة مع أداة التعريف.',[],'das Auto','Auto اسم محايد.',[]),
  ]),
  AcademyModule('drive-signs','قراءة اللافتات','A2–B1','فهم النصوص الألمانية على لافتات افتراضية',false,[
    AcademyModuleItem('Umleitung','ما معنى اللافتة؟',['تحويلة','موقف سيارات','محطة قطار'],'تحويلة','Umleitung = تحويلة.',[]),
    AcademyModuleItem('Ausfahrt','ما معنى الكلمة؟',['مدخل','مخرج','صيانة'],'مخرج','Ausfahrt = مخرج للمركبات.',[]),
    AcademyModuleItem('Baustelle','ما معنى الكلمة؟',['موقع أعمال بناء','محطة وقود','مكتبة'],'موقع أعمال بناء','Baustelle = موقع بناء أو أعمال.',[]),
  ]),
  AcademyModule('drive-service','ورشة السيارات','B1–B2','شرح المشكلة وحجز موعد لغويًا',false,[
    AcademyModuleItem('Ich möchte einen Termin in der Werkstatt vereinbaren.','ماذا يريد المتحدث؟',['حجز موعد بالورشة','شراء تذكرة','تغيير العنوان'],'حجز موعد بالورشة','Werkstatt = ورشة.',[]),
    AcademyModuleItem('Die Rechnung ist noch nicht fertig.','ما حالة الفاتورة؟',['غير جاهزة بعد','مدفوعة','ملغاة'],'غير جاهزة بعد','noch nicht = ليس بعد.',[]),
    AcademyModuleItem('','اكتب: كم تبلغ التكلفة؟',[],'Wie viel kostet das?','Wie viel = كم.',['Was kostet das?']),
  ]),
];
class AcademyDrivingHub extends StatefulWidget{
  const AcademyDrivingHub({super.key,required this.l});
  final Learning l;
  @override State<AcademyDrivingHub> createState()=>_AcademyDrivingHubState();
}
class _AcademyDrivingHubState extends State<AcademyDrivingHub>{
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Lina Driving')),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
    LinaCoach(title:'لغة الطريق والسيارة',message:'اقرأ أسماء الأجزاء واللافتات، وتدرّب على التواصل في الورشة. هذه لغة ألمانية فقط وليست إرشادات قيادة أو قواعد مرور رسمية.',mood:'welcome'),
    for(final module in linaDrivingModules)Padding(padding:const EdgeInsets.only(top:10),child:GlassPanel(child:ListTile(
      leading:const Icon(Icons.directions_car_outlined),title:Text(module.title),
      subtitle:caption('${module.band} · ${module.description}${academyModuleMarks(widget.l,module)==null?'':' · تمت المحاولة'}'),
      trailing:const Icon(Icons.chevron_left),onTap:()async{
        await Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyModulePage(l:widget.l,module:module)));if(mounted)setState((){});
      }))),
  ])));
}

class LinaRadioEpisode{
  const LinaRadioEpisode(this.id,this.level,this.title,this.de,this.ar,this.question,this.options,this.correct,this.why);
  final String id,level,title,de,ar,question,why;
  final List<String> options;
  final int correct;
}
const linaRadioEpisodes=[
  LinaRadioEpisode('morning','A1','صباح لينا','Guten Morgen! Ich bin Lina. Heute gehe ich um acht Uhr zur Schule. Danach kaufe ich Brot.','صباح الخير! أنا لينا. اليوم أذهب إلى المدرسة الساعة الثامنة. وبعد ذلك أشتري الخبز.','ماذا تشتري لينا بعد المدرسة؟',['الحليب','الخبز','الشاي'],1,'Brot يعني الخبز؛ danach تعني بعد ذلك.'),
  LinaRadioEpisode('weekend','A2','خطة نهاية الأسبوع','Am Samstag wollte ich eigentlich ins Kino gehen. Aber meine Freundin hat Geburtstag. Deshalb treffen wir uns im Park.','كنت أريد في الأصل الذهاب إلى السينما السبت، لكن عيد ميلاد صديقتي يحلّ. لذلك نلتقي في الحديقة.','أين سيلتقيان؟',['في الحديقة','في السينما','في المحطة'],0,'im Park = في الحديقة.'),
  LinaRadioEpisode('course','B1','تجربة دورة اللغة','Seit drei Monaten besuche ich einen Deutschkurs. Anfangs fiel mir das Sprechen schwer. Inzwischen übe ich jeden Tag ein paar Sätze und traue mich häufiger, Fragen zu stellen.','أحضر دورة ألمانية منذ ثلاثة أشهر. كان الكلام صعبًا علي في البداية. والآن أتدرب كل يوم على بضع جمل وأجرؤ على طرح الأسئلة أكثر.','ما التغيير الذي يصفه المتحدث؟',['توقف عن الدورة','غيّر اللغة','أصبح يطرح الأسئلة بثقة أكبر'],2,'sich trauen يعني يجرؤ؛ häufiger تعني أكثر تكرارًا.'),
  LinaRadioEpisode('team','B2','العمل ضمن فريق','Unser Team arbeitet inzwischen teilweise von zu Hause aus. Die flexible Arbeitszeit ist hilfreich, vorausgesetzt, wir stimmen unsere Aufgaben regelmäßig ab. Ohne klare Absprachen könnten Missverständnisse entstehen.','يعمل فريقنا الآن جزئيًا من المنزل. وقت العمل المرن مفيد بشرط أن ننسق مهامنا بانتظام. ودون اتفاقات واضحة قد تنشأ سوء تفاهمات.','ما الشرط الذي يذكره المتحدث لنجاح المرونة؟',['إلغاء الاجتماعات','تنسيق المهام بانتظام','العمل من المكتب فقط'],1,'vorausgesetzt = بشرط أن؛ abstimmen = ينسق.'),
  LinaRadioEpisode('library','C1','مكتبة الغد','Die Stadt erwägt, ihre Bibliotheken um digitale Angebote zu erweitern. Dabei soll der persönliche Austausch keineswegs ersetzt, sondern durch zusätzliche Zugänge ergänzt werden. Die Umsetzung hängt allerdings von den verfügbaren Mitteln ab.','تدرس المدينة توسيع مكتباتها بعروض رقمية. والهدف ليس استبدال التواصل الشخصي، بل استكماله بوسائل وصول إضافية. إلا أن التنفيذ يعتمد على الموارد المتاحة.','ما المقصود بالتوسعة الرقمية؟',['تكملة التواصل الشخصي','إلغاء المكتبات','استبدال التواصل حتمًا'],0,'keineswegs تعني إطلاقًا لا؛ sondern يصحح الفكرة.'),
  LinaRadioEpisode('research','C2','قراءة النتائج بحذر','Ein beobachteter Zusammenhang ist nicht zwangsläufig auf eine ursächliche Beziehung zurückzuführen. Selbst bei plausiblen Erklärungsansätzen bedarf es weiterer Untersuchungen, ehe eine belastbare Schlussfolgerung gezogen werden kann.','ليس الارتباط الملحوظ بالضرورة ناتجًا عن علاقة سببية. وحتى مع وجود تفسيرات معقولة، نحتاج دراسات إضافية قبل استخلاص نتيجة يمكن الاعتماد عليها.','ما الذي يدعو إليه النص؟',['الرفض المطلق للتفسيرات','إثبات السببية فورًا','المزيد من البحث قبل الاستنتاج'],2,'bedarf es weiterer Untersuchungen = يلزم إجراء دراسات إضافية.'),
];
class AcademyRadioHub extends StatefulWidget{
  const AcademyRadioHub({super.key,required this.l});
  final Learning l;
  @override State<AcademyRadioHub> createState()=>_AcademyRadioHubState();
}
class _AcademyRadioHubState extends State<AcademyRadioHub>{
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Lina Radio')),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
    LinaCoach(title:'استمع إلى الألمانية',message:'حلقات أصلية قصيرة تُقرأ بصوت جهازك حسب المستوى. استمع أولًا ثم أجب عن سؤال الفهم، أو افتح مكتبة التسجيلات البشرية.',mood:'welcome'),
    const SizedBox(height:12),
    GlassPanel(child:ListTile(leading:const Icon(Icons.headphones),title:const Text('التسجيلات البشرية الأصلية'),subtitle:caption('ملفات صوتية مدمجة مع النص والترجمة'),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ListeningLibrary())))),
    for(final e in linaRadioEpisodes)Padding(padding:const EdgeInsets.only(top:8),child:GlassPanel(child:ListTile(
      leading:const Icon(Icons.radio_outlined),title:Text(e.title),subtitle:caption('${e.level} · صوت الجهاز · ${academyLastAnswer(widget.l,'radio',e.id)==true?'تم الفهم':'تدريب'}'),
      trailing:const Icon(Icons.chevron_left),onTap:()async{
        await Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyRadioPage(l:widget.l,episode:e)));if(mounted)setState((){});
      }))),
  ])));
}
class AcademyRadioPage extends StatefulWidget{
  const AcademyRadioPage({super.key,required this.l,required this.episode,this.playOverride});
  final Learning l;
  final LinaRadioEpisode episode;
  final Future<bool> Function(String)? playOverride;
  @override State<AcademyRadioPage> createState()=>_AcademyRadioPageState();
}
class _AcademyRadioPageState extends State<AcademyRadioPage> with WidgetsBindingObserver{
  final tts=FlutterTts();
  bool playing=false,heard=false,transcript=false,slow=false,busy=false;
  int? selected;
  int generation=0;
  String status='';
  LinaRadioEpisode get e=>widget.episode;
  @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);}
  Future<void> stop()async{
    generation++;
    if(mounted)setState(()=>playing=false);
    if(widget.playOverride==null){try{await tts.stop();}catch(_){}}
  }
  @override void didChangeAppLifecycleState(AppLifecycleState state){if(state!=AppLifecycleState.resumed)unawaited(stop());}
  @override void dispose(){
    WidgetsBinding.instance.removeObserver(this);generation++;
    if(widget.playOverride==null)unawaited(tts.stop().then<void>((_){}).catchError((Object _){}));
    super.dispose();
  }
  Future<void> play()async{
    if(playing||busy)return;
    final token=++generation;
    setState((){playing=true;status='';});
    try{
      if(widget.playOverride!=null){
        if(!await widget.playOverride!(e.de))throw StateError('Unavailable');
      }else{
        final available=await tts.isLanguageAvailable(germanCourseLanguage.voiceLocale);
        if(available!=true&&available!=1)throw StateError('Unavailable');
        await tts.setLanguage(germanCourseLanguage.voiceLocale);await tts.setSpeechRate(slow ? .29 : .43);
        await tts.awaitSpeakCompletion(true);
        if(!mounted||token!=generation)return;
        final result=await tts.speak(e.de);
        if(result!=true&&result!=1)throw StateError('Unavailable');
      }
      if(mounted&&token==generation)setState(()=>heard=true);
    }catch(_){if(mounted&&token==generation)setState(()=>status='تعذّر تشغيل الصوت الألماني. فعّل صوت الجهاز أو اقرأ النص.');}
    finally{if(mounted&&token==generation)setState(()=>playing=false);}
  }
  Future<void> answer(int i)async{
    if(busy||selected!=null||!heard||playing)return;
    setState(()=>busy=true);
    try{
      await saveAcademyAnswer(widget.l,'radio',e.id,i==e.correct);
      if(mounted)setState(()=>selected=i);
    }catch(_){if(mounted)setState(()=>status='تعذّر حفظ الإجابة.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(e.title)),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
    GlassPanel(child:Column(children:[
      Icon(Icons.radio_outlined,size:88,color:auroraAccent(context)),
      heading(e.title),caption('${e.level} · حلقة بصوت الجهاز'),
      SwitchListTile(value:slow,title:const Text('قراءة بطيئة'),onChanged:playing?null:(v)=>setState(()=>slow=v)),
      PrismAction(label:playing?'أوقف الصوت':'استمع إلى الحلقة',icon:playing?Icons.stop:Icons.play_arrow,onTap:playing?stop:play),
    ])),
    if(status.isNotEmpty)Text(status),
    const SizedBox(height:12),
    if(!heard)caption('سؤال الفهم يُفتح بعد اكتمال الصوت. يمكنك قراءة النص دون تقييم إذا لم يتوفر الصوت.'),
    if(heard)...[
      GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        heading(e.question),
        for(final option in e.options.indexed)Padding(padding:const EdgeInsets.only(top:8),child:OutlinedButton(onPressed:busy||playing||selected!=null?null:()=>answer(option.$1),child:Text(option.$2))),
        if(selected!=null)...[heading(selected==e.correct?'أحسنت!':'راجع الفكرة'),Text(e.options[e.correct]),Text(e.why)],
      ])),
      if(selected!=null)TextButton(onPressed:busy||playing?null:()=>setState((){selected=null;heard=false;transcript=false;status='';}),child:const Text('أعد التدريب')),
    ],
    TextButton(onPressed:()=>setState(()=>transcript=!transcript),child:Text(transcript?'أخفِ النص والترجمة':'اعرض النص والترجمة')),
    if(transcript)GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[german(e.de,size:20),const SizedBox(height:8),Text(e.ar),LinaMediaPhraseButton(l:widget.l,de:e.de,ar:e.ar)])),
    caption('نتيجة سؤال فهم واحد ليست قياسًا شاملًا للاستماع؛ يمكن استخدام النص للمساعدة.'),
  ])));
}
