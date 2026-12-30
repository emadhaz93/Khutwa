part of 'main.dart';

class LinaLaunchGreeting extends StatefulWidget{
  const LinaLaunchGreeting({super.key,required this.child,this.duration=const Duration(milliseconds:2200),this.playVideo=true});
  final Widget child;
  final Duration duration;
  final bool playVideo;
  @override State<LinaLaunchGreeting> createState()=>_LinaLaunchGreetingState();
}
class _LinaLaunchGreetingState extends State<LinaLaunchGreeting> with WidgetsBindingObserver{
  Timer? timer;
  VideoPlayerController? video;
  bool ready=false,videoReady=false,started=false;
  @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);}
  @override void didChangeDependencies(){
    super.didChangeDependencies();
    if(started)return;
    started=true;
    if(!widget.playVideo||MediaQuery.disableAnimationsOf(context)){
      timer=Timer(widget.duration,finish);
    }else{
      // A broken or slow media engine cannot prevent access to learning.
      timer=Timer(const Duration(seconds:6),finish);
      unawaited(startVideo());
    }
  }
  Future<void> startVideo()async{
    final controller=VideoPlayerController.asset('assets/video/welcome.mp4');
    video=controller;
    try{
      await controller.initialize();
      if(!mounted||ready)return;
      await controller.setVolume(0);
      if(!mounted||ready)return;
      controller.addListener(onVideo);
      setState(()=>videoReady=true);
      await controller.play();
    }catch(_){
      if(!mounted||ready)return;
      setState(()=>videoReady=false);
      timer?.cancel();
      timer=Timer(widget.duration,finish);
    }
  }
  void onVideo(){
    final value=video?.value;
    if(value==null||ready)return;
    if(value.hasError||(value.isInitialized&&value.duration>Duration.zero&&value.position>=value.duration))finish();
  }
  void finish(){
    timer?.cancel();
    if(!mounted||ready)return;
    final controller=video;
    controller?.removeListener(onVideo);
    video=null;
    setState(()=>ready=true);
    if(controller!=null)unawaited(controller.dispose().catchError((Object _){}));
  }
  @override void didChangeAppLifecycleState(AppLifecycleState state){
    if(state==AppLifecycleState.paused||state==AppLifecycleState.detached)finish();
  }
  @override void dispose(){
    WidgetsBinding.instance.removeObserver(this);
    timer?.cancel();
    video?.removeListener(onVideo);
    final controller=video;
    video=null;
    if(controller!=null)unawaited(controller.dispose().catchError((Object _){}));
    super.dispose();
  }
  Widget staticGreeting()=>Column(mainAxisSize:MainAxisSize.min,children:[
    brandLogo(size:112),const SizedBox(height:18),
    const Text('Khutwa Lina',textDirection:TextDirection.ltr,textAlign:TextAlign.center,style:TextStyle(color:Colors.white,fontSize:32,fontWeight:FontWeight.w800)),
    const SizedBox(height:8),const Text('Learn. Play. Connect.',textDirection:TextDirection.ltr,textAlign:TextAlign.center,style:TextStyle(color:Color(0xfff9d48d),fontSize:18,fontWeight:FontWeight.w700)),
    const SizedBox(height:10),const Text('أهلًا بك في عالم لينا! تعلّم الألمانية والعب وتقدّم خطوة كل يوم.',textAlign:TextAlign.center,style:TextStyle(color:Color(0xffe3d8f8),fontSize:16)),
  ]);
  @override Widget build(BuildContext context)=>ready?widget.child:Scaffold(
    backgroundColor:const Color(0xff211a35),
    body:SafeArea(child:Column(children:[
      Expanded(child:Center(child:videoReady&&video!=null?
        Semantics(label:'Khutwa Lina · أهلًا بك في عالم لينا',image:true,child:AspectRatio(aspectRatio:9/16,child:VideoPlayer(video!))):
        SingleChildScrollView(padding:const EdgeInsets.all(20),child:staticGreeting()))),
      Padding(padding:const EdgeInsets.only(bottom:12),child:TextButton(
        onPressed:finish,child:const Text('متابعة',style:TextStyle(color:Colors.white)))),
    ])),
  );
}

