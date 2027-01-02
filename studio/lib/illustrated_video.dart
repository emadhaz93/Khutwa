part of 'main.dart';

class IllustratedVideoLesson {
  const IllustratedVideoLesson(this.title,this.subtitle,this.level,this.art,this.asset,this.sourceIndex);
  final String title,subtitle,level,art,asset;
  final int sourceIndex;
  static Future<List<IllustratedVideoLesson>> load() async {
    final rows=jsonDecode(await rootBundle.loadString('assets/video.json')) as List;
    return rows.map((r)=>IllustratedVideoLesson(r['title'],r['subtitle'],r['level'],
      r['art'],r['video'],r['sourceIndex'])).toList();
  }
}

class IllustratedVideoLibrary extends StatelessWidget{
  const IllustratedVideoLibrary({super.key});
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('دروس مصوّرة')),
    body:FutureBuilder<List<IllustratedVideoLesson>>(
      future:IllustratedVideoLesson.load(),builder:(context,snap){
      if(snap.hasError)return const Center(child:Text('تعذّر فتح الدروس المصوّرة.'));
      if(!snap.hasData)return const Center(child:CircularProgressIndicator());
      return ListView(padding:const EdgeInsets.all(16),children:[
        panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          heading('شاهد واستمع'),
          const SizedBox(height:8),
          caption('مقاطع مصوّرة بالتسجيلات البشرية الأصلية، تعمل دون إنترنت. الصور توضيحية وليست شخصيات متزامنة مع الكلام.'),
        ]),color:mint),
        const SizedBox(height:12),
        for(final lesson in snap.data!)Padding(padding:const EdgeInsets.only(bottom:10),
          child:panel(ListTile(contentPadding:EdgeInsets.zero,
            leading:ClipRRect(borderRadius:BorderRadius.circular(8),child:Image.asset('assets/${lesson.art}',width:64,height:48,fit:BoxFit.cover)),
            title:Text(lesson.title),subtitle:Text(lesson.level),
            trailing:const Icon(Icons.play_circle_outline,color:teal),
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>IllustratedVideoPage(lesson:lesson)))))),
      ]);
    }));
}

class IllustratedVideoPage extends StatefulWidget{
  const IllustratedVideoPage({super.key,required this.lesson,this.onPractice,this.l,this.cinemaScene});
  final IllustratedVideoLesson lesson;
  final Future<void> Function()? onPractice;
  final Learning? l;
  final AcademyCinemaScene? cinemaScene;
  @override State<IllustratedVideoPage> createState()=>_IllustratedVideoPageState();
}
class _IllustratedVideoPageState extends State<IllustratedVideoPage> with WidgetsBindingObserver{
  late final VideoPlayerController player;
  late final Future<void> initialized;
  late final Future<List<ListeningSession>> sessions;
  bool translation=true;
  @override void initState(){
    super.initState();WidgetsBinding.instance.addObserver(this);
    player=VideoPlayerController.asset('assets/${widget.lesson.asset}');
    initialized=player.initialize();
    sessions=const ListeningLibrary().load();
  }
  @override void didChangeAppLifecycleState(AppLifecycleState state){if(state==AppLifecycleState.paused||state==AppLifecycleState.detached){unawaited(player.pause().catchError((Object _){}));}}
  @override void dispose(){WidgetsBinding.instance.removeObserver(this);unawaited(player.dispose());super.dispose();}
  Future<void> playOrPause()async{
    try{
      if(player.value.isPlaying){await player.pause();}
      else {
        if(player.value.position>=player.value.duration)await player.seekTo(Duration.zero);
        await player.play();
      }
    }catch(_){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذّر تشغيل الفيديو.')));
    }
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text(widget.lesson.title)),
    body:ListView(padding:const EdgeInsets.all(16),children:[
      badge(widget.lesson.level),
      const SizedBox(height:10),
      FutureBuilder<void>(future:initialized,builder:(context,snap){
        if(snap.hasError)return panel(const Text('تعذّر تهيئة الفيديو على هذا الجهاز.'));
        if(snap.connectionState!=ConnectionState.done)return const Center(child:CircularProgressIndicator());
        return ValueListenableBuilder<VideoPlayerValue>(valueListenable:player,builder:(context,value,_){
          if(value.hasError)return panel(const Text('حدث خطأ في تشغيل الفيديو.'));
          final duration=value.duration.inMilliseconds;
          if(duration<=0)return panel(const Text('مدة الفيديو غير متاحة.'));
          final played=(100*value.position.inMilliseconds/duration).floor().clamp(0,100);
          return Column(children:[
            AspectRatio(aspectRatio:value.aspectRatio,child:VideoPlayer(player)),
            VideoProgressIndicator(player,allowScrubbing:true,padding:const EdgeInsets.symmetric(vertical:10)),
            Text('التشغيل: $played%',textDirection:TextDirection.rtl),
            OutlinedButton.icon(onPressed:playOrPause,
              icon:Icon(value.isPlaying?Icons.pause_rounded:Icons.play_arrow_rounded),
              label:Text(value.isPlaying?'إيقاف الفيديو مؤقتًا':'شغّل الفيديو')),
          ]);
        });
      }),
      if(widget.onPractice!=null||widget.l!=null&&widget.cinemaScene!=null)...[
        const SizedBox(height:12),
        PrismAction(label:'ابدأ تدريب فهم المشهد',onTap:()async{try{await player.pause();}catch(_){}if(!mounted)return;
          if(widget.onPractice!=null){await widget.onPractice!();}
          else{await Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyCinemaPractice(l:widget.l!,scene:widget.cinemaScene!)));}},icon:Icons.school_outlined),
      ],
      const SizedBox(height:18),heading('النص والترجمة'),const SizedBox(height:8),
      caption('النص مرجع للدرس، وليس ترجمة متزامنة مع توقيت الفيديو.'),
      SwitchListTile(value:translation,title:const Text('إظهار الترجمة العربية'),onChanged:(v)=>setState(()=>translation=v)),
      FutureBuilder<List<ListeningSession>>(future:sessions,builder:(context,snap){
        if(snap.hasError)return const Text('تعذّر فتح النص.');
        if(!snap.hasData)return const Center(child:CircularProgressIndicator());
        if(widget.lesson.sourceIndex<0||widget.lesson.sourceIndex>=snap.data!.length)return const Text('لا يوجد نص مطابق لهذا المشهد.');
        final s=snap.data![widget.lesson.sourceIndex];
        return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          if(s.prompt.isNotEmpty)panel(Text(s.prompt),color:mint),
          if(s.reveal.isNotEmpty)ExpansionTile(title:const Text('تحقّق من فهمك'),children:[Text(s.reveal)]),
          for(final p in s.pairs)Padding(padding:const EdgeInsets.only(bottom:8),child:panel(Column(
            crossAxisAlignment:CrossAxisAlignment.start,children:[german(p['de'] as String),if(translation)...[const SizedBox(height:6),Text(p['ar'] as String)],
              if(widget.l!=null)LinaMediaPhraseButton(l:widget.l!,de:p['de'] as String,ar:p['ar'] as String)]))),
        ]);
      }),
    ]));
}
