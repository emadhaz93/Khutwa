part of 'main.dart';
// Ordered word comparison only; it does not analyze acoustic pronunciation.
class SpokenWordComparison {
  const SpokenWordComparison(this.expected,this.extra);
  final List<String> expected,extra;
  static List<String> _tokens(String s)=>s.toLowerCase()
    .split(RegExp(r'[\s.,!?;:…„“”"()،؟]+')).where((w)=>w.isNotEmpty).toList();
  static SpokenWordComparison compare(String model,String response){
    final a=_tokens(model),b=_tokens(response);
    final dp=List.generate(a.length+1,(_)=>List<int>.filled(b.length+1,0));
    for(int i=a.length-1;i>=0;i--){
      for(int j=b.length-1;j>=0;j--){
        dp[i][j]=a[i]==b[j]?1+dp[i+1][j+1]:
          (dp[i+1][j]>=dp[i][j+1]?dp[i+1][j]:dp[i][j+1]);
      }
    }
    final missing=<String>[],extra=<String>[];
    int i=0,j=0;
    while(i<a.length&&j<b.length){
      if(a[i]==b[j]){i++;j++;}
      else if(dp[i+1][j]>=dp[i][j+1]){missing.add(a[i++]);}
      else{extra.add(b[j++]);}
    }
    missing.addAll(a.skip(i));extra.addAll(b.skip(j));
    return SpokenWordComparison(List.unmodifiable(missing),List.unmodifiable(extra));
  }
}

