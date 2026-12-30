part of 'main.dart';

class LinaCheck {
  const LinaCheck(this.question,this.options,this.correct,this.why);
  final String question,why;
  final List<String> options;
  final int correct;
}
class LinaModule {
  const LinaModule(this.id,this.title,this.goal,this.notice,this.examples,this.checks,this.task,this.model,this.translation,{this.level='A1'});
  final String id,title,goal,notice,task,model,translation,level;
  final List<List<String>> examples;
  final List<LinaCheck> checks;
}

const linaMission=LinaModule(
  'appointment_a1','أؤكّد موعدي · A1',
  'تستطيع التأكد من يوم الموعد وساعته والرد بجملة كاملة.',
  'نستخدم am مع أيام الأسبوع: am Montag. ونستخدم um مع الساعة: um neun Uhr. في الجملة الخبرية يأتي الفعل المصرف في الموقع الثاني: Am Montag habe ich einen Termin.',
  [
    ['Haben Sie am Montag Zeit?','هل لديك وقت يوم الاثنين؟'],
    ['Ja. Um wie viel Uhr?','نعم. في أي ساعة؟'],
    ['Um neun Uhr.','في الساعة التاسعة.'],
    ['Gut, ich komme am Montag um neun Uhr.','حسنًا، سأحضر يوم الاثنين الساعة التاسعة.'],
  ],
  [
    LinaCheck('كيف تقول: يوم الثلاثاء؟',['am Dienstag','um Dienstag'],0,'am تُستخدم مع أيام الأسبوع.'),
    LinaCheck('كيف تقول: في الساعة العاشرة؟',['am zehn Uhr','um zehn Uhr'],1,'um تسبق التوقيت المحدد.'),
    LinaCheck('أي جملة ترتيبها صحيح؟',['Am Dienstag ich komme um zehn Uhr.','Am Dienstag komme ich um zehn Uhr.'],1,'عندما يبدأ الكلام بظرف الزمن، يأتي الفعل المصرف بعده.'),
  ],
  'موعدك الجديد يوم الجمعة الساعة الحادية عشرة. قل إنك ستأتي، ثم قارن إجابتك بالنموذج.',
  'Am Freitag komme ich um elf Uhr.','سآتي يوم الجمعة الساعة الحادية عشرة.'
);

