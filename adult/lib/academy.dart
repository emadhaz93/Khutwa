part of 'main.dart';

// Independently authored course tasks; level tags are instructional targets,
// not a certification. Exact/accepted written variants are scored locally.
enum SkillKind { reading, listening, writing }
class AcademyTask{
 const AcademyTask(this.kind,this.source,this.question,this.options,this.answer,this.explanation,{this.alternatives=const []});
 final SkillKind kind;final String source,question,answer,explanation;final List<String> options,alternatives;
 bool matches(String value)=>[answer,...alternatives].any((a)=>DialogueStep.normalize(a)==DialogueStep.normalize(value));
 String get label=>switch(kind){SkillKind.reading=>'قراءة',SkillKind.listening=>'استماع',SkillKind.writing=>'كتابة'};
}
class AcademyUnit{
 const AcademyUnit(this.id,this.name,this.goal,this.notes,this.tasks,{this.seconds=0});
 final String id,name,goal;final List<(String,String)> notes;final List<AcademyTask> tasks;final int seconds;
 bool get exam=>seconds>0;
}
const academyUnits=[
 AcademyUnit('a1-identity','التعارف والبيانات الشخصية','تعرّف بنفسك، افهم بيانات شخص آخر، واسأل عن مكان السكن.',[
 ('Ich heiße … / Ich bin …','للاسم استخدم heißen أو sein. الضمير ich يأخذ غالبًا نهاية الفعل -e.'),
 ('Woher kommen Sie? / Wo wohnen Sie?','Woher للسؤال عن المصدر، وWo للسؤال عن المكان. في السؤال بأداة استفهام يأتي الفعل في المرتبة الثانية.'),
 ('Ich komme aus Jordanien. Ich wohne in Amman.','aus للتعبير عن البلد الذي أتيت منه، وin لمكان السكن.'),
 ],[
 AcademyTask(SkillKind.reading,'Hallo! Ich heiße Nora. Ich komme aus Österreich, aber ich wohne jetzt in Leipzig.','أين تسكن نورا الآن؟',['In Leipzig.','In Österreich.','In Berlin.'],'In Leipzig.','wohne jetzt تحدد مكان السكن الحالي، بخلاف komme aus.'),
 AcademyTask(SkillKind.listening,'Guten Tag. Mein Name ist Karim Haddad. Ich wohne in Köln.','ما المدينة التي سمعتها؟',['Bonn','Köln','Hamburg'],'Köln','Ich wohne in Köln تعني أسكن في كولونيا.'),
 AcademyTask(SkillKind.writing,'','اكتب: أنا من الأردن.',[],'Ich komme aus Jordanien.','مع ich نستخدم komme، ثم aus للتعبير عن المصدر.',alternatives:['Ich bin aus Jordanien.']),
 AcademyTask(SkillKind.reading,'Name: Anna Weber\nWohnort: Bonn\nSprache: Deutsch','أي معلومة تشير إلى اللغة؟',['Bonn','Deutsch','Anna Weber'],'Deutsch','Sprache = اللغة؛ Wohnort = مكان السكن.'),
 AcademyTask(SkillKind.writing,'','اسأل شخصًا بأدب: أين تسكن؟',[],'Wo wohnen Sie?','مع Sie الرسمية نستخدم wohnen، بعد أداة السؤال Wo.'),
 ]),
 AcademyUnit('a1-time','المواعيد والوقت','اقرأ موعدًا، افهم رسالة هاتفية، واطلب تغيير موعد.',[
 ('am Montag / um neun Uhr','am مع يوم الأسبوع، وum مع وقت محدد.'),
 ('von … bis …','لتحديد فترة زمنية: von 9 bis 12 Uhr.'),
 ('Ich kann am Dienstag nicht.','يمكن استخدام können مع مصدر في النهاية أو حذف المصدر إذا فُهم من السياق.'),
 ],[
 AcademyTask(SkillKind.reading,'Praxis am Markt\nMontag–Freitag: 8–12 Uhr\nMittwoch auch: 15–17 Uhr','أي يوم يتيح موعدًا بعد الظهر؟',['Mittwoch','Montag','Freitag'],'Mittwoch','auch تعني أيضًا؛ الأربعاء له فترة إضافية.'),
 AcademyTask(SkillKind.listening,'Ihr Termin ist am Donnerstag um zehn Uhr dreißig.','متى الموعد؟',['Donnerstag, 10:30','Dienstag, 10:30','Donnerstag, 13:00'],'Donnerstag, 10:30','zehn Uhr dreißig تعني العاشرة والنصف.'),
 AcademyTask(SkillKind.writing,'','اكتب: لا أستطيع يوم الثلاثاء.',[],'Ich kann am Dienstag nicht.','am مع اليوم، nicht للنفي.',alternatives:['Am Dienstag kann ich nicht.']),
 AcademyTask(SkillKind.reading,'Liebe Sara, ich bin am Montag nicht da. Treffen wir uns am Dienstag um 18 Uhr? Viele Grüße, Tim','متى اقترح تيم اللقاء؟',['Dienstag, 18 Uhr','Montag, 18 Uhr','Dienstag, 8 Uhr'],'Dienstag, 18 Uhr','Treffen wir uns …? سؤال لاقتراح موعد.'),
 AcademyTask(SkillKind.writing,'','اكتب: هل لديك وقت يوم الجمعة؟ (بصيغة Sie)',[],'Haben Sie am Freitag Zeit?','سؤال نعم/لا يبدأ بالفعل Haben، ثم Sie.',alternatives:['Haben Sie Zeit am Freitag?']),
 ]),
];
const academyExam=AcademyUnit('a1-mini-exam','اختبار A1 التدريبي','ست مهام مستقلة في القراءة والاستماع والكتابة. لا تُعرض الإجابات حتى التسليم.',[],[
 AcademyTask(SkillKind.reading,'Liebe Frau Klein, der Deutschkurs beginnt am Montag um 9 Uhr in Raum 4. Bitte bringen Sie einen Stift mit.','أين تُعقد الحصة؟',['Raum 4','Raum 9','Raum 1'],'Raum 4','in Raum 4 تحدد القاعة؛ 9 Uhr هو الوقت.'),
 AcademyTask(SkillKind.reading,'Bäckerei: Samstag 7–13 Uhr, Sonntag geschlossen.','متى يكون المخبز مغلقًا؟',['Samstag','Sonntag','Montag'],'Sonntag','geschlossen = مغلق.'),
 AcademyTask(SkillKind.listening,'Mein Bus fährt heute um sieben Uhr fünfzehn.','متى تغادر الحافلة؟',['7:50','7:15','5:15'],'7:15','fünfzehn = خمسة عشر دقيقة.'),
 AcademyTask(SkillKind.listening,'Hallo, ich bin Lena. Ich arbeite in einer Apotheke.','أين تعمل لينا؟',['Apotheke','Schule','Bäckerei'],'Apotheke','Apotheke تعني صيدلية.'),
 AcademyTask(SkillKind.writing,'','اكتب: اسمي عمر.',[],'Ich heiße Omar.','heißen مع ich يصبح heiße.',alternatives:['Mein Name ist Omar.','Ich bin Omar.']),
 AcademyTask(SkillKind.writing,'','اكتب: موعدي يوم الاثنين.',[],'Mein Termin ist am Montag.','Mein Termin مذكر مفرد؛ am Montag تحدد اليوم.',alternatives:['Ich habe am Montag einen Termin.']),
],seconds:360);

