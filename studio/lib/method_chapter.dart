part of 'main.dart';

// Chapter A1.01: original teaching sequence and independent transfer tasks.
List<Unit> methodChapterUnits(Learning l)=>l.units.where((u)=>u.id.startsWith('method-de-a1-01-')).toList();

const methodWritingPack=TrainingPack('A1','method-de-a1-01-writing','عرّف بنفسك',
  'Hallo! Ich bin Yara. Ich komme aus Marokko und wohne in Essen. Ich lerne Deutsch.',
  'مرحبًا! أنا يارا. أنا من المغرب وأسكن في إيسن. أتعلم الألمانية.',
  [TrainingQuestion('Wie heißt sie?',['Yara','Rana','Mira'],0),TrainingQuestion('Woher kommt sie?',['Deutschland','Marokko','Tunesien'],1),TrainingQuestion('Wo wohnt sie?',['Bonn','Berlin','Essen'],2)],
  'اكتب أربع جمل ألمانية عن نفسك أو عن شخصية خيالية: الاسم، البلد، مكان السكن، وهدف التعلم. ابدأ بتحية مناسبة.',
  'Hallo! Ich heiße Yara. Ich komme aus Marokko. Ich wohne in Essen. Ich lerne Deutsch.',
  ['استعملت تحية مناسبة للموقف.','عرّفت بالاسم والبلد ومكان السكن والهدف.','صرفت الأفعال مع ich بصورة صحيحة.','كتبت الأسماء بحرف كبير ووضعت علامات نهاية الجمل.']);

final methodMissionQuestions=<BrainQuestion>[
  const BrainQuestion(prompt:'في أول يوم للدورة، يخاطبك المدرّس: Guten Morgen! Wie heißen Sie?',options:['Guten Morgen! Ich heiße Dana.','Ich wohne in Berlin.','Auf Wiedersehen!'],answer:'Guten Morgen! Ich heiße Dana.',explanation:'رحّب بك المدرّس وسألك عن اسمك. عرّفت بنفسك بصورة مناسبة.',audio:'Guten Morgen! Ich heiße Dana.',source:'المهمة 1 · اللقاء'),
  const BrainQuestion(prompt:'يسألك المدرّس: Woher kommen Sie?',options:['Ich wohne in Bonn.','Ich komme aus Jordanien.','Ich heiße Dana.'],answer:'Ich komme aus Jordanien.',explanation:'السؤال Woher عن البلد أو المكان الذي تأتي منه، وليس مكان السكن.',audio:'Ich komme aus Jordanien.',source:'المهمة 2 · البلد'),
  const BrainQuestion(prompt:'زميلتك تقول: Hallo, ich bin Eva. نتفق على استخدام du. كيف تسألها أين تسكن؟',options:['Wo wohnst du?','Woher kommt sie?','Wie heißen Sie?'],answer:'Wo wohnst du?',explanation:'مع du نستخدم wohnst، وWo للسؤال عن المكان.',audio:'Wo wohnst du?',source:'المهمة 3 · الزميلة'),
  const BrainQuestion(prompt:'انتهى الدرس، وأنت تودّع المدرّس رسميًا.',options:['Guten Morgen!','Auf Wiedersehen!','Wo wohnen Sie?'],answer:'Auf Wiedersehen!',explanation:'توديع رسمي مناسب في نهاية اللقاء.',audio:'Auf Wiedersehen!',source:'المهمة 4 · الوداع'),
];

