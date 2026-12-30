part of 'main.dart';

/// Preparatory practice never changes scores or the spaced-review queue.
class BriefPage extends StatefulWidget {
  const BriefPage({super.key, required this.l, required this.unit});
  final Learning l;
  final Unit unit;
  @override
  State<BriefPage> createState() => _BriefPageState();
}

class _BriefPageState extends State<BriefPage> {
  Unit get u => widget.unit;
  bool get reading => u.kind != 'lesson';
  bool get dialogue => u.context.isNotEmpty;
  bool slow = false, revealed = false, recall=false;
  final revealedWords=<int>{};
  late final Future<HumanVoiceBank> voiceBank=HumanVoiceBank.load();
  final referencePlayer=HumanReferencePlayer();
  @override void dispose(){unawaited(referencePlayer.close().catchError((Object _){}));super.dispose();}
  late bool translated;
  @override
  void initState() {
    super.initState();
    translated = !reading;
  }

  Future<void> start() async {
    try{await referencePlayer.stop();}catch(_){}
    if(!mounted)return;
    await Navigator.push(context, MaterialPageRoute(builder: (_) => ExercisePage(
      l:widget.l, items:List.generate(u.steps.length,(i)=>QuestionRef(u,i)), unit:u)));
    if (mounted) Navigator.pop(context);
  }

  Future<void> reference(String de,HumanClip? clip)async{
    try{
      await referencePlayer.stop();
      if(!mounted)return;
      if(clip!=null){await referencePlayer.play(clip.file);}
      else{await speak(context,de,slow:slow);}
    }catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذّر تشغيل التسجيل البشري.')));}
  }
  Widget listen(String de)=>FutureBuilder<HumanVoiceBank>(future:voiceBank,builder:(context,snap){
    final clip=slow?null:snap.data?.match(de);
    return IconButton(
      tooltip:clip!=null?'استمع بصوت بشري':slow?'استمع ببطء بصوت الجهاز':'استمع بالألمانية بصوت الجهاز',
      icon:Icon(clip!=null?Icons.headphones_rounded:Icons.volume_up_rounded,color:teal),
      onPressed:()=>reference(de,clip),
    );
  });