class MemoryWord{
  const MemoryWord(this.de,this.ar);
  final String de,ar;
}
List<MemoryWord> memoryWords(Learning l,String level){
  final de=<String>{},ar=<String>{},out=<MemoryWord>[];
  for(final u in l.forLevel(level)){
    for(final p in u.words){
      if(p.length<2||p[0].trim().isEmpty||p[1].trim().isEmpty)continue;
      final a=Exercise.normalize(p[0]),b=Exercise.normalize(p[1]);
      if(de.contains(a)||ar.contains(b))continue;
      de.add(a);ar.add(b);out.add(MemoryWord(p[0],p[1]));
    }
  }
  return out;
}
List<MemoryWord> memoryRound(List<MemoryWord> pool,int round){
  if(pool.isEmpty)return [];
  final start=(round*6)%pool.length;
  return List.generate(pool.length<6?pool.length:6,(i)=>pool[(start+i)%pool.length]);
}
String memoryBestKey(String level)=>'studio.memory.best.v1.$level';
int? memoryBest(Learning l,String level)=>l.prefs.getInt(memoryBestKey(level));
Future<void> saveMemoryBest(Learning l,String level,int correct,int total,int seconds)async{
  if(total!=6||correct!=total||seconds<=0)return;
  final prev=memoryBest(l,level);
  if(prev==null||seconds<prev){if(!await l.prefs.setInt(memoryBestKey(level),seconds))throw StateError('save failed');}
}
class AcademyGameCity extends StatelessWidget{
  const AcademyGameCity({super.key,required this.l});
  final Learning l;
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),l.prefs.getBool(nightPreference)??true),child:Builder(builder:(context)=>Scaffold(
    appBar:AppBar(title:const Text('Lina Game City')),
    body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
      LinaCoach(title:'أهلًا بمدينة الألعاب!',message:'اختر منطقة تدريب ممتعة. السرعة اختيارية، والدقة أهم. يمكنك التوقف أو العودة متى أردت.',mood:'cheer'),
      const SizedBox(height:12),
      for(final zone in <(String,String,IconData,Color,Widget)>[
        ('Lina Time Machine','غيّر خط الزمن بالجمل الألمانية وأصلح أحداث القصة',Icons.history_rounded,const Color(0xffb5b2f4),AcademyTimeHub(l:l)),
        ('Lina Passport','جواز إنجازاتك الحقيقي من الدروس والألعاب',Icons.badge_outlined,const Color(0xfff5d486),AcademyPassport(l:l)),
        ('عِش في ألمانيا','مهمات واقعية متعددة الخطوات مع وثائق ورسائل ألمانية',Icons.map_outlined,const Color(0xffa8c8fb),AcademyLifeHub(l:l,detective:false)),
        ('المحقق الألماني','اقرأ الأدلة واستنتج الحل دون تخمين',Icons.search_rounded,const Color(0xfff5d486),AcademyLifeHub(l:l,detective:true)),
        ('توصيات لينا','تدريب شخصي مبني على أخطائك المسجلة',Icons.auto_awesome_outlined,const Color(0xffb5b2f4),AcademyLifeCoach(l:l)),
        ('Lina Home','زيّن منزلك بعملات الإنجاز المكتسبة من الدراسة',Icons.home_outlined,const Color(0xffa9d9b4),AcademyLinaHome(l:l)),
        ('Lina Championship','بطولة أسبوعية شخصية · عشرة أسئلة وكأس إنجاز',Icons.emoji_events_outlined,const Color(0xfff5d486),AcademyWeeklyCup(l:l)),
        ('Lina TV','قصص ألمانية تفاعلية تتغير أحداثها باختياراتك',Icons.movie_outlined,const Color(0xffe6b1d8),AcademyInteractiveStories(l:l)),
        ('Lina Grammar Doctor','صحّح الجمل الألمانية واكتشف القاعدة',Icons.healing_outlined,const Color(0xffa9d9b4),AcademyGrammarDoctor(l:l)),
        ('Lina Diary','دفتر يوميات خاص للتعبير بالألمانية',Icons.book_outlined,const Color(0xffe6b1d8),AcademyDiary(l:l)),
        ('Lina Radio','حلقات قصيرة حسب المستوى وتسجيلات بشرية مع النص والفهم',Icons.radio_outlined,const Color(0xffa8c8fb),AcademyRadioHub(l:l)),
        ('Lina Driving','مصطلحات المركبات واللافتات والمواقف اللغوية',Icons.directions_car_outlined,const Color(0xfff5d486),AcademyDrivingHub(l:l)),
        ('Lina Career','تدريبات مهنية ولغة العمل في 10 مسارات',Icons.work_outline,const Color(0xffa9d9b4),AcademyModuleHub(l:l,exam:false)),
        ('Lina Crossword','كلمات ألمانية متقاطعة · تلميحات عربية وكتابة في الشبكة',Icons.grid_on,const Color(0xffb5b2f4),AcademyCrosswordHub(l:l)),
        ('Lina Escape Room','افتح الأبواب بحل ألغاز ألمانية متسلسلة',Icons.lock_open_rounded,const Color(0xfff5d486),AcademyEscapeHub(l:l)),
        ('Lina Writer','تدرّب على كتابة المراسلات ثم قارن بالنموذج',Icons.mail_outline,const Color(0xffa9d9b4),AcademyWriterHub(l:l)),
        ('Lina Typing','اكتب الكلمات والجمل بلوحة المفاتيح · نسخ وإكمال واسترجاع',Icons.keyboard_outlined,const Color(0xffa8c8fb),AcademyTypingHub(l:l)),
        ('Lina Brain','بطاقات مقلوبة لتقوية استرجاع مواقع الكلمات ومعانيها',Icons.grid_view_rounded,const Color(0xffb5b2f4),AcademyBrainGame(l:l)),
        ('Lina Battle','منافسة لاعبين على نفس الهاتف · دون حسابات أو إنترنت',Icons.emoji_events_outlined,const Color(0xfff5d486),AcademyLocalBattle(l:l)),
        ('سباق الذاكرة','اختبر سرعتك دون عدّ تنازلي، وحاول تحسين رقمك الشخصي',Icons.speed_rounded,const Color(0xfff5d486),AcademyMemoryGame(l:l,initialTimed:true)),
        ('حديقة الذاكرة','احفظ 6 كلمات من مستواك ثم استرجع معانيها',Icons.psychology_outlined,const Color(0xffb5b2f4),AcademyMemoryGame(l:l)),
        ('مختبر الاسترجاع','استرجع الكلمة الألمانية كتابةً من معناها',Icons.edit_note_rounded,const Color(0xfff5d486),AcademyRecallGame(l:l)),
        ('برج الجمل','كوّن جملًا صحيحة من A1 إلى C2',Icons.extension_outlined,const Color(0xff8ddbd7),AcademyGamesHub(l:l)),
        ('سوق المفردات','طابق الكلمات وترجمها',Icons.storefront_outlined,const Color(0xfff3b686),AcademyMatchHub(l:l)),
        ('معرض الصور','تعرّف على الأشياء وأدوات التعريف',Icons.image_outlined,const Color(0xffe6b1d8),AcademyPicturePage(l:l,practice:true)),
        ('ساحة المغامرات','تحديات المحادثة في مدينة لينا',Icons.location_city_rounded,const Color(0xffa8c8fb),WorldPage(l:l)),
        ('تحدّي اليوم','خمسة أسئلة من المنهج',Icons.bolt_outlined,const Color(0xfff5d486),DailyHub(l:l)),
        ('منارة التركيز','إشعار يومي اختياري بسؤال قصير',Icons.notifications_none,const Color(0xffa9d9b4),const AcademyFocusSettings()),
      ])Padding(padding:const EdgeInsets.only(bottom:10),child:GlassPanel(child:ListTile(
        contentPadding:EdgeInsets.zero,leading:SizedBox(width:62,height:62,child:CustomPaint(painter:_BuildingPainter(zone.$4),child:Icon(zone.$3,color:ink,size:30))),
        title:Text(zone.$1),subtitle:caption(zone.$2),trailing:const Icon(Icons.chevron_left),
        onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>zone.$5)),
      ))),
    ])),
  )));
}

