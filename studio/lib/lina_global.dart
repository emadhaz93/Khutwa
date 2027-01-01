part of 'main.dart';

/// Localized starter content. The rest of the existing course is still Arabic.
const linaGlobalLanguageKey='studio.lina.global.language.v1';
const linaGlobalLanguages={'ar':'العربية','en':'English','fr':'Français','tr':'Türkçe','es':'Español','de':'Deutsch'};
class LinaGlobalCopy{
  const LinaGlobalCopy(this.title,this.lesson,this.choose,this.practice,this.next,this.correct,this.retry,this.done,this.notice,this.listen);
  final String title,lesson,choose,practice,next,correct,retry,done,notice,listen;
}
const linaGlobalCopy={
'ar':LinaGlobalCopy('تعلّم الألمانية','التحية والتعارف','اختر لغة الشرح','اختبر نفسك','التالي','صحيح!','حاول مرة أخرى','أكملت التدريب','هذه دروس تأسيسية متعددة اللغات. بقية المنهج متاحة حاليًا بالعربية.','استمع'),
'en':LinaGlobalCopy('Learn German','Greetings and introductions','Choose your learning language','Practice','Next','Correct!','Try again','Practice complete','These are multilingual starter lessons. The rest of the course is currently in Arabic.','Listen'),
'fr':LinaGlobalCopy('Apprendre l’allemand','Salutations et présentations','Choisissez votre langue','Exercez-vous','Suivant','Correct !','Réessayez','Exercice terminé','Ces leçons de base sont multilingues. Le reste du cours est actuellement en arabe.','Écouter'),
'tr':LinaGlobalCopy('Almanca öğren','Selamlaşma ve tanışma','Öğrenme dilini seç','Alıştırma yap','Sonraki','Doğru!','Tekrar dene','Alıştırma tamamlandı','Bu başlangıç dersleri çok dillidir. Kursun geri kalanı şu anda Arapçadır.','Dinle'),
'es':LinaGlobalCopy('Aprende alemán','Saludos y presentaciones','Elige tu idioma de aprendizaje','Practica','Siguiente','¡Correcto!','Inténtalo de nuevo','Práctica terminada','Estas lecciones iniciales son multilingües. El resto del curso está disponible actualmente en árabe.','Escuchar'),
'de':LinaGlobalCopy('Deutsch lernen','Begrüßung und Vorstellung','Wähle deine Lernsprache','Üben','Weiter','Richtig!','Versuche es noch einmal','Übung abgeschlossen','Diese Einstiegslektionen sind mehrsprachig. Der übrige Kurs ist derzeit auf Arabisch verfügbar.','Anhören'),
};
class LinaGlobalWord{
  const LinaGlobalWord(this.de,this.meanings);
  final String de;
  final Map<String,String> meanings;
}
const linaGlobalWords=[
  LinaGlobalWord('Guten Morgen!',{'ar':'صباح الخير!','en':'Good morning!','fr':'Bonjour ! (le matin)','tr':'Günaydın!','es':'¡Buenos días!','de':'Begrüßung am Morgen'}),
  LinaGlobalWord('Guten Abend!',{'ar':'مساء الخير!','en':'Good evening!','fr':'Bonsoir !','tr':'İyi akşamlar!','es':'¡Buenas tardes/noches!','de':'Begrüßung am Abend'}),
  LinaGlobalWord('Wie heißen Sie?',{'ar':'ما اسمك؟ (رسمي)','en':'What is your name? (formal)','fr':'Comment vous appelez-vous ?','tr':'Adınız nedir?','es':'¿Cómo se llama usted?','de':'Höfliche Frage nach dem Namen'}),
  LinaGlobalWord('Ich heiße Lina.',{'ar':'اسمي لينا.','en':'My name is Lina.','fr':'Je m’appelle Lina.','tr':'Benim adım Lina.','es':'Me llamo Lina.','de':'Lina stellt sich vor.'}),
  LinaGlobalWord('Vielen Dank!',{'ar':'شكرًا جزيلًا!','en':'Thank you very much!','fr':'Merci beaucoup !','tr':'Çok teşekkür ederim!','es':'¡Muchas gracias!','de':'Ein herzlicher Dank'}),
  LinaGlobalWord('Auf Wiedersehen!',{'ar':'إلى اللقاء!','en':'Goodbye!','fr':'Au revoir !','tr':'Hoşça kalın!','es':'¡Hasta luego!','de':'Höfliche Verabschiedung'}),
];
class LinaGlobalLesson{
  const LinaGlobalLesson(this.id,this.titles,this.words);
  final String id;
  final Map<String,String> titles;
  final List<LinaGlobalWord> words;
}
const linaGlobalLessons=[
  LinaGlobalLesson('greetings',{"ar":"التحية والتعارف","en":"Greetings and introductions","fr":"Salutations et présentations","tr":"Selamlaşma ve tanışma","es":"Saludos y presentaciones","de":"Begrüßung und Vorstellung"},linaGlobalWords),
  LinaGlobalLesson('travel',{"ar":"السفر والاتجاهات","en":"Travel and directions","fr":"Voyage et orientation","tr":"Seyahat ve yönler","es":"Viajes y direcciones","de":"Reisen und Orientierung"},[
    LinaGlobalWord("Wo ist der Bahnhof?",{"ar":"أين محطة القطار؟","en":"Where is the train station?","fr":"Où est la gare ?","tr":"Tren istasyonu nerede?","es":"¿Dónde está la estación de tren?","de":"Frage nach dem Standort des Bahnhofs"}),
    LinaGlobalWord("Eine Fahrkarte, bitte.",{"ar":"تذكرة، من فضلك.","en":"One ticket, please.","fr":"Un billet, s’il vous plaît.","tr":"Bir bilet, lütfen.","es":"Un billete, por favor.","de":"Höfliche Bitte um eine Fahrkarte"}),
    LinaGlobalWord("Der Zug fährt um neun Uhr.",{"ar":"ينطلق القطار في التاسعة.","en":"The train leaves at nine.","fr":"Le train part à neuf heures.","tr":"Tren saat dokuzda kalkıyor.","es":"El tren sale a las nueve.","de":"Abfahrt des Zuges um neun"}),
    LinaGlobalWord("Gehen Sie geradeaus.",{"ar":"اذهب مستقيمًا.","en":"Go straight ahead.","fr":"Allez tout droit.","tr":"Dümdüz gidin.","es":"Siga recto.","de":"Anweisung, gerade weiterzugehen"}),
    LinaGlobalWord("Biegen Sie links ab.",{"ar":"انعطف يسارًا.","en":"Turn left.","fr":"Tournez à gauche.","tr":"Sola dönün.","es":"Gire a la izquierda.","de":"Anweisung, nach links abzubiegen"}),
    LinaGlobalWord("Ich habe mich verlaufen.",{"ar":"لقد ضللت طريقي.","en":"I am lost.","fr":"Je me suis perdu(e).","tr":"Yolumu kaybettim.","es":"Me he perdido.","de":"Ich finde den richtigen Weg nicht mehr."}),
  ]),
  LinaGlobalLesson('cafe',{"ar":"المقهى والتسوق","en":"Café and shopping","fr":"Café et achats","tr":"Kafe ve alışveriş","es":"Café y compras","de":"Café und Einkaufen"},[
    LinaGlobalWord("Ich möchte einen Kaffee.",{"ar":"أود قهوة.","en":"I would like a coffee.","fr":"Je voudrais un café.","tr":"Bir kahve istiyorum.","es":"Quisiera un café.","de":"Ich bestelle einen Kaffee."}),
    LinaGlobalWord("Ohne Zucker, bitte.",{"ar":"بدون سكر، من فضلك.","en":"Without sugar, please.","fr":"Sans sucre, s’il vous plaît.","tr":"Şekersiz, lütfen.","es":"Sin azúcar, por favor.","de":"Bitte keinen Zucker hinzufügen."}),
    LinaGlobalWord("Wie viel kostet das?",{"ar":"كم يكلف هذا؟","en":"How much does that cost?","fr":"Combien cela coûte-t-il ?","tr":"Bu ne kadar?","es":"¿Cuánto cuesta eso?","de":"Frage nach dem Preis"}),
    LinaGlobalWord("Kann ich mit Karte bezahlen?",{"ar":"هل يمكنني الدفع بالبطاقة؟","en":"Can I pay by card?","fr":"Puis-je payer par carte ?","tr":"Kartla ödeyebilir miyim?","es":"¿Puedo pagar con tarjeta?","de":"Frage nach Kartenzahlung"}),
    LinaGlobalWord("Die Rechnung, bitte.",{"ar":"الحساب، من فضلك.","en":"The bill, please.","fr":"L’addition, s’il vous plaît.","tr":"Hesap, lütfen.","es":"La cuenta, por favor.","de":"Bitte um die Rechnung"}),
    LinaGlobalWord("Das ist zu teuer.",{"ar":"هذا غالٍ جدًا.","en":"That is too expensive.","fr":"C’est trop cher.","tr":"Bu çok pahalı.","es":"Eso es demasiado caro.","de":"Der Preis ist zu hoch."}),
  ]),
  LinaGlobalLesson('daily',{"ar":"اليوم والمواعيد","en":"Daily life and appointments","fr":"Vie quotidienne et rendez-vous","tr":"Günlük yaşam ve randevular","es":"Vida diaria y citas","de":"Alltag und Termine"},[
    LinaGlobalWord("Ich stehe um sieben Uhr auf.",{"ar":"أنهض الساعة السابعة.","en":"I get up at seven.","fr":"Je me lève à sept heures.","tr":"Saat yedide kalkarım.","es":"Me levanto a las siete.","de":"Ich verlasse um sieben das Bett."}),
    LinaGlobalWord("Ich arbeite heute.",{"ar":"أعمل اليوم.","en":"I am working today.","fr":"Je travaille aujourd’hui.","tr":"Bugün çalışıyorum.","es":"Hoy trabajo.","de":"Heute ist ein Arbeitstag für mich."}),
    LinaGlobalWord("Ich brauche einen Termin.",{"ar":"أحتاج موعدًا.","en":"I need an appointment.","fr":"J’ai besoin d’un rendez-vous.","tr":"Bir randevuya ihtiyacım var.","es":"Necesito una cita.","de":"Ich möchte einen Termin vereinbaren."}),
    LinaGlobalWord("Haben Sie morgen Zeit?",{"ar":"هل لديكم وقت غدًا؟","en":"Are you free tomorrow?","fr":"Avez-vous du temps demain ?","tr":"Yarın vaktiniz var mı?","es":"¿Tiene tiempo mañana?","de":"Frage nach freier Zeit am nächsten Tag"}),
    LinaGlobalWord("Ich komme später.",{"ar":"سآتي لاحقًا.","en":"I will come later.","fr":"Je viendrai plus tard.","tr":"Daha sonra geleceğim.","es":"Vendré más tarde.","de":"Ich komme zu einem späteren Zeitpunkt."}),
    LinaGlobalWord("Bis morgen!",{"ar":"إلى الغد!","en":"See you tomorrow!","fr":"À demain !","tr":"Yarın görüşürüz!","es":"¡Hasta mañana!","de":"Verabschiedung bis zum nächsten Tag"}),
  ]),
  LinaGlobalLesson('help',{"ar":"طلب المساعدة","en":"Asking for help","fr":"Demander de l’aide","tr":"Yardım isteme","es":"Pedir ayuda","de":"Um Hilfe bitten"},[
    LinaGlobalWord("Können Sie mir helfen?",{"ar":"هل يمكنكم مساعدتي؟","en":"Can you help me?","fr":"Pouvez-vous m’aider ?","tr":"Bana yardım edebilir misiniz?","es":"¿Puede ayudarme?","de":"Höfliche Bitte um Hilfe"}),
    LinaGlobalWord("Ich verstehe das nicht.",{"ar":"لا أفهم ذلك.","en":"I do not understand that.","fr":"Je ne comprends pas cela.","tr":"Bunu anlamıyorum.","es":"No entiendo eso.","de":"Etwas ist mir nicht klar."}),
    LinaGlobalWord("Sprechen Sie bitte langsamer.",{"ar":"تحدثوا ببطء أكثر من فضلكم.","en":"Please speak more slowly.","fr":"Parlez plus lentement, s’il vous plaît.","tr":"Lütfen daha yavaş konuşun.","es":"Hable más despacio, por favor.","de":"Bitte, das Sprechtempo zu senken"}),
    LinaGlobalWord("Können Sie das wiederholen?",{"ar":"هل يمكنكم تكرار ذلك؟","en":"Can you repeat that?","fr":"Pouvez-vous répéter cela ?","tr":"Bunu tekrar edebilir misiniz?","es":"¿Puede repetir eso?","de":"Bitte, etwas noch einmal zu sagen"}),
    LinaGlobalWord("Was bedeutet dieses Wort?",{"ar":"ماذا تعني هذه الكلمة؟","en":"What does this word mean?","fr":"Que signifie ce mot ?","tr":"Bu kelime ne anlama geliyor?","es":"¿Qué significa esta palabra?","de":"Frage nach einer Wortbedeutung"}),
    LinaGlobalWord("Ich lerne Deutsch.",{"ar":"أنا أتعلم الألمانية.","en":"I am learning German.","fr":"J’apprends l’allemand.","tr":"Almanca öğreniyorum.","es":"Estoy aprendiendo alemán.","de":"Ich übe die deutsche Sprache."}),
  ]),
  LinaGlobalLesson('housing',{"ar":"السكن والمنزل","en":"Housing and home","fr":"Logement et maison","tr":"Konut ve ev","es":"Vivienda y hogar","de":"Wohnen und Zuhause"},[
    LinaGlobalWord("Ich suche eine Wohnung.",{"ar":"أبحث عن شقة.","en":"I am looking for an apartment.","fr":"Je cherche un appartement.","tr":"Bir daire arıyorum.","es":"Busco un piso.","de":"Ich möchte eine Wohnung finden."}),
    LinaGlobalWord("Wie hoch ist die Miete?",{"ar":"كم يبلغ الإيجار؟","en":"How much is the rent?","fr":"Quel est le montant du loyer ?","tr":"Kira ne kadar?","es":"¿Cuánto cuesta el alquiler?","de":"Frage nach der Höhe der Miete"}),
    LinaGlobalWord("Die Küche ist klein.",{"ar":"المطبخ صغير.","en":"The kitchen is small.","fr":"La cuisine est petite.","tr":"Mutfak küçük.","es":"La cocina es pequeña.","de":"Die Küche hat wenig Platz."}),
    LinaGlobalWord("Wir wohnen im zweiten Stock.",{"ar":"نسكن في الطابق الثاني.","en":"We live on the second floor.","fr":"Nous habitons au deuxième étage.","tr":"İkinci katta oturuyoruz.","es":"Vivimos en la segunda planta.","de":"Unsere Wohnung liegt im zweiten Stockwerk."}),
    LinaGlobalWord("Ist die Wohnung frei?",{"ar":"هل الشقة شاغرة؟","en":"Is the apartment available?","fr":"Le logement est-il libre ?","tr":"Daire boş mu?","es":"¿Está libre el piso?","de":"Frage nach der Verfügbarkeit der Wohnung"}),
    LinaGlobalWord("Ich habe einen Schlüssel.",{"ar":"لدي مفتاح.","en":"I have a key.","fr":"J’ai une clé.","tr":"Bir anahtarım var.","es":"Tengo una llave.","de":"Ich besitze einen Schlüssel."}),
  ]),
  LinaGlobalLesson('health',{"ar":"الصحة والصيدلية","en":"Health and pharmacy","fr":"Santé et pharmacie","tr":"Sağlık ve eczane","es":"Salud y farmacia","de":"Gesundheit und Apotheke"},[
    LinaGlobalWord("Ich habe Kopfschmerzen.",{"ar":"أعاني من الصداع.","en":"I have a headache.","fr":"J’ai mal à la tête.","tr":"Başım ağrıyor.","es":"Me duele la cabeza.","de":"Mein Kopf tut weh."}),
    LinaGlobalWord("Mir ist kalt.",{"ar":"أشعر بالبرد.","en":"I feel cold.","fr":"J’ai froid.","tr":"Üşüyorum.","es":"Tengo frío.","de":"Ich friere."}),
    LinaGlobalWord("Seit gestern bin ich krank.",{"ar":"أنا مريض منذ أمس.","en":"I have been ill since yesterday.","fr":"Je suis malade depuis hier.","tr":"Dünden beri hastayım.","es":"Estoy enfermo desde ayer.","de":"Meine Krankheit begann gestern und dauert an."}),
    LinaGlobalWord("Wo ist die nächste Apotheke?",{"ar":"أين أقرب صيدلية؟","en":"Where is the nearest pharmacy?","fr":"Où est la pharmacie la plus proche ?","tr":"En yakın eczane nerede?","es":"¿Dónde está la farmacia más cercana?","de":"Frage nach der nächstgelegenen Apotheke"}),
    LinaGlobalWord("Ich möchte einen Arzttermin.",{"ar":"أريد موعدًا مع طبيب.","en":"I would like a doctor's appointment.","fr":"Je voudrais un rendez-vous médical.","tr":"Bir doktor randevusu istiyorum.","es":"Quisiera una cita médica.","de":"Ich möchte einen Termin beim Arzt vereinbaren."}),
    LinaGlobalWord("Ich brauche eine Pause.",{"ar":"أحتاج إلى استراحة.","en":"I need a break.","fr":"J’ai besoin d’une pause.","tr":"Molaya ihtiyacım var.","es":"Necesito un descanso.","de":"Ich muss mich kurz ausruhen."}),
  ]),
  LinaGlobalLesson('work',{"ar":"العمل والتواصل","en":"Work and communication","fr":"Travail et communication","tr":"İş ve iletişim","es":"Trabajo y comunicación","de":"Arbeit und Kommunikation"},[
    LinaGlobalWord("Ich arbeite in einem Büro.",{"ar":"أعمل في مكتب.","en":"I work in an office.","fr":"Je travaille dans un bureau.","tr":"Bir ofiste çalışıyorum.","es":"Trabajo en una oficina.","de":"Mein Arbeitsplatz ist ein Büro."}),
    LinaGlobalWord("Wann beginnt die Besprechung?",{"ar":"متى يبدأ الاجتماع؟","en":"When does the meeting start?","fr":"Quand commence la réunion ?","tr":"Toplantı ne zaman başlıyor?","es":"¿Cuándo empieza la reunión?","de":"Frage nach dem Beginn der Besprechung"}),
    LinaGlobalWord("Ich schicke Ihnen eine E-Mail.",{"ar":"سأرسل إليكم بريدًا إلكترونيًا.","en":"I will send you an email.","fr":"Je vous envoie un e-mail.","tr":"Size bir e-posta göndereceğim.","es":"Le enviaré un correo electrónico.","de":"Ich sende Ihnen eine elektronische Nachricht."}),
    LinaGlobalWord("Können wir das besprechen?",{"ar":"هل يمكننا مناقشة ذلك؟","en":"Can we discuss that?","fr":"Pouvons-nous en discuter ?","tr":"Bunu konuşabilir miyiz?","es":"¿Podemos hablar de eso?","de":"Vorschlag, gemeinsam über etwas zu sprechen"}),
    LinaGlobalWord("Ich bin heute im Homeoffice.",{"ar":"أعمل من المنزل اليوم.","en":"I am working from home today.","fr":"Je travaille à domicile aujourd’hui.","tr":"Bugün evden çalışıyorum.","es":"Hoy trabajo desde casa.","de":"Heute arbeite ich von zu Hause aus."}),
    LinaGlobalWord("Das ist meine Kollegin.",{"ar":"هذه زميلتي.","en":"This is my colleague (female).","fr":"Voici ma collègue.","tr":"Bu benim kadın iş arkadaşım.","es":"Esta es mi compañera de trabajo.","de":"Ich stelle eine Kollegin vor."}),
  ]),
];
const linaGlobalGrammarNotes=<String,Map<String,String>>{
  'greetings':{"ar":"مع ich نقول heiße ومع Sie نقول heißen. نكتب Sie بحرف كبير عند المخاطبة الرسمية.","en":"Use heiße with ich and heißen with Sie. Capitalize formal Sie.","fr":"Avec ich, utilisez heiße ; avec Sie, heißen. Le Sie de politesse prend une majuscule.","tr":"ich ile heiße, Sie ile heißen kullanılır. Resmî Sie büyük harfle yazılır.","es":"Usa heiße con ich y heißen con Sie. El Sie formal se escribe con mayúscula.","de":"Mit ich steht heiße, mit Sie steht heißen. Die höfliche Anrede Sie schreibt man groß."},
  'travel':{"ar":"في السؤال Wo ist der Bahnhof? تأتي أداة السؤال أولًا ثم الفعل المصرف ثم الفاعل.","en":"In Wo ist der Bahnhof?, the question word comes first, then the finite verb, then the subject.","fr":"Dans Wo ist der Bahnhof?, le mot interrogatif précède le verbe conjugué puis le sujet.","tr":"Wo ist der Bahnhof? sorusunda soru sözcüğü, çekimli fiil ve özne sıralanır.","es":"En Wo ist der Bahnhof?, primero va la palabra interrogativa, después el verbo conjugado y el sujeto.","de":"In Wo ist der Bahnhof? steht zuerst das Fragewort, dann das finite Verb und danach das Subjekt."},
  'cafe':{"ar":"نستخدم möchte للطلب بأدب. Kaffee مذكر، لذلك نقول einen Kaffee في المفعول به.","en":"Use möchte for a polite request. Kaffee is masculine, so its accusative form is einen Kaffee.","fr":"Möchte permet de demander poliment. Kaffee est masculin : à l’accusatif, einen Kaffee.","tr":"Kibar istek için möchte kullanılır. Kaffee eril olduğundan belirtme durumunda einen Kaffee denir.","es":"Usa möchte para pedir con cortesía. Kaffee es masculino: en acusativo, einen Kaffee.","de":"Möchte drückt einen höflichen Wunsch aus. Kaffee ist maskulin: Im Akkusativ steht einen Kaffee."},
  'daily':{"ar":"الفعل aufstehen قابل للانفصال: Ich stehe um sieben Uhr auf. تأتي البادئة في نهاية الجملة الرئيسية.","en":"Aufstehen is separable: Ich stehe um sieben Uhr auf. The prefix goes at the end of the main clause.","fr":"Aufstehen est séparable : Ich stehe um sieben Uhr auf. Le préfixe se place à la fin de la proposition principale.","tr":"Aufstehen ayrılabilen bir fiildir: Ich stehe um sieben Uhr auf. Ön ek ana cümlenin sonunda yer alır.","es":"Aufstehen es separable: Ich stehe um sieben Uhr auf. El prefijo va al final de la oración principal.","de":"Aufstehen ist trennbar: Ich stehe um sieben Uhr auf. Im Hauptsatz steht die Vorsilbe am Ende."},
  'help':{"ar":"مع können يأتي الفعل المصرف في بداية سؤال نعم أو لا، والمصدر في النهاية: Können Sie mir helfen?","en":"With können, a yes/no question starts with the finite verb and ends with the infinitive: Können Sie mir helfen?","fr":"Avec können, une question fermée commence par le verbe conjugué et se termine par l’infinitif : Können Sie mir helfen?","tr":"Können ile evet-hayır sorusu çekimli fiille başlar, mastarla biter: Können Sie mir helfen?","es":"Con können, una pregunta de sí/no empieza por el verbo conjugado y termina con el infinitivo: Können Sie mir helfen?","de":"Bei einer Ja/Nein-Frage mit können steht das finite Verb am Anfang und der Infinitiv am Ende: Können Sie mir helfen?"},
  'housing':{"ar":"نستخدم im وهو اختصار in dem للمكان الثابت: im zweiten Stock. أما einen Schlüssel فهو مفعول به مذكر.","en":"Use im (in dem) for a fixed location: im zweiten Stock. Einen Schlüssel is a masculine direct object.","fr":"Im (in dem) indique ici un lieu fixe : im zweiten Stock. Einen Schlüssel est un complément direct masculin.","tr":"Sabit konum için im (in dem) kullanılır: im zweiten Stock. Einen Schlüssel eril bir nesnedir.","es":"Im (in dem) indica un lugar fijo: im zweiten Stock. Einen Schlüssel es un complemento directo masculino.","de":"Im (in dem) bezeichnet hier einen festen Ort: im zweiten Stock. Einen Schlüssel ist ein maskulines Akkusativobjekt."},
  'health':{"ar":"نستخدم seit مع مدة أو نقطة بداية مستمرة حتى الآن، وغالبًا المضارع: Seit gestern bin ich krank.","en":"Use seit for a situation continuing until now, often with the present tense: Seit gestern bin ich krank.","fr":"Seit indique une situation qui dure jusqu’à maintenant, souvent au présent : Seit gestern bin ich krank.","tr":"Seit şu ana kadar süren durumları anlatır; genellikle şimdiki zaman kullanılır: Seit gestern bin ich krank.","es":"Seit expresa una situación que continúa hasta hoy, normalmente en presente: Seit gestern bin ich krank.","de":"Seit beschreibt eine bis jetzt andauernde Situation, oft im Präsens: Seit gestern bin ich krank."},
  'work':{"ar":"في Ich schicke Ihnen eine E-Mail، يأتي Ihnen في الداتيف للمستلم، وeine E-Mail في الأكوزاتيف للشيء المرسل.","en":"In Ich schicke Ihnen eine E-Mail, Ihnen is the dative recipient and eine E-Mail is the accusative object.","fr":"Dans Ich schicke Ihnen eine E-Mail, Ihnen est le destinataire au datif et eine E-Mail l’objet à l’accusatif.","tr":"Ich schicke Ihnen eine E-Mail cümlesinde Ihnen alıcı olarak dativ, eine E-Mail nesne olarak akkusativ durumundadır.","es":"En Ich schicke Ihnen eine E-Mail, Ihnen es el destinatario en dativo y eine E-Mail el objeto en acusativo.","de":"In Ich schicke Ihnen eine E-Mail steht Ihnen als Empfänger im Dativ und eine E-Mail als Objekt im Akkusativ."},
};
const linaGlobalGrammarLabel={"ar":"لاحظ القاعدة","en":"Notice the grammar","fr":"Observez la grammaire","tr":"Dil bilgisine dikkat et","es":"Observa la gramática","de":"Achte auf die Grammatik"};
class LinaGrammarItem{
  const LinaGrammarItem(this.prompt,this.options,this.correct);
  final String prompt;
  final List<String> options;
  final int correct;
}
const linaGlobalGrammarItems=<String,List<LinaGrammarItem>>{
  'greetings':[
    LinaGrammarItem("Ich ___ Paul.",["heiße","heißt","heißen"],0),
    LinaGrammarItem("Wie ___ Sie?",["heiße","heißen","heißt"],1),
    LinaGrammarItem("Guten Tag, Frau Klein. ___ Sie Klein?",["Heißt","Heiße","Heißen"],2),
  ],
  'travel':[
    LinaGrammarItem("Wo ___ die Haltestelle?",["sein","ist","sind"],1),
    LinaGrammarItem("Wann ___ der Bus?",["fährt","fahren","fahre"],0),
    LinaGrammarItem("___ kostet die Fahrkarte?",["Wo","Wer","Wie viel"],2),
  ],
  'cafe':[
    LinaGrammarItem("Ich möchte ___ Tee.",["ein","einen","einem"],1),
    LinaGrammarItem("Ich möchte ___ Wasser.",["ein","einen","einem"],0),
    LinaGrammarItem("Wir möchten ___ Kaffee.",["einem","ein","einen"],2),
  ],
  'daily':[
    LinaGrammarItem("Ich ___ jeden Morgen früh auf.",["stehen","stehe","steht"],1),
    LinaGrammarItem("Der Kurs fängt um neun Uhr ___.",["an","ein","aus"],0),
    LinaGrammarItem("Wir ___ morgen früh auf.",["stehen","steht","stehe"],0),
  ],
  'help':[
    LinaGrammarItem("Können Sie das bitte ___?",["wiederholen","wiederholt","wiederholst"],0),
    LinaGrammarItem("___ du mir helfen?",["Kann","Kannst","Können"],1),
    LinaGrammarItem("Könnt ihr langsamer ___?",["sprecht","spricht","sprechen"],2),
  ],
  'housing':[
    LinaGrammarItem("Wir wohnen ___ dritten Stock.",["in den","im","ins"],1),
    LinaGrammarItem("Ich habe ___ Schlüssel.",["einen","ein","einem"],0),
    LinaGrammarItem("Das Bett steht ___ Schlafzimmer.",["ins","in das","im"],2),
  ],
  'health':[
    LinaGrammarItem("Ich bin ___ gestern krank.",["um","seit","in"],1),
    LinaGrammarItem("Ich ___ seit zwei Tagen Husten.",["habe","habt","haben"],0),
    LinaGrammarItem("Seit zwei Wochen ___ ich krank.",["sind","ist","bin"],2),
  ],
  'work':[
    LinaGrammarItem("Ich schicke ___ eine E-Mail. (Herr Weber)",["Ihnen","Sie","Ihr"],0),
    LinaGrammarItem("Ich gebe der Kollegin ___ Stift.",["ein","einen","einem"],1),
    LinaGrammarItem("Wir schicken dem Chef ___ Nachricht.",["einen","einem","eine"],2),
  ],
};
const linaGlobalGrammarPractice={'ar':'تدريب القواعد','en':'Grammar practice','fr':'Exercice de grammaire','tr':'Dil bilgisi alıştırması','es':'Práctica de gramática','de':'Grammatikübung'};
const linaGlobalGrammarHint={'ar':'أكمل الجملة. اختر إجابة واحدة ثم راجع القاعدة.','en':'Complete the sentence. Choose one answer, then review the rule.','fr':'Complétez la phrase. Choisissez une réponse, puis révisez la règle.','tr':'Cümleyi tamamla. Bir yanıt seç ve kuralı gözden geçir.','es':'Completa la frase. Elige una respuesta y revisa la regla.','de':'Ergänze den Satz. Wähle eine Antwort und wiederhole die Regel.'};
String linaGlobalGrammarKey(String lang,LinaGlobalLesson lesson)=>'studio.lina.global.grammar.v1.$lang.${lesson.id}';
int? linaGlobalGrammarBest(Learning l,String lang,LinaGlobalLesson lesson){
  final n=l.prefs.getInt(linaGlobalGrammarKey(lang,lesson)),count=linaGlobalGrammarItems[lesson.id]!.length;
  return n!=null&&n>=0&&n<=count?n:null;
}
Future<void> saveLinaGlobalGrammar(Learning l,String lang,LinaGlobalLesson lesson,int score)async{
  if(!linaGlobalLanguages.containsKey(lang)||score<0||score>linaGlobalGrammarItems[lesson.id]!.length)throw ArgumentError('Invalid score');
  if(!await l.prefs.setInt(linaGlobalGrammarKey(lang,lesson),math.max(score,linaGlobalGrammarBest(l,lang,lesson)??0)))throw StateError('Save failed');
}
class LinaGlobalGrammar extends StatefulWidget{
  const LinaGlobalGrammar({super.key,required this.l,required this.language,required this.lesson});
  final Learning l;
  final String language;
  final LinaGlobalLesson lesson;
  @override State<LinaGlobalGrammar> createState()=>_LinaGlobalGrammarState();
}
class _LinaGlobalGrammarState extends State<LinaGlobalGrammar>{
  int index=0,score=0;
  int? selected;
  bool saving=false;
  String error='';
  List<LinaGrammarItem> get questions=>linaGlobalGrammarItems[widget.lesson.id]!;
  String get lang=>widget.language;
  void choose(int i){
    if(selected!=null||saving||index>=questions.length)return;
    setState((){selected=i;if(i==questions[index].correct)score++;});
  }
  Future<void> next()async{
    if(selected==null||saving)return;
    if(index+1<questions.length){setState((){index++;selected=null;});return;}
    setState((){saving=true;error='';});
    try{await saveLinaGlobalGrammar(widget.l,lang,widget.lesson,score);if(mounted)setState(()=>index++);}
    catch(_){if(mounted)setState(()=>error=linaGlobalSaveError[lang]!);}
    finally{if(mounted)setState(()=>saving=false);}
  }
  @override Widget build(BuildContext context){
    final copy=linaGlobalCopy[lang]!,done=index>=questions.length,item=done?null:questions[index];
    return Directionality(textDirection:lang=='ar'?TextDirection.rtl:TextDirection.ltr,child:Scaffold(
      appBar:AppBar(title:Text(linaGlobalGrammarPractice[lang]!)),
      body:GlassBackdrop(child:SafeArea(child:ListView(padding:const EdgeInsets.all(16),children:[
        heading(widget.lesson.titles[lang]!),
        caption(linaGlobalGrammarHint[lang]!),
        const SizedBox(height:12),progress(index/questions.length),
        if(item!=null)...[
          caption('${index+1} / ${questions.length}'),
          GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            german(item.prompt,size:24),
            for(var i=0;i<item.options.length;i++)OutlinedButton(onPressed:selected!=null||saving?null:()=>choose(i),child:Text(item.options[i],textDirection:TextDirection.ltr)),
            if(selected!=null)...[
              Text(selected==item.correct?copy.correct:linaGlobalModel[lang]!),
              german(item.prompt.replaceFirst('___',item.options[item.correct]),size:20),
              Text(linaGlobalGrammarNotes[widget.lesson.id]![lang]!),
            ],
          ])),
          if(error.isNotEmpty)Text(error),
          const SizedBox(height:12),
          PrismAction(label:copy.next,onTap:selected==null||saving?null:next,icon:Icons.arrow_forward_rounded),
        ]else...[
          GlassPanel(child:Column(children:[heading(copy.done),Text('$score / ${questions.length}')])),
          const SizedBox(height:12),
          OutlinedButton(onPressed:()=>Navigator.pop(context),child:Text(linaGlobalSectionTitle[lang]!)),
        ],
      ]))),
    ));
  }
}
String linaGlobalScoreKey(String language,LinaGlobalLesson lesson,{bool writing=false})=>writing?'studio.lina.global.writing.v1.$language.${lesson.id}':'studio.lina.global.score.v1.$language.${lesson.id}';
int? linaGlobalBest(Learning l,String language,LinaGlobalLesson lesson,{bool writing=false}){
  final n=l.prefs.getInt(linaGlobalScoreKey(language,lesson,writing:writing));
  return n!=null&&n>=0&&n<=lesson.words.length?n:null;
}
Future<void> saveLinaGlobalBest(Learning l,String language,LinaGlobalLesson lesson,int score,{bool writing=false})async{
  if(!linaGlobalLanguages.containsKey(language)||score<0||score>lesson.words.length)throw ArgumentError('Invalid score');
  final best=math.max(score,linaGlobalBest(l,language,lesson,writing:writing)??0);
  if(!await l.prefs.setInt(linaGlobalScoreKey(language,lesson,writing:writing),best))throw StateError('Save failed');
}
bool linaGlobalAcceptsWriting(LinaGlobalWord word,String response)=>response.trim().isNotEmpty&&Exercise({'kind':'write','q':'','answer':word.de,'why':''}).accepts(response);
const linaGlobalWritingLabel={'ar':'استرجع واكتب بالألمانية','en':'Recall and write in German','fr':'Retrouvez et écrivez en allemand','tr':'Hatırla ve Almanca yaz','es':'Recuerda y escribe en alemán','de':'Erinnere dich und schreibe auf Deutsch'};
const linaGlobalCheck={'ar':'تحقق من الإجابة','en':'Check answer','fr':'Vérifier la réponse','tr':'Cevabı kontrol et','es':'Comprobar respuesta','de':'Antwort prüfen'};
const linaGlobalForgot={'ar':'لا أتذكر','en':'I don’t remember','fr':'Je ne me souviens pas','tr':'Hatırlamıyorum','es':'No lo recuerdo','de':'Ich weiß es nicht mehr'};
const linaGlobalModel={'ar':'النموذج المقترح','en':'Model answer','fr':'Réponse modèle','tr':'Örnek cevap','es':'Respuesta modelo','de':'Musterantwort'};
const linaGlobalCompare={'ar':'قارن بالنموذج؛ قد توجد صياغات صحيحة أخرى.','en':'Compare with the model; other valid answers may exist.','fr':'Comparez au modèle ; d’autres réponses peuvent être valables.','tr':'Örnekle karşılaştır; başka doğru cevaplar olabilir.','es':'Compara con el modelo; puede haber otras respuestas válidas.','de':'Vergleiche mit dem Muster; andere richtige Antworten sind möglich.'};
const linaGlobalSectionTitle={'ar':'دروس البداية','en':'Starter lessons','fr':'Leçons de base','tr':'Başlangıç dersleri','es':'Lecciones iniciales','de':'Einstiegslektionen'};
const linaGlobalSaveError={'ar':'تعذّر الحفظ. حاول مجددًا.','en':'Could not save. Try again.','fr':'Enregistrement impossible. Réessayez.','tr':'Kaydedilemedi. Tekrar deneyin.','es':'No se pudo guardar. Inténtalo de nuevo.','de':'Speichern fehlgeschlagen. Versuche es erneut.'};
String linaGlobalLanguage(Learning l,{String? initialLocale}){
  final saved=l.prefs.getString(linaGlobalLanguageKey);
  if(linaGlobalLanguages.containsKey(saved))return saved!;
  if(!l.started&&initialLocale!=null)return linaGlobalLanguages.containsKey(initialLocale)?initialLocale:'en';
  return linaGlobalLanguages.containsKey(l.nativeLanguage)?l.nativeLanguage:'en';
}
/// Recommend the first lesson with a practice mode still below full marks.
int linaGlobalNextLesson(Learning l,String language){
  final at=linaGlobalLessons.indexWhere((lesson)=>
    (linaGlobalBest(l,language,lesson)??-1)<lesson.words.length||
    (linaGlobalBest(l,language,lesson,writing:true)??-1)<lesson.words.length||
    (linaGlobalListeningBest(l,language,lesson)??-1)<lesson.words.length||
    (linaGlobalGrammarBest(l,language,lesson)??-1)<linaGlobalGrammarItems[lesson.id]!.length);
  return at<0?0:at;
}
int linaGlobalMastered(Learning l,String language)=>linaGlobalLessons.where((lesson)=>
    linaGlobalBest(l,language,lesson)==lesson.words.length&&
    linaGlobalBest(l,language,lesson,writing:true)==lesson.words.length&&
    linaGlobalListeningBest(l,language,lesson)==lesson.words.length&&
    linaGlobalGrammarBest(l,language,lesson)==linaGlobalGrammarItems[lesson.id]!.length).length;

