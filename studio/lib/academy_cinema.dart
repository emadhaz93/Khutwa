part of 'main.dart';

/// Pairs are taken only from the matching listening source. Each question
/// retains the exact transcript and translation, not generated substitutes.
class AcademyCinemaQuestion {
  const AcademyCinemaQuestion(this.id,this.clip,this.options,this.written);
  final String id;
  final HumanClip clip;
  final List<String> options;
  final bool written;
  String get model=>written?clip.de:clip.ar;
  bool accepts(String value)=>written?Exercise({'kind':'write','q':'','answer':model,'why':''}).accepts(value):value==model;
}
class AcademyCinemaScene {
  const AcademyCinemaScene(this.video,this.questions);
  final IllustratedVideoLesson video;
  final List<AcademyCinemaQuestion> questions;
  String get id=>'video-${video.sourceIndex}';
}
List<AcademyCinemaScene> buildCinemaScenes(List<IllustratedVideoLesson> videos,List<ListeningSession> sessions){
  final result=<AcademyCinemaScene>[];
  for(final v in videos){
    if(v.sourceIndex<0||v.sourceIndex>=sessions.length)continue;
    final session=sessions[v.sourceIndex];
    final bank=HumanVoiceBank([session]);
    final clips=<HumanListeningQuestion>[];
    final seen=<String>{};
    for(final q in bank.questions){
      if(q.choices.toSet().length>=3&&seen.add(q.clip.de))clips.add(q);
    }
    final selected=clips.take(4).toList();
    if(selected.isEmpty)continue;
    final questions=<AcademyCinemaQuestion>[];
    for(final q in selected){
      questions.add(AcademyCinemaQuestion('video-${v.sourceIndex}:${q.clip.file}:meaning',q.clip,q.choices,false));
      questions.add(AcademyCinemaQuestion('video-${v.sourceIndex}:${q.clip.file}:dictation',q.clip,const [],true));
    }
    result.add(AcademyCinemaScene(v,questions));
  }
  return result;
}
Future<List<AcademyCinemaScene>> loadCinemaScenes()async=>buildCinemaScenes(await IllustratedVideoLesson.load(),await const ListeningLibrary().load());
int cinemaCorrect(Learning l,AcademyCinemaScene scene)=>scene.questions.where((q)=>academyLastAnswer(l,'cinema',q.id)==true).length;

class AcademyCinemaHub extends StatefulWidget{
  const AcademyCinemaHub({super.key,required this.l});
  final Learning l;
  @override State<AcademyCinemaHub> createState()=>_AcademyCinemaHubState();
}
class _AcademyCinemaHubState extends State<AcademyCinemaHub>{
  late final scenes=loadCinemaScenes();
  Future<void> watch(AcademyCinemaScene s)async{
    await Navigator.push(context,MaterialPageRoute(builder:(ctx)=>IllustratedVideoPage(lesson:s.video,l:widget.l,onPractice:()async{
      await Navigator.push(ctx,MaterialPageRoute(builder:(_)=>AcademyCinemaPractice(l:widget.l,scene:s)));
    })));
    if(mounted)setState((){});
  }
  Future<void> practice(AcademyCinemaScene s)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyCinemaPractice(l:widget.l,scene:s)));
    if(mounted)setState((){});
  }
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),child:Builder(builder:(context)=>Scaffold(
    appBar:AppBar(title:const Text('سينما لينا')),
    body:GlassBackdrop(child:FutureBuilder<List<AcademyCinemaScene>>(future:scenes,builder:(context,snap){
      if(snap.hasError)return const Center(child:Text('تعذّر فتح المشاهد.'));
      if(!snap.hasData)return const Center(child:CircularProgressIndicator());
      final all=snap.data!;
      return ListView(padding:const EdgeInsets.all(16),children:[
        LinaCoach(title:'شاهد ثم استخدم ما سمعت',message:'مقاطع مصورة بصوت بشري، وأسئلة مرتبطة بتسجيلاتها الأصلية. شاهد المشهد ثم اختبر فهمك واسترجع العبارات كتابة.',mood:'welcome'),
        const SizedBox(height:12),
        if(all.isEmpty)const Text('لا توجد مشاهد متاحة للتدريب.'),
        for(final s in all)Padding(padding:const EdgeInsets.only(bottom:12),child:GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          ClipRRect(borderRadius:BorderRadius.circular(12),child:Stack(alignment:Alignment.center,children:[
            Image.asset('assets/${s.video.art}',height:146,width:double.infinity,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const SizedBox(height:146,child:Icon(Icons.movie_outlined,size:50))),
            const CircleAvatar(radius:23,backgroundColor:Colors.black54,child:Icon(Icons.play_arrow_rounded,color:Colors.white,size:30)),
          ])),
          const SizedBox(height:8),
          Row(children:[Expanded(child:heading(s.video.title)),badge(s.video.level)]),
          caption('${s.questions.length} أسئلة من التسجيل الأصلي · دون إنترنت'),
          const SizedBox(height:6),
          Row(children:[Expanded(child:progress(cinemaCorrect(widget.l,s)/s.questions.length)),const SizedBox(width:8),PrismRatio(done:cinemaCorrect(widget.l,s),total:s.questions.length)]),
          const SizedBox(height:8),
          PrismAction(label:'شاهد المشهد: ${s.video.title}',onTap:()=>watch(s),icon:Icons.play_circle_outline),
          TextButton(onPressed:()=>practice(s),child:const Text('تدرّب على المشهد')),
        ]))),
        caption('المقاطع رسومات توضيحية مصحوبة بتسجيلات بشرية، وليست أفلامًا تمثيلية أو ترجمة متزامنة. النتائج لا تقيس الطلاقة.'),
      ]);
    })),
  )));
}