class AcademyMemoryGame extends StatefulWidget{
  const AcademyMemoryGame({super.key,required this.l,this.initialTimed=false});
  final Learning l;
  final bool initialTimed;
  @override State<AcademyMemoryGame> createState()=>_AcademyMemoryGameState();
}
class _AcademyMemoryGameState extends State<AcademyMemoryGame> with WidgetsBindingObserver{
  late String level=widget.l.level;
  late List<MemoryWord> pool=memoryWords(widget.l,level);
  late List<MemoryWord> cards=memoryRound(pool,0);
  int round=0,at=0,score=0,stage=0,seconds=0;
  late bool timed=widget.initialTimed;
  bool busy=false;
  bool? right;
  String error='';
  final watch=Stopwatch();
  @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);}
  @override void dispose(){watch.stop();WidgetsBinding.instance.removeObserver(this);super.dispose();}
  @override void didChangeAppLifecycleState(AppLifecycleState state){
    if(state==AppLifecycleState.resumed&&stage==1&&timed&&right==null)watch.start();
    else if(state!=AppLifecycleState.resumed)watch.stop();
  }
  void restart({String? nextLevel,bool newRound=false}){
    watch.stop();watch.reset();
    setState((){if(nextLevel!=null){level=nextLevel;pool=memoryWords(widget.l,level);round=0;}else if(newRound){round++;}
      cards=memoryRound(pool,round);at=0;score=0;stage=0;right=null;error='';seconds=0;});
  }
  void start(){watch.reset();if(timed)watch.start();setState(()=>stage=1);}
  List<MemoryWord> get options{
    final result=<MemoryWord>[cards[at]];
    for(int j=1;j<cards.length&&result.length<4;j++){result.add(cards[(at+j)%cards.length]);}
    final shift=(at+round+1)%result.length;
    return [...result.skip(shift),...result.take(shift)];
  }
  void choose(MemoryWord w){if(right!=null||busy)return;watch.stop();setState((){right=w==cards[at];if(right!)score++;});}
  Future<void> next()async{
    if(right==null||busy)return;
    if(at+1<cards.length){setState((){at++;right=null;});if(timed)watch.start();return;}
    seconds=(watch.elapsedMilliseconds/1000).ceil();
    setState(()=>busy=true);
    try{if(timed)await saveMemoryBest(widget.l,level,score,cards.length,seconds);}
    catch(_){if(mounted)setState(()=>error='تعذّر حفظ الرقم الشخصي.');}
    if(mounted)setState((){busy=false;stage=2;});
  }
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),child:Builder(builder:(context)=>Scaffold(
    appBar:AppBar(title:Text(widget.initialTimed?'سباق الذاكرة':'حديقة الذاكرة')),
    body:GlassBackdrop(child:ListView(key:ValueKey('$stage-$at'),padding:const EdgeInsets.all(16),children:[
      if(stage==0)...[
        LinaCoach(title:'لاحظ ثم استرجع',message:'ادرس الكلمات دون حد زمني. بعد ذلك اختر معناها من الذاكرة. يمكنك اختيار قياس سرعة الإجابات دون عدّ تنازلي.',mood:'welcome'),
        Wrap(spacing:6,children:[for(final v in Learning.levels)ChoiceChip(label:Text(v),selected:level==v,onSelected:(_)=>restart(nextLevel:v))]),
        SwitchListTile(title:const Text('قياس سرعة الإجابة (اختياري)'),value:timed,onChanged:(v)=>setState(()=>timed=v)),
        if(memoryBest(widget.l,level) case final best?)caption('أفضل وقت شخصي لجولة صحيحة بالكامل: $best ثانية'),
        for(final w in cards)Padding(padding:const EdgeInsets.only(bottom:6),child:GlassPanel(child:Row(children:[
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[german(w.de,size:18),Text(w.ar)])),
          IconButton(onPressed:()=>speak(context,w.de),icon:const Icon(Icons.volume_up_outlined)),
        ]))),
        if(cards.length<2)const Text('لا تتوفر كلمات كافية لهذا المستوى.'),
        PrismAction(label:'ابدأ الاسترجاع',onTap:cards.length<2?null:start,icon:Icons.play_arrow_rounded),
      ]else if(stage==1)...[
        Row(children:[Expanded(child:progress(at/cards.length)),const SizedBox(width:8),PrismRatio(done:at+1,total:cards.length)]),
        const SizedBox(height:12),GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          heading('ما معنى الكلمة؟'),german(cards[at].de,size:24),const SizedBox(height:12),
          for(final w in options)Padding(padding:const EdgeInsets.only(bottom:8),child:OutlinedButton(onPressed:right!=null?null:()=>choose(w),child:Text(w.ar))),
          if(right!=null)...[heading(right!?'أحسنت!':'راجع المعنى'),Text(cards[at].ar)],
        ])),
        const SizedBox(height:8),if(right!=null)PrismAction(label:at+1==cards.length?'النتيجة':'الكلمة التالية',onTap:busy?null:next,icon:Icons.arrow_forward_rounded),
      ]else...[
        LinaCoach(title:'أكملت جولة الذاكرة',message:'استرجعت $score من ${cards.length} كلمات بصورة صحيحة.',mood:'cheer'),
        if(timed)caption('زمن الإجابات: $seconds ثانية، دون وقت الشرح أو مراجعة النتائج.'),
        if(error.isNotEmpty)Text(error),
        const SizedBox(height:12),
        for(final w in cards)Padding(padding:const EdgeInsets.only(bottom:6),child:GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[german(w.de),Text(w.ar)]))),
        PrismAction(label:'جولة بكلمات أخرى',onTap:()=>restart(newRound:true),icon:Icons.refresh),
        TextButton(onPressed:()=>restart(),child:const Text('أعد دراسة المجموعة نفسها')),
      ],
      const SizedBox(height:8),caption('هذه لعبة استرجاع محلية، وليست اختبار ذكاء أو شهادة مستوى. لا تُخصم نقاط عند الخطأ.'),
    ])),
  )));
}

