part of 'main.dart';

/// Pilot of the core teaching method. Each stage models one pattern, then
/// asks the learner to transfer it to a new context before moving forward.
/// The existing assessed exercises and their IDs remain unchanged.
class LinaMicroStep {
  const LinaMicroStep(this.title,this.rule,this.example,this.translation,this.prompt,this.answer,this.why,{this.options=const [],this.aliases=const [],this.tokens=const []});
  final String title,rule,example,translation,prompt,answer,why;
  final List<String> options,aliases,tokens;
  bool needsWritingModel(String value)=>options.isEmpty&&tokens.isEmpty&&accepts(value)&&![answer,...aliases].any((a)=>a.trim().replaceAll(RegExp(r'\s+'),' ')==value.trim().replaceAll(RegExp(r'\s+'),' '));
  bool accepts(String value)=>[answer,...aliases].any((a){
    final target=Exercise.normalize(a);
    final pattern=RegExp.escape(target).replaceAll('ä','(?:ä|ae)').replaceAll('ö','(?:ö|oe)').replaceAll('ü','(?:ü|ue)').replaceAll('ß','(?:ß|ss)');
    return RegExp('^'+pattern+String.fromCharCode(36)).hasMatch(Exercise.normalize(value));
  });
}

const linaGuidedLessons=<String,List<LinaMicroStep>>{
  'greetings':[
    LinaMicroStep('١ · حيِّ الشخص','اختر التحية حسب الوقت: Guten Morgen صباحًا، Guten Tag نهارًا، Guten Abend مساءً.','Guten Morgen, Lina!','صباح الخير يا لينا!','وصلت إلى دورة اللغة مساءً. ماذا تقول؟','Guten Abend','Abend يعني المساء، أما Morgen فالصباح.',options:['Guten Morgen','Guten Abend','Gute Nacht']),
    LinaMicroStep('٢ · عرّف بنفسك','مع ich نستخدم heiße ثم الاسم، أو bin ثم الاسم. لا نجمع الفعلين.','Ich heiße Lina.','اسمي لينا.','اكتب بالألمانية: اسمي سامر (Samer).','Ich heiße Samer','heiße تأتي مع ich، واسم الشخص بعدها مباشرة.',aliases:['Ich bin Samer','Mein Name ist Samer']),
    LinaMicroStep('٣ · اسأل بطريقة مناسبة','مع صديق: Wie heißt du? ومع شخص تخاطبه رسميًا: Wie heißen Sie?','Wie heißt du?','ما اسمك؟ (غير رسمي)','أنت أمام موظفة استقبال لا تعرفها. اختر السؤال الرسمي.','Wie heißen Sie?','Sie الرسمية تأخذ heißen، وdu تأخذ heißt.',options:['Wie heißt du?','Wie heißen Sie?','Wer bin ich?']),
    LinaMicroStep('٤ · استخدم ما تعلّمته','ابدأ بتحية ثم عرّف بنفسك. جملة قصيرة صحيحة أفضل من ترجمة حرفية طويلة.','Hallo! Ich bin Sara.','مرحبًا! أنا سارة.','اكتب: مساء الخير! اسمي ليلى (Leila).','Guten Abend! Ich heiße Leila.','التحية للمساء هي Guten Abend، ثم Ich heiße أو Ich bin مع الاسم.',aliases:['Guten Abend! Ich bin Leila.','Guten Abend! Mein Name ist Leila.']),
    LinaMicroStep('٥ · ابنِ الجملة','رتّب الكلمات حسب النمط الذي تعلمته.','Ich bin Lina.','أنا لينا.','رتّب الكلمات لتقول: اسمي سارة','Ich heiße Sara.','الفعل heiße يأتي بعد ich، ثم الاسم.',tokens:['Sara.','heiße','Ich']),
  ],
  'cafe':[
    LinaMicroStep('١ · اطلب بأدب','Ich möchte تعني أودّ. ويمكن اختصار الطلب إلى اسم المشروب مع bitte.','Einen Kaffee, bitte.','قهوة من فضلك.','تريد شايًا. اختر الطلب المناسب.','Einen Tee, bitte.','Tee مذكّر. في الطلب نقول einen Tee؛ لا ein ولا eine.',options:['Einen Tee, bitte.','Ein Tee, bitte.','Eine Tee, bitte.']),
    LinaMicroStep('٢ · لاحظ أداة الاسم','der Kaffee وder Tee مذكران، فتأتي einen بعد möchte. das Wasser محايد فتأتي ein.','Ich möchte einen Kaffee.','أودّ قهوة.','أكمل بالكلمة الناقصة: Ich möchte ___ Wasser.','ein','Wasser محايد؛ أداة النكرة في المفعول به هنا ein.'),
    LinaMicroStep('٣ · حدّد رغبتك','mit = مع، ohne = من دون. إذا سألك النادل عن الحليب، يكفي أن تجيب بعبارة قصيرة مع bitte.','Mit Milch, bitte.','مع الحليب من فضلك.','أجب عن سؤال Mit Milch oder ohne Milch? أنت لا تريد الحليب.','Ohne Milch, bitte.','ohne تستبعد الحليب، وbitte تلطف الرد.',options:['Mit Milch, bitte.','Ohne Milch, bitte.','Zwei Milch, bitte.']),
    LinaMicroStep('٤ · اطلب مشروبًا جديدًا','اجمع المشروب والإضافة في طلب واحد.','Einen Kaffee ohne Milch, bitte.','قهوة من دون حليب، من فضلك.','اكتب: شايًا مع الحليب، من فضلك.','Einen Tee mit Milch, bitte.','Tee مذكّر في الطلب، لذا einen. استخدم mit لأنك تريد الحليب.',aliases:['Ich möchte einen Tee mit Milch, bitte.','Ich möchte einen Tee mit Milch.']),
    LinaMicroStep('٥ · ابنِ الجملة','رتّب الكلمات حسب النمط الذي تعلمته.','Ich möchte einen Kaffee.','أود قهوة.','رتّب الكلمات لتقول: أود شايًا','Ich möchte einen Tee.','möchte بعد ich، ثم المفعول به einen Tee.',tokens:['Tee.','möchte','einen','Ich']),
  ],
  'station':[
    LinaMicroStep('١ · اسأل عن المكان','Wo ist …? تسأل عن مكان ثابت. Bahnhof تعني محطة القطار، Zug تعني القطار.','Wo ist die Apotheke?','أين الصيدلية؟','اختر السؤال عن مكان محطة القطار.','Wo ist der Bahnhof?','Wo ist يطلب مكانًا، وBahnhof هو اسم المحطة. احفظه مع der.',options:['Wo ist der Bahnhof?','Wann fährt der Zug?','Wie viel kostet das?']),
    LinaMicroStep('٢ · اختر وجهتك','مع أسماء المدن نستخدم nach عند الذهاب إليها، وin عندما نصف مكان وجودنا.','Eine Fahrkarte nach Berlin, bitte.','تذكرة إلى برلين، من فضلك.','أكمل: Eine Fahrkarte ___ Hamburg, bitte.','nach','nach تعني إلى هنا، لأن هامبورغ وجهة السفر.'),
    LinaMicroStep('٣ · ذهاب أم عودة؟','einfach تعني ذهابًا فقط في سياق التذاكر، hin und zurück تعني ذهابًا وإيابًا.','Einfach, bitte.','ذهابًا فقط، من فضلك.','ستذهب اليوم وتعود غدًا. اختر نوع التذكرة.','Hin und zurück, bitte.','تحتاج رحلة عودة، لذلك اختر hin und zurück.',options:['Einfach, bitte.','Hin und zurück, bitte.','Hier, danke.']),
    LinaMicroStep('٤ · اطلب تذكرة بنفسك','اجمع التذكرة ووجهة السفر، وأضف bitte.','Eine Fahrkarte nach Hamburg, bitte.','تذكرة إلى هامبورغ، من فضلك.','اكتب: تذكرة إلى كولونيا (Köln)، من فضلك.','Eine Fahrkarte nach Köln, bitte.','Fahrkarte مؤنثة: eine. وتسبق nach اسم المدينة الوجهة.',aliases:['Ich möchte eine Fahrkarte nach Köln, bitte.','Ich möchte eine Fahrkarte nach Köln.']),
    LinaMicroStep('٥ · ابنِ الجملة','رتّب الكلمات حسب النمط الذي تعلمته.','Eine Fahrkarte nach Berlin, bitte.','تذكرة إلى برلين من فضلك.','رتّب الكلمات لتقول: تذكرة إلى هامبورغ من فضلك','Eine Fahrkarte nach Hamburg, bitte.','ابدأ بالتذكرة ثم nach والوجهة واختم بـ bitte.',tokens:['Hamburg,','Fahrkarte','bitte.','Eine','nach']),
  ],

  'introduce':[
    LinaMicroStep('١ · من أين أنت؟','Woher تسأل عن الأصل. نستخدم aus مع بلد المنشأ؛ مع ich نقول komme.','Ich komme aus Jordanien.','أنا من الأردن.','يسألك شخص Woher kommst du? وأنت من مصر (Ägypten). اختر الرد.','Ich komme aus Ägypten.','aus تحدد بلد المنشأ، بينما in تحدد مكان الإقامة.',options:['Ich wohne in Berlin.','Ich komme aus Ägypten.','Ich heiße Lina.']),
    LinaMicroStep('٢ · أين تسكن؟','Wo تسأل عن المكان. مع المدينة نستخدم wohnen in.','Ich wohne in Berlin.','أسكن في برلين.','أكمل: Ich ___ in Köln.','wohne','مع ich تنتهي صيغة wohnen بـ e.'),
    LinaMicroStep('٣ · افهم السؤال','Woher kommst du? يختلف عن Wo wohnst du? حتى إن كانت الإجابتان باسم مكان.','Wo wohnst du jetzt?','أين تسكن الآن؟','ما السؤال المناسب لمعرفة بلد المنشأ؟','Woher kommst du?','Woher تعني من أين.',options:['Wie heißt du?','Wo wohnst du?','Woher kommst du?']),
    LinaMicroStep('٤ · عرّف بنفسك','يمكن ربط جملتين بـ und دون تغيير ترتيب الفعل بعد الفاعل.','Ich komme aus Jordanien und wohne in Berlin.','أنا من الأردن وأسكن في برلين.','اكتب: أنا من سوريا (Syrien) وأسكن في هامبورغ (Hamburg).','Ich komme aus Syrien und wohne in Hamburg.','aus للأصل وin للسكن، ويمكن تكرار ich بعد und.',aliases:['Ich komme aus Syrien und ich wohne in Hamburg.','Ich komme aus Syrien. Ich wohne in Hamburg.']),
    LinaMicroStep('٥ · ابنِ الجملة','رتّب الكلمات حسب النمط الذي تعلمته.','Ich wohne in Berlin.','أسكن في برلين.','رتّب الكلمات لتقول: أسكن في كولونيا','Ich wohne in Köln.','ضع wohne بعد ich وin قبل المدينة.',tokens:['Köln.','wohne','Ich','in']),
  ],
  'family':[
    LinaMicroStep('١ · قدّم شخصًا','مع الاسم المذكر في جملة Das ist نستخدم mein: mein Vater وmein Bruder.','Das ist mein Vater.','هذا أبي.','اختر عبارة: هذا أخي.','Das ist mein Bruder.','Bruder اسم مذكر ومعه mein هنا.',options:['Das ist meine Mutter.','Das ist mein Bruder.','Das ist meine Schwester.']),
    LinaMicroStep('٢ · المؤنث','مع الاسم المؤنث في جملة التعريف نستخدم meine، مثل meine Mutter.','Das ist meine Schwester.','هذه أختي.','أكمل: Das ist ___ Mutter.','meine','Mutter مؤنثة، لذلك meine.'),
    LinaMicroStep('٣ · اسأل عن الإخوة','Hast du Geschwister? تعني هل لديك إخوة أو أخوات؟','Ja, ich habe eine Schwester.','نعم، لدي أخت.','ليس لديك إخوة أو أخوات. اختر الرد.','Nein, ich habe keine Geschwister.','keine تنفي وجود الإخوة في هذا السياق.',options:['Ja, ich habe eine Schwester.','Nein, ich habe keine Geschwister.','Ich wohne in Berlin.']),
    LinaMicroStep('٤ · قدّم عائلتك','مع haben نقول einen Bruder للمذكر وeine Schwester للمؤنث.','Ich habe einen Bruder.','لدي أخ.','اكتب: لدي أخ وأخت.','Ich habe einen Bruder und eine Schwester.','Bruder مذكر في المفعول به: einen. Schwester مؤنثة: eine.',aliases:['Ich habe eine Schwester und einen Bruder.']),
    LinaMicroStep('٥ · ابنِ الجملة','رتّب الكلمات حسب النمط الذي تعلمته.','Das ist mein Vater.','هذا أبي.','رتّب الكلمات لتقول: هذه أمي','Das ist meine Mutter.','Das ist ثم meine Mutter.',tokens:['Mutter.','Das','meine','ist']),
  ],
  'numbers':[
    LinaMicroStep('١ · اسأل عن السعر','Wie viel kostet das? تعني كم يكلف هذا؟','Das kostet fünf Euro.','هذا يكلف خمسة يورو.','سعر الدفتر عشرة يورو. اختر الرد.','Das kostet zehn Euro.','zehn عشرة وzwei اثنان وzwanzig عشرون.',options:['Das kostet zwei Euro.','Das kostet zehn Euro.','Das kostet zwanzig Euro.']),
    LinaMicroStep('٢ · اكتب العدد','احفظ zehn = عشرة وelf = أحد عشر وzwölf = اثنا عشر.','Das kostet zwölf Euro.','هذا يكلف اثني عشر يورو.','اكتب العدد أحد عشر بالألمانية.','elf','elf هو العدد 11.'),
    LinaMicroStep('٣ · العشرات والآحاد','في 24 نقول vier-und-zwanzig: الآحاد ثم und ثم العشرات. وتكتب كلمة واحدة.','vierundzwanzig','أربعة وعشرون','اختر العدد 42.','zweiundvierzig','zwei = اثنان، vierzig = أربعون.',options:['vierundzwanzig','zweiundvierzig','vierzehn']),
    LinaMicroStep('٤ · استخدم السعر','مع Das يأتي kostet ثم المبلغ ثم Euro.','Das kostet fünfzehn Euro.','هذا يكلف خمسة عشر يورو.','اكتب: هذا يكلف أربعة وعشرين يورو.','Das kostet vierundzwanzig Euro.','24 = vierundzwanzig. Euro اسم يُكتب بحرف كبير.',aliases:['Das kostet 24 Euro.']),
    LinaMicroStep('٥ · ابنِ الجملة','رتّب الكلمات حسب النمط الذي تعلمته.','Das kostet fünf Euro.','هذا يكلف خمسة يورو.','رتّب الكلمات لتقول: هذا يكلف عشرة يورو','Das kostet zehn Euro.','الفعل kostet في الموقع الثاني، ثم السعر.',tokens:['Euro.','zehn','Das','kostet']),
  ],


  'time':[
    LinaMicroStep('١ · الساعة الآن','نسأل Wie spät ist es? ونجيب Es ist … Uhr.','Es ist neun Uhr.','الساعة التاسعة.','الساعة العاشرة الآن. اختر الجملة.','Es ist zehn Uhr.','zehn عشرة، وEs ist تُستخدم لوصف الوقت الآن.',options:['Es ist zehn Uhr.','Um neun Uhr.','Es ist zwei Uhr.']),
    LinaMicroStep('٢ · وقت الموعد','عند تحديد موعد استخدم um قبل الساعة.','Ich komme um acht Uhr.','سآتي الساعة الثامنة.','أكمل: Ich komme ___ zehn Uhr.','um','um تسبق الوقت المحدد للموعد.'),
    LinaMicroStep('٣ · نصف الساعة','halb neun تعني الثامنة والنصف: نصف الطريق نحو الساعة التاسعة.','Es ist halb neun.','الساعة الثامنة والنصف.','كيف تقول الساعة السابعة والنصف؟','Es ist halb acht.','نذكر الساعة التالية بعد halb، وهنا هي الثامنة.',options:['Es ist halb sieben.','Es ist halb acht.','Es ist acht Uhr.']),
    LinaMicroStep('٤ · اتفق على موعد','يمكن أن تبدأ بالفاعل أو بالوقت، مع بقاء الفعل المصرف ثاني عنصر في الجملة.','Ich komme um halb neun.','سآتي الثامنة والنصف.','اكتب: سآتي الساعة السادسة.','Ich komme um sechs Uhr.','um تحدد وقت الوصول وsechs تعني ستة.',aliases:['Um sechs Uhr komme ich.']),
    LinaMicroStep('٥ · ابنِ الجملة','رتّب الكلمات حسب النمط الذي تعلمته.','Ich komme um acht Uhr.','سآتي الساعة الثامنة.','رتّب الكلمات لتقول: سآتي الساعة التاسعة','Ich komme um neun Uhr.','Ich komme ثم um neun Uhr لتحديد ساعة الوصول.',tokens:['Uhr.','komme','neun','Ich','um']),
  ],
  'food':[
    LinaMicroStep('١ · اطلب الطعام','بعد möchte نستخدم eine مع الاسم المؤنث، مثل die Suppe، وein مع المحايد مثل das Brot.','Ich möchte eine Suppe.','أودّ حساءً.','تريد خبزًا. اختر الطلب المناسب.','Ich möchte ein Brot.','Brot اسم محايد، فتأتي ein في هذا الطلب.',options:['Ich möchte eine Suppe.','Ich möchte einen Kaffee.','Ich möchte ein Brot.']),
    LinaMicroStep('٢ · اطلب بأدب','bitte تجعل الطلب ألطف، ويمكن وضعها في آخر العبارة.','Ein Brot, bitte.','رغيف خبز من فضلك.','أكمل: Eine Suppe, ___.','bitte','نضيف bitte عند الطلب المهذب.'),
    LinaMicroStep('٣ · اقبل أو ارفض','Ja, gern تعني نعم بكل سرور، وNein, danke تعني لا شكرًا.','Ja, gern.','نعم، بكل سرور.','يعرض عليك النادل خبزًا إضافيًا وأنت لا تريده. ماذا تقول؟','Nein, danke.','الرفض المهذب يبدأ بـ Nein.',options:['Nein, danke.','Ja, gern.','Guten Morgen.']),
    LinaMicroStep('٤ · ادفع الحساب','Die Rechnung تعني الحساب. Die Speisekarte تعني قائمة الطعام.','Die Speisekarte, bitte.','قائمة الطعام من فضلك.','اكتب بالألمانية: الحساب من فضلك.','Die Rechnung, bitte.','Rechnung مؤنثة ونستخدم die هنا لطلب الحساب المعروف.',aliases:['Die Rechnung bitte.','Ich möchte die Rechnung, bitte.','Ich möchte bitte die Rechnung.']),
    LinaMicroStep('٥ · ابنِ الجملة','رتّب الكلمات حسب النمط الذي تعلمته.','Ich möchte eine Suppe.','أود حساءً.','رتّب الكلمات لتقول: أود خبزًا','Ich möchte ein Brot.','Brot محايد: ein Brot بعد möchte.',tokens:['Brot.','möchte','Ich','ein']),
  ],
  'shopping':[
    LinaMicroStep('١ · اسأل عن المقاس','في السؤال بنعم أو لا نضع الفعل المصرف أولًا. Haben Sie …? سؤال رسمي عن التوفر.','Haben Sie die Jacke in Größe M?','هل تتوفر السترة بمقاس M؟','تبحث عن السترة بمقاس L. اختر السؤال.','Haben Sie die Jacke in Größe L?','غيّر المقاس إلى L، وابدأ بـ Haben Sie.',options:['Die Jacke ist teuer.','Haben Sie die Jacke in Größe L?','Ich habe die Jacke in Größe M.']),
    LinaMicroStep('٢ · صف السعر','teuer تعني غاليًا وgünstig تعني معتدل الثمن. بعد ist لا نضيف نهاية صفة هنا.','Die Jacke ist teuer.','السترة غالية.','أكمل: Die Jacke ist ___. (معتدلة الثمن)','günstig','günstig وصف للسعر المناسب في هذا السياق.'),
    LinaMicroStep('٣ · اطلب الإذن','Kann ich …? تعني هل يمكنني؟ ومع kann يأتي مصدر الفعل في نهاية السؤال.','Kann ich die Jacke anprobieren?','هل يمكنني تجربة السترة؟','أي فعل يعني تجربة قطعة ملابس؟','anprobieren','anprobieren للتجربة قبل الشراء، وzurückgeben للإرجاع.',options:['zurückgeben','anprobieren','wohnen']),
    LinaMicroStep('٤ · جرّب قطعة أخرى','die Hose تعني البنطال. في السؤال Kann ich …? يبقى المصدر آخر الجملة.','Kann ich die Jacke anprobieren?','هل يمكنني تجربة السترة؟','اكتب: هل يمكنني تجربة البنطال؟','Kann ich die Hose anprobieren?','Kann أولًا ثم ich، ثم القطعة، والمصدر anprobieren أخيرًا.',aliases:['Kann ich bitte die Hose anprobieren?','Kann ich die Hose bitte anprobieren?']),
    LinaMicroStep('٥ · ابنِ الجملة','رتّب الكلمات حسب النمط الذي تعلمته.','Kann ich die Jacke anprobieren?','هل يمكنني تجربة السترة؟','رتّب الكلمات لتقول: هل يمكنني تجربة البنطال؟','Kann ich die Hose anprobieren?','Kann أولًا والمصدر anprobieren آخرًا.',tokens:['Hose','Kann','anprobieren?','die','ich']),
  ],
  'directions':[
    LinaMicroStep('١ · افهم الاتجاه','links يسار، rechts يمين، geradeaus إلى الأمام مباشرة.','Gehen Sie nach links.','اذهب إلى اليسار.','تريد أن تطلب من شخص الاتجاه إلى اليمين. اختر الجملة.','Gehen Sie nach rechts.','rechts تعني اليمين.',options:['Gehen Sie geradeaus.','Gehen Sie nach links.','Gehen Sie nach rechts.']),
    LinaMicroStep('٢ · حدّد نقطة الطريق','bis zur Ampel تعني حتى إشارة المرور. zur اختصار zu der مع الاسم المؤنث.','Gehen Sie bis zur Apotheke.','اذهب حتى الصيدلية.','أكمل: Gehen Sie bis zur ___. (إشارة المرور)','Ampel','die Ampel تعني إشارة المرور.'),
    LinaMicroStep('٣ · انعطف','abbiegen فعل منفصل: Biegen Sie rechts ab. في الأمر الرسمي يأتي Sie بعد الفعل.','Biegen Sie links ab.','انعطف يسارًا.','اختر أمر الانعطاف يمينًا.','Biegen Sie rechts ab.','يأتي ab في نهاية الأمر، وrechts تعني يمينًا.',options:['Biegen Sie links ab.','Biegen Sie rechts ab.','Wo ist die Ampel?']),
    LinaMicroStep('٤ · اربط خطوتين','dann تعني ثم. مع الأمرين نستطيع الربط بـ und dann.','Gehen Sie geradeaus und biegen Sie dann rechts ab.','اذهب مستقيمًا ثم انعطف يمينًا.','اكتب: اذهب مستقيمًا ثم انعطف يسارًا.','Gehen Sie geradeaus und biegen Sie dann links ab.','نغيّر الاتجاه إلى links مع إبقاء ab في النهاية.',aliases:['Gehen Sie geradeaus. Biegen Sie dann links ab.','Gehen Sie geradeaus und dann nach links.']),
    LinaMicroStep('٥ · ابنِ الجملة','رتّب الكلمات حسب النمط الذي تعلمته.','Biegen Sie links ab.','انعطف يسارًا.','رتّب الكلمات لتقول: انعطف يمينًا','Biegen Sie rechts ab.','الفعل المنفصل: Biegen ثم Sie ثم الاتجاه ثم ab.',tokens:['ab.','Sie','rechts','Biegen']),
  ],
  'routine':[
    LinaMicroStep('١ · ابدأ يومك','aufstehen يعني ينهض. مع ich نقول stehe … auf. الجزء المنفصل في النهاية.','Ich stehe um sieben Uhr auf.','أنهض الساعة السابعة.','تنهض الساعة السادسة. اختر الجملة.','Ich stehe um sechs Uhr auf.','sechs تعني السادسة؛ الجزء auf يبقى في النهاية.',options:['Ich schlafe um sechs Uhr.','Ich stehe um sechs Uhr auf.','Ich stehe um sieben Uhr auf.']),
    LinaMicroStep('٢ · الفعل في الموقع الثاني','إذا بدأت الجملة بوقت، يأتي الفعل المصرف بعده مباشرة ثم الفاعل.','Heute arbeite ich zu Hause.','اليوم أعمل في المنزل.','أكمل: Heute ___ ich Deutsch. (أتعلم)','lerne','Heute في الموقع الأول، وlerne في الموقع الثاني.'),
    LinaMicroStep('٣ · رتب أحداثك','dann ثم، morgens صباحًا عادةً، abends مساءً عادةً.','Ich frühstücke. Dann arbeite ich.','أتناول الفطور ثم أعمل.','اختر الجملة التي تعني أنني أتناول الفطور صباحًا.','Morgens frühstücke ich.','morgens تصف عادة صباحية، والفعل يأتي بعدها.',options:['Abends schlafe ich.','Morgens frühstücke ich.','Heute arbeite ich.']),
    LinaMicroStep('٤ · تكلم عن روتينك','ابدأ بوقت النهوض ثم ضع stehe وبعده ich، وأخيرًا auf.','Um sieben Uhr stehe ich auf.','في السابعة أنهض.','ابدأ بالوقت واكتب: في الثامنة أنهض.','Um acht Uhr stehe ich auf.','عبارة Um acht Uhr عنصر واحد، وبعدها stehe ثم ich ثم auf.'),
    LinaMicroStep('٥ · ابنِ الجملة','رتّب الكلمات حسب النمط الذي تعلمته.','Um sieben Uhr stehe ich auf.','في السابعة أنهض.','رتّب الكلمات لتقول: في الثامنة أنهض','Um acht Uhr stehe ich auf.','الوقت في البداية، stehe ثاني عنصر، ثم ich، وauf في النهاية.',tokens:['auf.','stehe','Uhr','ich','Um','acht']),
  ],
  'work':[
    LinaMicroStep('١ · اذكر المهنة','بعد sein نذكر المهنة غالبًا دون أداة: Ich bin Lehrer أو Ich bin Lehrerin.','Ich bin Lehrerin.','أنا معلمة.','أنت تتحدث بصفة رجل مهندس (Ingenieur). اختر الجملة.','Ich bin Ingenieur.','نستخدم bin مع ich، واسم المهنة هنا دون أداة.',options:['Ich arbeite in Berlin.','Ich bin Ingenieur.','Ich bin Lehrerin.']),
    LinaMicroStep('٢ · اذكر مكان العمل','arbeiten تعني يعمل. نقول ich arbeite، ثم in مع المدينة.','Ich arbeite in Berlin.','أعمل في برلين.','أكمل: Ich ___ in Hamburg. (أعمل)','arbeite','صيغة arbeiten مع ich هي arbeite.'),
    LinaMicroStep('٣ · افهم السؤال','Was machst du beruflich? يسأل عن المهنة. Wo arbeitest du? يسأل عن مكان العمل.','Was machst du beruflich?','ما مهنتك؟','أي سؤال تسأله لمعرفة مكان العمل؟','Wo arbeitest du?','Wo تسأل عن المكان.',options:['Wie heißt du?','Wo arbeitest du?','Was machst du beruflich?']),
    LinaMicroStep('٤ · قدم معلومتين','اربط جملتين بـ und. مع ich نقول arbeite وlerne.','Ich arbeite in Berlin und lerne Deutsch.','أعمل في برلين وأتعلم الألمانية.','اكتب: أعمل في كولونيا وأتعلم الألمانية.','Ich arbeite in Köln und lerne Deutsch.','in قبل مدينة العمل وlerne بعد und، ويمكن تكرار ich.',aliases:['Ich arbeite in Köln und ich lerne Deutsch.','Ich arbeite in Köln. Ich lerne Deutsch.']),
    LinaMicroStep('٥ · ابنِ الجملة','رتّب الكلمات حسب النمط الذي تعلمته.','Ich arbeite in Berlin.','أعمل في برلين.','رتّب الكلمات لتقول: أعمل في هامبورغ','Ich arbeite in Hamburg.','arbeite بعد ich وin قبل المدينة.',tokens:['Hamburg.','in','Ich','arbeite']),
  ],
  'health':[
    LinaMicroStep('١ · صف الأعراض','Ich habe … تصف أعراضًا، مثل Fieber الحمى وKopfschmerzen الصداع.','Ich habe Fieber.','لدي حمى.','تشكو من الصداع. اختر العبارة.','Ich habe Kopfschmerzen.','Kopfschmerzen تعني الصداع، وhabe تأتي مع ich.',options:['Ich habe Fieber.','Ich habe Kopfschmerzen.','Ich brauche Wasser.']),
    LinaMicroStep('٢ · منذ متى؟','seit تربط نقطة بداية بالحاضر. منذ أمس = seit gestern.','Ich habe seit gestern Fieber.','لدي حمى منذ أمس.','أكمل: Ich habe ___ gestern Kopfschmerzen.','seit','seit تعني منذ وتلائم الحالة المستمرة.'),
    LinaMicroStep('٣ · انْفِ عرضًا','مع الاسم غير المعدود Fieber نستعمل kein في هذا السياق.','Ich habe kein Fieber.','ليست لدي حمى.','الطبيب يسأل Haben Sie auch Fieber? وأنت لا تعاني حمى. اختر الرد.','Nein, ich habe kein Fieber.','kein Fieber نفي لوجود الحمى.',options:['Ja, ich habe Fieber.','Nein, ich habe kein Fieber.','Seit gestern.']),
    LinaMicroStep('٤ · اشرح حالتك','اجمع العرض مع وقت بدايته، واستعمل المضارع مع seit للحالة المستمرة.','Ich habe seit gestern Kopfschmerzen.','لدي صداع منذ أمس.','اكتب: لدي حمى منذ أمس.','Ich habe seit gestern Fieber.','seit gestern تعني منذ أمس، ويمكن تقديمها مع بقاء الفعل ثانيًا.',aliases:['Seit gestern habe ich Fieber.','Ich habe Fieber seit gestern.']),
    LinaMicroStep('٥ · ابنِ الجملة','رتّب الكلمات حسب النمط الذي تعلمته.','Ich habe seit gestern Fieber.','لدي حمى منذ أمس.','رتّب الكلمات لتقول: لدي صداع منذ أمس','Ich habe seit gestern Kopfschmerzen.','habe بعد ich، ثم seit gestern ثم العرض.',tokens:['Kopfschmerzen.','gestern','Ich','seit','habe']),
  ],

  'academy-lesson-3':[
    LinaMicroStep('١ · احكِ عما فعلت أمس','في الماضي القريب Perfekt نستخدم غالبًا haben مع فعل مثل lernen. يأتي gelernt في آخر الجملة الخبرية.','Ich habe gestern Deutsch gelernt.','درست الألمانية أمس.','أنت عملت أمس. اختر الجملة.','Ich habe gestern gearbeitet.','arbeiten يأخذ haben هنا؛ gearbeitet في آخر الجملة.',options:['Ich bin gestern gearbeitet.','Ich habe gestern gearbeitet.','Ich habe gestern arbeiten.']),
    LinaMicroStep('٢ · الانتقال من مكان إلى آخر','مع gehen وfahren عند التعبير عن الانتقال نستخدم sein.','Wir sind nach Berlin gefahren.','ذهبنا إلى برلين.','أكمل: Ich ___ nach Hause gegangen.','bin','gehen يدل هنا على الانتقال؛ مع ich نستخدم bin.'),
    LinaMicroStep('٣ · الأفعال المنفصلة','في anrufen يأتي ge بين an وrufen: angerufen.','Ich habe meinen Bruder angerufen.','اتصلت بأخي.','اختر جملة: تسوّقت أمس.','Ich habe gestern eingekauft.','einkaufen يصبح eingekauft في Perfekt.',options:['Ich habe gestern geeinkauft.','Ich habe gestern einkaufen.','Ich habe gestern eingekauft.']),
    LinaMicroStep('٤ · صف رحلة قصيرة','ضع الفعل المساعد المصرف بعد الفاعل، واسم المفعول في النهاية.','Ich bin mit dem Bus gefahren.','ذهبت بالحافلة.','اكتب: ذهبنا بالقطار. (mit dem Zug)','Wir sind mit dem Zug gefahren.','مع wir نقول sind، وgefahren في النهاية.',aliases:['Mit dem Zug sind wir gefahren.']),
    LinaMicroStep('٥ · رتّب الجملة','إذا بدأنا بظرف زمني يبقى الفعل المساعد ثاني عنصر.','Gestern habe ich Deutsch gelernt.','أمس درست الألمانية.','رتب: أمس اتصلت بلينا.','Gestern habe ich Lina angerufen.','Gestern ثم habe ثم ich، وangerufen أخيرًا.',tokens:['Lina','habe','angerufen.','Gestern','ich']),
  ],
  'academy-lesson-4':[
    LinaMicroStep('١ · اذكر السبب','weil تعني لأن؛ يأتي الفعل المصرف في نهاية الجملة التابعة.','Ich bleibe zu Hause, weil ich krank bin.','أبقى في المنزل لأنني مريض.','اختر: سآتي لاحقًا لأنني أعمل.','Ich komme später, weil ich arbeite.','arbeite في نهاية جملة weil.',options:['Ich komme später, weil ich arbeite.','Ich komme später, weil arbeite ich.','Ich komme später, weil ich arbeiten.']),
    LinaMicroStep('٢ · اذكر النتيجة','deshalb تعني لذلك؛ إذا بدأت بها الجملة الرئيسية يأتي الفعل المصرف بعدها.','Ich bin krank. Deshalb bleibe ich zu Hause.','أنا مريض. لذلك أبقى في المنزل.','أكمل: Ich habe heute keine Zeit. Deshalb ___ ich morgen. (komme)','komme','deshalb في الموضع الأول، komme في الثاني.'),
    LinaMicroStep('٣ · اطلب موعدًا بديلًا','Könnten wir …? صيغة مهذبة لاقتراح موعد جديد.','Könnten wir den Termin verschieben?','هل يمكننا نقل الموعد؟','اختر اقتراح لقاء يوم الجمعة.','Könnten wir uns am Freitag treffen?','könnten للتلطيف وtreffen في النهاية.',options:['Wir müssen uns am Freitag treffen.','Könnten wir uns am Freitag treffen?','Ich war am Freitag dort.']),
    LinaMicroStep('٤ · اعتذر واشرح','مع الفعل المساعد Modalverb في جملة weil يأتي المصدر قبل الفعل المصرف.','Ich kann nicht kommen, weil ich lernen muss.','لا أستطيع الحضور لأن علي الدراسة.','اكتب: لا أستطيع الحضور لأن علي العمل.','Ich kann nicht kommen, weil ich arbeiten muss.','arbeiten قبل muss في الجملة التابعة.'),
    LinaMicroStep('٥ · ابنِ النتيجة','ابدأ بـ Deshalb ثم الفعل.','Deshalb komme ich morgen.','لذلك سآتي غدًا.','رتّب: لذلك سأتصل غدًا.','Deshalb rufe ich morgen an.','rufe ثاني عنصر، والبادئة an في النهاية.',tokens:['morgen','rufe','an.','Deshalb','ich']),
  ],
  'academy-lesson-14':[
    LinaMicroStep('١ · صف العطل','funktionieren تعني يعمل. نضيف nicht لنفي عمل الجهاز في هذا السياق.','Die Heizung funktioniert nicht.','التدفئة لا تعمل.','اختر: الثلاجة لا تعمل. (der Kühlschrank)','Der Kühlschrank funktioniert nicht.','Kühlschrank مذكر؛ funktioniert مع المفرد.',options:['Der Kühlschrank funktioniert nicht.','Der Kühlschrank funktioniert gut.','Die Heizung funktioniert nicht.']),
    LinaMicroStep('٢ · منذ متى؟','seit مع الداتيف تصف مدة مستمرة. مع zwei Tagen نضيف n لجمع Tage.','Seit zwei Tagen funktioniert die Heizung nicht.','التدفئة لا تعمل منذ يومين.','أكمل: Seit drei ___ funktioniert das Licht nicht. (Tage)','Tagen','seit يتطلب الداتيف، والجمع Tage يصبح Tagen.'),
    LinaMicroStep('٣ · اطلب المساعدة','Könnten Sie …? طلب رسمي مهذب؛ المصدر في آخر السؤال.','Könnten Sie einen Techniker schicken?','هل يمكنكم إرسال فني؟','اختر طلب إصلاح التدفئة.','Könnten Sie die Heizung reparieren?','reparieren مصدر في نهاية السؤال.',options:['Die Heizung ist neu.','Ich repariere die Heizung.','Könnten Sie die Heizung reparieren?']),
    LinaMicroStep('٤ · حدّد وقت وجودك','ab تعني ابتداءً من وقت معين.','Ich bin morgen ab neun Uhr zu Hause.','سأكون غدًا في المنزل ابتداءً من التاسعة.','اكتب: سأكون غدًا في المنزل ابتداءً من العاشرة.','Ich bin morgen ab zehn Uhr zu Hause.','ab تحدد بداية الوقت، وzu Hause تعني في المنزل.',aliases:['Morgen bin ich ab zehn Uhr zu Hause.']),
    LinaMicroStep('٥ · صف مدة العطل','إذا بدأت بـ Seit zwei Tagen، يأتي الفعل مباشرة بعدها.','Seit zwei Tagen funktioniert die Heizung nicht.','التدفئة لا تعمل منذ يومين.','رتب: الضوء لا يعمل منذ ثلاثة أيام.','Seit drei Tagen funktioniert das Licht nicht.','عبارة Seit drei Tagen عنصر واحد؛ funktioniert ثاني عنصر.',tokens:['Licht','drei','funktioniert','Seit','nicht.','Tagen','das']),
  ],
};

