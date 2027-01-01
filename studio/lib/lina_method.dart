part of 'main.dart';

class LinaCheck {
  const LinaCheck(this.question,this.options,this.correct,this.why);
  final String question,why;
  final List<String> options;
  final int correct;
}
class LinaModule {
  const LinaModule(this.id,this.title,this.goal,this.notice,this.examples,this.checks,this.task,this.model,this.translation,{this.level='A1'});
  final String id,title,goal,notice,task,model,translation,level;
  final List<List<String>> examples;
  final List<LinaCheck> checks;
}

const linaMission=LinaModule(
  'appointment_a1','أؤكّد موعدي · A1',
  'تستطيع التأكد من يوم الموعد وساعته والرد بجملة كاملة.',
  'نستخدم am مع أيام الأسبوع: am Montag. ونستخدم um مع الساعة: um neun Uhr. في الجملة الخبرية يأتي الفعل المصرف في الموقع الثاني: Am Montag habe ich einen Termin.',
  [
    ['Haben Sie am Montag Zeit?','هل لديك وقت يوم الاثنين؟'],
    ['Ja. Um wie viel Uhr?','نعم. في أي ساعة؟'],
    ['Um neun Uhr.','في الساعة التاسعة.'],
    ['Gut, ich komme am Montag um neun Uhr.','حسنًا، سأحضر يوم الاثنين الساعة التاسعة.'],
  ],
  [
    LinaCheck('كيف تقول: يوم الثلاثاء؟',['am Dienstag','um Dienstag'],0,'am تُستخدم مع أيام الأسبوع.'),
    LinaCheck('كيف تقول: في الساعة العاشرة؟',['am zehn Uhr','um zehn Uhr'],1,'um تسبق التوقيت المحدد.'),
    LinaCheck('أي جملة ترتيبها صحيح؟',['Am Dienstag ich komme um zehn Uhr.','Am Dienstag komme ich um zehn Uhr.'],1,'عندما يبدأ الكلام بظرف الزمن، يأتي الفعل المصرف بعده.'),
  ],
  'موعدك الجديد يوم الجمعة الساعة الحادية عشرة. قل إنك ستأتي، ثم قارن إجابتك بالنموذج.',
  'Am Freitag komme ich um elf Uhr.','سآتي يوم الجمعة الساعة الحادية عشرة.'
);