const linaMissions=<LinaModule>[
  linaMission,
  LinaModule('request_a2','أطلب إصلاحًا في منزلي · A2',
    'تصف المشكلة وتطلب إصلاحها بأدب.',
    'مع seit نذكر نقطة البداية أو المدة المستمرة حتى الآن، ونستخدم المضارع غالبًا. بعد weil يأتي الفعل المصرف في نهاية الجملة التابعة.',
    [
      ['Seit gestern funktioniert die Heizung nicht.','التدفئة لا تعمل منذ أمس.'],
      ['Könnten Sie bitte jemanden schicken?','هل يمكنكم إرسال أحد من فضلكم؟'],
      ['Ich bin zu Hause, weil ich krank bin.','أنا في المنزل لأنني مريض.'],
      ['Der Hausmeister kommt morgen.','سيأتي المسؤول عن المبنى غدًا.'],
    ],
    [
      LinaCheck('كيف تقول إن العطل مستمر منذ أمس؟',['Seit gestern funktioniert die Heizung nicht.','Bis gestern funktioniert die Heizung nicht.'],0,'seit تعني منذ، بينما bis تعني حتى.'),
      LinaCheck('اختر ترتيب الجملة بعد weil.',['weil ich bin krank','weil ich krank bin'],1,'الفعل المصرف bin في نهاية الجملة التابعة.'),
      LinaCheck('أي طلب ألطف؟',['Schicken Sie sofort jemanden!','Könnten Sie bitte jemanden schicken?'],1,'Könnten Sie مع bitte صيغة طلب مهذبة.'),
    ],
    'الماء الساخن لا يعمل منذ صباح اليوم. أبلغ المسؤول واطلب الإصلاح.',
    'Seit heute Morgen gibt es kein warmes Wasser. Könnten Sie das bitte reparieren lassen?','لا يوجد ماء ساخن منذ صباح اليوم. هل يمكنكم ترتيب إصلاحه من فضلكم؟',level:'A2'),
  LinaModule('appointment_change_b1','أعيد ترتيب موعد · B1',
    'تشرح سبب تعذّر الحضور وتقترح موعدًا بديلًا.',
    'deshalb تربط السبب بالنتيجة وتأتي في أول موقع من جملة فعلها المصرف في الموقع الثاني. مع obwohl يأتي الفعل في نهاية الجملة التابعة، وهي تعبّر عن معنى رغم أن.',
    [
      ['Leider kann ich den Termin nicht wahrnehmen.','للأسف لا أستطيع الحضور في الموعد.'],
      ['Ich muss arbeiten. Deshalb kann ich erst am Freitag kommen.','يجب أن أعمل؛ لذلك لا أستطيع الحضور إلا يوم الجمعة.'],
      ['Wäre ein anderer Termin möglich?','هل يمكن تحديد موعد آخر؟'],
      ['Obwohl es dringend ist, muss ich warten.','رغم أن الأمر عاجل، يجب أن أنتظر.'],
    ],
    [
      LinaCheck('أي ترتيب صحيح بعد deshalb؟',['Deshalb ich kann nicht kommen.','Deshalb kann ich nicht kommen.'],1,'deshalb في الموقع الأول وkann في الموقع الثاني.'),
      LinaCheck('ما معنى obwohl؟',['رغم أن','لأن'],0,'obwohl تعبّر عن التنازل، لا عن السبب.'),
      LinaCheck('اختر اقتراحًا مهذبًا لموعد آخر.',['Wäre Freitag möglich?','Freitag ist unmöglich!'],0,'السؤال بصيغة wäre يترك مجالًا لاقتراح الطرف الآخر.'),
    ],
    'عندك موعد الثلاثاء لكنك تعمل. اطلب موعدًا الخميس واشرح السبب.',
    'Leider arbeite ich am Dienstag. Wäre ein Termin am Donnerstag möglich?','للأسف أعمل يوم الثلاثاء. هل يمكن تحديد موعد يوم الخميس؟',level:'B1'),
  LinaModule('compare_b2','أفاوض على حل عملي · B2',
    'تعرض بديلين وتوازن بين الفائدة والتكلفة.',
    'zwar … aber تُقرّ بنقطة ثم تذكر قيدًا. einerseits … andererseits تعرض جانبين. استخدم würde مع المصدر لتقديم اقتراح دون الجزم بقبوله.',
    [
      ['Die erste Lösung ist zwar günstig, aber zeitaufwendig.','الحل الأول قليل التكلفة، لكنه يستغرق وقتًا.'],
      ['Einerseits sparen wir Geld, andererseits verlieren wir Zeit.','من جهة نوفر المال، ومن جهة أخرى نخسر الوقت.'],
      ['Ich würde eine gemeinsame Lösung vorschlagen.','أقترح إيجاد حل مشترك.'],
      ['Unter diesen Bedingungen wäre das machbar.','في ظل هذه الشروط سيكون ذلك ممكنًا.'],
    ],
    [
      LinaCheck('أي أداة تعبر عن الإقرار ثم الاستدراك؟',['zwar … aber','sowohl … als auch'],0,'zwar … aber تقابل بين نقطة وقيد.'),
      LinaCheck('اختر عرضًا متوازنًا.',['Nur meine Lösung ist richtig.','Einerseits ist es günstig, andererseits kostet es Zeit.'],1,'الصياغة الثانية تذكر ميزتين متعارضتين أو جانبين.'),
      LinaCheck('أي تعبير يقدم اقتراحًا مشروطًا؟',['Ich würde einen Kompromiss vorschlagen.','Sie müssen zustimmen.'],0,'würde + المصدر تُستخدم هنا لتلطيف الاقتراح.'),
    ],
    'اقترح طريقة عمل توفر المال لكنها تتطلب وقتًا، ثم اذكر شرطًا لقبولها.',
    'Die Lösung spart zwar Geld, braucht aber Zeit. Ich würde sie wählen, wenn wir genug Zeit haben.','يوفر الحل المال لكنه يتطلب وقتًا. سأختاره إذا كان لدينا وقت كافٍ.',level:'B2'),
  LinaModule('evidence_c1','ألخّص الأدلة وأقيّمها · C1',
    'تميّز بين استنتاج تدعمه البيانات وادعاء يحتاج دليلًا.',
    'laut وzufolge تنسبان المعلومة إلى مصدر. deutet darauf hin تعبر عن استدلال دون يقين. لا تخلط بين Zusammenhang (ارتباط) وUrsache (سبب).',
    [
      ['Laut dem Bericht ist die Zahl der Anmeldungen gestiegen.','وفقًا للتقرير، ارتفع عدد طلبات التسجيل.'],
      ['Die Daten deuten darauf hin, dass das Angebot bekannter geworden ist.','تشير البيانات إلى أن العرض أصبح أكثر شهرة.'],
      ['Ein Zusammenhang ist erkennbar, aber die Ursache bleibt unklar.','يمكن ملاحظة ارتباط، لكن السبب ما زال غير واضح.'],
      ['Weitere Untersuchungen wären erforderlich.','ستكون هناك حاجة إلى دراسات إضافية.'],
    ],
    [
      LinaCheck('أي عبارة لا تدّعي اليقين؟',['Die Daten beweisen eindeutig die Ursache.','Die Daten deuten auf einen Zusammenhang hin.'],1,'deuten auf تعني تشير إلى، وليس تثبت السبب.'),
      LinaCheck('ما الفرق بين Ursache وZusammenhang؟',['السبب مقابل الارتباط','الارتباط مقابل السبب'],0,'Ursache = السبب، Zusammenhang = الارتباط.'),
      LinaCheck('كيف تنسب النتيجة إلى مصدر؟',['Laut dem Bericht …','Ohne jeden Zweifel …'],0,'laut تبيّن مصدر المعلومة.'),
    ],
    'لديك تقرير عن ارتفاع التسجيل. لخّص النتيجة دون الجزم بسببها.',
    'Laut dem Bericht sind die Anmeldungen gestiegen. Ob das neue Angebot dafür ausschlaggebend war, bleibt offen.','وفقًا للتقرير ارتفعت التسجيلات. ويبقى غير محسوم ما إذا كان العرض الجديد العامل الحاسم في ذلك.',level:'C1'),
  LinaModule('register_c2','أختار الأسلوب والنبرة · C2',
    'تفرّق بين النقد المباشر والتحفظ الدبلوماسي وتكيّف الخطاب مع الجمهور.',
    'عبارات مثل nicht ganz وdürfte قد تخفف حدة الحكم؛ لكن لا توجد صيغة مهذبة دائمًا بمعزل عن السياق. عبارة nicht unproblematisch قد تشير إلى مشكلة فعلية بأسلوب متحفظ.',
    [
      ['Das ist falsch.','هذا خطأ.'],
      ['Diese Einschätzung erscheint mir nicht ganz überzeugend.','يبدو لي أن هذا التقييم ليس مقنعًا تمامًا.'],
      ['Die Entscheidung ist nicht unproblematisch.','القرار لا يخلو من إشكالات.'],
      ['Ich würde empfehlen, die Folgen genauer abzuwägen.','أوصي بموازنة الآثار بعناية أكبر.'],
    ],
    [
      LinaCheck('أي عبارة تناسب اعتراضًا مهنيًا متحفظًا؟',['Das ist Unsinn!','Diese Einschätzung erscheint mir nicht ganz überzeugend.'],1,'الصياغة الثانية تعترض على التقييم دون مهاجمة الشخص.'),
      LinaCheck('ما الذي قد توحي به nicht unproblematisch؟',['لا توجد أي مشكلة إطلاقًا','هناك تحفظ أو إشكال'],1,'النفي هنا يلطّف الإشارة إلى وجود إشكالات.'),
      LinaCheck('اختر توصية تدعو إلى المراجعة دون فرض النتيجة.',['Ich würde empfehlen, die Folgen genauer abzuwägen.','Sie dürfen das nicht mehr diskutieren.'],0,'الصياغة الأولى توصية وليست أمرًا يمنع النقاش.'),
    ],
    'أعد صياغة اعتراض مباشر بحيث يلائم رسالة إلى لجنة مهنية.',
    'Die vorgeschlagene Lösung erscheint mir angesichts der möglichen Folgen nicht ganz überzeugend. Ich würde eine erneute Prüfung empfehlen.','لا يبدو لي الحل المقترح مقنعًا تمامًا في ضوء الآثار المحتملة. وأوصي بإعادة دراسته.',level:'C2'),
];

