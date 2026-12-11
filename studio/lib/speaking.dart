part of 'main.dart';
class SpeakingPage extends StatefulWidget{
  const SpeakingPage({super.key,required this.unit,required this.phrases});
  final Unit unit;final List<List<String>> phrases;
  @override State<SpeakingPage> createState()=>_SpeakingPageState();
}
class _SpeakingPageState extends State<SpeakingPage>{
  final SpeechToText speech=SpeechToText();
  int at=0;bool busy=false,ready=false,translation=true,finalResult=false;
  String heard='',message='';
  List<String> get phrase=>widget.phrases[at];
  @override void dispose(){speech.cancel();super.dispose();}
  Future<void> toggle()async{
    if(busy)return;
    if(speech.isListening){await speech.stop();if(mounted)setState((){});return;}
    if(!ready){
      final accepted=await showDialog<bool>(context:context,builder:(context)=>AlertDialog(title:const Text('استخدام الميكروفون'),content:const Text('عند بدء التدريب، تلتقط خدمة التعرّف على الكلام في جهازك صوتك وتحوله إلى نص. قد ترسل الخدمة الصوت إلى خوادم مزودها حسب إعدادات الجهاز. لا يحفظ خطوة تسجيلًا صوتيًا، ويمكنك استخدام باقي الدروس دون الميكروفون.'),actions:[TextButton(onPressed:()=>Navigator.pop(context,false),child:const Text('ليس الآن')),FilledButton(onPressed:()=>Navigator.pop(context,true),child:const Text('أوافق وأتابع'))]));
      if(accepted!=true||!mounted)return;
    }
    setState((){busy=true;heard='';message='';finalResult=false;});
    try{
      if(!ready){
        ready=await speech.initialize(onStatus:(s){if(mounted)setState((){});},onError:(e){if(mounted)setState(()=>message='تعذر التقاط الكلام. تحقق من إذن الميكروفون وخدمة التعرّف على الكلام.');});
      }
      if(!ready)throw StateError('Speech unavailable');
      final locales=await speech.locales();
      final german=locales.where((v)=>v.localeId.toLowerCase().startsWith('de')).toList();
      if(german.isEmpty)throw StateError('German unavailable');
      final locale=german.firstWhere((v)=>v.localeId.replaceAll('_','-').toLowerCase()=='de-de',orElse:()=>german.first);
      await speech.listen(localeId:locale.localeId,listenFor:const Duration(seconds:15),pauseFor:const Duration(seconds:3),onResult:(r){if(mounted)setState((){heard=r.recognizedWords;finalResult=r.finalResult;});});
    }catch(_){if(mounted)setState(()=>message='التعرّف على الألمانية غير متاح. فعّل اللغة الألمانية وأذونات الميكروفون في جهازك.');}
    if(mounted)setState(()=>busy=false);
  }
  Future<void> next()async{
    await speech.cancel();
    if(!mounted)return;
    if(at+1==widget.phrases.length){Navigator.pop(context);return;}
    setState((){at++;heard='';message='';finalResult=false;translation=true;});
  }
  @override Widget build(BuildContext context){
    final listening=speech.isListening;
    final exact=finalResult&&heard.isNotEmpty&&Exercise.normalize(heard)==Exercise.normalize(phrase[0]);
    return Scaffold(appBar:AppBar(title:Text(widget.unit.title),actions:[Padding(padding:const EdgeInsetsDirectional.only(end:14),child:Center(child:badge(widget.unit.level)))]),
      body:ListView(padding:const EdgeInsets.all(20),children:[
        progress((at+1)/widget.phrases.length),const SizedBox(height:35),
        Center(child:IconButton.filledTonal(onPressed:listening?null:()=>speak(context,phrase[0]),icon:const Icon(Icons.volume_up_rounded,size:29),tooltip:'استمع إلى الجملة')),
        const SizedBox(height:20),Text(phrase[0],textDirection:TextDirection.ltr,textAlign:TextAlign.center,style:const TextStyle(fontFamily:'NotoSans',fontSize:27,fontWeight:FontWeight.w800,color:ink)),
        const SizedBox(height:9),if(translation)Text(phrase[1],textAlign:TextAlign.center,style:const TextStyle(color:muted,fontSize:16)),
        const SizedBox(height:28),
        Center(child:Stack(alignment:Alignment.center,children:[
          for(final diameter in [150.0,126.0,102.0])Container(width:diameter,height:diameter,decoration:BoxDecoration(shape:BoxShape.circle,border:Border.all(color:teal.withValues(alpha:listening ? 0.27 : 0.12),width:3))),
          Semantics(button:true,label:listening?'إيقاف التسجيل':'اضغط وتحدث',child:Material(color:teal,shape:const CircleBorder(),elevation:4,child:InkWell(customBorder:const CircleBorder(),onTap:busy?null:toggle,child:SizedBox(width:86,height:86,child:Icon(listening?Icons.stop_rounded:Icons.mic_rounded,size:43,color:Colors.white))))),
        ])),
        const SizedBox(height:12),Text(listening?'استمع إليك…':'اضغط وتحدث',textAlign:TextAlign.center,style:const TextStyle(color:teal,fontWeight:FontWeight.w700,fontSize:16)),
        if(heard.isNotEmpty)...[const SizedBox(height:12),panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[caption('النص الذي التقطه الجهاز'),german(heard),if(finalResult)Text(exact?'التقط الجهاز الجملة المطلوبة.':'قارن الجملة الملتقطة بالنص الأصلي وحاول مجددًا.')]),color:exact?mint:Colors.white)],
        if(message.isNotEmpty)...[const SizedBox(height:12),panel(Text(message),color:const Color(0xffffeee4))],
        const SizedBox(height:16),Row(children:[Expanded(child:OutlinedButton.icon(onPressed:listening?null:()=>speak(context,phrase[0]),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع'))),const SizedBox(width:9),Expanded(child:OutlinedButton.icon(onPressed:()=>setState(()=>translation=!translation),icon:const Icon(Icons.translate),label:const Text('ترجمة')))]),
        const SizedBox(height:15),caption('التعرّف على النص يعتمد على خدمة الكلام في جهازك وقد يحتاج إلى اتصال. ليس تقييمًا علميًا لدقة النطق ولا يمنح نقاطًا للدرس.')
      ]),bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(16),child:fullButton(at+1==widget.phrases.length?'إنهاء التدريب':'التالي',busy?null:next,icon:Icons.arrow_back_rounded))));
  }
}
