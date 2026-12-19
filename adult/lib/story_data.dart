part of 'main.dart';

// Each page has a separate comprehension task, reply and transfer prompt.
// The reference supports the named language point, not the level assignment.
class ReadingSource {
  const ReadingSource(this.title,this.use,this.url);
  final String title,use,url;
}
const wordList = ReadingSource('Goethe-Institut · Start Deutsch 1',
 'قائمة مفردات A1، في أقسام الوقت والمقهى والسفر.',
 'https://www.goethe.de/pro/relaunch/prf/de/A1_SD1_Wortliste_02.pdf');
const timeGrammar = ReadingSource('Goethe-Institut · Deutsch Online A1',
 'في فقرة مواعيد العمل ابحث عن Wann ist das Meeting? للمقارنة بين الساعة ونصف الساعة.',
 'https://lernen.goethe.de/deutschonline/A1/PDF/EN/deutschonline_phrases_grammar_1-18.pdf');
const cafeGrammar=ReadingSource('Goethe-Institut · Deutsch Online A1',
 'في الفصل الرابع، يوضّح جدول Akkusativ صيغة الاسم بعد طلب المشروب.',
 'https://lernen.goethe.de/deutschonline/A1/PDF/EN/deutschonline_phrases_grammar_1-18.pdf');
const trainGrammar=ReadingSource('IDS grammis · abfahren',
 'أمثلة على فعل الانطلاق، وانفصال الجزء ab، وحرف الجر von مع مكان المغادرة.',
 'https://grammis.ids-mannheim.de/verbs/view/400163/1');
const orderGrammar = ReadingSource('IDS grammis · Aussagesatz',
 'موقع الفعل المصرف في الجملة الخبرية الألمانية.',
 'https://grammis.ids-mannheim.de/systematische-grammatik/1886');
const endGrammar = ReadingSource('IDS grammis · Verbletztsatz',
 'موضع الفعل في الجملة التابعة.',
 'https://grammis.ids-mannheim.de/terminologie/1653');
const potentialGrammar = ReadingSource('IDS grammis · Konjunktiv II',
 'صيغ الاحتمال والافتراض والشرط غير المتحقق.',
 'https://grammis.ids-mannheim.de/terminologie/401');
const reportGrammar = ReadingSource('IDS grammis · Konjunktiv I',
 'نقل قول شخص آخر بصيغة غير مباشرة.',
 'https://grammis.ids-mannheim.de/terminologie/400');
const contrastGrammar = ReadingSource('IDS grammis · jedoch',
 'استعمال jedoch للربط بين فكرتين متقابلتين.',
 'https://grammis.ids-mannheim.de/konnektoren/407014');
const storyMethod = ReadingSource('Council of Europe · CEFR',
 'بناء التعلّم حول مهمة تواصلية لها نتيجة واضحة.',
 'https://www.coe.int/en/web/common-european-framework-reference-languages/action-orientation-in-the-classroom');
const reviewMethod = ReadingSource('IES · Improving Student Learning',
 'توزيع المراجعات واسترجاع المعلومة من الذاكرة. فواصل الأيام هنا اختيار تجريبي في التطبيق.',
 'https://ies.ed.gov/ncee/WWC/PracticeGuide/1/Published');

