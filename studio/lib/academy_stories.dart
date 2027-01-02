part of 'main.dart';

/// Original narrative reading and transfer activities across A1–C2.
/// No claim of a calibrated proficiency test: completion means all three
/// practice responses were matched to an authored answer.
class AcademyStoryTask {
  const AcademyStoryTask(this.prompt,this.answer,this.why,{this.options=const [],this.aliases=const []});
  final String prompt,answer,why;
  final List<String> options,aliases;
  bool accepts(String value)=>Exercise({'kind':options.isEmpty?'write':'choose',
    'q':prompt,'answer':answer,'why':why,'opts':options,'aliases':aliases}).accepts(value);
}
class AcademyStory {
  const AcademyStory(this.id,this.title,this.context,this.unit,this.lines,this.tasks,{this.level='A1'});
  final String id,title,context,unit,level;
  final List<List<String>> lines;
  final List<AcademyStoryTask> tasks;
}
const academyStories=[
  AcademyStory('arrival','الفصل الأول · بداية الرحلة','وصلت لينا إلى ألمانيا. تتعرف إلى زميلتها في دورة اللغة.','greetings',[
    ['Lina: Guten Morgen! Ich heiße Lina.','لينا: صباح الخير! اسمي لينا.'],
    ['Sara: Hallo! Ich heiße Sara. Woher kommst du?','سارة: مرحبًا! اسمي سارة. من أين أنتِ؟'],
    ['Lina: Ich komme aus Jordanien. Ich wohne jetzt in Berlin.','لينا: أنا من الأردن. أسكن الآن في برلين.'],
    ['Sara: Ich wohne auch in Berlin. Ich habe eine Schwester.','سارة: أسكن أيضًا في برلين. لدي أخت.'],
  ],[
    AcademyStoryTask('من أين لينا؟','الأردن','Ich komme aus Jordanien تصف بلد المنشأ.',options:['ألمانيا','الأردن','مصر']),
    AcademyStoryTask('ما المعلومة التي أعطتها سارة عن عائلتها؟','لديها أخت.','Ich habe eine Schwester تعني لدي أخت.',options:['لديها أخت.','لديها أخوان.','ليس لديها إخوة.']),
    AcademyStoryTask('أنت من مصر وتسكن في برلين. اكتب الجملتين بالألمانية.','Ich komme aus Ägypten. Ich wohne in Berlin.','aus للأصل، وin لمكان الإقامة.',aliases:['Ich komme aus Ägypten und wohne in Berlin.','Ich komme aus Ägypten und ich wohne in Berlin.']),
  ]),
  AcademyStory('cafe_day','الفصل الثاني · استراحة المقهى','بعد الدرس، تذهب لينا وسارة إلى المقهى.','cafe',[
    ['Lina: Einen Tee ohne Milch, bitte.','لينا: شايًا دون حليب، من فضلك.'],
    ['Sara: Ich möchte eine Suppe.','سارة: أود حساءً.'],
    ['Kellner: Das kostet zehn Euro.','النادل: هذا يكلف عشرة يورو.'],
    ['Lina: Die Rechnung, bitte.','لينا: الحساب من فضلك.'],
  ],[
    AcademyStoryTask('ما الإضافة التي لا تريدها لينا؟','الحليب','ohne Milch تعني دون حليب.',options:['السكر','الخبز','الحليب']),
    AcademyStoryTask('كم ثمن الطلب؟','10','zehn = عشرة.',options:['2','10','20']),
    AcademyStoryTask('تريد بدل الشاي قهوة مع الحليب. اكتب طلبك.','Einen Kaffee mit Milch, bitte.','Kaffee مذكر: einen؛ mit تعني مع.',aliases:['Ich möchte einen Kaffee mit Milch.','Ich möchte einen Kaffee mit Milch, bitte.','Ich möchte bitte einen Kaffee mit Milch.']),
  ]),
  AcademyStory('trip','الفصل الثالث · إلى محطة القطار','تريد لينا زيارة هامبورغ. تسأل عن الطريق وتشتري تذكرة.','station',[
    ['Lina: Wo ist der Bahnhof?','لينا: أين محطة القطار؟'],
    ['Sara: Gehen Sie geradeaus und biegen Sie dann rechts ab.','سارة: اذهب مستقيمًا ثم انعطف يمينًا.'],
    ['Lina: Eine Fahrkarte nach Hamburg, bitte.','لينا: تذكرة إلى هامبورغ، من فضلك.'],
    ['Lina: Hin und zurück, bitte.','لينا: ذهابًا وإيابًا، من فضلك.'],
    ['Mitarbeiter: Der Zug fährt um halb neun.','الموظف: ينطلق القطار الساعة الثامنة والنصف.'],
  ],[
    AcademyStoryTask('إلى أي اتجاه تنعطف بعد السير مستقيمًا؟','يمينًا','rechts تعني يمينًا.',options:['يمينًا','يسارًا','إلى الخلف']),
    AcademyStoryTask('متى يغادر القطار؟','08:30','halb neun تعني الثامنة والنصف.',options:['09:30','09:00','08:30']),
    AcademyStoryTask('اطلب تذكرة إلى ميونخ (München) من فضلك.','Eine Fahrkarte nach München, bitte.','nach تسبق اسم المدينة الوجهة.',aliases:['Ich möchte eine Fahrkarte nach München.','Ich möchte eine Fahrkarte nach München, bitte.']),
  ]),
  AcademyStory('daily','الفصل الرابع · يوم جديد','تستعد لينا للعمل، وتشتري سترة، ثم تصف أعراضها في العيادة.','routine',[
    ['Lina: Um sieben Uhr stehe ich auf.','لينا: في السابعة أنهض.'],
    ['Lina: Ich arbeite in Berlin.','لينا: أعمل في برلين.'],
    ['Lina: Haben Sie die Jacke in Größe M?','لينا: هل تتوفر السترة بمقاس M؟'],
    ['Lina: Ich habe seit gestern Kopfschmerzen.','لينا: لدي صداع منذ أمس.'],
  ],[
    AcademyStoryTask('متى تنهض لينا؟','07:00','um sieben Uhr تعني الساعة السابعة.',options:['06:00','07:00','08:00']),
    AcademyStoryTask('ما المقاس الذي تبحث عنه؟','M','Größe M تعني مقاس M.',options:['L','S','M']),
    AcademyStoryTask('صف في العيادة: لدي حمى منذ أمس.','Ich habe seit gestern Fieber.','seit gestern منذ أمس، وFieber تعني الحمى.',aliases:['Seit gestern habe ich Fieber.','Ich habe Fieber seit gestern.']),
  ]),
  AcademyStory('repair','موعد الإصلاح','تتعطل التدفئة في منزل لينا، فتتصل بمسؤول المبنى.','',[
    ['Lina: Seit gestern funktioniert die Heizung nicht.','لينا: التدفئة لا تعمل منذ أمس.'],
    ['Hausmeister: Kann ich morgen Vormittag vorbeikommen?','مسؤول المبنى: هل يمكنني المرور غدًا قبل الظهر؟'],
    ['Lina: Leider arbeite ich bis zwölf Uhr. Ab zwei bin ich zu Hause.','لينا: للأسف أعمل حتى الثانية عشرة. سأكون في المنزل ابتداءً من الثانية.'],
    ['Hausmeister: Dann komme ich um drei Uhr. Bitte halten Sie den Zugang zur Heizung frei.','مسؤول المبنى: إذن سآتي في الثالثة. يرجى إبقاء الوصول إلى جهاز التدفئة متاحًا.'],
  ],[
    AcademyStoryTask('منذ متى لا تعمل التدفئة؟','منذ أمس','seit gestern تعبر عن بداية حالة مستمرة.',options:['منذ أسبوع','منذ أمس','منذ صباح اليوم']),
    AcademyStoryTask('متى اتفقا على الزيارة؟','الثالثة','um drei Uhr تحدد وقت الموعد.',options:['الثانية','الثانية عشرة','الثالثة']),
    AcademyStoryTask('أكمل: Ich kann erst um zwei kommen, weil ich bis zwölf ___.','arbeite','في الجملة التابعة مع weil يأتي الفعل المصرف في النهاية.'),
  ],level:'A2'),
  AcademyStory('job_change','فرصة في العمل','تتلقى لينا عرضًا للمشاركة في تدريب مهني، لكن موعده يتعارض مع دوامها.','',[
    ['Lina: Ich würde gern an der Fortbildung teilnehmen, muss aber am Montag arbeiten.','لينا: أود المشاركة في التدريب المهني، لكن عليّ العمل يوم الاثنين.'],
    ['Kollege: Könntest du vielleicht deine Schicht tauschen?','الزميل: هل يمكنك ربما تبديل مناوبتك؟'],
    ['Lina: Das wäre möglich, wenn jemand meine Schicht übernehmen könnte.','لينا: سيكون ذلك ممكنًا إذا تمكن أحد من تولي مناوبتي.'],
    ['Kollege: Ich frage im Team nach. Bis morgen sollten wir Bescheid wissen.','الزميل: سأسأل الفريق. يفترض أن نعرف الرد بحلول الغد.'],
  ],[
    AcademyStoryTask('لماذا لا تستطيع لينا حضور التدريب بسهولة؟','لديها دوام يوم الاثنين','muss aber am Montag arbeiten يوضح التعارض.',options:['التدريب ملغى','لديها دوام يوم الاثنين','لا ترغب في التدريب']),
    AcademyStoryTask('ما الحل المقترح؟','تبديل المناوبة','eine Schicht tauschen يعني تبديل مناوبة.',options:['تبديل المناوبة','ترك العمل','دفع رسوم التدريب']),
    AcademyStoryTask('أكمل الطلب المهذب: ___ Sie mir bitte Bescheid geben? (können بصيغة Konjunktiv II)','Könnten','صيغة Könnten Sie طلب مهذب.'),
  ],level:'B1'),
  AcademyStory('negotiation','قرار الفريق','يناقش فريق لينا تنظيم العمل عن بعد ومخاوف زملائه.','',[
    ['Lina: Homeoffice könnte unsere Fahrzeiten verkürzen, sofern klare Regeln gelten.','لينا: قد يقلل العمل من المنزل أوقات التنقل بشرط وجود قواعد واضحة.'],
    ['Mara: Allerdings befürchte ich, dass der persönliche Austausch darunter leidet.','مارا: لكنني أخشى أن يتضرر التواصل الشخصي من ذلك.'],
    ['Lina: Anstatt sofort eine feste Regelung einzuführen, könnten wir einen Pilotversuch starten.','لينا: بدلًا من تطبيق نظام دائم فورًا، يمكننا بدء تجربة محدودة.'],
    ['Mara: Einverstanden, vorausgesetzt, wir werten die Erfahrungen gemeinsam aus.','مارا: موافقة، شريطة أن نقيم التجربة معًا.'],
  ],[
    AcademyStoryTask('ما تحفظ مارا؟','قد يتضرر التواصل الشخصي','darunter leiden تعني أن شيئًا يتأثر سلبًا.',options:['ارتفاع تكلفة التنقل','قد يتضرر التواصل الشخصي','لا توجد قواعد مكتوبة']),
    AcademyStoryTask('ما الحل الذي اتفق عليه الفريق؟','تجربة محدودة مع تقييم مشترك','Pilotversuch تجربة أولية وauswerten تقييم النتائج.',options:['إلغاء العمل عن بعد','اعتماد دائم فورًا','تجربة محدودة مع تقييم مشترك']),
    AcademyStoryTask('أكمل: Wir beginnen mit dem Versuch, ___ wir die Ergebnisse gemeinsam auswerten. (بشرط أن؛ استخدم sofern)','sofern','sofern تدخل جملة شرطية والفعل المصرف في آخرها.'),
  ],level:'B2'),
  AcademyStory('evidence','بين الرأي والدليل','تستمع لينا في ندوة جامعية إلى نقاش عن دراسة تعليمية.','',[
    ['Referentin: Die Befragung legt nahe, dass flexible Lernzeiten mit höherer Zufriedenheit einhergehen.','المحاضرة: يوحي الاستبيان بأن أوقات التعلم المرنة تقترن برضا أعلى.'],
    ['Lina: Lässt sich daraus ableiten, dass Flexibilität die Zufriedenheit verursacht?','لينا: هل يمكن استنتاج أن المرونة تسبب الرضا؟'],
    ['Referentin: Nicht ohne Weiteres. Die Teilnehmenden haben sich selbst für das Angebot entschieden.','المحاضرة: ليس دون تحفظ. فقد اختار المشاركون العرض بأنفسهم.'],
    ['Lina: Dann wäre eine Vergleichsgruppe sinnvoll, um alternative Erklärungen zu prüfen.','لينا: إذن ستكون مجموعة مقارنة مفيدة لفحص التفسيرات البديلة.'],
  ],[
    AcademyStoryTask('ما حدود نتيجة الاستبيان؟','ارتباط لا يثبت السببية','einhergehen mit لا يثبت أن أحد المتغيرين سبب الآخر.',options:['يثبت السببية بصورة قاطعة','ارتباط لا يثبت السببية','لا يتضمن أي نتائج']),
    AcademyStoryTask('ما الذي اقترحته لينا؟','مجموعة مقارنة','Vergleichsgruppe تساعد في فحص تفسيرات بديلة.',options:['حذف بيانات المشاركين','زيادة ساعات الدراسة للجميع','مجموعة مقارنة']),
    AcademyStoryTask('أكمل نقل الكلام غير المباشر: Sie sagt, die Befragung ___ einen Zusammenhang nahe. (legen في Konjunktiv I)','lege','die Befragung مفرد مؤنث؛ Konjunktiv I من legen هو lege.'),
  ],level:'C1'),
  AcademyStory('register','دقة التعبير','تراجع لينا مع زميلها نصًا رسميًا عن مشروع ثقافي.','',[
    ['Jonas: Der Entwurf bezeichnet das Projekt als uneingeschränkten Erfolg.','يوناس: تصف المسودة المشروع بأنه نجاح غير مشروط.'],
    ['Lina: Das scheint mir insofern zu weitgehend, als bisher lediglich die Besucherzahlen ausgewertet wurden.','لينا: يبدو هذا تعميمًا زائدًا من حيث إن أعداد الزوار وحدها خضعت للتقييم حتى الآن.'],
    ['Jonas: Wir sollten also zwischen Reichweite und nachhaltiger Wirkung unterscheiden.','يوناس: ينبغي إذن التمييز بين مدى الوصول والأثر المستدام.'],
    ['Lina: Genau. Ein erfreulicher Befund ist nicht mit einem abschließenden Urteil gleichzusetzen.','لينا: بالضبط. لا ينبغي مساواة نتيجة إيجابية بحكم نهائي.'],
  ],[
    AcademyStoryTask('ما الإشكال في المسودة؟','الحكم أوسع من الأدلة المتاحة','lediglich تشير إلى حدود البيانات المستخدمة.',options:['لا تتناول المشروع','الحكم أوسع من الأدلة المتاحة','ترفض كل النتائج الإيجابية']),
    AcademyStoryTask('ماذا يريد الفريق التمييز بينه؟','مدى الوصول والأثر المستدام','Reichweite وnachhaltige Wirkung معياران مختلفان.',options:['السعر والتمويل','الزوار والموظفين','مدى الوصول والأثر المستدام']),
    AcademyStoryTask('أكمل التركيب الدال على عدم المساواة: Reichweite ist nicht mit Wirkung ___.','gleichzusetzen','nicht mit etwas gleichzusetzen sein يعني عدم مساواة أمر بآخر.'),
  ],level:'C2'),
];