/// The four modes have separate best scores. Full marks describe these exercises,
/// not a CEFR certification or a claim of general language proficiency.
enum LinaGlobalMode { meaning, writing, listening, grammar }
int linaGlobalModeTotal(LinaGlobalLesson lesson,LinaGlobalMode mode)=>
  mode==LinaGlobalMode.grammar?linaGlobalGrammarItems[lesson.id]!.length:lesson.words.length;
int? linaGlobalModeBest(Learning l,String language,LinaGlobalLesson lesson,LinaGlobalMode mode)=>switch(mode){
  LinaGlobalMode.meaning=>linaGlobalBest(l,language,lesson),
  LinaGlobalMode.writing=>linaGlobalBest(l,language,lesson,writing:true),
  LinaGlobalMode.listening=>linaGlobalListeningBest(l,language,lesson),
  LinaGlobalMode.grammar=>linaGlobalGrammarBest(l,language,lesson),
};
LinaGlobalMode? linaGlobalNextMode(Learning l,String language,LinaGlobalLesson lesson){
  for(final mode in LinaGlobalMode.values){
    if((linaGlobalModeBest(l,language,lesson,mode)??-1)<linaGlobalModeTotal(lesson,mode))return mode;
  }
  return null;
}
String linaGlobalModeLabel(String lang,LinaGlobalMode mode)=>switch(mode){
  LinaGlobalMode.meaning=>linaGlobalCopy[lang]!.practice,
  LinaGlobalMode.writing=>linaGlobalWritingLabel[lang]!,
  LinaGlobalMode.listening=>linaGlobalListeningTitle[lang]!,
  LinaGlobalMode.grammar=>linaGlobalGrammarPractice[lang]!,
};
const linaGlobalNextActivity={'ar':'النشاط المقترح','en':'Suggested activity','fr':'Activité conseillée','tr':'Önerilen alıştırma','es':'Actividad sugerida','de':'Empfohlene Übung'};
const linaGlobalReviewActivity={'ar':'أعد التدريب أو راجع الكلمات','en':'Repeat practice or review words','fr':'Refaites un exercice ou révisez les mots','tr':'Alıştırmayı veya kelimeleri tekrar et','es':'Repite una actividad o repasa palabras','de':'Übung oder Wörter wiederholen'};
const linaGlobalNotAttempted={'ar':'لم تبدأ بعد','en':'Not attempted','fr':'Pas encore essayé','tr':'Henüz denenmedi','es':'Sin intentar','de':'Noch nicht versucht'};
class LinaGlobalSkillProgress extends StatelessWidget{
  const LinaGlobalSkillProgress({super.key,required this.l,required this.language,required this.lesson});
  final Learning l;
  final String language;
  final LinaGlobalLesson lesson;
  @override Widget build(BuildContext context){
    final next=linaGlobalNextMode(l,language,lesson);
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      for(final mode in LinaGlobalMode.values)...[
        Builder(builder:(context){
          final best=linaGlobalModeBest(l,language,lesson,mode),total=linaGlobalModeTotal(lesson,mode);
          return Padding(padding:const EdgeInsets.only(bottom:8),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            Row(children:[Expanded(child:Text(linaGlobalModeLabel(language,mode))),const SizedBox(width:8),caption(best==null?linaGlobalNotAttempted[language]!:'$best / $total')]),
            const SizedBox(height:4),progress((best??0)/total),
          ]));
        }),
      ],
      caption('${linaGlobalNextActivity[language]}: ${next==null?linaGlobalReviewActivity[language]:linaGlobalModeLabel(language,next)}'),
    ]);
  }
}
class LinaGlobalHomeCopy{
  const LinaGlobalHomeCopy(this.title,this.today,this.continueLabel,this.progressLabel,this.plan,this.arabic);
  final String title,today,continueLabel,progressLabel,plan,arabic;
}
const linaGlobalHomeCopy={
  'ar':LinaGlobalHomeCopy('أكاديمية لينا العالمية','خطوتك اليوم','ابدأ أو تابع التدريب','دروس البداية المكتملة بالدرجة الكاملة في الأنشطة الأربعة','خطتي الشخصية','المنهج الكامل بالعربية'),
  'en':LinaGlobalHomeCopy('Lina Global Academy','Your next step','Start or continue practice','Starter lessons with full marks in all four practice modes','My learning plan','Full course in Arabic'),
  'de':LinaGlobalHomeCopy('Lina Global Akademie','Dein nächster Schritt','Übung starten oder fortsetzen','Einstiegslektionen mit voller Punktzahl in allen vier Übungsarten','Mein Lernplan','Vollständiger Kurs auf Arabisch'),
  'fr':LinaGlobalHomeCopy('Académie Lina Global','Votre prochaine étape','Commencer ou reprendre','Leçons de base avec tous les points dans les quatre activités','Mon plan d’apprentissage','Cours complet en arabe'),
  'tr':LinaGlobalHomeCopy('Lina Global Akademi','Bir sonraki adımın','Alıştırmaya başla veya devam et','Dört alıştırma türünde tam puan alınan başlangıç dersleri','Öğrenme planım','Arapça tam kurs'),
  'es':LinaGlobalHomeCopy('Academia Lina Global','Tu próximo paso','Inicia o continúa la práctica','Lecciones iniciales con puntuación máxima en las cuatro actividades','Mi plan de aprendizaje','Curso completo en árabe'),
};

