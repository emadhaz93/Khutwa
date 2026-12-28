part of 'main.dart';

class StudyTerm {
 const StudyTerm(this.german,this.arabic,this.tip);
 final String german,arabic,tip;
}
const studyTerms=<String,List<StudyTerm>>{
 'a1-kh01-01':[StudyTerm('Guten Tag!','مرحبًا (تحية نهارية)','تحية مهذبة في النهار.'),StudyTerm('Wie bitte?','عفوًا؟ (اطلب إعادة الكلام)','سؤال قصير بنبرة صاعدة.'),StudyTerm('Auf Wiedersehen!','إلى اللقاء (وداع رسمي)','تُستخدم عند المغادرة.')],
 'a1-kh01-02':[StudyTerm('Ich heiße Mariam.','اسمي مريم.','مع ich نستخدم heiße.'),StudyTerm('Wie heißen Sie?','ما اسمك؟ (رسمي)','Sie الرسمية مع heißen.')],
 'a1-kh01-03':[StudyTerm('Ich komme aus Jordanien.','أنا من الأردن.','aus للمصدر.'),StudyTerm('Ich wohne in Amman.','أنا أسكن في عمّان.','in لمكان السكن.')],
 'a1-kh01-04':[StudyTerm('der Vorname','الاسم الأول (مع أداة التعريف)','der Vorname.'),StudyTerm('der Nachname','اسم العائلة (مع أداة التعريف)','der Nachname.'),StudyTerm('Meine Nummer ist sieben.','رقمي سبعة.','sieben = سبعة.')],
 'a1-kh01-05':[StudyTerm('Wo ist Raum drei?','أين القاعة رقم ثلاثة؟','Raum = قاعة.'),StudyTerm('Der Kurs beginnt um neun.','تبدأ الدورة الساعة التاسعة.','um قبل الوقت.')],
 'a1-kh02-01':[StudyTerm('Wie spät ist es?','كم الساعة؟','سؤال عن الوقت.'),StudyTerm('Es ist halb vier.','إنها الثالثة والنصف.','halb vier = 3:30.')],
 'a1-kh02-02':[StudyTerm('am Montag','يوم الاثنين (باستخدام حرف الجر)','am قبل اليوم.'),StudyTerm('am Donnerstag','يوم الخميس (باستخدام حرف الجر)','Donnerstag = الخميس.')],
 'a1-kh02-03':[StudyTerm('Ich stehe früh auf.','أنهض مبكرًا.','aufstehen فعل قابل للانفصال.'),StudyTerm('Ich kaufe ein.','أنا أتسوق.','ein في نهاية الجملة.')],
 'a1-kh02-04':[StudyTerm('Hast du Zeit?','هل لديك وقت؟ (غير رسمي)','الفعل في أول سؤال نعم/لا.'),StudyTerm('Das passt.','هذا مناسب.','رد على اقتراح.')],
 'a1-kh02-05':[StudyTerm('Entschuldige bitte.','اعذرني من فضلك (غير رسمي).','اعتذار بسيط.'),StudyTerm('Geht es um sechs Uhr?','هل يناسب الساعة السادسة؟','um قبل الساعة.')],
 'a1-kh03-01':[StudyTerm('der Apfel','التفاحة (مع أداة التعريف)','مذكر.'),StudyTerm('das Brot','الخبز (مع أداة التعريف)','محايد.'),StudyTerm('Ich möchte einen Apfel.','أود تفاحة (استعمل möchte).','einen للمذكر في Akkusativ.')],
 'a1-kh03-02':[StudyTerm('Was kostet das?','كم سعر هذا؟ (استعمل Was).','kostet للمفرد.'),StudyTerm('der Preis','السعر (مع أداة التعريف)','مذكر.'),StudyTerm('fünfzig','خمسون','fünfzig = 50.')],
 'a1-kh03-03':[StudyTerm('ein Kilo Äpfel','كيلوغرام واحد من التفاح','Kilo محايد.'),StudyTerm('ein Liter Milch','لتر واحد من الحليب','Liter مذكر.'),StudyTerm('die Flasche','الزجاجة (مع أداة التعريف)','الجمع Flaschen.')],
 'a1-kh03-04':[StudyTerm('ohne Zucker','بدون سكر','ohne + Akkusativ.'),StudyTerm('mit Milch','مع الحليب','mit + Dativ.'),StudyTerm('Ich möchte keinen Kaffee.','لا أريد قهوة (استعمل möchte وkein).','keinen للمذكر في Akkusativ.')],
 'a1-kh03-05':[StudyTerm('bar bezahlen','الدفع نقدًا','bar بلا حرف جر هنا.'),StudyTerm('mit Karte','بالبطاقة','mit + Dativ.'),StudyTerm('der Kassenbon','إيصال الصندوق (مع أداة التعريف)','مذكر.')],
 'a1-identity':[StudyTerm('Wo wohnen Sie?','أين تسكن؟ (رسمي)','Wo للمكان.'),StudyTerm('Ich komme aus Jordanien.','أنا من الأردن.','aus للمصدر.')],
 'a1-time':[StudyTerm('am Freitag','يوم الجمعة (باستخدام حرف الجر)','am قبل اليوم.'),StudyTerm('Ich kann am Dienstag nicht.','لا أستطيع يوم الثلاثاء.','nicht للنفي.')],
 'a2-service':[StudyTerm('die Bestellung','الطلب (مع أداة التعريف)','اسم مؤنث.'),StudyTerm('Könnten Sie mir bitte helfen?','هل يمكنك مساعدتي من فضلك؟ (رسمي مهذب)','Konjunktiv II للطلب المهذب.')],
 'b1-study':[StudyTerm('die Aufgabe','المهمة (مع أداة التعريف)','اسم مؤنث.'),StudyTerm('Ich schicke dir die Datei.','أرسل لك الملف.','dir مفعول غير مباشر.')],
 'b2-debate':[StudyTerm('der Vorschlag','الاقتراح (مع أداة التعريف)','اسم مذكر.'),StudyTerm('jedoch','لكن (استخدم أداة الربط jedoch)','للمقابلة بين فكرتين.')],
 'c1-research':[StudyTerm('die Schlussfolgerung','الاستنتاج (مع أداة التعريف)','اسم مؤنث.'),StudyTerm('Die Ergebnisse sind nur eingeschränkt übertragbar.','النتائج قابلة للتعميم بشكل محدود فقط.','صياغة متحفظة.')],
 'c2-interpretation':[StudyTerm('der Einwand','الاعتراض (مع أداة التعريف)','اسم مذكر.'),StudyTerm('Der Einwand ist nicht von der Hand zu weisen.','لا يمكن تجاهل الاعتراض بسهولة.','تعبير اصطلاحي.')],
};
class VocabItem {
 const VocabItem(this.unit,this.index,this.term);
 final AcademyUnit unit;
 final int index;
 final StudyTerm term;
 String get id=>'${unit.id}.$index';
}
List<VocabItem> lessonWords(AcademyUnit unit){
 final terms=studyTerms[unit.id]??const <StudyTerm>[];
 return List.generate(terms.length,(i)=>VocabItem(unit,i,terms[i]));
}
List<VocabItem> levelWords(String level)=>originalCourseUnits.where((u)=>u.level==level).expand(lessonWords).toList();
class WordMemory {
 const WordMemory(this.due,this.box,{this.failed=false});
 final int due,box;
 final bool failed;
 static const intervals=[1,3,7,14,30];
 static WordMemory record(WordMemory? prior,int day,bool correct){
  if(!correct)return WordMemory(day,0,failed:true);
  if(prior!=null&&prior.due>day)return prior;
  final b=prior==null||prior.failed?0:(prior.box+1).clamp(0,intervals.length-1).toInt();
  return WordMemory(day+intervals[b],b);
 }
}
extension WordProgress on Progress {
 WordMemory? wordMemory(VocabItem item){
  final values=prefs.getStringList('adult.word.v1.${item.id}');
  if(values==null||(values.length!=2&&values.length!=3))return null;
  final day=int.tryParse(values[0]),box=int.tryParse(values[1]);
  if(day==null||box==null||box<0||box>=WordMemory.intervals.length)return null;
  return WordMemory(day,box,failed:values.length==3&&values[2]=='1');
 }
 bool wordDue(VocabItem item)=> (wordMemory(item)?.due??currentDay)<=currentDay;
 List<VocabItem> dueWords(String level)=>levelWords(level).where((item)=>wordMemory(item)!=null&&wordDue(item)).toList();

}
class WordPractice extends StatefulWidget{
 const WordPractice({super.key,required this.store,required this.items});
 final Progress store;
 final List<VocabItem> items;
 @override State<WordPractice> createState()=>_WordPracticeState();
}
class _WordPracticeState extends State<WordPractice>{
 final input=TextEditingController();
 int at=0,correct=0;
 bool checked=false,right=false,busy=false;
 String? error;
 VocabItem get item=>widget.items[at];
 Future<void> check()async{
  if(busy||checked||input.text.trim().isEmpty)return;
  FocusScope.of(context).unfocus();
  final matches=DialogueStep.normalize(input.text)==DialogueStep.normalize(item.term.german);
  setState((){busy=true;error=null;});
  try{
   await widget.store.saveWord(item,matches);
   if(mounted)setState((){right=matches;checked=true;if(matches)correct++;});
  }catch(_){if(mounted)setState(()=>error='تعذّر حفظ المراجعة. أعد المحاولة.');}
  finally{if(mounted)setState(()=>busy=false);}
 }
 void next(){setState((){at++;input.clear();checked=false;right=false;error=null;});}
 @override void dispose(){input.dispose();super.dispose();}
 @override Widget build(BuildContext context){
  final done=at>=widget.items.length;
  return Scaffold(appBar:AppBar(title:const Text('ذاكرة الكلمات')),
   body:ListView(padding:const EdgeInsets.all(22),children:done?[
    over('نتيجة الاسترجاع'),gap(12),title('$correct / ${widget.items.length}',size:38),gap(12),
    const Text('الكلمات التي لم تتذكرها تبقى مستحقة للمراجعة. الإجابات الصحيحة تُجدول في الأيام التالية.'),
   ]:[
    LinearProgressIndicator(value:(at+1)/widget.items.length),gap(20),over('استرجع بالألمانية · ${at+1} / ${widget.items.length}'),gap(12),
    title(item.term.arabic,size:25),gap(20),
    TextField(key:const ValueKey('word-input'),controller:input,enabled:!checked&&!busy,textDirection:TextDirection.ltr,
     autocorrect:false,enableSuggestions:false,onChanged:(_)=>setState((){}),onSubmitted:(_)=>check(),
     decoration:const InputDecoration(hintText:'Auf Deutsch …',hintTextDirection:TextDirection.ltr)),
    gap(12),
    if(error!=null)Text(error!,style:const TextStyle(color:rust)),
    if(checked)...[
     gap(10),Text(right?'استرجاع صحيح':'تحتاج إلى مراجعة',style:TextStyle(color:right?positive:rust,fontWeight:FontWeight.bold)),
     gap(8),de(item.term.german,size:23),gap(8),Text(item.term.tip),
     gap(10),small('التصحيح يقارن بصيغة هذه البطاقة، وقد توجد صيغ ألمانية أخرى صحيحة.'),
    ],
   ]),bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(18),child:FilledButton(
     key:const ValueKey('word-action'),onPressed:done?()=>Navigator.pop(context):checked?next:busy||input.text.trim().isEmpty?null:check,
     child:Text(done?'العودة':checked?'التالي':'تحقق من الكلمة')))));
 }
}
// Initial vocabulary retrieval is part of the lesson. Later scheduled reviews
// remain in the review queue rather than blocking new material.
bool lessonExerciseReady(Progress store,AcademyUnit unit)=>
 (store.academyBest(unit.id)??-1)>=(unit.tasks.length*.8).ceil()&&store.mistakes(unit).isEmpty;
