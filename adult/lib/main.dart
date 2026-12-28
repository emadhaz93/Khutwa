import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';
import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'cases.dart';
import 'package:speech_to_text/speech_to_text.dart';
part 'academy.dart';
part 'voice_studio.dart';
part 'review_book.dart';
part 'study_space.dart';
part 'spoken_dialogue.dart';
part 'restored_course.dart';
part 'course_library.dart';
part 'khutwa_method.dart';
part 'arrival_world.dart';
part 'appointment_world.dart';
part 'language_atlas.dart';
part 'identity.dart';

part 'story_data.dart';
part 'reading.dart';
part 'stories.dart';
part 'learning_journey.dart';

void main() async {WidgetsFlutterBinding.ensureInitialized();SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(statusBarColor:Colors.transparent,statusBarIconBrightness:Brightness.dark,statusBarBrightness:Brightness.light,systemNavigationBarColor:bg,systemNavigationBarIconBrightness:Brightness.dark));runApp(AdultApp(store:Progress(await SharedPreferences.getInstance())));}
class Progress extends ChangeNotifier{
 Progress(this.prefs){try{final data=jsonDecode(prefs.getString('adult.progress.v1')??'{}');if(data is Map){for(final c in cases){final n=data[c.id];if(n is int&&n>=0&&n<=c.steps.length)best[c.id]=n;}}}catch(_){}}
 final SharedPreferences prefs;final best=<String,int>{};
 String get studyLevel{final value=prefs.getString('adult.study.level');return academyLevels.contains(value)?value!:'A1';}
 Future<void> selectLevel(String value)async{if(!academyLevels.contains(value))throw ArgumentError('level');if(!await prefs.setString('adult.study.level',value))throw StateError('save');notifyListeners();}
 int? academyBest(String id)=>prefs.getInt('adult.academy.$id');
 int? get appointmentBest=>prefs.getInt('adult.world.appointment.v1');
 Future<void> saveAppointment(int score)async{if(score<0||score>3)throw ArgumentError('score');if(score<=(appointmentBest??-1))return;if(!await prefs.setInt('adult.world.appointment.v1',score))throw StateError('save');notifyListeners();}
 int? get arrivalBest=>prefs.getInt('adult.world.arrival.v1');
 Set<int> get arrivalMastered{
  final raw=prefs.getStringList('adult.world.arrival.stations.v1')??const <String>[];
  return raw.map(int.tryParse).whereType<int>().where((i)=>i>=0&&i<arrivalStages.length).toSet();
 }
 Future<void> saveArrivalStations(int start,List<bool> results)async{
  if(start<0||results.isEmpty||start+results.length>arrivalStages.length)throw ArgumentError('stations');
  final next=arrivalMastered;
  for(int i=0;i<results.length;i++){if(results[i])next.add(start+i);}
  final ordered=next.toList()..sort();
  if(!await prefs.setStringList('adult.world.arrival.stations.v1',ordered.map((i)=>i.toString()).toList()))throw StateError('save');
  notifyListeners();
 }
 Future<void> saveArrival(int score)async{if(score<0||score>arrivalStages.length)throw ArgumentError('score');if(score<=(arrivalBest??-1))return;if(!await prefs.setInt('adult.world.arrival.v1',score))throw StateError('save');notifyListeners();}
 int? spokenBest(CaseFile c)=>prefs.getInt('adult.spoken.${c.id}');
 Future<void> saveSpoken(CaseFile c,int score)async{if(score<0||score>c.steps.length)throw ArgumentError('score');if(score<=(spokenBest(c)??-1))return;if(!await prefs.setInt('adult.spoken.${c.id}',score))throw StateError('save');notifyListeners();}
 List<int> mistakes(AcademyUnit unit){
  try{final raw=prefs.getStringList('adult.mistakes.${unit.id}')??const <String>[];final indices=raw.map(int.tryParse).whereType<int>().where((i)=>i>=0&&i<unit.tasks.length).toSet().toList()..sort();return indices;}catch(_){return [];}
 }
 Future<void> updateMistakes(AcademyUnit unit,List<int> attempted,List<String> answers)async{
  if(attempted.length!=answers.length||attempted.toSet().length!=attempted.length||attempted.any((i)=>i<0||i>=unit.tasks.length))throw ArgumentError('invalid review');
  final next=mistakes(unit).toSet();
  for(int i=0;i<attempted.length;i++){final index=attempted[i];if(unit.tasks[index].matches(answers[i])){next.remove(index);}else{next.add(index);}}
  final ordered=next.toList()..sort();
  if(!await prefs.setStringList('adult.mistakes.${unit.id}',ordered.map((i)=>i.toString()).toList()))throw StateError('save');
  notifyListeners();
 }
 Future<void> saveAcademy(String id,int score,int total)async{if(score<0||score>total)throw ArgumentError('score');if(score<=(academyBest(id)??-1))return;if(!await prefs.setInt('adult.academy.$id',score))throw StateError('save');notifyListeners();}
 Future<void> record(CaseFile c,int score)async{
  if(score<0||score>c.steps.length)throw ArgumentError('score');
  if(best.containsKey(c.id)&&best[c.id]!>=score)return;
  final next={...best,c.id:score};if(!await prefs.setString('adult.progress.v1',jsonEncode(next)))throw StateError('save');
  best.addAll(next);notifyListeners();
 }
 Future<void> saveWord(VocabItem item,bool correct)async{
  final next=WordMemory.record(wordMemory(item),currentDay,correct);
  if(!await prefs.setStringList('adult.word.v1.${item.id}',['${next.due}','${next.box}',next.failed?'1':'0']))throw StateError('word');
  notifyListeners();
 }
 Future<void> setReading(String key,bool value)async{
   if(!await prefs.setBool('read.$key',value))throw StateError('reading');
   notifyListeners();
 }
 Future<void> saveStep(Scene s,int step,bool helped)async{
   if(step<0||step>2)throw ArgumentError('step');
   if(!await prefs.setString('scene.${s.level}',s.id)||
      !await prefs.setBool('help.${s.id}',helped)||
      !await prefs.setInt('phase.${s.id}',step))throw StateError('step');
 }
 Future<void> finishScene(Scene s,bool solo,{int? day})async{
   final today=day??currentDay;
   final next=recall(s)?.next(today,solo)??Recall(today+1,0,solo);
   if(!await prefs.setStringList(_story(s.id),['${next.due}','${next.strength}',solo?'1':'0']))throw StateError('review');
   await saveStep(s,0,false);
   notifyListeners();
 }
}
class CaseRow extends StatelessWidget{
 const CaseRow({super.key,required this.c,required this.best,required this.onTap});final CaseFile c;final int? best;final VoidCallback onTap;
 @override Widget build(BuildContext context)=>Column(children:[ListTile(contentPadding:EdgeInsets.zero,onTap:onTap,title:title(c.title,size:17),subtitle:small('${c.level} · ${best==null?'لم تبدأ بعد':'أفضل نتيجة $best / ${c.steps.length}'}'),trailing:const Icon(Icons.chevron_left,color:accent)),const Divider(color:surface)]);
}
class Brief extends StatelessWidget{
 const Brief({super.key,required this.c,required this.store});final CaseFile c;final Progress store;
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(c.level)),body:ListView(padding:const EdgeInsets.all(22),children:[
  over('CASE / ${c.id.toUpperCase()}'),gap(12),title(c.title,size:30),gap(10),Text(c.context),gap(22),title('هدفك',size:18),gap(6),Text(c.goal),gap(24),title('عبارات تساعدك',size:19),gap(12),
  for(final n in c.notes)...[de(n.$1,size:18),gap(5),small(n.$2),gap(13),const Divider(color:surface),gap(8)],
  gap(12),small('خمس خطوات. اختر الرد أو اكتب عبارة. ستتلقى تفسيرًا لغويًا بعد كل إجابة. التصحيح الكتابي يقبل الصيغ المدرجة فقط؛ ليس تقييمًا حرًا بالذكاء الاصطناعي.'),gap(18),OutlinedButton.icon(onPressed:()=>Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>SpokenDialogue(c:c,store:store))),icon:const Icon(Icons.mic_none_rounded),label:const Text('حوار بلا خيارات · صوت أو كتابة')),gap(8),small('تدريب حرّ الإدخال، مع مقارنة بصيغ مؤلفة مسبقًا. ليس مكالمة حقيقية أو امتحان نطق.'),if(store.spokenBest(c)!=null)small('أفضل نتيجة للحوار بلا خيارات: ${store.spokenBest(c)} / ${c.steps.length}'),
 ]),bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(18),child:FilledButton(onPressed:()=>Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>Session(c:c,store:store))),child:const Text('ادخل الحوار')))));
}
class Session extends StatefulWidget{
 const Session({super.key,required this.c,required this.store});final CaseFile c;final Progress store;
 @override State<Session> createState()=>_SessionState();
}
class _SessionState extends State<Session>{
 final input=TextEditingController();final tts=FlutterTts();int index=0,score=0;String selected='';bool checked=false,right=false,busy=false,done=false;String? failure;
 final responses=<String>[];
 final feedbackKey=GlobalKey();
 int audioEpoch=0;Future<void> audioQueue=Future.value();
 DialogueStep? get previous=>index==0?null:widget.c.steps[index-1];
 String get prompt=>previous!=null&&!previous!.matches(responses[index-1])&&step.repairLine!=null?step.repairLine!:step.line;
 DialogueStep get step=>widget.c.steps[index];
 List<String> get choices {final options=step.options;if(options.isEmpty)return options;final shift=(index+cases.indexOf(widget.c)+1)%options.length;return [...options.skip(shift),...options.take(shift)];}
 void listen(){final token=++audioEpoch;final text=prompt;audioQueue=audioQueue.then((_)async{try{await tts.stop().timeout(const Duration(seconds:2));if(!mounted||token!=audioEpoch)return;await tts.setLanguage('de-DE').timeout(const Duration(seconds:2));if(!mounted||token!=audioEpoch)return;await tts.setSpeechRate(.43).timeout(const Duration(seconds:2));if(!mounted||token!=audioEpoch)return;await tts.speak(text).timeout(const Duration(seconds:3));}catch(_){if(mounted&&token==audioEpoch)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('الصوت غير متاح على هذا الجهاز.')));}});}
 void check(){FocusScope.of(context).unfocus();final value=step.writing?input.text:selected;if(value.trim().isEmpty||checked)return;setState((){right=step.matches(value);if(right)score++;responses.add(value);checked=true;});
  WidgetsBinding.instance.addPostFrameCallback((_){final target=feedbackKey.currentContext;if(mounted&&target!=null){Scrollable.ensureVisible(target,alignment:0.15,duration:MediaQuery.of(context).disableAnimations?Duration.zero:const Duration(milliseconds:220));}});
 }
 void stopAudio(){audioEpoch++;audioQueue=audioQueue.then((_)async{try{await tts.stop().timeout(const Duration(seconds:2));}catch(_){}});}
 Future<void> advance()async{if(!checked||busy)return;stopAudio();if(index+1<widget.c.steps.length){setState((){index++;selected='';input.clear();checked=false;});return;}
  setState((){busy=true;failure=null;});try{await widget.store.record(widget.c,score);if(mounted)setState(()=>done=true);}catch(_){if(mounted)setState(()=>failure='تعذر الحفظ. أعد المحاولة.');}finally{if(mounted)setState(()=>busy=false);}
 }
 @override void dispose(){input.dispose();stopAudio();super.dispose();}
 @override Widget build(BuildContext context){
  if(done)return Scaffold(appBar:AppBar(title:const Text('نتيجة المحاكاة')),body:ListView(padding:const EdgeInsets.all(22),children:[over('SESSION REPORT'),gap(),title('$score / ${widget.c.steps.length}',size:42),small('إجابات صحيحة من المحاولة الأولى · تم حفظ أفضل نتيجة'),gap(20),for(int i=0;i<responses.length;i++)...[
   title(widget.c.steps[i].matches(responses[i])?'إجابة صحيحة':'تحتاج مراجعة',size:15),gap(5),if(!widget.c.steps[i].matches(responses[i]))... [small('ردك:'),de(responses[i],size:16),gap(7),small('صياغة مناسبة:')],de(widget.c.steps[i].answer,size:17),small(widget.c.steps[i].feedback),gap(13),const Divider(color:surface),
  ],gap(),FilledButton(onPressed:()=>Navigator.pop(context),child:const Text('العودة للمواقف'))]));
  return Scaffold(appBar:AppBar(title:Text('${index+1} / ${widget.c.steps.length}'),actions:[Padding(padding:const EdgeInsetsDirectional.only(end:18),child:Center(child:over(widget.c.level)))]),body:SingleChildScrollView(key:ValueKey(index),padding:const EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   LinearProgressIndicator(value:(index+(checked?1:0))/widget.c.steps.length,color:accent,backgroundColor:surface),gap(24),
   if(previous!=null&&step.repairLine!=null&&!previous!.matches(responses[index-1]))... [small('طلب الطرف الآخر توضيحًا بعد ردك السابق.'),gap(8)],
   over('DIALOGUE'),gap(8),block(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Row(children:[Expanded(child:over(step.speaker.toUpperCase())),IconButton(onPressed:busy?null:listen,tooltip:'استمع',icon:const Icon(Icons.volume_up_outlined,color:accent))]),gap(8),de(prompt,size:23)])),gap(22),
   title(step.task,size:19),gap(12),
   if(step.writing)TextField(controller:input,enabled:!checked,textDirection:TextDirection.ltr,onChanged:(_)=>setState((){}),decoration:const InputDecoration(hintText:'Antwort auf Deutsch …',border:OutlineInputBorder()))
   else for(final option in choices)Padding(padding:const EdgeInsets.only(bottom:9),child:OutlinedButton(style:OutlinedButton.styleFrom(padding:const EdgeInsets.all(15),alignment:Alignment.centerLeft,backgroundColor:selected==option?const Color(0xffdfe8ff):surface,side:BorderSide(color:selected==option?accent:const Color(0xffc8c7c4)),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(12))),onPressed:checked?null:()=>setState(()=>selected=option),child:de(option,size:16))),
   if(checked)...[gap(),KeyedSubtree(key:feedbackKey,child:block(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Text(right?'إجابة صحيحة':'صياغة مقترحة',style:TextStyle(color:right?accent:rust,fontWeight:FontWeight.w800)),gap(8),de(step.answer,size:17),gap(8),Text(step.feedback),gap(8),small(right?step.consequence:'بعد التصحيح: ${step.consequence}')])) )],
   if(failure!=null)Text(failure!,style:const TextStyle(color:rust)),
  ])),bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(18),child:FilledButton(onPressed:busy?null:checked?advance:(step.writing?input.text.trim().isNotEmpty:selected.isNotEmpty)?check:null,child:Text(checked?(index==widget.c.steps.length-1?'احفظ النتيجة':'تابع الحوار'):'تحقق من ردك')))));
 }
}
