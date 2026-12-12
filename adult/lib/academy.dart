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
 String get level=>id.split('-').first.toUpperCase();
}
const academyLevels=['A1','A2','B1','B2','C1','C2'];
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
 AcademyUnit('a2-service','خدمة العملاء والشكوى','افهم رسالة عن طلب متأخر واطلب حلًا مهذبًا.',[
 ('Seit einer Woche warte ich auf …','seit + Dativ تعبّر عن انتظار بدأ في الماضي ولا يزال مستمرًا.'),
 ('Obwohl …, …','جملة التنازل: يأتي الفعل في نهاية الجملة التابعة، ثم الفعل في مطلع الرئيسية إذا بدأت بالتابعة.'),
 ('Könnten Sie mir … schicken?','طلب مهذب باستخدام Konjunktiv II مع المصدر في النهاية.'),
 ],[
 AcademyTask(SkillKind.reading,'Guten Tag, Ihre Bestellung wurde am Montag verschickt. Wegen eines technischen Problems kommt das Paket erst am Freitag an. Falls Sie nicht zu Hause sind, können Sie es ab Samstag in der Filiale abholen.','متى يمكنك استلام الطرد من الفرع؟',['Ab Samstag.','Am Montag.','Vor Freitag.'],'Ab Samstag.','ab يحدد بداية فترة الاستلام، وerst am Freitag تعني أن الوصول لن يكون قبل الجمعة.'),
 AcademyTask(SkillKind.listening,'Leider ist das Gerät zurzeit nicht auf Lager. Wir können Ihnen entweder den Kaufpreis erstatten oder nächste Woche ein Ersatzgerät schicken.','ما الخياران اللذان اقترحهما الموظف؟',['إعادة المبلغ أو إرسال جهاز بديل الأسبوع المقبل.','إصلاح الجهاز اليوم أو دفع مبلغ إضافي.','تسليم الجهاز اليوم أو إلغاء الضمان.'],'إعادة المبلغ أو إرسال جهاز بديل الأسبوع المقبل.','entweder … oder = إما … أو؛ erstatten = يعيد المبلغ؛ Ersatzgerät = جهاز بديل.'),
 AcademyTask(SkillKind.writing,'','اكتب: هل يمكنكم إرسال فاتورة جديدة إليّ؟',[],'Könnten Sie mir eine neue Rechnung schicken?','mir في حالة Dativ، والفاتورة مفعول مباشر Akkusativ، وschicken في نهاية السؤال.',alternatives:['Können Sie mir eine neue Rechnung schicken?','Könnten Sie mir bitte eine neue Rechnung schicken?']),
 AcademyTask(SkillKind.reading,'Obwohl ich das Geld bereits überwiesen habe, ist die Bestellung noch nicht bestätigt.','ما العلاقة بين الجزأين؟',['تعارض بين الدفع وعدم التأكيد.','سبب دفع المبلغ.','شرط لإلغاء الطلب.'],'تعارض بين الدفع وعدم التأكيد.','obwohl تعبّر عن التنازل: النتيجة غير المتوقعة رغم تحقق الفعل الأول.'),
 ]),
 AcademyUnit('b1-study','الدراسة والتخطيط المشترك','استخرج شروط مهمة دراسية، ونسّق المسؤوليات والمواعيد.',[
 ('Falls … / damit …','falls شرط محتمل؛ damit غرض مقصود. الفعل في نهاية الجملة التابعة.'),
 ('sich um etwas kümmern','يتولى أمرًا؛ um يتبعها Akkusativ.'),
 ('bis spätestens Freitag','في موعد أقصاه الجمعة.'),
 ],[
 AcademyTask(SkillKind.reading,'Die Hausarbeit ist bis Freitag einzureichen. Wer eine Verlängerung benötigt, muss den Antrag spätestens am Mittwoch stellen. Eine Verlängerung wird nur bei nachvollziehbaren Gründen gewährt.','طالب يريد تمديدًا. ما الخطوة المطلوبة؟',['أن يطلب التمديد بحلول الأربعاء مع سبب مفهوم.','أن يسلّم العمل بعد الجمعة دون طلب.','أن يطلب التمديد بعد الموعد النهائي.'],'أن يطلب التمديد بحلول الأربعاء مع سبب مفهوم.','spätestens am Mittwoch حد زمني للطلب، وnur bei تضع شرطًا للموافقة.'),
 AcademyTask(SkillKind.listening,'Ich übernehme die Literaturrecherche, aber die Auswertung der Interviews schaffe ich diese Woche nicht. Falls du Zeit hast, könntest du diesen Teil übernehmen?','ما الذي يطلبه المتحدث؟',['أن يتولى الزميل تحليل المقابلات إن كان لديه وقت.','أن يتولى الزميل البحث عن المراجع بدلًا منه.','أن يؤجل تسليم المشروع كله.'],'أن يتولى الزميل تحليل المقابلات إن كان لديه وقت.','Auswertung der Interviews تحليل المقابلات، وfalls تقدّم شرطًا محتملًا.'),
 AcademyTask(SkillKind.writing,'','اكتب: سأرسل لك الملف لكي تتمكن من مراجعته.',[],'Ich schicke dir die Datei, damit du sie prüfen kannst.','damit تربط الغرض بالفعل المساعد في نهاية الجملة.',alternatives:['Ich sende dir die Datei, damit du sie prüfen kannst.','Ich schicke dir die Datei, damit du sie überprüfen kannst.']),
 AcademyTask(SkillKind.reading,'Falls die Ergebnisse nicht eindeutig sind, sollten wir die Schlussfolgerung vorsichtiger formulieren.','ما المقصود بالاقتراح؟',['صياغة الاستنتاج بحذر إذا لم تكن النتائج واضحة.','إخفاء النتائج التي لا تدعم الاستنتاج.','اعتبار كل النتائج نهائية.'],'صياغة الاستنتاج بحذر إذا لم تكن النتائج واضحة.','falls شرط، sollten اقتراح، وvorsichtiger صيغة مقارنة تعني بمزيد من الحذر.'),
 ]),
 AcademyUnit('b2-debate','الحجة والرأي في النقاش','تميّز بين موقف الكاتب والحجة المضادة، وصغ اقتراحًا متوازنًا.',[
 ('einerseits … andererseits','عرض جانبي قضية من دون اختزال التعارض.'),
 ('Zwar …, jedoch …','الاعتراف بنقطة ثم استدراك أو اعتراض.'),
 ('unter der Voraussetzung, dass …','شرط رسمي؛ dass تتطلب الفعل في النهاية.'),
 ],[
 AcademyTask(SkillKind.reading,'Die Einführung flexibler Arbeitszeiten wird häufig mit höherer Zufriedenheit begründet. Zwar profitieren viele Beschäftigte von größerer Autonomie, jedoch kann fehlende Abstimmung die Zusammenarbeit erschweren. Entscheidend ist deshalb nicht die Flexibilität an sich, sondern die Vereinbarung verlässlicher Kommunikationszeiten.','ما الأطروحة الأساسية للكاتب؟',['الفائدة تعتمد على تنسيق أوقات التواصل، لا المرونة وحدها.','الكاتب يرفض أوقات العمل المرنة مطلقًا.','الاستقلالية تجعل التنسيق غير ضروري.'],'الفائدة تعتمد على تنسيق أوقات التواصل، لا المرونة وحدها.','zwar … jedoch تعترف بالفائدة وتطرح اعتراضًا؛ nicht … sondern تحدد العامل الحاسم.'),
 AcademyTask(SkillKind.listening,'Die vorgeschlagene Maßnahme könnte kurzfristig Kosten senken. Ob sie langfristig sinnvoll ist, hängt allerdings davon ab, ob die eingesparten Mittel in Weiterbildung investiert werden. Ohne diese Investition drohen Qualitätsverluste.','ما شرط جدوى الإجراء على المدى البعيد؟',['استثمار الأموال الموفرة في التدريب.','خفض ميزانية التدريب.','التخلي عن قياس الجودة.'],'استثمار الأموال الموفرة في التدريب.','hängt davon ab, ob تحدد شرطًا للنتيجة، وdrohen تشير إلى خطر محتمل لا نتيجة مؤكدة.'),
 AcademyTask(SkillKind.writing,'','اربط الجملتين باستعمال zwar وjedoch: Die Lösung ist günstig. Sie ist nicht nachhaltig.',[],'Zwar ist die Lösung günstig, jedoch ist sie nicht nachhaltig.','عند بدء الجملة بـ zwar أو jedoch يأتي الفعل بعدها في المرتبة الثانية.',alternatives:['Die Lösung ist zwar günstig, jedoch ist sie nicht nachhaltig.','Die Lösung ist zwar günstig, jedoch nicht nachhaltig.']),
 AcademyTask(SkillKind.reading,'Unter der Voraussetzung, dass die Pilotphase transparent ausgewertet wird, wäre eine schrittweise Einführung vertretbar.','ما درجة التزام المتحدث؟',['قبول مشروط لتطبيق تدريجي.','موافقة نهائية غير مشروطة.','رفض كامل حتى مع التقييم.'],'قبول مشروط لتطبيق تدريجي.','wäre … vertretbar صياغة تحفظية، وunter der Voraussetzung قيد صريح.'),
 ]),
 AcademyUnit('c1-research','تحليل النص الأكاديمي','استخلص حدود الاستنتاج، وميّز بين الارتباط والسببية، واكتب صياغة متحفظة.',[
 ('lässt sich daraus nicht ableiten','صياغة موضوعية تعني أنه لا يمكن استنتاج الأمر من الأدلة المتاحة.'),
 ('insofern …, als …','ربط يحدد النطاق الذي يصح فيه الادعاء.'),
 ('einen Befund relativieren','تقييد دلالة نتيجة أو وضعها في سياقها المنهجي.'),
 ],[
 AcademyTask(SkillKind.reading,'In der Untersuchung ging eine höhere Teilnahme an Fortbildungen mit einer geringeren Personalfluktuation einher. Da die Beschäftigten jedoch nicht zufällig auf die Gruppen verteilt wurden, bleibt offen, ob die Fortbildungen den Unterschied verursachten oder ob besonders motivierte Teams von vornherein häufiger daran teilnahmen. Die Befunde sind somit als Hinweis, nicht als Nachweis einer kausalen Wirkung zu verstehen.','ما القيد المنهجي الأهم؟',['عدم التوزيع العشوائي يجعل عوامل الاختيار تفسيرًا بديلًا.','غياب أي ارتباط بين التدريب ودوران الموظفين.','ثبوت أن التدريب هو السبب الوحيد.'],'عدم التوزيع العشوائي يجعل عوامل الاختيار تفسيرًا بديلًا.','einhergehen mit ارتباط؛ bleibt offen يشير إلى عدم الحسم؛ Hinweis لا يساوي Nachweis.'),
 AcademyTask(SkillKind.listening,'Die Autorin stellt die Relevanz der Daten nicht grundsätzlich infrage. Sie bemängelt vielmehr, dass der gewählte Zeitraum konjunkturelle Schwankungen nicht ausreichend erfasst. Ihre Kritik richtet sich damit primär gegen die Reichweite der Schlussfolgerung.','إلى ماذا يتجه النقد تحديدًا؟',['نطاق الاستنتاج بسبب الفترة الزمنية المحدودة.','أمانة المؤلفة في نقل البيانات.','وجود البيانات من الأساس.'],'نطاق الاستنتاج بسبب الفترة الزمنية المحدودة.','vielmehr يصحح تفسيرًا سابقًا؛ Reichweite der Schlussfolgerung تعني مدى صلاحية الاستنتاج.'),
 AcademyTask(SkillKind.writing,'','أعد الصياغة بصيغة lässt sich: Man kann daraus keinen eindeutigen Schluss ziehen.',[],'Daraus lässt sich kein eindeutiger Schluss ziehen.','lassen sich + مصدر تؤدي معنى الإمكان بصيغة شبه مبنية للمجهول؛ Schluss فاعل نحوي.',alternatives:['Ein eindeutiger Schluss lässt sich daraus nicht ziehen.','Es lässt sich daraus kein eindeutiger Schluss ziehen.']),
 AcademyTask(SkillKind.reading,'Die Ergebnisse sind insofern aussagekräftig, als sie die Entwicklung innerhalb der untersuchten Stichprobe dokumentieren. Eine Verallgemeinerung auf andere Gruppen wäre hingegen verfrüht.','ما الذي تسمح به النتائج؟',['وصف التطور داخل العينة، دون تعميمه تلقائيًا.','إثبات النتيجة لكل المجموعات.','استبعاد إمكانية تطبيقها مستقبلًا على أي مجموعة.'],'وصف التطور داخل العينة، دون تعميمه تلقائيًا.','insofern … als تحدد نطاق الصلاحية؛ hingegen تقابل هذا النطاق بتعميم سابق لأوانه.'),
 ]),
 AcademyUnit('c2-interpretation','الدلالة الضمنية والأسلوب','حلّل التلميح والسخرية الدقيقة وحدود الادعاء، واختر صياغة رسمية مكافئة.',[
 ('nicht von der Hand zu weisen','تعبير اصطلاحي: لا يمكن رفضه أو تجاهله بسهولة، وليس إقرارًا نهائيًا.'),
 ('sich in etwas erschöpfen','ينحصر في شيء دون أن يتعداه؛ قد يحمل نقدًا ضمنيًا.'),
 ('wohl kaum','تخفيف لغوي ظاهري يحمل غالبًا تشكيكًا قويًا بحسب السياق.'),
 ],[
 AcademyTask(SkillKind.reading,'Die Reform verspricht, den bürokratischen Aufwand zu halbieren. Bemerkenswert ist dabei, dass die einzige bislang beschlossene Maßnahme in der Einrichtung einer neuen Berichtsstelle besteht. Man wird der Verwaltung wohl kaum vorwerfen können, es fehle ihr an Einfallsreichtum bei der Schaffung zusätzlicher Verfahren.','ما الوظيفة الأسلوبية للجملة الأخيرة؟',['سخرية من زيادة الإجراءات تحت شعار تقليلها.','مدح حرفي لكفاءة الإجراءات الجديدة.','إقرار بأن الإصلاح حقق هدفه بالفعل.'],'سخرية من زيادة الإجراءات تحت شعار تقليلها.','المفارقة بين الوعد والإجراء الفعلي تجعل المديح الظاهري نقدًا ساخرًا؛ wohl kaum تقوي التلميح.'),
 AcademyTask(SkillKind.listening,'Der Einwand, eine vollständige Umstellung sei mit erheblichen Risiken verbunden, ist nicht von der Hand zu weisen. Daraus folgt indes keineswegs, dass auch begrenzte und überprüfbare Änderungen unterbleiben müssten.','ما الذي يميز موقف المتحدث؟',['يعترف بمخاطر التحول الكامل دون استبعاد تغييرات محدودة.','يعد المخاطر وهمية ويريد تحولًا كاملًا فورًا.','يستنتج أن كل تغيير يجب منعه.'],'يعترف بمخاطر التحول الكامل دون استبعاد تغييرات محدودة.','indes للاستدراك، keineswegs نفي قوي، وunterbleiben يعني ألا يتم الأمر.'),
 AcademyTask(SkillKind.writing,'','أعد صياغة العبارة باستخدام التعبير sich in … erschöpfen: Die Diskussion beschränkt sich auf bloße Absichtserklärungen.',[],'Die Diskussion erschöpft sich in bloßen Absichtserklärungen.','sich erschöpfen in + Dativ يشير إلى محدودية النقاش؛ bloßen صفة جمع في Dativ.'),
 AcademyTask(SkillKind.reading,'Das Gutachten legt nahe, die Regelung könnte in Einzelfällen unverhältnismäßige Folgen zeitigen. Es enthält jedoch weder eine abschließende Bewertung noch eine Aussage darüber, in welchem Umfang solche Folgen tatsächlich eingetreten sind.','أي تلخيص يحافظ على حدود النص؟',['التقرير يشير إلى احتمال آثار غير متناسبة دون حسم تقييمها أو مدى تحققها.','التقرير يثبت وقوع آثار غير متناسبة على نطاق واسع.','التقرير ينفي وجود أي أثر سلبي.'],'التقرير يشير إلى احتمال آثار غير متناسبة دون حسم تقييمها أو مدى تحققها.','legt nahe وkönnte تدلان على الاحتمال؛ weder … noch تنفي وجود تقييم نهائي وقياس لمدى الوقوع.'),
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

const academyExams=[
 academyExam,
 AcademyUnit('a2-mini-exam','اختبار A2 التدريبي','مهام مستقلة في فهم الرسائل والاستماع وصياغة الطلبات.',[],[
 AcademyTask(SkillKind.reading,'Ihre Reparatur ist abgeschlossen. Sie können das Fahrrad am Mittwoch ab 14 Uhr abholen. Bitte bringen Sie den Abholschein mit. Falls Sie erst am Donnerstag kommen, geben Sie uns kurz Bescheid.','ما المطلوب إن حضرت الخميس؟',['إبلاغ الورشة مسبقًا.','دفع رسوم إضافية.','إحضار دراجة أخرى.'],'إبلاغ الورشة مسبقًا.','Bescheid geben = إبلاغ شخص؛ falls تحدد الشرط.'),
 AcademyTask(SkillKind.listening,'Der Kurs am Dienstag fällt leider aus. Stattdessen findet er am Donnerstag zur gleichen Uhrzeit statt.','ما التغيير؟',['نقل الحصة إلى الخميس في الوقت نفسه.','تغيير وقت الثلاثاء فقط.','إلغاء جميع الحصص.'],'نقل الحصة إلى الخميس في الوقت نفسه.','ausfallen = يُلغى؛ stattdessen = بدلًا من ذلك.'),
 AcademyTask(SkillKind.writing,'','اكتب: هل يمكنكم تأكيد الموعد لي؟',[],'Könnten Sie mir den Termin bestätigen?','mir مفعول غير مباشر وden Termin مفعول مباشر.',alternatives:['Können Sie mir den Termin bestätigen?','Könnten Sie mir bitte den Termin bestätigen?']),
 ],seconds:300),
 AcademyUnit('b1-mini-exam','اختبار B1 التدريبي','استخلص الشروط من نص مهني، وافهم اقتراحًا، وعبّر عن السبب.',[],[
 AcademyTask(SkillKind.reading,'Wer an der Fortbildung teilnehmen möchte, muss sich bis Montag anmelden. Die Teilnahme ist kostenlos, sofern die Abteilung die Reisekosten übernimmt. Wer nicht kommen kann, soll spätestens zwei Tage vorher absagen.','متى تكون المشاركة مجانية بحسب النص؟',['عندما يتحمل القسم تكاليف السفر.','عندما يسجل الموظف بعد الاثنين.','عندما يلغي الموظف مشاركته.'],'عندما يتحمل القسم تكاليف السفر.','sofern تضع شرطًا؛ übernehmen يعني يتكفل بالتكاليف.'),
 AcademyTask(SkillKind.listening,'Ich würde die Besprechung gern verschieben, weil uns noch wichtige Zahlen fehlen. Wenn wir sie morgen bekommen, können wir am Freitag eine fundierte Entscheidung treffen.','لماذا يريد تأجيل الاجتماع؟',['لانتظار بيانات مهمة قبل اتخاذ القرار.','لأن القرار اتخذ بالفعل.','لأنه لن يحضر يوم الجمعة.'],'لانتظار بيانات مهمة قبل اتخاذ القرار.','weil تقدم السبب، وfundiert يعني مستندًا إلى أساس أو معلومات.'),
 AcademyTask(SkillKind.writing,'','اربط الجملتين بـ weil: Ich bleibe heute zu Hause. Ich bin krank.',[],'Ich bleibe heute zu Hause, weil ich krank bin.','في الجملة التابعة التي تبدأ بـ weil يأتي الفعل المصرف في النهاية.',alternatives:['Weil ich krank bin, bleibe ich heute zu Hause.']),
 ],seconds:360),
 AcademyUnit('b2-mini-exam','اختبار B2 التدريبي','حلّل موقفًا متحفظًا، وافهم شرطًا، وأعد صياغة حجة.',[],[
 AcademyTask(SkillKind.reading,'Ein generelles Verbot privater Mobiltelefone am Arbeitsplatz würde zwar Ablenkungen reduzieren. Es ließe jedoch außer Acht, dass Beschäftigte in bestimmten Situationen erreichbar bleiben müssen. Eine klare Regelung für Besprechungen erscheint daher sinnvoller als ein pauschales Verbot.','أي إجراء يفضله الكاتب؟',['تنظيم الاستخدام في الاجتماعات بدل الحظر الشامل.','السماح غير المحدود بالهاتف في كل الأوقات.','منع الهواتف الخاصة تمامًا.'],'تنظيم الاستخدام في الاجتماعات بدل الحظر الشامل.','erscheint sinnvoller يعبر عن تفضيل؛ pauschal تعني شاملًا دون تفصيل.'),
 AcademyTask(SkillKind.listening,'Die geplante Erweiterung wäre durchaus finanzierbar, vorausgesetzt, dass wir die laufenden Ausgaben nicht erhöhen. Eine einmalige Förderung allein reicht dafür nicht aus.','ما القيد الذي يضعه المتحدث؟',['عدم زيادة النفقات الجارية.','إلغاء الدعم المالي.','تأجيل المشروع لأجل غير مسمى.'],'عدم زيادة النفقات الجارية.','vorausgesetzt, dass تعني بشرط أن؛ laufende Ausgaben نفقات مستمرة.'),
 AcademyTask(SkillKind.writing,'','أعد الصياغة باستعمال obwohl: Die Nachfrage steigt. Das Angebot bleibt unverändert.',[],'Obwohl die Nachfrage steigt, bleibt das Angebot unverändert.','obwohl للتنازل؛ يتقدم bleibt على الفاعل في الجملة الرئيسية بعد التابعة.',alternatives:['Das Angebot bleibt unverändert, obwohl die Nachfrage steigt.']),
 ],seconds:420),
 AcademyUnit('c1-mini-exam','اختبار C1 التدريبي','قيّم حدود الاستدلال، واستخلص هدف النقد، وأعد صياغة أكاديمية.',[],[
 AcademyTask(SkillKind.reading,'Die Erhebung dokumentiert eine Zunahme der Nutzung digitaler Lernangebote. Ungeklärt bleibt allerdings, ob diese Entwicklung auf eine verbesserte Zugänglichkeit oder auf veränderte institutionelle Anforderungen zurückzuführen ist. Die bloße Häufigkeit der Nutzung lässt zudem keine Rückschlüsse auf die Qualität des Lernprozesses zu.','أي نتيجة يدعمها النص مباشرة؟',['ازدياد الاستخدام دون حسم سببه أو أثره في الجودة.','ارتفاع جودة التعلم بسبب الرقمنة.','ثبوت أن المتطلبات المؤسسية وحدها سبب الزيادة.'],'ازدياد الاستخدام دون حسم سببه أو أثره في الجودة.','ungeklärt bleibt وlässt keine Rückschlüsse zu تحددان حدود الاستنتاج.'),
 AcademyTask(SkillKind.listening,'Die Kritik an der Datenerhebung ist insofern berechtigt, als bestimmte Bevölkerungsgruppen unterrepräsentiert sind. Daraus lässt sich jedoch nicht ableiten, dass sämtliche Befunde wertlos wären.','ما الموقف من النقد؟',['قبول النقد في نطاق محدود دون رفض كل النتائج.','رفض النقد تمامًا.','رفض جميع النتائج بلا استثناء.'],'قبول النقد في نطاق محدود دون رفض كل النتائج.','insofern … als يحدد نطاق الموافقة؛ daraus lässt sich nicht ableiten يمنع الاستنتاج المفرط.'),
 AcademyTask(SkillKind.writing,'','أعد الصياغة بـ lässt sich: Man kann die Ursache nicht eindeutig bestimmen.',[],'Die Ursache lässt sich nicht eindeutig bestimmen.','lassen sich مع المصدر تعبر عن إمكان الفعل بصيغة غير شخصية المعنى.',alternatives:['Es lässt sich die Ursache nicht eindeutig bestimmen.']),
 ],seconds:480),
 AcademyUnit('c2-mini-exam','اختبار C2 التدريبي','حلل المفارقة والأسلوب الضمني، وميّز بين الاحتمال والإثبات.',[],[
 AcademyTask(SkillKind.reading,'Die Kommission hatte angekündigt, ihre Entscheidungswege zu verkürzen. Nach einem halben Jahr ist immerhin ein Verfahren beschlossen worden, mit dem über die Einsetzung einer Arbeitsgruppe zur Prüfung möglicher Vereinfachungen entschieden werden soll. An Gründlichkeit mangelt es dem Vorhaben offensichtlich nicht.','ما معنى الجملة الأخيرة في سياقها؟',['سخرية من إطالة الإجراءات بدل اختصارها.','إشادة حرفية بإنجاز اختصار الإجراءات.','تأكيد أن العمل انتهى.'],'سخرية من إطالة الإجراءات بدل اختصارها.','المديح الظاهري للحرص يتناقض مع البطء والتعقيد الموصوفين؛ هذه مفارقة ساخرة.'),
 AcademyTask(SkillKind.listening,'Der Verdacht, wirtschaftliche Erwägungen hätten die Entscheidung beeinflusst, mag naheliegen. Ihn als erwiesen hinzustellen, wäre angesichts der lückenhaften Dokumentation jedoch verfehlt.','ما الفرق الذي يؤكد عليه المتحدث؟',['معقولية الاشتباه لا تعني ثبوت الادعاء.','نقص الوثائق يثبت عدم وجود تأثير.','الاشتباه وحده دليل قاطع.'],'معقولية الاشتباه لا تعني ثبوت الادعاء.','mag naheliegen يقر بمعقولية الاحتمال؛ als erwiesen hinstellen يعني تقديمه باعتباره ثابتًا.'),
 AcademyTask(SkillKind.writing,'','أعد الصياغة باستخدام nicht von der Hand zu weisen: Der Einwand lässt sich nicht einfach zurückweisen.',[],'Der Einwand ist nicht von der Hand zu weisen.','التعبير الاصطلاحي يدل على أن الاعتراض جدير بالنظر ولا يمكن رفضه بسهولة.'),
 ],seconds:480),
];

class GlassDock extends StatelessWidget{
 const GlassDock({super.key,required this.selected,required this.onSelect});final int selected;final ValueChanged<int> onSelect;
 @override Widget build(BuildContext context)=>SafeArea(top:false,child:Padding(padding:const EdgeInsets.fromLTRB(12,0,12,8),child:ClipRRect(borderRadius:BorderRadius.circular(26),child:BackdropFilter(filter:ui.ImageFilter.blur(sigmaX:22,sigmaY:22),child:DecoratedBox(decoration:BoxDecoration(color:const Color(0xd9262b36),border:Border.all(color:const Color(0x40e0e4ec)),borderRadius:BorderRadius.circular(26)),child:Row(children:[
 for(int i=0;i<4;i++)Expanded(child:Semantics(button:true,selected:selected==i,child:InkWell(key:ValueKey('dock-$i'),onTap:()=>onSelect(i),child:Padding(padding:const EdgeInsets.symmetric(vertical:9,horizontal:2),child:Column(mainAxisSize:MainAxisSize.min,children:[
  Container(padding:const EdgeInsets.symmetric(horizontal:15,vertical:6),decoration:BoxDecoration(color:selected==i?accent:Colors.transparent,borderRadius:BorderRadius.circular(15)),child:Icon([Icons.home_outlined,Icons.auto_stories_outlined,Icons.public_outlined,Icons.insights_outlined][i],color:selected==i?bg:subdued,size:23)),gap(2),Text(['يومي','الأكاديمية','الحياة','سجلي'][i],style:TextStyle(color:selected==i?white:subdued,fontSize:11,fontWeight:selected==i?FontWeight.w700:FontWeight.w400)),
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
class AcademyPanel extends StatefulWidget{
 const AcademyPanel({super.key,required this.store});final Progress store;
 @override State<AcademyPanel> createState()=>_AcademyPanelState();
}
class _AcademyPanelState extends State<AcademyPanel>{
 String get level=>store.studyLevel;
 Future<void> changeLevel(String value)async{try{await store.selectLevel(value);}catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذر حفظ المستوى.')));}}
 Progress get store=>widget.store;
 void open(BuildContext context,AcademyUnit unit)=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyBrief(unit:unit,store:store)));
 @override Widget build(BuildContext context){
 final units=academyUnits.where((u)=>u.level==level).toList();
 final exam=academyExams.firstWhere((e)=>e.level==level);
 final allLevel=originalCourseUnits.where((u)=>u.level==level).toList();
 final mastered=allLevel.where((u)=>(store.academyBest(u.id)??-1)>=(u.tasks.length*.8).ceil()).length;
 final targets={'A1':'التعارف والحياة الأساسية','A2':'التعامل مع المعاملات اليومية','B1':'الاستقلال في الحياة والدراسة','B2':'الحجج والعمل والنقاش','C1':'اللغة الأكاديمية والمهنية','C2':'الدقة والأسلوب والمعاني الضمنية'};
 return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
  over('DEUTSCH / ACADEMY'),gap(10),title('مسارك في الألمانية',size:31),small('اختر مستواك. يمكنك العودة لأي مستوى دون فقدان تقدمك.'),gap(16),
  Wrap(spacing:8,runSpacing:6,children:[for(final v in academyLevels)ChoiceChip(key:ValueKey('level-$v'),label:Text(v),selected:level==v,onSelected:(_)=>changeLevel(v))]),
  gap(20),
  Row(children:[title(level,size:32),const SizedBox(width:14),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(targets[level]!,style:const TextStyle(fontWeight:FontWeight.w700)),small('$mastered من ${allLevel.length} وحدات متقنة')]))]),
  gap(12),LinearProgressIndicator(value:allLevel.isEmpty?0:mastered/allLevel.length,color:accent,backgroundColor:surface),gap(14),
  for(final chapter in khutwaChapters.where((c)=>c.level==level))...[ChapterEntry(chapter:chapter,store:store),gap(14)],
  for(int i=0;i<units.length;i++)...[
   ListTile(key:ValueKey('unit-${units[i].id}'),contentPadding:EdgeInsets.zero,leading:CircleAvatar(backgroundColor:surface,foregroundColor:accent,child:Text('0${i+1}')),title:title(units[i].name,size:18),subtitle:small(units[i].goal),trailing:const Icon(Icons.chevron_left,color:accent),onTap:()=>open(context,units[i])),const Divider(color:surface),
  ],
  gap(20),ListTile(key:const ValueKey('voice-studio'),contentPadding:EdgeInsets.zero,leading:const Icon(Icons.graphic_eq_rounded,color:accent,size:32),title:title('استوديو النطق',size:18),subtitle:small('استمع، تحدّث، وقارن النص الملتقط · $level'),trailing:const Icon(Icons.chevron_left,color:accent),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>VoiceStudio(level:level)))),
  gap(24),block(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[over('ASSESSMENT / $level'),gap(9),title('غرفة الامتحان',size:23),small('${exam.tasks.length} مهام · ${exam.seconds~/60} دقائق · لا تصحيح قبل التسليم'),if(store.academyBest(exam.id)!=null)small('أفضل نتيجة: ${store.academyBest(exam.id)} / ${exam.tasks.length}'),gap(16),FilledButton(onPressed:()=>open(context,exam),child:const Text('افتح الاختبار'))])),
  gap(16),CourseLibraryEntry(store:store,level:level),gap(18),small('منهج أولي متدرج · الاختبارات تدريبية وليست اعتمادًا رسميًا.'),
 ]);
 }
}
class AcademyBrief extends StatelessWidget{
 const AcademyBrief({super.key,required this.unit,required this.store});final AcademyUnit unit;final Progress store;
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text('الأكاديمية / ${unit.level}')),body:ListView(padding:const EdgeInsets.all(22),children:[
  over(unit.exam?'EXAM ROOM':'STUDY SESSION'),gap(12),title(unit.name,size:30),gap(10),Text(unit.goal),gap(22),
  if(unit.exam)...[block(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[title('تعليمات الاختبار',size:19),gap(),const Text('يمكن الرجوع إلى الأسئلة وتعديل إجاباتك. ينتهي الاختبار تلقائيًا عند انتهاء الوقت. لكل سؤال نقطة واحدة؛ الإجابات الكتابية تُقارن بصيغ محددة. هذا ليس امتحانًا رسميًا ولا يشمل المحادثة الشفهية.' )]))]
  else for(final n in unit.notes)...[if(n.$1=='شرح الدرس')title(n.$1,size:20)else if(RegExp(r'[\u0600-\u06ff]').hasMatch(n.$1))title(n.$1,size:20)else de(n.$1,size:20),gap(8),Text(n.$2),gap(),const Divider(color:surface),gap()],
 ]),bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(18),child:FilledButton(onPressed:()=>Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>AcademyRun(unit:unit,store:store))),child:Text(unit.exam?'ابدأ الوقت':'ابدأ التدريب')))));
}
class AcademyRun extends StatefulWidget{
 const AcademyRun({super.key,required this.unit,required this.store,this.now=DateTime.now,this.reviewIndices});final AcademyUnit unit;final Progress store;final DateTime Function() now;final List<int>? reviewIndices;
 @override State<AcademyRun> createState()=>_AcademyRunState();
}
class _AcademyRunState extends State<AcademyRun> with WidgetsBindingObserver{
 final input=TextEditingController();final tts=FlutterTts();late final indices=widget.reviewIndices??List<int>.generate(widget.unit.tasks.length,(i)=>i);late final tasks=indices.map((i)=>widget.unit.tasks[i]).toList();late final answers=List<String>.filled(tasks.length,'');
 bool get exam=>widget.unit.exam&&widget.reviewIndices==null;
 bool get review=>widget.reviewIndices!=null;
 late final DateTime deadline;int audioToken=0;Future<void> audioQueue=Future.value();Timer? clock;int at=0,remaining=0;bool checked=false,done=false,saving=false,expired=false;String? error;
 AcademyTask get task=>tasks[at];
 int get score=>List.generate(answers.length,(i)=>tasks[i].matches(answers[i])?1:0).fold(0,(a,b)=>a+b);
 @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);deadline=widget.now().add(Duration(seconds:widget.unit.seconds));if(exam){remaining=widget.unit.seconds;clock=Timer.periodic(const Duration(seconds:1),(_)=>tick());}}
 void tick(){if(!mounted||done||saving||error!=null||!exam)return;final left=deadline.difference(widget.now()).inMilliseconds;setState(()=>remaining=left<=0?0:(left/1000).ceil());if(remaining==0){expired=true;clock?.cancel();finish();}}
 @override void didChangeAppLifecycleState(AppLifecycleState state){if(state==AppLifecycleState.resumed){tick();}else{stop();}}
 void stop(){audioToken++;audioQueue=audioQueue.then((_)async{try{await tts.stop().timeout(const Duration(seconds:2));}catch(_){}});}
 void listen(){final token=++audioToken,text=task.source;audioQueue=audioQueue.then((_)async{try{await tts.stop().timeout(const Duration(seconds:2));if(!mounted||token!=audioToken)return;await tts.setLanguage('de-DE').timeout(const Duration(seconds:2));if(!mounted||token!=audioToken)return;await tts.setSpeechRate(.4).timeout(const Duration(seconds:2));if(!mounted||token!=audioToken)return;await tts.speak(text).timeout(const Duration(seconds:3));}catch(_){if(mounted&&token==audioToken)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('الصوت غير متاح على هذا الجهاز.')));}});}
 void move(int i){FocusScope.of(context).unfocus();stop();setState((){at=i;checked=false;input.text=answers[i];});}
 Future<void> finish()async{if(saving||done)return;clock?.cancel();stop();setState((){saving=true;error=null;});try{if(!review)await widget.store.saveAcademy(widget.unit.id,score,answers.length);await widget.store.updateMistakes(widget.unit,indices,answers);if(mounted)setState(()=>done=true);}catch(_){if(mounted)setState(()=>error='تعذر الحفظ. حاول مجددًا.');}finally{if(mounted)setState(()=>saving=false);}}
 @override void dispose(){WidgetsBinding.instance.removeObserver(this);clock?.cancel();input.dispose();stop();super.dispose();}
 @override Widget build(BuildContext context){
  if(done)return Scaffold(appBar:AppBar(title:const Text('تقرير المهارات')),body:ListView(padding:const EdgeInsets.all(22),children:[over('RESULT / ${widget.unit.level}'),gap(),title('$score / ${answers.length}',size:42),small(review?'تم تحديث دفتر الأخطاء دون تغيير نتيجة الدرس أو الامتحان':expired?'انتهى الوقت · تم التسليم':'تم حفظ النتيجة'),gap(),
   for(final kind in SkillKind.values.where((k)=>tasks.any((t)=>t.kind==k)))...[Text('${tasks.firstWhere((t)=>t.kind==kind).label}: ${List.generate(answers.length,(i)=>i).where((i)=>tasks[i].kind==kind&&tasks[i].matches(answers[i])).length} / ${tasks.where((t)=>t.kind==kind).length}'),gap(8)],
   const Divider(color:surface),for(int i=0;i<answers.length;i++)ExpansionTile(initiallyExpanded:!tasks[i].matches(answers[i]),title:Text(tasks[i].question),subtitle:small(tasks[i].matches(answers[i])?'صحيح':'للمراجعة'),children:[if(tasks[i].source.isNotEmpty)de(tasks[i].source,size:16),small('ردك: ${answers[i].isEmpty?'غير مجاب':answers[i]}'),de(tasks[i].answer,size:17),Text(tasks[i].explanation),gap()]),
  ]),bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(18),child:FilledButton(onPressed:()=>Navigator.pop(context),child:Text(review?'العودة لدفتر الأخطاء':'العودة للأكاديمية')))));
  final locked=checked||saving||expired||error!=null;
  return Scaffold(appBar:AppBar(title:Text('${at+1} / ${answers.length}'),actions:[if(exam)Padding(padding:const EdgeInsetsDirectional.only(end:18),child:Center(child:over('${remaining~/60}:${(remaining%60).toString().padLeft(2,'0')}')))]),body:SingleChildScrollView(key:ValueKey(at),padding:const EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   LinearProgressIndicator(value:(at+1)/answers.length),gap(),over(task.label),gap(8),
   if(task.kind==SkillKind.reading&&task.source.trim().isNotEmpty)block(de(task.source,size:19)),
   if(task.kind==SkillKind.listening)block(Column(children:[IconButton(onPressed:locked?null:listen,tooltip:'استمع إلى النص',icon:const Icon(Icons.play_circle_outline,size:44,color:accent)),small('استماع بصوت الجهاز · لا يظهر النص قبل التصحيح')])),
   gap(),title(task.question,size:21),gap(),
   if(task.options.isEmpty)TextField(controller:input,enabled:!locked,textDirection:TextDirection.ltr,decoration:const InputDecoration(border:OutlineInputBorder(),hintText:'Auf Deutsch …'),onChanged:(v)=>setState(()=>answers[at]=v))
   else for(final o in task.options)Padding(padding:const EdgeInsets.only(bottom:8),child:OutlinedButton(style:OutlinedButton.styleFrom(backgroundColor:answers[at]==o?const Color(0xff35594c):surface,padding:const EdgeInsets.all(15)),onPressed:locked?null:()=>setState(()=>answers[at]=o),child:de(o,size:17))),
   if(checked&&!exam)...[gap(),block(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[title(task.matches(answers[at])?'صحيح':'راجع الصياغة',size:18),if(task.kind==SkillKind.listening)de(task.source,size:16),de(task.answer,size:18),Text(task.explanation)]))],
   if(exam&&!locked)...[gap(),Wrap(spacing:7,children:[for(int i=0;i<answers.length;i++)ChoiceChip(label:Text('${i+1}'),selected:at==i,onSelected:(_)=>move(i))]),small('${answers.where((s)=>s.trim().isNotEmpty).length} مجاب من ${answers.length}')],
   if(error!=null)Text(error!,style:const TextStyle(color:rust)),
  ])),bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(18),child:FilledButton(onPressed:saving?null:error!=null?finish:exam?(at==answers.length-1?finish:()=>move(at+1)):checked?(at==answers.length-1?finish:()=>move(at+1)):answers[at].trim().isEmpty?null:(){FocusScope.of(context).unfocus();setState(()=>checked=true);},child:Text(error!=null?'إعادة الحفظ':exam?(at==answers.length-1?'سلّم الاختبار':'التالي'):checked?(at==answers.length-1?'احفظ النتيجة':'التالي'):'تحقق من الإجابة')))));
 }
}
