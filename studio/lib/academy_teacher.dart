part of 'main.dart';

class AcademyTeacherTask{
  const AcademyTeacherTask(this.level,this.title,this.rule,this.example,this.translation,this.prompt,this.options,this.answer,this.explanation,{this.id='',this.recallPrompt='',this.recallAnswer='',this.aliases=const []});
  final String level,title,rule,example,translation,prompt,answer,explanation;
  final List<String> options,aliases;
  final String id,recallPrompt,recallAnswer;
  bool acceptsRecall(String value)=>Exercise({'kind':'write','q':recallPrompt,'answer':recallAnswer,'why':explanation,'aliases':aliases}).accepts(value);
}
const academyTeacherTasks=[
  AcademyTeacherTask('A1','الفعل في الجملة','في الجملة الخبرية يأتي الفعل المصرف في الموقع الثاني.','Heute lerne ich Deutsch.','اليوم أتعلم الألمانية.','اختر الجملة الصحيحة.',['Heute ich lerne Deutsch.','Heute lerne ich Deutsch.','Heute Deutsch ich lerne.'],'Heute lerne ich Deutsch.','Heute في الموقع الأول، ثم lerne ثم الفاعل ich.'),
  AcademyTeacherTask('A2','السبب مع weil','في الجملة التابعة مع weil يأتي الفعل المصرف في النهاية.','Ich bleibe zu Hause, weil ich krank bin.','أبقى في المنزل لأنني مريض.','أكمل: Ich lerne Deutsch, weil ...',['ich in Berlin wohne.','ich wohne in Berlin.','wohne ich in Berlin.'],'ich in Berlin wohne.','الفعل wohne في نهاية الجملة التابعة.'),
  AcademyTeacherTask('B1','التعبير عن التناقض','تربط obwohl بين أمرين متناقضين، ويأتي الفعل المصرف في نهاية الجملة التابعة.','Obwohl es regnet, gehe ich spazieren.','رغم هطول المطر، أخرج للمشي.','اختر الجملة الصحيحة.',['Obwohl ich müde bin, arbeite ich weiter.','Obwohl ich bin müde, ich arbeite weiter.','Obwohl bin ich müde, arbeite ich weiter.'],'Obwohl ich müde bin, arbeite ich weiter.','بعد الجملة التابعة يأتي الفعل arbeite قبل الفاعل ich.'),
  AcademyTeacherTask('B2','المبني للمجهول','يُبنى المجهول في المضارع باستخدام werden مع اسم المفعول.','Der Antrag wird geprüft.','يُفحص الطلب.','حوّل إلى المجهول: Man repariert das Auto.',['Das Auto wird repariert.','Das Auto hat repariert.','Das Auto repariert man wird.'],'Das Auto wird repariert.','Das Auto يصبح الفاعل النحوي، وwird مع repariert يصنعان المجهول.'),
  AcademyTeacherTask('C1','نقل الكلام','يُستخدم Konjunktiv I كثيرًا في نقل الكلام بصورة غير مباشرة.','Sie sagt, sie sei zufrieden.','تقول إنها راضية.','اختر صيغة نقل الكلام الرسمية.',['Er erklärt, er habe keine Zeit.','Er erklärt, er haben keine Zeit.','Er erklärt, er hättet keine Zeit.'],'Er erklärt, er habe keine Zeit.','habe هي صيغة Konjunktiv I مع er.'),
  AcademyTeacherTask('C2','الدقة في الاستدلال','تعبير nicht zwangsläufig ينفي ضرورة النتيجة، ولا ينفي إمكانها.','Ein Zusammenhang bedeutet nicht zwangsläufig Kausalität.','وجود ارتباط لا يعني بالضرورة وجود علاقة سببية.','ما المعنى الأدق؟',['الارتباط يستبعد السببية تمامًا.','الارتباط لا يكفي وحده لإثبات السببية.','كل ارتباط يثبت السببية.'],'الارتباط لا يكفي وحده لإثبات السببية.','nicht zwangsläufig تعني أن النتيجة ليست لازمة، لا أنها مستحيلة.'),
  AcademyTeacherTask("A1","الفعل sein","مع ich نقول bin، ومع du نقول bist، ومع er/sie نقول ist.","Ich bin müde.","أنا متعب.","أكمل: Du ___ heute hier.",["bin","bist","ist"],"bist","du تأخذ bist.",id:"A1-sein",recallPrompt:"اكتب: أنا هنا.",recallAnswer:"Ich bin hier.",aliases:[]),
  AcademyTeacherTask("A1","الفعل haben","مع ich نقول habe، ومع du نقول hast، ومع wir نقول haben.","Wir haben Zeit.","لدينا وقت.","أكمل: Ich ___ eine Frage.",["hat","hast","habe"],"habe","ich تأخذ habe.",id:"A1-haben",recallPrompt:"أكمل: Du ___ Zeit.",recallAnswer:"hast",aliases:[]),
  AcademyTeacherTask("A1","أدوات التعريف","احفظ الاسم مع جنسه: der Tisch، die Tür، das Fenster.","Das Fenster ist offen.","النافذة مفتوحة.","ما أداة تعريف Tür؟",["das","der","die"],"die","Tür مؤنث: die Tür.",id:"A1-article",recallPrompt:"اكتب الاسم مع أداة التعريف: نافذة.",recallAnswer:"das Fenster",aliases:[]),
  AcademyTeacherTask("A1","النفي بـ kein","ننفي اسمًا مع أداة نكرة باستخدام kein؛ تتغير حسب الجنس والحالة.","Ich habe kein Auto.","ليس لدي سيارة.","أكمل: Ich habe ___ Katze.",["kein","keine","nicht"],"keine","Katze مؤنث، لذلك keine.",id:"A1-negation",recallPrompt:"اكتب: ليس لدي وقت.",recallAnswer:"Ich habe keine Zeit.",aliases:[]),
  AcademyTeacherTask("A1","الفعل المساعد können","يأتي الفعل المصرف können في الموقع الثاني، والمصدر في النهاية.","Ich kann Deutsch sprechen.","أستطيع التحدث بالألمانية.","اختر الجملة الصحيحة.",["Ich kann schwimmen.","Ich schwimmen kann.","Ich kann schwimme."],"Ich kann schwimmen.","بعد kann يأتي المصدر schwimmen في النهاية.",id:"A1-modal",recallPrompt:"اكتب: أستطيع الطبخ.",recallAnswer:"Ich kann kochen.",aliases:[]),
  AcademyTeacherTask("A2","الماضي Perfekt","يتكون Perfekt غالبًا من haben أو sein واسم المفعول. مع gehen نستخدم sein.","Ich bin nach Hause gegangen.","ذهبت إلى المنزل.","أكمل: Wir ___ gestern gearbeitet.",["sind","haben","hat"],"haben","arbeiten يستخدم haben، وwir تأخذ haben.",id:"A2-perfect",recallPrompt:"أكمل: Ich ___ nach Berlin gefahren.",recallAnswer:"bin",aliases:[]),
  AcademyTeacherTask("A2","الداتيف بعد mit","حرف الجر mit يتبعه الداتيف: mit dem Bus، mit der Bahn.","Ich fahre mit dem Bus.","أذهب بالحافلة.","أكمل: Ich fahre mit ___ Bahn.",["die","der","das"],"der","die Bahn تصبح der Bahn في الداتيف.",id:"A2-dative",recallPrompt:"أكمل: mit ___ Zug",recallAnswer:"dem",aliases:[]),
  AcademyTeacherTask("A2","المقارنة","تضاف -er غالبًا إلى الصفة، ونستخدم als للمقارنة بين شيئين غير متساويين.","Der Zug ist schneller als der Bus.","القطار أسرع من الحافلة.","أكمل: Das Buch ist billiger ___ die Jacke.",["wie","als","dass"],"als","بعد المقارنة نستخدم als.",id:"A2-comparative",recallPrompt:"أكمل: groß → أكبر (صيغة المقارنة).",recallAnswer:"größer",aliases:[]),
  AcademyTeacherTask("A2","الأفعال المنفصلة","في الجملة الخبرية الرئيسية ينفصل الجزء الأول من aufstehen ويأتي في النهاية.","Ich stehe um sieben Uhr auf.","أستيقظ الساعة السابعة.","اختر الجملة الصحيحة.",["Ich aufstehe früh.","Ich stehe früh auf.","Ich stehe auf früh."],"Ich stehe früh auf.","auf تأتي في نهاية الجملة الرئيسية.",id:"A2-separable",recallPrompt:"أكمل: Ich rufe dich morgen ___.",recallAnswer:"an",aliases:[]),
  AcademyTeacherTask("A2","الشرط والوقت مع wenn","في الجملة التابعة مع wenn يأتي الفعل المصرف في النهاية.","Wenn ich Zeit habe, komme ich.","إذا كان لدي وقت، سآتي.","أكمل: Wenn es regnet, ___.",["bleibe ich zu Hause","ich bleibe zu Hause","zu Hause ich bleibe"],"bleibe ich zu Hause","تحتل الجملة التابعة الموقع الأول، ثم الفعل bleibe.",id:"A2-wenn",recallPrompt:"أكمل: Wenn ich müde ___, schlafe ich.",recallAnswer:"bin",aliases:[]),
  AcademyTeacherTask("B1","الجملة الموصولة","يتوافق الضمير الموصول مع جنس الاسم وعدده، وتحدده وظيفته داخل الجملة التابعة.","Das ist der Mann, der hier arbeitet.","هذا الرجل الذي يعمل هنا.","أكمل: Das ist die Frau, ___ ich kenne.",["der","die","das"],"die","Frau مؤنث والضمير مفعول به في الجملة.",id:"B1-relative",recallPrompt:"أكمل: Das ist das Kind, ___ hier wohnt.",recallAnswer:"das",aliases:[]),
  AcademyTeacherTask("B1","المصدر مع zu","بعد versuchen وvorhaben نستخدم غالبًا مصدرًا مع zu.","Ich versuche, pünktlich zu kommen.","أحاول الوصول في الموعد.","أكمل: Ich habe vor, Deutsch ___.",["lernen","zu lernen","lerne"],"zu lernen","vorhaben يتبعه المصدر مع zu.",id:"B1-infinitive",recallPrompt:"أكمل: Ich versuche, mehr ___ lesen.",recallAnswer:"zu",aliases:[]),
  AcademyTeacherTask("B1","الطلب المهذب","تجعل könnten وwürden الطلب ألطف.","Könnten Sie mir bitte helfen?","هل يمكنكم مساعدتي من فضلكم؟","اختر طلبًا مهذبًا رسميًا.",["Hilf mir!","Könnten Sie mir bitte helfen?","Du musst helfen."],"Könnten Sie mir bitte helfen?","Könnten Sie صيغة مهذبة عند مخاطبة شخص رسميًا.",id:"B1-subjunctive",recallPrompt:"أكمل: ___ Sie das bitte wiederholen?",recallAnswer:"Könnten",aliases:["Würden"]),
  AcademyTeacherTask("B1","التعبير عن الغرض","نستخدم um ... zu عندما يكون فاعل الجملتين واحدًا.","Ich lerne, um die Prüfung zu bestehen.","أدرس لكي أنجح في الامتحان.","أكمل: Ich spare, ___ ein Auto zu kaufen.",["weil","um","obwohl"],"um","um ... zu تعبر عن الهدف.",id:"B1-purpose",recallPrompt:"أكمل: Ich trainiere, um fit ___ bleiben.",recallAnswer:"zu",aliases:[]),
  AcademyTeacherTask("B1","السؤال غير المباشر","بعد ob أو أداة استفهام في السؤال غير المباشر ينتقل الفعل المصرف إلى النهاية.","Ich weiß nicht, wann der Zug fährt.","لا أعرف متى ينطلق القطار.","أكمل: Wissen Sie, ___?",["wo ist der Bahnhof","wo der Bahnhof ist","wo der ist Bahnhof"],"wo der Bahnhof ist","ist في نهاية السؤال غير المباشر.",id:"B1-indirect",recallPrompt:"أكمل: Ich frage mich, ___ er kommt. (هل)",recallAnswer:"ob",aliases:[]),
  AcademyTeacherTask("B2","المجهول في الماضي","يتكون المجهول في Präteritum من wurde/wurden واسم المفعول.","Die Straße wurde gesperrt.","أُغلق الشارع.","أكمل: Die Dokumente ___ gestern geprüft.",["wurde","wurden","werden"],"wurden","Dokumente جمع، والماضي يتطلب wurden.",id:"B2-passivepast",recallPrompt:"أكمل: Der Brief ___ gestern geschrieben.",recallAnswer:"wurde",aliases:[]),
  AcademyTeacherTask("B2","روابط الاستدراك","trotzdem تربط جملتين مستقلتين، ويأتي الفعل في الموقع الثاني بعدها.","Es regnet. Trotzdem gehen wir raus.","تمطر. ومع ذلك نخرج.","اختر ترتيبًا صحيحًا.",["Trotzdem wir gehen raus.","Trotzdem gehen wir raus.","Trotzdem raus wir gehen."],"Trotzdem gehen wir raus.","trotzdem في الموقع الأول وgehen في الثاني.",id:"B2-concession",recallPrompt:"أكمل: Er ist müde. Trotzdem ___ er weiter. (arbeiten)",recallAnswer:"arbeitet",aliases:[]),
  AcademyTeacherTask("B2","الشرط غير الواقعي","نستخدم Konjunktiv II للتعبير عن شرط افتراضي غير متحقق.","Wenn ich mehr Zeit hätte, würde ich reisen.","لو كان لدي وقت أكثر لسافرت.","أكمل: Wenn ich reich ___, würde ich mehr reisen.",["bin","wäre","war"],"wäre","wäre صيغة افتراضية من sein.",id:"B2-condition",recallPrompt:"أكمل: Wenn ich Zeit ___, würde ich kommen.",recallAnswer:"hätte",aliases:[]),
  AcademyTeacherTask("B2","التحويل إلى الاسم","يساعد الأسلوب الاسمي في صياغة رسمية مختصرة؛ بعد wegen تأتي عادة صيغة المضاف إليه.","Wegen des Regens fällt das Spiel aus.","بسبب المطر تُلغى المباراة.","اختر صيغة رسمية صحيحة.",["Wegen der Verspätung","Wegen die Verspätung","Wegen verspätet"],"Wegen der Verspätung","die Verspätung تصبح der Verspätung في المضاف إليه.",id:"B2-nominal",recallPrompt:"أكمل: wegen ___ Wetters",recallAnswer:"des",aliases:[]),
  AcademyTeacherTask("B2","الروابط المزدوجة","تجمع sowohl ... als auch عنصرين متساويين، وتربط weder ... noch عنصرين منفيين.","Sie spricht sowohl Deutsch als auch Englisch.","تتحدث الألمانية والإنجليزية معًا.","أكمل: Er trinkt weder Kaffee ___ Tee.",["aber","noch","auch"],"noch","weder ... noch تنفي العنصرين.",id:"B2-paired",recallPrompt:"أكمل: sowohl mündlich ___ auch schriftlich",recallAnswer:"als",aliases:[]),
  AcademyTeacherTask("C1","نقل الكلام في الماضي","في نقل كلام ماضٍ نستخدم Konjunktiv I من haben أو sein مع اسم المفعول.","Er sagt, er habe den Bericht gelesen.","يقول إنه قرأ التقرير.","أكمل: Sie sagt, sie ___ angekommen.",["ist","sei","war"],"sei","ankommen يستخدم sein، وصيغة Konjunktiv I هي sei.",id:"C1-report",recallPrompt:"أكمل: Er behauptet, er ___ nichts gesehen.",recallAnswer:"habe",aliases:[]),
  AcademyTeacherTask("C1","الصفة المشتقة من اسم المفعول","يمكن اختصار الجملة الموصولة المبنية للمجهول بصفة مشتقة من اسم المفعول.","Die gestern veröffentlichten Zahlen sind vorläufig.","الأرقام المنشورة أمس أولية.","أكمل: die bereits ___ Anträge (prüfen)",["prüfende","geprüften","prüft"],"geprüften","geprüften تصف الطلبات التي جرى فحصها.",id:"C1-participle",recallPrompt:"أكمل: die neu ___ Studie (veröffentlichen)",recallAnswer:"veröffentlichte",aliases:[]),
  AcademyTeacherTask("C1","الإحالة النصية","darauf وdaran تربطان الفعل بحرف الجر المطلوب وبفكرة سبق ذكرها أو ستذكر.","Es kommt darauf an, die Daten sorgfältig zu prüfen.","المهم أن تُفحص البيانات بعناية.","أكمل: Ich zweifle ___, dass diese Erklärung ausreicht.",["darüber","daran","dazu"],"daran","zweifeln an → daran.",id:"C1-reference",recallPrompt:"أكمل: Wir bestehen ___, dass die Frist eingehalten wird.",recallAnswer:"darauf",aliases:[]),
  AcademyTeacherTask("C1","التحفظ العلمي","تعبير lässt sich nicht ausschließen يبين احتمالًا دون تأكيده.","Ein Messfehler lässt sich nicht ausschließen.","لا يمكن استبعاد خطأ في القياس.","ما المعنى؟",["الخطأ مؤكد.","الخطأ غير ممكن.","الخطأ محتمل ولم يُستبعد."],"الخطأ محتمل ولم يُستبعد.","العبارة تحفظية، ولا تثبت وقوع الخطأ.",id:"C1-hedging",recallPrompt:"أكمل: Das lässt sich nicht ___. (استبعاد)",recallAnswer:"ausschließen",aliases:[]),
  AcademyTeacherTask("C1","تنظيم الحجة","تعبير hingegen يشير إلى تباين بين فكرتين، دون أن يدل على سبب.","Die Kosten steigen. Die Nachfrage hingegen sinkt.","تزداد التكاليف، بينما يتراجع الطلب.","أي رابط يعبر عن تباين لا عن سبب؟",["deshalb","hingegen","folglich"],"hingegen","hingegen يبرز الفرق بين الفكرتين.",id:"C1-contrast",recallPrompt:"أكمل: Die erste Methode ist teuer, die zweite ___ günstig.",recallAnswer:"hingegen",aliases:["dagegen"]),
  AcademyTeacherTask("C2","نطاق النفي","nicht alle لا تعني keine؛ نفي العموم يسمح بوجود حالات صحيحة.","Nicht alle Ergebnisse sind eindeutig.","ليست كل النتائج واضحة.","ما الذي يمكن استنتاجه؟",["لا توجد أي نتيجة واضحة.","ليست جميع النتائج واضحة؛ وقد تكون بعضها واضحة.","جميع النتائج واضحة."],"ليست جميع النتائج واضحة؛ وقد تكون بعضها واضحة.","النفي يشمل العموم لا كل فرد على حدة.",id:"C2-scope",recallPrompt:"أكمل: ___ alle stimmen zu. (ليس الجميع)",recallAnswer:"Nicht",aliases:[]),
  AcademyTeacherTask("C2","السجل اللغوي","يختلف السجل الرسمي عن التعبير اليومي. zur Kenntnis nehmen تعني الاطلاع أو الإحاطة علمًا.","Wir haben Ihre Mitteilung zur Kenntnis genommen.","أحطنا علمًا بإبلاغكم.","أي عبارة أنسب لرسالة إدارية رسمية؟",["Wir haben das gecheckt.","Wir haben Ihre Mitteilung zur Kenntnis genommen.","Okay, passt schon."],"Wir haben Ihre Mitteilung zur Kenntnis genommen.","الصيغة محايدة ورسمية دون ادعاء الموافقة.",id:"C2-register",recallPrompt:"أكمل: zur ___ nehmen",recallAnswer:"Kenntnis",aliases:[]),
  AcademyTeacherTask("C2","الاستلزام الدقيق","geschweige denn يقوي النفي وينتقل إلى أمر أصعب أو أبعد احتمالًا.","Er kann kaum laufen, geschweige denn rennen.","بالكاد يستطيع المشي، فضلًا عن الركض.","ما المعنى الأدق؟",["يستطيع الركض بسهولة.","المشي صعب عليه، والركض أبعد احتمالًا.","يفضل الركض على المشي."],"المشي صعب عليه، والركض أبعد احتمالًا.","geschweige denn يصعد درجة الصعوبة في سياق النفي.",id:"C2-implication",recallPrompt:"أكمل: geschweige ___",recallAnswer:"denn",aliases:[]),
  AcademyTeacherTask("C2","الدلالة الاصطلاحية","etwas in Kauf nehmen يعني قبول عاقبة غير مرغوبة عمدًا لتحقيق غرض.","Wir nehmen längere Wartezeiten in Kauf.","نقبل أوقات انتظار أطول رغم عدم رغبتنا فيها.","ما المعنى هنا؟",["نشتري وقت الانتظار.","نتقبل الانتظار بوصفه تكلفة أو عاقبة.","نلغي الانتظار تمامًا."],"نتقبل الانتظار بوصفه تكلفة أو عاقبة.","التعبير اصطلاحي، ولا يشير إلى شراء شيء.",id:"C2-idiom",recallPrompt:"أكمل: etwas in ___ nehmen",recallAnswer:"Kauf",aliases:[]),
  AcademyTeacherTask("C2","التقييد في الحجج","insofern ... als يحدد الناحية التي تصح فيها الفكرة، بدل تعميمها.","Die Methode ist insofern nützlich, als sie Zeit spart.","الطريقة مفيدة من حيث إنها توفر الوقت.","ما وظيفة insofern ... als؟",["نفي الفائدة كليًا.","تحديد وجه الفائدة.","تأكيد أن الطريقة مفيدة في كل الحالات."],"تحديد وجه الفائدة.","التركيب يقيد الحكم بالجانب المذكور.",id:"C2-qualified",recallPrompt:"أكمل: insofern hilfreich, ___ es Kosten senkt",recallAnswer:"als",aliases:[]),
];
String academyTeacherId(AcademyTeacherTask task)=>task.id.isEmpty?task.level:task.id;
List<AcademyTeacherTask> academyTeacherFor(String level)=>academyTeacherTasks.where((t)=>t.level==level).toList();
bool academyTeacherMastered(Learning l,AcademyTeacherTask t)=>academyLastAnswer(l,'teacher',academyTeacherId(t))==true&&
  (t.recallPrompt.isEmpty||academyLastAnswer(l,'teacher_recall',academyTeacherId(t))==true);