class Scene {
  const Scene(this.id,this.title,this.before,this.focus,this.after,this.meaning,
      this.prompt,this.answers,this.correct,this.why,
      this.replyArabic,this.blocks,this.transfer,this.gapText,this.keys,
      this.rule,this.source);
  final String id,title,before,focus,after,meaning,prompt,why,replyArabic,transfer,gapText,rule;
  final List<String> answers,blocks,keys;
  final int correct;
  final ReadingSource source;
  String get sentence => before+focus+after;
  String get reply => blocks.join(' ');
  int get panel => int.parse(id.split('-').last)-1;
  String get level => id.split('-').first;
  bool accepts(String answer) => keys.any((v)=>DialogueStep.normalize(v)==DialogueStep.normalize(answer));
  String fill(String answer) => gapText.replaceFirst('…',answer)+(gapText.endsWith('…')?'.':'');
  List<VoicePhrase> get phrases => [VoicePhrase(sentence,meaning,why),VoicePhrase(reply,replyArabic,rule),VoicePhrase(fill(keys.first),transfer,rule)];
}
List<Scene> season(String level)=>berlin.where((s)=>s.level==level).toList(growable:false);
const berlin=<Scene>[
 Scene('A1-1','اتصال من لينا','Wir treffen uns um ','halb vier','.',
  'سنلتقي الساعة الثالثة والنصف.',
  'موعدك مع لينا بعد الظهر. متى تصل؟',['14:30','15:30','16:30'],1,
  'تخيّل أنك قطعت نصف الطريق إلى الرابعة. هذا يعني الثالثة والنصف.',
  'سآتي الساعة الثالثة والنصف.',['Ich','komme','um','halb vier.'],
  'تغيّر الموعد إلى الرابعة والنصف. اكتب اسم الساعة التالية بالألمانية.','Ich komme um halb …',['fünf','fuenf'],
  'نستخدم um قبل الوقت المحدد. بعد halb نذكر الساعة التالية.',timeGrammar),
 Scene('A1-2','على طاولة المقهى','Einen Kaffee ','ohne Milch',', bitte.',
  'قهوة من دون حليب، من فضلك.',
  'كيف طلبت لينا قهوتها؟',['مع حليب','مع حليب وسكّر','من دون حليب'],2,
  'كلمة ohne تعني «من دون». لو أرادت الحليب لقالت mit Milch.',
  'أودّ قهوة مع حليب.',['Ich','möchte','einen Kaffee','mit Milch.'],
  'اطلب شايًا من دون سكر. اكتب كلمة «بدون».','Einen Tee … Zucker, bitte.',['ohne'],
  'الطلب هنا يبدأ بمفعول به. مع الاسم المذكر Kaffee تصبح أداة النكرة einen.',cafeGrammar),
 Scene('A1-3','قبل رحيل القطار','Der Zug fährt von ','Gleis sieben',' ab.',
  'ينطلق القطار من الرصيف السابع.',
  'أين ستنتظر لينا القطار؟',['Gleis 7','Gleis 6','Gleis 9'],0,
  'تعني sieben سبعة. عند المحطة تشير Gleis إلى مسار القطار المُرقّم.',
  'القطار ينطلق عند الخامسة.',['Der Zug','fährt','um fünf Uhr','ab.'],
  'تغيّر المسار إلى رقم ثمانية. اكتب الرقم بالحروف.','Wir warten an Gleis …',['acht'],
  'ينفصل ab عن الفعل abfahren في هذه الجملة، فيأتي في آخرها.',trainGrammar),
 Scene('A2-1','تأخير في الطريق','Ich komme ','zehn Minuten später','.',
  'سأتأخر عشر دقائق.',
  'كان الموعد عند الثالثة. متى تصل لينا الآن؟',['14:50','15:10','15:15'],1,
  'كلمة später تنقل الموعد إلى وقت لاحق. نضيف عشر دقائق إلى الوقت الأول.',
  'سأنتظرك عند المحطة.',['Ich','warte','am Bahnhof','auf dich.'],
  'ستصل قبل الموعد بخمس دقائق. اكتب عكس später.','Ich komme fünf Minuten …',['früher','frueher'],
  'يأتي الفعل المصرف في الموقع الثاني في هاتين الجملتين الخبريتين.',orderGrammar),
 Scene('A2-2','مقعد بجانب النافذة','Wenn der Tisch frei ist, ','setzen wir uns',' ans Fenster.',
  'إذا كانت الطاولة شاغرة، فسنجلس قرب النافذة.',
  'متى ستجلسان بجانب النافذة؟',['إذا خلت الطاولة','بعد دفع الحساب','عند إغلاق المقهى'],0,
  'تقدّم wenn هنا شرطًا. كلمة frei تصف الطاولة الشاغرة.',
  'إذا أردت، سأطلب القهوة.',['Wenn du','möchtest,','bestelle ich','Kaffee.'],
  'إذا كان المقعد شاغرًا فسأبقى. أكمل جملة الشرط بفعل sein.','Wenn der Platz frei …, bleibe ich.',['ist'],
  'ينتقل الفعل المصرف إلى نهاية جملة الشرط التي تبدأ بـ wenn.',endGrammar),
 Scene('A2-3','الرحلة البديلة','Wir nehmen den Bus, ','weil',' der Zug ausfällt.',
  'سنأخذ الحافلة لأن رحلة القطار أُلغيت.',
  'لماذا غيّرت لينا وسيلة النقل؟',['الحافلة أرخص','تريد مقعدًا','أُلغيت رحلة القطار'],2,
  'بعد weil يأتي السبب. تعني ausfallen هنا أن الرحلة لن تتم.',
  'سأمشي لأن الحافلة ممتلئة.',['Ich gehe','zu Fuß,','weil der Bus','voll ist.'],
  'اكتب رابط السبب الذي تعلّمته.','Wir warten, … der Zug zu spät kommt.',['weil','da'],
  'مع weil في الألمانية المعيارية المكتوبة يوضع الفعل المصرف في نهاية الجملة التابعة.',endGrammar),
 Scene('B1-1','اتفاق مشروط','Wir können uns treffen, ','falls',' du morgen Zeit hast.',
  'يمكننا أن نلتقي إن كان لديك وقت غدًا.',
  'هل تأكّد الموعد؟',['نعم، صباح الغد','يتوقف على توفّرك','أُلغي نهائيًا'],1,
  'تطرح falls شرطًا لم يتحقق بعد. لا تعطي الجملة ساعة محددة.',
  'إن انتهيت مبكرًا سأتصل بك.',['Falls ich','früh fertig bin,','rufe ich','dich an.'],
  'أكمل الشرط بفعل haben للشخص المخاطب.','Falls du eine Frage …, melde dich.',['hast'],
  'يأتي الفعل آخر جملة الشرط، ثم يبدأ الجزء الرئيسي بالفعل المصرف.',endGrammar),
 Scene('B1-2','زحمة المقهى','Wir bleiben hier, ','obwohl',' es ziemlich laut ist.',
  'سنبقى هنا مع أن المكان صاخب إلى حدّ كبير.',
  'ماذا قررت لينا؟',['البقاء رغم الضجيج','المغادرة بسبب الضجيج','تأجيل اللقاء'],0,
  'تطرح obwohl عائقًا لم يغيّر القرار.',
  'سأبقى مع أنني متعب.',['Ich','bleibe,','obwohl ich','müde bin.'],
  'اكتب رابطًا معناه «رغم أن».','Wir gehen zu Fuß, … es regnet.',['obwohl','obgleich','obschon'],
  'تأتي الصيغة المصرفة من الفعل في آخر الجملة التي تبدأ بـ obwohl.',endGrammar),
 Scene('B1-3','على الرصيف','Wir gehen jetzt los, ','damit',' wir den Zug erreichen.',
  'ننطلق الآن لكي نلحق بالقطار.',
  'ماذا يشرح الجزء الثاني؟',['نتيجةً وقعت','شرطًا مستحيلًا','هدف الانطلاق الآن'],2,
  'تعبّر damit هنا عن غاية. ما زال الوصول في الموعد هدفًا.',
  'سأسرع كي نصل في الوقت.',['Ich beeile mich,','damit wir','pünktlich','ankommen.'],
  'اكتب الرابط الذي يوضح الغاية.','Ich schreibe dir, … du den Weg findest.',['damit'],
  'في الجملة التابعة بـ damit يأتي الفعل المصرف أخيرًا، ويبقى الفعل المنفصل متصلًا.',endGrammar),
 Scene('B2-1','مكالمة من المكتب','Ich ','würde',' zusagen, wenn der Termin später wäre.',
  'كنت سأوافق لو كان الموعد في وقت متأخر أكثر.',
  'كيف تفهم الردّ؟',['موافقة نهائية','موافقة مشروطة بتأخير الموعد','رفض دون شروط'],1,
  'صيغة würde المقترنة بـ wäre تطرح احتمالًا افتراضيًا.',
  'لو استطعت لأجّلت الموعد.',['Wenn ich könnte,','würde ich','den Termin','verschieben.'],
  'اكتب صيغة Konjunktiv II من sein للمفرد هنا.','Wenn mehr Zeit …, könnten wir reden.',['wäre','waere'],
  'نستخدم Konjunktiv II للتعبير عن افتراض بعيد عن الواقع الحالي.',potentialGrammar),
 Scene('B2-2','نقاش حول السعر','Das Café ist günstig, ','jedoch',' oft überfüllt.',
  'أسعار المقهى مناسبة، لكنه غالبًا مكتظ.',
  'ما التحفّظ على اختيار المقهى؟',['كثرة الزبائن','ارتفاع السعر','بُعد المكان'],0,
  'تربط jedoch بين ميزة وتفصيل يحدّ من جاذبيتها.',
  'الأكل جيّد، غير أن الخدمة بطيئة.',['Das Essen ist gut,','der Service','ist jedoch','langsam.'],
  'أكمل بأداة الربط التي تبدأ بحرف j وتعني «غير أن».','Die Lage ist schön, … nicht zentral.',['jedoch'],
  'يمكن أن تربط jedoch بين وصفين، ويمكن أيضًا أن تقع وسط الجملة الثانية.',contrastGrammar),
 Scene('B2-3','القطار الذي فاتنا','Mit mehr Zeit ','hätten',' wir den Zug erreicht.',
  'لو كان لدينا وقت أكثر للحِقنا بالقطار.',
  'ما الذي توحي به الصيغة؟',['وصلوا قبل الموعد','ما زالوا في القطار','فاتهم القطار'],2,
  'جملة افتراضية عن الماضي تقارن الواقع بما كان ممكنًا.',
  'لو أسرعنا لوصلنا في الموعد.',['Wenn wir uns beeilt hätten,','wären wir','pünktlich','angekommen.'],
  'صغ فعل haben للمتكلم الجمع في افتراض ماضٍ.','Mit einem Taxi … wir es geschafft.',['hätten','haetten'],
  'يُبنى الافتراض عن الماضي بواسطة hätten أو wären مع اسم المفعول Partizip II.',potentialGrammar),
 Scene('C1-1','من قال ذلك؟','Die Sprecherin erklärt, der Plan ','sei',' vorläufig.',
  'تقول المتحدثة إن الخطة مؤقتة.',
  'من يتحمّل مسؤولية وصف الخطة؟',['ناقل الخبر حصرًا','المتحدثة المنقول عنها','جميع الحاضرين'],1,
  'تضع sei التوصيف ضمن كلام المصدر. لا يلزم من الصياغة أن الراوي يشك فيه.',
  'يؤكد المدير أن القرار ما زال معلّقًا.',['Der Leiter betont,','die Entscheidung','sei noch','offen.'],
  'انقل عبارة Die Sitzung ist vertagt بصيغة Konjunktiv I.','Es heißt, die Sitzung … vertagt.',['sei'],
  'صيغة sei للمفرد من sein تنسب القول إلى مصدره في الخطاب غير المباشر.',reportGrammar),
 Scene('C1-2','على هامش اللقاء','Das Ergebnis ist aufschlussreich, ','jedoch',' kaum übertragbar.',
  'النتيجة مفيدة للفهم، غير أن تعميمها صعب.',
  'أي استنتاج ينسجم مع العبارة؟',['لها قيمة في سياقها','تفشل في تفسير أي شيء','تنطبق على كل حالة'],0,
  'يحصر التقييد مجال تطبيق النتيجة مع الإقرار بقيمتها التفسيرية.',
  'البيانات دقيقة، لكن نطاقها محدود.',['Die Daten sind präzise,','ihre Reichweite','ist jedoch','begrenzt.'],
  'استعمل أداة الاستدراك التي درستها وتبدأ بحرف j.','Das Verfahren ist schnell, … fehleranfällig.',['jedoch'],
  'تربط jedoch هنا صفات متقابلة للشيء ذاته دون إسقاط الصفة الأولى.',contrastGrammar),
 Scene('C1-3','بلاغ المحطة','Die Bahn teilte mit, man ','habe',' die Störung behoben.',
  'أفادت شركة القطارات بأنها أصلحت العطل.',
  'ما الذي يمكن نسبته للناقل بدقة؟',['شهد الإصلاح','يضمن انتظام كل الرحلات','ينقل بلاغًا عن إصلاح العطل'],2,
  'تربط habe خبر الإصلاح ببيان الشركة. لا تخبرنا الجملة عمّا شاهده الراوي.',
  'يُقال إن التشغيل قد استُؤنف.',['Es heißt,','der Betrieb','sei wieder','aufgenommen worden.'],
  'استعمل Konjunktiv I من haben للمفرد في نقل خبر سابق.','Die Bahn erklärt, sie … alle Fahrgäste informiert.',['habe'],
  'ينقل Konjunktiv I أيضًا خبرًا سابقًا عند الجمع بين الفعل المساعد واسم المفعول.',reportGrammar),
 Scene('C2-1','دقّة الاقتباس','Die Zeugin betont, sie ','habe',' davon nichts gewusst.',
  'تؤكد الشاهدة أنها لم تكن على علم بذلك.',
  'ما القراءة الأكثر تحفظًا؟',['ثَبُت جهلها بالأمر','هذا مضمون شهادتها','كشف الراوي كذبها'],1,
  'يُنسب نفي العلم للشاهدة. الصيغة وحدها لا تثبت الصدق أو الكذب.',
  'ينفي المتحدث ذلك قائلًا إنه لم يكن حاضرًا.',['Der Sprecher entgegnet,','er sei','nicht anwesend','gewesen.'],
  'انقل بصيغة Konjunktiv I عن الشاهدة أنها كانت خارج البلاد.','Sie versichert, sie … im Ausland gewesen.',['sei'],
  'اختيار الصيغة في النقل غير المباشر لا يكفي وحده لاستنتاج موقف الناقل من صدق القول.',reportGrammar),
 Scene('C2-2','اتفاق على مضض','Dem wäre zuzustimmen, ','wenn',' die Prämisse zuträfe.',
  'يمكن الموافقة على ذلك لو صحّت المقدّمة.',
  'كيف تُفهم الموافقة هنا؟',['معلّقة على مقدّمة موضع تحفّظ','إجماع ناجز','انسحاب من النقاش'],0,
  'توحي صيغة الافتراض بتحفّظ على المقدمة، فيبقى القبول معلّقًا عليها.',
  'لو صمدت هذه الحجة لكانت النتيجة مقنعة.',['Hielte dieses Argument stand,','wäre','der Schluss','überzeugend.'],
  'أكمل الافتراض بصيغة Konjunktiv II البسيطة من zutreffen.','Das wäre plausibel, wenn die Annahme …',['zuträfe','zutraefe'],
  'قد يبدأ الشرط الافتراضي بالفعل مباشرة من دون wenn. يظل الافتراض حاضرًا في الصيغة.',potentialGrammar),
 Scene('C2-3','بعد فوات الأوان','Es ','wäre',' ein Leichtes gewesen, uns zu informieren.',
  'كان من السهل جدًا إبلاغنا.',
  'فات القطار من دون تنبيه. ماذا يُفهم من العبارة؟',['إشادة بالخدمة','وعد بالتعويض','عتاب على إغفال إجراء بسيط'],2,
  'في هذا السياق، تُبرز سهولة الإجراء الممكن التقصير في اتخاذه. العتاب قراءة سياقية.',
  'كان يكفي أن تنبّهونا في الوقت المناسب.',['Es hätte genügt,','uns','rechtzeitig','zu warnen.'],
  'استعمل صيغة الماضي الافتراضي مع genügen وأكمل الفعل المساعد.','Ein kurzer Hinweis … genügt.',['hätte','haette'],
  'تصف صيغة الماضي الافتراضي بديلًا لم يتحقق. يُستنتج اللوم من المقام.',potentialGrammar),
];
