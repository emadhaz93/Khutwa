// Original authored decision stories. All choices have an explicit consequence.
class StoryStep {
  const StoryStep(this.german,this.arabic,this.options,this.correct,this.consequences,this.explanation);
  final String german,arabic,explanation;
  final List<String> options,consequences;
  final int correct;
}
class StoryEpisode {
  const StoryEpisode(this.level,this.id,this.title,this.image,this.intro,this.steps);
  final String level,id,title,image,intro;
  final List<StoryStep> steps;
}
const storyEpisodes=<StoryEpisode>[
 StoryEpisode('A1','story-cafe','قهوة قبل القطار','A1-04.webp','أنت في مقهى قرب المحطة، وتريد طلب مشروب قبل موعد قطارك.',[
  StoryStep('Guten Morgen! Was möchten Sie?','صباح الخير! ماذا ترغب؟',['Einen Kaffee, bitte.','Ich bin zehn Uhr.'],0,['يبتسم النادل ويجهز طلبك.','لم يفهم النادل طلبك؛ يشير إلى قائمة المشروبات لتوضّح قصدك.'],'استخدم Einen Kaffee, bitte لطلب القهوة بأدب.'),
  StoryStep('Mit Milch oder ohne Milch?','مع الحليب أم بدونه؟',['Ich wohne in Berlin.','Mit Milch, bitte.'],1,['يكرر النادل السؤال ويعرض عليك الحليب.','يضيف الحليب إلى قهوتك كما طلبت.'],'Mit Milch تعني مع الحليب.'),
  StoryStep('Das macht drei Euro.','المجموع ثلاثة يورو.',['Hier, bitte. Vielen Dank!','Woher kommen Sie?'],0,['تدفع الحساب وتحمل قهوتك إلى المحطة.','يوضح النادل السعر مرة أخرى قبل أن تتمكن من الدفع.'],'Hier, bitte عبارة مناسبة عند تسليم المال.')
 ]),
 StoryEpisode('A2','story-hotel','ليلة في هامبورغ','A2-01.webp','وصلت إلى الفندق بعد رحلة طويلة وتريد تسجيل الوصول والتأكد من موعد الإفطار.',[
  StoryStep('Haben Sie eine Reservierung?','هل لديك حجز؟',['Ja, ich habe ein Zimmer reserviert.','Ja, ich reserviere gestern.'],0,['تجد موظفة الاستقبال حجزك.','تطلب الموظفة توضيح موعد الحجز.'],'Ich habe ... reserviert صيغة Perfekt المناسبة لحجز تم بالفعل.'),
  StoryStep('Könnten Sie mir bitte Ihren Ausweis zeigen?','هل يمكنك إبراز هويتك من فضلك؟',['Ich habe gestern gegessen.','Natürlich, hier ist mein Ausweis.'],1,['تنتظر الموظفة حتى تحضر هويتك.','تراجع الموظفة الهوية وتسلّمك بطاقة الغرفة.'],'Natürlich تعني بالطبع، وhier ist تعني ها هو.'),
  StoryStep('Das Frühstück gibt es von sieben bis zehn Uhr.','الإفطار من السابعة حتى العاشرة.',['Prima, dann komme ich um acht.','Prima, dann komme ich seit acht.'],0,['أصبح لديك موعد واضح للإفطار.','تستفسر الموظفة إن كنت تقصد الساعة الثامنة.'],'um تستخدم مع وقت محدد، seit للدلالة على مدة مستمرة من وقت سابق.')
 ]),
 StoryEpisode('B1','story-course','بداية دورة جديدة','A1-05.webp','تريد التسجيل في دورة لغة مسائية، لكن جدول عملك متغير.',[
  StoryStep('Warum möchten Sie den Abendkurs besuchen?','لماذا ترغب بحضور الدورة المسائية؟',['Weil ich tagsüber arbeite.','Weil ich arbeite tagsüber.'],0,['تفهم المستشارة سبب اختيارك وتبحث عن دورة مناسبة.','تطلب منك المستشارة توضيح سبب اختيار الدورة.'],'مع weil يأتي الفعل المصرف في نهاية الجملة التابعة.'),
  StoryStep('Der Kurs beginnt montags um sechs. Passt Ihnen das?','تبدأ الدورة الاثنين الساعة السادسة. هل يناسبك؟',['Obwohl ich arbeite, ich kann kommen.','Obwohl ich arbeite, kann ich kommen.'],1,['تلاحظ المستشارة أنك تحتاج لترتيب وقتك.','تسجل المستشارة أنك تستطيع حضور الموعد رغم العمل.'],'عندما تبدأ الجملة بـ obwohl، يأتي فعل الجملة الرئيسية مباشرة بعد الجملة التابعة.'),
  StoryStep('Was machen Sie, wenn Sie einen Termin verpassen?','ماذا ستفعل إذا فاتك موعد؟',['Dann bitte ich um die Unterlagen.','Dann ich bitte um die Unterlagen.'],0,['تطمئن المستشارة إلى خطتك لتعويض الدرس.','توضح المستشارة طريقة الحصول على مواد الدرس.'],'بعد Dann يأتي الفعل المصرف في الموقع الثاني.')
 ]),
 StoryEpisode('B2','story-meeting','قرار في اجتماع العمل','B2-01.webp','تشارك في اجتماع لمناقشة تأخر مشروع، وعليك اقتراح حل عملي ومحترم.',[
  StoryStep('Wie beurteilen Sie die Verzögerung?','كيف تقيّم التأخير؟',['Die Verzögerung ist zwar ärgerlich, lässt sich aber beheben.','Die Verzögerung ist zwar ärgerlich, weil aber lösbar.'],0,['يقدّر الفريق تقييمك المتوازن ويطلب خطة.','يطلب الفريق صياغة أوضح لتقييمك.'],'zwar … aber للموازنة بين الاعتراف بالمشكلة وتقديم جانب مقابل.'),
  StoryStep('Welche Maßnahmen schlagen Sie vor?','ما الإجراءات التي تقترحها؟',['Die Aufgaben sollten verteilt werden.','Die Aufgaben sollten verteilt worden.'],0,['يتفق الفريق على إعادة توزيع المهام.','يسأل الفريق عن الإجراء الذي تقصده.'],'بعد الفعل الناقص sollten في المبني للمجهول نستخدم werden مع اسم المفعول.'),
  StoryStep('Können wir den neuen Termin garantieren?','هل نستطيع ضمان الموعد الجديد؟',['Ja, das ist bestimmt möglich, obwohl wir keine Daten haben.','Das hängt davon ab, ob die Ressourcen ausreichen.'],1,['يطلب الفريق أدلة قبل تقديم ضمان.','يتفق الفريق على مراجعة الموارد قبل الالتزام.'],'الجواب الثاني أكثر دقة ومهنية: hängt davon ab, ob للتعبير عن شرط غير مؤكد.')
 ]),
 StoryEpisode('C1','story-seminar','دليل أم مجرد إشارة؟','B2-01.webp','تعرض نتائج بحث في ندوة أكاديمية. الهدف هو مناقشة الأدلة دون مبالغة.',[
  StoryStep('Was lässt sich aus den Daten ableiten?','ما الذي يمكن استنتاجه من البيانات؟',['Die Befunde deuten auf einen Zusammenhang hin.','Die Befunde beweisen ausnahmslos jede Ursache.'],0,['يشيد الحضور بتحفظك ويطلب توضيحًا.','يعترض أحد الحضور على الجزم بالسببية.'],'deuten auf … hin تعبر عن إشارة لا إثبات قاطع.'),
  StoryStep('Wie erklären Sie die begrenzte Stichprobe?','كيف تفسر محدودية العينة؟',['Die Ergebnisse sind deshalb uneingeschränkt gültig.','Die Aussagekraft ist aufgrund der Stichprobengröße begrenzt.'],1,['يسأل الحضور عن مبرر التعميم.','يتفهم الحضور القيد المنهجي الذي ذكرته.'],'Aussagekraft تعني قوة الدلالة، وaufgrund يوضح السبب.'),
  StoryStep('Welche weiteren Untersuchungen wären sinnvoll?','ما الدراسات الإضافية التي قد تكون مفيدة؟',['Weitere Studien könnten die Hypothese überprüfen.','Weitere Studien hätten die Hypothese überprüft gestern.'],0,['يوافق الحضور على اقتراح التحقق المستقبلي.','يطلب الحضور صياغة اقتراح للمستقبل.'],'könnten مع المصدر تعبّر عن اقتراح احتمالي بأسلوب مهني.')
 ]),
 StoryEpisode('C2','story-policy','وجهات نظر متعارضة','B2-01.webp','تشارك في نقاش بشأن سياسة العمل المرن، وعليك الموازنة بين الحجج المتعارضة.',[
  StoryStep('Ist der Einwand Ihrer Kollegin stichhaltig?','هل اعتراض زميلتك وجيه؟',['Der Einwand ist zwar berechtigt, jedoch nicht ausschlaggebend.','Der Einwand ist entweder berechtigt, jedoch auch ausschlaggebend nicht.'],0,['يستمر النقاش على أساس التمييز بين قوة الاعتراض وحسمه.','يطلب المحاور إعادة صياغة موقفك.'],'zwar … jedoch تقر بحجة دون اعتبارها حاسمة.'),
  StoryStep('Reicht die bisherige Erfahrung als Beleg aus?','هل تكفي الخبرة السابقة كدليل؟',['Eine positive Erfahrung ersetzt jeden Nachweis.','Ein Indiz allein stellt keinen hinreichenden Nachweis dar.'],1,['يطلب المحاور التمييز بين التجربة الشخصية والدليل العام.','تتفق المجموعة على الحاجة لأدلة إضافية.'],'hinreichender Nachweis يعني إثباتًا كافيًا، لا مجرد إشارة.'),
  StoryStep('Wie ließe sich ein tragfähiger Kompromiss erzielen?','كيف يمكن الوصول إلى تسوية قابلة للاستمرار؟',['Durch eine sorgfältige Abwägung der widerstreitenden Interessen.','Durch eine sorgfältige Aufhebung aller Interessen ohne Abwägung.'],0,['تقترح المجموعة تجربة محدودة تراعي المصالح المتعارضة.','يدعو المحاور إلى مراجعة المصالح التي لم يراعها الاقتراح.'],'Abwägung der widerstreitenden Interessen تعني الموازنة بين المصالح المتعارضة.')
 ])
];
StoryEpisode? storyById(String id){for(final s in storyEpisodes){if(s.id==id)return s;}return null;}
class StoryRun {
  StoryRun(this.episode);
  final StoryEpisode episode;
  final choices=<int>[];
  int get score=>choices.asMap().entries.where((e)=>e.value==episode.steps[e.key].correct).length;
  bool get complete=>choices.length==episode.steps.length;
  String get lastConsequence=>choices.isEmpty?episode.intro:episode.steps[choices.length-1].consequences[choices.last];
  void choose(int index){if(complete)throw StateError('Story finished');if(index<0||index>=episode.steps[choices.length].options.length)throw RangeError.value(index);choices.add(index);}
  String get ending=>score==episode.steps.length?'وصلت إلى نهاية المغامرة بنجاح، وأتقنت جميع قراراتها.':score>=2?'وصلت إلى النهاية بعد بعض التوضيحات. راجع القرار الذي أربكك.':'احتجت إلى مساعدة إضافية في الموقف. أعد القصة بعد مراجعة التفسيرات.';
}