class GlassDock extends StatelessWidget{
 const GlassDock({super.key,required this.selected,required this.onSelect});
 final int selected;final ValueChanged<int> onSelect;
 @override Widget build(BuildContext context)=>SafeArea(top:false,child:Padding(padding:const EdgeInsets.fromLTRB(14,0,14,8),child:ClipRRect(borderRadius:BorderRadius.circular(24),child:BackdropFilter(filter:ui.ImageFilter.blur(sigmaX:16,sigmaY:16),child:DecoratedBox(decoration:BoxDecoration(color:const Color(0xb31b2b34),border:Border.all(color:const Color(0x55c0e1d9)),borderRadius:BorderRadius.circular(24)),child:Row(children:[
 for(int i=0;i<3;i++)Expanded(child:Semantics(button:true,selected:selected==i,child:InkWell(key:ValueKey('dock-$i'),onTap:()=>onSelect(i),child:Padding(padding:const EdgeInsets.symmetric(vertical:12,horizontal:3),child:Column(mainAxisSize:MainAxisSize.min,children:[
  Icon([Icons.explore_outlined,Icons.auto_stories_outlined,Icons.insights_outlined][i],color:selected==i?accent:subdued),gap(4),Text(['المواقف','الأكاديمية','سجلي'][i],style:TextStyle(color:selected==i?accent:subdued,fontSize:12,fontWeight:selected==i?FontWeight.w800:FontWeight.w500)),
 ]))))),
 ]))))));
}
class AcademyCover extends CustomPainter{
 const AcademyCover({required this.index});final int index;
 @override void paint(Canvas c,Size s){
  final scale=s.width/320; c.save();c.scale(scale,s.height/120);
  c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(0,0,320,120),const Radius.circular(15)),Paint()..shader=const LinearGradient(colors:[Color(0xff31535d),Color(0xff1b303e)]).createShader(const Rect.fromLTWH(0,0,320,120)));
  void poly(List<Offset> a,Color color){final p=Path()..moveTo(a.first.dx,a.first.dy);for(final v in a.skip(1)){p.lineTo(v.dx,v.dy);}p.close();c.drawPath(p,Paint()..color=color);}
  void box(double x,double y,double w,double h,Color color){c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x,y,w,h),const Radius.circular(3)),Paint()..color=color);}
  final pale=const Color(0xffd5ecdf), shadow=const Color(0xff547b7a);
  if(index==0){
   // Architectural elevation: three-dimensional apartment, windows, door.
   poly(const [Offset(95,101),Offset(190,101),Offset(223,83),Offset(128,83)],shadow);
   box(101,26,88,76,pale);poly(const [Offset(189,26),Offset(222,42),Offset(222,84),Offset(189,102)],const Color(0xff7ca6a1));
   poly(const [Offset(90,26),Offset(145,5),Offset(199,26)],accent);
   for(int x=0;x<3;x++){for(int y=0;y<2;y++){box(110+x*25.0,38+y*25.0,17,17,const Color(0xff31535d));}}
   box(139,79,15,23,const Color(0xff31535d));
  }else if(index==1){
   // Interview folio with pen and signature.
   c.save();c.translate(98,12);c.rotate(.10);box(0,0,112,94,pale);box(11,12,32,9,shadow);for(int i=0;i<4;i++){box(11,30+i*11.0,84-i*5.0,3,shadow);}c.restore();
   poly(const [Offset(207,18),Offset(218,25),Offset(182,88),Offset(169,94),Offset(173,80)],accent);
  }else{
   box(85,17,146,73,pale);box(93,25,130,57,const Color(0xff294b50));for(int i=0;i<5;i++){box(111+i*20.0,74-i*8.0,12,8+i*8.0,accent);}
   poly(const [Offset(85,90),Offset(231,90),Offset(250,103),Offset(66,103)],shadow);
  }
  c.restore();
 }
 @override bool shouldRepaint(covariant AcademyCover old)=>old.index!=index;
}
class AcademyPanel extends StatelessWidget{
 const AcademyPanel({super.key,required this.store});final Progress store;
 void open(BuildContext context,AcademyUnit unit)=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyBrief(unit:unit,store:store)));
 @override Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
  over('DEUTSCH / ACADEMY'),gap(10),title('مسارك في الألمانية',size:31),small('دروس مترابطة، لا أسئلة عشوائية.'),gap(20),
  Row(children:[title('A1',size:32),const SizedBox(width:14),Expanded(child:small('البداية · ${academyUnits.where((u)=>(store.academyBest(u.id)??-1)>=4).length} من ${academyUnits.length} وحدات أولية متقنة'))]),
  gap(12),
  for(int i=0;i<academyUnits.length;i++)...[
   ListTile(contentPadding:EdgeInsets.zero,leading:CircleAvatar(backgroundColor:surface,foregroundColor:accent,child:Text('0${i+1}')),title:title(academyUnits[i].name,size:18),subtitle:small(academyUnits[i].goal),trailing:const Icon(Icons.chevron_left,color:accent),onTap:()=>open(context,academyUnits[i])),const Divider(color:surface),
  ],
  gap(24),block(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[over('ASSESSMENT'),gap(9),title('غرفة الامتحان',size:23),small('6 مهام · 6 دقائق · لا تصحيح قبل التسليم'),gap(16),FilledButton(onPressed:()=>open(context,academyExam),child:const Text('افتح الاختبار'))])),
  gap(18),small('المتاح الآن وحدتان A1 واختبار قصير. محاكاة A2 وB1 في المواقف. B2–C2، التقييم الشفهي والصفوف المباشرة غير مكتملة.'),
 ]);
}
class AcademyBrief extends StatelessWidget{
 const AcademyBrief({super.key,required this.unit,required this.store});final AcademyUnit unit;final Progress store;
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('الأكاديمية / A1')),body:ListView(padding:const EdgeInsets.all(22),children:[
  over(unit.exam?'EXAM ROOM':'STUDY SESSION'),gap(12),title(unit.name,size:30),gap(10),Text(unit.goal),gap(22),
  if(unit.exam)...[block(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[title('تعليمات الاختبار',size:19),gap(),const Text('يمكن الرجوع إلى الأسئلة وتعديل إجاباتك. ينتهي الاختبار تلقائيًا عند انتهاء الوقت. لكل سؤال نقطة واحدة؛ الإجابات الكتابية تُقارن بصيغ محددة. هذا ليس امتحانًا رسميًا ولا يشمل المحادثة الشفهية.' )]))]
  else for(final n in unit.notes)...[de(n.$1,size:20),gap(8),Text(n.$2),gap(),const Divider(color:surface),gap()],
 ]),bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(18),child:FilledButton(onPressed:()=>Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>AcademyRun(unit:unit,store:store))),child:Text(unit.exam?'ابدأ الوقت':'ابدأ التدريب')))));
}
class AcademyRun extends StatefulWidget{
 const AcademyRun({super.key,required this.unit,required this.store,this.now=DateTime.now});final AcademyUnit unit;final Progress store;final DateTime Function() now;
 @override State<AcademyRun> createState()=>_AcademyRunState();
}
class _AcademyRunState extends State<AcademyRun> with WidgetsBindingObserver{
 final input=TextEditingController();final tts=FlutterTts();late final answers=List<String>.filled(widget.unit.tasks.length,'');
 late final DateTime deadline;int audioToken=0;Future<void> audioQueue=Future.value();Timer? clock;int at=0,remaining=0;bool checked=false,done=false,saving=false,expired=false;String? error;
 AcademyTask get task=>widget.unit.tasks[at];
 int get score=>List.generate(answers.length,(i)=>widget.unit.tasks[i].matches(answers[i])?1:0).fold(0,(a,b)=>a+b);
 @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);deadline=widget.now().add(Duration(seconds:widget.unit.seconds));if(widget.unit.exam){remaining=widget.unit.seconds;clock=Timer.periodic(const Duration(seconds:1),(_)=>tick());}}
 void tick(){if(!mounted||done||saving||error!=null||!widget.unit.exam)return;final left=deadline.difference(widget.now()).inMilliseconds;setState(()=>remaining=left<=0?0:(left/1000).ceil());if(remaining==0){expired=true;clock?.cancel();finish();}}
 @override void didChangeAppLifecycleState(AppLifecycleState state){if(state==AppLifecycleState.resumed){tick();}else{stop();}}
 void stop(){audioToken++;audioQueue=audioQueue.then((_)async{try{await tts.stop().timeout(const Duration(seconds:2));}catch(_){}});}
 void listen(){final token=++audioToken,text=task.source;audioQueue=audioQueue.then((_)async{try{await tts.stop().timeout(const Duration(seconds:2));if(!mounted||token!=audioToken)return;await tts.setLanguage('de-DE').timeout(const Duration(seconds:2));if(!mounted||token!=audioToken)return;await tts.setSpeechRate(.4).timeout(const Duration(seconds:2));if(!mounted||token!=audioToken)return;await tts.speak(text).timeout(const Duration(seconds:3));}catch(_){if(mounted&&token==audioToken)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('الصوت غير متاح على هذا الجهاز.')));}});}
 void move(int i){FocusScope.of(context).unfocus();stop();setState((){at=i;checked=false;input.text=answers[i];});}
 Future<void> finish()async{if(saving||done)return;clock?.cancel();stop();setState((){saving=true;error=null;});try{await widget.store.saveAcademy(widget.unit.id,score,answers.length);if(mounted)setState(()=>done=true);}catch(_){if(mounted)setState(()=>error='تعذر الحفظ. حاول مجددًا.');}finally{if(mounted)setState(()=>saving=false);}}
 @override void dispose(){WidgetsBinding.instance.removeObserver(this);clock?.cancel();input.dispose();stop();super.dispose();}
 @override Widget build(BuildContext context){
  if(done)return Scaffold(appBar:AppBar(title:const Text('تقرير المهارات')),body:ListView(padding:const EdgeInsets.all(22),children:[over('RESULT / A1'),gap(),title('$score / ${answers.length}',size:42),small(expired?'انتهى الوقت · تم التسليم':'تم حفظ النتيجة'),gap(),
   for(final kind in SkillKind.values)...[Text('${widget.unit.tasks.firstWhere((t)=>t.kind==kind).label}: ${List.generate(answers.length,(i)=>i).where((i)=>widget.unit.tasks[i].kind==kind&&widget.unit.tasks[i].matches(answers[i])).length} / ${widget.unit.tasks.where((t)=>t.kind==kind).length}'),gap(8)],
   const Divider(color:surface),for(int i=0;i<answers.length;i++)ExpansionTile(initiallyExpanded:!widget.unit.tasks[i].matches(answers[i]),title:Text(widget.unit.tasks[i].question),subtitle:small(widget.unit.tasks[i].matches(answers[i])?'صحيح':'للمراجعة'),children:[if(widget.unit.tasks[i].source.isNotEmpty)de(widget.unit.tasks[i].source,size:16),small('ردك: ${answers[i].isEmpty?'غير مجاب':answers[i]}'),de(widget.unit.tasks[i].answer,size:17),Text(widget.unit.tasks[i].explanation),gap()]),
  ]),bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(18),child:FilledButton(onPressed:()=>Navigator.pop(context),child:const Text('العودة للأكاديمية')))));
  final locked=checked||saving||expired||error!=null;
  return Scaffold(appBar:AppBar(title:Text('${at+1} / ${answers.length}'),actions:[if(widget.unit.exam)Padding(padding:const EdgeInsetsDirectional.only(end:18),child:Center(child:over('${remaining~/60}:${(remaining%60).toString().padLeft(2,'0')}')))]),body:SingleChildScrollView(key:ValueKey(at),padding:const EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   LinearProgressIndicator(value:(at+1)/answers.length),gap(),over(task.label),gap(8),
   if(task.kind==SkillKind.reading)block(de(task.source,size:19)),
   if(task.kind==SkillKind.listening)block(Column(children:[IconButton(onPressed:locked?null:listen,tooltip:'استمع إلى النص',icon:const Icon(Icons.play_circle_outline,size:44,color:accent)),small('استماع بصوت الجهاز · لا يظهر النص قبل التصحيح')])),
   gap(),title(task.question,size:21),gap(),
   if(task.options.isEmpty)TextField(controller:input,enabled:!locked,textDirection:TextDirection.ltr,decoration:const InputDecoration(border:OutlineInputBorder(),hintText:'Auf Deutsch …'),onChanged:(v)=>setState(()=>answers[at]=v))
   else for(final o in task.options)Padding(padding:const EdgeInsets.only(bottom:8),child:OutlinedButton(style:OutlinedButton.styleFrom(backgroundColor:answers[at]==o?const Color(0xff35594c):surface,padding:const EdgeInsets.all(15)),onPressed:locked?null:()=>setState(()=>answers[at]=o),child:de(o,size:17))),
   if(checked&&!widget.unit.exam)...[gap(),block(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[title(task.matches(answers[at])?'صحيح':'راجع الصياغة',size:18),if(task.kind==SkillKind.listening)de(task.source,size:16),de(task.answer,size:18),Text(task.explanation)]))],
   if(widget.unit.exam&&!locked)...[gap(),Wrap(spacing:7,children:[for(int i=0;i<answers.length;i++)ChoiceChip(label:Text('${i+1}'),selected:at==i,onSelected:(_)=>move(i))]),small('${answers.where((s)=>s.trim().isNotEmpty).length} مجاب من ${answers.length}')],
   if(error!=null)Text(error!,style:const TextStyle(color:rust)),
  ])),bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(18),child:FilledButton(onPressed:saving?null:error!=null?finish:widget.unit.exam?(at==answers.length-1?finish:()=>move(at+1)):checked?(at==answers.length-1?finish:()=>move(at+1)):answers[at].trim().isEmpty?null:(){FocusScope.of(context).unfocus();setState(()=>checked=true);},child:Text(error!=null?'إعادة الحفظ':widget.unit.exam?(at==answers.length-1?'سلّم الاختبار':'التالي'):checked?(at==answers.length-1?'احفظ النتيجة':'التالي'):'تحقق من الإجابة')))));
 }
}