/// Lesson outcomes and contrastive reminders, independent of scoring.
const linaGuidedFocus=<String,List<String>>{
  'greetings':['أحيّي شخصًا بحسب الوقت وأعرّف بنفسي وأسأل عن اسمه.','Wie heißt du? / Wie heißen Sie?','du للمخاطبة غير الرسمية، وSie بحرف كبير للمخاطبة الرسمية. Gute Nacht للوداع قبل النوم، لا للتحية عند اللقاء مساءً.'],
  'cafe':['أطلب مشروبًا بأدب وأوضح رغبتي في الحليب.','der Tee → einen Tee; das Wasser → ein Wasser','بعد möchte، تتحول ein إلى einen مع الاسم المذكر المفرد فقط. احفظ الاسم مع أداته.'],
  'station':['أسأل عن محطة القطار وأطلب تذكرة إلى مدينة.','nach Berlin / in Berlin','nach مع وجهة مدينة، وin مع مكان وجودك. Bahnhof المحطة، وZug القطار.'],
  'introduce':['أقول من أين أتيت وأين أسكن.','Ich komme aus Jordanien. Ich wohne in Berlin.','aus للأصل، وin لمكان السكن. Woher تسأل عن المصدر وWo عن المكان.'],
  'family':['أقدم أفراد عائلتي وأتكلم عن إخوتي.','Das ist mein Bruder. Ich habe einen Bruder.','في التعريف mein Bruder؛ بعد habe يصبح المذكر المفرد einen Bruder. meine Schwester في التعريف وeine Schwester بعد habe.'],
  'numbers':['أقرأ أسعارًا وأكتب الأعداد البسيطة.','24 = vierundzwanzig; 42 = zweiundvierzig','في الأعداد من 21 إلى 99 التي تجمع الآحاد والعشرات، نذكر الآحاد أولًا ثم und ثم العشرات، ونكتبها كلمة واحدة.'],
  'time':['أخبر شخصًا بالوقت وأحدد موعدًا.','Es ist halb acht. / Ich komme um acht Uhr.','halb acht تعني 7:30، لا 8:30. نستخدم um عند تحديد وقت الموعد.'],
  'food':['أطلب الطعام وأطلب الحساب وأرفض عرضًا بأدب.','Die Speisekarte, bitte. / Die Rechnung, bitte.','Speisekarte قائمة الطعام، أما Rechnung فهي الحساب. استخدم Nein, danke للرفض المهذب.'],
  'shopping':['أسأل عن المقاس والسعر وأطلب تجربة الملابس.','Kann ich die Hose anprobieren?','في سؤال Kann ich يأتي المصدر anprobieren في نهاية الجملة، لا مباشرة بعد kann.'],
  'directions':['أعطي توجيهات بسيطة للوصول إلى مكان.','Biegen Sie rechts ab. / Gehen Sie geradeaus.','abbiegen فعل منفصل في هذا الأمر: Biegen Sie … ab. وgeradeaus تعني إلى الأمام مباشرة.'],
  'routine':['أصف يومي وأبدأ جملة بالوقت دون خطأ في ترتيب الفعل.','Ich stehe um acht Uhr auf. / Um acht Uhr stehe ich auf.','الفعل المصرف في الموضع الثاني في الجملة الخبرية الرئيسية؛ عبارة الوقت عنصر واحد، وauf في النهاية هنا.'],
  'work':['أعرّف بمهنتي ومكان عملي.','Ich bin Lehrer. / Ich arbeite in Berlin.','بعد bin نذكر المهنة عادة بلا أداة في التعريف البسيط، وin قبل مدينة العمل.'],
  'health':['أصف عرضًا وأقول متى بدأ وأنفي عرضًا آخر.','Ich habe seit gestern Fieber. / Ich habe kein Fieber.','مع seit والحالة المستمرة حتى الآن نستخدم المضارع في هذا المثال. kein Fieber ينفي وجود الحمى.'],
  'academy-lesson-3':['أروي ما فعلته أمس وأميز haben وsein في الماضي.','Ich habe gelernt. / Ich bin gegangen.','مع أفعال الانتقال مثل gehen نستخدم sein هنا؛ مع lernen نستخدم haben. الفعل المساعد مصرف وPartizip II في النهاية.'],
  'academy-lesson-4':['أشرح سبب عدم الحضور وأقترح موعدًا بديلًا بأدب.','weil ich arbeite / deshalb komme ich später','weil تربط السبب وتؤخر الفعل المصرف؛ deshalb تربط النتيجة ويأتي الفعل بعدها إذا بدأت بها الجملة.'],
  'academy-lesson-14':['أصف عطلًا في المنزل وأحدد مدته وأطلب إصلاحه.','Seit zwei Tagen / ab zehn Uhr','seit للمدة المستمرة وab لوقت البداية. استخدم Könnten Sie لطلب المساعدة بأدب.'],
};