const linaMissions=<LinaModule>[
  linaMission,
  LinaModule('request_a2','أطلب إصلاحًا في منزلي · A2',
    'تصف المشكلة وتطلب إصلاحها بأدب.',
    'مع seit نذكر نقطة البداية أو المدة المستمرة حتى الآن، ونستخدم المضارع غالبًا. بعد weil يأتي الفعل المصرف في نهاية الجملة التابعة.',
    [
      ['Seit gestern funktioniert die Heizung nicht.','التدفئة لا تعمل منذ أمس.'],
      ['Könnten Sie bitte jemanden schicken?','هل يمكنكم إرسال أحد من فضلكم؟'],
      ['Ich bin zu Hause, weil ich krank bin.','أنا في المنزل لأنني مريض.'],
      ['Der Hausmeister kommt morgen.','سيأتي المسؤول عن المبنى غدًا.'],
    ],
    [
      LinaCheck('كيف تقول إن العطل مستمر منذ أمس؟',['Seit gestern funktioniert die Heizung nicht.','Bis gestern funktioniert die Heizung nicht.'],0,'seit تعني منذ، بينما bis تعني حتى.'),
      LinaCheck('اختر ترتيب الجملة بعد weil.',['weil ich bin krank','weil ich krank bin'],1,'الفعل المصرف bin في نهاية الجملة التابعة.'),
      LinaCheck('أي طلب ألطف؟',['Schicken Sie sofort jemanden!','Könnten Sie bitte jemanden schicken?'],1,'Könnten Sie مع bitte صيغة طلب مهذبة.'),
    ],
    'الماء الساخن لا يعمل منذ صباح اليوم. أبلغ المسؤول واطلب الإصلاح.',
    'Seit heute Morgen gibt es kein warmes Wasser. Könnten Sie das bitte reparieren lassen?','لا يوجد ماء ساخن منذ صباح اليوم. هل يمكنكم ترتيب إصلاحه من فضلكم؟',level:'A2'),
  LinaModule('appointment_change_b1','أعيد ترتيب موعد · B1',
    'تشرح سبب تعذّر الحضور وتقترح موعدًا بديلًا.',
    'deshalb تربط السبب بالنتيجة وتأتي في أول موقع من جملة فعلها المصرف في الموقع الثاني. مع obwohl يأتي الفعل في نهاية الجملة التابعة، وهي تعبّر عن معنى رغم أن.',
    [
      ['Leider kann ich den Termin nicht wahrnehmen.','للأسف لا أستطيع الحضور في الموعد.'],
      ['Ich muss arbeiten. Deshalb kann ich erst am Freitag kommen.','يجب أن أعمل؛ لذلك لا أستطيع الحضور إلا يوم الجمعة.'],
      ['Wäre ein anderer Termin möglich?','هل يمكن تحديد موعد آخر؟'],
      ['Obwohl es dringend ist, muss ich warten.','رغم أن الأمر عاجل، يجب أن أنتظر.'],
    ],
    [
      LinaCheck('أي ترتيب صحيح بعد deshalb؟',['Deshalb ich kann nicht kommen.','Deshalb kann ich nicht kommen.'],1,'deshalb في الموقع الأول وkann في الموقع الثاني.'),
      LinaCheck('ما معنى obwohl؟',['رغم أن','لأن'],0,'obwohl تعبّر عن التنازل، لا عن السبب.'),
      LinaCheck('اختر اقتراحًا مهذبًا لموعد آخر.',['Wäre Freitag möglich?','Freitag ist unmöglich!'],0,'السؤال بصيغة wäre يترك مجالًا لاقتراح الطرف الآخر.'),
    ],
    'عندك موعد الثلاثاء لكنك تعمل. اطلب موعدًا الخميس واشرح السبب.',
    'Leider arbeite ich am Dienstag. Wäre ein Termin am Donnerstag möglich?','للأسف أعمل يوم الثلاثاء. هل يمكن تحديد موعد يوم الخميس؟',level:'B1'),
  LinaModule('compare_b2','أفاوض على حل عملي · B2',
    'تعرض بديلين وتوازن بين الفائدة والتكلفة.',
    'zwar … aber تُقرّ بنقطة ثم تذكر قيدًا. einerseits … andererseits تعرض جانبين. استخدم würde مع المصدر لتقديم اقتراح دون الجزم بقبوله.',
    [
      ['Die erste Lösung ist zwar günstig, aber zeitaufwendig.','الحل الأول قليل التكلفة، لكنه يستغرق وقتًا.'],
      ['Einerseits sparen wir Geld, andererseits verlieren wir Zeit.','من جهة نوفر المال، ومن جهة أخرى نخسر الوقت.'],
      ['Ich würde eine gemeinsame Lösung vorschlagen.','أقترح إيجاد حل مشترك.'],
      ['Unter diesen Bedingungen wäre das machbar.','في ظل هذه الشروط سيكون ذلك ممكنًا.'],
    ],
    [
      LinaCheck('أي أداة تعبر عن الإقرار ثم الاستدراك؟',['zwar … aber','sowohl … als auch'],0,'zwar … aber تقابل بين نقطة وقيد.'),
      LinaCheck('اختر عرضًا متوازنًا.',['Nur meine Lösung ist richtig.','Einerseits ist es günstig, andererseits kostet es Zeit.'],1,'الصياغة الثانية تذكر ميزتين متعارضتين أو جانبين.'),
      LinaCheck('أي تعبير يقدم اقتراحًا مشروطًا؟',['Ich würde einen Kompromiss vorschlagen.','Sie müssen zustimmen.'],0,'würde + المصدر تُستخدم هنا لتلطيف الاقتراح.'),
    ],
    'اقترح طريقة عمل توفر المال لكنها تتطلب وقتًا، ثم اذكر شرطًا لقبولها.',
    'Die Lösung spart zwar Geld, braucht aber Zeit. Ich würde sie wählen, wenn wir genug Zeit haben.','يوفر الحل المال لكنه يتطلب وقتًا. سأختاره إذا كان لدينا وقت كافٍ.',level:'B2'),
  LinaModule('evidence_c1','ألخّص الأدلة وأقيّمها · C1',
    'تميّز بين استنتاج تدعمه البيانات وادعاء يحتاج دليلًا.',
    'laut وzufolge تنسبان المعلومة إلى مصدر. deutet darauf hin تعبر عن استدلال دون يقين. لا تخلط بين Zusammenhang (ارتباط) وUrsache (سبب).',
    [
      ['Laut dem Bericht ist die Zahl der Anmeldungen gestiegen.','وفقًا للتقرير، ارتفع عدد طلبات التسجيل.'],
      ['Die Daten deuten darauf hin, dass das Angebot bekannter geworden ist.','تشير البيانات إلى أن العرض أصبح أكثر شهرة.'],
      ['Ein Zusammenhang ist erkennbar, aber die Ursache bleibt unklar.','يمكن ملاحظة ارتباط، لكن السبب ما زال غير واضح.'],
      ['Weitere Untersuchungen wären erforderlich.','ستكون هناك حاجة إلى دراسات إضافية.'],
    ],
    [
      LinaCheck('أي عبارة لا تدّعي اليقين؟',['Die Daten beweisen eindeutig die Ursache.','Die Daten deuten auf einen Zusammenhang hin.'],1,'deuten auf تعني تشير إلى، وليس تثبت السبب.'),
      LinaCheck('ما الفرق بين Ursache وZusammenhang؟',['السبب مقابل الارتباط','الارتباط مقابل السبب'],0,'Ursache = السبب، Zusammenhang = الارتباط.'),
      LinaCheck('كيف تنسب النتيجة إلى مصدر؟',['Laut dem Bericht …','Ohne jeden Zweifel …'],0,'laut تبيّن مصدر المعلومة.'),
    ],
    'لديك تقرير عن ارتفاع التسجيل. لخّص النتيجة دون الجزم بسببها.',
    'Laut dem Bericht sind die Anmeldungen gestiegen. Ob das neue Angebot dafür ausschlaggebend war, bleibt offen.','وفقًا للتقرير ارتفعت التسجيلات. ويبقى غير محسوم ما إذا كان العرض الجديد العامل الحاسم في ذلك.',level:'C1'),
  LinaModule('register_c2','أختار الأسلوب والنبرة · C2',
    'تفرّق بين النقد المباشر والتحفظ الدبلوماسي وتكيّف الخطاب مع الجمهور.',
    'عبارات مثل nicht ganz وdürfte قد تخفف حدة الحكم؛ لكن لا توجد صيغة مهذبة دائمًا بمعزل عن السياق. عبارة nicht unproblematisch قد تشير إلى مشكلة فعلية بأسلوب متحفظ.',
    [
      ['Das ist falsch.','هذا خطأ.'],
      ['Diese Einschätzung erscheint mir nicht ganz überzeugend.','يبدو لي أن هذا التقييم ليس مقنعًا تمامًا.'],
      ['Die Entscheidung ist nicht unproblematisch.','القرار لا يخلو من إشكالات.'],
      ['Ich würde empfehlen, die Folgen genauer abzuwägen.','أوصي بموازنة الآثار بعناية أكبر.'],
    ],
    [
      LinaCheck('أي عبارة تناسب اعتراضًا مهنيًا متحفظًا؟',['Das ist Unsinn!','Diese Einschätzung erscheint mir nicht ganz überzeugend.'],1,'الصياغة الثانية تعترض على التقييم دون مهاجمة الشخص.'),
      LinaCheck('ما الذي قد توحي به nicht unproblematisch؟',['لا توجد أي مشكلة إطلاقًا','هناك تحفظ أو إشكال'],1,'النفي هنا يلطّف الإشارة إلى وجود إشكالات.'),
      LinaCheck('اختر توصية تدعو إلى المراجعة دون فرض النتيجة.',['Ich würde empfehlen, die Folgen genauer abzuwägen.','Sie dürfen das nicht mehr diskutieren.'],0,'الصياغة الأولى توصية وليست أمرًا يمنع النقاش.'),
    ],
    'أعد صياغة اعتراض مباشر بحيث يلائم رسالة إلى لجنة مهنية.',
    'Die vorgeschlagene Lösung erscheint mir angesichts der möglichen Folgen nicht ganz überzeugend. Ich würde eine erneute Prüfung empfehlen.','لا يبدو لي الحل المقترح مقنعًا تمامًا في ضوء الآثار المحتملة. وأوصي بإعادة دراسته.',level:'C2'),
  LinaModule('cafe_order','أطلب في مقهى لينا · A1',"تطلب مشروبًا وتحدّد إن كنت ستبقى.","بعد möchte نقول einen Kaffee لأن Kaffee مذكّر ومفعول به، ونقول ein Wasser لأن Wasser محايد.",
    [["Was möchten Sie?","ماذا تودّ؟"],["Einen Kaffee, bitte.","قهوة من فضلك."],["Hier oder zum Mitnehmen?","هنا أم لتأخذه معك؟"],["Ich bleibe hier.","سأبقى هنا."]],[
      LinaCheck("أي صيغة تطلب بها قهوة؟",["Ich möchte einen Kaffee.","Ich möchte ein Kaffee."],0,"يتغيّر ein إلى einen مع الاسم المذكر هنا."),
      LinaCheck("تريد الخروج بمشروبك. ماذا تقول؟",["Hier, bitte.","Zum Mitnehmen, bitte."],1,"تعبير zum Mitnehmen يعني أنك ستأخذ الطلب معك."),
      LinaCheck("___ Kaffee, bitte.",["Einen","Ein"],0,"أكمل الطلب بصيغة المفعول به."),
    ],"اطلب كوب شاي لتأخذه معك.","Einen Tee zum Mitnehmen, bitte.","شاي لآخذه معي من فضلك.",level:'A1'),
  LinaModule('cafe_seat','أجد مكانًا وأتعرّف إلى زميل · A1',"تسأل عن كرسي وتعرّف بنفسك.","في سؤال نعم أو لا نبدأ بالفعل. في سؤال الاسم تأتي Wie ثم الفعل ثم الضمير.",
    [["Ist der Platz frei?","هل هذا المقعد شاغر؟"],["Ja, bitte.","نعم، تفضّل."],["Ich bin Lina. Wie heißt du?","أنا لينا. ما اسمك؟"],["Ich heiße Sami.","اسمي سامي."]],[
      LinaCheck("أي سؤال عن مقعد؟",["Wo wohnst du?","Ist der Platz frei?"],1,"Platz تعني هنا المقعد."),
      LinaCheck("كيف تخبر زميلك باسمك؟",["Ich heiße Sami.","Ich heißt Sami."],0,"مع ich ننهي heißen بحرف e."),
      LinaCheck("Wie ___ du?",["heiße","heißt"],1,"تذكّر صيغة الفعل مع du."),
    ],"قل إن اسمك نور واسأل زميلك عن اسمه.","Ich bin Nour. Wie heißt du?","أنا نور. ما اسمك؟",level:'A1'),
  LinaModule('cafe_invite','أدعو زميلًا للقاء اللغة · A2',"تحدّد المكان والوقت وتطلب إحضار شيء.","mitbringen فعل ينفصل. في السؤال يأتي bringst أولًا وتبقى mit في النهاية.",
    [["Hast du morgen Zeit?","هل لديك وقت غدًا؟"],["Wir treffen uns im Café.","سنلتقي في المقهى."],["Wann geht es los?","متى نبدأ؟"],["Bringst du ein Buch mit?","هل تحضر كتابًا معك؟"]],[
      LinaCheck("اختر الدعوة للقاء داخل المقهى.",["Wir treffen uns im Café.","Wir treffen uns aus dem Café."],0,"im تعني هنا داخل المكان."),
      LinaCheck("أي سؤال عن البداية؟",["Was kostet es?","Wann geht es los?"],1,"Wann للسؤال عن الوقت."),
      LinaCheck("Bringst du ein Buch ___?",["mit","um"],0,"أكمل الفعل mitbringen."),
    ],"اسأل زميلك إن كان سيحضر قلمًا معه.","Bringst du einen Stift mit?","هل تحضر قلمًا معك؟",level:'A2'),
  LinaModule('cafe_lost','أستعيد حقيبتي · A2',"تصف شيئًا نسيته وتذكر أين وضعته.","نروي حدثًا انتهى باستخدام habe مع vergessen. عند وصف مكان ثابت على الطاولة نستخدم auf dem Tisch.",
    [["Ich habe meine Tasche vergessen.","نسيت حقيبتي."],["Welche Farbe hat sie?","ما لونها؟"],["Sie ist blau.","لونها أزرق."],["Sie liegt auf dem Tisch.","هي على الطاولة."]],[
      LinaCheck("ما الجملة التي تصف شيئًا حدث؟",["Ich vergesse meine Tasche.","Ich habe meine Tasche vergessen."],1,"هنا نحتاج صيغة الماضي."),
      LinaCheck("أي ضمير يعود على die Tasche؟",["sie","er"],0,"Tasche اسم مؤنث."),
      LinaCheck("Sie liegt auf ___ Tisch.",["den","dem"],1,"المكان ثابت، وTisch مذكّر."),
    ],"أخبر العامل أنك نسيت كتابك وأنه على الطاولة.","Ich habe mein Buch vergessen. Es liegt auf dem Tisch.","نسيت كتابي. إنه على الطاولة.",level:'A2'),
  LinaModule('cafe_group','أقترح تقسيم المجموعة · B1',"تشرح مشكلة وتعرض حلًا مع سبب.","بعد weil يأتي الفعل المصرف في النهاية. بعد deshalb يبدأ الجزء التالي بالفعل إذا جاءت في أوله.",
    [["Heute sind wir zu viele.","عددنا كبير اليوم."],["Deshalb bilden wir zwei Gruppen.","لذلك نشكّل مجموعتين."],["Warum denn?","ولماذا؟"],["Weil dann alle mehr sprechen können.","لأن الجميع سيتمكنون عندها من التحدث أكثر."]],[
      LinaCheck("أي اقتراح يغيّر حجم المجموعة؟",["Wir bilden zwei Gruppen.","Wir machen eine Pause."],0,"التقسيم يعالج عدد المشاركين مباشرة."),
      LinaCheck("اختر ترتيب الجملة بعد weil.",["weil alle können sprechen","weil alle sprechen können"],1,"الفعل الناقص المصرف يأتي أخيرًا."),
      LinaCheck("Weil dann alle mehr sprechen ___.",["können","kann"],0,"الفاعل alle جمع."),
    ],"اقترح العمل في أزواج لأن الوقت قصير.","Wir arbeiten zu zweit, weil wir wenig Zeit haben.","نعمل اثنين اثنين لأن وقتنا قليل.",level:'B1'),
  LinaModule('cafe_noise','أطلب خفض الصوت بلطف · B1',"تشرح أثر الضوضاء دون لوم.","استخدم könnten مع Sie لتلطيف الطلب. اذكر الأثر عليك بدل اتهام الشخص الآخر.",
    [["Entschuldigung, dürfen wir kurz stören?","عذرًا، هل يمكن أن نقاطعكم للحظة؟"],["Wir verstehen einander kaum.","بالكاد نفهم بعضنا."],["Könnten Sie die Musik leiser stellen?","هل يمكنكم خفض صوت الموسيقى؟"],["Natürlich, kein Problem.","بالطبع، لا مشكلة."]],[
      LinaCheck("أي عبارة تصف الأثر دون لوم؟",["Sie sind zu laut!","Wir verstehen einander kaum."],1,"الأولى تتّهم الطرف الآخر مباشرة."),
      LinaCheck("ما الكلمة التي تطلب صوتًا أخفض؟",["leiser","lauter"],0,"lauter تعني أعلى صوتًا."),
      LinaCheck("___ Sie die Musik leiser stellen?",["Könntest","Könnten"],1,"مع Sie نستخدم صيغة الجمع الرسمية."),
    ],"اطلب إغلاق النافذة لأن الشارع صاخب.","Könnten Sie das Fenster schließen? Die Straße ist sehr laut.","هل يمكنكم إغلاق النافذة؟ الشارع صاخب جدًا.",level:'B1'),
  LinaModule('cafe_access','أدافع عن إتاحة اللقاء للجميع · B2',"توازن بين كلفة المكان وإمكانية الوصول إليه.","استخدم zwar ثم aber للاعتراف بميزة قبل طرح عائق. قدّم اقتراحًا يستجيب للعائق.",
    [["Der Raum ist zwar günstig, aber nur über Treppen erreichbar.","القاعة رخيصة فعلًا، لكن لا يمكن الوصول إليها إلا بالدرج."],["Gibt es eine Alternative?","هل يوجد بديل؟"],["Das Erdgeschoss wäre für alle zugänglich.","الطابق الأرضي سيكون متاحًا للجميع."],["Wir könnten die Mehrkosten teilen.","يمكننا تقاسم الكلفة الإضافية."]],[
      LinaCheck("ما العائق المذكور؟",["Der Preis ist zu hoch.","Es gibt nur Treppen."],1,"الغرفة رخيصة لكن الدرج يحدّ من إمكانية الوصول."),
      LinaCheck("أي عبارة تعرض حلًا مشتركًا؟",["Wir könnten die Mehrkosten teilen.","Wir lehnen jede Änderung ab."],0,"تقاسم الزيادة اقتراح قابل للتفاوض."),
      LinaCheck("Der Raum ist zwar günstig, ___ nur über Treppen erreichbar.",["aber","denn"],0,"المعنى هنا استدراك وليس تعليلًا."),
    ],"اقترح القاعة الأكبر رغم ارتفاع كلفتها لأنها متاحة للجميع.","Der größere Raum ist zwar teurer, aber für alle zugänglich.","القاعة الأكبر أغلى فعلًا، لكنها متاحة للجميع.",level:'B2'),
  LinaModule('cafe_feedback','ألخّص آراء المشاركين · B2',"تميّز بين رأي بعض المشاركين ورأي الجميع.","انسب الرأي إلى أصحابه. تربط während بين موقفين متباينين مع وضع الفعل في نهاية الجملة التابعة.",
    [["Einige wünschen sich längere Gespräche.","البعض يرغب في حوارات أطول."],["Andere hätten lieber mehr Pausen.","آخرون يفضّلون استراحات أكثر."],["Während einige mehr Zeit brauchen, sind andere schon fertig.","بينما يحتاج بعضهم وقتًا إضافيًا، انتهى آخرون بالفعل."],["Wir testen beide Varianten.","سنجرّب الخيارين."]],[
      LinaCheck("أي تلخيص أمين؟",["Die Wünsche gehen auseinander.","Alle wollen längere Gespräche."],0,"الآراء مختلفة ولا يصح تعميم أحدها."),
      LinaCheck("أي تركيب صحيح؟",["während einige brauchen mehr Zeit","während einige mehr Zeit brauchen"],1,"الفعل المصرف في آخر الجملة التابعة."),
      LinaCheck("Andere ___ lieber mehr Pausen.",["wären","hätten"],1,"نقول etwas lieber haben للتعبير عن التفضيل."),
    ],"قارن بين رغبة بعضهم في القراءة وتفضيل الآخرين الكتابة.","Während einige lesen möchten, schreiben andere lieber.","بينما يرغب بعضهم في القراءة، يفضّل آخرون الكتابة.",level:'B2'),
  LinaModule('cafe_survey','أقرأ نتائج استبيان المقهى · C1',"تقيّد الاستنتاج بحدود العيّنة.","افصل بين من أجاب عن الاستبيان وكل المشاركين. استخدم sich auf etwas übertragen lassen عند مناقشة قابلية التعميم.",
    [["Nur zwölf von vierzig Personen antworteten.","أجاب اثنا عشر شخصًا فقط من أصل أربعين."],["Zehn davon waren zufrieden.","كان عشرة منهم راضين."],["Die übrigen Stimmen fehlen.","آراء الباقين غائبة."],["Der Befund lässt sich nur bedingt verallgemeinern.","لا يمكن تعميم النتيجة إلا بتحفّظ."]],[
      LinaCheck("أي استنتاج تدعمه الأرقام؟",["Die Mehrheit aller Gäste war zufrieden.","Die Mehrheit der Befragten, die antworteten, war zufrieden."],1,"نعرف رأي المجيبين فقط."),
      LinaCheck("ما الذي يحدّ من التعميم؟",["die geringe Rücklaufquote","die Länge des Berichts"],0,"نسبة الرد منخفضة، وطول التقرير غير مذكور."),
      LinaCheck("Der Befund lässt sich nur ___ verallgemeinern.",["bedingt","uneingeschränkt"],0,"النتيجة محدودة النطاق."),
    ],"اذكر بحذر أن النتيجة لا تنطبق بالضرورة على جميع الزوار.","Das Ergebnis lässt sich nicht ohne Weiteres auf alle Gäste übertragen.","لا يمكن تطبيق النتيجة على جميع الزوار دون تحفّظ.",level:'C1'),
  LinaModule('cafe_minutes','أكتب محضر اجتماع محايدًا · C1',"تفصل بين المقترح والقرار الملزم.","استخدم wurde angeregt للاقتراح وwurde beschlossen للقرار. تجنّب تحويل رغبة شخص واحد إلى التزام جماعي.",
    [["Eine Teilnehmerin regte einen zweiten Termin an.","اقترحت مشاركة موعدًا ثانيًا."],["Die Finanzierung blieb offen.","بقي التمويل دون حسم."],["Eine Abstimmung fand nicht statt.","لم يجرِ تصويت."],["Der Vorschlag wird im Mai erneut beraten.","سيُناقش الاقتراح مجددًا في مايو."]],[
      LinaCheck("أي صياغة دقيقة للمحضر؟",["Ein zweiter Termin wurde angeregt.","Ein zweiter Termin wurde beschlossen."],0,"المذكور اقتراح فقط."),
      LinaCheck("ما الذي بقي معلّقًا؟",["die Teilnehmerliste","die Finanzierung"],1,"بقي التمويل دون حسم."),
      LinaCheck("Eine Abstimmung fand nicht ___.",["an","statt"],1,"الفعل stattfinden يعني يُعقد أو يجري."),
    ],"وثّق اقتراح دورة جديدة دون الإيحاء بصدور قرار.","Ein neuer Kurs wurde angeregt. Ein Beschluss steht noch aus.","اقتُرحت دورة جديدة ولم يصدر قرار بعد.",level:'C1'),
  LinaModule('cafe_irony','ألتقط المفارقة في تعليق · C2',"تستدل على النبرة من التعارض بين الوصف والواقع.","قد تنقلب دلالة المديح عند تعارضه مع الوقائع. افصل القرينة النصية عن تخمين نية الكاتب.",
    [["Ein Muster an Pünktlichkeit!","يا له من مثال على الالتزام بالوقت!"],["Der Kurs begann mit einer Stunde Verspätung.","بدأت الدورة متأخرة ساعة."],["Niemand hatte uns informiert.","لم يخبرنا أحد."],["Das Lob dürfte ironisch gemeint sein.","يُرجّح أن المديح مقصود به التهكّم."]],[
      LinaCheck("ما قرينة المفارقة؟",["die bloße Erwähnung eines Kurses","der Widerspruch zwischen Lob und Verspätung"],1,"التناقض هو القرينة وليس ذكر الدورة."),
      LinaCheck("أي صيغة تتحفّظ في تفسير النية؟",["Das dürfte ironisch gemeint sein.","Die Absicht steht zweifelsfrei fest."],0,"dürfte تفيد الترجيح هنا."),
      LinaCheck("Das Lob ___ ironisch gemeint sein.",["dürfte","muss"],0,"اختر فعلًا يفيد الترجيح دون الجزم."),
    ],"حوّل السخرية إلى اعتراض مهني على التأخر وغياب الإبلاغ.","Ich bedauere, dass der Kurs verspätet begann, ohne dass wir vorab informiert wurden.","يؤسفني أن الدورة بدأت متأخرة دون إبلاغنا مسبقًا.",level:'C2'),
  LinaModule('cafe_charter','أصوغ توصية مشروطة لاستمرار المقهى · C2',"تضبط نطاق التوصية وتحفظ حق المراجعة.","vorbehaltlich تربط الموافقة بشرط، أما ungeachtet فتعني بصرف النظر عن الأمر المذكور. يتبعهما المضاف إليه هنا.",
    [["Das Projekt soll fortgeführt werden.","المقترح أن يستمر المشروع."],["Die Zusage steht noch aus.","الموافقة لم تصل بعد."],["Vorbehaltlich der Zusage empfehlen wir die Fortführung.","نوصي بالاستمرار رهنًا بالموافقة."],["Eine spätere Neubewertung bleibt möglich.","تظل إعادة التقييم لاحقًا ممكنة."]],[
      LinaCheck("أي عبارة تجعل الموافقة شرطًا؟",["vorbehaltlich der Zusage","ungeachtet der Zusage"],0,"الثانية تجعل التوصية مستقلة عن الموافقة."),
      LinaCheck("أي عبارة تترك مجالًا للمراجعة؟",["Die Entscheidung ist unwiderruflich.","Eine Neubewertung bleibt möglich."],1,"unwiderruflich تعني غير قابل للرجوع عنه."),
      LinaCheck("Vorbehaltlich ___ Zusage empfehlen wir die Fortführung.",["die","der"],1,"Zusage مؤنث مجرور هنا."),
    ],"أوصِ بالتوسّع بشرط تأمين التمويل واترك الباب مفتوحًا لإعادة التقييم.","Vorbehaltlich der Finanzierung empfehlen wir eine Erweiterung. Eine Neubewertung bleibt möglich.","نوصي بالتوسّع رهنًا بالتمويل، مع إبقاء إمكانية إعادة التقييم.",level:'C2'),
];