const linaSoundModules=<LinaModule>[
  LinaModule('ich_ach','صوتا ich و ach',
    'تلاحظ اختلاف موضع اللسان في الصوتين [ç] و[x].',
    'في ich يقترب وسط اللسان من الحنك الصلب دون إغلاق. وفي ach يقترب مؤخر اللسان من الحنك الرخو. بعد i وe تظهر غالبًا [ç]، وبعد a وo وu تظهر غالبًا [x]؛ توجد استثناءات وسياقات أخرى. لا تحوّل الصوت الأول إلى شين. هذه أمثلة تباين وليست أزواجًا دنيا.',
    [['ich','أنا'],['Licht','ضوء'],['Bach','جدول ماء'],['Buch','كتاب']],
    [LinaCheck('أي كلمة فيها صوت ich؟',['Buch','Licht'],1,'في Licht نسمع [ç] بعد i.'),
     LinaCheck('أي كلمة فيها صوت ach؟',['Bach','ich'],0,'في Bach نسمع [x] بعد a.')],
    'قل: أنا أقرأ كتابًا. لاحظ اختلاف الصوتين.',
    'Ich lese ein Buch.','أنا أقرأ كتابًا.'),
  LinaModule('ue_u','الفرق بين ü و u',
    'تفرّق بين حركة أمامية مدوّرة وأخرى خلفية مدوّرة.',
    'لصوت ü الطويل [yː] اجعل اللسان كما في i ثم دوّر الشفتين دون إرجاع اللسان. أما u الطويل [uː] فاللسان أكثر رجوعًا. للصوتين صور قصيرة أيضًا. لا تستبدل ü بحركة u أو i.',
    [['Tür','باب'],['Tour','جولة'],['Brüder','إخوة'],['Bruder','أخ']],
    [LinaCheck('أي كلمة تعني بابًا؟',['Tour','Tür'],1,'Tür تعني بابًا؛ Tour تعني جولة.'),
     LinaCheck('أي كلمة تعني إخوة؟',['Brüder','Bruder'],0,'Brüder جمع Bruder وتختلف حركة الكلمة.')],
    'قل: الباب مفتوح. ركّز على ü في Tür.',
    'Die Tür ist offen.','الباب مفتوح.'),
  LinaModule('oe_o','الفرق بين ö و o',
    'تلاحظ أثر تقديم اللسان مع تدوير الشفتين.',
    'لصوت ö الطويل [øː] قرّب اللسان من وضع e الطويل ثم دوّر الشفتين. أما o الطويل [oː] فاللسان أكثر رجوعًا. لا تجعل ö مجرد o؛ قد يتغير معنى الكلمة.',
    [['schön','جميل'],['schon','بالفعل / مسبقًا'],['Höhle','كهف'],['hole','أحضرْ (أمر)']],
    [LinaCheck('أي كلمة تعني جميلًا؟',['schön','schon'],0,'schön = جميل؛ schon = بالفعل.'),
     LinaCheck('أي كلمة تعني كهفًا؟',['hole','Höhle'],1,'Höhle فيها ö وتدل على الكهف.')],
    'قل: هذا جميل. قارن حركة ö بالصوت المرجعي.',
    'Das ist schön.','هذا جميل.'),
  LinaModule('sch_ch','الفرق بين sch و ch',
    'تفرّق بين [ʃ] في sch و[ç] في Kirche.',
    'sch مثل الشين تقريبًا، مع احتكاك خلف اللثة. أما ch في Kirche فينشأ من قرب وسط اللسان من الحنك الصلب. لا تجعل الكلمتين Kirsche وKirche متطابقتين.',
    [['Kirsche','حبة كرز'],['Kirche','كنيسة'],['Schiff','سفينة'],['Licht','ضوء']],
    [LinaCheck('أي كلمة تعني كنيسة؟',['Kirsche','Kirche'],1,'Kirche تحتوي على [ç]؛ Kirsche على [ʃ].'),
     LinaCheck('أي كلمة تبدأ بصوت sch؟',['Schiff','Licht'],0,'Schiff تبدأ بـ [ʃ].')],
    'قل: الكنيسة قديمة. انتبه إلى ch.',
    'Die Kirche ist alt.','الكنيسة قديمة.'),
];

