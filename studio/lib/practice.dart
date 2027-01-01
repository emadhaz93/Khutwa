part of 'main.dart';

class Turn {
  const Turn(this.question,this.translation,this.options,this.correct,this.explanation,{this.task});
  final String? task;
  final String question,translation,explanation;
  final List<String> options;
  final int correct;
}
class Scenario {
  const Scenario(this.id,this.title,this.role,this.image,this.level,this.turns);
  final String id,title,role,image,level;
  final List<Turn> turns;
}
const scenarios=<Scenario>[
  Scenario('intro','التعارف لأول مرة','لينا','A1-01.webp','A1',[
    Turn('Hallo! Wie heißt du?','مرحبًا! ما اسمك؟',['Ich heiße Omar.','Ich wohne in Berlin.'],0,'Ich heiße … تعني اسمي …'),
    Turn('Woher kommst du?','من أين أنت؟',['Ich komme aus Jordanien.','Guten Abend.'],0,'Ich komme aus … تعني أنا من …'),
    Turn('Freut mich!','تشرفت بمعرفتك!',['Ein Wasser, bitte.','Mich auch!'],1,'Mich auch تعني وأنا أيضًا.')
  ]),
  Scenario('order','طلب مشروب في المقهى','النادل','A1-04.webp','A1',[
    Turn('Was möchten Sie trinken?','ماذا تود أن تشرب؟',['Einen Kaffee, bitte.','Ein Wasser, bitte.','Die Rechnung, bitte.'],0,'القهوة هنا مفعول به، واسمها مذكّر. لذا نستخدم einen مع Kaffee.'),
    Turn('Mit Milch oder ohne Milch?','مع الحليب أم بدونه؟',['Wo ist der Bahnhof?','Mit Milch, bitte.'],1,'Mit Milch تعني مع الحليب.'),
    Turn('Das macht drei Euro.','المجموع ثلاثة يورو.',['Hier, bitte. Danke!','Ich komme aus Jordanien.'],0,'Hier, bitte تعني تفضل.')
  ]),
  Scenario('travel','شراء تذكرة القطار','موظف التذاكر','A1-11.webp','A1',[
    Turn('Guten Tag! Wohin möchten Sie fahren?','إلى أين تريد السفر؟',['Nach Berlin, bitte.','Ich trinke Wasser.'],0,'Nach Berlin تعني إلى برلين.'),
    Turn('Hin und zurück?','ذهاب وعودة؟',['Ich heiße Omar.','Nur hin, bitte.'],1,'Nur hin تعني ذهاب فقط.'),
    Turn('Hier ist Ihre Fahrkarte.','هذه تذكرتك.',['Vielen Dank!','Mit Milch, bitte.'],0,'Vielen Dank تعني شكرًا جزيلًا.')
  ]),
  Scenario('shop','شراء الملابس','موظفة المتجر','A1-08.webp','A1',[
    Turn('Guten Tag! Kann ich Ihnen helfen?','نهارك سعيد، هل أستطيع مساعدتك؟',['Ich suche eine Jacke.','Ich habe Kopfschmerzen.'],0,'Ich suche … تعني أبحث عن …'),
    Turn('Welche Größe brauchen Sie?','أي مقاس تحتاج؟',['Um acht Uhr.','Größe M, bitte.'],1,'Größe تعني المقاس.'),
    Turn('Möchten Sie die Jacke anprobieren?','هل تريد تجربة السترة؟',['Ja, gern.','Ich wohne hier.'],0,'anprobieren تعني تجربة الملابس.')
  ]),
  Scenario('doctor','زيارة الطبيب','الطبيب','A1-12.webp','A1',[
    Turn('Was fehlt Ihnen?','ممّ تعاني؟',['Ich habe Fieber.','Ich möchte einen Kaffee.'],0,'Ich habe Fieber تعني لدي حمى.'),
    Turn('Seit wann haben Sie Fieber?','منذ متى لديك حمى؟',['Seit gestern.','Nach Berlin.'],0,'Seit gestern = منذ الأمس.'),
    Turn('Haben Sie auch Husten?','هل لديك سعال أيضًا؟',['Um neun Uhr.','Ja, ein bisschen.'],1,'ein bisschen تعني قليلًا.')
  ]),
  Scenario('work','مقابلة عمل قصيرة','مسؤول التوظيف','B2-01.webp','A2',[
    Turn('Erzählen Sie etwas über sich.','حدثني قليلًا عن نفسك.',['Ich habe zwei Jahre Berufserfahrung.','Die Rechnung, bitte.'],0,'Berufserfahrung تعني الخبرة المهنية.'),
    Turn('Warum möchten Sie bei uns arbeiten?','لماذا تريد العمل لدينا؟',['Das macht zehn Euro.','Ich möchte mich beruflich weiterentwickeln.'],1,'sich weiterentwickeln تعني يطور نفسه.'),
    Turn('Wann könnten Sie anfangen?','متى يمكنك البدء؟',['Ab nächster Woche.','Mit Milch, bitte.'],0,'Ab nächster Woche = ابتداءً من الأسبوع القادم.')
  ]),
  Scenario('housing','البحث عن سكن','صاحب الشقة','A2-01.webp','A2',[
    Turn('Interessieren Sie sich für die Wohnung?','هل أنت مهتم بالشقة؟',['Ja, wie hoch ist die Miete?','Ich brauche einen Arzt.'],0,'Wie hoch ist die Miete? تعني كم الإيجار؟'),
    Turn('Die Miete beträgt 600 Euro im Monat.','الإيجار 600 يورو شهريًا.',['Sind die Nebenkosten enthalten?','Guten Appetit!'],0,'Nebenkosten هي التكاليف الإضافية.'),
    Turn('Wann möchten Sie die Wohnung besichtigen?','متى تريد معاينة الشقة؟',['Ich habe zwei Brüder.','Am Freitag, wenn das möglich ist.'],1,'besichtigen تعني يعاين أو يزور المكان.')
  ]),
  Scenario('appointment','حجز موعد رسمي','موظفة الاستقبال','A1-05.webp','A2',[
    Turn('Guten Tag, was kann ich für Sie tun?','نهارك سعيد، كيف يمكنني مساعدتك؟',['Ich möchte einen Termin vereinbaren.','Ich hätte gern einen Tee.'],0,'einen Termin vereinbaren = يحجز موعدًا.'),
    Turn('Passt Ihnen Dienstag um zehn Uhr?','هل يناسبك الثلاثاء الساعة العاشرة؟',['Die Jacke ist zu groß.','Ja, das passt mir gut.'],1,'Das passt mir gut = هذا يناسبني.'),
    Turn('Bringen Sie bitte Ihren Ausweis mit.','أحضر هويتك من فضلك.',['In Ordnung, vielen Dank.','Ich esse kein Fleisch.'],0,'mitbringen = يحضر معه.')
  ]),
  Scenario('complaint_b1','الشكوى من خدمة','موظف خدمة العملاء','A1-08.webp','B1',[
    Turn('Was genau ist mit Ihrer Bestellung passiert?','ماذا حدث لطلبك تحديدًا؟',[
      'Die Bestellung ist zwei Tage zu spät angekommen.','Ich habe gestern eine neue Bestellung aufgegeben.','Die Bestellung kommt bestimmt morgen.'
    ],0,'تصف جملة ist … angekommen حدثًا انتهى، وتحدّد zu spät المشكلة.',task:'وضّح أن الطلب وصل متأخرًا يومين.'),
    Turn('Wir könnten Ihnen einen Gutschein anbieten.','يمكننا أن نقدّم لك قسيمة شراء.',[
      'Vielen Dank, ich nehme den Gutschein gern an.','Wäre stattdessen eine Rückerstattung möglich?','Ich brauche keine weitere Auskunft.'
    ],1,'تُستخدم Wäre … möglich? لطلب بديل بأدب، وstattdessen تعني بدلًا من ذلك.',task:'اطلب استرداد المبلغ بدل القسيمة.'),
    Turn('Wir prüfen das und melden uns bei Ihnen.','سنراجع الأمر ونتواصل معك.',[
      'Dann ist die Sache bereits erledigt.','Ich werde mich nicht mehr melden.','Bis wann kann ich mit einer Antwort rechnen?'
    ],2,'تسأل Bis wann عن الموعد النهائي، دون افتراض أن الشكوى حُلّت بالفعل.',task:'اسأل عن موعد الرد المتوقع.')
  ]),
  Scenario('meeting_b2','التفاوض على موعد تسليم','زميل العمل','B2-01.webp','B2',[
    Turn('Können wir die Ergebnisse schon am Montag vorstellen?','هل يمكننا عرض النتائج يوم الاثنين؟',[
      'Montag ist ausgeschlossen, darüber diskutiere ich nicht.','Grundsätzlich ja, sofern wir die Daten bis Freitag geprüft haben.','Ja, die Daten wurden bereits vollständig geprüft.'
    ],1,'تفيد sofern شرطًا: الموافقة مرتبطة بمراجعة البيانات، لا بادعاء أنها روجعت بالفعل.',task:'وافق مبدئيًا بشرط مراجعة البيانات حتى الجمعة.'),
    Turn('Was schlagen Sie vor, falls die Prüfung länger dauert?','ما اقتراحك إذا استغرقت المراجعة وقتًا أطول؟',[
      'In diesem Fall könnten wir zunächst nur die vorläufigen Ergebnisse vorstellen.','Dann sollten wir die ungeprüften Daten als endgültig ausgeben.','Die Prüfung ist auf jeden Fall schon abgeschlossen.'
    ],0,'In diesem Fall تربط الحل بالشرط، وvorläufig تعني مؤقتًا أو أوليًا.',task:'اقترح عرض النتائج الأولية فقط عند التأخر.'),
    Turn('Können wir uns darauf einigen?','هل يمكن أن نتفق على ذلك؟',[
      'Ja, wir verzichten auf die Prüfung.','Nein, wir haben noch nie darüber gesprochen.','Ja, wir halten den Montag fest und entscheiden am Freitag über den Umfang.'
    ],2,'تؤكد الجملة الموعد وتؤجل قرار نطاق العرض إلى الجمعة دون إلغاء المراجعة.',task:'ثبّت الاثنين واتفق على تحديد نطاق العرض يوم الجمعة.')
  ]),
  Scenario('evidence_c1','مناقشة نتائج دراسة','زميلة في ندوة','B2-01.webp','C1',[
    Turn('Die Studie zeigt einen Zusammenhang. Ist damit auch die Ursache geklärt?','تُظهر الدراسة ارتباطًا. فهل يثبت ذلك السبب أيضًا؟',[
      'Ja, jeder statistische Zusammenhang beweist eine Ursache.','Nicht unbedingt; aus einem Zusammenhang lässt sich noch keine Kausalität ableiten.','Nein, die Studie ist deshalb grundsätzlich wertlos.'
    ],1,'تعبير lässt sich … ableiten يميّز بين الاستنتاج الممكن والادعاء غير المدعوم.',task:'ميّز بين الارتباط والسببية دون رفض الدراسة.'),
    Turn('Wie beurteilen Sie die kleine Stichprobe?','كيف تقيّم حجم العينة الصغير؟',[
      'Sie beweist, dass sämtliche Ergebnisse falsch sind.','Sie hat keinerlei Einfluss auf die Aussagekraft.','Sie schränkt die Verallgemeinerbarkeit der Ergebnisse ein, ohne sie zwangsläufig zu entwerten.'
    ],2,'Verallgemeinerbarkeit هي قابلية التعميم، وohne … zu تحافظ على التوازن في الحكم.',task:'اذكر حدود التعميم دون إسقاط قيمة النتائج بالكامل.'),
    Turn('Welche weitere Untersuchung wäre sinnvoll?','ما البحث الإضافي الذي سيكون مفيدًا؟',[
      'Eine Folgestudie mit einer größeren und vielfältigeren Stichprobe wäre aufschlussreich.','Wir sollten dieselben Daten so lange auswerten, bis die Hypothese stimmt.','Weitere Untersuchungen sind unter keinen Umständen nötig.'
    ],0,'Konjunktiv II في wäre يقدّم اقتراحًا بحثيًا، وvielfältiger تعني أكثر تنوعًا.',task:'اقترح دراسة متابعة بعينة أكبر وأكثر تنوعًا.')
  ]),
  Scenario('nuance_c2','نقل قرار بحذر ودقة','زميلة في التحرير','B2-01.webp','C2',[
    Turn('Die Leitung hält eine Verlängerung für denkbar, hat aber noch nichts beschlossen. Wie formulieren wir das?','ترى الإدارة أن التمديد وارد، لكنها لم تقرر شيئًا بعد. كيف نصوغ ذلك؟',[
      'Die Leitung hat die Verlängerung endgültig beschlossen.','Die Leitung hat eine Verlängerung kategorisch ausgeschlossen.','Die Leitung zieht eine Verlängerung in Betracht; eine Entscheidung steht jedoch noch aus.'
    ],2,'in Betracht ziehen تنقل الاحتمال، وsteht noch aus توضح أن القرار لم يصدر.',task:'انقل الاحتمال والتحفّظ دون تحويلهما إلى قرار.'),
    Turn('Ein Kollege schreibt: Die Verlängerung dürfte sicher sein. Ist das angemessen?','كتب زميل: من المرجّح أن يكون التمديد مؤكدًا. هل هذه صياغة ملائمة؟',[
      'Das geht über den bisherigen Kenntnisstand hinaus; die Formulierung sollte offener bleiben.','Das ist angemessen, denn die Leitung hat bereits zugestimmt.','Das Gegenteil steht zweifelsfrei fest.'
    ],0,'über den Kenntnisstand hinausgehen تعني تجاوز ما تسمح به المعلومات المتاحة.',task:'اعترض على درجة اليقين الزائدة دون الجزم بعكسها.'),
    Turn('Was sagen wir, wenn uns jemand nach einer verbindlichen Zusage fragt?','ماذا نقول إذا طلب أحدهم تأكيدًا ملزمًا؟',[
      'Eine Zusage ist nicht nötig, weil die Verlängerung automatisch gilt.','Eine verbindliche Zusage können wir erst nach der offiziellen Entscheidung geben.','Wir können Ihnen die Verlängerung schon jetzt garantieren.'
    ],1,'erst nach يحدد متى تصبح الموافقة الملزمة ممكنة، دون تقديم ضمان مبكر.',task:'وضّح أن التأكيد الملزم لا يكون إلا بعد القرار الرسمي.')
  ])
];