const linaSoundModules=<LinaModule>[
  LinaModule('ich_ach','صوتا ich و ach',
    'تلاحظ اختلاف موضع اللسان في الصوتين [ç] و[x].',
    'في ich يقترب وسط اللسان من الحنك الصلب دون إغلاق. وفي ach يقترب مؤخر اللسان من الحنك الرخو. بعد i وe تظهر غالبًا [ç]، وبعد a وo وu تظهر غالبًا [x]؛ توجد استثناءات وسياقات أخرى. لا تحوّل الصوت الأول إلى شين. هذه أمثلة تباين وليست أزواجًا دنيا.',
    [['ich','أنا'],['Licht','ضوء'],['Bach','جدول ماء'],['Buch','كتاب']],
    [LinaCheck('أي كلمة فيها صوت ich؟',['Buch','Licht'],1,'في Licht نسمع [ç] بعد i.'),
     LinaCheck('أي كلمة فيها صوت ach؟',['Bach','ich'],0,'في Bach نسمع [x] بعد a.')],
    'قل: أنا أقرأ كتابًا. لاحظ اختلاف الصوتين.',
    'Ich lese ein Buch.','أنا أقرأ كتابًا.'),
  LinaModule('ue_u','الفرق بين ü و u',
    'تفرّق بين حركة أمامية مدوّرة وأخرى خلفية مدوّرة.',
    'لصوت ü الطويل [yː] اجعل اللسان كما في i ثم دوّر الشفتين دون إرجاع اللسان. أما u الطويل [uː] فاللسان أكثر رجوعًا. للصوتين صور قصيرة أيضًا. لا تستبدل ü بحركة u أو i.',
    [['Tür','باب'],['Tour','جولة'],['Brüder','إخوة'],['Bruder','أخ']],
    [LinaCheck('أي كلمة تعني بابًا؟',['Tour','Tür'],1,'Tür تعني بابًا؛ Tour تعني جولة.'),
     LinaCheck('أي كلمة تعني إخوة؟',['Brüder','Bruder'],0,'Brüder جمع Bruder وتختلف حركة الكلمة.')],
    'قل: الباب مفتوح. ركّز على ü في Tür.',
    'Die Tür ist offen.','الباب مفتوح.'),
  LinaModule('oe_o','الفرق بين ö و o',
    'تلاحظ أثر تقديم اللسان مع تدوير الشفتين.',
    'لصوت ö الطويل [øː] قرّب اللسان من وضع e الطويل ثم دوّر الشفتين. أما o الطويل [oː] فاللسان أكثر رجوعًا. لا تجعل ö مجرد o؛ قد يتغير معنى الكلمة.',
    [['schön','جميل'],['schon','بالفعل / مسبقًا'],['Höhle','كهف'],['hole','أحضرْ (أمر)']],
    [LinaCheck('أي كلمة تعني جميلًا؟',['schön','schon'],0,'schön = جميل؛ schon = بالفعل.'),
     LinaCheck('أي كلمة تعني كهفًا؟',['hole','Höhle'],1,'Höhle فيها ö وتدل على الكهف.')],
    'قل: هذا جميل. قارن حركة ö بالصوت المرجعي.',
    'Das ist schön.','هذا جميل.'),
  LinaModule('sch_ch','الفرق بين sch و ch',
    'تفرّق بين [ʃ] في sch و[ç] في Kirche.',
    'sch مثل الشين تقريبًا، مع احتكاك خلف اللثة. أما ch في Kirche فينشأ من قرب وسط اللسان من الحنك الصلب. لا تجعل الكلمتين Kirsche وKirche متطابقتين.',
    [['Kirsche','حبة كرز'],['Kirche','كنيسة'],['Schiff','سفينة'],['Licht','ضوء']],
    [LinaCheck('أي كلمة تعني كنيسة؟',['Kirsche','Kirche'],1,'Kirche تحتوي على [ç]؛ Kirsche على [ʃ].'),
     LinaCheck('أي كلمة تبدأ بصوت sch؟',['Schiff','Licht'],0,'Schiff تبدأ بـ [ʃ].')],
    'قل: الكنيسة قديمة. انتبه إلى ch.',
    'Die Kirche ist alt.','الكنيسة قديمة.'),
];