class SpeakingPage extends StatefulWidget{
  const SpeakingPage({super.key,required this.unit,required this.phrases,this.title,this.level});
  final String? title,level;
  final Unit unit;final List<List<String>> phrases;
  @override State<SpeakingPage> createState()=>_SpeakingPageState();
}
class _SpeakingPageState extends State<SpeakingPage>{
  final SpeechToText speech=SpeechToText();
  int at=0;bool busy=false,ready=false,translation=true,finalResult=false;
  final typed = TextEditingController();
  bool writing = false;
  bool speechDisclosureAccepted=false;
  int request = 0;
  String heard='',message='';
  List<String> get phrase=>widget.phrases[at];
  @override void dispose(){request++; typed.dispose(); if (ready) speech.cancel(); super.dispose();}
  void checkTyped() {
    if (typed.text.trim().isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {heard = typed.text.trim(); finalResult = true; message = '';});
  }
  void switchMode() {
    request++;
    if (ready) speech.cancel();
    setState(() {
      writing = !writing;
      typed.clear(); heard = ''; message = ''; finalResult = false;
    });
  }
  Future<void> toggle()async{
    if(busy)return;
    if(speech.isListening){await speech.stop();if(mounted)setState((){});return;}
    if(!speechDisclosureAccepted){
      setState(()=>busy=true);
      final agreed=await academyConfirmSpeech(context);
      if(!mounted)return;
      setState((){busy=false;speechDisclosureAccepted=agreed;});
      if(!agreed||writing)return;
    }
    final id = ++request;
    setState((){busy=true;heard='';message='';finalResult=false;});
    try{
      if(!ready){
        ready=await speech.initialize(onStatus:(s){if(mounted)setState((){});},onError:(e){if(mounted && !writing)setState(()=>message='تعذر التقاط الكلام. تحقق من إذن الميكروفون وخدمة التعرّف على الكلام.');});
      }
      if(!mounted || id != request)return;
      if(!ready)throw StateError('Speech unavailable');
      final locales=await speech.locales();
      final supported=locales.where((v)=>germanCourseLanguage.matchesLocale(v.localeId)).toList();
      final preferred=germanCourseLanguage.preferredLocale(supported.map((v)=>v.localeId));
      if(preferred==null)throw StateError('Course language unavailable');
      final locale=supported.firstWhere((v)=>v.localeId==preferred);
      if(!mounted || id != request)return;
      await speech.listen(localeId:locale.localeId,listenFor:const Duration(seconds:15),pauseFor:const Duration(seconds:3),onResult:(r){if(mounted && id==request)setState((){heard=r.recognizedWords;finalResult=r.finalResult;});});
    }catch(_){if(mounted && !writing)setState(()=>message='التعرّف على الألمانية غير متاح. فعّل اللغة الألمانية وأذونات الميكروفون في جهازك.');}
    if(mounted)setState(()=>busy=false);
  }
  Future<void> next()async{
    request++; if (ready) await speech.cancel();
    if(!mounted)return;
    if(at+1==widget.phrases.length){Navigator.pop(context);return;}
    setState((){at++;typed.clear();heard='';message='';finalResult=false;translation=true;});
  }
  @override Widget build(BuildContext context){
    final listening=speech.isListening;
    final exact=finalResult&&heard.isNotEmpty&&Exercise.normalize(heard)==Exercise.normalize(phrase[0]);
    final articleTip=finalResult && !exact && Exercise.normalize(phrase[0]).contains('einen kaffee') &&
      RegExp(r'\bein kaffee\b').hasMatch(Exercise.normalize(heard));
    final difference=finalResult && heard.isNotEmpty && !exact ? SpokenWordComparison.compare(phrase[0],heard) : null;
    return Scaffold(appBar:AppBar(title:Text(widget.title ?? widget.unit.title),actions:[Padding(padding:const EdgeInsetsDirectional.only(end:14),child:Center(child:badge(widget.level ?? widget.unit.level)))]),
      body:ListView(padding:const EdgeInsets.all(20),children:[
        progress((at+1)/widget.phrases.length),const SizedBox(height:35),
        Center(child:IconButton.filledTonal(onPressed:listening?null:()=>speak(context,phrase[0]),icon:const Icon(Icons.volume_up_rounded,size:29),tooltip:'استمع إلى الجملة')),
        const SizedBox(height:20),Text(phrase[0],textDirection:TextDirection.ltr,textAlign:TextAlign.center,style:const TextStyle(fontFamily:'NotoSans',fontSize:27,fontWeight:FontWeight.w800,color:ink)),
        const SizedBox(height:9),if(translation)Text(phrase[1],textAlign:TextAlign.center,style:const TextStyle(color:muted,fontSize:16)),
        const SizedBox(height:28),
        if (writing) ...[
          TextField(controller:typed, textDirection:TextDirection.ltr, autocorrect:false,
            enableSuggestions:false, onSubmitted:(_)=>checkTyped(),
            onChanged:(_){if(heard.isNotEmpty)setState((){heard=''; finalResult=false;});},
            decoration:const InputDecoration(labelText:'اكتب الجملة بالألمانية',border:OutlineInputBorder())),
          const SizedBox(height:10),
          fullButton('قارن إجابتي', checkTyped),
        ] else ...[
        Center(child:Stack(alignment:Alignment.center,children:[
          for(final diameter in [150.0,126.0,102.0])Container(width:diameter,height:diameter,decoration:BoxDecoration(shape:BoxShape.circle,border:Border.all(color:teal.withValues(alpha:listening ? 0.27 : 0.12),width:3))),
          Semantics(button:true,label:listening?'إيقاف التسجيل':'اضغط وتحدث',child:Material(color:teal,shape:const CircleBorder(),elevation:4,child:InkWell(customBorder:const CircleBorder(),onTap:busy?null:toggle,child:SizedBox(width:86,height:86,child:Icon(listening?Icons.stop_rounded:Icons.mic_rounded,size:43,color:Colors.white))))),
        ])),
        const SizedBox(height:12),Text(listening?'أستمع إليك…':'اضغط وتحدث',textAlign:TextAlign.center,style:const TextStyle(color:teal,fontWeight:FontWeight.w700,fontSize:16)),
        ],
        Center(child:TextButton.icon(
          onPressed:busy?null:switchMode,icon:Icon(writing?Icons.mic_none:Icons.keyboard_outlined),
          label:Text(writing?'استخدم الميكروفون':'تدرّب بالكتابة'))),
        if(!writing)Center(child:TextButton.icon(
          onPressed:busy||listening?null:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>VoiceReplayPage(model:phrase[0],translation:phrase[1]))),
          icon:const Icon(Icons.hearing),label:const Text('سجّل صوتك واستمع إليه'))),
        if(heard.isNotEmpty)...[const SizedBox(height:12),panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[caption(writing?'كتبت':'النص الذي التقطه الجهاز'),german(heard),if(finalResult)Text(exact?'طابقت الجملة المطلوبة.':articleTip?'نقول einen Kaffee لأن Kaffee اسم مذكّر في حالة النصب.':'قارن إجابتك بالمثال وحاول مجددًا.')]),color:exact?mint:Colors.white)],
        if(difference!=null && (difference.expected.isNotEmpty||difference.extra.isNotEmpty))...[
          const SizedBox(height:12),
          panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            heading('قارن الكلمات'),
            if(difference.expected.isNotEmpty)...[
              caption('كلمات النموذج التي لم تطابق ترتيب إجابتك'),
              Wrap(spacing:6,runSpacing:6,children:[
                for(final word in difference.expected)
                  OutlinedButton.icon(onPressed:listening?null:()=>speak(context,word),
                    icon:const Icon(Icons.volume_up_outlined,size:16),label:german(word,size:15)),
              ]),
            ],
            if(difference.extra.isNotEmpty)...[
              const SizedBox(height:8),caption('كلمات إضافية أو مختلفة في إجابتك'),
              german(difference.extra.join(' '),size:17),
            ],
            const SizedBox(height:8),
            caption('هذه مقارنة نصية للكلمات، وليست تحديدًا لأخطاء الأصوات أو تقييمًا للنطق.'),
          ])),
        ],
        if(message.isNotEmpty)...[const SizedBox(height:12),panel(Text(message),color:const Color(0xffffeee4))],
        const SizedBox(height:16),Row(children:[Expanded(child:OutlinedButton.icon(onPressed:listening?null:()=>speak(context,phrase[0]),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع'))),const SizedBox(width:9),Expanded(child:OutlinedButton.icon(onPressed:()=>setState(()=>translation=!translation),icon:const Icon(Icons.translate),label:const Text('ترجمة')))]),
        const SizedBox(height:15),caption('التعرّف على النص يعتمد على خدمة الكلام في جهازك وقد يحتاج إلى اتصال. ليس تقييمًا علميًا لدقة النطق ولا يمنح نقاطًا للدرس.')
      ]),bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(16),child:fullButton(at+1==widget.phrases.length?'إنهاء التدريب':'التالي',busy?null:next,icon:Icons.arrow_forward_rounded))));
  }
}