// The lesson and the conversation share a topic, but have independent scores.
Scenario? scenarioFor(Unit unit) {
  const topics = {
    'greetings':'intro', 'introduce':'intro', 'cafe':'order', 'food':'order',
    'station':'travel', 'shopping':'shop', 'health':'doctor', 'work':'work',
    'time':'appointment',
  };
  final id = topics[unit.id];
  return id == null ? null : scenarios.firstWhere((s) => s.id == id);
}

const replyMeanings = {
  'intro': ['اسمي عمر.', 'أنا من الأردن.', 'وأنا أيضًا!'],
  'order': ['قهوة من فضلك.', 'مع الحليب من فضلك.', 'تفضل، شكرًا!'],
  'travel': ['إلى برلين من فضلك.', 'ذهاب فقط من فضلك.', 'شكرًا جزيلًا!'],
  'shop': ['أبحث عن سترة.', 'مقاس متوسط من فضلك.', 'نعم، بكل سرور.'],
  'doctor': ['لديّ حمّى.', 'منذ الأمس.', 'نعم، قليلًا.'],
  'work': ['لديّ سنتان من الخبرة المهنية.', 'أودّ أن أتطوّر مهنيًا.', 'ابتداءً من الأسبوع القادم.'],
  'housing': ['نعم، كم الإيجار؟', 'هل التكاليف الإضافية مشمولة؟', 'يوم الجمعة إن أمكن.'],
  'appointment': ['أودّ حجز موعد.', 'نعم، الوقت مناسب لي.', 'حسنًا، شكرًا جزيلًا!'],
  'complaint_b1': ['وصل الطلب متأخرًا يومين.', 'هل يمكن استرداد المبلغ بدلًا من ذلك؟', 'متى يمكنني توقع الرد؟'],
  'meeting_b2': ['نعم مبدئيًا، بشرط أن نكون قد راجعنا البيانات بحلول الجمعة.', 'في هذه الحالة يمكننا أولًا عرض النتائج الأولية فقط.', 'نعم، نثبّت الاثنين ونقرر يوم الجمعة نطاق العرض.'],
  'evidence_c1': ['ليس بالضرورة؛ لا يمكن استنتاج السببية من مجرد ارتباط.', 'إنها تحدّ من قابلية تعميم النتائج دون أن تفقدها قيمتها بالضرورة.', 'ستكون دراسة متابعة بعينة أكبر وأكثر تنوعًا مفيدة لفهم المسألة.'],
  'nuance_c2': ['تدرس الإدارة إمكانية التمديد، لكن القرار لم يصدر بعد.', 'هذا يتجاوز ما نعرفه حتى الآن؛ ينبغي أن تبقى الصياغة أكثر انفتاحًا.', 'لا يمكننا إعطاء تأكيد ملزم إلا بعد القرار الرسمي.'],
};