String linaPassedKey(LinaModule m)=>'studio.lina.method.v1.${m.id}';
String linaScheduleKey(LinaModule m)=>'studio.lina.review.v1.${m.id}';
List<LinaModule> get linaAllModules=>[...linaMissions,...linaSoundModules];

class LinaReviewPlan{
  const LinaReviewPlan(this.stage,this.due);
  final int stage;
  final String due;
  static const intervals=[1,3,7,14,30];
  static LinaReviewPlan? read(Learning l,LinaModule m){
    try{
      final raw=l.prefs.getString(linaScheduleKey(m));
      if(raw==null)return null;
      final json=jsonDecode(raw);
      final stage=json['stage'],due=json['due'];
      if(stage is! int||stage< -1||stage>=intervals.length||due is! String)return null;
      final date=DateTime.tryParse(due);
      if(date==null||Learning.date(date)!=due)return null;
      return LinaReviewPlan(stage,due);
    }catch(_){return null;}
  }
  static bool isDue(Learning l,LinaModule m,{DateTime? now}){
    final old=read(l,m);
    if(old==null)return l.prefs.getBool(linaPassedKey(m))==true;
    return old.due.compareTo(Learning.date(now??DateTime.now()))<=0;
  }
  static Future<void> record(Learning l,LinaModule m,bool correct,{DateTime? now})async{
    final day=now??DateTime.now(),today=Learning.date(day),old=read(l,m);
    if(correct&&old!=null&&old.due.compareTo(today)>0){
      if(!await l.prefs.setBool(linaPassedKey(m),true))throw StateError('Could not save understanding');
      return;
    }
    final stage=correct?((old?.stage?? -1)+1).clamp(0,intervals.length-1).toInt():-1;
    final due=Learning.date(DateTime(day.year,day.month,day.day+(correct?intervals[stage]:0)));
    if(!await l.prefs.setString(linaScheduleKey(m),jsonEncode({'stage':stage,'due':due})))throw StateError('Could not save review');
    if(correct&&!await l.prefs.setBool(linaPassedKey(m),true))throw StateError('Could not save understanding');
  }
}
List<LinaModule> linaDueModules(Learning l,{DateTime? now})=>linaAllModules.where((m)=>LinaReviewPlan.isDue(l,m,now:now)).toList();

