part of 'main.dart';

bool matchesSpoken(DialogueStep step,String reply){
 if(reply.trim().isEmpty)return false;
 return [step.answer,...step.accepted].any((answer){
  final aligned=compareVoice(answer,reply);
  return aligned.isNotEmpty&&aligned.every((w)=>w.kind=='match');
 });
}
class SpokenDialogue extends StatefulWidget{
 const SpokenDialogue({super.key,required this.c,required this.store,this.voice});
 final CaseFile c;final Progress store;final VoiceInput? voice;
 @override State<SpokenDialogue> createState()=>_SpokenDialogueState();
}
class _SpokenDialogueState extends State<SpokenDialogue> with WidgetsBindingObserver{
 final input=TextEditingController(),tts=FlutterTts(),feedback=GlobalKey();
 late final VoiceInput voice=widget.voice??DeviceVoiceInput();
 final responses=<String>[],prompts=<String>[];final matches=<bool>[],assists=<bool>[];
 int at=0,epoch=0;bool checked=false,hint=false,busy=false,active=false,playing=false,consent=false,prepared=false,done=false,saving=false;String notice='';
 DialogueStep get step=>widget.c.steps[at];
 String get prompt=>at>0&&!matches[at-1]&&step.repairLine!=null?step.repairLine!:step.line;
 int get score=>List.generate(matches.length,(i)=>matches[i]&&!assists[i]?1:0).fold(0,(a,b)=>a+b);
 @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);}
 Future<void> silence()async{try{await tts.stop().timeout(const Duration(seconds:2));}catch(_){}}
 Future<void> cancelVoice()async{try{await voice.cancel().timeout(const Duration(seconds:2));}catch(_){}}
 @override void didChangeAppLifecycleState(AppLifecycleState state){if(state==AppLifecycleState.paused||state==AppLifecycleState.hidden||state==AppLifecycleState.detached){epoch++;cancelVoice();silence();if(mounted)setState((){busy=false;active=false;playing=false;});}}
 Future<void> listen(String text)async{
  if(active||busy||playing||saving)return;final token=++epoch;setState(()=>playing=true);
  try{await silence();if(!mounted||token!=epoch)return;await tts.setLanguage('de-DE').timeout(const Duration(seconds:3));if(!mounted||token!=epoch)return;await tts.setSpeechRate(.43).timeout(const Duration(seconds:3));if(!mounted||token!=epoch)return;await tts.awaitSpeakCompletion(true).timeout(const Duration(seconds:3));if(!mounted||token!=epoch)return;await tts.speak(text).timeout(const Duration(seconds:35));}
  catch(_){if(mounted&&token==epoch)setState(()=>notice='تعذر تشغيل الصوت. يمكنك قراءة الرسالة.');}
  finally{if(mounted&&token==epoch)setState(()=>playing=false);}
 }
 Future<void> mic()async{
  if(checked||busy||playing||saving)return;
  if(active||voice.listening){setState(()=>busy=true);try{await voice.stop().timeout(const Duration(seconds:3));}catch(_){}if(mounted)setState((){busy=false;active=false;});return;}
  final token=++epoch;setState(()=>busy=true);
  try{
   if(!consent){final allow=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('إذن الميكروفون'),content:const Text('تستخدم خطوة خدمة التعرّف على الكلام في الجهاز. قد يعالج مزوّد الخدمة الصوت على خوادمه. لا يحفظ التطبيق التسجيل أو نص الحوار؛ تُحفظ النتيجة فقط. الكتابة متاحة دون الميكروفون.'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('إلغاء')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('أوافق'))]));if(allow!=true||!mounted||token!=epoch)return;consent=true;}
   await silence();if(!mounted||token!=epoch)return;
   if(!prepared){prepared=await voice.prepare((status){if(mounted&&!busy&&status!='listening')setState(()=>active=voice.listening);},(_){if(mounted)setState((){active=false;notice='تعذر التقاط الكلام، جرّب الكتابة أو أعد المحاولة.';});}).timeout(const Duration(seconds:15));}
   if(!mounted||token!=epoch)return;if(!prepared)throw StateError('speech unavailable');
   FocusScope.of(context).unfocus();setState((){notice='';active=true;input.clear();});
   await voice.start((value,finalValue){if(mounted&&token==epoch)setState((){input.text=value;if(finalValue)active=false;});}).timeout(const Duration(seconds:8));
   if(mounted&&token==epoch)setState(()=>active=voice.listening);
  }catch(_){if(mounted&&token==epoch)setState((){active=false;notice='خدمة الألمانية غير متاحة. يمكنك إدخال ردك كتابةً.';});}
  finally{if(mounted&&token==epoch)setState(()=>busy=false);}
 }
 void check(){
  if(checked||busy||active||playing||input.text.trim().isEmpty)return;
  FocusScope.of(context).unfocus();
  setState((){prompts.add(prompt);responses.add(input.text.trim());matches.add(matchesSpoken(step,input.text));assists.add(hint);checked=true;});
  WidgetsBinding.instance.addPostFrameCallback((_){if(!mounted)return;final target=feedback.currentContext;if(target!=null)Scrollable.ensureVisible(target,alignment:.12,duration:const Duration(milliseconds:180));});
 }
 Future<void> next()async{
  if(!checked||saving||playing)return;epoch++;cancelVoice();silence();
  if(at+1<widget.c.steps.length){setState((){at++;checked=false;hint=false;notice='';input.clear();});return;}
  setState(()=>saving=true);try{await widget.store.saveSpoken(widget.c,score);if(mounted)setState(()=>done=true);}catch(_){if(mounted)setState(()=>notice='تعذر حفظ النتيجة. أعد المحاولة.');}finally{if(mounted)setState(()=>saving=false);}
 }
 @override void dispose(){WidgetsBinding.instance.removeObserver(this);epoch++;cancelVoice();silence();input.dispose();super.dispose();}
 @override Widget build(BuildContext context){
  if(done)return Scaffold(appBar:AppBar(title:const Text('تقرير الحوار')),body:ListView(padding:const EdgeInsets.all(22),children:[
   over('DIALOGUE REPORT'),gap(12),title('$score / ${widget.c.steps.length}',size:42),small('الردود المطابقة دون مساعدة · تم حفظ أفضل نتيجة مستقلة عن المحاكاة التقليدية.'),gap(20),
   for(int i=0;i<responses.length;i++)...[
    Text('${i+1}. ${matches[i]?(assists[i]?'مطابق بمساعدة':'مطابق'):'بحاجة لمراجعة'}',style:TextStyle(color:matches[i]?accent:rust,fontWeight:FontWeight.w700)),
    gap(6),de(prompts[i],size:17),gap(6),small('ردك'),de(responses[i],size:17),gap(6),small('صياغة مقترحة'),de(widget.c.steps[i].answer,size:17),small(widget.c.steps[i].feedback),gap(12),const Divider(color:surface),
   ],
   small('المطابقة النصية لا تقيس الطلاقة أو دقة النطق. قد توجد ردود سليمة غير مدرجة.'),
  ]),bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(18),child:FilledButton(onPressed:()=>Navigator.pop(context),child:const Text('العودة للمواقف')))));
  return Scaffold(appBar:AppBar(title:Text('حوار بلا خيارات · ${widget.c.level}')),body:SingleChildScrollView(key:ValueKey(at),padding:const EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   over('ROLEPLAY / ${at+1}'),gap(8),LinearProgressIndicator(value:(at+(checked?1:0))/widget.c.steps.length),gap(12),
   if(at>0)ExpansionTile(title:const Text('ما سبق في الحوار'),children:[for(int i=0;i<at;i++)Padding(padding:const EdgeInsets.only(bottom:12),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[small(widget.c.steps[i].speaker),de(prompts[i],size:16),small('أنت'),de(responses[i],size:16)]))]),
   Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:surface,borderRadius:BorderRadius.circular(24),border:Border.all(color:const Color(0x33ffffff))),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    Row(children:[const CircleAvatar(backgroundColor:accent,foregroundColor:bg,child:Icon(Icons.person_outline)),const SizedBox(width:12),Expanded(child:over(step.speaker.toUpperCase())),IconButton(onPressed:busy||active||playing?null:()=>listen(prompt),icon:const Icon(Icons.volume_up_outlined),tooltip:'استمع للطرف الآخر')]),gap(10),de(prompt,size:22),
   ])),gap(18),small('مهمتك'),title(step.task,size:19),gap(12),
   TextField(key:const ValueKey('spoken-reply'),controller:input,enabled:!checked&&!active&&!busy&&!playing,textDirection:TextDirection.ltr,maxLines:3,onChanged:(_)=>setState((){}),decoration:const InputDecoration(hintText:'Deine Antwort …',border:OutlineInputBorder())),
   gap(10),if(!checked)Row(children:[Expanded(child:OutlinedButton.icon(onPressed:busy||playing?null:mic,icon:Icon(active?Icons.stop_rounded:Icons.mic_none_rounded),label:Text(active?'أوقف الالتقاط':'تحدث بالألمانية'))),const SizedBox(width:8),IconButton(onPressed:busy||active||playing||hint?null:()=>setState(()=>hint=true),icon:const Icon(Icons.lightbulb_outline),tooltip:'اعرض مساعدة')]),
   if(hint&&!checked)...[gap(10),block(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[small('مساعدة · لا تحتسب هذه المهمة ضمن الردود المستقلة'),gap(6),de(step.answer,size:18)]))],
   if(checked)...[gap(12),KeyedSubtree(key:feedback,child:block(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Text(matches.last?'رد مطابق':'رد غير مطابق للصيغ المدرجة',style:TextStyle(color:matches.last?accent:rust,fontWeight:FontWeight.w700)),gap(8),de(step.answer,size:20),gap(8),Text(step.feedback),gap(8),small(matches.last?step.consequence:'قد يكون ردك صحيحًا بطريقة أخرى. قارن بالصياغة المقترحة.'),OutlinedButton.icon(onPressed:playing?null:()=>listen(step.answer),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع للرد المقترح'))])))],
   if(notice.isNotEmpty)...[gap(),Text(notice,style:const TextStyle(color:rust))],
   gap(10),small('محاكاة مؤلفة مسبقًا؛ لا تُرسل الردود إلى نموذج ذكاء اصطناعي. يمكن تعديل النص الملتقط قبل التحقق.'),
  ])),bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(18),child:FilledButton(onPressed:busy||active||playing||saving?null:checked?next:input.text.trim().isEmpty?null:check,child:Text(checked?(at+1==widget.c.steps.length?'احفظ نتيجة الحوار':'تابع الحوار'):'تحقق من ردك')))));
 }
}