class AcademyCinemaPractice extends StatefulWidget{
  const AcademyCinemaPractice({super.key,required this.l,required this.scene,this.playOverride});
  final Learning l;
  final AcademyCinemaScene scene;
  final Future<bool> Function(String)? playOverride;
  @override State<AcademyCinemaPractice> createState()=>_AcademyCinemaPracticeState();
}
class _AcademyCinemaPracticeState extends State<AcademyCinemaPractice> with WidgetsBindingObserver{
  final input=TextEditingController();
  final player=HumanReferencePlayer();
  int at=0,score=0;
  bool heard=false,busy=false,finished=false,foreground=true;
  String selected='',error='';
  bool? right;
  List<AcademyCinemaQuestion> get questions=>widget.scene.questions;
  AcademyCinemaQuestion get q=>questions[at];
  String get answer=>q.written?input.text:selected;
  @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);}
  @override void didChangeAppLifecycleState(AppLifecycleState state){
    if(state==AppLifecycleState.resumed){foreground=true;return;}
    if(state==AppLifecycleState.paused||state==AppLifecycleState.detached){foreground=false;unawaited(player.stop().catchError((Object _){}));}
  }
  @override void dispose(){WidgetsBinding.instance.removeObserver(this);input.dispose();unawaited(player.close().catchError((Object _){}));super.dispose();}
  Future<void> play()async{
    if(busy||!foreground||finished)return;
    setState((){busy=true;error='';});
    try{
      if(widget.playOverride!=null){if(!await widget.playOverride!(q.clip.file))throw StateError('Playback unavailable');}
      else{await player.play(q.clip.file);}
      if(mounted&&foreground)setState(()=>heard=true);
    }catch(_){if(mounted)setState(()=>error='تعذّر تشغيل التسجيل. حاول مرة أخرى.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> check()async{
    if(busy||!heard||right!=null||answer.trim().isEmpty)return;
    FocusScope.of(context).unfocus();
    final ok=q.accepts(answer);
    setState((){busy=true;error='';});
    try{await saveAcademyAnswer(widget.l,'cinema',q.id,ok);if(mounted)setState((){right=ok;if(ok)score++;});}
    catch(_){if(mounted)setState(()=>error='تعذّر حفظ الإجابة. حاول مرة أخرى.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> next()async{
    if(busy||right==null)return;
    setState(()=>busy=true);
    try{await player.stop();}catch(_){}
    if(!mounted)return;
    setState((){busy=false;if(at+1==questions.length){finished=true;return;}at++;selected='';input.clear();heard=false;right=null;error='';});
  }
  void restart()=>setState((){at=0;score=0;finished=false;heard=false;right=null;selected='';error='';input.clear();});
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(widget.scene.video.title)),
    body:GlassBackdrop(child:ListView(key:ValueKey('$at-$finished'),padding:const EdgeInsets.all(16),children:[
      if(questions.isEmpty)const Text('لا توجد أسئلة.')else if(finished)...[
        LinaCoach(title:'أكملت تدريب المشهد',message:'أجبت عن $score من ${questions.length} سؤالًا. عُد إلى المشهد أو أعد التدريب.',mood:'cheer'),
        const SizedBox(height:12),
        PrismAction(label:'أعد التدريب',onTap:restart,icon:Icons.refresh),
        TextButton(onPressed:()=>Navigator.pop(context),child:const Text('العودة إلى المشاهد')),
      ]else...[
        Row(children:[Expanded(child:progress(at/questions.length)),const SizedBox(width:8),PrismRatio(done:at+1,total:questions.length)]),
        const SizedBox(height:12),
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          caption('تسجيل بشري · ${q.clip.session}'),
          const SizedBox(height:8),
          heading(q.written?'اكتب ما تسمعه':'اختر معنى ما تسمعه'),
          const SizedBox(height:8),
          PrismAction(label:'استمع إلى العبارة',onTap:busy?null:play,icon:Icons.headphones_rounded),
          const SizedBox(height:12),
          if(q.written)TextField(controller:input,enabled:heard&&!busy&&right==null,textDirection:TextDirection.ltr,autocorrect:false,enableSuggestions:false,onChanged:(_)=>setState((){}),decoration:const InputDecoration(labelText:'اكتب بالألمانية',border:OutlineInputBorder()))
          else for(final option in q.options)Padding(padding:const EdgeInsets.only(bottom:6),child:OutlinedButton(
            onPressed:!heard||busy||right!=null?null:()=>setState(()=>selected=option),
            style:OutlinedButton.styleFrom(backgroundColor:selected==option?const Color(0xff7250b3):null,foregroundColor:selected==option?Colors.white:null,disabledForegroundColor:selected==option?Colors.white:null),
            child:Text(option))),
          if(right!=null)...[
            const Divider(),heading(right!?'أحسنت!':'راجع العبارة'),
            german(q.clip.de,size:19),Text(q.clip.ar),
            caption('هذا هو النص والمعنى المرتبطان بالتسجيل.'),
          ],
          if(error.isNotEmpty)Text(error),
        ])),
        const SizedBox(height:8),caption(q.written?'استرجاع كتابي يقبل بدائل لوحة المفاتيح وحالة الحروف.':'استمع قبل اختيار المعنى.'),
      ],
    ])),
    bottomNavigationBar:finished||questions.isEmpty?null:SafeArea(child:Padding(padding:const EdgeInsets.all(12),child:PrismAction(
      label:right==null?'تحقق من الإجابة':at+1==questions.length?'النتيجة':'السؤال التالي',
      onTap:busy?null:right!=null?next:heard&&answer.trim().isNotEmpty?check:null,icon:Icons.arrow_forward_rounded))),
  );
}
