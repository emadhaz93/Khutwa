part of 'main.dart';

// One image atlas, loaded once. Crop each panel in Flutter so source art keeps its print texture.
class SceneArt extends StatelessWidget {
  const SceneArt(this.index,{super.key});
  final int index;
  @override Widget build(BuildContext context)=>ExcludeSemantics(child:AspectRatio(aspectRatio:2.02,
    child:ClipRect(child:OverflowBox(alignment:Alignment(0,index-1.0),minHeight:0,maxHeight:double.infinity,
      child:Image.asset('assets/berlin.webp',fit:BoxFit.fitWidth,width:double.infinity,
       filterQuality:FilterQuality.medium,errorBuilder:(_,error,stack)=>const SizedBox.shrink())))));
}

class FocusSpace extends StatefulWidget{
  const FocusSpace({super.key,required this.store,this.initial,this.onExit});
  final Progress store;
  final Scene? initial;
  final VoidCallback? onExit;
  @override State<FocusSpace> createState()=>_FocusSpaceState();
}
class _FocusSpaceState extends State<FocusSpace> with WidgetsBindingObserver{
  Progress get store=>widget.store;
  late Scene scene;
  late int phase;
  late bool helped;
  int practiceHour=4;
  bool hint=false,wrong=false,correct=false,saving=false,reviewing=false,playing=false;
  int? selection;
  final chosen=<int>[];
  final readingOrder=<String,List<int>>{};
  final input=TextEditingController();
  final scroller=ScrollController();
  final feedbackKey=GlobalKey();
  FlutterTts? voice;
  int token=0;
  String? issue;
  List<Scene> get pages=>season(scene.level);
  @override void initState(){
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final start=store.initialScene(store.studyLevel);
    final due=store.dueToday(store.studyLevel);
    final unfinished=store.phaseOf(start)>0;
    scene=widget.initial??(!unfinished&&due.isNotEmpty?due.first:start);
    reviewing=widget.initial!=null?due.contains(scene):!unfinished&&due.isNotEmpty;
    phase=reviewing?2:store.phaseOf(scene);
    helped=store.hadHelp(scene);
  }
  @override void dispose(){
    WidgetsBinding.instance.removeObserver(this);stop();scroller.dispose();input.dispose();super.dispose();
  }
  @override void didChangeAppLifecycleState(AppLifecycleState state){
    if(state!=AppLifecycleState.resumed){stop();}else if(mounted){setState((){});}
  }
  void stop(){
    token++;playing=false;
    final t=voice;
    if(t!=null){unawaited(silence(t));}
  }
  Future<void> silence(FlutterTts t)async{try{await t.stop().timeout(const Duration(seconds:2));}catch(_){}}
  Future<void> hear(String words)async{
    if(playing){stop();setState((){});return;}
    final n=++token;
    setState(()=>playing=true);
    try{
      final t=voice??=FlutterTts();
      await t.setLanguage('de-DE').timeout(const Duration(seconds:3));
      await t.setSpeechRate(store.slow ? .32 : .45).timeout(const Duration(seconds:2));
      await t.awaitSpeakCompletion(true).timeout(const Duration(seconds:2));
      if(n!=token||!mounted)return;
      final r=await t.speak(words).timeout(const Duration(seconds:28));
      if(r==0||r==false)throw StateError('audio');
    }catch(_){
      if(mounted&&n==token)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذّر النطق. تحقّق من وجود صوت ألماني على جهازك. يمكنك متابعة القراءة.')));
    }finally{if(n==token&&mounted)setState(()=>playing=false);}
  }
  void reset(){
    input.clear();practiceHour=4;selection=null;hint=false;wrong=false;correct=false;issue=null;chosen.clear();
    if(scroller.hasClients)scroller.jumpTo(0);
  }
  void reveal(){
    WidgetsBinding.instance.addPostFrameCallback((_){
      final target=feedbackKey.currentContext;
      if(mounted&&target!=null)Scrollable.ensureVisible(target,duration:MediaQuery.disableAnimationsOf(context)?Duration.zero:const Duration(milliseconds:230),
          alignmentPolicy:ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
    });
  }
  Future<void> remember()async{
    try{await store.saveStep(scene,phase,helped);}catch(_){if(mounted)setState(()=>issue='تعذّر حفظ موضع القراءة.');}
  }
  void assist(){
    if(!helped){
      helped=true;
      if(phase<3)unawaited(remember());
    }
  }
  void chooseScene(Scene s,{bool recall=false}){
    stop();FocusScope.of(context).unfocus();
    setState((){
      reset();scene=s;reviewing=recall;phase=recall?2:store.phaseOf(s);helped=store.hadHelp(s);
    });
    unawaited(remember());
  }
  void go(int step){
    stop();FocusScope.of(context).unfocus();
    setState((){reset();phase=step;});
    unawaited(remember());
  }
  Future<void> contents()async{
    stop();setState((){});
    final result=await showModalBottomSheet<Object>(context:context,isScrollControlled:true,showDragHandle:true,
      builder:(_)=>Contents(store:store,scene:scene));
    if(!mounted)return;
    if(result is Scene){
      chooseScene(result,recall:store.dueToday(scene.level).contains(result));return;
    }
    if(result is! int)return;
    final dest=switch(result){
      5=>ReviewBook(store:store),
      6=>LanguageAtlas(store:store,level:scene.level),
      7=>const SourcesPage(),
      _=>DirectoryPage(page:result,store:store),
    };
    final back=await Navigator.push<Object>(context,MaterialPageRoute<Object>(builder:(_)=>dest));
    if(mounted&&back is Scene&&back.level==store.studyLevel)chooseScene(back,recall:store.dueToday(scene.level).contains(back));
  }
  void open(Widget page){
    stop();setState((){});pushPage(context,page);
  }
  void answer(int i){
    if(correct||saving)return;
    setState((){
      selection=i;correct=i==scene.correct;wrong=!correct;
      if(wrong)assist();
    });
    reveal();
  }
  void addPart(int i){
    if(correct||chosen.contains(i))return;
    setState((){
      if(i==chosen.length){
        chosen.add(i);wrong=false;correct=chosen.length==scene.blocks.length;
      }else{wrong=true;assist();}
    });
    if(correct||wrong)reveal();
  }
  Future<void> submit()async{
    if(saving||input.text.trim().isEmpty||phase!=2)return;
    FocusScope.of(context).unfocus();
    if(!scene.accepts(input.text)){
      setState((){wrong=true;assist();});reveal();return;
    }
    setState((){saving=true;issue=null;});stop();
    try{
      await store.finishScene(scene,!helped);
      if(mounted)setState((){reset();phase=3;});
    }catch(_){if(mounted)setState(()=>issue='تعذّر حفظ النتيجة. أعد المحاولة.');}
    finally{if(mounted)setState(()=>saving=false);}
  }
  @override Widget build(BuildContext context){
    final next=suggestedUnit(store,scene.level);
    return Scaffold(body:SafeArea(child:Column(children:[
      Masthead(store:store,exit:widget.onExit,menu:saving?(){}:contents,settings:(){stop();setState((){});readerSettings(context,store);}),
      Expanded(child:LayoutBuilder(builder:(context,box){
        final inset=box.maxWidth<360?17.0:24.0;
        return SingleChildScrollView(controller:scroller,child:ConstrainedBox(constraints:BoxConstraints(minHeight:box.maxHeight),
          child:Column(mainAxisAlignment:MainAxisAlignment.spaceBetween,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
              const Divider(),
              Padding(padding:EdgeInsets.fromLTRB(inset,17,inset,12),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
                Row(children:[
                  Expanded(child:Text(reviewing?'مراجعة من الذاكرة':'رسائل من برلين',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:15,color:accent))),
                  Text('${scene.level}    /    0${scene.panel+1}  —  03',textDirection:TextDirection.ltr,style:const TextStyle(fontSize:13,fontFamily:'NotoSans',fontWeight:FontWeight.bold,letterSpacing:1,color:accent)),
                ]),gap(8),
                Row(crossAxisAlignment:CrossAxisAlignment.center,children:[
                  Expanded(child:title(scene.title,size:22)),
                  if(!store.simple&&phase==0)...[const SizedBox(width:10),SizedBox(width:88,child:ClipRRect(borderRadius:BorderRadius.circular(8),child:SceneArt(scene.panel)))],
                ]),gap(12),
                Row(children:[for(int i=0;i<3;i++)Expanded(child:Container(height:4,margin:const EdgeInsets.symmetric(horizontal:2),decoration:BoxDecoration(color:i<=phase?accent:ruleColor,borderRadius:BorderRadius.circular(3))))]),
                gap(15),
                if(phase==0)listenPage()else if(phase==1)assemblePage()else if(phase==2)transferPage()else outcome(),
                if(issue!=null)...[gap(),Text(issue!,style:const TextStyle(color:rust))],
              ])),
            ]),
            Padding(padding:EdgeInsets.fromLTRB(inset,10,inset,8),child:Column(children:[
              const Divider(),gap(4),
              Wrap(alignment:WrapAlignment.spaceBetween,crossAxisAlignment:WrapCrossAlignment.center,spacing:14,children:[
                if(phase==1||phase==2)TextButton.icon(onPressed:saving?null:(){assist();go(phase-1);},icon:const Icon(Icons.replay_rounded,size:18),label:const Text('السابق')),
                if(phase==0||phase==3)TextButton.icon(key:const ValueKey('continue-study'),
                  onPressed:()=>open(AcademyBrief(unit:next,store:store)),icon:const Icon(Icons.menu_book_outlined,size:19),label:const Text('تابع المنهج')),
                TextButton.icon(key:const ValueKey('scene-source'),onPressed:sources,icon:const Icon(Icons.bookmark_border_rounded,size:19),label:const Text('مرجع الدرس')),
              ]),
            ])),
          ])));
      })),
    ])));
  }
  void sources(){
    stop();setState((){});
    showModalBottomSheet<void>(context:context,isScrollControlled:true,showDragHandle:true,builder:(c)=>SafeArea(child:SingleChildScrollView(
      padding:const EdgeInsets.fromLTRB(24,0,24,28),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        title('مرجع المشهد',size:23),gap(5),small('الحوار والتمرين من كتابة خطوة. للاطّلاع على النقطة اللغوية، افتح المرجع التالي.'),
        gap(),SourceLink(scene.source),if(scene.level=='A1'&&scene.source!=wordList)const SourceLink(wordList),
        const Divider(),TextButton(onPressed:(){Navigator.pop(c);open(const SourcesPage());},child:const Text('كل المراجع وطريقة التعلّم')),
      ]))));
  }
  Widget sound(String words)=>Semantics(button:true,label:playing?'إيقاف الصوت':'استمع إلى الجملة الألمانية',
    child:OutlinedButton.icon(key:const ValueKey('hear'),onPressed:()=>hear(words),
      icon:Icon(playing?Icons.stop_rounded:Icons.volume_up_outlined),
      label:Text(playing?'إيقاف الصوت':'استمع إلى الجملة · ${store.slow?'ببطء':'سرعة عادية'}')));
  Widget quote(String before,String key,String after){
    final length=before.length+key.length+after.length;
    return Text.rich(TextSpan(children:[
      TextSpan(text:before),
      TextSpan(text:key,style:const TextStyle(color:accent,decoration:TextDecoration.underline,decorationColor:marker,decorationThickness:1.5)),
      TextSpan(text:after),
    ]),textDirection:TextDirection.ltr,textAlign:TextAlign.left,
      style:TextStyle(fontFamily:'NotoSans',fontWeight:FontWeight.w600,color:ink,fontSize:length<33?26:length<60?23:20,height:1.5,letterSpacing:0));
  }
  Widget listenPage(){
    final s=scene;
    final short=s.answers.every((v)=>v.length<=7)&&MediaQuery.textScalerOf(context).scale(1)<1.28&&MediaQuery.sizeOf(context).width>=340;
    final order=readingOrder.putIfAbsent(s.id,()=>s.id=='A1-1'?[0,1,2]:([0,1,2]..shuffle()));
    Widget choice(int i){
      final picked=selection==i;
      final color=picked?(correct?positive:rust):ink;
      return Semantics(button:true,selected:picked,child:Material(color:picked?(correct?const Color(0xffdaf2e8):const Color(0xffffe6dc)):Colors.transparent,
        child:InkWell(key:ValueKey('answer-$i'),onTap:correct?null:()=>answer(i),child:Container(alignment:short?Alignment.center:AlignmentDirectional.centerStart,
          constraints:BoxConstraints(minHeight:short?53:51),padding:const EdgeInsets.symmetric(vertical:10,horizontal:8),
          child:Text(s.answers[i],textDirection:hasArabic(s.answers[i])?TextDirection.rtl:TextDirection.ltr,
            style:TextStyle(fontFamily:hasArabic(s.answers[i])?'NotoSansArabic':'NotoSans',fontSize:short?21:17,color:color,fontWeight:FontWeight.w700))))));
    }
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Semantics(button:true,hint:'اضغط لإظهار الترجمة',child:InkWell(key:const ValueKey('show-meaning'),onTap:toggleHint,
        child:Padding(padding:const EdgeInsets.only(bottom:7),child:quote(s.before,s.focus,s.after)))),
      if(hint)...[gap(7),Text(s.meaning),gap(7)],
      gap(8),sound(s.sentence),gap(14),title(s.prompt,size:17),gap(10),
      DecoratedBox(decoration:const BoxDecoration(border:Border.symmetric(horizontal:BorderSide(color:ink,width:1.3))),
        child:short?Directionality(textDirection:TextDirection.ltr,child:Row(children:[
          for(int i=0;i<3;i++)...[if(i>0)const SizedBox(height:34,child:VerticalDivider(width:1,color:ruleColor)),Expanded(child:choice(order[i]))],
        ])):Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[for(int i=0;i<3;i++)...[if(i>0)const Divider(),choice(order[i])]])),
      if(!correct&&!wrong)...[gap(8),Align(alignment:Alignment.centerRight,child:TextButton.icon(onPressed:toggleHint,icon:const Icon(Icons.translate_rounded,size:20),
        label:Text(hint?'أخفِ الترجمة':'أظهر الترجمة')))],
      if(wrong||correct)feedback(correct?'فهمت الرسالة':'جرّب مرة أخرى',wrong&&s.id=='A1-1'?'${selection==0?'14:30 تعني halb drei':'16:30 تعني halb fünf'}. ${s.why}':s.why,
        correct?FilledButton(key:const ValueKey('to-reply'),onPressed:()=>go(1),child:const Text('ركّب ردّك')):null),
    ]);
  }
  void toggleHint()=>setState((){hint=!hint;if(hint&&!correct)assist();});
  Widget feedback(String label,String body,Widget? next)=>Semantics(liveRegion:true,child:Column(key:feedbackKey,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    gap(16),Text(label,style:TextStyle(fontWeight:FontWeight.bold,fontSize:18,color:wrong?rust:positive)),gap(5),Text(body),
    if(next!=null)...[gap(16),next],gap(8),
  ]));
  Widget assemblePage(){
    final s=scene;
    final order=readingOrder.putIfAbsent('parts-'+s.id,()=>[0,1,2,3]..shuffle());
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      over('٢ من ٣  ·  دورك في الحوار'),gap(12),title(s.replyArabic,size:21),gap(6),
      small('اختر أجزاء الردّ بالترتيب من اليسار. اضغط على الجزء الأخير للتراجع.'),
      gap(18),Container(constraints:const BoxConstraints(minHeight:94),
        decoration:const BoxDecoration(border:Border(bottom:BorderSide(color:marker,width:2))),
        padding:const EdgeInsets.only(bottom:12),alignment:Alignment.bottomLeft,
        child:InkWell(onTap:chosen.isEmpty?null:()=>setState((){chosen.removeLast();correct=false;wrong=false;}),
          child:Text(chosen.isEmpty?'…':chosen.map((i)=>s.blocks[i]).join(' '),textDirection:TextDirection.ltr,
           style:const TextStyle(fontFamily:'NotoSerif',fontSize:26,height:1.45,color:ink,fontWeight:FontWeight.bold)))),
      gap(22),Directionality(textDirection:TextDirection.ltr,child:Wrap(spacing:9,runSpacing:10,children:[
        for(final i in order)if(!chosen.contains(i))OutlinedButton(key:ValueKey('piece-$i'),onPressed:()=>addPart(i),
          style:OutlinedButton.styleFrom(backgroundColor:tint,side:BorderSide.none,padding:const EdgeInsets.symmetric(horizontal:15,vertical:10)),
          child:Text(s.blocks[i],style:const TextStyle(fontSize:18,fontFamily:'NotoSans',color:accent))),
      ])),
      if(!correct)...[gap(14),Align(alignment:Alignment.centerRight,child:TextButton.icon(
        onPressed:(){assist();addPart(chosen.length);},icon:const Icon(Icons.lightbulb_outline),label:const Text('ساعدني بجزء')))],
      if(correct)sound(s.reply),
      if(correct||wrong)feedback(correct?'صار ردّك جاهزًا':'جرّب ترتيبًا آخر',correct?s.rule:chosen.isEmpty?'ابحث عن بداية الجملة. راقب الحرف الكبير وعلامة الترقيم.':'احتفظنا بما رتّبته. اقرأ البداية، ثم جرّب الجزء الذي يُكمل المعنى.',
        correct?FilledButton(key:const ValueKey('to-recall'),onPressed:()=>go(2),child:const Text('جرّبها في موقف جديد')):null),
    ]);
  }
  Widget transferPage(){
    final s=scene;
    final halves=s.gapText.split('…');
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      over(reviewing?'من دون الرجوع إلى النص':'٣ من ٣  ·  من الذاكرة'),gap(15),title(s.transfer,size:20),gap(22),
      quote(halves.first,hint?s.keys.first:'____',halves.last),gap(23),
      TextField(key:const ValueKey('recall-input'),controller:input,textDirection:TextDirection.ltr,enabled:!saving,
        autocorrect:false,enableSuggestions:false,textInputAction:TextInputAction.done,onSubmitted:(_)=>submit(),
        style:const TextStyle(fontFamily:'NotoSans',color:ink,fontSize:19),
        onChanged:(_)=>setState(()=>wrong=false),decoration:const InputDecoration(hintText:'Auf Deutsch …',hintTextDirection:TextDirection.ltr)),
      gap(12),FilledButton(key:const ValueKey('check-recall'),onPressed:saving||input.text.trim().isEmpty?null:submit,child:const Text('تحقّق من الكلمة')),
      if(wrong)feedback('جرّب صيغة أخرى',s.rule,null),
      gap(8),TextButton.icon(onPressed:()=>setState((){assist();hint=!hint;}),icon:const Icon(Icons.visibility_outlined),label:Text(hint?'أخفِ الحل':'أظهر الحل وتدرّب عليه')),
      if(hint)...[sound(s.fill(s.keys.first)),Text(s.rule)],
    ]);
  }
  Widget clockLab(){
    const numbers=['eins','zwei','drei','vier','fünf','sechs','sieben','acht','neun','zehn','elf','zwölf'];
    void move(int offset){stop();setState(()=>practiceHour+=offset);}
    final phrase='halb ${numbers[practiceHour]}';
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      const Divider(),gap(11),over('غيّر الموعد واسمع الفرق'),gap(5),
      Directionality(textDirection:TextDirection.ltr,child:Row(children:[
        IconButton(key:const ValueKey('earlier'),tooltip:'قبل ساعة',onPressed:practiceHour>1?()=>move(-1):null,icon:const Icon(Icons.remove_circle_outline)),
        Expanded(child:Semantics(liveRegion:true,child:InkWell(onTap:()=>hear('Wir treffen uns um $phrase.'),child:Column(children:[
          Text('${12+practiceHour}:30',style:const TextStyle(fontSize:21,fontFamily:'NotoSans',fontWeight:FontWeight.bold,color:ink)),
          Text(phrase,textAlign:TextAlign.center,style:const TextStyle(fontSize:21,fontFamily:'NotoSerif',fontWeight:FontWeight.bold,color:accent)),
        ])))),
        IconButton(key:const ValueKey('later'),tooltip:'بعد ساعة',onPressed:practiceHour<11?()=>move(1):null,icon:const Icon(Icons.add_circle_outline)),
      ])),
      TextButton.icon(onPressed:()=>hear('Wir treffen uns um $phrase.'),icon:Icon(playing?Icons.stop_rounded:Icons.volume_up_outlined),label:Text(playing?'أوقف النطق':'اسمع الموعد الجديد')),
      const Divider(),
    ]);
  }
  Widget outcome(){
    final s=scene;
    final due=store.dueToday(s.level);
    final left=pages.where((e)=>store.recall(e)==null).toList();
    final next=due.firstOrNull??left.firstOrNull;
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      over(next==null?'أكملت مشاهد هذا المستوى':'أكملت المشهد'),gap(10),
      quote(s.gapText.split('…').first,s.keys.first,s.gapText.endsWith('…')?'.':s.gapText.split('…').last),
      gap(10),Text(s.rule),gap(12),small(reviewDate(store,s)),gap(17),
      if(next!=null)FilledButton(key:const ValueKey('next-scene'),onPressed:()=>chooseScene(next,recall:due.isNotEmpty),
        child:Text(due.isNotEmpty?'راجع ${next.title}':'التالي · ${next.title}'))
      else FilledButton(onPressed:()=>open(AcademyBrief(unit:suggestedUnit(store,s.level),store:store)),child:const Text('طبّق ما تعلّمت في المنهج')),
      if(s.id=='A1-1')...[gap(15),clockLab()],gap(7),TextButton.icon(onPressed:()=>open(VoiceStudio(level:s.level,customPhrases:s.phrases)),icon:const Icon(Icons.mic_none_rounded),label:const Text('جرّب الجمل بصوتك')),
    ]);
  }
}
class SpeechInk extends CustomPainter{
  const SpeechInk(this.line,this.active);
  final String line;final bool active;
  @override void paint(Canvas c,Size s){
    final n=(s.width/5).floor();
    final p=Paint()..strokeWidth=2.7..strokeCap=StrokeCap.round;
    for(var i=0;i<n;i++){
      final unit=line.codeUnitAt(i*line.length~/n);
      final h=unit==32?1.6:(3+(unit*7+i*13)%14).toDouble();
      p.color=active?marker:accent;
      c.drawLine(Offset(3+i*5.0,s.height*.5-h),Offset(3+i*5.0,s.height*.5+h),p);
    }
  }
  @override bool shouldRepaint(SpeechInk old)=>old.line!=line||old.active!=active;
}
