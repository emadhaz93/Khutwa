part of 'main.dart';

class AcademyDictationItem{
  const AcademyDictationItem(this.unit,this.de,this.ar,this.note);
  final String unit,de,ar,note;
  bool accepts(String value)=>Exercise({'kind':'write','q':'','answer':de,'why':note}).accepts(value);
}
const academyDictation=[
  AcademyDictationItem('greetings','Guten Morgen!','صباح الخير!','Morgen اسم يُكتب بحرف كبير.'),
  AcademyDictationItem('introduce','Ich wohne in Berlin.','أسكن في برلين.','wohne مع ich وin قبل المدينة.'),
  AcademyDictationItem('cafe','Ein Wasser, bitte.','ماء من فضلك.','Wasser اسم محايد.'),
  AcademyDictationItem('family','Das ist meine Mutter.','هذه أمي.','meine مع Mutter المؤنثة.'),
  AcademyDictationItem('numbers','Das kostet zehn Euro.','هذا يكلف عشرة يورو.','zehn تعني عشرة.'),
  AcademyDictationItem('time','Ich komme um acht Uhr.','سآتي الساعة الثامنة.','um قبل وقت الموعد.'),
  AcademyDictationItem('station','Wo ist der Bahnhof?','أين محطة القطار؟','Bahnhof اسم مذكر.'),
  AcademyDictationItem('food','Die Rechnung, bitte.','الحساب من فضلك.','Rechnung اسم مؤنث.'),
  AcademyDictationItem('shopping','Die Jacke ist teuer.','السترة غالية.','teuer تعني غالي الثمن.'),
  AcademyDictationItem('directions','Biegen Sie links ab.','انعطف يسارًا.','الفعل المنفصل abbiegen.'),
  AcademyDictationItem('routine','Ich stehe früh auf.','أنهض باكرًا.','auf في نهاية الجملة.'),
  AcademyDictationItem('work','Ich lerne Deutsch.','أتعلم الألمانية.','Deutsch اسم اللغة.'),
  AcademyDictationItem('health','Ich habe kein Fieber.','ليست لدي حمى.','kein ينفي وجود الحمى.'),
];

class AcademyDictationPage extends StatefulWidget{
  const AcademyDictationPage({super.key,required this.l,this.playOverride,this.onlyUnit});
  final Learning l;
  final String? onlyUnit;
  final Future<bool> Function(String)? playOverride;
  @override State<AcademyDictationPage> createState()=>_AcademyDictationPageState();
}
class _AcademyDictationPageState extends State<AcademyDictationPage>{
  final input=TextEditingController();
  final player=HumanReferencePlayer();
  final tts=FlutterTts();
  late final bank=HumanVoiceBank.load();
  int at=0,score=0;
  bool heard=false,busy=false,checked=false,right=false,finished=false;
  String error='';
  late final items=widget.onlyUnit==null?academyDictation:academyDictation.where((i)=>i.unit==widget.onlyUnit).toList();
  AcademyDictationItem get item=>items[at];
  @override void dispose(){
    input.dispose();
    unawaited(player.close().catchError((Object _){}));
    if(widget.playOverride==null)unawaited(tts.stop().then<void>((_){}).catchError((Object _){}));
    super.dispose();
  }
  Future<void> play(HumanClip? clip)async{
    if(busy||finished)return;
    setState((){busy=true;error='';});
    try{
      if(widget.playOverride!=null){
        if(!await widget.playOverride!(item.de))throw StateError('unavailable');
      }else if(clip!=null){
        await player.play(clip.file);
      }else{
        final available=await tts.isLanguageAvailable(germanCourseLanguage.voiceLocale);
        if(available!=true&&available!=1)throw StateError('unavailable');
        await tts.setLanguage(germanCourseLanguage.voiceLocale);await tts.setSpeechRate(.36);
        if(!mounted)return;
        final value=await tts.speak(item.de);
        if(value!=1&&value!=true)throw StateError('unavailable');
      }
      if(mounted)setState(()=>heard=true);
    }catch(_){if(mounted)setState(()=>error='الصوت غير متاح. فعّل الصوت الألماني ثم حاول مجددًا.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> check()async{
    if(busy||checked||!heard||input.text.trim().isEmpty)return;
    FocusScope.of(context).unfocus();
    final result=item.accepts(input.text);
    setState((){busy=true;error='';});
    try{
      await saveAcademyAnswer(widget.l,'dictation',item.unit,result);
      if(mounted)setState((){checked=true;right=result;if(right)score++;});
    }catch(_){if(mounted)setState(()=>error='تعذّر حفظ الإجابة. حاول مرة أخرى.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> next()async{
    if(busy||!checked)return;
    setState(()=>busy=true);
    try{await player.stop();if(widget.playOverride==null)await tts.stop();}catch(_){}
    if(!mounted)return;
    setState((){busy=false;if(at+1==items.length){finished=true;}else{
      at++;input.clear();heard=false;checked=false;right=false;error='';
    }});
  }
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),
    child:Builder(builder:(context)=>Scaffold(appBar:AppBar(title:const Text('الإملاء الألماني')),
      body:GlassBackdrop(child:ListView(key:ValueKey(at),padding:const EdgeInsets.all(16),children:[
        if(finished)...[
          LinaCoach(title:'أكملت تدريب الإملاء',message:'أجبت عن $score من ${items.length} جملة دون رؤية النص.',mood:'cheer'),
          const SizedBox(height:12),
          PrismAction(label:'العودة إلى التدريب',onTap:()=>Navigator.pop(context),icon:Icons.arrow_back_rounded),
        ]else...[
          Row(children:[Expanded(child:progress(at/items.length)),const SizedBox(width:8),PrismRatio(done:at+1,total:items.length)]),
          const SizedBox(height:12),
          GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            heading('استمع واكتب ما تسمعه'),
            FutureBuilder<HumanVoiceBank>(future:bank,builder:(context,snapshot){
              final clip=snapshot.data?.match(item.de);
              final ready=snapshot.connectionState==ConnectionState.done||widget.playOverride!=null;
              return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
                caption(clip==null?'صوت الجهاز عند توفره':'تسجيل بشري · ${clip.session}'),
                TextButton.icon(onPressed:busy||!ready?null:()=>play(clip),icon:const Icon(Icons.headphones_rounded),label:const Text('استمع إلى الإملاء')),
              ]);
            }),
            if(error.isNotEmpty)Text(error),
            TextField(controller:input,enabled:heard&&!checked&&!busy,textDirection:TextDirection.ltr,
              autocorrect:false,enableSuggestions:false,onChanged:(_)=>setState((){}),decoration:const InputDecoration(hintText:'Deutsch …',border:OutlineInputBorder())),
            if(checked)...[
              const SizedBox(height:12),heading(right?'أحسنت!':'قارن كتابتك بالنموذج'),
              german(item.de),Text(item.ar),Text(item.note),
            ],
          ])),
          const SizedBox(height:8),caption('تدريب على الإملاء، يتسامح مع علامات الترقيم وحالة الحروف وبدائل لوحة المفاتيح ä/ae وö/oe وü/ue وß/ss. لا يغيّر درجة المنهج.'),
        ],
      ])),
      bottomNavigationBar:finished?null:SafeArea(child:Padding(padding:const EdgeInsets.all(16),child:PrismAction(
        label:checked?(at+1==items.length?'النتيجة':'التالي'):'تحقق من الإملاء',
        onTap:busy?null:checked?next:heard&&input.text.trim().isNotEmpty?check:null,icon:Icons.arrow_forward_rounded))),
    )));
}