class LinaMethodHub extends StatefulWidget {
  const LinaMethodHub({super.key,required this.l,this.soundsOnly=false,this.initialLevel,this.reviewOnly=false});
  final Learning l;
  final bool soundsOnly,reviewOnly;
  final String? initialLevel;
  @override State<LinaMethodHub> createState()=>_LinaMethodHubState();
}
class _LinaMethodHubState extends State<LinaMethodHub>{
  late String level=widget.initialLevel??widget.l.level;
  Future<void> visit(LinaModule m)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>LinaMethodPage(l:widget.l,module:m)));
    if(mounted)setState((){});
  }
  @override Widget build(BuildContext context){
    final modules=widget.reviewOnly?linaDueModules(widget.l):widget.soundsOnly?linaSoundModules:linaMissions.where((m)=>m.level==level).toList();
    final course=!widget.reviewOnly&&!widget.soundsOnly;
    final count=modules.where((m)=>widget.l.prefs.getBool(linaPassedKey(m))==true).length;
    return Scaffold(appBar:AppBar(title:Text(widget.reviewOnly?'مراجعة منهج لينا':widget.soundsOnly?'مختبر النطق':'منهج لينا الخاص')),
      body:ListView(padding:const EdgeInsets.all(16),children:[
        if(course)...[
          Wrap(spacing:6,children:[for(final band in Learning.levels)
            ChoiceChip(label:Text(band),selected:level==band,onSelected:(_)=>setState(()=>level=band))]),
          const SizedBox(height:12),
        ],
        panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          heading(course?'منهج خطوة · $level':'خطوات لينا الخمس'),
          const SizedBox(height:8),
          const Text('افهم · لاحظ · جرّب · تصرّف · ثبّت'),
          if(course)...[
            const SizedBox(height:12),progress(count/modules.length),
            caption('اجتزت $count من ${modules.length} مهمات · اختيار المستوى هنا لا يغيّر خطتك.'),
          ],
          caption('النتيجة هنا تعكس فهم الأمثلة، وليست قياسًا آليًا لجودة النطق.'),
        ]),color:mint),
        const SizedBox(height:12),
        if(modules.isEmpty)panel(const Text('أنهيت مراجعة منهج لينا.')),
        for(final m in modules)
          Padding(padding:const EdgeInsets.only(bottom:10),child:panel(ListTile(
            contentPadding:EdgeInsets.zero,title:Text(m.title),subtitle:Text(m.goal),
            leading:Icon(widget.l.prefs.getBool(linaPassedKey(m))==true?Icons.check_circle:Icons.school_outlined,color:teal),
            trailing:const Icon(Icons.chevron_left),onTap:()=>visit(m),
          ))),
        if(course)...[
          fullButton('تحدّي الاسترجاع · ٣ جمل',()async{
            await Navigator.push(context,MaterialPageRoute(builder:(_)=>LinaBridge(l:widget.l,modules:modules)));
            if(mounted)setState((){});
          },icon:Icons.psychology_outlined),
          const SizedBox(height:8),
          caption('أفضل نتيجة من المحاولة الأولى في الجولة · ${widget.l.prefs.getInt("bridge.best.$level")??0} من 3'),
          caption('هذا تدريب داخلي، ولا يمنح شهادة مستوى.'),
        ],
      ]));
  }
}
class LinaMethodPage extends StatefulWidget{
  const LinaMethodPage({super.key,required this.l,required this.module});
  final Learning l;
  final LinaModule module;
  @override State<LinaMethodPage> createState()=>_LinaMethodPageState();
}
class _LinaMethodPageState extends State<LinaMethodPage>{
  final selected=<int,int>{};
  late final voiceBank=HumanVoiceBank.load();
  final referencePlayer=HumanReferencePlayer();
  @override void dispose(){unawaited(referencePlayer.close().catchError((Object _){}));super.dispose();}
  Future<void> playReference(String text,HumanClip? clip)async{
    try{await referencePlayer.stop();if(!mounted)return;if(clip==null){await speak(context,text,slow:true);}else{await referencePlayer.play(clip.file);}}
    catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذّر تشغيل التسجيل البشري.')));}
  }
  Widget referenceControl(String text)=>FutureBuilder<HumanVoiceBank>(future:voiceBank,builder:(context,snap){
    final clip=snap.data?.match(text);
    return IconButton(tooltip:clip==null?'صوت الجهاز · $text':'تسجيل بشري · $text',onPressed:()=>playReference(text,clip),icon:Icon(clip==null?Icons.volume_up_outlined:Icons.headphones_rounded,color:teal));
  });
  bool reveal=false,saving=false;
  String result='';
  LinaModule get m=>widget.module;
  Future<void> check()async{
    if(saving||selected.length!=m.checks.length)return;
    final score=List.generate(m.checks.length,(i)=>selected[i]==m.checks[i].correct).where((v)=>v).length;
    setState(()=>saving=true);
    try{
      await LinaReviewPlan.record(widget.l,m,score==m.checks.length);
      if(mounted)setState(()=>result=score==m.checks.length?'تم حفظ اجتياز اختبار الفهم.':'النتيجة: ${score} من ${m.checks.length}. راجع الشرح وأعد المحاولة.');
    }catch(_){if(mounted)setState(()=>result='تعذّر حفظ النتيجة. حاول مجددًا.');}
    finally{if(mounted)setState(()=>saving=false);}
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(m.title)),
    body:ListView(padding:const EdgeInsets.all(16),children:[
      panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        heading('1 · افهم'),Text(m.goal),
        for(final pair in m.examples)
          Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[german(pair[0]),Text(pair[1])])),referenceControl(pair[0])]),
        caption('رمز سماعة الرأس يعني تسجيلًا بشريًا مطابقًا، ورمز مكبر الصوت يعني نطق الجهاز. قد يلزم تثبيت الصوت الألماني.'),
      ]),color:mint),
      const SizedBox(height:12),panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[heading('2 · لاحظ'),Text(m.notice)])),
      const SizedBox(height:12),heading('3 · جرّب'),
      for(int i=0;i<m.checks.length;i++)
        Padding(padding:const EdgeInsets.only(top:8),child:panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Text(m.checks[i].question),
          for(int j=0;j<m.checks[i].options.length;j++)
            Padding(padding:const EdgeInsets.only(top:5),child:OutlinedButton(
              key:ValueKey('lina-$i-$j'),
              onPressed:saving?null:()=>setState((){selected[i]=j;result='';}),
              style:OutlinedButton.styleFrom(backgroundColor:selected[i]==j?(auroraNight(context)?const Color(0xff493869):mint):Theme.of(context).colorScheme.surface),
              child:german(m.checks[i].options[j]),
            )),
          if(selected.containsKey(i))Text('${selected[i]==m.checks[i].correct?'صحيح.':'حاول مرة أخرى. '}${m.checks[i].why}'),
        ]))),
      const SizedBox(height:12),panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        heading('4 · تصرّف'),Text(m.task),
        OutlinedButton(onPressed:()=>setState(()=>reveal=!reveal),child:Text(reveal?'أخفِ النموذج':'اعرض نموذج لينا')),
        if(reveal)...[
          german(m.model),Text(m.translation),
          Row(children:[Expanded(child:const Text('استمع إلى النموذج')),referenceControl(m.model)]),
          OutlinedButton.icon(onPressed:()async{try{await referencePlayer.stop();}catch(_){}if(!context.mounted)return;await Navigator.push(context,MaterialPageRoute(builder:(_)=>VoiceReplayPage(model:m.model,translation:m.translation)));},icon:const Icon(Icons.mic_none),label:const Text('سجّل وقارن بنفسك')),
        ],
      ])),
      const SizedBox(height:12),panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        heading('5 · ثبّت'),caption('تُجدول المراجعة بعد اجتياز الفهم: بعد يوم، ثم 3 و7 و14 و30 يومًا. عند الخطأ يمكنك المحاولة من جديد.'),
        if(LinaReviewPlan.read(widget.l,m) case final plan?)caption('المراجعة: ${reviewDate(plan.due)}'),
        fullButton('احفظ نتيجة الفهم',selected.length==m.checks.length&&!saving?check:null),
        if(result.isNotEmpty)Text(result),
      ])),
    ]));
}

