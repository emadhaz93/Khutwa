part of 'main.dart';

/// The index only uses individually attributed recordings from the bundled
/// listening sessions. Never substitute a different sentence for a requested
/// sentence or advertise device TTS as a human recording.
class HumanClip {
  const HumanClip(this.de,this.ar,this.file,this.session);
  final String de,ar,file,session;
}
class HumanListeningQuestion {
  const HumanListeningQuestion(this.clip,this.choices);
  final HumanClip clip;
  final List<String> choices;
}
class HumanVoiceBank {
  HumanVoiceBank(List<ListeningSession> sessions){
    final seen=<String>{};
    for(final s in sessions){
      final items=<HumanClip>[];
      for(final p in s.pairs){
        final de=p['de'],ar=p['ar'],file=p['audio'];
        if(de is! String||ar is! String||file is! String||
          de.trim().isEmpty||ar.trim().isEmpty||
          !RegExp(r'^sound/fsi-[0-9-]+\.mp3$').hasMatch(file))continue;
        final clip=HumanClip(de,ar,file,s.title);
        items.add(clip);
        final key=normalize(de);
        if(!_ambiguous.contains(key)){
          final previous=_exact[key];
          if(previous!=null&&previous.file!=file){
            _exact.remove(key);_ambiguous.add(key);
          }else{_exact[key]=clip;}
        }
      }
      for(final clip in items){
        if(!seen.add(clip.file))continue;
        final alternatives=items.map((p)=>p.ar).where((a)=>a!=clip.ar).toSet().take(2).toList();
        if(alternatives.isEmpty)continue;
        final choices=[...alternatives];
        choices.insert(questions.length%(choices.length+1),clip.ar);
        questions.add(HumanListeningQuestion(clip,List.unmodifiable(choices)));
      }
    }
  }
  final _exact=<String,HumanClip>{};
  final _ambiguous=<String>{};
  final questions=<HumanListeningQuestion>[];
  static String normalize(String value)=>value.trim().replaceAll(RegExp(r'\s+'),' ');
  HumanClip? match(String text)=>_exact[normalize(text)];
  static Future<HumanVoiceBank> load()async=>HumanVoiceBank(await const ListeningLibrary().load());
}

/// One player per active screen. A missing or corrupt clip is an error, not
/// an invisible fallback to generated audio.
class HumanReferencePlayer {
  AudioPlayer? _player;
  bool _closed=false;
  Future<void> play(String file)async{
    if(_closed)return;
    final p=_player??=AudioPlayer();
    await p.stop();
    if(!_closed)await p.play(AssetSource(file));
  }
  Future<void> stop()async{await _player?.stop();}
  Future<void> close()async{_closed=true;await _player?.dispose();}
}

class HumanListeningDrill extends StatefulWidget{
  const HumanListeningDrill({super.key,required this.bank});
  final HumanVoiceBank bank;
  @override State<HumanListeningDrill> createState()=>_HumanListeningDrillState();
}
class _HumanListeningDrillState extends State<HumanListeningDrill> with WidgetsBindingObserver{
  final player=HumanReferencePlayer();
  int index=0,correct=0;
  String? answer;
  bool heard=false,busy=false,finished=false;
  String error='';
  @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);}
  @override void didChangeAppLifecycleState(AppLifecycleState state){
    if(state==AppLifecycleState.paused||state==AppLifecycleState.detached){
      unawaited(player.stop().catchError((Object _){}));
    }
  }
  @override void dispose(){WidgetsBinding.instance.removeObserver(this);unawaited(player.close().catchError((Object _){}));super.dispose();}
  Future<void> play()async{
    if(busy||finished)return;
    setState(()=>{busy=true,error=''});
    try{
      await player.play(widget.bank.questions[index].clip.file);
      if(mounted)setState(()=>heard=true);
    }catch(_){if(mounted)setState(()=>error='تعذّر تشغيل التسجيل البشري. حاول مرة أخرى.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> next()async{
    if(busy||answer==null)return;
    setState(()=>busy=true);
    try{await player.stop();}catch(_){}
    if(!mounted)return;
    setState((){
      if(answer==widget.bank.questions[index].clip.ar)correct++;
      if(index+1==widget.bank.questions.length){finished=true;}
      else{index++;answer=null;heard=false;error='';}
      busy=false;
    });
  }
  @override Widget build(BuildContext context){
    final questions=widget.bank.questions;
    if(questions.isEmpty)return Scaffold(appBar:AppBar(title:const Text('اختبار الاستماع')),body:const Center(child:Text('لا توجد مقاطع منفردة متاحة.')));
    final q=questions[index];
    return Scaffold(appBar:AppBar(title:const Text('اختبار الاستماع')),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(18),children:[
      badge('تسجيل بشري · دون إنترنت'),
      const SizedBox(height:14),
      if(finished)panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        heading('أكملت تدريب الاستماع'),
        Text('النتيجة: $correct من ${questions.length}'),
        caption('تدريب فهم، وليس اختبار مستوى معتمدًا.'),
        fullButton('تدريب من جديد',()=>setState((){index=0;correct=0;answer=null;heard=false;finished=false;error='';})),
      ]))else...[
        Row(children:[Expanded(child:heading('استمع واختر المعنى')),Text('${index+1} / ${questions.length}',textDirection:TextDirection.ltr)]),
        const SizedBox(height:10),progress((index+(answer==null?0:1))/questions.length),
        const SizedBox(height:16),
        panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          const Icon(Icons.headphones_rounded,color:teal,size:42),
          const SizedBox(height:8),
          fullButton('استمع إلى التسجيل',busy?null:play,icon:Icons.play_arrow_rounded),
          if(error.isNotEmpty)Text(error),
          if(!heard)caption('استمع أولًا، ثم اختر الترجمة.'),
        ])),
        const SizedBox(height:12),
        for(final choice in q.choices)Padding(padding:const EdgeInsets.only(bottom:8),child:OutlinedButton(
          style:OutlinedButton.styleFrom(backgroundColor:answer==choice?mint:Colors.white),
          onPressed:!heard||answer!=null||busy?null:()=>setState(()=>answer=choice),
          child:Padding(padding:const EdgeInsets.symmetric(vertical:10),child:Text(choice)),
        )),
        if(answer!=null)...[
          panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            heading(answer==q.clip.ar?'أحسنت!':'تعلّم من الإجابة'),
            german(q.clip.de),Text(q.clip.ar),caption('المصدر: ${q.clip.session} · التسجيلات الأرشيفية FSI'),
          ])),
          const SizedBox(height:12),fullButton('متابعة',busy?null:next),
        ],
      ],
    ])));
  }
}
