part of 'main.dart';

class VoicePhrase {
 const VoicePhrase(this.text,this.meaning,this.tip);
 final String text,meaning,tip;
}
const voiceLessons={
 'A1':[
  VoicePhrase('Guten Morgen. Ich heiße Samir.','صباح الخير. اسمي سمير.','استمع إلى النبر على المقطع الأول في Morgen، وإلى صوت ch في Ich.'),
  VoicePhrase('Wo wohnen Sie?','أين تسكن؟','مدّ صوت o في wohnen، وانتبه إلى نبرة السؤال.'),
  VoicePhrase('Ich habe am Montag einen Termin.','لدي موعد يوم الاثنين.','ركّز على النبر في Termin وعلى الفصل بين الكلمات.'),
 ],
 'A2':[
  VoicePhrase('Könnten Sie mir bitte helfen?','هل يمكنك مساعدتي من فضلك؟','استمع إلى ö في Könnten، وإلى اختلاف طول الحركات.'),
  VoicePhrase('Ich würde gern einen Termin vereinbaren.','أود تحديد موعد.','انطق vereinbaren في أجزاء، ثم صل الجملة كاملة.'),
  VoicePhrase('Seit einer Woche warte ich auf meine Bestellung.','أنتظر طلبي منذ أسبوع.','لاحظ ch في Woche وich؛ الصوتان مختلفان بحسب الحركة السابقة.'),
 ],
 'B1':[
  VoicePhrase('Falls du Zeit hast, könnten wir uns morgen treffen.','إذا كان لديك وقت، يمكن أن نلتقي غدًا.','توقف توقفًا قصيرًا بعد الجملة الشرطية.'),
  VoicePhrase('Ich schicke dir die Datei, damit du sie prüfen kannst.','أرسل لك الملف لكي تراجعه.','شدّد على الملف والغرض من الإرسال.'),
  VoicePhrase('Obwohl es schwierig war, haben wir eine Lösung gefunden.','رغم الصعوبة وجدنا حلًا.','افصل الجزأين بنبرة مناسبة عند الفاصلة.'),
 ],
 'B2':[
  VoicePhrase('Zwar ist der Vorschlag günstig, jedoch nicht nachhaltig.','المقترح اقتصادي، لكنه غير مستدام.','أبرز التناقض بين günstig وnachhaltig.'),
  VoicePhrase('Eine Entscheidung hängt von den verfügbaren Daten ab.','القرار يعتمد على البيانات المتوفرة.','لاحظ فصل ab في نهاية الجملة.'),
  VoicePhrase('Unter diesen Voraussetzungen wäre eine Änderung vertretbar.','في ظل هذه الشروط يمكن تبرير تغيير.','قسّم Voraussetzungen إلى مقاطع قبل نطقها كاملة.'),
 ],
 'C1':[
  VoicePhrase('Daraus lässt sich kein eindeutiger Schluss ziehen.','لا يمكن استخلاص استنتاج حاسم من ذلك.','انتبه إلى صوت ei في eindeutig وإلى طول الجملة.'),
  VoicePhrase('Die Ergebnisse sind nur eingeschränkt übertragbar.','النتائج قابلة للتعميم بشكل محدود فقط.','انقل التحفظ بالتشديد على eingeschränkt.'),
  VoicePhrase('Der Einwand betrifft vielmehr die Reichweite der Schlussfolgerung.','الاعتراض يتعلق بالأحرى بنطاق الاستنتاج.','ركّز على vielmehr لتوضيح التصحيح في المعنى.'),
 ],
 'C2':[
  VoicePhrase('Der Einwand ist nicht von der Hand zu weisen.','لا يمكن تجاهل الاعتراض بسهولة.','اقرأ التعبير كوحدة اصطلاحية، لا كلمة كلمة.'),
  VoicePhrase('Die Diskussion erschöpft sich in bloßen Absichtserklärungen.','النقاش لا يتعدى مجرد إعلان النوايا.','أبرز bloßen للتعبير عن النقد الضمني.'),
  VoicePhrase('Eine derartige Schlussfolgerung wäre angesichts der Befunde verfrüht.','استنتاج كهذا سابق لأوانه بالنظر إلى النتائج.','قسّم الجملة إلى وحدات معنى مع نبرة متحفظة.'),
 ],
};

