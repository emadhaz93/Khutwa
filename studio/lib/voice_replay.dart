part of 'main.dart';

/// Local, temporary practice recording. No upload or pronunciation score.
abstract class PracticeAudio {
  Future<bool> start();
  Future<bool> finish();
  Future<void> play();
  Future<void> erase();
  Future<void> close();
}

class LocalPracticeAudio implements PracticeAudio {
  AudioRecorder? _recorder;
  AudioPlayer? _player;
  Directory? _directory;
  String? _file;
  bool _recording=false;

  @override Future<bool> start()async{
    await erase();
    final recorder=_recorder??=AudioRecorder();
    if(!await recorder.hasPermission())return false;
    _directory??=await Directory.systemTemp.createTemp('khutwa-voice-');
    final path='${_directory!.path}/attempt.m4a';
    await recorder.start(const RecordConfig(encoder:AudioEncoder.aacLc,numChannels:1),path:path);
    _recording=true;
    return true;
  }
  @override Future<bool> finish()async{
    if(!_recording)return false;
    try{
      _file=await _recorder!.stop();
      return _file!=null && await File(_file!).exists() && await File(_file!).length()>0;
    }finally{_recording=false;}
  }
  @override Future<void> play()async{
    final path=_file;
    if(path==null)throw StateError('No recording');
    final player=_player??=AudioPlayer();
    await player.stop();
    await player.play(DeviceFileSource(path));
  }
  @override Future<void> erase()async{
    await _player?.stop();
    if(_recording){
      try{await _recorder?.cancel();}finally{_recording=false;}
    }
    _file=null;
    final folder=_directory;
    if(folder!=null && await folder.exists())await folder.delete(recursive:true);
    _directory=null;
  }
  @override Future<void> close()async{
    try{await erase();}finally{
      try{await _recorder?.dispose();}finally{await _player?.dispose();}
    }
  }
}