class LinaGlobalHome extends StatelessWidget{
  const LinaGlobalHome({super.key,required this.l,required this.openCourse,required this.openReview,required this.openPlan,required this.openArabic});
  final Learning l;
  final VoidCallback openCourse,openReview,openPlan,openArabic;
  @override Widget build(BuildContext context){
    final language=linaGlobalLanguage(l),copy=linaGlobalHomeCopy[language]!;
    final lesson=linaGlobalLessons[linaGlobalNextLesson(l,language)];
    final mastered=linaGlobalMastered(l,language),due=linaGlobalDue(l,language).length;
    return Directionality(textDirection:language=='ar'?TextDirection.rtl:TextDirection.ltr,child:Scaffold(
      appBar:AppBar(title:Text(copy.title)),
      body:GlassBackdrop(child:SafeArea(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:600),child:ListView(padding:const EdgeInsets.all(16),children:[
        Row(children:[const LinaAvatar(size:54),const SizedBox(width:12),Expanded(child:heading(l.name.isEmpty?copy.title:l.name)),badge(l.level)]),
        const SizedBox(height:12),
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          caption(copy.today),const SizedBox(height:8),heading(lesson.titles[language]!),
          const SizedBox(height:12),
          LinaGlobalSkillProgress(l:l,language:language,lesson:lesson),
          const SizedBox(height:12),
          PrismAction(label:copy.continueLabel,onTap:openCourse,icon:Icons.play_arrow_rounded),
        ])),
        const SizedBox(height:12),
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          caption(copy.progressLabel),heading('$mastered / ${linaGlobalLessons.length}'),
          progress(mastered/linaGlobalLessons.length),
        ])),
        const SizedBox(height:12),
        OutlinedButton.icon(onPressed:openReview,icon:const Icon(Icons.psychology_outlined),label:Text('${linaGlobalMemoryTitle[language]} · $due')),
        const SizedBox(height:8),
        OutlinedButton.icon(onPressed:openPlan,icon:const Icon(Icons.tune),label:Text(copy.plan)),
        const SizedBox(height:16),
        Text(linaGlobalCopy[language]!.notice),
        TextButton.icon(onPressed:openArabic,icon:const Icon(Icons.school_outlined),label:Text(copy.arabic)),
      ])))))));
  }
}