// Levenshtein word alignment. This measures the recognizer's transcript,
// never accent, phoneme quality, or fluency.
class VoiceWord {
 const VoiceWord(this.expected,this.heard,this.kind);
 final String expected,heard,kind;
}
List<VoiceWord> compareVoice(String expected,String heard){
 List<String> words(String s)=>s.toLowerCase().replaceAll(RegExp(r'[^a-zäöüß0-9\s]'),' ').trim().split(RegExp(r'\s+')).where((w)=>w.isNotEmpty).toList();
 final a=words(expected),b=words(heard);
 final dp=List.generate(a.length+1,(_)=>List<int>.filled(b.length+1,0));
 for(int i=0;i<=a.length;i++){dp[i][0]=i;}
 for(int j=0;j<=b.length;j++){dp[0][j]=j;}
 for(int i=1;i<=a.length;i++){for(int j=1;j<=b.length;j++){
  final values=[dp[i-1][j]+1,dp[i][j-1]+1,dp[i-1][j-1]+(a[i-1]==b[j-1]?0:1)]..sort();
  dp[i][j]=values.first;
 }}
 final out=<VoiceWord>[];int i=a.length,j=b.length;
 while(i>0||j>0){
  if(i>0&&j>0&&dp[i][j]==dp[i-1][j-1]+(a[i-1]==b[j-1]?0:1)){out.add(VoiceWord(a[i-1],b[j-1],a[i-1]==b[j-1]?'match':'different'));i--;j--;}
  else if(i>0&&dp[i][j]==dp[i-1][j]+1){out.add(VoiceWord(a[i-1],'','missing'));i--;}
  else{out.add(VoiceWord('',b[j-1],'extra'));j--;}
 }
 return out.reversed.toList();
}
abstract class VoiceInput {
 bool get listening;
 Future<bool> prepare(void Function(String) status,void Function(String) error);
 Future<void> start(void Function(String,bool) result);
 Future<void> stop();
 Future<void> cancel();
}
class DeviceVoiceInput implements VoiceInput{
 final engine=SpeechToText();String? german;
 @override bool get listening=>engine.isListening;
 @override Future<bool> prepare(void Function(String) status,void Function(String) error)async{
  if(!await engine.initialize(onStatus:status,onError:(e)=>error(e.errorMsg))){return false;}
  final locales=(await engine.locales()).where((l)=>l.localeId.toLowerCase().startsWith('de')).toList();
  if(locales.isEmpty)return false;
  german=locales.firstWhere((l)=>l.localeId.replaceAll('_','-').toLowerCase()=='de-de',orElse:()=>locales.first).localeId;return true;
 }
 @override Future<void> start(void Function(String,bool) result)async{await engine.listen(localeId:german,listenFor:const Duration(seconds:20),pauseFor:const Duration(seconds:3),onResult:(r)=>result(r.recognizedWords,r.finalResult));}
 @override Future<void> stop()async{await engine.stop();}
 @override Future<void> cancel()async{await engine.cancel();}
}
class VoiceStudio extends StatefulWidget{
 const VoiceStudio({super.key,required this.level,this.voice,this.customPhrases});
 final String level;final VoiceInput? voice;final List<VoicePhrase>? customPhrases;
 @override State<VoiceStudio> createState()=>_VoiceStudioState();
}
class _VoiceStudioState extends State<VoiceStudio> with WidgetsBindingObserver{
 late final VoiceInput voice=widget.voice??DeviceVoiceInput();final tts=FlutterTts();
 int at=0,epoch=0;bool busy=false,consent=false,prepared=false,finalResult=false,active=false,playing=false;String heard='',message='';
 List<VoicePhrase> get phrases=>widget.customPhrases??voiceLessons[widget.level]!;
 VoicePhrase get phrase=>phrases[at];
 @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);}
 Future<void> quiet()async{try{await tts.stop().timeout(const Duration(seconds:2));}catch(_){}}
 Future<void> cancelVoice()async{try{await voice.cancel().timeout(const Duration(seconds:2));}catch(_){}}
 @override void didChangeAppLifecycleState(AppLifecycleState state){if(state==AppLifecycleState.paused||state==AppLifecycleState.hidden||state==AppLifecycleState.detached){epoch++;cancelVoice();quiet();if(mounted)setState((){active=false;busy=false;playing=false;});}}
 Future<void> listen()async{
  if(busy||active||playing)return;final token=++epoch;setState(()=>playing=true);
  try{await quiet();if(!mounted||token!=epoch)return;await tts.setLanguage('de-DE');if(!mounted||token!=epoch)return;await tts.setSpeechRate(.4);if(!mounted||token!=epoch)return;await tts.awaitSpeakCompletion(true);if(!mounted||token!=epoch)return;await tts.speak(phrase.text).timeout(const Duration(seconds:30));}
  catch(_){if(mounted&&token==epoch)setState(()=>message='تعذر تشغيل النطق الألماني على الجهاز.');}
  finally{if(mounted&&token==epoch)setState(()=>playing=false);}
 }
 Future<void> toggle()async{
  if(busy||playing)return;
  if(active||voice.listening){setState(()=>busy=true);try{await voice.stop().timeout(const Duration(seconds:3));}catch(_){}if(mounted)setState((){active=false;busy=false;});return;}
  final token=++epoch;setState(()=>busy=true);
  try{
   if(!consent){
    final approved=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('إذن الميكروفون'),content:const Text('يحوّل نظام التعرّف على الكلام في جهازك صوتك إلى نص. قد يرسل مزوّد النظام الصوت إلى خوادمه. لا يحفظ خطوة تسجيلًا أو نصًا في حسابك. يمكنك متابعة الدراسة دون الميكروفون.'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('إلغاء')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('أوافق'))]));
    if(approved!=true||!mounted||token!=epoch)return;consent=true;
   }
   await quiet();if(!mounted||token!=epoch)return;
   setState((){heard='';message='';finalResult=false;});
   if(!prepared){
    prepared=await voice.prepare((status){if(mounted&&status!='listening'&&!busy){setState(()=>active=voice.listening);}},(err){if(mounted){setState((){active=false;message='لم يتم التقاط الكلام. تحقق من الميكروفون وخدمة الألمانية.';});}}).timeout(const Duration(seconds:15));
   }
   if(!mounted||token!=epoch)return;
   if(!prepared)throw StateError('German unavailable');
   setState(()=>active=true);
   await voice.start((value,finalValue){if(mounted&&token==epoch){setState((){heard=value;finalResult=finalValue;if(finalValue)active=false;});}}).timeout(const Duration(seconds:8));
   if(mounted&&token==epoch&&!finalResult)setState(()=>active=voice.listening);
  }catch(_){if(mounted&&token==epoch)setState((){active=false;message='التعرّف على الألمانية غير متاح. تحقق من الأذونات وإعدادات اللغة.';});}
  finally{if(mounted&&token==epoch)setState(()=>busy=false);}
 }
 void next(){if(busy||active||playing)return;epoch++;cancelVoice();quiet();if(at+1==phrases.length){Navigator.pop(context);return;}setState((){at++;heard='';message='';finalResult=false;});}
 @override void dispose(){WidgetsBinding.instance.removeObserver(this);epoch++;cancelVoice();quiet();super.dispose();}
 @override Widget build(BuildContext context){
  final words=finalResult&&heard.trim().isNotEmpty?compareVoice(phrase.text,heard):<VoiceWord>[];
  final matched=words.where((w)=>w.kind=='match').length;
  return Scaffold(appBar:AppBar(title:Text('استوديو النطق · ${widget.level}')),body:SingleChildScrollView(padding:const EdgeInsets.all(22),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   over('VOICE STUDIO / 0${at+1}'),gap(12),LinearProgressIndicator(value:(at+1)/phrases.length,color:accent,backgroundColor:surface),gap(22),
   block(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[small('استمع إلى الجملة ثم كرّرها'),gap(12),de(phrase.text,size:26),gap(10),Text(phrase.meaning),gap(14),OutlinedButton.icon(onPressed:busy||active||playing?null:listen,icon:const Icon(Icons.volume_up_outlined),label:Text(playing?'جاري التشغيل':'استمع إلى النطق'))])),
   gap(22),Center(child:Semantics(button:true,label:active?'أوقف التقاط الصوت':'تحدث بالألمانية',child:InkWell(onTap:busy||playing?null:toggle,borderRadius:BorderRadius.circular(60),child:Container(width:98,height:98,decoration:BoxDecoration(shape:BoxShape.circle,color:active?rust:accent,boxShadow:[BoxShadow(color:accent.withValues(alpha:.15),blurRadius:24,spreadRadius:9)]),child:Icon(active?Icons.stop_rounded:Icons.mic_none_rounded,size:42,color:bg))))),
   gap(12),Center(child:Text(active?'أستمع إليك…':busy?'جاري التهيئة…':'اضغط وتحدث',style:const TextStyle(fontWeight:FontWeight.w700))),gap(18),
   if(message.isNotEmpty)...[Text(message,style:const TextStyle(color:rust)),gap()],
   if(heard.isNotEmpty)...[block(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[small(finalResult?'النص الذي التقطه الجهاز':'النص أثناء التحدث'),gap(7),de(heard,size:20),if(words.isNotEmpty)...[gap(),Text('الكلمات المطابقة: $matched / ${words.where((w)=>w.expected.isNotEmpty).length}'),gap(8),Directionality(textDirection:TextDirection.ltr,child:Wrap(spacing:7,runSpacing:7,children:[for(final w in words)Chip(label:Text(w.kind=='match'?w.expected:w.kind=='extra'?'+ ${w.heard}':w.kind=='missing'?'${w.expected} (—)':'${w.heard} → ${w.expected}',style:TextStyle(color:w.kind=='match'?accent:rust)),backgroundColor:surface)])),gap(8),small('المقارنة مبنية على النص الذي تعرّف عليه الجهاز، وقد يخطئ. ليست علامة لنطق الحروف أو الطلاقة.')]])),gap()],
   title('ملاحظة لغوية',size:18),gap(7),Text(phrase.tip),gap(),small('لا يتم حفظ التسجيل أو النص الملتقط في خطوة. التقييم هنا مقارنة نصية، وليس امتحان محادثة أو مكالمة حية.'),
  ])),bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(18),child:FilledButton(onPressed:busy||active||playing?null:next,child:Text(at+1==phrases.length?'إنهاء التدريب':'العبارة التالية')))));
 }
}
