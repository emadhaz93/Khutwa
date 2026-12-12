class DialogueStep {
 const DialogueStep(this.speaker,this.line,this.task,this.options,this.answer,this.feedback,this.consequence,{this.accepted=const [],this.repairLine});
 final String speaker,line,task,answer,feedback,consequence;
 final List<String> options,accepted;
 final String? repairLine;
 bool get writing=>options.isEmpty;
 static String normalize(String value)=>value.trim().toLowerCase().replaceAll(RegExp(r'[.!?]+$'),'').replaceAll(RegExp(r'\s+'),' ');
 bool matches(String value)=>[answer,...accepted].any((v)=>normalize(v)==normalize(value));
}
class CaseFile {
 const CaseFile(this.id,this.level,this.title,this.context,this.goal,this.minutes,this.notes,this.steps);
 final String id,level,title,context,goal;
 final int minutes;
 final List<(String,String)> notes;
 final List<DialogueStep> steps;
}
const cases=[
 CaseFile('housing','A2','موعد لمعاينة شقة','وجدت إعلانًا لشقة في برلين. تحتاج إلى ترتيب معاينة والاستفسار عن التكلفة والشروط قبل الالتزام.','تفاوض على موعد واسأل عن الإيجار والتكاليف والوثائق.',8,[
 ('Kaltmiete / Warmmiete','الإيجار الأساسي / الإيجار مع بعض التكاليف الإضافية؛ الكهرباء ليست بالضرورة مشمولة.'),
 ('Könnte ich …?','صيغة مهذبة لطلب شيء.'),
 ('Welche Unterlagen benötigen Sie?','ما المستندات التي تحتاجون إليها؟'),
 ],[
 DialogueStep('Vermieterin','Guten Tag, die Wohnung ist noch frei. Haben Sie Interesse?','أكّد اهتمامك واطلب معاينة.', ['Ja, ich würde die Wohnung gern besichtigen.','Nein, ich habe schon unterschrieben.','Ich brauche keine Wohnung.'],'Ja, ich würde die Wohnung gern besichtigen.','würde … gern + المصدر طلب مهذب. besichtigen تعني المعاينة، لا الاستئجار.','المالكة تعرض عليك موعدًا.'),
 DialogueStep('Vermieterin','Am Dienstag um 14 Uhr wäre ein Termin möglich.','أنت تعمل حتى الثالثة. اقترح موعدًا بعد الرابعة.',['Dienstag um 14 Uhr passt mir gut.','Könnten wir uns nach 16 Uhr treffen?','Ich war gestern dort.'],'Könnten wir uns nach 16 Uhr treffen?','nach 16 Uhr = بعد الرابعة. Könnten wir صيغة اقتراح مهذب.','تم اقتراح موعد بديل.',repairLine:'Möchten Sie die Wohnung nun doch besichtigen? Am Dienstag um 14 Uhr wäre ein Termin möglich.'),
 DialogueStep('Vermieterin','Die Warmmiete beträgt 850 Euro. Strom ist nicht enthalten.','ما الذي فهمته من تكلفة الشقة؟',['850 Euro inklusive Strom.','850 Euro, Strom kommt noch dazu.','850 Euro nur für Strom.'],'850 Euro, Strom kommt noch dazu.','nicht enthalten يعني غير مشمول. noch dazu يعني تكلفة إضافية.','أصبحت التكلفة أوضح قبل الالتزام.',repairLine:'Wir können auch einen späteren Termin vereinbaren. Noch zur Miete: Die Warmmiete beträgt 850 Euro. Strom ist nicht enthalten.'),
 DialogueStep('Vermieterin','Haben Sie noch Fragen?','اكتب بالألمانية: ما المستندات التي تحتاجون إليها؟',[],'Welche Unterlagen benötigen Sie?','Welche + اسم جمع، ثم الفعل، ثم Sie. benötigen وbrauchen كلاهما مناسب.','يمكنك تجهيز المستندات قبل الموعد.',accepted:['Welche Unterlagen brauchen Sie?','Was für Unterlagen benötigen Sie?','Was für Unterlagen brauchen Sie?']),
 DialogueStep('Vermieterin','Gut, dann sehen wir uns am Dienstag um 16:30 Uhr.','أكد الموعد دون الموافقة على عقد الإيجار.',['Vielen Dank, bis Dienstag um 16:30 Uhr.','Ich akzeptiere den Mietvertrag sofort.','Bis Montag um 14 Uhr.'],'Vielen Dank, bis Dienstag um 16:30 Uhr.','bis + وقت أو يوم يحدد موعد اللقاء القادم. تأكيد الموعد ليس قبولًا للعقد.','أكملت محادثة المعاينة.'),
 ]),
 CaseFile('interview','B1','مقابلة عمل بالألمانية','تتقدم لوظيفة في خدمة العملاء. يسألك المسؤول عن خبرتك وكيف تتصرف تحت الضغط ومتى يمكنك البدء.','قدّم خبرتك، واستشهد بمثال، واستوضح مهام الوظيفة.',10,[
 ('Seit zwei Jahren arbeite ich …','seit + مدة مستمرة حتى الآن، غالبًا مع المضارع.'),
 ('Als …, habe ich …','als للموقف الماضي الواحد.'),
 ('Ich würde zuerst …','وصف إجراء افتراضي بصيغة مهذبة.'),
 ],[
 DialogueStep('Personalreferentin','Erzählen Sie uns bitte etwas über Ihre berufliche Erfahrung.','اختر جوابًا يوضح الخبرة المستمرة لمدة سنتين.', ['Seit zwei Jahren arbeite ich im Kundenservice.','Vor zwei Jahren werde ich im Kundenservice arbeiten.','Zwei Jahre gestern arbeite ich im Kundenservice.'],'Seit zwei Jahren arbeite ich im Kundenservice.','seit تعبر عن بداية أو مدة مستمرة؛ نستخدم المضارع عندما لا يزال العمل قائمًا.','انتقلت المقابلة إلى مثال عملي.'),
 DialogueStep('Personalreferentin','Wie gehen Sie mit einem unzufriedenen Kunden um?','اختر إجراءً مهنيًا قابلًا للتطبيق.', ['Ich würde zuerst zuhören und dann eine Lösung anbieten.','Ich würde den Kunden ignorieren.','Ich werde dem Kunden sofort die Schuld geben.'],'Ich würde zuerst zuhören und dann eine Lösung anbieten.','zuerst … dann ترتب الإجراء؛ eine Lösung anbieten تعني تقديم حل.','المسؤولة تطلب مثالًا من الماضي.',repairLine:'Es geht uns um einen konstruktiven Umgang mit Beschwerden. Können Sie zuerst zuhören und eine Lösung anbieten?'),
 DialogueStep('Personalreferentin','Können Sie ein konkretes Beispiel nennen?','اختر وصفًا لموقف واحد في الماضي.', ['Als ein Kunde sich beschwerte, habe ich ruhig reagiert.','Wenn ein Kunde sich gestern beschwert, werde ich reagieren.','Weil ein Kunde, ich ruhig.'],'Als ein Kunde sich beschwerte, habe ich ruhig reagiert.','als لموقف ماضٍ واحد، والفعل في نهاية الجملة التابعة. الجملة الرئيسية تبدأ بالفعل بعد الفاصلة.','تم توضيح أسلوب تعاملك.'),
 DialogueStep('Personalreferentin','Die Stelle umfasst auch gelegentliche Wochenenddienste.','اكتب سؤالًا: كم مرة يجب أن أعمل في عطلة نهاية الأسبوع؟',[],'Wie oft muss ich am Wochenende arbeiten?','Wie oft تسأل عن التكرار؛ muss في المرتبة الثانية وarbeiten في النهاية.','يمكنك تقييم ملاءمة الجدول قبل القبول.',accepted:['Wie häufig muss ich am Wochenende arbeiten?','Wie oft müsste ich am Wochenende arbeiten?']),
 DialogueStep('Personalreferentin','Wann könnten Sie bei uns anfangen?','يمكنك البدء من أول الشهر القادم.', ['Ab dem ersten des nächsten Monats könnte ich anfangen.','Bis gestern kann ich anfangen.','Seit morgen habe ich angefangen.'],'Ab dem ersten des nächsten Monats könnte ich anfangen.','ab يحدد بداية فترة مستقبلية. könnte صيغة إمكان مهذبة.','أنهيت المقابلة مع توضيح موعد البداية.'),
 ]),
 CaseFile('workplace','B1','حل مشكلة في العمل','في مشروع جماعي، تأخر تسليم ملف مهم. تحتاج إلى إبلاغ زميلك بالمشكلة واقتراح بديل دون إلقاء اللوم.','اشرح المشكلة، اتفق على إجراء، وأكّد المسؤوليات.',10,[
 ('obwohl / weil','obwohl للتعارض، weil للسبب؛ الفعل في نهاية الجملة التابعة.'),
 ('bis spätestens …','في موعد أقصاه…'),
 ('Könntest du … übernehmen?','هل تستطيع تولي مهمة…؟'),
 ],[
 DialogueStep('Kollegin','Ist die Präsentation für morgen schon fertig?','وضح أن بعض البيانات ما زالت ناقصة.', ['Noch nicht, weil uns einige Daten fehlen.','Ja, obwohl wir keine Folien haben.','Morgen war sie fertig.'],'Noch nicht, weil uns einige Daten fehlen.','fehlen فعل يدل على النقص. uns ضمير المفعول غير المباشر، والفاعل einige Daten.','زميلتك تعرف سبب التأخير.'),
 DialogueStep('Kollegin','Wir müssen trotzdem morgen präsentieren.','اقترح حلًا مؤقتًا واضحًا.', ['Wir könnten zunächst die vorhandenen Ergebnisse zeigen.','Wir sollten einfach falsche Zahlen erfinden.','Wir haben gestern schon abgesagt.'],'Wir könnten zunächst die vorhandenen Ergebnisse zeigen.','zunächst تعني في البداية، vorhanden تعني متاح أو موجود.','تم اقتراح عرض النتائج المتوفرة دون اختلاق بيانات.',repairLine:'Die Präsentation ist also noch nicht fertig. Wir müssen trotzdem morgen präsentieren.'),
 DialogueStep('Kollegin','Wer kümmert sich um die fehlenden Daten?','اطلب من الزميلة تولي تحديث البيانات.',[],'Könntest du die Daten aktualisieren?','Könntest du + المصدر في نهاية السؤال، طلب مهذب بين الزملاء.', 'تستطيع الزميلة تولي جزء من العمل.',accepted:['Kannst du die Daten aktualisieren?','Könntest du die fehlenden Daten aktualisieren?']),
 DialogueStep('Kollegin','Ich schaffe das bis spätestens 16 Uhr.','ماذا يعني الموعد؟',['Die Daten kommen spätestens um 16 Uhr.','Die Daten kommen erst nach 16 Uhr.','Die Daten wurden gestern gelöscht.'],'Die Daten kommen spätestens um 16 Uhr.','spätestens تعني في موعد أقصاه، لا بعد الموعد.','أصبح وقت التسليم محددًا.'),
 DialogueStep('Kollegin','Und was machst du in der Zwischenzeit?','أكّد مسؤوليتك وخطوة المراجعة.', ['Ich überarbeite die Folien und prüfe danach die Daten.','Ich mache gar nichts.','Ich habe nächste Woche Urlaub.'],'Ich überarbeite die Folien und prüfe danach die Daten.','überarbeiten تعني المراجعة والتعديل، danach تربط خطوتين متتاليتين.','انتهى الحوار بتوزيع واضح للمسؤوليات.'),
 ]),
];
