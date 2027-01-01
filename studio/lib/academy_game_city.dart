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
  static const sets=[
    ['Bienvenue · Benvenuto · Hola','Olá · Привет · 你好','こんにちは · 안녕하세요 · नमस्ते','Merhaba · Karibu'],
    ['Welkom · Välkommen · Hej','خوش آمدید · Ciao · Γεια σας','Xin chào · สวัสดี · Halo','Cześć · Ahoj · Bun venit'],
    ['Selamat datang · Mabuhay','স্বাগতম · வணக்கம் · स्वागत छ','Ласкаво просимо · Saluton','Tervetuloa · Velkommen'],
  ];
  late final greetings=sets[DateTime.now().second%sets.length];
  Widget staticGreeting()=>TweenAnimationBuilder<double>(
    tween:Tween(begin:0.0,end:1.0),duration:MediaQuery.disableAnimationsOf(context)?Duration.zero:widget.duration,
    builder:(context,t,child){
      final ease=Curves.easeOutCubic.transform((t*2.4).clamp(0.0,1.0));
      return Stack(alignment:Alignment.center,children:[
        for(final radius in [150.0,230.0,320.0])
          Transform.translate(offset:const Offset(0,-150),child:Container(width:radius+18*t,height:radius+18*t,decoration:BoxDecoration(shape:BoxShape.circle,border:Border.all(color:Colors.white.withValues(alpha:.09))))),
        Column(mainAxisSize:MainAxisSize.min,children:[
          Transform.scale(scale:.78+.22*ease,child:brandLogo(size:108)),
          const SizedBox(height:18),
          const Text('Khutwa Lina',textDirection:TextDirection.ltr,style:TextStyle(color:Colors.white,fontSize:32,fontWeight:FontWeight.w800)),
          const Text('Learn. Play. Connect.',textDirection:TextDirection.ltr,style:TextStyle(color:Color(0xfff9d48d),fontSize:17,fontWeight:FontWeight.w700)),
          const SizedBox(height:28),
          const Text('—  Welcome  —',style:TextStyle(color:Colors.white,fontSize:23,fontWeight:FontWeight.bold)),
          for(final row in ['أهلًا وسهلًا · Willkommen',...greetings])
            Opacity(opacity:ease,child:Transform.translate(offset:Offset(0,14*(1-ease)),child:Padding(padding:const EdgeInsets.symmetric(vertical:4),child:Text(row,textAlign:TextAlign.center,textDirection:TextDirection.ltr,style:const TextStyle(fontSize:17,color:Color(0xffefe7ff)))))),
          const SizedBox(height:28),
          Row(mainAxisAlignment:MainAxisAlignment.center,children:[for(int i=0;i<5;i++)Container(width:20,height:4,margin:const EdgeInsets.all(3),decoration:BoxDecoration(color:i<=t*5?const Color(0xffffd486):Colors.white24,borderRadius:BorderRadius.circular(6)))]),
        ]),
      ]);
    });
  @override Widget build(BuildContext context)=>ready?widget.child:Scaffold(
    backgroundColor:const Color(0xff211a35),
    body:SafeArea(child:Column(children:[
      Expanded(child:Center(child:videoReady&&video!=null?
        Semantics(label:'Khutwa Lina · أهلًا بك في عالم لينا',image:true,child:AspectRatio(aspectRatio:9/16,child:VideoPlayer(video!))):
        GestureDetector(onTap:finish,behavior:HitTestBehavior.opaque,child:SingleChildScrollView(padding:const EdgeInsets.all(20),child:staticGreeting())))),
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

class SpatialRecall extends StatefulWidget{
  const SpatialRecall({super.key,required this.l});
  final Learning l;
  @override State<SpatialRecall> createState()=>_SpatialRecallState();
}
class _SpatialRecallState extends State<SpatialRecall>{
  static const de=['auf','unter','neben'],ar=['على الطاولة','تحت الطاولة','بجانب الطاولة'];
  static const keyName='spatial.retry.v1';
  late final queue=<int>[...{...(widget.l.prefs.getStringList(keyName)??[]).map(int.tryParse).whereType<int>().where((i)=>i>=0&&i<3),0,1,2}];
  int at=0,stage=0;
  int? answer;
  double angle=.45;
  bool saving=false;
  final missed=<int>{};
  Future<void> choose(int i)async{
    if(saving||answer!=null)return;
    final target=queue[at];
    setState((){
      answer=i;saving=true;
      if(i!=target){missed.add(target);if(at<3)queue.add(target);}
      else if(at>=3){missed.remove(target);}
    });
    try{
      final pending={...missed,...queue.skip(at+1)};
      if(!await widget.l.prefs.setStringList(keyName,pending.map((v)=>'$v').toList()))throw StateError('save');
    }catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذّر حفظ التقدّم.')));}
    finally{if(mounted)setState(()=>saving=false);}
  }
  @override Widget build(BuildContext context){
    final done=at>=queue.length;
    final target=done?0:queue[at];
    final phrase='Der Ball ist ${de[target]} dem Tisch.';
    final reveal=stage==0||answer!=null;
    return Scaffold(appBar:AppBar(title:const Text('الحفظ السريع · 3D')),body:GlassBackdrop(child:SafeArea(child:ListView(padding:const EdgeInsets.all(18),children:[
      if(done)...[
        heading(missed.isEmpty?'تذكّرت الأماكن الثلاثة!':'سنبدأ بالأماكن الصعبة في المرة القادمة'),
        for(int i=0;i<3;i++)ListTile(title:german(de[i]),subtitle:Text(ar[i]),leading:Icon(missed.contains(i)?Icons.refresh:Icons.check_circle_outline)),
        fullButton('جولة جديدة',()=>setState((){queue..clear()..addAll({...missed,2,0,1});at=0;stage=0;answer=null;})),
      ]else...[
        progress(at/queue.length),const SizedBox(height:12),
        heading(stage==0?'شاهد مكان الكرة':answer==null?'أكمل الجملة من الذاكرة':answer==target?'أحسنت!': 'لاحظ مكان الكرة وجرّبها لاحقًا'),
        const SizedBox(height:12),
        Semantics(label:ar[target],child:GestureDetector(onHorizontalDragUpdate:(d)=>setState(()=>angle=(angle+d.delta.dx*.012).clamp(-1.1,1.1).toDouble()),
          child:ClipRRect(borderRadius:BorderRadius.circular(24),child:SizedBox(height:210,child:CustomPaint(painter:_TableScene(angle,target)))))),
        const SizedBox(height:8),caption('اسحب يمينًا أو يسارًا لتدوير المشهد'),
        const SizedBox(height:14),
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          german(reveal?phrase:'Der Ball ist ___ dem Tisch.'),
          if(reveal)...[
            Text('الكرة ${ar[target]}'),
            TextButton.icon(onPressed:()=>speak(context,phrase,slow:true),icon:const Icon(Icons.volume_up),label:const Text('اسمع الجملة')),
          ],
        ])),
        const SizedBox(height:12),
        if(stage==0)fullButton('أخفِ الجملة واختبرني',()=>setState(()=>stage=1))
        else if(answer==null)Wrap(spacing:10,alignment:WrapAlignment.center,children:[
          for(final i in [1,2,0])ActionChip(label:Text(de[i]),onPressed:()=>choose(i)),
        ])else ...[
          if(answer!=target)Text('اخترت ${de[answer!]} أي ${ar[answer!]}، والصحيح ${de[target]}.'),
          fullButton(at+1==queue.length?'النتيجة':'المشهد التالي',saving?null:()=>setState((){at++;stage=at>=3?1:0;answer=null;angle=.45;})),
        ],
      ],
    ]))));
  }
}
class _TableScene extends CustomPainter{
  const _TableScene(this.angle,this.target);
  final double angle;
  final int target;
  @override bool shouldRepaint(_TableScene old)=>old.angle!=angle||old.target!=target;
  @override void paint(Canvas canvas,Size size){
    final bounds=Offset.zero&size;
    canvas.drawRect(bounds,Paint()..shader=const RadialGradient(colors:[Color(0xff585080),Color(0xff211c40)],radius:.95).createShader(bounds));
    final scale=math.min(size.width/6.2,size.height/4.5);
    final c=math.cos(angle),s=math.sin(angle);
    double depth(double x,double z)=>s*x+c*z;
    Offset project(double x,double y,double z){
      final d=depth(x,z),k=scale*10/(10-d*.94-y*.34);
      return Offset(size.width*.46+(x*c-z*s)*k,size.height*.55+(d*.34-y*.94)*k);
    }
    final parts=<(double,VoidCallback)>[];
    void box(double x,double y,double z,double w,double h,double d){
      final vertices=[for(int i=0;i<8;i++)(x+((i&1)==0?-w:w),y+((i&2)==0?-h:h),z+((i&4)==0?-d:d))];
      void face(List<int> ids,Color color){
        final vs=ids.map((i)=>vertices[i]).toList();
        final path=Path()..addPolygon([for(final v in vs)project(v.$1,v.$2,v.$3)],true);
        parts.add((vs.fold<double>(0,(sum,v)=>sum+depth(v.$1,v.$3)+v.$2*.36)/4,()=>canvas.drawPath(path,Paint()..color=color)));
      }
      face([4,5,7,6],const Color(0xff9e633c));
      face(s>=0?[1,3,7,5]:[0,2,6,4],const Color(0xff704029));
      face([2,3,7,6],const Color(0xffffd294));
    }
    for(final x in [-1.05,1.05]){
      for(final z in [-.6,.6]){box(x,-.4,z,.09,.76,.09);}
    }
    box(0,.43,0,1.36,.10,.88);
    final x=target==2?2.0:0.0,y=target==0 ? 0.91 : -0.78;
    final center=project(x,y,0),radius=.38*scale*10/(10-depth(x,0)*.94-y*.34);
    parts.sort((a,b)=>a.$1.compareTo(b.$1));
    for(final part in parts){part.$2();}
    canvas.drawOval(Rect.fromCenter(center:project(x,y-.38,0),width:radius*2.4,height:radius*.58),Paint()..color=Colors.black38..maskFilter=const MaskFilter.blur(BlurStyle.normal,4));
    canvas.drawCircle(center,radius,Paint()..shader=const RadialGradient(center:Alignment(-.4,-.5),radius:.8,colors:[Color(0xffffecd2),Color(0xffff5677),Color(0xff930b46)],stops:[0,.4,1]).createShader(Rect.fromCircle(center:center,radius:radius)));
  }
}

class QuickCard{
  const QuickCard(this.unit,this.word);
  final Unit unit;
  final List<String> word;
  String get de=>word.first;
  String get ar=>word[1];
  String get key=>'quick.v1.${unit.id}.$de';
  List<String>? get example{
    final needle=de.toLowerCase().replaceFirst(RegExp(r'^(der|die|das) '),'').replaceAll(RegExp(r'[!?….,]'),'').trim();
    for(final line in unit.pairs){
      if(line.length>1&&line.first.length<125&&RegExp('(^|[^a-zäöüß])'+RegExp.escape(needle)+r'([^a-zäöüß]|$)').hasMatch(line.first.toLowerCase()))return line;
    }
    return null;
  }
}
List<QuickCard> quickRound(Learning l,Unit unit,{bool includeDue=true}){
  final today=Learning.date(DateTime.now());
  final due=<QuickCard>[],fresh=<QuickCard>[],later=<QuickCard>[];
  for(final u in l.units.where((e)=>e.level==unit.level)){
    for(final word in u.words){
      final card=QuickCard(u,word),day=l.prefs.getString(card.key);
      if(day!=null&&day.compareTo(today)<=0&&(includeDue||u.id==unit.id)){
        due.add(card);
      }else if(u.id==unit.id){
        if(day==null){fresh.add(card);}else{later.add(card);}
      }
    }
  }
  String date(QuickCard c)=>l.prefs.getString(c.key)??'';
  due.sort((a,b)=>date(a).compareTo(date(b)));
  later.sort((a,b)=>date(a).compareTo(date(b)));
  final seen=<String>{};
  return [...due,...fresh,...later].where((c)=>seen.add(Exercise.normalize(c.de))).take(3).toList();
}
class QuickWords extends StatefulWidget{
  const QuickWords({super.key,required this.l});
  final Learning l;
  @override State<QuickWords> createState()=>_QuickWordsState();
}
class _QuickWordsState extends State<QuickWords>{
  late Unit unit=widget.l.next;
  late List<QuickCard> cards=quickRound(widget.l,unit);
  final input=TextEditingController();
  final weak=<String>{};
  int index=0,hints=0;
  bool testing=false,busy=false,failed=false;
  bool? right;
  @override void dispose(){input.dispose();super.dispose();}
  void reset(Unit u,{bool auto=false}){
    setState((){
      unit=u;cards=quickRound(widget.l,u,includeDue:auto);
      index=0;hints=0;testing=false;right=null;weak.clear();input.clear();failed=false;
    });
  }
  Future<void> select()async{
    final picked=await showModalBottomSheet<Unit>(context:context,useSafeArea:true,builder:(context)=>ListView(children:[
      for(final u in widget.l.units.where((v)=>v.level==unit.level&&v.words.isNotEmpty))
        ListTile(title:Text(u.title),subtitle:Text(u.subtitle),selected:u.id==unit.id,onTap:()=>Navigator.pop(context,u)),
    ]));
    if(mounted&&picked!=null)reset(picked);
  }
  void next(){
    FocusScope.of(context).unfocus();
    setState((){
      index++;
      if(!testing&&index==cards.length){
        testing=true;index=0;
        if(cards.length>1)cards.add(cards.removeAt(0));
      }
      input.clear();hints=0;right=null;
    });
  }
  Future<void> check({bool skip=false})async{
    if(busy||right!=null||(!skip&&input.text.trim().isEmpty))return;
    FocusScope.of(context).unfocus();
    final card=cards[index];
    final correct=!skip&&acceptsMemoryWord(MemoryWord(card.de,card.ar),input.text);
    final independent=correct&&hints==0;
    setState((){
      busy=true;right=correct;
      if(!independent&&weak.add(card.key))cards.add(card);
    });
    final prefs=widget.l.prefs;
    final streak=prefs.getInt('${card.key}.streak')??0;
    final now=DateTime.now();
    final spacing=independent&&!weak.contains(card.key)?[1,3,7,14][math.min(streak,3)]:0;
    final date=Learning.date(DateTime(now.year,now.month,now.day+spacing));
    try{
      final previous=prefs.getString(card.key);
      if(!independent||previous==null||previous.compareTo(Learning.date(now))<=0){
        if(!await prefs.setString(card.key,date)||!await prefs.setInt('${card.key}.streak',spacing==0?0:streak+1))throw StateError('save');
      }
    }catch(_){failed=true;}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context){
    final card=index<cards.length?cards[index]:null;
    final show=!testing||right!=null;
    final example=card?.example;
    return Scaffold(appBar:AppBar(title:const Text('الحفظ السريع'),actions:[
      IconButton(tooltip:'اختر درسًا',onPressed:busy?null:select,icon:const Icon(Icons.library_books_outlined)),
    ]),body:GlassBackdrop(child:SafeArea(child:ListView(padding:const EdgeInsets.all(18),children:[
      if(card==null)...[
        heading(weak.isEmpty?'تذكّرت الكلمات دون مساعدة!':'انتهت الجولة، وخطوتك التالية جاهزة'),
        const SizedBox(height:12),
        for(final c in cards.toSet())ListTile(title:german(c.de),subtitle:Text(c.ar),trailing:IconButton(icon:const Icon(Icons.volume_up),onPressed:()=>speak(context,c.de))),
        if(weak.isNotEmpty)caption('سنقدّم الكلمات التي احتجت فيها مساعدة في الجولة التالية.'),
        const SizedBox(height:16),
        fullButton('جولة أخرى',()=>reset(unit,auto:true)),
        TextButton(onPressed:select,child:const Text('اختر درسًا آخر')),
      ]else...[
        caption('${card.unit.title} · ${testing?'استرجاع':'تعرّف'} · ${index+1} من ${cards.length}'),
        const SizedBox(height:10),progress((index+1)/cards.length),const SizedBox(height:18),
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          if(show)german(card.de,size:25),
          heading(card.ar),
          if(show)...[
            TextButton.icon(onPressed:()=>speak(context,card.de,slow:true),icon:const Icon(Icons.volume_up_outlined),label:const Text('اسمع ببطء')),
            if(example!=null)...[
              const Divider(),german(example.first,size:16),caption(example[1]),
            ],
          ],
        ])),
        const SizedBox(height:18),
        if(!testing)...[
          caption('اقرأها بصوتك، ثم غطِّ الكلمة وحاول تذكّرها.'),
          const SizedBox(height:12),fullButton(index+1==cards.length?'اختبر ذاكرتي':'الكلمة التالية',next),
        ]else if(right==null)...[
          TextField(key:ValueKey(index),controller:input,textDirection:TextDirection.ltr,autocorrect:false,enableSuggestions:false,
            decoration:const InputDecoration(labelText:'اكتب بالألمانية'),onChanged:(_)=>setState((){}),onSubmitted:(_)=>check()),
          if(hints>0)Padding(padding:const EdgeInsets.symmetric(vertical:10),child:german(card.de.split(' ').map((word)=>word.isEmpty?'':word.substring(0,1)+'·'*(word.length-1)).join(' '))),
          Wrap(alignment:WrapAlignment.spaceBetween,children:[
            TextButton(onPressed:(){if(hints>0)speak(context,card.de,slow:true);setState(()=>hints++);},child:Text(hints==0?'أول حرف':'تلميح صوتي')),
            TextButton(onPressed:()=>check(skip:true),child:const Text('نسيت، أرني الكلمة')),
          ]),
          fullButton('تحقّق',input.text.trim().isEmpty?null:()=>check()),
        ]else...[
          heading(right!?'أحسنت!':'خلّينا نجرّبها مرة ثانية'),
          if(!right!&&input.text.isNotEmpty)german(input.text),
          if(!right!||hints>0)caption('ردّد الكلمة مرة بهدوء. سنعود إليها.'),
          const SizedBox(height:12),fullButton(index+1==cards.length?'نتيجة الجولة':'تابع',busy?null:next),
        ],
      ],
      if(failed)const Text('تعذّر حفظ بعض مواعيد المراجعة على الجهاز.'),
    ]))));
  }
}