/// Original simulated conversations. Choosing a response is not a speech assessment.
class LinaGlobalDialogueTurn{
  const LinaGlobalDialogueTurn(this.prompt,this.options,this.correct,this.meanings);
  final String prompt;
  final List<String> options;
  final int correct;
  final Map<String,String> meanings;
}
const linaGlobalDialogues=<String,List<LinaGlobalDialogueTurn>>{
  'greetings':[
    LinaGlobalDialogueTurn("Guten Morgen! Wie heißen Sie?",["Ich heiße Lina.","Um neun Uhr.","Eine Fahrkarte, bitte."],0,{"ar":"اسمي لينا.","en":"My name is Lina.","fr":"Je m’appelle Lina.","tr":"Benim adım Lina.","es":"Me llamo Lina.","de":"Lina stellt sich vor."}),
    LinaGlobalDialogueTurn("Freut mich! Woher kommen Sie?",["Das kostet fünf Euro.","Ich komme aus Jordanien.","Ich brauche einen Termin."],1,{"ar":"أنا من الأردن.","en":"I come from Jordan.","fr":"Je viens de Jordanie.","tr":"Ürdün’den geliyorum.","es":"Soy de Jordania.","de":"Ich stamme aus Jordanien."}),
    LinaGlobalDialogueTurn("Auf Wiedersehen!",["Ich bin krank.","Ich arbeite heute.","Auf Wiedersehen!"],2,{"ar":"إلى اللقاء!","en":"Goodbye!","fr":"Au revoir !","tr":"Hoşça kalın!","es":"¡Hasta luego!","de":"Höfliche Verabschiedung."}),
  ],
  'cafe':[
    LinaGlobalDialogueTurn("Guten Tag! Was möchten Sie trinken?",["Ich wohne im zweiten Stock.","Einen Kaffee, bitte.","Ich heiße Lina."],1,{"ar":"قهوة، من فضلك.","en":"A coffee, please.","fr":"Un café, s’il vous plaît.","tr":"Bir kahve, lütfen.","es":"Un café, por favor.","de":"Höfliche Kaffeebestellung."}),
    LinaGlobalDialogueTurn("Mit Zucker oder ohne?",["Der Zug fährt um neun.","Ich suche eine Wohnung.","Ohne Zucker, bitte."],2,{"ar":"بدون سكر، من فضلك.","en":"Without sugar, please.","fr":"Sans sucre, s’il vous plaît.","tr":"Şekersiz, lütfen.","es":"Sin azúcar, por favor.","de":"Bitte keinen Zucker hinzufügen."}),
    LinaGlobalDialogueTurn("Das macht drei Euro. Bar oder mit Karte?",["Mit Karte, bitte.","Bis morgen!","Ich habe Kopfschmerzen."],0,{"ar":"بالبطاقة، من فضلك.","en":"By card, please.","fr":"Par carte, s’il vous plaît.","tr":"Kartla, lütfen.","es":"Con tarjeta, por favor.","de":"Bitte per Karte bezahlen."}),
  ],
  'work':[
    LinaGlobalDialogueTurn("Guten Morgen! Wann beginnt die Besprechung?",["Um zehn Uhr.","Die Küche ist klein.","Ein Glas Wasser, bitte."],0,{"ar":"الساعة العاشرة.","en":"At ten o’clock.","fr":"À dix heures.","tr":"Saat onda.","es":"A las diez.","de":"Beginn um zehn Uhr."}),
    LinaGlobalDialogueTurn("Können Sie mir die Unterlagen schicken?",["Ich habe mich verlaufen.","Ja, ich schicke Ihnen eine E-Mail.","Der Kaffee ist zu teuer."],1,{"ar":"نعم، سأرسل إليكم بريدًا إلكترونيًا.","en":"Yes, I will send you an email.","fr":"Oui, je vous envoie un e-mail.","tr":"Evet, size bir e-posta göndereceğim.","es":"Sí, le enviaré un correo electrónico.","de":"Ich bestätige den Versand per E-Mail."}),
    LinaGlobalDialogueTurn("Vielen Dank für Ihre Hilfe!",["Ich brauche einen Schlüssel.","Wo ist die Apotheke?","Sehr gern!"],2,{"ar":"بكل سرور!","en":"You're very welcome!","fr":"Avec plaisir !","tr":"Memnuniyetle!","es":"¡Con mucho gusto!","de":"Höfliche Antwort auf einen Dank."}),
  ],
  'travel':[
    LinaGlobalDialogueTurn("Guten Tag! Wohin möchten Sie fahren?",["Nach Berlin, bitte.","Ich bin seit gestern krank.","Die Küche ist klein."],0,{"ar":"إلى برلين، من فضلك.","en":"To Berlin, please.","fr":"À Berlin, s’il vous plaît.","tr":"Berlin’e, lütfen.","es":"A Berlín, por favor.","de":"Das Reiseziel ist Berlin."}),
    LinaGlobalDialogueTurn("Der Zug fährt um zehn Uhr. Haben Sie eine Fahrkarte?",["Ich stehe früh auf.","Ja, hier ist meine Fahrkarte.","Ich suche eine Wohnung."],1,{"ar":"نعم، هذه تذكرتي.","en":"Yes, here is my ticket.","fr":"Oui, voici mon billet.","tr":"Evet, işte biletim.","es":"Sí, aquí está mi billete.","de":"Ich zeige meine Fahrkarte."}),
    LinaGlobalDialogueTurn("Der Zug fährt von Gleis vier. Haben Sie noch eine Frage?",["Ohne Zucker, bitte.","Ich arbeite im Büro.","Ja, wo ist Gleis vier?"],2,{"ar":"نعم، أين الرصيف الرابع؟","en":"Yes, where is platform four?","fr":"Oui, où se trouve la voie quatre ?","tr":"Evet, dördüncü peron nerede?","es":"Sí, ¿dónde está la vía cuatro?","de":"Ich frage nach dem Standort von Gleis vier."}),
  ],
  'daily':[
    LinaGlobalDialogueTurn("Wann stehen Sie normalerweise auf?",["Ich stehe um sieben Uhr auf.","Eine Fahrkarte, bitte.","Ich brauche einen Schlüssel."],0,{"ar":"أنهض الساعة السابعة.","en":"I get up at seven.","fr":"Je me lève à sept heures.","tr":"Saat yedide kalkarım.","es":"Me levanto a las siete.","de":"Um sieben verlasse ich das Bett."}),
    LinaGlobalDialogueTurn("Haben Sie morgen um drei Zeit?",["Die Miete ist hoch.","Ja, um drei passt es mir.","Der Kaffee ist kalt."],1,{"ar":"نعم، الساعة الثالثة تناسبني.","en":"Yes, three o’clock works for me.","fr":"Oui, trois heures me conviennent.","tr":"Evet, saat üç bana uygun.","es":"Sí, a las tres me viene bien.","de":"Drei Uhr ist für mich passend."}),
    LinaGlobalDialogueTurn("Gut, dann sehen wir uns morgen.",["Ich verstehe das Wort nicht.","Wo ist die Apotheke?","Bis morgen!"],2,{"ar":"إلى الغد!","en":"See you tomorrow!","fr":"À demain !","tr":"Yarın görüşürüz!","es":"¡Hasta mañana!","de":"Abschied bis zum nächsten Tag."}),
  ],
  'help':[
    LinaGlobalDialogueTurn("Sie sehen etwas verwirrt aus. Kann ich Ihnen helfen?",["Ja, können Sie mir bitte helfen?","Ich habe einen Schlüssel.","Das kostet drei Euro."],0,{"ar":"نعم، هل يمكنكم مساعدتي من فضلكم؟","en":"Yes, could you please help me?","fr":"Oui, pourriez-vous m’aider, s’il vous plaît ?","tr":"Evet, bana yardımcı olabilir misiniz lütfen?","es":"Sí, ¿podría ayudarme, por favor?","de":"Ich bitte höflich um Hilfe."}),
    LinaGlobalDialogueTurn("Natürlich. Sie müssen zuerst dieses Formular ausfüllen.",["Ich wohne im zweiten Stock.","Können Sie das bitte wiederholen?","Eine Fahrkarte nach Berlin."],1,{"ar":"هل يمكنكم تكرار ذلك من فضلكم؟","en":"Could you please repeat that?","fr":"Pourriez-vous répéter cela, s’il vous plaît ?","tr":"Lütfen tekrar eder misiniz?","es":"¿Podría repetirlo, por favor?","de":"Ich bitte darum, das Gesagte zu wiederholen."}),
    LinaGlobalDialogueTurn("Gern. Ist es jetzt verständlicher?",["Die Küche ist klein.","Mit Karte, bitte.","Ja, vielen Dank!"],2,{"ar":"نعم، شكرًا جزيلًا!","en":"Yes, thank you very much!","fr":"Oui, merci beaucoup !","tr":"Evet, çok teşekkür ederim!","es":"¡Sí, muchas gracias!","de":"Ich bestätige und bedanke mich."}),
  ],
  'housing':[
    LinaGlobalDialogueTurn("Guten Tag! Suchen Sie eine Wohnung?",["Ja, ich suche eine kleine Wohnung.","Ich brauche einen Arzttermin.","Der Zug fährt gleich."],0,{"ar":"نعم، أبحث عن شقة صغيرة.","en":"Yes, I am looking for a small apartment.","fr":"Oui, je cherche un petit appartement.","tr":"Evet, küçük bir daire arıyorum.","es":"Sí, busco un piso pequeño.","de":"Ich möchte eine kleine Wohnung finden."}),
    LinaGlobalDialogueTurn("Diese Wohnung ist noch frei.",["Ich lerne Deutsch.","Wie hoch ist die Miete?","Ich stehe um sieben Uhr auf."],1,{"ar":"كم يبلغ الإيجار؟","en":"How much is the rent?","fr":"Quel est le montant du loyer ?","tr":"Kira ne kadar?","es":"¿Cuánto cuesta el alquiler?","de":"Ich frage nach dem Mietpreis."}),
    LinaGlobalDialogueTurn("Die Miete beträgt 600 Euro. Möchten Sie die Wohnung besichtigen?",["Ich heiße Lina.","Ohne Zucker, bitte.","Ja, gern. Wann ist das möglich?"],2,{"ar":"نعم، بكل سرور. متى يمكن ذلك؟","en":"Yes, gladly. When is that possible?","fr":"Oui, volontiers. Quand est-ce possible ?","tr":"Evet, memnuniyetle. Ne zaman mümkün?","es":"Sí, con gusto. ¿Cuándo es posible?","de":"Ich möchte einen Besichtigungstermin vereinbaren."}),
  ],
  'health':[
    LinaGlobalDialogueTurn("Guten Tag! Was fehlt Ihnen?",["Ich habe Kopfschmerzen.","Ich suche eine Wohnung.","Ich arbeite in einem Büro."],0,{"ar":"أعاني من الصداع.","en":"I have a headache.","fr":"J’ai mal à la tête.","tr":"Başım ağrıyor.","es":"Me duele la cabeza.","de":"Mein Kopf tut weh."}),
    LinaGlobalDialogueTurn("Seit wann haben Sie Kopfschmerzen?",["Mit Karte, bitte.","Seit gestern.","Im zweiten Stock."],1,{"ar":"منذ أمس.","en":"Since yesterday.","fr":"Depuis hier.","tr":"Dünden beri.","es":"Desde ayer.","de":"Die Beschwerden begannen gestern."}),
    LinaGlobalDialogueTurn("Möchten Sie einen Termin in unserer Praxis vereinbaren?",["Der Bus fährt um neun.","Das ist zu teuer.","Ja, wann ist ein Termin frei?"],2,{"ar":"نعم، متى يوجد موعد متاح؟","en":"Yes, when is an appointment available?","fr":"Oui, quand un rendez-vous est-il disponible ?","tr":"Evet, ne zaman boş randevu var?","es":"Sí, ¿cuándo hay una cita disponible?","de":"Ich frage nach einem freien Praxistermin."}),
  ],
};
const linaGlobalDialogueTitle={"ar":"محادثة تفاعلية","en":"Interactive conversation","fr":"Conversation interactive","tr":"Etkileşimli konuşma","es":"Conversación interactiva","de":"Interaktiver Dialog"};
const linaGlobalDialogueHint={"ar":"اقرأ أو استمع واختر الرد المناسب. هذه محاكاة وليست تقييمًا للنطق.","en":"Read or listen and select the appropriate reply. This simulation does not assess pronunciation.","fr":"Lisez ou écoutez puis choisissez la réponse adaptée. Cette simulation n’évalue pas la prononciation.","tr":"Oku veya dinle ve uygun yanıtı seç. Bu simülasyon telaffuzu değerlendirmez.","es":"Lee o escucha y elige la respuesta adecuada. Esta simulación no evalúa la pronunciación.","de":"Lies oder höre zu und wähle die passende Antwort. Diese Simulation bewertet keine Aussprache."};
String linaGlobalDialogueKey(String lang,LinaGlobalLesson lesson)=>'studio.lina.global.dialogue.v1.$lang.${lesson.id}';
int? linaGlobalDialogueBest(Learning l,String lang,LinaGlobalLesson lesson){
  final turns=linaGlobalDialogues[lesson.id],n=l.prefs.getInt(linaGlobalDialogueKey(lang,lesson));
  return turns!=null&&n!=null&&n>=0&&n<=turns.length?n:null;
}
Future<void> saveLinaGlobalDialogue(Learning l,String lang,LinaGlobalLesson lesson,int score)async{
  final turns=linaGlobalDialogues[lesson.id];
  if(turns==null||!linaGlobalLanguages.containsKey(lang)||score<0||score>turns.length)throw ArgumentError('Invalid dialogue score');
  if(!await l.prefs.setInt(linaGlobalDialogueKey(lang,lesson),math.max(score,linaGlobalDialogueBest(l,lang,lesson)??0)))throw StateError('Save failed');
}
class LinaGlobalDialogue extends StatefulWidget{
  const LinaGlobalDialogue({super.key,required this.l,required this.language,required this.lesson});
  final Learning l;
  final String language;
  final LinaGlobalLesson lesson;
  @override State<LinaGlobalDialogue> createState()=>_LinaGlobalDialogueState();
}
class _LinaGlobalDialogueState extends State<LinaGlobalDialogue>{
  int at=0,score=0;
  int? choice;
  bool saving=false;
  String error='';
  String get lang=>widget.language;
  List<LinaGlobalDialogueTurn> get turns=>linaGlobalDialogues[widget.lesson.id]!;
  void choose(int i){
    if(choice!=null||saving||at>=turns.length)return;
    setState((){choice=i;if(i==turns[at].correct)score++;});
  }
  Future<void> advance()async{
    if(choice==null||saving||at>=turns.length)return;
    if(at+1<turns.length){setState((){at++;choice=null;});return;}
    setState((){saving=true;error='';});
    try{await saveLinaGlobalDialogue(widget.l,lang,widget.lesson,score);if(mounted)setState(()=>at++);}
    catch(_){if(mounted)setState(()=>error=linaGlobalSaveError[lang]!);}
    finally{if(mounted)setState(()=>saving=false);}
  }
  @override Widget build(BuildContext context){
    final copy=linaGlobalCopy[lang]!,item=at<turns.length?turns[at]:null;
    return Directionality(textDirection:lang=='ar'?TextDirection.rtl:TextDirection.ltr,child:Scaffold(
      appBar:AppBar(title:Text(linaGlobalDialogueTitle[lang]!)),
      body:GlassBackdrop(child:SafeArea(child:ListView(padding:const EdgeInsets.all(16),children:[
        heading(widget.lesson.titles[lang]!),
        caption(linaGlobalDialogueHint[lang]!),
        const SizedBox(height:12),progress(at/turns.length),
        for(var i=0;i<at&&i<turns.length;i++)Padding(padding:const EdgeInsets.only(bottom:8),child:GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          german(turns[i].prompt),german(turns[i].options[turns[i].correct]),
        ]))),
        if(item!=null)...[
          GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            Row(children:[const LinaAvatar(size:40),const SizedBox(width:8),Expanded(child:german(item.prompt,size:20)),IconButton(tooltip:copy.listen,onPressed:()=>speak(context,item.prompt),icon:const Icon(Icons.volume_up_outlined))]),
            for(var i=0;i<item.options.length;i++)OutlinedButton(onPressed:choice!=null||saving?null:()=>choose(i),child:Text(item.options[i],textDirection:TextDirection.ltr)),
            if(choice!=null)...[
              Text(choice==item.correct?copy.correct:linaGlobalModel[lang]!),
              german(item.options[item.correct],size:20),
              Text(item.meanings[lang]!),
              TextButton.icon(onPressed:()=>speak(context,item.options[item.correct]),icon:const Icon(Icons.volume_up_outlined),label:Text(copy.listen)),
            ],
          ])),
          if(error.isNotEmpty)Text(error),
          PrismAction(label:copy.next,onTap:choice==null||saving?null:advance,icon:Icons.arrow_forward_rounded),
        ]else...[
          GlassPanel(child:Column(children:[heading(copy.done),Text('$score / ${turns.length}')])),
          OutlinedButton(onPressed:()=>Navigator.pop(context),child:Text(linaGlobalSectionTitle[lang]!)),
        ],
      ]))),
    ));
  }
}
class LinaGlobalPage extends StatefulWidget{
  const LinaGlobalPage({super.key,required this.l,this.initialLocale,this.initialLesson=0});
  final int initialLesson;
  final Learning l;
  final String? initialLocale;
  @override State<LinaGlobalPage> createState()=>_LinaGlobalPageState();
}
class _LinaGlobalPageState extends State<LinaGlobalPage>{
  late String language=linaGlobalLanguage(widget.l,initialLocale:widget.initialLocale);
  int index=0,score=0;
  late int lessonIndex=widget.initialLesson.clamp(0,linaGlobalLessons.length-1).toInt();
  LinaGlobalLesson get lesson=>linaGlobalLessons[lessonIndex];
  List<LinaGlobalWord> get words=>lesson.words;
  String status='';
  bool practice=false,correct=false,busy=false,writing=false,checked=false;
  final typed=TextEditingController();
  String? chosen;
  @override void dispose(){typed.dispose();super.dispose();}
  void resetRound(){index=0;score=0;practice=false;correct=false;checked=false;chosen=null;status='';typed.clear();}
  void begin(bool mode){if(busy)return;setState((){resetRound();writing=mode;practice=true;});}
  void checkWriting({bool skip=false}){
    if(busy||checked||(!skip&&typed.text.trim().isEmpty))return;
    FocusScope.of(context).unfocus();
    setState((){checked=true;correct=!skip&&linaGlobalAcceptsWriting(words[index],typed.text);if(correct)score++;});
  }
  Future<void> select(String value)async{
    if(busy||!linaGlobalLanguages.containsKey(value))return;
    setState(()=>busy=true);
    try{
      if(!await widget.l.prefs.setString(linaGlobalLanguageKey,value))throw StateError('Save failed');
      if(mounted)setState((){language=value;resetRound();});
    }catch(_){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(linaGlobalSaveError[language]!)));
    }finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> advance()async{
    if(busy||!(writing?checked:correct))return;
    if(index+1<words.length){setState((){index++;correct=false;checked=false;chosen=null;typed.clear();});return;}
    setState((){busy=true;status='';});
    try{
      await saveLinaGlobalBest(widget.l,language,lesson,score,writing:writing);
      if(mounted)setState(()=>index++);
    }catch(_){if(mounted)setState(()=>status=linaGlobalSaveError[language]!);}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context){
    final copy=linaGlobalCopy[language]!,done=index>=words.length;
    final word=done?null:words[index];
    final options=done?<String>[]:[for(final offset in [1,0,2])words[(index+offset)%words.length].meanings[language]!];
    if(!done){final rotation=(index+lessonIndex)%options.length;for(var i=0;i<rotation;i++){options.add(options.removeAt(0));}}
    return Directionality(textDirection:language=='ar'?TextDirection.rtl:TextDirection.ltr,child:Scaffold(
      appBar:AppBar(title:Text(copy.title)),
      body:GlassBackdrop(child:SafeArea(child:ListView(padding:const EdgeInsets.all(16),children:[
        heading(copy.choose),
        const SizedBox(height:8),
        Wrap(spacing:8,runSpacing:6,children:[for(final e in linaGlobalLanguages.entries)
          ChoiceChip(label:Text(e.value),selected:e.key==language,onSelected:busy?null:(_)=>select(e.key))]),
        const SizedBox(height:12),
        Text(copy.notice,style:TextStyle(color:auroraMuted(context))),
        const SizedBox(height:12),
        if(!practice)...[
          heading(linaGlobalSectionTitle[language]!),
          const SizedBox(height:8),
          OutlinedButton.icon(onPressed:busy?null:()async{
            await Navigator.push(context,MaterialPageRoute(builder:(_)=>LinaGlobalMemory(l:widget.l,language:language)));
            if(mounted)setState((){});
          },icon:const Icon(Icons.psychology_outlined),label:Text('${linaGlobalMemoryTitle[language]} · ${linaGlobalDue(widget.l,language).length}')),
          const SizedBox(height:8),
          Wrap(spacing:6,runSpacing:4,children:[for(final e in linaGlobalLessons.indexed)
            ChoiceChip(label:Text('${e.$1+1}. ${e.$2.titles[language]}'),selected:lessonIndex==e.$1,onSelected:busy?null:(_)=>setState((){lessonIndex=e.$1;resetRound();}))]),
        ],
        const SizedBox(height:8),
        heading(lesson.titles[language]!),
        if(linaGlobalBest(widget.l,language,lesson) case final best?)caption('${copy.practice}: $best / ${words.length}'),
        if(linaGlobalBest(widget.l,language,lesson,writing:true) case final best?)caption('${linaGlobalWritingLabel[language]}: $best / ${words.length}'),
        if(linaGlobalListeningBest(widget.l,language,lesson) case final best?)caption('${linaGlobalListeningTitle[language]}: $best / ${words.length}'),
        if(linaGlobalGrammarBest(widget.l,language,lesson) case final best?)caption('${linaGlobalGrammarPractice[language]}: $best / ${linaGlobalGrammarItems[lesson.id]!.length}'),
        if(!practice)...[
          if(linaGlobalDialogues.containsKey(lesson.id))...[
            OutlinedButton.icon(onPressed:busy?null:()async{
              await Navigator.push(context,MaterialPageRoute(builder:(_)=>LinaGlobalDialogue(l:widget.l,language:language,lesson:lesson)));
              if(mounted)setState((){});
            },icon:const Icon(Icons.forum_outlined),label:Text(linaGlobalDialogueTitle[language]!)),
            if(linaGlobalDialogueBest(widget.l,language,lesson) case final best?)caption('$best / ${linaGlobalDialogues[lesson.id]!.length}'),
          ],
          GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            heading(linaGlobalGrammarLabel[language]!),
            const SizedBox(height:6),
            Text(linaGlobalGrammarNotes[lesson.id]![language]!),
            const SizedBox(height:8),
            OutlinedButton.icon(onPressed:busy?null:()async{
              await Navigator.push(context,MaterialPageRoute(builder:(_)=>LinaGlobalGrammar(l:widget.l,language:language,lesson:lesson)));
              if(mounted)setState((){});
            },icon:const Icon(Icons.school_outlined),label:Text(linaGlobalGrammarPractice[language]!)),
          ])),
          for(final w in words)Padding(padding:const EdgeInsets.only(top:8),child:GlassPanel(child:Row(children:[
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[german(w.de),Text(w.meanings[language]!) ])),
            IconButton(tooltip:copy.listen,onPressed:()=>speak(context,w.de),icon:const Icon(Icons.volume_up_outlined)),
          ]))),
          const SizedBox(height:12),
          PrismAction(label:copy.practice,icon:Icons.play_arrow_rounded,onTap:busy?null:()=>begin(false)),
          const SizedBox(height:8),
          OutlinedButton.icon(onPressed:busy?null:()=>begin(true),icon:const Icon(Icons.edit_outlined),label:Text(linaGlobalWritingLabel[language]!)),
          const SizedBox(height:6),
          OutlinedButton.icon(onPressed:busy?null:()async{
            await Navigator.push(context,MaterialPageRoute(builder:(_)=>LinaGlobalListening(l:widget.l,language:language,lesson:lesson)));
            if(mounted)setState((){});
          },icon:const Icon(Icons.headphones),label:Text(linaGlobalListeningTitle[language]!)),
        ]else if(done)...[
          GlassPanel(child:Column(children:[Icon(Icons.check_circle_outline,size:48,color:auroraAccent(context)),heading(copy.done),Text('$score / ${words.length}')])),
          const SizedBox(height:12),OutlinedButton(onPressed:()=>setState(resetRound),child:Text(linaGlobalSectionTitle[language]!)),
        ]else...[
          progress(index/words.length),
          const SizedBox(height:10),
          GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            if(writing)...[
              heading(linaGlobalWritingLabel[language]!),
              Text(word!.meanings[language]!,style:const TextStyle(fontSize:20)),
              const SizedBox(height:8),
              TextField(controller:typed,enabled:!checked&&!busy,textDirection:TextDirection.ltr,
                autocorrect:false,enableSuggestions:false,onChanged:(_)=>setState((){}),
                decoration:const InputDecoration(labelText:'Deutsch',border:OutlineInputBorder())),
              if(!checked)...[
                const SizedBox(height:8),
                FilledButton(onPressed:typed.text.trim().isEmpty?null:()=>checkWriting(),child:Text(linaGlobalCheck[language]!)),
                TextButton(onPressed:()=>checkWriting(skip:true),child:Text(linaGlobalForgot[language]!)),
              ]else...[
                const SizedBox(height:8),
                Text(correct?copy.correct:linaGlobalCompare[language]!),
                caption(linaGlobalModel[language]!),
                german(word.de,size:22),
                TextButton.icon(onPressed:()=>speak(context,word.de),icon:const Icon(Icons.volume_up_outlined),label:Text(copy.listen)),
              ],
            ]else...[
            german(word!.de,size:25),
            const SizedBox(height:8),
            for(final option in options)OutlinedButton(onPressed:correct?null:()=>setState((){
              if(chosen==null&&option==word.meanings[language])score++;
              chosen=option;correct=option==word.meanings[language];
            }),child:Text(option)),
            if(chosen!=null)Text(correct?copy.correct:copy.retry),
            ],
            if(status.isNotEmpty)Text(status),
            if(writing?checked:correct)PrismAction(label:copy.next,icon:Icons.arrow_forward,onTap:busy?null:advance),
          ])),
        ],
      ]))),
    ));
  }
}

