part of 'main.dart';

/// A completed pass means the reference played to its end. It never
/// implies that the learner's pronunciation was scored or verified.
const shadowingPasses=['استمع إلى الإيقاع','كرّر مع الصوت ببطء','ردّد مع السرعة الطبيعية'];
const shadowingRates=[1.0,.8,1.0];
String shadowingKey(HumanClip clip)=>'studio.academy.shadowing.v1.${clip.file}';
bool shadowingDone(Learning l,HumanClip clip)=>l.prefs.getBool(shadowingKey(clip))==true;
Future<void> saveShadowing(Learning l,HumanClip clip)async{
  if(!await l.prefs.setBool(shadowingKey(clip),true))throw StateError('Save failed');
}
List<HumanClip> shadowingClips(HumanVoiceBank bank){
  final seen=<String>{};
  return bank.questions.map((q)=>q.clip).where((c)=>seen.add(c.file)).toList();
}
class AcademyShadowingHub extends StatefulWidget{
  const AcademyShadowingHub({super.key,required this.l});
  final Learning l;
  @override State<AcademyShadowingHub> createState()=>_AcademyShadowingHubState();
}
class _AcademyShadowingHubState extends State<AcademyShadowingHub>{
  late final bank=HumanVoiceBank.load();
  Future<void> open(HumanClip clip)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyShadowingPage(l:widget.l,clip:clip)));
    if(mounted)setState((){});
  }
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),child:Builder(builder:(context)=>Scaffold(
    appBar:AppBar(title:const Text('Shadowing · التقليد الصوتي')),
    body:GlassBackdrop(child:FutureBuilder<HumanVoiceBank>(future:bank,builder:(context,snapshot){
      if(snapshot.hasError)return const Center(child:Text('تعذّر فتح التسجيلات.'));
      if(!snapshot.hasData)return const Center(child:CircularProgressIndicator());
      final clips=shadowingClips(snapshot.data!);
      final next=clips.where((c)=>!shadowingDone(widget.l,c)).firstOrNull;
      return ListView(padding:const EdgeInsets.all(16),children:[
        LinaCoach(title:'تحدّث مع الإيقاع الطبيعي',message:'اسمع الجملة أولًا، ثم ردّدها مع المتحدث بصوت خافت، وأعدها بالسرعة الطبيعية. التسجيل اختياري للمقارنة بنفسك.',mood:'welcome'),
        const SizedBox(height:10),
        Row(children:[Expanded(child:heading('تدريبات صوت بشري')),PrismRatio(done:clips.where((c)=>shadowingDone(widget.l,c)).length,total:clips.length)]),
        const SizedBox(height:8),
        if(next!=null)PrismAction(label:'ابدأ التدريب التالي',onTap:()=>open(next),icon:Icons.play_arrow_rounded),
        if(clips.isEmpty)const Text('لا توجد تسجيلات منفردة متاحة.'),
        const SizedBox(height:12),
        for(final clip in clips)Padding(padding:const EdgeInsets.only(bottom:8),child:GlassPanel(child:ListTile(
          contentPadding:EdgeInsets.zero,leading:Icon(shadowingDone(widget.l,clip)?Icons.check_circle_outline:Icons.headphones_rounded),
          title:german(clip.de,size:16),subtitle:caption(clip.session),
          onTap:()=>open(clip),trailing:const Icon(Icons.chevron_left),
        ))),
      ]);
    })),
  )));
}
class AcademyShadowingPage extends StatefulWidget{
  const AcademyShadowingPage({super.key,required this.l,required this.clip});
  final Learning l;
  final HumanClip clip;
  @override State<AcademyShadowingPage> createState()=>_AcademyShadowingPageState();
}
class _AcademyShadowingPageState extends State<AcademyShadowingPage> with WidgetsBindingObserver{
  final player=AudioPlayer();
  StreamSubscription<void>? completion;
  int pass=0;
  bool busy=false,playing=false,heard=false,translated=false,finished=false,foreground=true;
  String error='';
  @override void initState(){
    super.initState();WidgetsBinding.instance.addObserver(this);
    completion=player.onPlayerComplete.listen((_){if(mounted&&foreground&&playing)setState((){playing=false;heard=true;});});
  }
  @override void didChangeAppLifecycleState(AppLifecycleState state){
    if(state==AppLifecycleState.resumed){foreground=true;return;}
    if(state==AppLifecycleState.paused||state==AppLifecycleState.detached){
      foreground=false;unawaited(player.stop().catchError((Object _){}));
      if(mounted)setState(()=>playing=false);
    }
  }
  @override void dispose(){
    WidgetsBinding.instance.removeObserver(this);
    unawaited(completion?.cancel()??Future<void>.value());
    unawaited(player.dispose());super.dispose();
  }
  Future<void> play()async{
    if(busy||!foreground||finished)return;
    if(playing){
      setState((){playing=false;busy=true;});
      try{await player.stop();}catch(_){if(mounted)setState(()=>error='تعذّر إيقاف التسجيل.');}finally{if(mounted)setState(()=>busy=false);}
      return;
    }
    setState((){busy=true;playing=true;error='';heard=false;});
    try{
      await player.stop();
      await player.setSource(AssetSource(widget.clip.file));
      await player.setPlaybackRate(shadowingRates[pass]);
      if(!mounted||!foreground){await player.stop();return;}
      await player.resume();
    }catch(_){if(mounted)setState((){playing=false;error='تعذّر تشغيل التسجيل. حاول مرة أخرى.';});}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> next()async{
    if(!heard||busy||playing)return;
    if(pass+1<shadowingPasses.length){setState((){pass++;heard=false;error='';});return;}
    setState(()=>busy=true);
    try{await saveShadowing(widget.l,widget.clip);if(mounted)setState(()=>finished=true);}
    catch(_){if(mounted)setState(()=>error='تعذّر حفظ التدريب. حاول مرة أخرى.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('تدريب التقليد الصوتي')),
    body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
      if(finished)...[
        LinaCoach(title:'أكملت جولات الاستماع والتقليد',message:'جرّب الآن تسجيل الجملة بصوتك ومقارنتها بالتسجيل المرجعي. لا توجد درجة آلية للنطق.',mood:'cheer'),
        const SizedBox(height:12),
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[german(widget.clip.de,size:24),Text(widget.clip.ar)])),
        const SizedBox(height:12),
        PrismAction(label:'سجّل وقارن صوتك',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>VoiceReplayPage(model:widget.clip.de,translation:widget.clip.ar,reference:widget.clip))),icon:Icons.mic_none),
        TextButton(onPressed:()=>Navigator.pop(context),child:const Text('العودة إلى المقاطع')),
      ]else...[
        Row(children:[Expanded(child:progress(pass/shadowingPasses.length)),const SizedBox(width:8),PrismRatio(done:pass+1,total:shadowingPasses.length)]),
        const SizedBox(height:12),
        LinaCoach(title:shadowingPasses[pass],message:const ['ركّز على مواضع التوقف والنبر دون أن تتكلم.','ابدأ بترديد الكلمات مع المتحدث، وحاول تقليد الإيقاع.','كرّر مع المتحدث بالسرعة الطبيعية دون الضغط على نفسك.'][pass],mood:'welcome'),
        const SizedBox(height:12),
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          caption('تسجيل بشري · ${widget.clip.session}'),const SizedBox(height:8),
          german(widget.clip.de,size:24),
          TextButton.icon(onPressed:()=>setState(()=>translated=!translated),icon:const Icon(Icons.translate),label:Text(translated?'إخفاء المعنى':'عرض المعنى')),
          if(translated)Text(widget.clip.ar),
          const SizedBox(height:8),
          PrismAction(label:playing?'أوقف المقطع':heard?'أعد الاستماع':'شغّل التسجيل',onTap:busy?null:play,icon:playing?Icons.stop:Icons.play_arrow_rounded),
          if(heard)caption('اكتمل تشغيل المقطع. أعده إذا احتجت.'),
        ])),
        const SizedBox(height:8),caption('السرعة: ${(shadowingRates[pass]*100).round()}% · التقدم يسجّل إكمال جولات الاستماع فقط.'),
      ],
      if(error.isNotEmpty)Text(error),
    ])),
    bottomNavigationBar:finished?null:SafeArea(child:Padding(padding:const EdgeInsets.all(12),child:PrismAction(label:pass+1==shadowingPasses.length?'أنهِ التدريب':'الجولة التالية',onTap:heard&&!busy&&!playing?next:null,icon:Icons.arrow_forward_rounded))),
  );
}