Widget sceneArt(Scenario s, {double height=100, bool thumbnail=false}) => ClipRRect(
  borderRadius: BorderRadius.circular(18),
  child: Image.asset(
    s.id == 'order' ? cafeArt : 'assets/art/${s.image}',
    height: height, width: double.infinity, fit: BoxFit.cover,
    alignment: thumbnail && s.id=='order' ? Alignment.centerLeft : const Alignment(0,-.4),
    excludeFromSemantics: true,
  ),
);

class DialoguePage extends StatefulWidget {
  const DialoguePage({super.key, required this.l, required this.scene});
  final Learning l;
  final Scenario scene;
  @override
  State<DialoguePage> createState() => _DialoguePageState();
}

class _DialoguePageState extends State<DialoguePage> {
  int at = 0;
  bool hint = false, finished = false, saving = false;
  final replies = <int>[];
  Scenario get scene => widget.scene;
  Turn get turn => scene.turns[at];
  int? get chosen => replies.length > at ? replies[at] : null;
  String get model => turn.options[turn.correct];
  String get meaning => replyMeanings[scene.id]![at];
  String get cardId => 'dialogue:${scene.id}:$at';
  int get score => replies.asMap().entries.where((e) => e.value == scene.turns[e.key].correct).length;

  @override
  void initState() {
    super.initState();
    final draft = widget.l.dialogueDrafts[scene.id];
    if (draft == null || draft.length < 2) return;
    final step = draft.first;
    final saved = draft.skip(1).toList();
    if (step < 0 || step >= scene.turns.length || saved.length < step || saved.length > step+1) return;
    for (int i=0; i<saved.length; i++) {
      if (saved[i]<0 || saved[i]>=scene.turns[i].options.length) return;
    }
    at = step;
    replies.addAll(saved);
  }