List<AcademyStory> academyStoriesFor(String? level)=>academyStories.where((s)=>level==null||s.level==level).toList(growable:false);
String academyStoryKey(AcademyStory story)=>'studio.academy.story.v1.'+story.id;
bool academyStoryDone(Learning l,AcademyStory story)=>l.prefs.getBool(academyStoryKey(story))==true;
class AcademyStoriesPage extends StatefulWidget{
  const AcademyStoriesPage({super.key,required this.l,this.initialLevel});
  final Learning l;
  final String? initialLevel;
  @override State<AcademyStoriesPage> createState()=>_AcademyStoriesPageState();
}
class _AcademyStoriesPageState extends State<AcademyStoriesPage>{
  late String? level=Learning.levels.contains(widget.initialLevel)?widget.initialLevel:null;
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),child:Builder(builder:(context)=>Scaffold(
    appBar:AppBar(title:const Text('رحلة لينا في ألمانيا')),
    body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
      LinaCoach(title:'قصة واحدة، مواقف كثيرة',message:'اقرأ القصة، افهم الأحداث، ثم استخدم الألمانية بنفسك.',mood:'welcome'),
      const SizedBox(height:12),
      Wrap(spacing:6,runSpacing:4,children:[
        ChoiceChip(label:const Text('كل المستويات'),selected:level==null,onSelected:(_)=>setState(()=>level=null)),
        for(final band in Learning.levels)ChoiceChip(label:Text(band),selected:level==band,onSelected:(_)=>setState(()=>level=band)),
      ]),
      const SizedBox(height:8),
      caption('${academyStoriesFor(level).where((s)=>academyStoryDone(widget.l,s)).length} / ${academyStoriesFor(level).length} فصول مكتملة'),
      const SizedBox(height:8),
      for(final story in academyStoriesFor(level))...[
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          if(widget.l.byId(story.unit) case final u?)art(u,height:110),
          const SizedBox(height:8),Row(children:[Expanded(child:heading(story.title)),badge(story.level)]),Text(story.context),
          if(academyStoryDone(widget.l,story))caption('أكملت تدريبات الفصل سابقًا.'),
          TextButton(onPressed:()async{
            await Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyStoryPage(l:widget.l,story:story)));
            if(mounted)setState((){});
          },child:Text(academyStoryDone(widget.l,story)?'أعد قراءة الفصل':'اقرأ وتفاعل')),
        ])),const SizedBox(height:10),
      ],
    ])))));
}
class AcademyStoryPage extends StatefulWidget{
  const AcademyStoryPage({super.key,required this.l,required this.story});
  final Learning l;
  final AcademyStory story;
  @override State<AcademyStoryPage> createState()=>_AcademyStoryPageState();
}
class _AcademyStoryPageState extends State<AcademyStoryPage>{
  final input=TextEditingController();
  bool reading=true,translation=false,checked=false,right=false,finished=false,busy=false;
  int at=0;
  String selected='',error='';
  AcademyStoryTask get task=>widget.story.tasks[at];
  String get answer=>task.options.isEmpty?input.text:selected;
  @override void dispose(){input.dispose();super.dispose();}
  Future<void> next()async{
    if(busy)return;
    if(reading){setState(()=>reading=false);return;}
    if(!checked){
      if(answer.trim().isEmpty)return;
      FocusScope.of(context).unfocus();
      setState((){checked=true;right=task.accepts(answer);});return;
    }
    if(!right){setState((){checked=false;selected='';input.clear();});return;}
    if(at+1<widget.story.tasks.length){
      setState((){at++;checked=false;right=false;selected='';input.clear();});return;
    }
    setState((){busy=true;error='';});
    try{
      if(!await widget.l.prefs.setBool(academyStoryKey(widget.story),true))throw StateError('save failed');
      if(mounted)setState(()=>finished=true);
    }catch(_){if(mounted)setState(()=>error='تعذّر الحفظ. حاول مرة أخرى.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),child:Builder(builder:(context)=>Scaffold(
    appBar:AppBar(title:Text(widget.story.title)),
    body:GlassBackdrop(child:ListView(key:ValueKey('$reading-$at-$finished'),padding:const EdgeInsets.all(16),children:[
      if(finished)...[
        LinaCoach(title:'أكملت الفصل!',message:'استطعت فهم القصة وتطبيق العبارات. تابع الفصل التالي.',mood:'cheer'),
        const SizedBox(height:12),PrismAction(label:'العودة إلى الفصول',onTap:()=>Navigator.pop(context),icon:Icons.arrow_back_rounded),
      ]else if(reading)...[
        caption(widget.story.context),
        SwitchListTile(value:translation,onChanged:(v)=>setState(()=>translation=v),title:const Text('إظهار الترجمة العربية')),
        for(final line in widget.story.lines)Padding(padding:const EdgeInsets.only(bottom:8),child:GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          german(line.first),if(translation)Text(line.last),
          LinaMediaPhraseButton(l:widget.l,de:line.first,ar:line.last),
          TextButton.icon(onPressed:()=>speak(context,line.first.contains(': ')?line.first.split(': ').last:line.first),icon:const Icon(Icons.volume_up_outlined),label:const Text('صوت الجهاز')),
        ]))),
      ]else...[
        Row(children:[Expanded(child:progress(at/widget.story.tasks.length)),const SizedBox(width:10),PrismRatio(done:at+1,total:widget.story.tasks.length)]),
        const SizedBox(height:12),
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          heading(task.prompt),const SizedBox(height:12),
          if(task.options.isEmpty)TextField(controller:input,enabled:!checked,textDirection:TextDirection.ltr,autocorrect:false,enableSuggestions:false,onChanged:(_)=>setState((){}),decoration:const InputDecoration(hintText:'Deutsch …',border:OutlineInputBorder()))
          else for(final option in task.options)Padding(padding:const EdgeInsets.only(bottom:8),child:OutlinedButton(onPressed:checked?null:()=>setState(()=>selected=option),style:OutlinedButton.styleFrom(backgroundColor:selected==option?const Color(0xff7250b3):Colors.transparent,foregroundColor:selected==option?Colors.white:auroraInk(context)),child:Text(option))),
          if(checked)...[heading(right?'أحسنت!':'قارن وحاول مرة أخرى'),Text(task.why),if(!right)Text(task.answer)],
        ])),
        if(error.isNotEmpty)Text(error),
      ],
      const SizedBox(height:8),caption('تدريب قراءة وكتابة موجه، وليس تقييمًا معتمدًا للمحادثة.'),
    ])),
    bottomNavigationBar:finished?null:SafeArea(child:Padding(padding:const EdgeInsets.all(16),child:PrismAction(
      label:reading?'اختبر فهمك':!checked?'تحقق من الإجابة':!right?'أعد المحاولة':at+1==widget.story.tasks.length?'إنهاء الفصل':'التالي',
      onTap:busy||!reading&&!checked&&answer.trim().isEmpty?null:next,icon:Icons.arrow_forward_rounded))),
  )));
}