/// Distinguish recorded errors from untouched lessons; never infer a weakness
/// merely because a learner has not attempted a topic.
enum AcademyTeacherReason { correction, recall, newTopic, review }
AcademyTeacherReason academyTeacherReason(Learning l,AcademyTeacherTask t){
  final id=academyTeacherId(t);
  final choice=academyLastAnswer(l,'teacher',id);
  final recall=academyLastAnswer(l,'teacher_recall',id);
  if(choice==false||(t.recallPrompt.isNotEmpty&&recall==false))return AcademyTeacherReason.correction;
  if(choice==true&&t.recallPrompt.isNotEmpty&&recall!=true)return AcademyTeacherReason.recall;
  return academyTeacherMastered(l,t)?AcademyTeacherReason.review:AcademyTeacherReason.newTopic;
}
String academyTeacherReasonLabel(AcademyTeacherReason reason)=>switch(reason){
  AcademyTeacherReason.correction=>'لنراجع خطأً من محاولاتك السابقة',
  AcademyTeacherReason.recall=>'أكمل استرجاع القاعدة بالكتابة',
  AcademyTeacherReason.newTopic=>'تعلّم موضوعًا جديدًا في مستواك',
  AcademyTeacherReason.review=>'راجع موضوعًا أكملته سابقًا',
};
AcademyTeacherTask academyTeacherNext(Learning l,String level){
  final candidates=academyTeacherFor(level);
  if(candidates.isEmpty)return academyTeacherTasks.first;
  for(final reason in [AcademyTeacherReason.correction,AcademyTeacherReason.recall,AcademyTeacherReason.newTopic]){
    for(final t in candidates){
      if(academyTeacherReason(l,t)==reason)return t;
    }
  }
  return candidates.first;
}
String academyTeacherStatus(Learning l,AcademyTeacherTask t)=>switch(academyTeacherReason(l,t)){
  AcademyTeacherReason.correction=>'يحتاج تصحيحًا',
  AcademyTeacherReason.recall=>'بقي الاسترجاع',
  AcademyTeacherReason.newTopic=>'لم تبدأ',
  AcademyTeacherReason.review=>'مكتمل',
};
/// Resume a passed choice at its unfinished written recall, even after restart.
bool academyTeacherResumeRecall(Learning l,AcademyTeacherTask t)=>t.recallPrompt.isNotEmpty&&
  academyLastAnswer(l,'teacher',academyTeacherId(t))==true&&
  academyLastAnswer(l,'teacher_recall',academyTeacherId(t))!=true;
