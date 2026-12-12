part of 'main.dart';

// Chapter A1.01: original teaching sequence and independent transfer tasks.
List<Unit> methodChapterUnits(Learning l,{int chapter=1})=>l.units.where((u)=>u.id.startsWith('method-de-a1-0$chapter-')).toList();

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
List<ExamItem> methodExamItems({int chapter=1}){final unit=chapter==2?_methodSecondAssessment:_methodAssessmentUnit;return List.generate(unit.steps.length,(i)=>ExamItem(unit,i));}

class MethodChapterPage extends StatefulWidget{
  const MethodChapterPage({super.key,required this.l,this.chapter=1});final Learning l;final int chapter;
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
    final second=widget.chapter==2,chapterKey='de-a1-0${widget.chapter}',pack=second?methodSecondPack:methodWritingPack;final units=methodChapterUnits(l,chapter:widget.chapter),done=units.where((u)=>l.completed.containsKey(u.id)).length;
    final words=<Lexeme>[];
    final seen=<String>{};
    for(final u in units){for(final w in u.words){if(w.length>=2&&seen.add(w[0]))words.add(Lexeme(de:w[0],ar:w[1],level:'A1',unit:u));}}
    return Scaffold(appBar:AppBar(title:const Text('منهاج خطوة الخاص')),body:ListView(padding:const EdgeInsets.all(16),children:[
      Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(color:navy,borderRadius:BorderRadius.circular(25)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('KHUTWA METHOD · A1.0${widget.chapter}',textDirection:TextDirection.ltr,style:const TextStyle(color:gold,fontWeight:FontWeight.w800,fontSize:12,letterSpacing:1.2)),
        const SizedBox(height:9),Row(children:[Expanded(child:Text(second?'حروفي وأرقامي':'محادثتي الأولى',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w800,fontSize:27))),LinaPortrait(size:94)]),
        Text(second?'أستطيع تهجئة الاسم وفهم الأعداد وقراءة معلومات التسجيل.':'أستطيع أن أبدأ لقاءً، أعرّف بنفسي، أسأل عن الاسم والبلد والسكن، ثم أودّع بأدب.',style:const TextStyle(color:Colors.white70,height:1.7)),
        const SizedBox(height:13),progress(units.isEmpty?0:done/units.length),const SizedBox(height:7),Text('$done / ${units.length} دروس متقنة',style:const TextStyle(color:gold)),
      ])),
      const SizedBox(height:15),heading('01 · اكتشف وافهم وتدرّب'),const SizedBox(height:9),
      for(int i=0;i<units.length;i++)tile('${i+1}. ${units[i].title}',units[i].goal,Icons.menu_book_outlined,()=>open(BriefPage(l:l,unit:units[i])),done:l.completed.containsKey(units[i].id)),
      const SizedBox(height:12),heading('02 · العب وثبّت المعلومات'),const SizedBox(height:9),
      if(words.length>=4)tile('ذاكرة مفردات الفصل','اقلب بطاقات من مفردات هذا الفصل فقط.',Icons.style_rounded,()=>open(MemoryGame(words:words.take(4).toList(),seed:DateTime.now().millisecondsSinceEpoch))),
      if(words.length>=8)tile('جسر مفردات الفصل','طابق الكلمات الألمانية ومعانيها.',Icons.extension_rounded,()=>open(WordMatchGame(words:words.skip(4).take(4).toList()))),
      const SizedBox(height:12),heading('03 · استخدم اللغة'),const SizedBox(height:9),
      if(units.isNotEmpty)tile(second?'انطق الأعداد والحروف':'تحدث وعرّف بنفسك','نطق نماذج الفصل ومقارنة النص الذي التقطه الجهاز.',Icons.record_voice_over_outlined,()=>open(SpeakingPage(unit:units.first,phrases:second?const [['Mein Name ist Jan.','اسمي يان.'],['Die Nummer ist achtundvierzig.','الرقم ثمانية وأربعون.'],['Bitte Ziffer für Ziffer.','من فضلك رقمًا رقمًا.'],['Wie lautet Ihre Telefonnummer?','ما رقم هاتف حضرتك؟']]:const [['Hallo! Ich heiße Lina.','مرحبًا! اسمي لينا.'],['Ich komme aus Jordanien.','أنا من الأردن.'],['Ich wohne in Amman.','أسكن في عمّان.'],['Auf Wiedersehen!','إلى اللقاء!']]))),
      tile(second?'اقرأ بطاقة التسجيل':'اقرأ تعريفًا جديدًا','اقرأ النص وأجب عن ثلاثة أسئلة.',Icons.chrome_reader_mode_outlined,()=>open(ReadingLab(l:l,pack:pack)),done:l.readingScores[pack.id]==3),
      tile(second?'املأ استمارة خيالية':'اكتب تعريفك الخاص','مهمة كتابة مفتوحة، نموذج ومراجعة ذاتية وحفظ المسودة.',Icons.edit_note_rounded,()=>open(WritingLab(l:l,pack:pack))),
      tile(second?'مغامرة: مكتب التسجيل':'مغامرة: أول يوم في الدورة','أربع مواقف مترابطة لاختيار الرد المناسب.',Icons.forum_outlined,()=>open(BrainRound(title:second?'مكتب التسجيل':'أول يوم في الدورة',questions:second?methodSecondMission:methodMissionQuestions))),
      const SizedBox(height:12),heading('04 · قيّم نفسك'),const SizedBox(height:9),
      tile(second?'امتحان الفصل الثاني':'امتحان الفصل الأول','8 أسئلة جديدة · استماع وفهم واستخدام اللغة${l.methodScores.containsKey(chapterKey)?' · أفضل نتيجة ${l.methodScores[chapterKey]}/8':''}',Icons.fact_check_outlined,()=>open(ExamPage(l:l,level:'A1',form:1,items:methodExamItems(chapter:widget.chapter),methodChapter:chapterKey)),done:(l.methodScores[chapterKey]??0)>=7),
      const SizedBox(height:10),caption('فصل من منهاج خطوة المؤلف خصيصًا. الصوت بنطق الجهاز عند توفره. نتيجة الامتحان تدريبية، والكتابة والنطق لا يخضعان لتقييم معتمد. بقية الفصول قيد التأليف والمراجعة.')
    ]));
  }
}

