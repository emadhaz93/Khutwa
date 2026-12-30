part of 'main.dart';

class AdvancedQuestion{
  const AdvancedQuestion(this.prompt,this.options,this.answer,this.why,this.aliases);
  final String prompt,answer,why;
  final List<String> options,aliases;
  bool accepts(String input)=>Exercise({'kind':options.isEmpty?'write':'choose','q':prompt,'answer':answer,'why':why,'aliases':aliases}).accepts(input);
}
class AdvancedLesson{
  const AdvancedLesson(this.id,this.level,this.title,this.goal,this.passage,this.translation,this.rule,this.words,this.questions,this.writingPrompt,this.model,this.rubric);
  final String id,level,title,goal,passage,translation,rule,writingPrompt,model;
  final List<List<String>> words;
  final List<AdvancedQuestion> questions;
  final List<String> rubric;
}
const advancedLessons=[
  AdvancedLesson("B1-appointment","B1","تغيير الموعد برسالة مهذبة","تحديد السبب واقتراح بديل","Liebe Frau Berger, leider kann ich am Dienstag nicht zum Gespräch kommen, weil ich arbeiten muss. Könnten wir den Termin auf Donnerstag verschieben? Ab 14 Uhr habe ich Zeit. Falls das nicht möglich ist, kann ich auch am Freitag kommen. Vielen Dank für Ihr Verständnis.","السيدة بيرغر العزيزة، للأسف لا أستطيع حضور اللقاء يوم الثلاثاء لأن عليّ العمل. هل يمكننا نقل الموعد إلى الخميس؟ لدي وقت بدءًا من الثانية ظهرًا. إذا لم يكن ذلك ممكنًا، أستطيع الحضور الجمعة أيضًا. شكرًا لتفهمكم.","ابدأ بتحية تناسب العلاقة، ثم اذكر المشكلة وسببها، واقترح موعدًا محددًا وبديلًا. بعد weil وfalls يأتي الفعل المصرف في النهاية. Könnten wir صيغة طلب مهذبة لا أمر.",[["einen Termin verschieben","نقل موعد"],["falls","في حال"],["Verständnis","التفهم"],["ab 14 Uhr","ابتداءً من الثانية ظهرًا"]],[
    AdvancedQuestion("ما سبب عدم حضور الموعد؟",["عليه العمل","الموظفة مسافرة","الموعد ألغي"],"عليه العمل","weil ich arbeiten muss يذكر السبب.",[]),
    AdvancedQuestion("أكمل: Ich kann nicht kommen, weil ich arbeiten ___.",[],"muss","الفعل المصرف muss يأتي في نهاية الجملة التابعة.",[]),
    AdvancedQuestion("أي عبارة تقترح بديلًا مهذبًا؟",["Könnten wir uns am Freitag treffen?","Wir treffen uns am Freitag, egal was Sie sagen.","Sie müssen am Freitag kommen."],"Könnten wir uns am Freitag treffen?","Konjunktiv II في könnten يخفف الطلب.",[]),
  ],"اكتب رسالة من 50–80 كلمة إلى مدرّسك. اعتذر عن غيابك يوم الاثنين بسبب موعد طبي، واقترح الأربعاء بعد الساعة 15:00 واطلب تأكيد الموعد.","Sehr geehrter Herr Weber,\nleider kann ich am Montag nicht am Unterricht teilnehmen, weil ich einen Arzttermin habe. Könnten wir das Gespräch auf Mittwoch verschieben? Ab 15 Uhr hätte ich Zeit. Falls Ihnen dieser Termin nicht passt, können Sie mir gern einen anderen Termin vorschlagen. Bitte geben Sie mir kurz Bescheid.\nVielen Dank für Ihr Verständnis.\nMit freundlichen Grüßen\nSamir",["تحية وخاتمة رسميتان","سبب الغياب واضح","موعد بديل وطلب تأكيد","ترتيب الأفعال في الجمل التابعة"]),
  AdvancedLesson("B1-experience","B1","سرد تجربة ومشكلة","ترتيب الأحداث ووصف الحل","Letzten Samstag wollte ich einen Freund besuchen. Am Bahnhof erfuhr ich, dass mein Zug ausgefallen war. Zuerst war ich enttäuscht. Dann fragte ich eine Mitarbeiterin nach einer anderen Verbindung. Sie empfahl mir einen Bus, der eine Stunde später abfuhr. Obwohl ich zu spät ankam, freute sich mein Freund über den Besuch. Beim nächsten Mal werde ich die Verbindung vorher prüfen.","أردت السبت الماضي زيارة صديق. علمت في المحطة أن قطاري أُلغي. شعرت أولًا بخيبة أمل، ثم سألت موظفة عن رحلة بديلة. أوصت بحافلة تنطلق بعد ساعة. رغم وصولي متأخرًا، فرح صديقي بالزيارة. في المرة القادمة سأتحقق من الرحلة مسبقًا.","رتّب السرد باستخدام zuerst وdann. الماضي الأسبق Plusquamperfekt مثل ausgefallen war يصف حدثًا سبق حدثًا ماضيًا آخر. obwohl تقدم عائقًا لم يمنع النتيجة.",[["ausfallen","يُلغى"],["enttäuscht","محبط"],["eine Verbindung","رحلة أو وصلة مواصلات"],["vorher","مسبقًا"]],[
    AdvancedQuestion("ماذا فعل الراوي بعد معرفة إلغاء القطار؟",["سأل عن رحلة بديلة","عاد للمنزل","اشترى سيارة"],"سأل عن رحلة بديلة","Dann fragte ich ... nach einer anderen Verbindung.",[]),
    AdvancedQuestion("أكمل: Obwohl ich zu spät ankam, ___ sich mein Freund. (freuen، الماضي)",[],"freute","بعد الجملة التابعة يأتي الفعل المصرف في الموقع الأول من الرئيسية.",[]),
    AdvancedQuestion("ما الذي حدث أولًا؟",["إلغاء القطار","وصول الراوي إلى صديقه","اقتراح الحافلة"],"إلغاء القطار","ausgefallen war يدل على حدث سابق لعلم الراوي به.",[]),
  ],"اكتب 70–100 كلمة عن رحلة تأخرت فيها. اذكر الترتيب الزمني والمشكلة والحل وشعورك وما ستفعله لاحقًا.","Am Freitag wollte ich meine Schwester besuchen. Leider hatte mein Bus Verspätung. Zuerst wartete ich an der Haltestelle, dann rief ich meine Schwester an. Sie schlug vor, dass ich die Bahn nehme. Obwohl die Fahrt länger dauerte als geplant, kam ich noch rechtzeitig zum Abendessen an. Ich war erleichtert und freute mich über den gemeinsamen Abend. Beim nächsten Mal werde ich früher losfahren und die Fahrpläne vorher prüfen.",["تسلسل زمني مفهوم","مشكلة وحل واقعيان","استخدام الماضي بشكل متسق","رابط obwohl أو weil وخطة مستقبلية"]),
  AdvancedLesson("B2-remote","B2","مناقشة العمل عن بعد","موازنة المزايا والعيوب واقتراح حل","Homeoffice ermöglicht vielen Beschäftigten, lange Arbeitswege zu vermeiden. Dadurch gewinnen sie Zeit, die sie für ihre Familie oder Erholung nutzen können. Allerdings berichten manche, dass die Grenzen zwischen Beruf und Privatleben verschwimmen. Ein pauschaler Anspruch auf tägliches Homeoffice wäre deshalb nicht für alle Betriebe sinnvoll. Ein flexibles Modell, bei dem Teams feste Präsenztage vereinbaren, könnte beide Interessen berücksichtigen. Entscheidend ist, dass Erwartungen an Erreichbarkeit klar geregelt werden.","يتيح العمل من المنزل لكثير من الموظفين تجنب التنقل الطويل، فيكسبون وقتًا للأسرة أو الراحة. لكن بعضهم يفيد بأن الحدود بين العمل والحياة الخاصة تتلاشى. لذلك قد لا يكون الحق العام في العمل المنزلي يوميًا مناسبًا لكل المؤسسات. نموذج مرن يحدد أيام حضور ثابتة قد يراعي المصلحتين. المهم تنظيم توقعات إمكانية التواصل بوضوح.","استخدم dadurch لذكر الأثر، allerdings للاستدراك، deshalb للنتيجة. الحجة المتوازنة تشرح مزية وعيبًا وتحدد شروط الحل؛ könnte صيغة احتمالية وليست ضمانًا.",[["die Erreichbarkeit","إمكانية التواصل"],["verschwimmen","تتلاشى الحدود"],["pauschal","على نحو عام بلا تفصيل"],["berücksichtigen","يراعي"]],[
    AdvancedQuestion("ما الحل المقترح؟",["نظام مرن مع أيام حضور متفق عليها","منع العمل من المنزل","إلزام الجميع بالعمل من المنزل يوميًا"],"نظام مرن مع أيام حضور متفق عليها","ein flexibles Modell ... feste Präsenztage vereinbaren.",[]),
    AdvancedQuestion("أكمل: Die Wege sind kürzer. ___ gewinnen die Beschäftigten Zeit. (بذلك)",[],"Dadurch","dadurch يربط النتيجة بالوسيلة أو السبب السابق.",[]),
    AdvancedQuestion("أي صياغة تعبر عن احتمال لا ضمان؟",["Das Modell könnte helfen.","Das Modell hilft ausnahmslos.","Das Modell wird alle Probleme lösen."],"Das Modell könnte helfen.","könnte يخفف قوة الادعاء.",[]),
  ],"اكتب موقفًا من 100–140 كلمة حول العمل من المنزل: ميزة وعيب، رأيك المشروط، واقتراح عملي.","Meiner Ansicht nach kann Homeoffice den Alltag vieler Beschäftigter erleichtern. Ein wesentlicher Vorteil besteht darin, dass lange Arbeitswege entfallen. Dadurch bleibt mehr Zeit für die Familie. Allerdings darf man nicht übersehen, dass die Zusammenarbeit schwieriger werden kann, wenn alle ausschließlich von zu Hause arbeiten. Außerdem benötigen Beschäftigte einen geeigneten Arbeitsplatz und verlässliche Regeln zur Erreichbarkeit. Ich halte daher ein hybrides Modell für sinnvoll. Teams sollten gemeinsam festlegen, an welchen Tagen sie sich persönlich treffen. Für Aufgaben, die konzentriertes Arbeiten erfordern, könnte Homeoffice bevorzugt werden. Voraussetzung dafür ist, dass die jeweiligen Tätigkeiten dieses Modell zulassen. So lassen sich Flexibilität und Zusammenarbeit miteinander verbinden, ohne eine einheitliche Lösung für alle Betriebe zu erzwingen.",["أطروحة واضحة دون تعميم","ميزة وعيب مع تعليل","استدراك ونتيجة مترابطان","حل محدد وشروط تطبيقه"]),
  AdvancedLesson("B2-complaint","B2","شكوى رسمية وحل نزاع","وصف الوقائع وتحديد المطلوب","Sehr geehrte Damen und Herren, am 3. Mai habe ich über Ihren Onlineshop einen Schreibtisch bestellt. Laut Bestätigung sollte er innerhalb einer Woche geliefert werden. Die Lieferung erfolgte jedoch erst nach drei Wochen. Außerdem fehlten zwei Schrauben. Da ich den Tisch ohne diese Teile nicht aufbauen kann, bitte ich Sie, mir die fehlenden Schrauben zeitnah zuzuschicken. Bitte teilen Sie mir mit, wann ich mit der Nachlieferung rechnen kann.","السيدات والسادة، طلبت مكتبًا عبر متجركم الإلكتروني في 3 مايو. بحسب التأكيد كان ينبغي تسليمه خلال أسبوع، إلا أن التسليم لم يتم إلا بعد ثلاثة أسابيع. كما نقص برغيان. ولأنني لا أستطيع تركيب المكتب دونهما، أطلب إرسال البراغي الناقصة قريبًا. أرجو إبلاغي بموعد توقع وصول الشحنة التكميلية.","الشكوى المهنية تفصل بين الوقائع والتقييم والطلب. laut يحدد المصدر، jedoch يعارض التوقع بالواقع، وbitte ich Sie, ... zu صيغة طلب رسمية. تجنب الاتهامات التي لا يدعمها الدليل.",[["die Bestätigung","التأكيد"],["innerhalb","خلال"],["die Nachlieferung","إرسال الجزء الناقص لاحقًا"],["zeitnah","في وقت قريب"]],[
    AdvancedQuestion("ماذا يطلب الكاتب تحديدًا؟",["إرسال البراغي الناقصة وتحديد موعد","استبدال المتجر","إلغاء كل الطلبات"],"إرسال البراغي الناقصة وتحديد موعد","zuzuschicken وwann ich ... rechnen kann.",[]),
    AdvancedQuestion("أكمل: Ich bitte Sie, mir die Teile ___. (zuschicken مع zu)",[],"zuzuschicken","في الفعل المنفصل يقع zu بين البادئة وجذع الفعل.",[]),
    AdvancedQuestion("أي جملة توثق التوقع دون اتهام؟",["Laut Bestätigung sollte die Lieferung eine Woche dauern.","Sie lügen immer.","Ihre Firma ist grundsätzlich unfähig."],"Laut Bestätigung sollte die Lieferung eine Woche dauern.","Laut Bestätigung ينسب المعلومة إلى وثيقة محددة.",[]),
  ],"اكتب شكوى رسمية 100–130 كلمة: اشتريت مصباحًا وصل متأخرًا ولم يعمل. اطلب استبداله وإبلاغك بالإجراءات.","Sehr geehrte Damen und Herren,\nam 10. Juni habe ich in Ihrem Onlineshop eine Schreibtischlampe bestellt. Laut Bestellbestätigung sollte die Lieferung innerhalb von fünf Werktagen erfolgen. Das Paket kam jedoch erst nach zwei Wochen an. Beim Auspacken stellte ich außerdem fest, dass sich die Lampe nicht einschalten ließ. Ich habe bereits überprüft, ob der Stecker richtig angeschlossen ist. Da ich die Lampe für meinen Arbeitsplatz benötige, bitte ich Sie um einen zeitnahen Austausch. Teilen Sie mir bitte mit, wie ich das defekte Gerät zurücksenden kann und wann ich mit einer Ersatzlieferung rechnen darf. Die Bestellbestätigung kann ich Ihnen bei Bedarf zusenden.\nVielen Dank im Voraus.\nMit freundlichen Grüßen\nNour Ali",["بيانات الطلب ووقائع المشكلة","طلب واضح ومهذب","استدراك وسبب دون اتهام","خاتمة رسمية"]),
  AdvancedLesson("C1-research","C1","قراءة نقدية لنتائج دراسة","التمييز بين الارتباط والسببية","Eine Befragung von 240 Studierenden ergab, dass Personen mit regelmäßigen Lernpausen ihre Konzentration im Durchschnitt höher einschätzten. Die Untersuchung erfasste jedoch ausschließlich Selbstauskünfte. Ob die Pausen tatsächlich zu einer besseren Konzentrationsleistung führten, wurde nicht experimentell überprüft. Denkbar ist zudem, dass gut organisierte Studierende sowohl häufiger Pausen einlegen als auch konzentrierter arbeiten. Die Ergebnisse liefern somit einen Anhaltspunkt, erlauben aber keinen eindeutigen Rückschluss auf einen kausalen Zusammenhang.","أظهر استبيان شمل 240 طالبًا أن من يأخذون فترات استراحة منتظمة قيّموا تركيزهم في المتوسط بدرجة أعلى. لكن الدراسة اقتصرت على الإفادات الذاتية. لم يُتحقق تجريبيًا مما إذا كانت الاستراحات تؤدي بالفعل إلى أداء تركيز أفضل. ومن المحتمل أيضًا أن الطلاب المنظمين يأخذون استراحات أكثر ويعملون بتركيز أكبر. تقدم النتائج مؤشرًا لكنها لا تسمح باستنتاج سببي قاطع.","التمييز بين ما قيس بالفعل وما يُستنتج منه مهم في اللغة الأكاديمية. استخدم darauf hindeuten وeinen Anhaltspunkt liefern للمؤشرات، وlässt sich nicht ableiten للحدود. لا تحول الاحتمال إلى يقين.",[["die Selbstauskunft","الإفادة الذاتية"],["der Anhaltspunkt","مؤشر أولي"],["der Rückschluss","الاستنتاج"],["kausal","سببي"]],[
    AdvancedQuestion("ما الذي قاسه الاستبيان؟",["تقييم المشاركين لتركيزهم","أداء التركيز في تجربة عشوائية","تأثيرًا سببيًا مثبتًا"],"تقييم المشاركين لتركيزهم","ausschließlich Selbstauskünfte؛ هذا ليس اختبار أداء.",[]),
    AdvancedQuestion("أكمل: Daraus lässt sich kein eindeutiger Rückschluss auf einen kausalen Zusammenhang ___.",[],"ziehen","einen Rückschluss ziehen تركيب اصطلاحي.",[]),
    AdvancedQuestion("أي صياغة تلخص حدود الدراسة؟",["Die Ergebnisse deuten auf einen Zusammenhang hin, belegen ihn aber nicht als kausal.","Die Pausen erhöhen zweifelsfrei die Konzentration.","Die Untersuchung zeigt, dass Pausen keinen Nutzen haben."],"Die Ergebnisse deuten auf einen Zusammenhang hin, belegen ihn aber nicht als kausal.","المعطيات تشير إلى علاقة دون إثبات السببية.",[]),
  ],"اكتب ملخصًا نقديًا من 120–160 كلمة للنص: النتيجة، طريقة القياس، تفسير بديل، وحدود الاستنتاج واقتراح بحث لاحق.","Die Befragung liefert Hinweise darauf, dass regelmäßige Lernpausen mit einer höheren subjektiv wahrgenommenen Konzentration einhergehen. Allerdings ist die Aussagekraft der Ergebnisse begrenzt, da ausschließlich Selbstauskünfte erhoben wurden. Eine objektive Messung der Konzentrationsleistung fand nicht statt. Zudem lässt sich nicht ausschließen, dass andere Faktoren den beobachteten Zusammenhang erklären. So könnte etwa eine gute Selbstorganisation sowohl die Häufigkeit der Pausen als auch die Konzentration beeinflussen. Folglich wäre es verfrüht, aus der Befragung eine allgemeine Empfehlung mit einem nachgewiesenen kausalen Nutzen abzuleiten. Um die Hypothese genauer zu untersuchen, wäre eine Studie sinnvoll, in der unterschiedliche Pausenmodelle unter vergleichbaren Bedingungen getestet werden. Dabei sollten neben subjektiven Einschätzungen auch objektive Leistungsmaße berücksichtigt werden. Erst auf dieser Grundlage ließe sich beurteilen, inwieweit regelmäßige Pausen tatsächlich zur Verbesserung der Konzentrationsleistung beitragen.",["التمييز بين الإفادة والقياس الموضوعي","تفسير بديل دون اختلاق نتيجة","لغة تحفظية وربط منطقي","اقتراح اختبار لاحق مناسب"]),
  AdvancedLesson("C1-policy","C1","تلخيص مواقف متعارضة","نقل الكلام وتنظيم الحجة","Die Stadt erwägt, die Innenstadt an Wochenenden für den Autoverkehr zu sperren. Der Einzelhandelsverband warnt, die Maßnahme könne Kunden aus dem Umland abschrecken. Eine Umweltinitiative hält dagegen, eine verkehrsärmere Innenstadt erhöhe die Aufenthaltsqualität. Die Verwaltung betont, zunächst solle ein zeitlich begrenzter Versuch durchgeführt werden. Auf Grundlage der erhobenen Daten könne anschließend über eine dauerhafte Regelung entschieden werden.","تدرس المدينة إغلاق المركز أمام السيارات في عطلة نهاية الأسبوع. تحذر رابطة تجارة التجزئة من أن الإجراء قد ينفر الزبائن من المناطق المحيطة. في المقابل ترى مبادرة بيئية أن تقليل المرور يحسن جودة قضاء الوقت في المركز. وتؤكد الإدارة أنه ينبغي إجراء تجربة محدودة المدة أولًا، ثم اتخاذ قرار بشأن تنظيم دائم استنادًا إلى البيانات.","Konjunktiv I في könne وerhöhe وsolle يميز الكلام المنقول عن رأيك. استخدم warnt وhält dagegen وbetont لنقل وظيفة كل حجة، ثم قارن دون خلط الأصوات.",[["erwägen","يدرس احتمال"],["das Umland","المناطق المحيطة"],["die Aufenthaltsqualität","جودة قضاء الوقت في المكان"],["zeitlich begrenzt","محدود المدة"]],[
    AdvancedQuestion("ما موقف الإدارة؟",["تجربة مؤقتة قبل القرار الدائم","إغلاق دائم فوري","رفض جمع البيانات"],"تجربة مؤقتة قبل القرار الدائم","zunächst ... zeitlich begrenzter Versuch.",[]),
    AdvancedQuestion("أكمل نقل الكلام: Die Initiative erklärt, die Maßnahme ___ die Aufenthaltsqualität. (erhöhen، Konjunktiv I)",[],"erhöhe","صيغة الغائب المفرد في Konjunktiv I.",[]),
    AdvancedQuestion("ما وظيفة hält dagegen؟",["عرض موقف معارض للموقف السابق","تأكيد اتفاق كامل","ذكر تاريخ تنفيذ"],"عرض موقف معارض للموقف السابق","dagegen يبرز المقابلة بين الحجتين.",[]),
  ],"لخّص المواقف الثلاثة في 120–160 كلمة، ثم اقترح مؤشرين لتقييم التجربة دون ادعاء نتائج غير موجودة.","Die geplante Einschränkung des Autoverkehrs in der Innenstadt wird von den beteiligten Gruppen unterschiedlich beurteilt. Der Einzelhandelsverband befürchtet, die Maßnahme könne insbesondere Kundschaft aus dem Umland fernhalten. Demgegenüber vertritt die Umweltinitiative die Auffassung, eine verkehrsärmere Innenstadt verbessere die Aufenthaltsqualität. Die Verwaltung schlägt vor, zunächst einen befristeten Versuch durchzuführen und erst anschließend über eine dauerhafte Regelung zu entscheiden. Dieser Ansatz erscheint sinnvoll, sofern die Bewertung anhand nachvollziehbarer Kriterien erfolgt. Einerseits sollten Veränderungen der Besucherzahlen und der Umsätze im Einzelhandel erfasst werden. Andererseits wäre zu untersuchen, wie sich die Aufenthaltsqualität aus Sicht der Besucherinnen und Besucher entwickelt. Dabei müssten saisonale Schwankungen und andere Einflussfaktoren berücksichtigt werden. Eine endgültige Einschätzung sollte daher erst nach Auswertung geeigneter Daten erfolgen, statt die erwarteten Vor- oder Nachteile bereits als erwiesen anzusehen.",["نسبة كل موقف إلى صاحبه","نقل الكلام بصيغ مناسبة","مؤشران مرتبطان بالخلاف","تمييز الرأي عن النتائج المثبتة"]),
  AdvancedLesson("C2-nuance","C2","تفكيك معنى ضمني وحكم مقيد","قراءة نقدية وإعادة صياغة دقيقة","Der Erfolg des Pilotprojekts wird häufig als Beleg für die Übertragbarkeit des Verfahrens angeführt. Diese Einschätzung ist insofern nachvollziehbar, als die Bearbeitungsdauer tatsächlich gesunken ist. Sie greift jedoch zu kurz, wenn außer Acht bleibt, dass die beteiligten Einrichtungen überdurchschnittlich gut ausgestattet waren. Daraus folgt nicht, dass das Verfahren anderswo scheitern müsste. Wohl aber verbietet sich die Annahme, die erzielten Resultate ließen sich ohne Weiteres auf sämtliche Einrichtungen übertragen.","يُستشهد كثيرًا بنجاح المشروع التجريبي دليلًا على قابلية نقل الإجراء. هذا التقييم مفهوم من حيث إن مدة المعالجة انخفضت بالفعل. لكنه قاصر إذا أغفل أن المؤسسات المشاركة كانت مجهزة أفضل من المتوسط. لا يترتب على ذلك أن الإجراء لا بد أن يفشل في أماكن أخرى، لكن لا يصح افتراض إمكان تعميم النتائج دون تحفظ على جميع المؤسسات.","insofern ... als يقيد جانبًا من الحكم. greift zu kurz ينتقد قصور التفسير، لا يرفضه كليًا. nicht ... müsste ينفي لزوم الفشل ولا يثبت النجاح. wohl aber ينقل إلى الاستنتاج الذي يدعمه النص.",[["die Übertragbarkeit","قابلية النقل أو التعميم"],["zu kurz greifen","يكون قاصرًا"],["außer Acht lassen","يغفل"],["ohne Weiteres","دون تحفظ أو إجراء إضافي"]],[
    AdvancedQuestion("ما الحكم الذي يدافع عنه النص؟",["النتائج إيجابية لكن التعميم يحتاج تحققًا","الإجراء سيفشل حتمًا خارج التجربة","الإجراء ناجح في جميع المؤسسات"],"النتائج إيجابية لكن التعميم يحتاج تحققًا","يقر بانخفاض المدة ويقيد قابلية تعميمها.",[]),
    AdvancedQuestion("أكمل: Die Bewertung ist insofern verständlich, ___ die Kosten gesunken sind.",[],"als","insofern ... als يحدد الجهة التي يصح فيها الحكم.",[]),
    AdvancedQuestion("ما معنى Daraus folgt nicht, dass ... scheitern müsste؟",["الفشل ليس نتيجة لازمة","النجاح مضمون","الفشل مستحيل"],"الفشل ليس نتيجة لازمة","نفي الضرورة لا يساوي نفي الإمكان.",[]),
  ],"أعد صياغة النص في 130–170 كلمة لجمهور مهني، مع الحفاظ على الفرق بين قصور التعميم واحتمال النجاح واقتراح تحقق إضافي.","Die positiven Ergebnisse des Pilotprojekts sprechen zunächst dafür, das erprobte Verfahren genauer in Betracht zu ziehen. Insbesondere die verkürzte Bearbeitungsdauer stellt einen relevanten Vorteil dar. Allerdings wäre es methodisch problematisch, daraus unmittelbar auf die Eignung des Verfahrens für sämtliche Einrichtungen zu schließen. Die am Projekt beteiligten Organisationen verfügten über Ressourcen, die andernorts möglicherweise nicht in gleichem Umfang vorhanden sind. Dieser Umstand schränkt die Übertragbarkeit der Befunde ein, ohne sie grundsätzlich infrage zu stellen. Ebenso wenig lässt sich aus den besonderen Ausgangsbedingungen ableiten, dass eine Einführung in weniger gut ausgestatteten Einrichtungen zwangsläufig scheitern würde. Vielmehr sollte geklärt werden, welche Voraussetzungen für eine vergleichbare Wirkung erforderlich sind. Dazu wären weitere Erprobungen unter unterschiedlichen organisatorischen Bedingungen sowie eine systematische Erfassung des Ressourcenbedarfs zweckmäßig. Eine Empfehlung zur breiten Einführung wäre erst dann ausreichend begründet, wenn sowohl die erzielten Vorteile als auch die für ihre Realisierung notwendigen Bedingungen nachvollziehbar dokumentiert sind.",["حفظ الحكم المقيد دون قلب المعنى","تمييز عدم اللزوم عن الاستحالة","صياغة مهنية دقيقة","شروط تحقق قابلة للتطبيق"]),
  AdvancedLesson("C2-register","C2","الأسلوب الإداري والتلميح الدبلوماسي","تمييز العلم والموافقة والالتزام","Der Ausschuss hat die Anregungen zur Kenntnis genommen und erkennt an, dass zusätzlicher Handlungsbedarf bestehen könnte. Eine abschließende Bewertung ist damit allerdings nicht verbunden. Insbesondere bleibt zu prüfen, ob die vorgeschlagenen Maßnahmen mit den verfügbaren Mitteln vereinbar sind. Von einer verbindlichen Zusage kann daher zum jetzigen Zeitpunkt keine Rede sein. Gleichwohl soll der Austausch mit den Beteiligten fortgesetzt werden.","أُحيطت اللجنة علمًا بالمقترحات وتقر بأنه قد توجد حاجة إلى إجراءات إضافية. لكن هذا لا يتضمن تقييمًا نهائيًا. ويبقى على وجه الخصوص التحقق من ملاءمة الإجراءات المقترحة للموارد المتاحة. لذلك لا يمكن الحديث عن تعهد ملزم في الوقت الحالي. ومع ذلك يُفترض استمرار الحوار مع المعنيين.","zur Kenntnis nehmen لا تعني الموافقة. anerkennen قد تعترف بإمكان حاجة دون التزام بإجراء. keine Rede sein تنفي وجود تعهد، وgleichwohl يبقي باب الحوار مفتوحًا. عند تبسيط الرسالة حافظ على هذه الحدود.",[["zur Kenntnis nehmen","يحيط علمًا"],["der Handlungsbedarf","الحاجة إلى إجراء"],["die verbindliche Zusage","تعهد ملزم"],["gleichwohl","ومع ذلك"]],[
    AdvancedQuestion("ما الالتزام الواضح في النص؟",["استمرار الحوار دون تعهد بتنفيذ المقترحات","تمويل جميع الإجراءات","رفض المقترحات نهائيًا"],"استمرار الحوار دون تعهد بتنفيذ المقترحات","لا تعهد ملزم، لكن soll der Austausch ... fortgesetzt werden.",[]),
    AdvancedQuestion("أكمل التعبير: Von einer verbindlichen Zusage kann keine ___ sein.",[],"Rede","von etwas kann keine Rede sein = لا مجال للحديث عن وجوده.",[]),
    AdvancedQuestion("أي تبسيط يحافظ على المعنى؟",["Wir haben die Vorschläge gelesen, prüfen sie weiter und haben noch nichts zugesagt.","Wir haben alle Vorschläge angenommen.","Wir werden die Gespräche sofort beenden."],"Wir haben die Vorschläge gelesen, prüfen sie weiter und haben noch nichts zugesagt.","يميّز الاطلاع والفحص عن الالتزام.",[]),
  ],"اكتب ردًا إداريًا من 120–160 كلمة على طلب تمويل. أقر بأهمية المقترح، وضح أن القرار لم يتخذ، وحدد المعلومات اللازمة والخطوة التالية دون وعد بالتمويل.","Sehr geehrte Damen und Herren,\nwir danken Ihnen für die ausführliche Darstellung Ihres Vorhabens und haben die eingereichten Unterlagen zur Kenntnis genommen. Die angesprochenen Herausforderungen sind aus unserer Sicht von Bedeutung. Gleichwohl ist mit dieser Einschätzung noch keine Entscheidung über die beantragte Förderung verbunden. Für eine abschließende Bewertung benötigen wir insbesondere eine nachvollziehbare Aufstellung der voraussichtlichen Kosten sowie Angaben zum geplanten Zeitrahmen und zu den erwarteten Ergebnissen. Ferner bleibt zu prüfen, inwieweit das Vorhaben mit den derzeit verfügbaren Mitteln und den bestehenden Förderrichtlinien vereinbar ist. Wir bitten Sie daher, die genannten Informationen zu ergänzen. Nach Eingang der Unterlagen kann die weitere Prüfung erfolgen. Eine verbindliche Zusage lässt sich zum gegenwärtigen Zeitpunkt nicht treffen. Wir sind jedoch gern bereit, offene Fragen in einem weiteren Gespräch zu klären.\nMit freundlichen Grüßen",["نبرة رسمية متزنة","التمييز بين الاهتمام والموافقة","تحديد معلومات ناقصة وخطوة لاحقة","عدم تقديم التزام غير مصرح به"]),
];
List<AdvancedLesson> advancedFor(String level)=>advancedLessons.where((s)=>s.level==level).toList();
String advancedQuestionId(AdvancedLesson s,int index)=>'${s.id}:$index';
int advancedCorrect(Learning l,AdvancedLesson s)=>s.questions.indexed.where((e)=>academyLastAnswer(l,'advanced',advancedQuestionId(s,e.$1))==true).length;
String advancedDraftKey(AdvancedLesson s)=>'studio.academy.advanced.draft.v1.${s.id}';
String advancedDraft(Learning l,AdvancedLesson s)=>l.prefs.getString(advancedDraftKey(s))??'';
Future<void> saveAdvancedDraft(Learning l,AdvancedLesson s,String text)async{
  if(!await l.prefs.setString(advancedDraftKey(s),text.trim()))throw StateError('Save failed');
}
class AcademyAdvancedHub extends StatefulWidget{
  const AcademyAdvancedHub({super.key,required this.l,required this.level});
  final Learning l;
  final String level;
  @override State<AcademyAdvancedHub> createState()=>_AcademyAdvancedHubState();
}
class _AcademyAdvancedHubState extends State<AcademyAdvancedHub>{
  late String level=advancedFor(widget.level).isEmpty?'B1':widget.level;
  Future<void> open(AdvancedLesson s)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyAdvancedPage(l:widget.l,lesson:s)));
    if(mounted)setState((){});
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('مختبر اللغة المتقدمة')),
    body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
      LinaCoach(title:'من الفهم إلى التعبير',message:'اقرأ نصًا أصليًا، تعلّم كيف تُبنى الحجة، حل تدريبات دقيقة، ثم اكتب نصك وقارنه بنموذج ومعايير مراجعة.',mood:'welcome'),
      const SizedBox(height:12),
      Wrap(spacing:8,children:[for(final v in const ['B1','B2','C1','C2'])ChoiceChip(label:Text(v),selected:level==v,onSelected:(_)=>setState(()=>level=v))]),
      const SizedBox(height:8),
      for(final s in advancedFor(level))Padding(padding:const EdgeInsets.only(bottom:10),child:GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        heading(s.title),Text(s.goal),const SizedBox(height:6),
        caption('فهم وتحليل · كتابة حرة · ${advancedCorrect(widget.l,s)}/${s.questions.length} إجابات صحيحة'),
        if(advancedDraft(widget.l,s).isNotEmpty)caption('لديك مسودة كتابة محفوظة'),
        const SizedBox(height:8),PrismAction(label:'افتح الدرس',onTap:()=>open(s),icon:Icons.arrow_forward_rounded),
      ]))),
      caption('وحدات إثرائية أصلية، لا تمثل كامل متطلبات المستوى أو امتحانًا معتمدًا.'),
    ])));
}
class AcademyAdvancedPage extends StatefulWidget{
  const AcademyAdvancedPage({super.key,required this.l,required this.lesson});
  final Learning l;
  final AdvancedLesson lesson;
  @override State<AcademyAdvancedPage> createState()=>_AcademyAdvancedPageState();
}
class _AcademyAdvancedPageState extends State<AcademyAdvancedPage>{
  AdvancedLesson get s=>widget.lesson;
  late final draft=TextEditingController(text:advancedDraft(widget.l,s));
  final input=TextEditingController();
  final rubricChecks=<int>{};
  int stage=0,at=0;
  bool translate=false,showModel=false,busy=false;
  bool? right;
  String selected='',status='';
  AdvancedQuestion get current=>s.questions[at];
  String get answer=>current.options.isEmpty?input.text:selected;
  @override void dispose(){draft.dispose();input.dispose();super.dispose();}
  Future<void> check()async{
    if(busy||right!=null||answer.trim().isEmpty)return;
    FocusScope.of(context).unfocus();
    final ok=current.accepts(answer);
    setState((){busy=true;status='';});
    try{await saveAcademyAnswer(widget.l,'advanced',advancedQuestionId(s,at),ok);if(mounted)setState(()=>right=ok);}
    catch(_){if(mounted)setState(()=>status='تعذّر حفظ الإجابة.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  void next(){
    if(right==null||busy)return;
    setState((){if(at+1==s.questions.length){stage=2;status='';return;}at++;right=null;selected='';input.clear();status='';});
  }
  Future<void> save()async{
    if(busy||draft.text.trim().isEmpty)return;
    FocusScope.of(context).unfocus();
    setState((){busy=true;status='';});
    try{await saveAdvancedDraft(widget.l,s,draft.text);if(mounted)setState(()=>status='حُفظت مسودتك على الجهاز.');}
    catch(_){if(mounted)setState(()=>status='تعذّر حفظ المسودة.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Widget passage()=>GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    heading('النص الألماني'),const SizedBox(height:8),german(s.passage,size:18),
    TextButton.icon(onPressed:()=>speak(context,s.passage),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع بصوت الجهاز')),
    TextButton(onPressed:()=>setState(()=>translate=!translate),child:Text(translate?'إخفاء الترجمة':'عرض الترجمة')),
    if(translate)Text(s.translation),
  ]));
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),child:Builder(builder:(context)=>Scaffold(
    appBar:AppBar(title:Text(s.title,maxLines:2),actions:[Padding(padding:const EdgeInsets.all(10),child:badge(s.level))]),
    body:GlassBackdrop(child:ListView(key:ValueKey('$stage-$at'),padding:const EdgeInsets.all(16),children:[
      Row(children:[Expanded(child:progress(stage/3)),const SizedBox(width:8),PrismRatio(done:stage+1,total:3)]),
      const SizedBox(height:12),
      if(stage==0)...[
        LinaCoach(title:'اقرأ وتعلّم',message:s.goal,mood:'welcome'),const SizedBox(height:8),passage(),const SizedBox(height:8),
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          heading('كيف تُبنى الفكرة؟'),Text(s.rule),const SizedBox(height:8),heading('مفردات في السياق'),
          for(final pair in s.words)Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[german(pair[0],size:16),Text(pair[1])])),IconButton(onPressed:()=>speak(context,pair[0]),icon:const Icon(Icons.volume_up_outlined))]),
        ])),
      ]else if(stage==1)...[
        LinaCoach(title:'تحليل وتطبيق',message:'السؤال ${at+1} من ${s.questions.length}. يمكنك الرجوع للنص.',mood:'welcome'),
        ExpansionTile(title:const Text('راجع النص'),children:[passage()]),
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          heading(current.prompt),const SizedBox(height:8),
          if(current.options.isEmpty)TextField(controller:input,enabled:!busy&&right==null,textDirection:TextDirection.ltr,onChanged:(_)=>setState((){}),decoration:const InputDecoration(labelText:'Deutsch',border:OutlineInputBorder()))
          else for(final option in current.options)Padding(padding:const EdgeInsets.only(bottom:6),child:OutlinedButton(onPressed:busy||right!=null?null:()=>setState(()=>selected=option),style:OutlinedButton.styleFrom(backgroundColor:selected==option?const Color(0xff7250b3):null,foregroundColor:selected==option?Colors.white:null,disabledForegroundColor:selected==option?Colors.white:null),child:Text(option))),
          if(right!=null)...[const Divider(),heading(right!?'أحسنت!':'راجع التفسير'),Text(current.answer),Text(current.why)],
        ])),
      ]else...[
        LinaCoach(title:'اكتب نصك الخاص',message:'لا يوجد جواب وحيد للكتابة الحرة. اكتب ثم قارن بمعايير المراجعة والنموذج.',mood:'welcome'),
        const SizedBox(height:8),
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Text('تدريبات الفهم: ${advancedCorrect(widget.l,s)} / ${s.questions.length} إجابات صحيحة في آخر المحاولات.'),
          const SizedBox(height:8),heading('مهمتك'),Text(s.writingPrompt),
          const SizedBox(height:10),
          TextField(controller:draft,minLines:6,maxLines:12,enabled:!busy,textDirection:TextDirection.ltr,onChanged:(_)=>setState(()=>status=''),decoration:const InputDecoration(labelText:'مسودتك بالألمانية',border:OutlineInputBorder())),
          caption('${draft.text.trim().isEmpty?0:draft.text.trim().split(RegExp(r"\s+")).length} كلمة تقريبًا'),
          const SizedBox(height:8),
          PrismAction(label:'احفظ المسودة',onTap:busy||draft.text.trim().isEmpty?null:save,icon:Icons.save_outlined),
        ])),
        const SizedBox(height:8),
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          heading('راجع نصك بنفسك'),
          for(final e in s.rubric.indexed)CheckboxListTile(contentPadding:EdgeInsets.zero,value:rubricChecks.contains(e.$1),title:Text(e.$2),onChanged:(v)=>setState((){if(v==true){rubricChecks.add(e.$1);}else{rubricChecks.remove(e.$1);}})),
          caption('هذه قائمة مراجعة ذاتية، ليست درجة آلية.'),
          TextButton(onPressed:()=>setState(()=>showModel=!showModel),child:Text(showModel?'إخفاء النموذج':'قارن بالنموذج')),
          if(showModel)...[german(s.model,size:17),TextButton.icon(onPressed:()=>speak(context,s.model),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع إلى النموذج'))],
        ])),
        const SizedBox(height:8),
        TextButton(onPressed:busy?null:()=>setState((){stage=0;at=0;right=null;selected='';input.clear();status='';}),child:const Text('أعد قراءة الدرس وتدريباته')),
      ],
      if(status.isNotEmpty)Text(status),
    ])),
    bottomNavigationBar:stage==2?null:SafeArea(child:Padding(padding:const EdgeInsets.all(12),child:PrismAction(
      label:stage==0?'ابدأ التحليل':right==null?'تحقق من الإجابة':at+1==s.questions.length?'انتقل إلى الكتابة':'السؤال التالي',
      onTap:stage==0?()=>setState(()=>stage=1):busy?null:right!=null?next:answer.trim().isNotEmpty?check:null,icon:Icons.arrow_forward_rounded))),
  )));
}