String linaPassedKey(LinaModule m)=>'studio.lina.method.v1.${m.id}';
String linaScheduleKey(LinaModule m)=>'studio.lina.review.v1.${m.id}';
List<LinaModule> get linaAllModules=>[...linaMissions,...linaSoundModules];

class LinaReviewPlan{
  const LinaReviewPlan(this.stage,this.due);
  final int stage;
  final String due;
  static const intervals=[1,3,7,14,30];
  static LinaReviewPlan? read(Learning l,LinaModule m){
    try{
      final raw=l.prefs.getString(linaScheduleKey(m));
      if(raw==null)return null;
      final json=jsonDecode(raw);
      final stage=json['stage'],due=json['due'];
      if(stage is! int||stage< -1||stage>=intervals.length||due is! String)return null;
      final date=DateTime.tryParse(due);
      if(date==null||Learning.date(date)!=due)return null;
      return LinaReviewPlan(stage,due);
    }catch(_){return null;}
  }
  static bool isDue(Learning l,LinaModule m,{DateTime? now}){
    final old=read(l,m);
    if(old==null)return l.prefs.getBool(linaPassedKey(m))==true;
    return old.due.compareTo(Learning.date(now??DateTime.now()))<=0;
  }
  static Future<void> record(Learning l,LinaModule m,bool correct,{DateTime? now})async{
    final day=now??DateTime.now(),today=Learning.date(day),old=read(l,m);
    if(correct&&old!=null&&old.due.compareTo(today)>0){
      if(!await l.prefs.setBool(linaPassedKey(m),true))throw StateError('Could not save understanding');
      return;
    }
    final stage=correct?((old?.stage?? -1)+1).clamp(0,intervals.length-1).toInt():-1;
    final due=Learning.date(DateTime(day.year,day.month,day.day+(correct?intervals[stage]:0)));
    if(!await l.prefs.setString(linaScheduleKey(m),jsonEncode({'stage':stage,'due':due})))throw StateError('Could not save review');
    if(correct&&!await l.prefs.setBool(linaPassedKey(m),true))throw StateError('Could not save understanding');
  }
}
List<LinaModule> linaDueModules(Learning l,{DateTime? now})=>linaAllModules.where((m)=>LinaReviewPlan.isDue(l,m,now:now)).toList();

