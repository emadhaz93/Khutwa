part of 'main.dart';

// KHUTWA original course, chapter 01. Written for this build, not adapted
// from the archived course. CEFR levels are learning targets, not certification.
class KhutwaChapter{
 const KhutwaChapter(this.id,this.level,this.name,this.outcome,this.lessons,this.transfer,this.phrases);
 final String id,level,name,outcome;
 String get number=>id.split('-').last;
 bool complete(Progress p)=>mastered(p)==lessons.length&&(p.academyBest(transfer.id)??-1)>=(transfer.tasks.length*.8).ceil();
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

const khutwaChapter02=KhutwaChapter('de-a1-02','A1','يومي على الموعد','تقرأ جدولًا يوميًا، تسأل عن الساعة، تتفق على موعد وتطلب تغييره بأدب.',[
 AcademyUnit('a1-kh02-01','ساعة على الرصيف','تمييز أوقات الساعة الكاملة والنصف والربع.',[
  ('المشهد','خرجت مريم من المركز بعد الدرس. تنظر إلى لوحة المحطة وتريد معرفة متى تأتي الحافلة التالية.'),
  ('Wie spät ist es? / Wie viel Uhr ist es?','كم الساعة؟ يمكنك استخدام أي من السؤالين.'),
  ('Es ist acht Uhr. / Es ist halb neun.','الساعة الثامنة / الثامنة والنصف. halb neun تعني نصف الطريق إلى التاسعة (8:30)، وليس 9:30.'),
  ('Viertel nach acht / Viertel vor neun','الثامنة والربع / التاسعة إلا ربعًا. توجد صيغ محلية أخرى؛ نتعلم هنا صيغًا مفهومة على نطاق واسع.'),
  ('Um 14 Uhr / um vierzehn Uhr','في الساعة الثانية ظهرًا. عند ذكر موعد محدد استخدم um. لا نضع um بعد Es ist عند السؤال عن الوقت الحالي.'),
 ],[
  AcademyTask(SkillKind.reading,'Bus 12 · Abfahrt 08:30','أي صيغة تناسب وقت المغادرة؟',['halb neun','halb acht','Viertel nach neun'],'halb neun','halb neun تعني 08:30 في هذا السياق.'),
  AcademyTask(SkillKind.listening,'Es ist Viertel vor zehn.','كم الساعة؟',['09:45','10:15','10:45'],'09:45','Viertel vor zehn تعني عشر ساعات إلا ربعًا.'),
  AcademyTask(SkillKind.writing,'','اسأل: كم الساعة؟ باستخدام Wie spät.',[],'Wie spät ist es?','أداة السؤال أولًا، يليها الفعل ist.'),
  AcademyTask(SkillKind.reading,'Abfahrt: 14:15','أي وقت يقابل النص؟',['Viertel nach zwei','Viertel vor zwei','halb zwei'],'Viertel nach zwei','في سياق بعد الظهر، 14:15 تعني الثانية والربع.'),
  AcademyTask(SkillKind.writing,'','اكتب: الساعة الثامنة والنصف. استعمل halb.',[],'Es ist halb neun.','نذكر الساعة التالية بعد halb.'),
 ]),
 AcademyUnit('a1-kh02-02','أسبوع على الورق','فهم أيام الأسبوع واستعمال am مع اليوم.',[
  ('المشهد','ترى مريم جدول المركز على الجدار. فادي يريد معرفة يوم الدرس القادم ويوم عطلة المركز.'),
  ('Montag, Dienstag, Mittwoch, Donnerstag, Freitag, Samstag, Sonntag','الاثنين إلى الأحد. تُكتب أسماء الأيام بحرف كبير. Sonnabend اسم آخر للسبت في بعض المناطق.'),
  ('am Montag / am Freitag','am مع يوم الأسبوع؛ um مع الساعة. مثال: am Montag um zehn Uhr.'),
  ('heute / morgen / übermorgen','اليوم / غدًا / بعد غد. morgen بحرف صغير عندما تعني غدًا، بينما Morgen اسم بمعنى صباح.'),
  ('Der Kurs ist am Dienstag.','الحصة يوم الثلاثاء. عند بدء الجملة باليوم نقول: Am Dienstag ist der Kurs. الفعل المصرف في الموقع الثاني.'),
 ],[
  AcademyTask(SkillKind.reading,'Montag: Kurs\nMittwoch: Gespräch\nFreitag: geschlossen','متى يغلق المركز بحسب الجدول؟',['Freitag','Montag','Mittwoch'],'Freitag','geschlossen تعني مغلق.'),
  AcademyTask(SkillKind.listening,'Der nächste Kurs ist am Donnerstag.','متى الدرس القادم؟',['الخميس','الثلاثاء','الأحد'],'الخميس','Donnerstag = الخميس.'),
  AcademyTask(SkillKind.writing,'','اكتب: يوم الاثنين، باستعمال am.',[],'am Montag','am + اسم اليوم بحرف كبير.'),
  AcademyTask(SkillKind.reading,'Heute ist Dienstag. Morgen ist der Kurs.','متى الحصة؟',['Mittwoch','Donnerstag','Montag'],'Mittwoch','غدًا بعد الثلاثاء هو الأربعاء.'),
  AcademyTask(SkillKind.writing,'','اكتب: الحصة يوم الجمعة.',[],'Der Kurs ist am Freitag.','يمكن تقديم عبارة الزمن مع بقاء الفعل ثانيًا.',alternatives:['Am Freitag ist der Kurs.']),
 ]),
 AcademyUnit('a1-kh02-03','من الصباح إلى المساء','وصف الروتين اليومي وتطبيق الأفعال القابلة للانفصال.',[
  ('المشهد','يسأل فادي مريم عن برنامجها اليومي قبل اقتراح وقت للدراسة معًا.'),
  ('Ich stehe um sieben Uhr auf.','aufstehen = يستيقظ أو ينهض. في الجملة الخبرية: stehe في الموقع الثاني، وauf في النهاية.'),
  ('Ich frühstücke um acht Uhr.','frühstücken = يتناول الفطور؛ فعل غير منفصل.'),
  ('Ich kaufe am Abend ein.','einkaufen = يتسوق؛ ein تنفصل إلى نهاية الجملة.'),
  ('Am Abend lerne ich Deutsch.','يمكن البدء بالزمن، لكن الفعل المصرف يبقى في الموقع الثاني قبل الفاعل.'),
 ],[
  AcademyTask(SkillKind.reading,'07:00 aufstehen\n08:00 frühstücken\n19:00 einkaufen','ما النشاط في المساء؟',['einkaufen','aufstehen','frühstücken'],'einkaufen','الساعة 19:00 وقت المساء.'),
  AcademyTask(SkillKind.listening,'Ich stehe um sechs Uhr auf und frühstücke um sieben Uhr.','متى يتناول المتحدث الفطور؟',['7:00','6:00','8:00'],'7:00','frühstücke um sieben Uhr.'),
  AcademyTask(SkillKind.writing,'','اكتب: أستيقظ في الساعة السابعة. استخدم aufstehen.',[],'Ich stehe um sieben Uhr auf.','auf في النهاية؛ stehe في الموقع الثاني.',alternatives:['Um sieben Uhr stehe ich auf.','Ich stehe um 7 Uhr auf.']),
  AcademyTask(SkillKind.reading,'Am Abend ___ ich Deutsch.','أي تصريف وترتيب صحيح؟',['lerne','lernen','lernst'],'lerne','الفاعل ich والفعل lerne في الموقع الثاني.'),
  AcademyTask(SkillKind.writing,'','اكتب: أتسوق في المساء. استخدم einkaufen.',[],'Ich kaufe am Abend ein.','ein جزء منفصل من einkaufen.',alternatives:['Am Abend kaufe ich ein.']),
 ]),
 AcademyUnit('a1-kh02-04','هل لديك وقت؟','اقتراح موعد والقبول والرفض البسيط.',[
  ('المشهد','تريد مريم وفادي مراجعة الدرس معًا في المكتبة. يقترحان وقتًا يناسبهما.'),
  ('Hast du am Mittwoch Zeit?','هل لديك وقت الأربعاء؟ في سؤال نعم/لا يأتي الفعل أولًا: hast du.'),
  ('Wir treffen uns um vier Uhr.','نلتقي الساعة الرابعة. مع wir يأتي uns في تعبير sich treffen.'),
  ('Ja, das passt. / Leider habe ich keine Zeit.','نعم، يناسبني / للأسف ليس لدي وقت. keine تنفي الاسم Zeit هنا.'),
  ('Geht es auch am Donnerstag?','هل يناسب أيضًا الخميس؟ سؤال بسيط لاقتراح بديل.'),
 ],[
  AcademyTask(SkillKind.reading,'Fadi: Hast du am Mittwoch Zeit?\nMariam: Leider habe ich keine Zeit.','ما موقف مريم؟',['لا تستطيع الأربعاء.','توافق على الأربعاء.','تسأل عن اسم فادي.'],'لا تستطيع الأربعاء.','keine Zeit تدل على عدم التفرغ.'),
  AcademyTask(SkillKind.listening,'Wir treffen uns am Donnerstag um vier Uhr.','متى اللقاء؟',['الخميس الساعة الرابعة.','الأربعاء الساعة الرابعة.','الخميس الساعة الخامسة.'],'الخميس الساعة الرابعة.','am Donnerstag يوم الخميس وum vier Uhr الساعة الرابعة.'),
  AcademyTask(SkillKind.writing,'','اسأل زميلًا: هل لديك وقت الأربعاء؟ استخدم du.',[],'Hast du am Mittwoch Zeit?','في السؤال دون أداة استفهام يبدأ الفعل.'),
  AcademyTask(SkillKind.reading,'Kommst du um fünf Uhr?','أي رد يعني أن الموعد مناسب؟',['Ja, das passt.','Leider nicht.','Ich komme aus Mainz.'],'Ja, das passt.','das passt تعني أن الموعد يناسبك.'),
  AcademyTask(SkillKind.writing,'','اكتب: للأسف ليس لدي وقت.',[],'Leider habe ich keine Zeit.','بعد Leider يأتي habe ثم ich.',alternatives:['Ich habe leider keine Zeit.']),
 ]),
 AcademyUnit('a1-kh02-05','رسالة تغيّر الموعد','كتابة رسالة قصيرة مع الاعتذار ووقت بديل.',[
  ('المشهد','تأخرت حافلة مريم. ترسل لفادي رسالة بدل أن تتركه ينتظر دون إخبار.'),
  ('Ich komme später.','سآتي متأخرًا. يمكن استخدام المضارع للحدث القادم عندما يكون السياق واضحًا.'),
  ('Entschuldige bitte! / Entschuldigen Sie bitte!','اعذرني من فضلك: du غير رسمي وSie رسمي.'),
  ('Kannst du um fünf Uhr?','هل تستطيع الساعة الخامسة؟ können هنا في سؤال قصير عن التفرغ.'),
  ('Hallo Fadi, … Liebe Grüße, Mariam','رسالة ودية: تحية، معلومة واضحة، سؤال أو اقتراح، ثم وداع. لا تحتاج إلى فقرات طويلة.'),
 ],[
  AcademyTask(SkillKind.reading,'Hallo Fadi, ich komme später. Geht es um fünf Uhr? Liebe Grüße, Mariam','ما الوقت البديل المقترح؟',['5 Uhr','4 Uhr','6 Uhr'],'5 Uhr','Geht es um fünf Uhr? سؤال عن مناسبة الساعة الخامسة.'),
  AcademyTask(SkillKind.listening,'Hallo Mariam. Kein Problem! Bis fünf Uhr.','هل فادي وافق على التغيير؟',['نعم.','لا.','لم يقترح أي رد.'],'نعم.','Kein Problem! لا مشكلة؛ Bis fünf Uhr تعني أراك عند الخامسة في هذا السياق.'),
  AcademyTask(SkillKind.writing,'','اكتب: سآتي متأخرًا.',[],'Ich komme später.','später = لاحقًا أو متأخرًا بالنسبة للموعد.'),
  AcademyTask(SkillKind.reading,'Entschuldige bitte!','لمن تناسب هذه الصيغة؟',['زميل تخاطبه بـ du.','مجموعة تخاطبها رسميًا بـ Sie.','مدير تخاطبه رسميًا بـ Sie.'],'زميل تخاطبه بـ du.','Entschuldige فعل أمر للمفرد غير الرسمي.'),
  AcademyTask(SkillKind.writing,'','اقترح على زميل الساعة السادسة باستعمال Geht es.',[],'Geht es um sechs Uhr?','الفعل Geht أولًا في سؤال نعم/لا.',alternatives:['Geht es auch um sechs Uhr?','Geht es um 6 Uhr?']),
 ]),
],AcademyUnit('a1-kh02-transfer','مهمة الفصل: موعد في المكتبة','رتّب موعدًا في سياق جديد؛ اقرأ الجدول واستمع واكتب دون تصحيح قبل التسليم.',[],[
 AcademyTask(SkillKind.reading,'Stadtbibliothek\nDienstag: 10–18 Uhr\nMittwoch: geschlossen\nDonnerstag: 12–20 Uhr','متى المكتبة مغلقة؟',['Mittwoch','Dienstag','Donnerstag'],'Mittwoch','geschlossen مذكورة للأربعاء.'),
 AcademyTask(SkillKind.reading,'Treffen: 16:30 Uhr','ما الصيغة الموافقة؟',['halb fünf','halb vier','Viertel nach fünf'],'halb fünf','16:30 هي الرابعة والنصف بعد الظهر.'),
 AcademyTask(SkillKind.listening,'Ich stehe um acht Uhr auf. Um neun Uhr frühstücke ich.','متى ينهض المتحدث؟',['8:00','9:00','7:00'],'8:00','stehe um acht Uhr auf.'),
 AcademyTask(SkillKind.listening,'Am Dienstag habe ich keine Zeit. Geht es am Donnerstag um drei Uhr?','ما الموعد البديل؟',['الخميس الساعة الثالثة.','الثلاثاء الساعة الثالثة.','الخميس الساعة الرابعة.'],'الخميس الساعة الثالثة.','Donnerstag um drei Uhr هو اقتراح بديل.'),
 AcademyTask(SkillKind.writing,'','اسأل زميلًا: هل لديك وقت يوم السبت؟ باستخدام du.',[],'Hast du am Samstag Zeit?','Hast du سؤال نعم/لا، وam Samstag تعني السبت.'),
 AcademyTask(SkillKind.writing,'','اكتب: أتسوق الساعة السادسة. استخدم einkaufen.',[],'Ich kaufe um sechs Uhr ein.','kaufe تصريف مع ich وein في النهاية.',alternatives:['Um sechs Uhr kaufe ich ein.','Ich kaufe um 6 Uhr ein.']),
],seconds:480),[
 VoicePhrase('Wie spät ist es? Es ist halb neun.','كم الساعة؟ إنها الثامنة والنصف.','ارفع النبرة في السؤال وانتبه إلى halb neun.'),
 VoicePhrase('Am Mittwoch stehe ich um sieben Uhr auf.','الأربعاء أنهض الساعة السابعة.','لاحظ الفصل بين stehe وauf.'),
 VoicePhrase('Hast du am Donnerstag Zeit?','هل لديك وقت الخميس؟','قسّم السؤال بعد du دون توقف طويل.'),
 VoicePhrase('Entschuldige bitte. Geht es um sechs Uhr?','اعذرني. هل يناسب الساعة السادسة؟','انطق الاعتذار بنبرة هادئة ثم ارفع نبرة السؤال.'),
]);

const khutwaChapter03=KhutwaChapter('de-a1-03','A1','من المخبز إلى المقهى','تطلب الطعام والشراب وتفهم الأسعار والكميات وتدفع بأدب.',[
 AcademyUnit('a1-kh03-01','في المخبز','اطلب طعامًا باستعمال möchten وeinen/eine/ein.',[('المشهد','تريد مريم شراء خبز وتفاحة من المخبز.'),('der Apfel / die Banane / das Brot','تفاحة / موزة / خبز. احفظ أداة التعريف مع الاسم.'),('Ich möchte einen Apfel, bitte.','أود تفاحة من فضلك. في المفعول به المباشر يتحول ein مع المذكر إلى einen.'),('Ich möchte eine Banane / ein Brot.','المؤنث eine والمحايد ein لا يتغيران في Akkusativ.'),('مقارنة','Ich möchte einen Kaffee. Ich möchte ein Wasser. الثاني طلب حصة ماء في سياق المقهى.')],[AcademyTask(SkillKind.reading,'Apfel · 1 €\nBrot · 3 €','أي صنف سعره 3 يورو؟',['Brot','Apfel','Banane'],'Brot','Brot = خبز.'),AcademyTask(SkillKind.listening,'Ich möchte eine Banane, bitte.','ماذا يريد الزبون؟',['موزة','خبزًا','تفاحة'],'موزة','Banane تعني موزة.'),AcademyTask(SkillKind.writing,'','اكتب: أود تفاحة من فضلك، باستعمال möchte.',[],'Ich möchte einen Apfel, bitte.','Apfel مذكر، لذا einen.',alternatives:['Ich möchte bitte einen Apfel.']),AcademyTask(SkillKind.reading,'Ich möchte ___ Brot.','اختر أداة التنكير.',['ein','einen','eine'],'ein','Brot محايد.'),AcademyTask(SkillKind.writing,'','اكتب: أود موزة، باستعمال möchte.',[],'Ich möchte eine Banane.','Banane مؤنث.')]),
 AcademyUnit('a1-kh03-02','كم السعر؟','فهم الأسعار والأرقام والسؤال عن التكلفة.',[('المشهد','تقارن مريم الأسعار قبل الشراء.'),('Was kostet das? / Wie viel kostet das?','كم سعر هذا؟'),('Das kostet drei Euro fünfzig.','السعر 3.50 يورو. ويمكن قول drei Euro und fünfzig Cent.'),('Wie viel kosten die Äpfel?','مع الجمع نستخدم kosten.'),('الفاصلة العشرية','على بطاقة السعر الألمانية تكتب 3,50 € عادةً.')],[AcademyTask(SkillKind.reading,'Brot: 2,40 €\nKäse: 4,80 €','كم سعر الجبن؟',['4,80 €','2,40 €','4,08 €'],'4,80 €','Käse = جبن.'),AcademyTask(SkillKind.listening,'Das kostet sieben Euro zwanzig.','ما السعر؟',['7,20 €','7,02 €','2,70 €'],'7,20 €','sieben Euro zwanzig = 7.20.'),AcademyTask(SkillKind.writing,'','اسأل: كم سعر هذا؟ باستخدام Was.',[],'Was kostet das?','kostet مع المفرد.'),AcademyTask(SkillKind.reading,'Die Äpfel ___ drei Euro.','اختر الفعل.',['kosten','kostet','koste'],'kosten','Äpfel جمع.'),AcademyTask(SkillKind.writing,'','اكتب: هذا يكلف خمسة يورو.',[],'Das kostet fünf Euro.','das kostet.',alternatives:['Das kostet 5 Euro.'])]),
 AcademyUnit('a1-kh03-03','الكمية المناسبة','اطلب كمية أو وزنًا واقرأ الملصقات.',[('المشهد','تشتري مريم حاجات لوجبة صغيرة.'),('ein Kilo Äpfel / ein Liter Milch','كيلوغرام تفاح / لتر حليب.'),('zweihundert Gramm Käse','مئتا غرام من الجبن.'),('Wie viel Milch? / Wie viele Äpfel?','Wie viel للكمية غير المعدودة، وwie viele للأشياء المعدودة بالجمع.'),('Ich brauche zwei Flaschen Wasser.','أحتاج زجاجتين من الماء. Flasche مفرد وFlaschen جمع.')],[AcademyTask(SkillKind.reading,'Milch · 1 Liter\nKäse · 200 g','كم وزن الجبن؟',['200 g','1 kg','20 g'],'200 g','g تعني غرام.'),AcademyTask(SkillKind.listening,'Ich brauche zwei Flaschen Wasser.','كم زجاجة يحتاج؟',['اثنتين','ثلاثًا','واحدة'],'اثنتين','zwei = اثنان.'),AcademyTask(SkillKind.writing,'','اكتب: كيلوغرام واحد من التفاح.',[],'ein Kilo Äpfel','الكمية قبل الاسم.',alternatives:['1 Kilo Äpfel']),AcademyTask(SkillKind.reading,'___ Äpfel brauchen Sie?','اختر سؤال العدد.',['Wie viele','Wie viel','Woher'],'Wie viele','Äpfel جمع معدود.'),AcademyTask(SkillKind.writing,'','اكتب: أحتاج لترًا من الحليب.',[],'Ich brauche einen Liter Milch.','Liter مذكر في Akkusativ.',alternatives:['Ich brauche 1 Liter Milch.'])]),
 AcademyUnit('a1-kh03-04','طلب خاص في المقهى','اطلب شيئًا مع إضافة أو بدونها وانفِ الحاجة.',[('المشهد','تجلس مريم مع فادي في المقهى وتطلب مشروبًا.'),('mit Milch / ohne Zucker','مع الحليب / بدون سكر.'),('Ich möchte einen Tee ohne Zucker.','أود شايًا بلا سكر.'),('Ich möchte keinen Kaffee.','النفي مع اسم مذكر في Akkusativ: keinen.'),('Ich brauche keine Tasse / kein Glas.','المؤنث keine والمحايد kein في Akkusativ.')],[AcademyTask(SkillKind.reading,'Tee ohne Zucker, bitte.','ما طلب الزبون؟',['شايًا بلا سكر','قهوة بلا حليب','شايًا بالسكر'],'شايًا بلا سكر','ohne = بدون.'),AcademyTask(SkillKind.listening,'Ich möchte einen Kaffee mit Milch.','ماذا أضاف إلى القهوة؟',['الحليب','السكر','الثلج'],'الحليب','mit Milch = مع الحليب.'),AcademyTask(SkillKind.writing,'','اكتب: لا أريد قهوة. استعمل möchte وkein بصيغته المناسبة.',[],'Ich möchte keinen Kaffee.','Kaffee مذكر في Akkusativ.'),AcademyTask(SkillKind.reading,'Ich brauche ___ Glas.','اختر نفي اسم محايد.',['kein','keine','keinen'],'kein','Glas محايد.'),AcademyTask(SkillKind.writing,'','اكتب: أود شايًا بلا سكر.',[],'Ich möchte einen Tee ohne Zucker.','Tee مذكر؛ ohne Zucker.')]),
 AcademyUnit('a1-kh03-05','عند صندوق الدفع','اقرأ فاتورة قصيرة واختر طريقة الدفع.',[('المشهد','تنتهي مريم من التسوق وتذهب إلى الصندوق.'),('Das macht zusammen acht Euro.','المجموع ثمانية يورو.'),('Kann ich mit Karte bezahlen?','هل أستطيع الدفع بالبطاقة؟ الفعل bezahlen في النهاية بعد kann.'),('bar / mit Karte','نقدًا / بالبطاقة.'),('Den Kassenbon, bitte.','إيصال الصندوق من فضلك. Kassenbon مذكر؛ den في Akkusativ.')],[AcademyTask(SkillKind.reading,'Brot 2,00 €\nMilch 1,50 €\nSumme 3,50 €','ما المجموع المكتوب؟',['3,50 €','2,00 €','1,50 €'],'3,50 €','Summe = المجموع.'),AcademyTask(SkillKind.listening,'Möchten Sie bar oder mit Karte bezahlen?','عن ماذا يسأل الموظف؟',['طريقة الدفع','عنوان السكن','وقت الدرس'],'طريقة الدفع','bar oder mit Karte = نقدًا أم بالبطاقة.'),AcademyTask(SkillKind.writing,'','اسأل: هل أستطيع الدفع بالبطاقة؟ باستخدام Kann ich.',[],'Kann ich mit Karte bezahlen?','bezahlen في نهاية السؤال.'),AcademyTask(SkillKind.reading,'Ich bezahle bar.','كيف سيدفع؟',['نقدًا','بالبطاقة','لاحقًا'],'نقدًا','bar تعني نقدًا.'),AcademyTask(SkillKind.writing,'','اكتب: إيصال الصندوق من فضلك. استعمل den.',[],'Den Kassenbon, bitte.','Kassenbon مذكر.')]),
],AcademyUnit('a1-kh03-transfer','مهمة الفصل: التسوق والدفع','اختبار مستقل في موقف شراء جديد.',[],[AcademyTask(SkillKind.reading,'Äpfel 2,90 €\nBrot 1,80 €','أي صنف سعره 1,80 €؟',['Brot','Äpfel','Milch'],'Brot','Brot = خبز.'),AcademyTask(SkillKind.reading,'Ich brauche ___ Flasche Wasser.','اختر أداة التنكير.',['eine','einen','ein'],'eine','Flasche مؤنث.'),AcademyTask(SkillKind.listening,'Das macht zusammen neun Euro vierzig.','كم المجموع؟',['9,40 €','4,90 €','9,04 €'],'9,40 €','neun Euro vierzig.'),AcademyTask(SkillKind.listening,'Ich möchte zwei Liter Milch und ein Kilo Äpfel.','كم لتر حليب يريد؟',['اثنين','واحدًا','ثلاثة'],'اثنين','zwei Liter Milch.'),AcademyTask(SkillKind.writing,'','اكتب: أود قهوة بلا سكر.',[],'Ich möchte einen Kaffee ohne Zucker.','einen للمذكر.'),AcademyTask(SkillKind.writing,'','اسأل: هل أستطيع الدفع نقدًا؟ باستخدام Kann ich.',[],'Kann ich bar bezahlen?','الفعل bezahlen في نهاية السؤال.')],seconds:480),[
VoicePhrase('Ich möchte einen Apfel.','أود تفاحة (استعمل möchte).','einen للمذكر في Akkusativ.'),
VoicePhrase('Was kostet das?','كم سعر هذا؟ (استعمل Was).','kostet للمفرد.'),
VoicePhrase('Ich möchte keinen Kaffee.','لا أريد قهوة (استعمل möchte وkein).','keinen للمذكر في Akkusativ.'),
VoicePhrase('Kann ich mit Karte bezahlen?','هل أستطيع الدفع بالبطاقة؟','استمع إلى السؤال ثم قل العبارة.')
]);

const khutwaChapters=[khutwaChapter01,khutwaChapter02,khutwaChapter03];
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
 @override Widget build(BuildContext context)=>Material(color:surface,borderRadius:BorderRadius.circular(10),child:InkWell(key:ValueKey('original-chapter-${chapter.id}'),borderRadius:BorderRadius.circular(10),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ChapterPage(chapter:chapter,store:store))),child:Padding(padding:const EdgeInsets.all(17),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
  over('KHUTWA METHOD / ${chapter.number}'),gap(8),title(chapter.name,size:21),gap(6),small(chapter.outcome),gap(12),LinearProgressIndicator(value:chapter.mastered(store)/chapter.lessons.length),gap(6),small('${chapter.mastered(store)} من ${chapter.lessons.length} دروس متقنة · افتح الفصل'), 
 ]))));
}
class ChapterPage extends StatelessWidget{
 const ChapterPage({super.key,required this.chapter,required this.store});final KhutwaChapter chapter;final Progress store;
 void open(BuildContext context,AcademyUnit u)=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyBrief(unit:u,store:store)));
 @override Widget build(BuildContext context)=>ListenableBuilder(listenable:store,builder:(context,_){
  final ready=chapter.mastered(store)==chapter.lessons.length;
  return Scaffold(appBar:AppBar(title:const Text('منهج خطوة')),body:ListView(padding:const EdgeInsets.all(22),children:[
   over('CHAPTER ${chapter.number} / ${chapter.level}'),gap(10),title(chapter.name,size:30),gap(10),Text(chapter.outcome),gap(20),
   block(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[title('خطوات الفصل',size:20),gap(8),small('اقرأ الشرح، استمع وطبّق، ثم انتقل إلى الدرس التالي. يمكن مراجعة أي درس في أي وقت.'),gap(10),LinearProgressIndicator(value:chapter.mastered(store)/chapter.lessons.length)])),gap(16),
   for(int i=0;i<chapter.lessons.length;i++)...[
    ListTile(key:ValueKey('chapter-lesson-$i'),contentPadding:EdgeInsets.zero,leading:CircleAvatar(backgroundColor:surface,foregroundColor:accent,child:Text('0${i+1}')),title:title(chapter.lessons[i].name,size:18),subtitle:small(chapter.lessons[i].goal),trailing:Icon((store.academyBest(chapter.lessons[i].id)??-1)>=(chapter.lessons[i].tasks.length*.8).ceil()?Icons.check_circle_outline:Icons.chevron_left,color:accent),onTap:()=>open(context,chapter.lessons[i])),const Divider(color:surface),
   ],
   if(chapter.id=='de-a1-01')...[gap(14),ArrivalPortal(store:store)],
   if(chapter.id=='de-a1-02')...[gap(14),AppointmentPortal(store:store)],
   gap(12),OutlinedButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>VoiceStudio(level:chapter.level,customPhrases:chapter.phrases))),icon:const Icon(Icons.mic_none_rounded),label:const Text('تدريب المحادثة الخاص بالفصل')),
   gap(20),block(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[title('مهمة نقل المعرفة',size:20),gap(8),small('${chapter.transfer.tasks.length} مهام جديدة · ${chapter.transfer.seconds~/60} دقائق · اختبار فهم مستقل. يُنصح بإتقان الدروس أولًا.'),gap(8),if(!ready)small('لم تتقن جميع دروس الفصل بعد؛ يمكنك مع ذلك تجربة المهمة.'),if(store.academyBest(chapter.transfer.id)!=null)small('أفضل نتيجة: ${store.academyBest(chapter.transfer.id)} / ${chapter.transfer.tasks.length}'),gap(12),FilledButton(onPressed:()=>open(context,chapter.transfer),child:const Text('اختبار الفصل'))])),
  ]));
 });
}