class AcademyFocusSettings extends StatefulWidget{
  const AcademyFocusSettings({super.key});
  @override State<AcademyFocusSettings> createState()=>_AcademyFocusSettingsState();
}
class _AcademyFocusSettingsState extends State<AcademyFocusSettings>{
  static const channel=MethodChannel('khutwa/focus');
  bool enabled=false,loading=true;
  String status='';
  @override void initState(){super.initState();load();}
  Future<void> load()async{
    try{final value=await channel.invokeMethod<bool>('status')??false;if(mounted)setState(()=>enabled=value);}
    catch(_){if(mounted)setState(()=>status='الإشعارات غير متاحة على هذا الجهاز.');}
    finally{if(mounted)setState(()=>loading=false);}
  }
  Future<void> toggle(bool v)async{
    setState((){loading=true;status='';});
    try{final value=await channel.invokeMethod<bool>(v?'enable':'disable')??false;if(mounted)setState((){enabled=value;status=v&&!value?'لم يُمنح إذن الإشعارات. يمكنك تفعيله من إعدادات Android.':'';});}
    catch(_){if(mounted)setState(()=>status='تعذّر تغيير الإعداد.');}
    finally{if(mounted)setState(()=>loading=false);}
  }
  Future<void> preview()async{
    if(!enabled||loading)return;
    setState((){loading=true;status='';});
    try{final shown=await channel.invokeMethod<bool>('preview')??false;
      if(mounted)setState(()=>status=shown?'أرسلنا سؤالًا تجريبيًا. اسحب لوحة الإشعارات من أعلى الهاتف للإجابة.':'تعذّر عرض الإشعار. تحقق من إذن Android.');
    }catch(_){if(mounted)setState(()=>status='تعذّر عرض السؤال التجريبي.');}
    finally{if(mounted)setState(()=>loading=false);}
  }
  Future<void> focusOptions()async{
    if(loading)return;
    setState(()=>loading=true);
    try{
      final config=await channel.invokeMapMethod<String,int>('settings')??{};
      if(!mounted)return;
      final hour=(config['hour']??19).clamp(0,23).toInt();
      final minute=(config['minute']??0).clamp(0,59).toInt();
      final count=config['answered']??0;
      final correct=config['correct']??0;
      final result=await showDialog<int>(context:context,builder:(ctx)=>AlertDialog(
        title:const Text('وقت التركيز ونتائجك'),
        content:Column(mainAxisSize:MainAxisSize.min,children:[
          Text('أجبت عن $count سؤالًا يوميًا · $correct صحيحة'),
          const SizedBox(height:12),
          Text('وقت الإشعار الحالي: ${hour.toString().padLeft(2,'0')}:${minute.toString().padLeft(2,'0')}'),
          const SizedBox(height:8),
          TextButton(onPressed:()async{
            final time=await showTimePicker(context:ctx,initialTime:TimeOfDay(hour:hour,minute:minute));
            if(time!=null&&ctx.mounted)Navigator.pop(ctx,time.hour*60+time.minute);
          },child:const Text('اختر وقتًا مناسبًا')),
        ]),
        actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('إغلاق'))],
      ));
      if(!mounted)return;
      if(result!=null){
        final saved=await channel.invokeMethod<bool>('setTime',{'hour':result~/60,'minute':result%60})??false;
        if(mounted)setState(()=>status=saved?'تم حفظ وقت السؤال اليومي.':'تعذّر حفظ الوقت.');
      }
    }catch(_){if(mounted)setState(()=>status='تعذّر قراءة إعدادات التركيز.');}
    finally{if(mounted)setState(()=>loading=false);}
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('سؤال التركيز اليومي')),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
    LinaCoach(title:'لحظة قصيرة للتعلّم',message:'عند تفعيل الخيار، يظهر سؤال ألماني قصير مرة يوميًا في الوقت الذي تختاره (السابعة مساءً افتراضيًا). اختر الإجابة من الإشعار نفسه، ثم اقرأ التصحيح.',mood:'welcome'),
    const SizedBox(height:12),
    GlassPanel(child:SwitchListTile(title:const Text('تفعيل السؤال اليومي'),subtitle:caption('إيقافه متاح في أي وقت'),value:enabled,onChanged:loading?null:toggle)),
    const SizedBox(height:10),
    PrismAction(label:'جرّب إشعارًا الآن',onTap:enabled&&!loading?preview:null,icon:Icons.notifications_active_outlined),
    TextButton.icon(onPressed:loading?null:focusOptions,icon:const Icon(Icons.schedule),label:const Text('وقت التركيز ونتائجي')),
    if(loading)const LinearProgressIndicator(),
    if(status.isNotEmpty)Text(status),
    const SizedBox(height:8),caption('قد يؤخر Android الإشعار لتوفير البطارية. لا يحتاج إلى الإنترنت، ولا يرسل إجاباتك إلى الخادم. لا توجد عقوبة على تجاهل السؤال.'),
  ])));
}