class LinaBridge extends StatefulWidget{
  const LinaBridge({super.key,required this.l,required this.modules});
  final Learning l;
  final List<LinaModule> modules;
  @override State<LinaBridge> createState()=>_LinaBridgeState();
}
class _LinaBridgeState extends State<LinaBridge>{
  final deck=<List<String>>[];
  final answers=<String>[];
  final pool=<String>[];
  final missed=<List<String>>[];
  int at=0,score=0;
  bool? correct;
  bool saving=false,failed=false;
  String get level=>widget.modules.first.level;
  @override void initState(){super.initState();start();}
  void start(){
    deck.clear();missed.clear();at=0;score=0;failed=false;
    for(final m in widget.modules){
      final index=widget.l.prefs.getInt('bridge.next.${m.id}')??0;
      deck.add(m.examples[index%m.examples.length]);
    }
    prepare();
  }
  void prepare(){
    correct=null;answers.clear();pool.clear();
    if(at==deck.length)return;
    pool.addAll(deck[at].first.split(' '));
    pool.shuffle();
    if(pool.length>1&&pool.join(' ')==deck[at].first)pool.add(pool.removeAt(0));
  }
  Future<void> check()async{
    if(saving||correct!=null||pool.isNotEmpty)return;
    final item=deck[at];
    final ok=answers.join(' ')==item.first;
    setState((){
      correct=ok;saving=true;
      if(at<widget.modules.length){
        if(ok){score++;}else{deck.add(item);missed.add(item);}
      }
    });
    try{
      final prefs=widget.l.prefs;
      if(ok&&at<widget.modules.length){
        final key='bridge.next.${widget.modules[at].id}';
        if(!await prefs.setInt(key,(prefs.getInt(key)??0)+1))failed=true;
      }
      if(at+1==deck.length&&score>(prefs.getInt('bridge.best.$level')??0)){
        if(!await prefs.setInt('bridge.best.$level',score))failed=true;
      }
    }catch(_){failed=true;}
    finally{if(mounted)setState(()=>saving=false);}
  }
  @override Widget build(BuildContext context){
    final done=at==deck.length;
    return Scaffold(appBar:AppBar(title:Text('تحدّي الاسترجاع · $level')),body:GlassBackdrop(child:SafeArea(child:ListView(padding:const EdgeInsets.all(18),children:[
      if(done)...[
        heading('من المحاولة الأولى · $score من ${widget.modules.length}'),
        if(missed.isEmpty)const Text('أحسنت! جرّب جملًا جديدة.')else caption('راجع الجمل التالية قبل الجولة القادمة'),
        for(final item in missed)ListTile(title:german(item.first),subtitle:Text(item.last),trailing:IconButton(icon:const Icon(Icons.volume_up),onPressed:()=>speak(context,item.first,slow:true))),
        fullButton('جولة أخرى',()=>setState(start)),
      ]else...[
        progress(at/deck.length),const SizedBox(height:14),
        caption(at<widget.modules.length?'رتّب الكلمات كما وردت في الدرس':'محاولة ثانية دون تغيير النتيجة'),
        heading(deck[at].last),const SizedBox(height:14),
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          german(answers.isEmpty?'…':answers.join(' ')),
          if(correct==null)TextButton(onPressed:answers.isEmpty?null:()=>setState(()=>pool.add(answers.removeLast())),child:const Text('تراجع عن آخر كلمة')),
        ])),
        const SizedBox(height:12),
        if(correct==null)...[
          Directionality(textDirection:TextDirection.ltr,child:Wrap(spacing:8,runSpacing:6,children:[
            for(int i=0;i<pool.length;i++)ActionChip(label:Text(pool[i]),onPressed:()=>setState(()=>answers.add(pool.removeAt(i)))),
          ])),
          const SizedBox(height:14),fullButton('تحقّق',pool.isEmpty?check:null),
        ]else...[
          heading(correct!?'ترتيب مطابق':'قارن ترتيبك بنموذج الدرس'),
          german(deck[at].first),
          TextButton.icon(onPressed:()=>speak(context,deck[at].first,slow:true),icon:const Icon(Icons.volume_up),label:const Text('اسمع وردّد')),
          fullButton(at+1==deck.length?'النتيجة':'تابع',saving?null:()=>setState((){at++;prepare();})),
        ],
      ],
      if(failed)caption('تعذّر حفظ بعض النتائج على الجهاز.'),
    ]))));
  }
}