const linaGlobalListeningTitle={'ar':'اختبر الاستماع','en':'Listening practice','fr':'Exercice d’écoute','tr':'Dinleme alıştırması','es':'Práctica auditiva','de':'Hörverstehen'};
const linaGlobalListeningHint={'ar':'استمع بالألمانية ثم اختر المعنى. يمكنك تجاوز السؤال.','en':'Listen in German, then choose the meaning. You can skip a question.','fr':'Écoutez en allemand, puis choisissez le sens. Vous pouvez passer une question.','tr':'Almanca dinle ve anlamı seç. Soruyu geçebilirsin.','es':'Escucha en alemán y elige el significado. Puedes omitir una pregunta.','de':'Höre auf Deutsch und wähle die Bedeutung. Du kannst eine Frage überspringen.'};
const linaGlobalAudioUnavailable={'ar':'الصوت الألماني غير متاح. يمكنك تجاوز السؤال.','en':'German audio is unavailable. You can skip this question.','fr':'Audio allemand indisponible. Vous pouvez passer la question.','tr':'Almanca ses kullanılamıyor. Soruyu geçebilirsin.','es':'Audio alemán no disponible. Puedes omitir la pregunta.','de':'Deutscher Ton nicht verfügbar. Du kannst die Frage überspringen.'};
const linaGlobalSkip={'ar':'تجاوز السؤال','en':'Skip question','fr':'Passer la question','tr':'Soruyu geç','es':'Omitir pregunta','de':'Frage überspringen'};
String linaGlobalListeningKey(String lang,LinaGlobalLesson lesson)=>'studio.lina.global.listening.v1.$lang.${lesson.id}';
int? linaGlobalListeningBest(Learning l,String lang,LinaGlobalLesson lesson){
  final n=l.prefs.getInt(linaGlobalListeningKey(lang,lesson));
  return n!=null&&n>=0&&n<=lesson.words.length?n:null;
}
Future<void> saveLinaGlobalListening(Learning l,String lang,LinaGlobalLesson lesson,int score)async{
  if(!linaGlobalLanguages.containsKey(lang)||score<0||score>lesson.words.length)throw ArgumentError('Invalid score');
  if(!await l.prefs.setInt(linaGlobalListeningKey(lang,lesson),math.max(score,linaGlobalListeningBest(l,lang,lesson)??0)))throw StateError('Save failed');
}
class LinaGlobalListening extends StatefulWidget{
  const LinaGlobalListening({super.key,required this.l,required this.language,required this.lesson,this.playOverride});
  final Learning l;
  final String language;
  final LinaGlobalLesson lesson;
  final Future<bool> Function(String)? playOverride;
  @override State<LinaGlobalListening> createState()=>_LinaGlobalListeningState();
}
class _LinaGlobalListeningState extends State<LinaGlobalListening> with WidgetsBindingObserver{
  final tts=FlutterTts();
  int index=0,score=0,generation=0;
  bool heard=false,playing=false,checked=false,right=false,saving=false;
  String status='';
  List<LinaGlobalWord> get words=>widget.lesson.words;
  String get lang=>widget.language;
  @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);}
  void stop(){
    generation++;
    if(mounted&&playing)setState(()=>playing=false);
    if(widget.playOverride==null)unawaited(tts.stop().timeout(const Duration(seconds:2)).then<void>((_){}).catchError((Object _){}));
  }
  @override void didChangeAppLifecycleState(AppLifecycleState state){if(state!=AppLifecycleState.resumed&&playing)stop();}
  @override void dispose(){
    WidgetsBinding.instance.removeObserver(this);generation++;
    if(playing&&widget.playOverride==null)unawaited(tts.stop().timeout(const Duration(seconds:2)).then<void>((_){}).catchError((Object _){}));
    super.dispose();
  }
  Future<void> play()async{
    if(playing||checked||saving||index>=words.length)return;
    final token=++generation,phrase=words[index].de;
    setState((){playing=true;status='';});
    try{
      if(widget.playOverride!=null){
        if(!await widget.playOverride!(phrase).timeout(const Duration(seconds:20)))throw StateError('Unavailable');
      }else{
        final available=await tts.isLanguageAvailable('de-DE').timeout(const Duration(seconds:5));
        if(available!=true&&available!=1)throw StateError('Unavailable');
        await tts.setLanguage('de-DE').timeout(const Duration(seconds:5));
        await tts.setSpeechRate(.43).timeout(const Duration(seconds:5));
        await tts.awaitSpeakCompletion(true).timeout(const Duration(seconds:5));
        if(!mounted||token!=generation)return;
        final result=await tts.speak(phrase).timeout(const Duration(seconds:20));
        if(result!=true&&result!=1)throw StateError('Unavailable');
      }
      if(mounted&&token==generation)setState(()=>heard=true);
    }catch(_){
      if(mounted&&token==generation){
        stop();
        setState(()=>status=linaGlobalAudioUnavailable[lang]!);
      }
    }finally{if(mounted&&token==generation)setState(()=>playing=false);}
  }
  void answer(String? value){
    if(checked||playing||saving||(!heard&&value!=null))return;
    setState((){checked=true;right=value!=null&&value==words[index].meanings[lang];if(right)score++;status='';});
  }
  Future<void> advance()async{
    if(!checked||saving)return;
    if(index+1<words.length){setState((){index++;heard=false;checked=false;right=false;status='';});return;}
    setState(()=>saving=true);
    try{
      await saveLinaGlobalListening(widget.l,lang,widget.lesson,score);
      if(mounted)setState(()=>index++);
    }catch(_){if(mounted)setState(()=>status=linaGlobalSaveError[lang]!);}
    finally{if(mounted)setState(()=>saving=false);}
  }
  @override Widget build(BuildContext context){
    final copy=linaGlobalCopy[lang]!,done=index>=words.length;
    final options=done?<String>[]:[for(final offset in [0,1,2])words[(index+offset)%words.length].meanings[lang]!];
    if(!done){for(var n=0;n<(index+1)%3;n++)options.add(options.removeAt(0));}
    return Directionality(textDirection:lang=='ar'?TextDirection.rtl:TextDirection.ltr,child:Scaffold(
      appBar:AppBar(title:Text(linaGlobalListeningTitle[lang]!)),
      body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
        heading(widget.lesson.titles[lang]!),
        if(done)...[
          const SizedBox(height:12),heading(copy.done),Text('$score / ${words.length}'),
          const SizedBox(height:12),fullButton(linaGlobalSectionTitle[lang]!,()=>Navigator.pop(context)),
        ]else...[
          const SizedBox(height:8),progress(index/words.length),caption('${index+1} / ${words.length}'),
          const SizedBox(height:12),Text(linaGlobalListeningHint[lang]!),
          if(!checked)...[
            OutlinedButton.icon(onPressed:playing?stop:play,icon:Icon(playing?Icons.stop:Icons.volume_up_outlined),label:Text(playing?linaGlobalStop[lang]!:copy.listen)),
            for(final option in options)OutlinedButton(onPressed:!heard||playing?null:()=>answer(option),child:Text(option)),
            TextButton(onPressed:playing?null:()=>answer(null),child:Text(linaGlobalSkip[lang]!)),
          ]else...[
            Text(right?copy.correct:linaGlobalCompare[lang]!),
            german(words[index].de),Text(words[index].meanings[lang]!),
            fullButton(copy.next,saving?null:advance),
          ],
          if(status.isNotEmpty)Text(status),
        ],
      ])),
    ));
  }
}