// Items are newly authored, not copied from lesson questions.
// Scores are independent from legacy level exams and lesson mastery.
final _methodAssessmentUnit=Unit({
  'id':'method-assessment-a1-01','level':'A1','kind':'lesson','title':'امتحان الفصل الأول','subtitle':'Transfer test','goal':'تطبيق التعارف في مواقف جديدة','art':null,'words':<dynamic>[],'pairs':<dynamic>[],
  'steps':[
    {'kind':'choose','q':'تدخل مكتب التسجيل الساعة 18:30. اختر التحية المسائية.','answer':'Guten Abend!','opts':['Guten Abend!','Guten Morgen!','Tschüss!'],'why':'Guten Abend تحية المساء.'},
    {'kind':'choose','q':'تسأل طالبة اسمها في لقاء ودي باستعمال du.','answer':'Wie heißt du?','opts':['Wie heißt du?','Wo wohnst du?','Wie heißen Sie?'],'why':'Wie heißt du? تسأل عن الاسم في المخاطبة غير الرسمية.'},
    {'kind':'choose','q':'مها من لبنان، اختر تركيب aus مع der Libanon: Maha kommt ___ Libanon.','answer':'aus dem','opts':['aus dem','in der','aus den'],'why':'Libanon اسم بلد مذكر يستعمل غالبًا مع أداة؛ بعد aus نستخدم Dativ: aus dem Libanon.'},
    {'kind':'choose','q':'مدير الدورة يسأل: Wo wohnen Sie? اختر إجابة عن السكن.','answer':'Ich wohne in Bremen.','opts':['Ich komme aus Spanien.','Ich wohne in Bremen.','Ich heiße Tim.'],'why':'Wo wohnen Sie? سؤال عن مكان السكن.'},
    {'kind':'listen','q':'استمع إلى التعريف. ما اسم المتحدثة؟','de':'Guten Tag! Mein Name ist Selma. Ich wohne in Dresden.','answer':'Selma','opts':['Dresden','Selma','Sara'],'why':'Mein Name ist Selma تعني اسمي سلمى.'},
    {'kind':'listen','q':'استمع. من أي بلد يأتي المتحدث؟','de':'Ich heiße Leo. Ich komme aus Österreich, aber ich wohne in Köln.','answer':'Österreich','opts':['Köln','Deutschland','Österreich'],'why':'aus Österreich تعني من النمسا، أما Köln فمكان السكن.'},
    {'kind':'choose','q':'اقرأ: Hallo, ich bin Iman. Ich wohne in Mainz. Ich komme aus dem Irak. Wo wohnt Iman?','answer':'In Mainz.','opts':['In Mainz.','Im Irak.','In Bonn.'],'why':'Ich wohne in Mainz تحدد مكان السكن.'},
    {'kind':'choose','q':'لم تسمع اسم الموظف جيدًا. ما الطلب المهذب المناسب؟','answer':'Können Sie das bitte wiederholen?','opts':['Können Sie das bitte wiederholen?','Ich wohne hier.','Guten Abend, ich komme aus Köln.'],'why':'wiederholen تعني يكرر؛ bitte تجعل الطلب مهذبًا.'}
  ]
});
List<ExamItem> methodExamItems()=>List.generate(_methodAssessmentUnit.steps.length,(i)=>ExamItem(_methodAssessmentUnit,i));