class AcademyTeacherPage extends StatefulWidget{
  const AcademyTeacherPage({super.key,required this.l,this.initialTask});
  final Learning l;
  final AcademyTeacherTask? initialTask;
  @override State<AcademyTeacherPage> createState()=>_AcademyTeacherPageState();
}
class _AcademyTeacherPageState extends State<AcademyTeacherPage>{
  late AcademyTeacherTask task=widget.initialTask??academyTeacherNext(widget.l,widget.l.level);
  final input=TextEditingController();
  String? chosen,typed;
  bool busy=false,recallResume=false;
  int sessionRevision=0;
  @override void initState(){super.initState();resumeIfNeeded();}
  void resumeIfNeeded(){
    recallResume=academyTeacherResumeRecall(widget.l,task);
    if(recallResume)chosen=task.answer;
  }
  String error='';
  @override void dispose(){input.dispose();super.dispose();}
  void open(AcademyTeacherTask next,{bool restart=false}){if(busy)return;FocusScope.of(context).unfocus();setState((){task=next;chosen=null;typed=null;recallResume=false;error='';input.clear();sessionRevision++;if(!restart)resumeIfNeeded();});}
  Future<void> answer(String value,{bool recall=false})async{
    if(busy||(recall?typed!=null:chosen!=null)||value.trim().isEmpty)return;
    setState((){busy=true;error='';});
    try{await saveAcademyAnswer(widget.l,recall?'teacher_recall':'teacher',academyTeacherId(task),recall?task.acceptsRecall(value):value==task.answer);
      if(mounted)setState((){if(recall){typed=value;}else{chosen=value;}});
    }catch(_){if(mounted)setState(()=>error='تعذّر حفظ الإجابة. حاول مرة أخرى.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),child:Builder(builder:(context){
    final topics=academyTeacherFor(task.level);
    final mastered=topics.where((t)=>academyTeacherMastered(widget.l,t)).length;
    final recommended=academyTeacherNext(widget.l,task.level);
    final reason=academyTeacherReason(widget.l,recommended);
    return Scaffold(appBar:AppBar(title:const Text('معلم لينا الشخصي')),
    body:GlassBackdrop(child:ListView(key:ValueKey('teacher-session:$sessionRevision'),padding:const EdgeInsets.all(16),children:[
      LinaCoach(title:'تعلّم ثم طبّق',message:'شرح عربي وأمثلة وتطبيق. أعطي الأولوية لأخطائك المسجلة ثم الاسترجاع والموضوعات الجديدة. يعمل هذا المدرس على الجهاز دون اتصال.',mood:'welcome'),
      const SizedBox(height:12),
      Wrap(spacing:6,children:[for(final level in Learning.levels)ChoiceChip(label:Text(level),selected:task.level==level,onSelected:busy?null:(_)=>open(academyTeacherNext(widget.l,level)))]),
      Row(children:[Expanded(child:heading('موضوعات ${task.level}')),PrismRatio(done:mastered,total:topics.length)]),
      const SizedBox(height:6),progress(mastered/topics.length),
      const SizedBox(height:8),
      GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        Row(children:[Icon(Icons.auto_awesome_outlined,color:auroraAccent(context)),const SizedBox(width:8),Expanded(child:heading('توصية لينا لك'))]),
        const SizedBox(height:6),Text(recommended.title,style:const TextStyle(fontWeight:FontWeight.bold)),
        caption(academyTeacherReasonLabel(reason)),
        if(recommended!=task)TextButton.icon(onPressed:busy?null:()=>open(recommended),icon:const Icon(Icons.play_arrow_rounded),label:const Text('ابدأ التوصية')),
      ])),
      const SizedBox(height:12),
      GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        heading(task.title),
        if(recallResume)...[
          caption('حفظنا إجابتك الصحيحة. نكمل الآن من الكتابة دون إعادة السؤال الأول.'),
          TextButton.icon(onPressed:busy?null:()=>open(task,restart:true),icon:const Icon(Icons.refresh),label:const Text('أعد شرح الموضوع من البداية')),
        ]else...[Text(task.rule),const SizedBox(height:8),
        Row(children:[Expanded(child:german(task.example,size:18)),IconButton(onPressed:()=>speak(context,task.example),icon:const Icon(Icons.volume_up_outlined))]),
        Text(task.translation),const Divider(),heading(task.prompt),
        for(final option in task.options)Padding(padding:const EdgeInsets.only(top:6),child:OutlinedButton(onPressed:busy||chosen!=null?null:()=>answer(option),child:Text(option))),
        if(chosen!=null)...[const SizedBox(height:8),heading(chosen==task.answer?'أحسنت!':'راجع القاعدة'),Text(task.explanation),Text(task.answer),
          if(chosen!=task.answer)TextButton(onPressed:busy?null:()=>setState(()=>chosen=null),child:const Text('أعد المحاولة'))],
        ],
        if(chosen==task.answer&&task.recallPrompt.isNotEmpty)...[
          const Divider(),heading('استرجع بنفسك'),Text(task.recallPrompt),
          TextField(controller:input,textDirection:TextDirection.ltr,enabled:!busy&&typed==null,
            onChanged:(_)=>setState((){}),decoration:const InputDecoration(labelText:'اكتب بالألمانية',border:OutlineInputBorder())),
          const SizedBox(height:8),
          PrismAction(label:'تحقق من الكتابة',onTap:busy||typed!=null||input.text.trim().isEmpty?null:()=>answer(input.text,recall:true),icon:Icons.check),
          if(typed!=null)...[heading(task.acceptsRecall(typed!)?'إجابة صحيحة':'راجع إجابتك'),german(task.recallAnswer),
            if(!task.acceptsRecall(typed!))TextButton(onPressed:busy?null:()=>setState((){typed=null;input.clear();}),child:const Text('حاول من جديد'))],
        ],
        if(error.isNotEmpty)Text(error),
        if(chosen==task.answer&&(task.recallPrompt.isEmpty||(typed!=null&&task.acceptsRecall(typed!))))...[
          const SizedBox(height:8),caption('تم تسجيل نجاحك في هذا الموضوع.'),
          if(mastered==topics.length)...[
            LinaCoach(title:'أكملت موضوعات هذا المستوى!',message:'أنجزت تدريبات المدرّسة الستة في ${task.level}. يمكنك مراجعتها أو اختيار مستوى آخر. هذه نتيجة تدريبية وليست شهادة إتقان.',mood:'cheer'),
            PrismAction(label:'راجع موضوعات المستوى',onTap:busy?null:()=>open(topics.first,restart:true),icon:Icons.refresh),
          ]else PrismAction(label:'الموضوع التالي',onTap:busy?null:()=>open(academyTeacherNext(widget.l,task.level)),icon:Icons.arrow_forward_rounded),
        ],
      ])),
      const SizedBox(height:12),
      GlassPanel(padding:EdgeInsets.zero,child:ExpansionTile(
        title:Text('جميع موضوعات ${task.level}'),
        subtitle:caption('$mastered من ${topics.length} مكتملة'),
        children:[
          for(final t in topics)ListTile(
            selected:t==task,leading:Icon(academyTeacherMastered(widget.l,t)?Icons.check_circle_outline:Icons.radio_button_unchecked),
            title:Text(t.title),subtitle:caption(academyTeacherStatus(widget.l,t)),
            onTap:busy?null:()=>open(t)),
        ],
      )),
      const SizedBox(height:8),caption('هذه تدريبات قواعد ودقة لغوية، وليست قياسًا معتمدًا للمستوى أو محادثة ذكاء اصطناعي.'),
    ])));
  }));
}