String recallWordId(String level,MemoryWord word)=>'$level:${word.de}';
bool acceptsMemoryWord(MemoryWord word,String input)=>Exercise({'kind':'write','q':word.ar,'answer':word.de,'why':''}).accepts(input);
List<MemoryWord> recallQueue(Learning l,String level){
  final pool=memoryWords(l,level);
  return [
    ...pool.where((w)=>academyLastAnswer(l,'memory_recall',recallWordId(level,w))==false),
    ...pool.where((w)=>academyLastAnswer(l,'memory_recall',recallWordId(level,w))==null),
    ...pool.where((w)=>academyLastAnswer(l,'memory_recall',recallWordId(level,w))==true),
  ].take(6).toList();
}

class AcademyRecallGame extends StatefulWidget{
  const AcademyRecallGame({super.key,required this.l,this.initialLevel,this.initialWords});
  final Learning l;
  final String? initialLevel;
  final List<MemoryWord>? initialWords;
  @override State<AcademyRecallGame> createState()=>_AcademyRecallGameState();
}
class _AcademyRecallGameState extends State<AcademyRecallGame>{
  late String level=widget.initialLevel??widget.l.level;
  late List<MemoryWord> cards=widget.initialWords??recallQueue(widget.l,level);
  final input=TextEditingController();
  int stage=0,at=0,score=0;
  bool busy=false,hint=false;
  bool? right;
  String error='';
  MemoryWord get word=>cards[at];
  @override void dispose(){input.dispose();super.dispose();}
  void reset({String? band}){
    setState((){level=band??level;cards=recallQueue(widget.l,level);stage=0;at=0;score=0;right=null;hint=false;error='';input.clear();});
  }
  Future<void> check()async{
    if(busy||right!=null||input.text.trim().isEmpty)return;
    FocusScope.of(context).unfocus();
    final ok=acceptsMemoryWord(word,input.text);
    setState((){busy=true;error='';});
    try{await saveAcademyAnswer(widget.l,'memory_recall',recallWordId(level,word),ok);
      if(mounted)setState((){right=ok;if(ok)score++;});
    }catch(_){if(mounted)setState(()=>error='تعذّر حفظ الإجابة. حاول مرة أخرى.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  void next(){
    if(busy||right==null)return;
    setState((){if(at+1==cards.length){stage=2;return;}at++;right=null;hint=false;error='';input.clear();});
  }
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),child:Builder(builder:(context)=>Scaffold(
    appBar:AppBar(title:const Text('مختبر الاسترجاع')),
    body:GlassBackdrop(child:ListView(key:ValueKey('$stage-$at'),padding:const EdgeInsets.all(16),children:[
      if(stage==0)...[
        LinaCoach(title:'اقرأ ثم اكتب من ذاكرتك',message:'نبدأ بالكلمات التي أخطأت فيها سابقًا، ثم الكلمات الجديدة. اقرأ الألمانية ومعناها قبل إخفاء الكلمات وكتابتها بنفسك.',mood:'welcome'),
        if(widget.initialWords==null)Wrap(spacing:6,children:[for(final v in Learning.levels)ChoiceChip(label:Text(v),selected:level==v,onSelected:(_)=>reset(band:v))]),
        for(final w in cards)Padding(padding:const EdgeInsets.only(bottom:8),child:GlassPanel(child:Row(children:[
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[german(w.de),Text(w.ar)])),
          IconButton(onPressed:()=>speak(context,w.de),icon:const Icon(Icons.volume_up_outlined)),
        ]))),
        if(cards.isEmpty)const Text('لا توجد كلمات متاحة.'),
        PrismAction(label:'أخفِ الكلمات وابدأ',onTap:cards.isEmpty?null:()=>setState(()=>stage=1),icon:Icons.edit_note_rounded),
      ]else if(stage==1)...[
        Row(children:[Expanded(child:progress(at/cards.length)),const SizedBox(width:8),PrismRatio(done:at+1,total:cards.length)]),
        const SizedBox(height:12),
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          heading('اكتب بالألمانية'),Text(word.ar),const SizedBox(height:8),
          if(right==null)TextButton(onPressed:()=>setState(()=>hint=!hint),child:Text(hint?'أخفِ التلميح':'أحتاج تلميحًا')),
          if(hint&&right==null)caption('تبدأ بـ ${word.de.characters.first} · ${word.de.trim().split(RegExp(r"\s+")).length} كلمة'),
          TextField(controller:input,enabled:!busy&&right==null,textDirection:TextDirection.ltr,autocorrect:false,enableSuggestions:false,onChanged:(_)=>setState((){}),decoration:const InputDecoration(labelText:'Deutsch',border:OutlineInputBorder())),
          if(right!=null)...[const Divider(),heading(right!?'أحسنت!':'راجع الكتابة'),german(word.de),Text(word.ar),TextButton.icon(onPressed:()=>speak(context,word.de),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع إلى الكلمة'))],
          if(error.isNotEmpty)Text(error),
        ])),
        const SizedBox(height:8),caption('نحفظ آخر نتيجة لهذا التعبير. قد توجد ترجمات أخرى صحيحة غير النموذج المحدد.'),
      ]else...[
        LinaCoach(title:'أكملت جولة الاسترجاع',message:'كتبت $score من ${cards.length} تعبيرات وفق النموذج. الكلمات التي أخطأت فيها تظهر في المراجعة.',mood:'cheer'),
        const SizedBox(height:12),
        if(widget.initialWords==null)PrismAction(label:'جولة مراجعة أخرى',onTap:()=>reset(),icon:Icons.refresh),
        TextButton(onPressed:()=>Navigator.pop(context),child:const Text('العودة إلى المدينة')),
      ],
    ])),
    bottomNavigationBar:stage!=1?null:SafeArea(child:Padding(padding:const EdgeInsets.all(12),child:PrismAction(
      label:right==null?'تحقق من الكتابة':at+1==cards.length?'النتيجة':'الكلمة التالية',
      onTap:busy?null:right!=null?next:input.text.trim().isNotEmpty?check:null,icon:Icons.arrow_forward_rounded))),
  )));
}