const methodSecondPack=TrainingPack('A1','method-de-a1-02-writing','اقرأ بطاقة التسجيل',
  'Vorname: Nora. Nachname: Klein. Wohnort: Bremen. Kursnummer: 47. Der Kurs kostet 85 Euro.',
  'الاسم الأول: نورا. اسم العائلة: كلاين. السكن: بريمن. رقم الدورة: 47. تكلف الدورة 85 يورو.',
  [TrainingQuestion('Wie lautet der Nachname?',['Nora','Klein','Bremen'],1),TrainingQuestion('Welche Kursnummer hat Nora?',['74','47','40'],1),TrainingQuestion('Was kostet der Kurs?',['58 Euro','80 Euro','85 Euro'],2)],
  'املأ بطاقة خيالية بالألمانية: Vorname، Nachname، Wohnort، Kursnummer، Telefonnummer (أربعة أرقام تدريبية فقط). لا تستخدم بياناتك الحقيقية.',
  'Vorname: Mira\nNachname: Beispiel\nWohnort: Bonn\nKursnummer: 29\nTelefonnummer (Übung): 0123',
  ['ميّزت الاسم الأول عن اسم العائلة.','كتبت مكان السكن في الحقل المناسب.','كتبت رقم الدورة دون قلب الآحاد والعشرات.','استخدمت بيانات تدريبية خيالية.']);