/// Personal teaching uses only the existing local exercise and teacher
/// records. It never treats missing evidence as a weakness or changes scores
/// simply because a recommendation is displayed.
enum LinaTutorAction {correct,grammar,conversation,review}
class LinaTutorPlan {
  const LinaTutorPlan({required this.level,required this.errors,required this.due,
    required this.topic,required this.topicReason,required this.mastered,
    required this.total,required this.scene,required this.action,required this.focus});
  final String level;
  final List<DueItem> errors,due;
  final AcademyTeacherTask topic;
  final AcademyTeacherReason topicReason;
  final int mastered,total;
  final Scenario? scene;
  final LinaTutorAction action;
  final List<PrismFocusPlan> focus;
  String get recommendation=>switch(action){
    LinaTutorAction.correct=>'لنصحّح خطأً من تدريباتك السابقة',
    LinaTutorAction.grammar=>academyTeacherReasonLabel(topicReason),
    LinaTutorAction.conversation=>'لنتدرّب على محادثة تناسب مستواك',
    LinaTutorAction.review=>'حان موعد تثبيت ما تعلّمته',
  };
}
LinaTutorPlan linaTutorPlan(Learning l,DateTime now){
  final due=l.due(now).where((r)=>l.byId(r.unit)?.level==l.level).toList();
  final errors=due.where((r)=>r.stage==0).toList();
  final topics=academyTeacherFor(l.level);
  final topic=academyTeacherNext(l,l.level);
  final reason=academyTeacherReason(l,topic);
  final focus=prismFocusPlans(l);
  final matching=scenarios.where((s)=>s.level==l.level).toList();
  Scenario? scene;
  for(final s in matching){
    if(l.dialogueDrafts.containsKey(s.id)){scene=s;break;}
  }
  if(scene==null){
    for(final p in focus){
      if(p.scene!=null&&p.scene!.level==l.level){scene=p.scene;break;}
    }
  }
  scene??=linaFlowConversation(l);
  final action=errors.isNotEmpty?LinaTutorAction.correct
    :reason==AcademyTeacherReason.correction||reason==AcademyTeacherReason.recall?LinaTutorAction.grammar
    :due.isNotEmpty?LinaTutorAction.review
    :scene!=null&&(l.dialogueDrafts.containsKey(scene.id)||l.focusSkills.contains('talk')&&reason==AcademyTeacherReason.review)?LinaTutorAction.conversation
    :LinaTutorAction.grammar;
  return LinaTutorPlan(level:l.level,errors:errors,due:due,topic:topic,topicReason:reason,
    mastered:topics.where((t)=>academyTeacherMastered(l,t)).length,total:topics.length,
    scene:scene,action:action,focus:focus);
}