bool lessonVocabularyReady(Progress store,AcademyUnit unit)=>lessonWords(unit).every((item){
 final memory=store.wordMemory(item);
 return memory!=null&&!memory.failed;
});
AcademyUnit journeySuggestedUnit(Progress store,String level){
 for(final chapter in khutwaChapters.where((c)=>c.level==level)){
  for(final unit in chapter.lessons){
   if(!lessonExerciseReady(store,unit)||!lessonVocabularyReady(store,unit))return unit;
  }
  if(!lessonExerciseReady(store,chapter.transfer))return chapter.transfer;
 }
 final units=academyUnits.where((u)=>u.level==level).toList();
 return units.firstWhere((u)=>!lessonExerciseReady(store,u)||!lessonVocabularyReady(store,u),orElse:()=>units.first);
}
class LearningJourney extends StatelessWidget{
 const LearningJourney({super.key,required this.unit,required this.store});
 final AcademyUnit unit;
 final Progress store;
 void open(BuildContext context,Widget page)=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>page));
 @override Widget build(BuildContext context)=>ListenableBuilder(listenable:store,builder:(context,_){
  final words=lessonWords(unit);
  final studied=lessonExerciseReady(store,unit);
  final fresh=words.where(store.wordDue).toList();
  final learned=words.where((w)=>store.wordMemory(w)!=null&&!store.wordMemory(w)!.failed).length;
  final chapter1=unit.id.startsWith('a1-kh01');
  final chapter2=unit.id.startsWith('a1-kh02')||unit.id=='a1-time';
  final shopping=unit.id.startsWith('a1-kh03');
  final ready=lessonVocabularyReady(store,unit);
  final count=(studied?1:0)+(ready?1:0);
  final String next=!studied?'ابدأ بالشرح والتطبيق':!ready&&words.isNotEmpty?'ثبّت مفردات الدرس':'جرّب الكلام والموقف العملي';
  return Scaffold(appBar:AppBar(title:Text('جلسة متكاملة · ${unit.level}')),body:ListView(padding:const EdgeInsets.fromLTRB(20,8,20,24),children:[
   over('تعلّم ثم استخدم اللغة'),gap(8),title(unit.name,size:27),gap(8),Text(unit.goal),gap(16),
   Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:tint,borderRadius:BorderRadius.circular(14)),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    Row(children:[Expanded(child:title(next,size:17)),Text('$count / 2',textDirection:TextDirection.ltr,style:const TextStyle(color:accent,fontWeight:FontWeight.bold))]),
    gap(8),LinearProgressIndicator(value:count/2),gap(6),small('الشرح والمفردات فقط · الصوت والمواقف تدريب إضافي'),
    gap(8),FilledButton(key:const ValueKey('journey-next'),onPressed:()=>!studied?open(context,AcademyBrief(unit:unit,store:store)):!ready&&words.isNotEmpty?open(context,WordStudy(store:store,items:fresh)):open(context,VoiceStudio(level:unit.level,customPhrases:words.isEmpty?null:words.map((w)=>VoicePhrase(w.term.german,w.term.arabic,w.term.tip)).toList())),child:const Text('تابع جلستك')),
   ])),gap(16),
   stage(context,1,'افهم وطبّق','الشرح والقواعد والقراءة والاستماع والكتابة',studied?'اجتزت معيار التدريب':'ابدأ الدرس',
    Icons.menu_book_outlined,()=>open(context,AcademyBrief(unit:unit,store:store)),key:const ValueKey('journey-lesson')),
   if(words.isNotEmpty)...[
    stage(context,2,'ثبّت الكلمات','${words.length} عبارات مرتبطة بالموضوع · $learned تم استرجاعها بنجاح',fresh.isEmpty?'تدرّب مرة أخرى':'استرجع من الذاكرة',
      Icons.psychology_outlined,()=>open(context,WordStudy(store:store,items:fresh.isEmpty?words:fresh)),key:const ValueKey('journey-words')),
    stage(context,3,'تكلّم','استمع ثم قارن الكلمات التي يتعرف عليها الجهاز. ليس تقييمًا دقيقًا للمخارج.', 'جرّب صوتك',Icons.mic_none_rounded,
      ()=>open(context,VoiceStudio(level:unit.level,customPhrases:words.map((w)=>VoicePhrase(w.term.german,w.term.arabic,w.term.tip)).toList())),key:const ValueKey('journey-voice')),
   ],
   stage(context,4,'استخدم اللغة في موقف',chapter1?'زيارة مركز اللغة':chapter2?'تغيير موعد':shopping?'طلب القهوة في المقهى':'موقف إضافي من المستوى','ابدأ المحاكاة',Icons.forum_outlined,
     ()=>Navigator.push(context,MaterialPageRoute<void>(builder:(routeContext)=>chapter1?ArrivalMap(store:store):chapter2?AppointmentWorld(store:store):FocusSpace(store:store,initial:shopping?season('A1')[1]:null,onExit:()=>Navigator.pop(routeContext)))),key:const ValueKey('journey-life')),
   gap(12),small('لا يُشترط استخدام الميكروفون. يمكنك إنهاء الجلسة والعودة إليها متى شئت.'),
   if(store.mistakes(unit).isNotEmpty)...[gap(12),OutlinedButton.icon(onPressed:()=>open(context,AcademyRun(unit:unit,store:store,reviewIndices:store.mistakes(unit))),icon:const Icon(Icons.edit_note),label:const Text('صحّح أخطاء الدرس'))],
  ]));
 });
 Widget stage(BuildContext context,int n,String label,String detail,String action,IconData icon,VoidCallback tap,{Key? key}){
  return Padding(padding:const EdgeInsets.only(bottom:13),child:Material(color:surface,borderRadius:BorderRadius.circular(14),child:Padding(
    padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
     Row(children:[Container(width:44,height:44,decoration:BoxDecoration(color:tint,borderRadius:BorderRadius.circular(10)),child:Icon(icon,color:accent)),
       const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[over('0$n'),title(label,size:18)]))]),
     gap(7),small(detail),gap(10),OutlinedButton(key:key,onPressed:tap,child:Text(action)),
    ]))));
 }
}

