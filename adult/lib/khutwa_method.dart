part of 'main.dart';

// KHUTWA original course, chapter 01. Written for this build, not adapted
// from the archived course. CEFR levels are learning targets, not certification.
class KhutwaChapter{
 const KhutwaChapter(this.id,this.level,this.name,this.outcome,this.lessons,this.transfer,this.phrases);
 final String id,level,name,outcome;
 final List<AcademyUnit> lessons;final AcademyUnit transfer;final List<VoicePhrase> phrases;
 int mastered(Progress p)=>lessons.where((u)=>(p.academyBest(u.id)??-1)>=(u.tasks.length*.8).ceil()).length;
 AcademyUnit next(Progress p)=>lessons.firstWhere((u)=>(p.academyBest(u.id)??-1)<(u.tasks.length*.8).ceil(),orElse:()=>transfer);
}
const khutwaChapter01=KhutwaChapter('de-a1-01','A1','أول يوم في مدينة جديدة','تبدأ محادثة قصيرة، تعرف بنفسك، تفهم معلومات التسجيل وتصل إلى قاعتك دون مساعدة.',[
 AcademyUnit('a1-kh01-01','عند باب المركز','اختيار التحية والوداع وطلب إعادة الكلام.',[
  ('المشهد','وصلت مريم إلى مركز لغات في مدينة ألمانية. عند الاستقبال شخص لا تعرفه. هدفها بدء الحديث بأدب، حتى لو لم تفهم كل كلمة.'),
  ('Guten Morgen! / Guten Tag! / Guten Abend!','تحيات شائعة بحسب الوقت. Hallo تحية مرنة، وAuf Wiedersehen وداع. Gute Nacht وداع قبل النوم وليس تحية لقاء.'),
  ('Entschuldigung, noch einmal, bitte.','عذرًا، مرة أخرى من فضلك. Entschuldigung تجذب الانتباه أو تعبر عن اعتذار خفيف.'),
  ('Wie bitte?','عفوًا؟ طلب قصير لإعادة الكلام. اجمعه مع نبرة سؤال هادئة.'),
  ('تطبيق قبل التمرين','قل تحية صباحية، ثم تخيل أنك لم تسمع الاسم. اطلب إعادة الكلام دون ترجمة حرفية من العربية.'),
 ],[
  AcademyTask(SkillKind.reading,'Empfang: geöffnet ab 8 Uhr.','تدخل الساعة الثامنة صباحًا. أي تحية مناسبة؟',['Guten Morgen!','Gute Nacht!','Auf Wiedersehen!'],'Guten Morgen!','تحية صباحية؛ الخياران الآخران للوداع.'),
  AcademyTask(SkillKind.listening,'Guten Tag. Einen Moment, bitte.','ماذا طلب موظف الاستقبال؟',['الانتظار لحظة.','المغادرة فورًا.','كتابة الاسم.'],'الانتظار لحظة.','Einen Moment, bitte تعني لحظة من فضلك.'),
  AcademyTask(SkillKind.writing,'','اكتب طلبًا قصيرًا: عفوًا؟ (لم تسمع الكلام).',[],'Wie bitte?','Wie bitte? صيغة قصيرة ومهذبة لطلب إعادة ما قيل.',alternatives:['Entschuldigung, wie bitte?']),
  AcademyTask(SkillKind.reading,'Mariam: Guten Tag!\nEmpfang: Guten Tag!\nMariam: Auf Wiedersehen!','أي عبارة تُنهي اللقاء؟',['Auf Wiedersehen!','Guten Tag!','Mariam'],'Auf Wiedersehen!','هذه تحية وداع، لا افتتاح لقاء.'),
  AcademyTask(SkillKind.writing,'','اكتب التحية المسائية الرسمية.',[],'Guten Abend!','Abend مذكر؛ التحية تستعمل الصيغة Guten Abend.'),
 ]),
 AcademyUnit('a1-kh01-02','بطاقة اسمي','الاسم والضمائر ich وSie وdu وتصريف heißen.',[
  ('المشهد','يسأل موظف المركز مريم عن اسمها، ثم تتعرف على زميلها فادي الذي يستخدم du.'),
  ('Ich heiße Mariam.','heißen مع ich تصبح heiße. لا تقل Ich heißt. بديل: Mein Name ist Mariam.'),
  ('Wie heißen Sie? / Wie heißt du?','Sie الرسمية تأخذ heißen؛ du غير الرسمية تأخذ heißt. لا تخلط بين Wie للسؤال عن الاسم وWo للسؤال عن المكان.'),
  ('Ich bin Mariam. Und Sie?','ich bin من sein. Und Sie? تعيد السؤال للطرف الآخر.'),
  ('تطبيق قبل التمرين','عرّف باسم خيالي واسأل زميلًا عن اسمه بصيغة du، ثم تخيل أنك تسأل موظفًا بصيغة Sie.'),
 ],[
  AcademyTask(SkillKind.reading,'Empfang: Wie heißen Sie?\nMariam: Ich heiße Mariam Nasser.','ما الذي سأل عنه الموظف؟',['الاسم.','البلد.','الوقت.'],'الاسم.','Wie heißen Sie? سؤال الاسم الرسمي.'),
  AcademyTask(SkillKind.listening,'Hallo, ich bin Fadi. Wie heißt du?','أي ضمير سمعته للمخاطبة؟',['du','Sie','wir'],'du','Wie heißt du? مخاطبة غير رسمية.'),
  AcademyTask(SkillKind.writing,'','اكتب: اسمي مريم. استخدم heißen.',[],'Ich heiße Mariam.','ich + heiße. الاسم يبدأ بحرف كبير.'),
  AcademyTask(SkillKind.reading,'Ich ___ Fadi.','اختر تصريف sein مع ich.',['bin','bist','ist'],'bin','ich bin، du bist، er/sie ist.'),
  AcademyTask(SkillKind.writing,'','اسأل موظفًا رسميًا عن اسمه باستعمال heißen.',[],'Wie heißen Sie?','الفعل بعد Wie هو heißen مع Sie الرسمية.',alternatives:['Wie heißen Sie bitte?']),
 ]),
 AcademyUnit('a1-kh01-03','من أين وأين الآن؟','تمييز البلد من مكان السكن وبناء الجملة الخبرية.',[
  ('المشهد','يتبادل فادي ومريم المعلومات أثناء انتظار التسجيل. فادي من الأردن ويسكن في كاسل، ومريم من تونس وتسكن في ماينتس.'),
  ('Ich komme aus Tunesien.','kommen aus للمصدر. معظم أسماء الدول هنا بلا أداة، لكن بعض الأسماء تحتاج أداة مثل aus der Schweiz.'),
  ('Ich wohne in Mainz.','wohnen in للسكن. لا تستخدم aus عند وصف مكان السكن الحالي.'),
  ('Woher kommst du? / Wo wohnst du?','Woher للمصدر، وWo للمكان. الفعل يأتي بعد أداة السؤال. مع du: kommst وwohnst.'),
  ('تطبيق قبل التمرين','اختر بلدًا ومدينة خياليين. أجب عن السؤالين بجملتين مختلفتين.'),
 ],[
  AcademyTask(SkillKind.reading,'Ich bin Mariam. Ich komme aus Tunesien, aber ich wohne in Mainz.','من أي بلد أتت مريم؟',['Tunesien','Deutschland','Mainz'],'Tunesien','komme aus تشير إلى البلد؛ wohne in تشير إلى السكن.'),
  AcademyTask(SkillKind.listening,'Ich heiße Fadi. Ich komme aus Jordanien und wohne in Kassel.','أين يسكن فادي؟',['Kassel','Amman','Mainz'],'Kassel','wohne in Kassel تحدد مكان السكن.'),
  AcademyTask(SkillKind.writing,'','اكتب: أسكن في كاسل.',[],'Ich wohne in Kassel.','wohne + in + المدينة.',alternatives:['In Kassel wohne ich.']),
  AcademyTask(SkillKind.reading,'Woher kommst du?','اختر الرد المناسب.',['Ich komme aus Jordanien.','Ich wohne in Kassel.','Ich heiße Fadi.'],'Ich komme aus Jordanien.','السؤال Woher عن المصدر.'),
  AcademyTask(SkillKind.writing,'','اسأل زميلًا: أين تسكن؟ باستعمال du.',[],'Wo wohnst du?','مع du تصريف wohnen هو wohnst.'),
 ]),
 AcademyUnit('a1-kh01-04','ملف التسجيل','فهم الحقول والأرقام البسيطة وتهجئة الاسم.',[
  ('المشهد','يطلب الموظف بطاقة تسجيل قصيرة. لا تحتاج إلى معلوماتك الحقيقية؛ جميع بيانات التمرين خيالية.'),
  ('Vorname / Nachname / Wohnort','الاسم الأول، اسم العائلة، مدينة السكن. لا تكتب البلد في خانة Wohnort.'),
  ('eins, zwei, drei, vier, fünf, sechs, sieben, acht, neun, null','الأرقام من واحد إلى تسعة ثم صفر. عند نقل رقم هاتف اقرأ الأرقام منفردة إذا أردت الوضوح.'),
  ('Wie schreibt man das? / Können Sie das buchstabieren?','كيف يُكتب هذا؟ / هل يمكن تهجئته؟ يمكنك استخدام السؤال حتى قبل تعلم الحروف كلها.'),
  ('Mein Name ist Fadi. F-A-D-I.','F (eff)، A (aah)، D (dee)، I (ee). اسمع أسماء الحروف من الجهاز عند الحاجة.'),
 ],[
  AcademyTask(SkillKind.reading,'Vorname: Fadi\nNachname: Saleh\nWohnort: Kassel','ما اسم العائلة؟',['Saleh','Fadi','Kassel'],'Saleh','Nachname اسم العائلة.'),
  AcademyTask(SkillKind.listening,'Ihre Nummer ist zwei, null, sieben, vier.','أي رقم سمعت؟',['2074','2704','2047'],'2074','zwei = 2، null = 0، sieben = 7، vier = 4.'),
  AcademyTask(SkillKind.writing,'','اكتب الرقم 5 بالألمانية.',[],'fünf','fünf = خمسة؛ ü تختلف عن u.'),
  AcademyTask(SkillKind.reading,'Wohnort: ____','أي معلومة تناسب الخانة؟',['Mainz','Mariam','Tunesien'],'Mainz','Wohnort مدينة السكن، لا الاسم أو بلد المنشأ.'),
  AcademyTask(SkillKind.writing,'','اسأل بأدب عن كيفية كتابة شيء: كيف يُكتب هذا؟',[],'Wie schreibt man das?','man ضمير عام؛ schreibt تصريف الفعل schreiben.'),
 ]),
 AcademyUnit('a1-kh01-05','أين قاعة الدرس؟','قراءة لافتة وفهم وقت بدء الحصة وطلب الاتجاه.',[
  ('المشهد','اكتمل التسجيل. تريد مريم الوصول إلى القاعة في الوقت الصحيح.'),
  ('Wo ist Raum drei?','أين القاعة رقم ثلاثة؟ ist تصريف sein للمفرد.'),
  ('links / rechts / geradeaus','يسارًا / يمينًا / إلى الأمام مباشرة. تسمعها كثيرًا في تعليمات الطريق.'),
  ('um neun Uhr / um zehn Uhr','um مع الوقت المحدد. Uhr بعد العدد لذكر الساعة؛ am مع اليوم مثل am Montag.'),
  ('Der Kurs beginnt um neun Uhr.','الفعل المصرف beginnt بعد الفاعل Der Kurs. beginnen يعني يبدأ.'),
 ],[
  AcademyTask(SkillKind.reading,'Deutschkurs A1\nRaum 3 · Beginn 9 Uhr\nRaum 5 · Büro','أي قاعة هي قاعة الدرس؟',['Raum 3','Raum 5','Raum 9'],'Raum 3','Raum 3 مذكورة تحت Deutschkurs A1. Büro مكتب.'),
  AcademyTask(SkillKind.listening,'Gehen Sie geradeaus und dann links.','ماذا تفعل بعد السير مباشرة؟',['تتجه يسارًا.','تتجه يمينًا.','تعود للخلف.'],'تتجه يسارًا.','dann links = ثم يسارًا.'),
  AcademyTask(SkillKind.writing,'','اسأل: أين القاعة رقم ثلاثة؟',[],'Wo ist Raum drei?','Wo للسؤال عن المكان وist مع Raum المفرد.',alternatives:['Wo ist Raum 3?','Wo ist der Raum drei?']),
  AcademyTask(SkillKind.reading,'Der Kurs beginnt um neun Uhr.','متى يبدأ الدرس؟',['9:00','10:00','8:00'],'9:00','neun = تسعة.'),
  AcademyTask(SkillKind.writing,'','اكتب: يبدأ الدرس الساعة العاشرة.',[],'Der Kurs beginnt um zehn Uhr.','um قبل الوقت المحدد.',alternatives:['Um zehn Uhr beginnt der Kurs.','Der Kurs beginnt um 10 Uhr.']),
 ]),
],AcademyUnit('a1-kh01-transfer','مهمة الفصل: التسجيل والوصول','موقف جديد يختبر نقل ما تعلمته إلى مركز مختلف. لا تظهر الإجابات حتى التسليم.',[],[
 AcademyTask(SkillKind.reading,'Sprachzentrum am Park\nA1: Raum 6\nBeginn: 10 Uhr\nEmpfang: Raum 1','أين تعقد الحصة؟',['Raum 6','Raum 1','Raum 10'],'Raum 6','Raum 6 قاعة الحصة، Raum 1 للاستقبال.'),
 AcademyTask(SkillKind.reading,'Vorname: Rami\nNachname: Mansour\nWohnort: Erfurt','أي معلومة تصف مكان السكن؟',['Erfurt','Rami','Mansour'],'Erfurt','Wohnort = مكان السكن.'),
 AcademyTask(SkillKind.listening,'Guten Morgen. Ich heiße Nora. Ich komme aus Österreich.','من أي بلد أتت نورا؟',['Österreich','Deutschland','Jordanien'],'Österreich','Ich komme aus Österreich تحدد المنشأ.'),
 AcademyTask(SkillKind.listening,'Ihre Nummer ist fünf, null, zwei, neun.','ما الرقم؟',['5029','5209','5092'],'5029','fünf = 5، null = 0، zwei = 2، neun = 9.'),
 AcademyTask(SkillKind.writing,'','اسأل موظفًا عن اسمه باستخدام heißen وSie.',[],'Wie heißen Sie?','الفعل heißen مع Sie الرسمية.',alternatives:['Wie heißen Sie bitte?']),
 AcademyTask(SkillKind.writing,'','اكتب: أنا من تونس وأسكن في إرفورت.',[],'Ich komme aus Tunesien und wohne in Erfurt.','aus للمنشأ وin للسكن؛ يمكن تكرار ich بعد und.',alternatives:['Ich komme aus Tunesien und ich wohne in Erfurt.','Ich bin aus Tunesien und wohne in Erfurt.']),
],seconds:480),[
 VoicePhrase('Entschuldigung, noch einmal, bitte.','عذرًا، مرة أخرى من فضلك.','قسّمها إلى وحدتين بنبرة مهذبة.'),
 VoicePhrase('Ich heiße Mariam. Wie heißen Sie?','اسمي مريم. ما اسمك؟','انتبه إلى الفرق بين heiße وheißen.'),
 VoicePhrase('Ich komme aus Tunesien und wohne in Mainz.','أنا من تونس وأسكن في ماينتس.','أبرز البلد والمدينة في الجملة.'),
 VoicePhrase('Wo ist Raum drei?','أين القاعة رقم ثلاثة؟','مد صوت au في Raum، وانتبه إلى ei في drei.'),
]);
const khutwaChapters=[khutwaChapter01];
List<AcademyUnit> get originalCourseUnits=>[...academyUnits,...khutwaChapters.expand((c)=>c.lessons)];
List<AcademyUnit> get originalCourseExams=>[...academyExams,...khutwaChapters.map((c)=>c.transfer)];
AcademyUnit suggestedUnit(Progress store,String level){
 final chapters=khutwaChapters.where((c)=>c.level==level);
 for(final c in chapters){if(c.mastered(store)<c.lessons.length||(store.academyBest(c.transfer.id)??-1)<(c.transfer.tasks.length*.8).ceil())return c.next(store);}
 final units=academyUnits.where((u)=>u.level==level).toList();
 return units.firstWhere((u)=>(store.academyBest(u.id)??-1)<(u.tasks.length*.8).ceil(),orElse:()=>units.first);
}
class ChapterEntry extends StatelessWidget{
 const ChapterEntry({super.key,required this.chapter,required this.store});final KhutwaChapter chapter;final Progress store;
 @override Widget build(BuildContext context)=>Material(color:surface,borderRadius:BorderRadius.circular(24),child:InkWell(key:const ValueKey('original-chapter'),borderRadius:BorderRadius.circular(24),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ChapterPage(chapter:chapter,store:store))),child:Padding(padding:const EdgeInsets.all(17),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
  over('KHUTWA METHOD / 01'),gap(8),title(chapter.name,size:21),gap(6),small(chapter.outcome),gap(12),LinearProgressIndicator(value:chapter.mastered(store)/chapter.lessons.length),gap(6),small('${chapter.mastered(store)} من ${chapter.lessons.length} دروس متقنة · افتح الفصل'), 
 ]))));
}
class ChapterPage extends StatelessWidget{
 const ChapterPage({super.key,required this.chapter,required this.store});final KhutwaChapter chapter;final Progress store;
 void open(BuildContext context,AcademyUnit u)=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyBrief(unit:u,store:store)));
 @override Widget build(BuildContext context)=>ListenableBuilder(listenable:store,builder:(context,_){
  final ready=chapter.mastered(store)==chapter.lessons.length;
  return Scaffold(appBar:AppBar(title:const Text('منهج خطوة')),body:ListView(padding:const EdgeInsets.all(22),children:[
   over('CHAPTER 01 / A1'),gap(10),title(chapter.name,size:30),gap(10),Text(chapter.outcome),gap(20),
   block(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[title('خطوات الفصل',size:20),gap(8),small('اقرأ الشرح، استمع وطبّق، ثم انتقل إلى الدرس التالي. يمكن مراجعة أي درس في أي وقت.'),gap(10),LinearProgressIndicator(value:chapter.mastered(store)/chapter.lessons.length)])),gap(16),
   for(int i=0;i<chapter.lessons.length;i++)...[
    ListTile(key:ValueKey('chapter-lesson-$i'),contentPadding:EdgeInsets.zero,leading:CircleAvatar(backgroundColor:surface,foregroundColor:accent,child:Text('0${i+1}')),title:title(chapter.lessons[i].name,size:18),subtitle:small(chapter.lessons[i].goal),trailing:Icon((store.academyBest(chapter.lessons[i].id)??-1)>=(chapter.lessons[i].tasks.length*.8).ceil()?Icons.check_circle_outline:Icons.chevron_left,color:accent),onTap:()=>open(context,chapter.lessons[i])),const Divider(color:surface),
   ],
   gap(12),OutlinedButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>VoiceStudio(level:chapter.level,customPhrases:chapter.phrases))),icon:const Icon(Icons.mic_none_rounded),label:const Text('تدريب المحادثة الخاص بالفصل')),
   gap(20),block(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[title('مهمة نقل المعرفة',size:20),gap(8),small('6 مهام جديدة · 8 دقائق · اختبار فهم مستقل. يُنصح بإتقان الدروس أولًا.'),gap(8),if(!ready)small('لم تتقن جميع دروس الفصل بعد؛ يمكنك مع ذلك تجربة المهمة.'),if(store.academyBest(chapter.transfer.id)!=null)small('أفضل نتيجة: ${store.academyBest(chapter.transfer.id)} / 6'),gap(12),FilledButton(onPressed:()=>open(context,chapter.transfer),child:const Text('اختبار الفصل'))])),
  ]));
 });
}