  Future<bool> save() async {
    setState(() => saving = true);
    try {
      await widget.l.save();
      return true;
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذّر حفظ المحادثة. حاول مرة أخرى.')));
      return false;
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> choose(int index) async {
    if (chosen != null || saving) return;
    setState(() => replies.add(index));
    widget.l.dialogueDrafts[scene.id] = [at, ...replies];
    await save();
  }

  Future<void> advance() async {
    if (chosen == null || saving) return;
    if (at + 1 == scene.turns.length) {
      final previous = widget.l.conversations[scene.id];
      widget.l.finishConversation(scene.id, score);
      widget.l.dialogueDrafts.remove(scene.id);
      if (await save()) {
        if (mounted) setState(() => finished = true);
      } else {
        widget.l.dialogueDrafts[scene.id] = [at, ...replies];
        if (previous == null) {
          widget.l.conversations.remove(scene.id);
        } else {
          widget.l.conversations[scene.id] = previous;
        }
      }
      return;
    }
    widget.l.dialogueDrafts[scene.id] = [at+1, ...replies];
    if (await save()) {
      if (mounted) setState(() {at++; hint = false;});
    } else {
      widget.l.dialogueDrafts[scene.id] = [at, ...replies];
    }
  }

  Future<void> toggleCard() async {
    if (saving) return;
    final cards = widget.l.replyCards;
    final key = cardId;
    final old = cards.remove(key);
    if (old == null) cards[key] = [model, meaning];
    if (!await save()) {
      if (old == null) {cards.remove(key);} else {cards[key] = old;}
      if (mounted) setState(() {});
    }
  }

  void repeatReply() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => SpeakingPage(
      unit: widget.l.next, title: scene.title, level: scene.level,
      phrases: [[model, meaning]],
    )));
  }

  Widget history(int count) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    for (int i=0; i<count; i++) ...[
      Padding(padding: const EdgeInsets.only(bottom:10), child: panel(Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: [
          caption(scene.role), german(scene.turns[i].question, size:16),
          const SizedBox(height: 6), caption('ردّك'), german(scene.turns[i].options[replies[i]], size:16),
          if (replies[i] != scene.turns[i].correct) ...[
            const SizedBox(height: 6),caption('الرد المطلوب'),
            german(scene.turns[i].options[scene.turns[i].correct], size:16),
          ],
        ]))),
    ],
  ]);

  Widget result() => Scaffold(appBar:AppBar(title:const Text('نتيجة المحادثة')),
    body:ListView(padding:const EdgeInsets.all(18), children:[
      const CircleAvatar(radius:38,backgroundColor:mint,child:Icon(Icons.forum_rounded,size:37,color:teal)),
      const SizedBox(height:12),
      Text('أكملت المحادثة!', textAlign:TextAlign.center, style:Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height:10),
      panel(Column(children:[
        Text('$score / ${scene.turns.length}',textDirection:TextDirection.ltr,
          style:const TextStyle(color:teal,fontSize:32,fontWeight:FontWeight.w800)),
        caption('ردود صحيحة من المحاولة الأولى'),const SizedBox(height:10),progress(score/scene.turns.length),
      ])),
      const SizedBox(height:16),history(scene.turns.length),
      fullButton('إنهاء المحادثة',()=>Navigator.pop(context)),
    ]));

  @override
  Widget build(BuildContext context) {
    if (finished) return result();
    final selected = chosen;
    final saved = widget.l.replyCards.containsKey(cardId);
    final coffee = scene.id == 'order' && at == 0;
    return Scaffold(
      appBar: AppBar(title: const Text('محادثة عملية'), centerTitle: true,
        actions: [Center(child: badge(scene.level)), const SizedBox(width:14)]),
      body: SafeArea(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth:600),
        child: ListView(key: ValueKey(at), padding:const EdgeInsets.fromLTRB(16,4,16,22),children:[
          Row(children:[
            Expanded(child:progress((at+(selected!=null?1:0))/scene.turns.length)),
            const SizedBox(width:12),caption('${at+1} من ${scene.turns.length}'),
          ]),
          const SizedBox(height:12),
          Stack(children:[
            sceneArt(scene,height:184),
            Padding(padding: const EdgeInsets.fromLTRB(10,145,10,0),child: Material(
              elevation:2, shadowColor: const Color(0x20122e43), color: Colors.white,
              borderRadius:BorderRadius.circular(18),child:Padding(
                padding:const EdgeInsets.fromLTRB(12,8,8,8),
                child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
                  Row(children:[
                    IconButton.filledTonal(tooltip:'استمع', onPressed:()=>speak(context,turn.question),
                      icon:const Icon(Icons.volume_up_rounded, color:teal)),
                    const SizedBox(width:10), Expanded(child:german(turn.question,size:17,weight:FontWeight.w700)),
                  ]),
                  if(hint)Padding(padding:const EdgeInsets.all(6),child:Text(turn.translation,textAlign:TextAlign.center)),
                ])))),
          ]),
          Row(children:[
            Expanded(child:Text(turn.task ?? (coffee?'اطلب قهوة بأدب':'اختر ردّك'),style:const TextStyle(fontWeight:FontWeight.bold,fontSize:17))),
            TextButton.icon(onPressed:()=>setState(()=>hint=!hint),icon:const Icon(Icons.translate,size:18),label:Text(hint?'أخفِ الترجمة':'أظهر المعنى')),
          ]),
          for(int i=0;i<turn.options.length;i++)
            Padding(padding:const EdgeInsets.only(bottom:8), child: Material(
              color: selected!=null && i==turn.correct ? mint : selected==i ? const Color(0xffffeee4) : Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: selected!=null && i==turn.correct ? teal : line)),
              child: InkWell(onTap: selected==null&&!saving?()=>choose(i):null,borderRadius:BorderRadius.circular(16),
                child: Padding(padding: const EdgeInsets.all(13), child: Row(textDirection:TextDirection.ltr,children:[
                  Icon(selected!=null && i==turn.correct ? Icons.check_circle : selected==i ? Icons.cancel_outlined : Icons.radio_button_unchecked,
                    color: selected==i && i!=turn.correct ? Colors.deepOrange : teal, size:22),
                  const SizedBox(width:10), Expanded(child:german(turn.options[i],size:16)),
                ]))))),
          if(selected!=null) ...[
            const SizedBox(height:4),
            panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              heading(selected==turn.correct?'رد مناسب!':'جرّب هذا الرد'),
              if(coffee && selected!=turn.correct)Text(selected==1?'طلبت ماءً. المطلوب هنا قهوة.':'طلبت الحساب. المطلوب هنا قهوة.'),
              german(model), Text(turn.explanation),
              Wrap(spacing:8,children:[
                TextButton.icon(onPressed: repeatReply,icon:const Icon(Icons.mic_rounded),label:const Text('تدرّب على الرد')),
                TextButton.icon(onPressed:saving?null:toggleCard,icon:Icon(saved?Icons.bookmark:Icons.bookmark_outline),
                  label:Text(saved?'محفوظ للمراجعة':'احفظ للمراجعة')),
              ]),
            ]),color: selected==turn.correct?mint:const Color(0xfffff2e7)),
          ],
          if(at>0)ExpansionTile(title:Text('المحادثة السابقة · $at'),children:[history(at)]),
          const SizedBox(height:8),caption('تدريب موجّه مع ${scene.role}. يمكنك متابعة الحوار عند العودة.'),
        ]),
      ))),
      bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.fromLTRB(16,8,16,12),
        child:fullButton('متابعة',chosen==null||saving?null:advance))),
    );
  }
}