String linaGuidedProgressKey(Unit u)=>'studio.lina.guided.v1.${u.id}';
int linaGuidedStage(Learning l,Unit u){
  final length=linaGuidedLessons[u.id]?.length??0;
  final saved=l.prefs.getInt(linaGuidedProgressKey(u))??0;
  return saved>=0&&saved<length?saved:0;
}

class LinaGuidedPage extends StatefulWidget {
  const LinaGuidedPage({super.key,required this.l,required this.unit});
  final Learning l;
  final Unit unit;
  @override State<LinaGuidedPage> createState()=>_LinaGuidedPageState();
}
class _LinaGuidedPageState extends State<LinaGuidedPage>{
  final input=TextEditingController();
  late int at=linaGuidedStage(widget.l,widget.unit);
  bool practice=false,checked=false,right=false,showModel=false,saving=false;
  String saveError='';
  String selected='';
  final order=<int>[];
  List<LinaMicroStep> get steps=>linaGuidedLessons[widget.unit.id]!;
  LinaMicroStep get step=>steps[at];
  String get answer=>step.tokens.isNotEmpty?order.map((i)=>step.tokens[i]).join(' '):step.options.isEmpty?input.text:selected;
  bool get ready=>step.tokens.isNotEmpty?order.length==step.tokens.length:answer.trim().isNotEmpty;
  @override void dispose(){input.dispose();super.dispose();}
  void retry()=>setState((){checked=false;right=false;showModel=false;input.clear();selected='';order.clear();});
  Future<void> openReference(BuildContext context)async{
    final before=widget.l.attempted;
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>BriefPage(l:widget.l,unit:widget.unit)));
    if(mounted&&(widget.l.attempted!=before||widget.l.draft(widget.unit)!=null))Navigator.pop(context);
  }
  Future<void> finish()async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>ExercisePage(l:widget.l,unit:widget.unit,
      items:List.generate(widget.unit.steps.length,(i)=>QuestionRef(widget.unit,i)))));
    if(mounted)Navigator.pop(context);
  }
  Future<void> next()async{
    if(saving)return;
    if(!practice){setState(()=>practice=true);return;}
    if(!checked){
      FocusScope.of(context).unfocus();
      setState((){checked=true;right=step.accepts(answer);});return;
    }
    if(!right){retry();return;}
    if(at+1==steps.length){await finish();return;}
    setState((){saving=true;saveError='';});
    try{
      if(!await widget.l.prefs.setInt(linaGuidedProgressKey(widget.unit),at+1))throw StateError('save failed');
    }catch(_){
      if(mounted)setState((){saving=false;saveError='تعذّر حفظ المرحلة. حاول مجددًا.';});return;
    }
    if(mounted)setState((){at++;saving=false;practice=false;checked=false;right=false;showModel=false;input.clear();selected='';order.clear();});
  }
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),
    child:Builder(builder:(context)=>Scaffold(
      appBar:AppBar(title:Text(widget.unit.title),actions:[TextButton(onPressed:saving?null:()=>openReference(context),child:const Text('الشرح والأمثلة'))]),
      body:GlassBackdrop(child:ListView(key:ValueKey('$at-$practice'),padding:const EdgeInsets.all(16),children:[
        Row(children:[Expanded(child:progress((at+(checked&&right?1:0))/steps.length)),const SizedBox(width:10),PrismRatio(done:at+1,total:steps.length)]),
        const SizedBox(height:12),
        LinaCoach(title:step.title,message:practice?'جرّب تطبيق القاعدة في موقف مختلف.':'لاحظ النمط قبل أن تجرّب بنفسك.',mood:checked?(right?'cheer':'retry'):'welcome'),
        const SizedBox(height:12),
        if(!practice&&at==0&&linaGuidedFocus.containsKey(widget.unit.id))...[
          GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            heading('هدف الدرس'),Text(linaGuidedFocus[widget.unit.id]![0]),
            ExpansionTile(tilePadding:EdgeInsets.zero,title:const Text('انتبه إلى الفرق'),children:[
              german(linaGuidedFocus[widget.unit.id]![1]),Text(linaGuidedFocus[widget.unit.id]![2]),
            ]),
          ])),const SizedBox(height:12),
        ],
        if(!practice)GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          heading('لاحظ كيف نقولها'),const SizedBox(height:8),Text(step.rule),
          const SizedBox(height:16),german(step.example,size:21),Text(step.translation),
          TextButton.icon(onPressed:()=>speak(context,step.example),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع بصوت الجهاز')),
        ]))else...[
          GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            heading(step.prompt),const SizedBox(height:12),
            if(step.tokens.isNotEmpty)...[
              Directionality(textDirection:TextDirection.ltr,child:Wrap(spacing:8,runSpacing:8,children:[
                for(final i in order)ActionChip(label:Text(step.tokens[i]),onPressed:checked?null:()=>setState(()=>order.remove(i))),
              ])),
              if(order.isEmpty)caption('اضغط الكلمات بالترتيب الصحيح.'),
              const Divider(height:24),
              Directionality(textDirection:TextDirection.ltr,child:Wrap(spacing:8,runSpacing:8,children:[
                for(int i=0;i<step.tokens.length;i++)OutlinedButton(
                  onPressed:checked||order.contains(i)?null:()=>setState(()=>order.add(i)),child:Text(step.tokens[i])),
              ])),
              if(!checked)TextButton(onPressed:order.isEmpty?null:()=>setState(()=>order.clear()),child:const Text('أعد الترتيب')),
            ]else if(step.options.isEmpty)TextField(controller:input,enabled:!checked,textDirection:TextDirection.ltr,
              autocorrect:false,enableSuggestions:false,onChanged:(_)=>setState((){}),decoration:const InputDecoration(hintText:'Deutsch …',border:OutlineInputBorder()))
            else for(final option in step.options)Padding(padding:const EdgeInsets.only(bottom:8),child:OutlinedButton(
              onPressed:checked?null:()=>setState(()=>selected=option),
              style:OutlinedButton.styleFrom(backgroundColor:selected==option?const Color(0xff7250b3):Colors.transparent,
                foregroundColor:selected==option?Colors.white:auroraInk(context)),child:Text(option,textDirection:TextDirection.ltr))),
            if(checked)...[
              const SizedBox(height:8),
              Text(right?'أحسنت!':'قارن وحاول مرة أخرى',style:TextStyle(color:auroraAccent(context),fontWeight:FontWeight.w800)),
              Text(step.why),
              if(!right)german(step.answer),
              if(right&&step.needsWritingModel(answer))...[caption('إجابتك مقبولة. لاحظ الكتابة النموذجية للأحرف وعلامات الترقيم:'),german(step.answer)],
            ],
            if(!checked)TextButton(onPressed:()=>setState(()=>showModel=!showModel),child:Text(showModel?'أخفِ المثال':'أحتاج مساعدة')),
            if(showModel)...[german(step.example),Text(step.translation)],
          ])),
        ],
        if(!practice)...[
          const SizedBox(height:8),
          GlassPanel(padding:const EdgeInsets.all(10),child:Column(children:[
            ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.school_outlined),title:const Text('مساعدة وتطبيق إضافي'),subtitle:caption('شرح ومواقف جديدة دون درجات'),onTap:()=>openStudySupport(context,widget.l,widget.unit)),
            if(academyListening.containsKey(widget.unit.id))ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.headphones_rounded),title:const Text('استمع وافهم'),subtitle:caption('تدريب سمعي لهذا الموضوع'),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyListeningPage(l:widget.l,unit:widget.unit)))),
            if(academyNouns.any((n)=>n.unit==widget.unit.id))ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.menu_book_rounded),title:const Text('مفردات الدرس'),subtitle:caption('الأسماء مع الأداة والجمع'),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyDictionaryPage(l:widget.l,unit:widget.unit)))),
          ])),
        ],
        if(saveError.isNotEmpty)Text(saveError),
        const SizedBox(height:12),caption('تُحفظ المرحلة المكتملة على جهازك. اختبار الدرس بعدها هو الذي يحتسب نتيجتك.'),
      ])),
      bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(16),child:PrismAction(
        label:!practice?'جرّب بنفسك':!checked?'تحقق من الإجابة':!right?'أعد المحاولة':at+1==steps.length?'ابدأ التمارين':'الخطوة التالية',
        onTap:saving||practice&&!checked&&!ready?null:next,icon:Icons.arrow_forward_rounded))),
    )));
}