/// Local explanation and personalized routes, with explicit provenance:
/// each correction comes from an authored curriculum exercise and the existing
/// review schedule. The learner can practice again through the real exercise
/// engine; the existing scheduler owns all progress updates.
class LinaPersonalTeacherPage extends StatefulWidget{
  const LinaPersonalTeacherPage({super.key,required this.l});
  final Learning l;
  @override State<LinaPersonalTeacherPage> createState()=>_LinaPersonalTeacherPageState();
}
class _LinaPersonalTeacherPageState extends State<LinaPersonalTeacherPage>{
  Learning get l=>widget.l;
  Future<void> open(Widget page)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>page));
    if(mounted)setState((){});
  }
  void retry(List<DueItem> items){
    final refs=<QuestionRef>[];
    for(final item in items){
      final unit=l.byId(item.unit);
      if(unit!=null&&item.index>=0&&item.index<unit.steps.length){
        refs.add(QuestionRef(unit,item.index));
      }
    }
    if(refs.isNotEmpty)open(ExercisePage(l:l,items:refs));
  }
  void topic(AcademyTeacherTask task)=>open(AcademyTeacherPage(l:l,initialTask:task));
  void conversation(Scenario scene)=>open(DialoguePage(l:l,scene:scene));
  void focus(PrismFocusPlan p){
    if(p.scene!=null){conversation(p.scene!);return;}
    if(p.unit!=null){open(BriefPage(l:l,unit:p.unit!));return;}
    if(p.refs.isNotEmpty){open(ExercisePage(l:l,items:p.refs));return;}
    if(p.skill=='listen')open(const ListeningLibrary());
    else if(p.skill=='pronounce')open(LinaMethodHub(l:l,soundsOnly:true));
  }
  void recommended(LinaTutorPlan plan){
    switch(plan.action){
      case LinaTutorAction.correct:retry(plan.errors.take(3).toList());break;
      case LinaTutorAction.grammar:topic(plan.topic);break;
      case LinaTutorAction.conversation:if(plan.scene!=null)conversation(plan.scene!);break;
      case LinaTutorAction.review:retry(plan.due.take(5).toList());break;
    }
  }
  Widget correction(DueItem item){
    final unit=l.byId(item.unit)!;
    final exercise=unit.steps[item.index];
    final previous=l.lastWrong[item.key];
    return Padding(padding:const EdgeInsets.only(bottom:8),child:GlassPanel(
      padding:EdgeInsets.zero,child:ExpansionTile(
        key:ValueKey('lina-tutor-error:${item.key}'),
        leading:Icon(Icons.lightbulb_outline,color:auroraAccent(context)),
        title:Text(unit.title),subtitle:caption(exercise.question),
        childrenPadding:const EdgeInsets.fromLTRB(14,0,14,14),
        children:[Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          if(previous!=null&&previous.isNotEmpty)...[
            caption('إجابتك السابقة'),SelectableText(previous),
          ],
          const SizedBox(height:6),caption('الإجابة المرجعية'),SelectableText(exercise.answer,
            style:TextStyle(color:auroraInk(context),fontWeight:FontWeight.w700)),
          const SizedBox(height:8),heading('لماذا؟'),Text(exercise.why),
          if(unit.grammar.isNotEmpty)...[const SizedBox(height:8),caption('قاعدة الدرس'),Text(unit.grammar)],
          if(exercise.german!=null&&exercise.german!.isNotEmpty)TextButton.icon(
            onPressed:()=>speak(context,exercise.german!),icon:const Icon(Icons.volume_up_outlined),
            label:const Text('استمع إلى المثال')),
          const SizedBox(height:8),PrismAction(label:'أعد التدريب على هذا السؤال',
            onTap:()=>retry([item]),icon:Icons.refresh_rounded),
        ])],
      ),
    ));
  }
  @override Widget build(BuildContext context){
    final plan=linaTutorPlan(l,DateTime.now());
    final name=l.name.trim();
    return Scaffold(appBar:AppBar(title:const Text('مدرّستي لينا')),
      body:GlassBackdrop(child:SafeArea(top:false,child:Center(child:ConstrainedBox(
        constraints:const BoxConstraints(maxWidth:600),
        child:ListView(padding:const EdgeInsets.all(16),children:[
          LinaCoach(title:name.isEmpty?'أهلًا! أنا لينا':'أهلًا $name، أنا لينا',
            message:plan.errors.isEmpty?'سنتمرّن حسب مستواك وهدفك، ونبني على ما تعلمته.':'وجدت أخطاء تحتاج إلى مراجعة. سنفهمها معًا قبل أن نعيد التدريب.',
            mood:'welcome'),
          const SizedBox(height:10),
          Wrap(spacing:7,runSpacing:5,children:[
            badge(plan.level),badge('${l.dailyMinutes} دقيقة مستهدفة'),
            if(prismPurposes.containsKey(l.learningPurpose))badge(prismPurposes[l.learningPurpose]!),
          ]),
          const SizedBox(height:12),
          GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            Row(children:[Icon(Icons.auto_awesome_outlined,color:auroraAccent(context)),
              const SizedBox(width:8),Expanded(child:heading('توصيتي لك الآن'))]),
            const SizedBox(height:8),Text(plan.recommendation),
            caption(switch(plan.action){
              LinaTutorAction.correct=>'${plan.errors.length} سؤال يحتاج إلى تصحيح في مستواك',
              LinaTutorAction.grammar=>plan.topic.title,
              LinaTutorAction.conversation=>plan.scene?.title??'',
              LinaTutorAction.review=>'${plan.due.length} مراجعة مستحقة في مستواك',
            }),
            const SizedBox(height:12),
            PrismAction(label:'ابدأ التدريب مع لينا',onTap:()=>recommended(plan),icon:Icons.play_arrow_rounded),
          ])),
          const SizedBox(height:12),
          GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            heading('ذاكرتي التعليمية'),
            const SizedBox(height:6),
            caption('تعتمد على نتائجك المحفوظة محليًا، لا على تخمين مستواك.'),
            const SizedBox(height:8),
            Row(children:[Expanded(child:Text('موضوعات القواعد المكتملة')),caption('${plan.mastered} / ${plan.total}')]),
            const SizedBox(height:5),progress(plan.total==0?0:plan.mastered/plan.total),
            const SizedBox(height:10),
            Text('${plan.errors.length} أخطاء مستحقة · ${plan.due.length} أسئلة للمراجعة'),
            if(plan.errors.isEmpty)caption('لا توجد أخطاء مستحقة مسجلة في هذا المستوى الآن.'),
          ])),
          if(plan.errors.isNotEmpty)...[
            const SizedBox(height:16),heading('لنتعلّم من أخطائنا'),
            caption('افتح السؤال لتراجع شرح الإجابة وتجرّب مرة أخرى.'),
            const SizedBox(height:8),
            for(final item in plan.errors.take(3))correction(item),
            if(plan.errors.length>3)TextButton.icon(onPressed:()=>open(ErrorNotebook(l:l)),
              icon:const Icon(Icons.list_alt),label:const Text('عرض دفتر الأخطاء الكامل')),
          ],
          const SizedBox(height:12),
          GlassPanel(child:ListTile(key:const ValueKey('lina-tutor:grammar'),contentPadding:EdgeInsets.zero,
            leading:Icon(Icons.school_outlined,color:auroraAccent(context)),title:const Text('اشرح لي القاعدة'),
            subtitle:caption('${plan.topic.title} · ${academyTeacherReasonLabel(plan.topicReason)}'),
            trailing:const Icon(Icons.chevron_left),onTap:()=>topic(plan.topic))),
          if(plan.scene!=null)...[
            const SizedBox(height:8),
            GlassPanel(child:ListTile(key:const ValueKey('lina-tutor:conversation'),contentPadding:EdgeInsets.zero,
              leading:Icon(Icons.forum_outlined,color:auroraAccent(context)),title:const Text('تحدّث معي بالألمانية'),
              subtitle:caption('${plan.scene!.title} · محادثة موجهة'),
              trailing:const Icon(Icons.chevron_left),onTap:()=>conversation(plan.scene!))),
          ],
          const SizedBox(height:8),
          GlassPanel(child:ListTile(key:const ValueKey('lina-tutor:city'),contentPadding:EdgeInsets.zero,
            leading:Icon(Icons.location_city_outlined,color:auroraAccent(context)),
            title:const Text('طبّق ما تعلمته في المدينة'),
            subtitle:caption('مهمات ومواقف مرتبطة بمستواك وأخطائك المسجلة'),
            trailing:const Icon(Icons.chevron_left),onTap:()=>open(LinaCityJourneyPage(l:l)))),
          if(plan.focus.isNotEmpty)...[
            const SizedBox(height:16),heading('تدريب حسب هدفك'),
            for(final p in plan.focus)GlassPanel(padding:const EdgeInsets.all(8),child:ListTile(
              key:ValueKey('lina-tutor:focus:${p.skill}'),contentPadding:EdgeInsets.zero,
              title:Text(prismSkills[p.skill]??p.skill),subtitle:caption(p.label),
              trailing:const Icon(Icons.chevron_left),onTap:()=>focus(p))),
          ],
          const SizedBox(height:14),
          caption('المدرّسة المحلية تستخدم شروحًا وتمارين ومحادثات موجهة من المنهج، ولا ترسل ذاكرتك إلى خادم. ليست محادثة ذكاء اصطناعي مفتوحة أو تقييمًا معتمدًا للغة.'),
        ]),
      )))));
  }
}