  Widget lineCard(String de, String ar, {bool accent=false}) => Padding(
    padding:const EdgeInsets.only(bottom:9),
    child:panel(Row(crossAxisAlignment:CrossAxisAlignment.start, children:[
      listen(de),
      const SizedBox(width:6),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch, children:[
        german(de,size:16),
        FutureBuilder<HumanVoiceBank>(future:voiceBank,builder:(context,snap)=>!slow&&snap.data?.match(de)!=null?caption('تسجيل بشري'):const SizedBox.shrink()),
        if(ar.isNotEmpty)...[
          const SizedBox(height:5),
          Builder(builder:(context)=>Text(ar,style:TextStyle(fontSize:14,color:auroraMuted(context),height:1.55))),
        ],
      ])),
    ]),color:accent?mint:Colors.white,padding:const EdgeInsets.fromLTRB(13,12,5,12)),
  );

  Widget controls({bool translate=true}) => Wrap(
    alignment:WrapAlignment.spaceBetween, crossAxisAlignment:WrapCrossAlignment.center,
    spacing:8,children:[
      if(translate) TextButton.icon(
        onPressed:()=>setState(()=>translated=!translated),
        icon:Icon(translated?Icons.visibility_off_outlined:Icons.translate_rounded,size:18),
        label:Text(translated?'إخفاء الترجمة':'عرض الترجمة')),
      FilterChip(showCheckmark:false,avatar:Icon(slow?Icons.check_circle:Icons.slow_motion_video_rounded,
        color:teal,size:18),selected:slow,selectedColor:mint,label:const Text('نطق بطيء'),
        onSelected:(v)=>setState(()=>slow=v)),
    ]);

  Widget intro() => ListView(
    key:const PageStorageKey('intro'),padding:const EdgeInsets.fromLTRB(16,12,16,22),children:[
      Row(children:[
        SizedBox(width:76,child:art(u,height:80)),
        const SizedBox(width:13),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Builder(builder:(context)=>Text(reading?'ركّز أثناء القراءة':'هدف الدرس',
            style:TextStyle(color:auroraAccent(context),fontSize:12,fontWeight:FontWeight.w700))),
          const SizedBox(height:3),
          Text(u.goal,style:const TextStyle(fontSize:17,fontWeight:FontWeight.w800,height:1.45)),
        ])),
      ]),
      if(dialogue)...[const SizedBox(height:11),Text(u.context)],
      if(scenarioFor(u) case final scene?)
        Align(alignment:AlignmentDirectional.centerStart,child:TextButton.icon(
          onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>DialoguePage(l:widget.l,scene:scene))),
          icon:const Icon(Icons.forum_outlined,size:18),label:Text('تدرّب على المحادثة · ${scene.title}'))),
      controls(),
      const SizedBox(height:7),
      if(reading)...[
        if(translated)...[
          panel(Text(u.pairs.first[1],style:const TextStyle(height:1.85)),color:mint),
          const SizedBox(height:12),
        ],
        for(final fragment in u.readingLines) lineCard(fragment,''),
      ] else for(final pair in u.pairs.indexed)
        lineCard(pair.$2[0],translated?pair.$2[1]:'',accent:dialogue && pair.$1.isOdd),
      nextTab(1,reading?'راجع المفردات':'انتقل إلى الشرح'),
    ]);

  Widget nextTab(int index,String label) => Builder(builder:(context)=>OutlinedButton.icon(
    onPressed:()=>DefaultTabController.of(context).animateTo(index),
    icon:const Icon(Icons.arrow_back_rounded),label:Text(label)));

  Widget explanation() => ListView(
    key:const PageStorageKey('explanation'),padding:const EdgeInsets.fromLTRB(16,14,16,22),children:[
      if(u.grammar.isNotEmpty)...[
        heading('كيف تركّب الجملة؟'),const SizedBox(height:9),
        panel(Text(u.grammar,style:const TextStyle(height:1.75)),color:mint),
        const SizedBox(height:16),
      ],
      if(u.soundTip.isNotEmpty)...[
        Row(children:[const Icon(Icons.graphic_eq_rounded,color:teal),const SizedBox(width:6),heading('انتبه للنطق')]),
        const SizedBox(height:6),Text(u.soundTip),const SizedBox(height:16),
      ],
      Row(children:[Expanded(child:heading('مفردات الجلسة')), controls(translate:false)]),
      const SizedBox(height:9),
      if(u.words.isNotEmpty)...[
        SwitchListTile(contentPadding:EdgeInsets.zero,value:recall,title:const Text('اختبر ذاكرتك'),
          subtitle:caption('تذكّر المعنى أولًا ثم اكشفه. لا تُحتسب درجة لهذا التدريب.'),
          onChanged:(value)=>setState((){recall=value;revealedWords.clear();})),
        if(recall)caption('${revealedWords.length} من ${u.words.length} معاني مكشوفة'),
      ],
      for(final entry in u.words.indexed)...[
        lineCard(entry.$2[0],!recall||revealedWords.contains(entry.$1)?entry.$2[1]:''),
        if(recall&&!revealedWords.contains(entry.$1))Padding(padding:const EdgeInsets.only(bottom:8),
          child:OutlinedButton(onPressed:()=>setState(()=>revealedWords.add(entry.$1)),child:const Text('اكشف المعنى'))),
      ],
      if(u.words.isNotEmpty) OutlinedButton.icon(
        onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>SpeakingPage(unit:u,phrases:u.words))),
        icon:const Icon(Icons.mic_rounded),label:const Text('تدرّب على النطق')),
      nextTab(2,reading?'ابحث عن الدليل':'جرّب بنفسك'),
    ]);

  Widget mission() {
    final m=u.mission;
    return ListView(key:const PageStorageKey('mission'),padding:const EdgeInsets.fromLTRB(16,14,16,22),children:[
      panel(Column(crossAxisAlignment:CrossAxisAlignment.start, children:[
        badge(reading?'ابحث في النص':'قلها بالألمانية'),
        const SizedBox(height:12),
        Text(m.task,style:const TextStyle(fontSize:18,fontWeight:FontWeight.w700,height:1.55,color:Colors.white)),
        const SizedBox(height:10),
        Text(reading?'حدّد العبارة التي تستند إليها، ثم قارن اختيارك بالدليل.':'جرّب الإجابة بصوتك قبل فتح النموذج.',
          style:const TextStyle(fontSize:13,color:Color(0xffdcefea))),
      ]),color:navy),
      const SizedBox(height:10),
      OutlinedButton.icon(onPressed:()=>setState(()=>revealed=!revealed),
        icon:Icon(revealed?Icons.visibility_off_outlined:Icons.visibility_outlined),
        label:Text(revealed?'إخفاء الإجابة':reading?'اعرض الدليل':'اعرض نموذج الإجابة')),
      if(revealed)...[
        const SizedBox(height:7),lineCard(m.model,m.translation,accent:true),
        heading(reading?'كيف عرفت؟':'ما الفرق؟'),
        if(!reading)...[const SizedBox(height:8),lineCard(m.other,'')],
        const SizedBox(height:5),
        Text(m.why,style:const TextStyle(height:1.75)),
        const SizedBox(height:10),
        if(!reading)OutlinedButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(
          builder:(_)=>SpeakingPage(unit:u,phrases:[[m.model,m.translation]]))),
          icon:const Icon(Icons.mic_none_rounded),label:const Text('تدرّب على هذه الجملة')),
      ],
      if(reading)nextTab(0,'ارجع إلى النص'),
      const SizedBox(height:16),
      caption('${u.steps.length} تمارين · تحتاج إلى ${u.threshold} إجابات صحيحة لإكمال الجلسة.'),
    ]);
  }

  @override
  Widget build(BuildContext context) => Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),child:Builder(builder:themed));
  Widget themed(BuildContext context) => DefaultTabController(length:3,
    child:Scaffold(appBar:AppBar(
      title:Text(u.title,maxLines:2,style:const TextStyle(fontSize:17,fontWeight:FontWeight.w800)),
      actions:[IconButton(tooltip:'مساعدة في الدرس',onPressed:()=>openStudySupport(context,widget.l,u),icon:const Icon(Icons.help_outline)),Padding(padding:const EdgeInsetsDirectional.only(end:14),child:badge(u.level))],
      bottom:TabBar(labelColor:auroraAccent(context),unselectedLabelColor:auroraMuted(context),indicatorColor:auroraAccent(context),
        labelPadding:const EdgeInsets.symmetric(horizontal:3),tabs:[
          Tab(text:reading?'النص':dialogue?'الحوار':'الأمثلة'),
          Tab(text:reading?'المفردات':'الشرح'),
          Tab(text:reading?'دليل الفهم':'دورك'),
        ])),
      body:GlassBackdrop(child:SafeArea(bottom:false,child:TabBarView(children:[intro(),explanation(),mission()]))),
      bottomNavigationBar:SafeArea(top:false,child:Padding(padding:const EdgeInsets.fromLTRB(16,8,16,12),
        child:PrismAction(label:widget.l.draft(u)!=null?'استكمل التمارين':'ابدأ التمارين',onTap:start,icon:Icons.arrow_forward_rounded))),
    ));
}

void showReading(BuildContext context, Unit unit) {
  showModalBottomSheet<void>(context:context, isScrollControlled:true, useSafeArea:true, showDragHandle:true,
    builder:(ctx)=>FractionallySizedBox(heightFactor:.8,child:Column(children:[
      Padding(padding:const EdgeInsets.symmetric(horizontal:16),child:Row(children:[
        Expanded(child:heading(unit.title)),
        IconButton(onPressed:()=>Navigator.pop(ctx),tooltip:'إغلاق النص',icon:const Icon(Icons.close_rounded)),
      ])),
      Expanded(child:ListView(padding:const EdgeInsets.all(18),children:[
        for(final line in unit.readingLines) Padding(padding:const EdgeInsets.only(bottom:12),child:german(line,size:17)),
      ])),
    ])));
}

Widget usageExample(BuildContext context, String text) => Padding(
  padding:const EdgeInsets.only(top:8),
  child:Row(children:[
    Expanded(child:german(text,size:16)),
    IconButton(tooltip:'استمع إلى المثال',onPressed:()=>speak(context,text),
      icon:const Icon(Icons.volume_up_outlined,color:teal)),
  ]));