class LinaMethodHub extends StatefulWidget {
  const LinaMethodHub({super.key,required this.l,this.soundsOnly=false,this.initialLevel,this.reviewOnly=false});
  final Learning l;
  final bool soundsOnly,reviewOnly;
  final String? initialLevel;
  @override State<LinaMethodHub> createState()=>_LinaMethodHubState();
}
class _LinaMethodHubState extends State<LinaMethodHub>{
  Future<void> visit(LinaModule m)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>LinaMethodPage(l:widget.l,module:m)));
    if(mounted)setState((){});
  }
  @override Widget build(BuildContext context){
    final modules=widget.reviewOnly?linaDueModules(widget.l):widget.soundsOnly?linaSoundModules:linaMissions.where((m)=>m.level==(widget.initialLevel??widget.l.level)).toList();
    return Scaffold(appBar:AppBar(title:Text(widget.reviewOnly?'مراجعة منهج لينا':widget.soundsOnly?'مختبر النطق':'منهج لينا الخاص')),
      body:ListView(padding:const EdgeInsets.all(16),children:[
        panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          heading('خطوات لينا الخمس'),
          const SizedBox(height:8),
          const Text('افهم · لاحظ · جرّب · تصرّف · ثبّت'),
          caption('دروس أصلية للناطقين بالعربية. هذه البداية التجريبية للمنهج، لا اعتماد رسمي للمستويات.'),
          caption('النتيجة هنا تعكس فهم الأمثلة، وليست قياسًا آليًا لجودة النطق.'),
        ]),color:mint),
        const SizedBox(height:12),
        if(modules.isEmpty)panel(const Text('أنهيت مراجعة منهج لينا.')),
        for(final m in modules)
          Padding(padding:const EdgeInsets.only(bottom:10),child:panel(ListTile(
            contentPadding:EdgeInsets.zero,title:Text(m.title),subtitle:Text(m.goal),
            leading:Icon(widget.l.prefs.getBool(linaPassedKey(m))==true?Icons.check_circle:Icons.school_outlined,color:teal),
            trailing:const Icon(Icons.chevron_left),onTap:()=>visit(m),
          ))),
        if(!widget.soundsOnly&&!widget.reviewOnly)caption('مهمة أصلية إضافية في هذا المستوى. تحتاج مواءمة مستويات المنهج إلى مراجعة مستقلة.'),
      ]));
  }
}
class LinaMethodPage extends StatefulWidget{
  const LinaMethodPage({super.key,required this.l,required this.module});
  final Learning l;
  final LinaModule module;
  @override State<LinaMethodPage> createState()=>_LinaMethodPageState();
}
class _LinaMethodPageState extends State<LinaMethodPage>{
  final selected=<int,int>{};
  late final voiceBank=HumanVoiceBank.load();
  final referencePlayer=HumanReferencePlayer();
  @override void dispose(){unawaited(referencePlayer.close().catchError((Object _){}));super.dispose();}
  Future<void> playReference(String text,HumanClip? clip)async{
    try{await referencePlayer.stop();if(!mounted)return;if(clip==null){await speak(context,text,slow:true);}else{await referencePlayer.play(clip.file);}}
    catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذّر تشغيل التسجيل البشري.')));}
  }
  Widget referenceControl(String text)=>FutureBuilder<HumanVoiceBank>(future:voiceBank,builder:(context,snap){
    final clip=snap.data?.match(text);
    return IconButton(tooltip:clip==null?'صوت الجهاز · $text':'تسجيل بشري · $text',onPressed:()=>playReference(text,clip),icon:Icon(clip==null?Icons.volume_up_outlined:Icons.headphones_rounded,color:teal));
  });
  bool reveal=false,saving=false;
  String result='';
  LinaModule get m=>widget.module;
  Future<void> check()async{
    if(saving||selected.length!=m.checks.length)return;
    final score=List.generate(m.checks.length,(i)=>selected[i]==m.checks[i].correct).where((v)=>v).length;
    setState(()=>saving=true);
    try{
      await LinaReviewPlan.record(widget.l,m,score==m.checks.length);
      if(mounted)setState(()=>result=score==m.checks.length?'تم حفظ اجتياز اختبار الفهم.':'النتيجة: ${score} من ${m.checks.length}. راجع الشرح وأعد المحاولة.');
    }catch(_){if(mounted)setState(()=>result='تعذّر حفظ النتيجة. حاول مجددًا.');}
    finally{if(mounted)setState(()=>saving=false);}
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(m.title)),
    body:ListView(padding:const EdgeInsets.all(16),children:[
      panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        heading('1 · افهم'),Text(m.goal),
        for(final pair in m.examples)
          Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[german(pair[0]),Text(pair[1])])),referenceControl(pair[0])]),
        caption('رمز سماعة الرأس يعني تسجيلًا بشريًا مطابقًا، ورمز مكبر الصوت يعني نطق الجهاز. قد يلزم تثبيت الصوت الألماني.'),
      ]),color:mint),
      const SizedBox(height:12),panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[heading('2 · لاحظ'),Text(m.notice)])),
      const SizedBox(height:12),heading('3 · جرّب'),
      for(int i=0;i<m.checks.length;i++)
        Padding(padding:const EdgeInsets.only(top:8),child:panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Text(m.checks[i].question),
          for(int j=0;j<m.checks[i].options.length;j++)
            Padding(padding:const EdgeInsets.only(top:5),child:OutlinedButton(
              key:ValueKey('lina-$i-$j'),
              onPressed:saving?null:()=>setState((){selected[i]=j;result='';}),
              style:OutlinedButton.styleFrom(backgroundColor:selected[i]==j?mint:Colors.white),
              child:german(m.checks[i].options[j]),
            )),
          if(selected.containsKey(i))Text('${selected[i]==m.checks[i].correct?'صحيح.':'حاول مرة أخرى. '}${m.checks[i].why}'),
        ]))),
      const SizedBox(height:12),panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        heading('4 · تصرّف'),Text(m.task),
        OutlinedButton(onPressed:()=>setState(()=>reveal=!reveal),child:Text(reveal?'أخفِ النموذج':'اعرض نموذج لينا')),
        if(reveal)...[
          german(m.model),Text(m.translation),
          Row(children:[Expanded(child:const Text('استمع إلى النموذج')),referenceControl(m.model)]),
          OutlinedButton.icon(onPressed:()async{try{await referencePlayer.stop();}catch(_){}if(!context.mounted)return;await Navigator.push(context,MaterialPageRoute(builder:(_)=>VoiceReplayPage(model:m.model,translation:m.translation)));},icon:const Icon(Icons.mic_none),label:const Text('سجّل وقارن بنفسك')),
        ],
      ])),
      const SizedBox(height:12),panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        heading('5 · ثبّت'),caption('تُجدول المراجعة بعد اجتياز الفهم: بعد يوم، ثم 3 و7 و14 و30 يومًا. عند الخطأ يمكنك المحاولة من جديد.'),
        if(LinaReviewPlan.read(widget.l,m) case final plan?)caption('المراجعة: ${reviewDate(plan.due)}'),
        fullButton('احفظ نتيجة الفهم',selected.length==m.checks.length&&!saving?check:null),
        if(result.isNotEmpty)Text(result),
      ])),
    ]));
}