const linaGlobalMemoryTitle={'ar':'ذاكرة لينا','en':'Lina Memory','fr':'Mémoire Lina','tr':'Lina Hafıza','es':'Memoria Lina','de':'Lina Gedächtnis'};
const linaGlobalMemoryHint={'ar':'حاول تذكّر العبارة ثم اكشفها. اختر تقييمك بصدق.','en':'Recall the phrase, then reveal it. Rate your own recall.','fr':'Rappelez-vous la phrase, puis affichez-la. Évaluez votre mémoire.','tr':'İfadeyi hatırla, sonra göster. Kendini değerlendir.','es':'Recuerda la frase y muéstrala. Evalúa tu recuerdo.','de':'Erinnere dich an den Satz, decke ihn auf und bewerte dich selbst.'};
const linaGlobalReveal={'ar':'اعرض العبارة','en':'Reveal answer','fr':'Afficher la réponse','tr':'Cevabı göster','es':'Mostrar respuesta','de':'Antwort zeigen'};
const linaGlobalRemember={'ar':'تذكّرتها','en':'I remembered','fr':'Je m’en souviens','tr':'Hatırladım','es':'Lo recordé','de':'Ich wusste es'};
const linaGlobalNoDue={'ar':'لا توجد بطاقات مستحقة. أكمل تدريبًا في أحد الدروس أولًا، أو عد عند موعد المراجعة.','en':'No cards due. Complete a lesson practice first, or return when reviews are due.','fr':'Aucune carte à revoir. Terminez un exercice ou revenez à la date prévue.','tr':'Tekrar zamanı gelen kart yok. Bir alıştırmayı tamamla veya tekrar zamanı gelince dön.','es':'No hay tarjetas pendientes. Completa una práctica o vuelve cuando toque repasar.','de':'Keine Karten fällig. Schließe zuerst eine Übung ab oder komme zum Wiederholungstermin zurück.'};
const linaGlobalStop={'ar':'إيقاف','en':'Stop','fr':'Arrêter','tr':'Durdur','es':'Detener','de':'Stopp'};
class LinaGlobalCard{
  const LinaGlobalCard(this.lesson,this.word);
  final LinaGlobalLesson lesson;
  final LinaGlobalWord word;
  String get id=>'${lesson.id}.${base64Url.encode(utf8.encode(word.de))}';
}
String linaGlobalMemoryKey(String lang,LinaGlobalCard card)=>'studio.lina.global.memory.v1.$lang.${card.id}';
({int stage,String due})? linaGlobalSchedule(Learning l,String lang,LinaGlobalCard card){
  try{
    final raw=jsonDecode(l.prefs.getString(linaGlobalMemoryKey(lang,card))??'null');
    if(raw is! Map||raw['stage'] is! int||raw['due'] is! String)return null;
    final stage=raw['stage'] as int,due=raw['due'] as String;
    final date=DateTime.tryParse(due);
    if(stage<0||stage>5||date==null||Learning.date(date)!=due)return null;
    return (stage:stage,due:due);
  }catch(_){return null;}
}
List<LinaGlobalCard> linaGlobalDue(Learning l,String lang,{DateTime? now,int limit=30}){
  if(!linaGlobalLanguages.containsKey(lang)||limit<=0)return [];
  final today=Learning.date(now??DateTime.now());
  final cards=<LinaGlobalCard>[];
  for(final lesson in linaGlobalLessons){
    final practiced=linaGlobalBest(l,lang,lesson)!=null||linaGlobalBest(l,lang,lesson,writing:true)!=null||linaGlobalListeningBest(l,lang,lesson)!=null;
    for(final word in lesson.words){
      final card=LinaGlobalCard(lesson,word),plan=linaGlobalSchedule(l,lang,LinaGlobalCard(lesson,word));
      if((practiced||plan!=null)&&(plan==null||plan.due.compareTo(today)<=0))cards.add(card);
    }
  }
  int priority(LinaGlobalCard c){
    final plan=linaGlobalSchedule(l,lang,c);
    return plan==null?2:plan.stage==0?0:1;
  }
  cards.sort((a,b){
    final p=priority(a).compareTo(priority(b));
    if(p!=0)return p;
    final d=(linaGlobalSchedule(l,lang,a)?.due??'').compareTo(linaGlobalSchedule(l,lang,b)?.due??'');
    return d==0?a.id.compareTo(b.id):d;
  });
  return cards.take(limit).toList(growable:false);
}
Future<void> linaGlobalRate(Learning l,String lang,LinaGlobalCard card,bool known,{DateTime? now})async{
  final date=now??DateTime.now(),today=Learning.date(date);
  if(!linaGlobalDue(l,lang,now:date).any((c)=>c.id==card.id))throw StateError('Card not due');
  final old=linaGlobalSchedule(l,lang,card);
  if(old!=null&&old.due.compareTo(today)>0)throw StateError('Card not due');
  final stage=known?math.min((old?.stage??0)+1,5):0;
  const intervals=[0,1,3,7,14,30];
  final due=Learning.date(DateTime(date.year,date.month,date.day+intervals[stage]));
  if(!await l.prefs.setString(linaGlobalMemoryKey(lang,card),jsonEncode({'stage':stage,'due':due})))throw StateError('Save failed');
}
class LinaGlobalMemory extends StatefulWidget{
  const LinaGlobalMemory({super.key,required this.l,required this.language});
  final Learning l;
  final String language;
  @override State<LinaGlobalMemory> createState()=>_LinaGlobalMemoryState();
}
class _LinaGlobalMemoryState extends State<LinaGlobalMemory>{
  late final cards=linaGlobalDue(widget.l,widget.language,limit:10);
  int index=0,remembered=0;
  bool revealed=false,busy=false;
  String status='';
  Future<void> rate(bool known)async{
    if(busy||!revealed||index>=cards.length)return;
    setState(()=>busy=true);
    try{
      await linaGlobalRate(widget.l,widget.language,cards[index],known);
      if(mounted)setState((){index++;if(known)remembered++;revealed=false;status='';});
    }catch(_){if(mounted)setState(()=>status=linaGlobalSaveError[widget.language]!);}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context){
    final lang=widget.language,copy=linaGlobalCopy[widget.language]!,done=index>=cards.length;
    return Directionality(textDirection:lang=='ar'?TextDirection.rtl:TextDirection.ltr,child:Scaffold(
      appBar:AppBar(title:Text(linaGlobalMemoryTitle[lang]!)),
      body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
        if(done)...[
          heading(cards.isEmpty?linaGlobalMemoryTitle[lang]!:copy.done),
          const SizedBox(height:8),
          Text(cards.isEmpty?linaGlobalNoDue[lang]!:'$remembered / ${cards.length}'),
          const SizedBox(height:12),
          fullButton(linaGlobalSectionTitle[lang]!,()=>Navigator.pop(context)),
        ]else...[
          progress(index/cards.length),caption('${index+1} / ${cards.length}'),
          const SizedBox(height:10),Text(linaGlobalMemoryHint[lang]!),
          const SizedBox(height:12),
          GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            heading(cards[index].word.meanings[lang]!),
            const SizedBox(height:8),
            if(!revealed)fullButton(linaGlobalReveal[lang]!,()=>setState(()=>revealed=true),icon:Icons.visibility_outlined)
            else...[
              german(cards[index].word.de,size:24),
              TextButton.icon(onPressed:busy?null:()=>speak(context,cards[index].word.de),icon:const Icon(Icons.volume_up_outlined),label:Text(copy.listen)),
              fullButton(linaGlobalRemember[lang]!,busy?null:()=>rate(true)),
              TextButton(onPressed:busy?null:()=>rate(false),child:Text(linaGlobalForgot[lang]!)),
            ],
            if(status.isNotEmpty)Text(status),
          ])),
        ],
      ])),
    ));
  }
}