class MethodChapterPage extends StatefulWidget{
  const MethodChapterPage({super.key,required this.l});final Learning l;
  @override State<MethodChapterPage> createState()=>_MethodChapterPageState();
}
class _MethodChapterPageState extends State<MethodChapterPage>{
  Learning get l=>widget.l;
  Future<void> open(Widget page)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>page));
    if(mounted)setState((){});
  }
  Widget tile(String title,String description,IconData icon,VoidCallback onTap,{bool done=false})=>Padding(padding:const EdgeInsets.only(bottom:9),child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(18),child:glass(Row(children:[CircleAvatar(backgroundColor:mint,child:Icon(done?Icons.check_circle_rounded:icon,color:teal)),const SizedBox(width:11),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading(title),caption(description)])),const Icon(Icons.chevron_left,color:teal)]))));
  @override Widget build(BuildContext context){
    final units=methodChapterUnits(l),done=units.where((u)=>l.completed.containsKey(u.id)).length;
    final words=<Lexeme>[];
    final seen=<String>{};
    for(final u in units){for(final w in u.words){if(w.length>=2&&seen.add(w[0]))words.add(Lexeme(de:w[0],ar:w[1],level:'A1',unit:u));}}
    return Scaffold(appBar:AppBar(title:const Text('منهاج خطوة الخاص')),body:ListView(padding:const EdgeInsets.all(16),children:[
      Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(color:navy,borderRadius:BorderRadius.circular(25)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('KHUTWA METHOD · A1.01',textDirection:TextDirection.ltr,style:TextStyle(color:gold,fontWeight:FontWeight.w800,fontSize:12,letterSpacing:1.2)),
        const SizedBox(height:9),Row(children:[const Expanded(child:Text('محادثتي الأولى',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w800,fontSize:27))),LinaPortrait(size:94)]),
        const Text('أستطيع أن أبدأ لقاءً، أعرّف بنفسي، أسأل عن الاسم والبلد والسكن، ثم أودّع بأدب.',style:TextStyle(color:Colors.white70,height:1.7)),
        const SizedBox(height:13),progress(units.isEmpty?0:done/units.length),const SizedBox(height:7),Text('$done / ${units.length} دروس متقنة',style:const TextStyle(color:gold)),
      ])),
      const SizedBox(height:15),heading('01 · اكتشف وافهم وتدرّب'),const SizedBox(height:9),
      for(int i=0;i<units.length;i++)tile('${i+1}. ${units[i].title}',units[i].goal,Icons.menu_book_outlined,()=>open(BriefPage(l:l,unit:units[i])),done:l.completed.containsKey(units[i].id)),
      const SizedBox(height:12),heading('02 · العب وثبّت المعلومات'),const SizedBox(height:9),
      if(words.length>=4)tile('ذاكرة التعارف','اقلب بطاقات من مفردات هذا الفصل فقط.',Icons.style_rounded,()=>open(MemoryGame(words:words.take(4).toList(),seed:DateTime.now().millisecondsSinceEpoch))),
      if(words.length>=4)tile('جسر مفردات الفصل','طابق الكلمات الألمانية ومعانيها.',Icons.extension_rounded,()=>open(WordMatchGame(words:words.skip(4).take(4).toList()))),
      const SizedBox(height:12),heading('03 · استخدم اللغة'),const SizedBox(height:9),
      if(units.isNotEmpty)tile('تحدث وعرّف بنفسك','نطق نماذج التعارف ومقارنة النص الذي التقطه الجهاز.',Icons.record_voice_over_outlined,()=>open(SpeakingPage(unit:units.first,phrases:const [['Hallo! Ich heiße Lina.','مرحبًا! اسمي لينا.'],['Ich komme aus Jordanien.','أنا من الأردن.'],['Ich wohne in Amman.','أسكن في عمّان.'],['Auf Wiedersehen!','إلى اللقاء!']]))),
      tile('اقرأ تعريفًا جديدًا','اقرأ نصًا عن يارا وأجب عن ثلاثة أسئلة.',Icons.chrome_reader_mode_outlined,()=>open(ReadingLab(l:l,pack:methodWritingPack)),done:l.readingScores[methodWritingPack.id]==3),
      tile('اكتب تعريفك الخاص','مهمة كتابة مفتوحة، نموذج ومراجعة ذاتية وحفظ المسودة.',Icons.edit_note_rounded,()=>open(WritingLab(l:l,pack:methodWritingPack))),
      tile('مغامرة: أول يوم في الدورة','أربع مواقف مترابطة لاختيار الرد المناسب.',Icons.forum_outlined,()=>open(BrainRound(title:'أول يوم في الدورة',questions:methodMissionQuestions))),
      const SizedBox(height:12),heading('04 · قيّم نفسك'),const SizedBox(height:9),
      tile('امتحان الفصل الأول','8 أسئلة جديدة · استماع وفهم واستخدام اللغة${l.methodScores.containsKey('de-a1-01')?' · أفضل نتيجة ${l.methodScores['de-a1-01']}/8':''}',Icons.fact_check_outlined,()=>open(ExamPage(l:l,level:'A1',form:1,items:methodExamItems(),methodChapter:'de-a1-01')),done:(l.methodScores['de-a1-01']??0)>=7),
      const SizedBox(height:10),caption('الفصل الأول من منهاج خطوة المؤلف خصيصًا. الصوت بنطق الجهاز عند توفره. نتيجة الامتحان تدريبية، والكتابة والنطق لا يخضعان لتقييم معتمد. بقية الفصول قيد التأليف والمراجعة.')
    ]));
  }
}