class VoiceReplayPage extends StatefulWidget{
  const VoiceReplayPage({super.key,required this.model,required this.translation,this.audio,this.reference,this.onSelfReview});
  final String model,translation;
  final PracticeAudio? audio;
  final HumanClip? reference;
  final Future<void> Function(bool needsPractice)? onSelfReview;
  @override State<VoiceReplayPage> createState()=>_VoiceReplayPageState();
}
class _VoiceReplayPageState extends State<VoiceReplayPage> with WidgetsBindingObserver{
  late final PracticeAudio audio=widget.audio??LocalPracticeAudio();
  final referencePlayer=HumanReferencePlayer();
  bool recording=false,hasTake=false,busy=false,foreground=true,replayed=false,reviewSaved=false;
  String message='';
  Timer? limit;
  Future<void>? operation;
  @override void initState(){
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  void perform(Future<void> Function() action){
    if(busy||!mounted)return;
    setState(()=>busy=true);
    operation=()async{
      try{await action();}
      catch(_){
        try{await audio.erase();}catch(_){}
        if(mounted)setState((){recording=false;hasTake=false;message='تعذّر تشغيل الميكروفون أو التسجيل. حاول مرة أخرى.';});
      }finally{
        if(!foreground){
          limit?.cancel();
          try{await audio.erase();}catch(_){}
          if(mounted)setState((){recording=false;hasTake=false;});
        }
        if(mounted)setState(()=>busy=false);
      }
    }();
  }

  void start()=>perform(()async{
    if(!foreground)return;
    await referencePlayer.stop();
    final ok=await audio.start();
    if(!mounted||!foreground){await audio.erase();return;}
    setState((){recording=ok;hasTake=false;replayed=false;reviewSaved=false;message=ok?'':'يلزم السماح باستخدام الميكروفون.';});
    if(ok)limit=Timer(const Duration(seconds:20),stop);
  });

  void stop()=>perform(()async{
    limit?.cancel();
    final ok=await audio.finish();
    if(mounted)setState((){recording=false;hasTake=ok;message=ok?'':'لم يُحفظ تسجيل صالح. أعد المحاولة.';});
  });
  void play()=>perform(()async{
    if(!hasTake)return;
    await referencePlayer.stop();
    await audio.play();
    if(mounted)setState(()=>replayed=true);
  });
  Future<void> selfReview(bool needsPractice)async{
    if(busy||!hasTake||!replayed||reviewSaved||widget.onSelfReview==null)return;
    setState(()=>busy=true);
    try{
      await widget.onSelfReview!(needsPractice);
      if(mounted)setState((){reviewSaved=true;message='حُفظ تقييمك الذاتي دون حفظ التسجيل.';});
    }catch(_){if(mounted)setState(()=>message='تعذّر حفظ التقييم الذاتي. حاول مرة أخرى.');}
    finally{
      if(!foreground){
        try{await audio.erase();}catch(_){}
        if(mounted)setState((){recording=false;hasTake=false;replayed=false;});
      }
      if(mounted)setState(()=>busy=false);
    }
  }
  void erase()=>perform(()async{
    limit?.cancel();
    await audio.erase();
    if(mounted)setState((){recording=false;hasTake=false;replayed=false;reviewSaved=false;message='';});
  });

  @override void didChangeAppLifecycleState(AppLifecycleState state){
    if(state==AppLifecycleState.resumed){foreground=true;return;}
    if(state==AppLifecycleState.paused||state==AppLifecycleState.detached){
      unawaited(referencePlayer.stop().catchError((Object _){}));
      foreground=false;
      if(!busy)erase();
    }
  }
  @override void dispose(){
    WidgetsBinding.instance.removeObserver(this);
    limit?.cancel();
    unawaited(referencePlayer.close().catchError((Object _){}));
    final pending=operation;
    ()async{try{await pending;}finally{try{await audio.close();}catch(_){}}}();
    super.dispose();
  }

  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('سجّل صوتك')),
    body:ListView(padding:const EdgeInsets.all(18),children:[
      panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        heading('استمع ثم قل الجملة'),
        const SizedBox(height:10),
        german(widget.model,size:25,weight:FontWeight.w800),
        const SizedBox(height:6),Text(widget.translation),
        const SizedBox(height:12),
        OutlinedButton.icon(onPressed:busy||recording?null:()=>perform(()async{
          if(widget.reference!=null){await referencePlayer.play(widget.reference!.file);}else{await speak(context,widget.model,slow:true);}
        }),icon:const Icon(Icons.volume_up_outlined),label:Text(widget.reference==null?'استمع إلى النموذج ببطء':'استمع إلى التسجيل البشري')),
      ]),color:mint),
      const SizedBox(height:16),
      panel(Column(children:[
        Icon(recording?Icons.mic:Icons.mic_none,size:48,color:teal),
        const SizedBox(height:12),
        heading(recording?'جارٍ تسجيل المحاولة':'قارن صوتك بنفسك'),
        const SizedBox(height:12),
        const Text('اختياري: تسجيل محلي مؤقت للمقارنة بنفسك. يمكنك حذف التسجيل في أي وقت.'),
        const SizedBox(height:8),
        fullButton(recording?'أوقف التسجيل':hasTake?'أعد التسجيل':'ابدأ التسجيل',busy?null:recording?stop:start),
        if(hasTake&&!recording)...[
          const SizedBox(height:8),
          OutlinedButton.icon(onPressed:busy?null:play,icon:const Icon(Icons.play_arrow),label:const Text('استمع إلى تسجيلك')),
          TextButton.icon(onPressed:busy?null:erase,icon:const Icon(Icons.delete_outline),label:const Text('احذف التسجيل')),
        ],
        if(widget.onSelfReview!=null&&hasTake&&replayed&&!recording)...[
          const Divider(),heading('كيف وجدت نطقك؟'),
          caption('تقييمك الشخصي بعد الاستماع، وليس تحليلًا آليًا للصوت.'),
          OutlinedButton.icon(onPressed:busy||reviewSaved?null:()=>selfReview(true),icon:const Icon(Icons.refresh),label:const Text('أحتاج إلى مزيد من التدريب')),
          OutlinedButton.icon(onPressed:busy||reviewSaved?null:()=>selfReview(false),icon:const Icon(Icons.check),label:const Text('أصبحت أكثر ارتياحًا للنطق')),
        ],
        if(message.isNotEmpty)Text(message),
      ])),
      const SizedBox(height:15),
      caption('التسجيل اختياري ومحلي ومؤقت، حتى 20 ثانية. يُحذف عند مغادرة الشاشة أو حذف المحاولة. لا يُرفع إلى خادم ولا يحصل على درجة نطق آلية.'),
    ]));
}