class VocabularyPage extends StatefulWidget{
  const VocabularyPage({super.key,required this.l,required this.words,this.smart=false,this.allowRetry=true});final Learning l;final List<WordCard> words;final bool smart,allowRetry;
  @override State<VocabularyPage> createState()=>_VocabularyPageState();
}
class _VocabularyPageState extends State<VocabularyPage>{
  int at=0,known=0;
  bool reveal=false,saving=false,matched=false;
  late bool writing=widget.smart;
  final missed=<WordCard>[];
  bool retryOpened=false;
  final typed=TextEditingController();
  @override void dispose(){typed.dispose();super.dispose();}

  void compare(){
    if(saving||reveal||typed.text.trim().isEmpty)return;
    final word=widget.words[at];
    FocusScope.of(context).unfocus();
    final target=Exercise.normalize(word.german);
    final pattern=RegExp.escape(target).replaceAll('ä','(?:ä|ae)').replaceAll('ö','(?:ö|oe)')
      .replaceAll('ü','(?:ü|ue)').replaceAll('ß','(?:ß|ss)');
    setState((){
      matched=RegExp('^$pattern\$').hasMatch(Exercise.normalize(typed.text));
      reveal=true;
    });
  }

  Future<void> rate(bool yes)async{
    if(!reveal||saving||at>=widget.words.length)return;
    final word=widget.words[at];
    final previous=widget.l.cards[word.id];
    setState(()=>saving=true);
    widget.l.rate(word,yes);
    try{
      await widget.l.save();
    }catch(_){
      if(previous==null){widget.l.cards.remove(word.id);}else{widget.l.cards[word.id]=previous;}
      if(mounted){
        setState(()=>saving=false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذّر حفظ موعد المراجعة. حاول مرة أخرى.')));
      }
      return;
    }
    if(mounted)setState((){if(yes)known++;else missed.add(word);at++;reveal=false;matched=false;typed.clear();saving=false;if(widget.smart)writing=at.isEven;});
  }
  @override Widget build(BuildContext context){
    final total=widget.words.length;
    if(at==total)return Scaffold(appBar:AppBar(title:const Text('المفردات')),body:ListView(padding:const EdgeInsets.all(20),children:[
      const SizedBox(height:20),
      LinaCoach(title:'أكملت مراجعة المفردات',message:known==total?'أحسنت! تذكرت جميع بطاقات هذه الجولة.':'كل محاولة تساعدك على التعلم. الكلمات الصعبة محفوظة للمراجعة.',mood:'cheer'),
      const SizedBox(height:15),
      panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        heading('$known / $total'),caption('بطاقات تذكرتها في هذه الجولة'),
        const SizedBox(height:8),if(total>0)progress(known/total),
        if(missed.isNotEmpty)...[
          const SizedBox(height:12),heading('كلمات تحتاج تدريبًا إضافيًا'),
          for(final w in missed.take(5))Padding(padding:const EdgeInsets.only(top:8),child:Row(children:[
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[german(w.german),Text(w.arabic)])),
            IconButton(tooltip:'استمع',onPressed:()=>speak(context,w.german),icon:const Icon(Icons.volume_up_outlined)),
          ])),
          if(missed.length>5)caption('و ${missed.length-5} بطاقات أخرى محفوظة للمراجعة.'),
        ],
      ])),
      const SizedBox(height:15),
      if(widget.smart&&widget.allowRetry&&missed.isNotEmpty&&!retryOpened)...[
        OutlinedButton.icon(onPressed:()async{
          setState(()=>retryOpened=true);
          await Navigator.push(context,MaterialPageRoute(builder:(_)=>VocabularyPage(l:widget.l,words:missed.take(5).toList(),smart:true,allowRetry:false)));
        },icon:const Icon(Icons.refresh),label:const Text('جرّب الكلمات الصعبة مرة أخرى')),
        const SizedBox(height:8),
      ],
      fullButton('العودة للمراجعة',()=>Navigator.pop(context)),
      if(widget.smart)caption('حفظنا نتائجك. يمكنك أخذ استراحة والعودة عندما يناسبك.'),
    ]));
    final w=widget.words[at];
    return Scaffold(appBar:AppBar(title:const Text('بطاقات المفردات')),body:ListView(key:ValueKey(at),padding:const EdgeInsets.all(20),children:[
      progress(at/total),const SizedBox(height:9),caption('${at+1} / $total'),const SizedBox(height:18),
      if(!reveal)TextButton.icon(onPressed:saving?null:()=>setState((){writing=!writing;typed.clear();}),icon:Icon(writing?Icons.style_outlined:Icons.keyboard_outlined),label:Text(writing?'المراجعة بالبطاقات':'اختبر نفسك بالكتابة')),
      panel(Column(children:[
        const SizedBox(height:20),const Icon(Icons.style_outlined,color:teal,size:37),const SizedBox(height:16),
        if(writing) ...[
          Text(w.arabic,textAlign:TextAlign.center,style:TextStyle(fontSize:25,fontWeight:FontWeight.bold,color:auroraAccent(context))),
          if(!reveal)...[
            const SizedBox(height:16),
            TextField(controller:typed,textDirection:TextDirection.ltr,autocorrect:false,enableSuggestions:false,
              onSubmitted:(_)=>compare(),decoration:const InputDecoration(labelText:'اكتب بالألمانية',border:OutlineInputBorder())),
          ]else ...[
            const SizedBox(height:12),caption('إجابتك'),german(typed.text,size:18),
            const SizedBox(height:8),heading(matched?'طابقت النموذج!':'راجع الإجابة النموذجية'),
            german(w.german,size:25,weight:FontWeight.w800),
          ],
        ]else ...[
          german(w.german,size:30,weight:FontWeight.w800),
          const SizedBox(height:8),
          if(reveal)Text(w.arabic,style:TextStyle(fontSize:25,fontWeight:FontWeight.bold,color:auroraAccent(context)))else caption('حاول تذكّر المعنى قبل الكشف'),
        ],
        if(!writing||reveal)IconButton.filledTonal(onPressed:()=>speak(context,w.german),icon:const Icon(Icons.volume_up_rounded),tooltip:'استمع'),
        const SizedBox(height:20),
      ])),
      const SizedBox(height:20),
      if(!reveal)fullButton(writing?'تحقق من الكتابة':'اكشف المعنى',writing?compare:()=>setState(()=>reveal=true))
      else if(writing)...[
        fullButton('متابعة',saving?null:()=>rate(matched)),
        caption('المقارنة مع النص النموذجي تتجاهل حالة الأحرف وبعض علامات الترقيم. قد توجد إجابات أخرى صحيحة.'),
      ]else ...[
        fullButton('تذكرتها',saving?null:()=>rate(true)),const SizedBox(height:10),
        OutlinedButton(onPressed:saving?null:()=>rate(false),child:const Text('لم أتذكرها')),
      ],
      if(widget.smart&&writing&&!reveal)TextButton(onPressed:saving?null:()=>setState((){matched=false;reveal=true;}),child:const Text('لا أتذكر الكلمة')),
      const SizedBox(height:12),caption('المفردات التي تتذكرها تعود بعد 1، 3، 7 ثم 14 يومًا. وما لم تتذكره يبقى مستحقًا اليوم.'),
    ]));
  }
}