final methodSecondMission=<BrainQuestion>[
  const BrainQuestion(prompt:'موظف التسجيل يطلب تهجئة اسم Jan. أي تسلسل صحيح؟',options:['J – A – N','G – A – N','J – E – N'],answer:'J – A – N',explanation:'J اسمه Jot، ثم A ثم N.',audio:'Jot, A, En',source:'مهمة التسجيل · الاسم'),
  const BrainQuestion(prompt:'يقول الموظف: Ihre Kursnummer ist sechsunddreißig. ما رقم الدورة؟',options:['63','36','30'],answer:'36',explanation:'sechs هي 6 وdreißig هي 30؛ الآحاد تسبق العشرات في النطق.',audio:'sechsunddreißig',source:'مهمة التسجيل · الرقم'),
  const BrainQuestion(prompt:'أي خانة تكتب فيها مدينة السكن؟',options:['Geburtsdatum','Nachname','Wohnort'],answer:'Wohnort',explanation:'Wohnort هو مكان السكن.',audio:'Wohnort',source:'مهمة التسجيل · الاستمارة'),
  const BrainQuestion(prompt:'لم تفهم رقم الهاتف جيدًا. اطلب أن يقال رقمًا رقمًا.',options:['Bitte Ziffer für Ziffer.','Ich wohne in Bonn.','Guten Abend!'],answer:'Bitte Ziffer für Ziffer.',explanation:'تطلب بهذه العبارة نطق كل رقم على حدة.',audio:'Bitte Ziffer für Ziffer.',source:'مهمة التسجيل · التحقق'),
];
final _methodSecondAssessment=Unit({
  'id':'method-assessment-a1-02','level':'A1','kind':'lesson','title':'امتحان الفصل الثاني','subtitle':'Transfer test','goal':'الأصوات والأعداد والاستمارات','art':null,'words':<dynamic>[],'pairs':<dynamic>[],
  'steps':[
    {'kind':'choose','q':'أي تسلسل يتهجى اسم Eva؟','answer':'E – V – A','opts':['E – W – A','E – V – A','A – V – E'],'why':'Eva تكتب E ثم V ثم A.'},
    {'kind':'choose','q':'أي كلمة تحتوي على مجموعة الحروف sch؟','answer':'Schrank','opts':['Schrank','Straße','Sport'],'why':'Schrank تبدأ بـ sch.'},
    {'kind':'choose','q':'اختر الكتابة القياسية لكلمة خمسة بالألمانية.','answer':'fünf','opts':['funf','fünf','fünff'],'why':'fünf تكتب بحرف ü.'},
    {'kind':'choose','q':'ما العدد neunundfünfzig؟','answer':'59','opts':['95','50','59'],'why':'neun = 9 وfünfzig = 50.'},
    {'kind':'listen','q':'استمع. ما عدد الأشخاص؟','de':'Im Raum sind siebzehn Personen.','answer':'17','opts':['70','17','7'],'why':'siebzehn = 17.'},
    {'kind':'listen','q':'استمع. ما رقم الحجز؟','de':'Ihre Nummer lautet null, vier, acht, zwei.','answer':'0482','opts':['0842','0482','0428'],'why':'null, vier, acht, zwei = 0482.'},
    {'kind':'choose','q':'في الاستمارة: Vorname: Adam. Nachname: Wolf. Wohnort: Kiel. ما اسم العائلة؟','answer':'Wolf','opts':['Kiel','Adam','Wolf'],'why':'Nachname هو اسم العائلة.'},
    {'kind':'choose','q':'في عنوان البريد الإلكتروني، كيف تقول النقطة؟','answer':'Punkt','opts':['Ziffer','Punkt','Vorname'],'why':'Punkt تعني النقطة.'}
  ]
});
class MethodLibraryPage extends StatefulWidget{
  const MethodLibraryPage({super.key,required this.l});final Learning l;
  @override State<MethodLibraryPage> createState()=>_MethodLibraryPageState();
}
class _MethodLibraryPageState extends State<MethodLibraryPage>{
  Future<void> open(int chapter)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>MethodChapterPage(l:widget.l,chapter:chapter)));
    if(mounted)setState((){});
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('منهاج خطوة الخاص')),body:ListView(padding:const EdgeInsets.all(16),children:[
    glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('KHUTWA METHOD'),caption('منهاج ألماني أصلي بالشرح العربي · A1'),const SizedBox(height:8),Text('تعلّم مهارة متكاملة في كل فصل، ثم اختبر قدرتك على تطبيقها.')]),color:mint),const SizedBox(height:12),
    for(final chapter in [1,2])...[
      glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[badge('A1.0$chapter'),const SizedBox(height:6),heading(chapter==1?'محادثتي الأولى':'حروفي وأرقامي'),caption('7 دروس · ألعاب · مهارات · مهمة · امتحان مستقل'),const SizedBox(height:8),progress(methodChapterUnits(widget.l,chapter:chapter).where((u)=>widget.l.completed.containsKey(u.id)).length/7),caption('${methodChapterUnits(widget.l,chapter:chapter).where((u)=>widget.l.completed.containsKey(u.id)).length}/7 دروس متقنة'),const SizedBox(height:9),fullButton('افتح الفصل $chapter',()=>open(chapter))])),const SizedBox(height:10)
    ],caption('الفصلان الأول والثاني هما المتاحان حاليًا. بقية المنهاج قيد التأليف والمراجعة، والمحتوى السابق محفوظ في الأكاديمية.')
  ]));
}