class WordStudy extends StatefulWidget{
 const WordStudy({super.key,required this.store,required this.items});
 final Progress store;
 final List<VocabItem> items;
 @override State<WordStudy> createState()=>_WordStudyState();
}
class _WordStudyState extends State<WordStudy> with WidgetsBindingObserver{
 int at=0,epoch=0;
 bool playing=false;
 FlutterTts? voice;
 String? problem;
 StudyTerm get term=>widget.items[at].term;
 @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);}
 Future<void> quiet()async{final tts=voice;if(tts==null)return;try{await tts.stop().timeout(const Duration(seconds:2));}catch(_){}}
 @override void didChangeAppLifecycleState(AppLifecycleState state){if(state!=AppLifecycleState.resumed){epoch++;unawaited(quiet());if(mounted)setState(()=>playing=false);}}
 Future<void> speak()async{
  if(playing)return;
  final token=++epoch,words=term.german;
  final tts=voice??=FlutterTts();
  setState((){playing=true;problem=null;});
  try{
   await quiet();if(!mounted||token!=epoch)return;
   await tts.setLanguage('de-DE').timeout(const Duration(seconds:3));if(!mounted||token!=epoch)return;
   await tts.setSpeechRate(widget.store.slow ? .32 : .45).timeout(const Duration(seconds:3));if(!mounted||token!=epoch)return;
   await tts.awaitSpeakCompletion(true).timeout(const Duration(seconds:3));if(!mounted||token!=epoch)return;
   final result=await tts.speak(words).timeout(const Duration(seconds:25));
   if(result==0||result==false)throw StateError('speech');
  }catch(_){if(mounted&&token==epoch)setState(()=>problem='الصوت غير متاح؛ يمكنك متابعة القراءة.');}
  finally{if(mounted&&token==epoch)setState(()=>playing=false);}
 }
 void move(int next){epoch++;unawaited(quiet());setState((){at=next;playing=false;problem=null;});}
 void recall(){epoch++;unawaited(quiet());Navigator.pushReplacement(context,MaterialPageRoute<void>(builder:(_)=>WordPractice(store:widget.store,items:widget.items)));}
 @override void dispose(){WidgetsBinding.instance.removeObserver(this);epoch++;unawaited(quiet());super.dispose();}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('تعرّف على المفردات')),body:ListView(padding:const EdgeInsets.all(22),children:[
  over('استمع واقرأ · ${at+1} / ${widget.items.length}'),gap(10),LinearProgressIndicator(value:(at+1)/widget.items.length),gap(24),
  Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(color:tint,borderRadius:BorderRadius.circular(18)),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   de(term.german,size:28),gap(15),title(term.arabic,size:20),gap(10),Text(term.tip),gap(16),
   OutlinedButton.icon(onPressed:playing?null:speak,icon:const Icon(Icons.volume_up_outlined),label:Text(playing?'جاري الاستماع':'استمع بالألمانية')),
   if(problem!=null)small(problem!),
  ])),gap(14),small('اقرأ العبارة وافهم معناها قبل اختبار الذاكرة. عرض البطاقة لا يُحتسب إجابة صحيحة.'),
  gap(12),if(at>0)TextButton(onPressed:()=>move(at-1),child:const Text('العبارة السابقة')),
 ]),bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(18),child:FilledButton(key:const ValueKey('word-study-next'),
  onPressed:at+1==widget.items.length?recall:()=>move(at+1),child:Text(at+1==widget.items.length?'اختبر ذاكرتك':'العبارة التالية')))));
}
