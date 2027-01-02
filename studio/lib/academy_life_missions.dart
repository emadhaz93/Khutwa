part of 'main.dart';

class LifeStep {
  const LifeStep(this.id,this.evidence,this.question,this.options,this.correct,this.explanation);
  final String id,evidence,question,explanation;
  final List<String> options;
  final int correct;
}
class LifeMission {
  const LifeMission(this.id,this.level,this.title,this.goal,this.detective,this.steps);
  final String id,level,title,goal;
  final bool detective;
  final List<LifeStep> steps;
}
const academyLifeMissions=<LifeMission>[
  LifeMission('train','A1','رحلة بالقطار','اعثر على القطار الصحيح واقرأ تعليمات الرحلة.',false,[
    LifeStep('platform','Berlin Hbf · 10:20 · Gleis 4','من أي رصيف يغادر القطار؟',['الرصيف 10','الرصيف 4','الرصيف 20'],1,'Gleis يعني الرصيف؛ الرقم بعده هو 4.'),
    LifeStep('delay','Der Zug hat 15 Minuten Verspätung.','متى موعد الانطلاق المتوقع؟',['10:35','10:05','15:00'],0,'Verspätung تعني تأخيرًا: 10:20 + 15 دقيقة = 10:35.'),
    LifeStep('ticket','Bitte zeigen Sie Ihre Fahrkarte.','كيف ترد إذا كانت تذكرتك جاهزة؟',['Ich bin müde.','Ich suche den Bahnhof.','Hier ist meine Fahrkarte.'],2,'Fahrkarte تعني تذكرة السفر. Hier ist … تعني ها هي …'),
  ]),
  LifeMission('market','A1','التسوق بميزانية','اقرأ قائمة الأسعار واللافتات واختر ما تحتاج.',false,[
    LifeStep('price','Brot 2 € · Milch 1 € · Äpfel 3 €','كم ثمن الخبز والحليب معًا؟',['5 €','4 €','3 €'],2,'Brot هو الخبز وMilch الحليب. 2 + 1 = 3.'),
    LifeStep('sign','Heute geschlossen. Morgen ab 8 Uhr geöffnet.','متى يفتح المتجر؟',['غدًا من الساعة 8','اليوم الساعة 8','غدًا مساءً فقط'],0,'geschlossen مغلق، وgeöffnet مفتوح، وab تعني ابتداءً من.'),
    LifeStep('payment','Nur Kartenzahlung möglich.','ما وسيلة الدفع المقبولة؟',['نقدًا فقط','بالبطاقة فقط','لا يمكن الدفع'],1,'Nur تعني فقط، وKartenzahlung الدفع بالبطاقة.'),
  ]),
  LifeMission('appointment','A2','موعد في العيادة','افهم رسالة الموعد وتدرّب على تغييره بأدب.',false,[
    LifeStep('time','Ihr Termin ist am Dienstag um 14 Uhr. Bitte kommen Sie zehn Minuten früher.','متى يُطلب منك الحضور؟',['14:10','13:50','14:00'],1,'früher تعني أبكر؛ اطرح عشر دقائق من 14:00.'),
    LifeStep('change','Leider kann ich am Dienstag nicht kommen.','اختر طلب موعد بديل مهذبًا.',['Könnte ich einen neuen Termin bekommen?','Ich komme gestern.','Der Termin ist kostenlos.'],0,'Könnte ich …? صيغة طلب مهذبة.'),
    LifeStep('confirm','Der neue Termin ist am Donnerstag um 9 Uhr.','أي موعد تؤكد؟',['الثلاثاء 9','الخميس 14','الخميس 9'],2,'Donnerstag الخميس؛ Dienstag الثلاثاء.'),
  ]),
  LifeMission('housing','B1','البحث عن سكن','قارن إعلان السكن مع شروطك قبل طلب المعاينة.',false,[
    LifeStep('rent','Kaltmiete: 500 €. Nebenkosten: 150 €. Strom nicht enthalten.','كم الإيجار مع التكاليف المذكورة دون الكهرباء؟',['500 €','650 €','150 €'],1,'Nebenkosten تكاليف إضافية. Strom غير مشمول.'),
    LifeStep('condition','Haustiere sind nur nach Absprache erlaubt.','ما الذي يفهم من الشرط؟',['الحيوانات ممنوعة دائمًا','الحيوانات مسموحة دون سؤال','يلزم الاتفاق مسبقًا'],2,'nach Absprache تعني بعد التشاور أو الاتفاق.'),
    LifeStep('visit','Besichtigung nach Vereinbarung.','اختر رسالة طلب معاينة.', ['Könnten wir einen Besichtigungstermin vereinbaren?','Ich habe die Wohnung bereits gekauft.','Ich möchte die Miete nicht zahlen.'],0,'vereinbaren تعني الاتفاق على موعد؛ Besichtigung معاينة.'),
  ]),
  LifeMission('work','B2','مهمة في مكان العمل','افهم تعليمات الاجتماع والمهل والتغييرات.',false,[
    LifeStep('deadline','Der Bericht muss spätestens am Freitag vorliegen.','ما آخر موعد لتقديم التقرير؟',['السبت','الجمعة على أبعد تقدير','بعد الجمعة'],1,'spätestens تعني على أبعد تقدير.'),
    LifeStep('meeting','Die Sitzung wird aufgrund eines technischen Problems verschoben.','لماذا تغير الاجتماع؟',['مشكلة تقنية','إجازة المدير','عدم وجود تقرير'],0,'aufgrund تعني بسبب، وverschoben تعني مؤجل.'),
    LifeStep('response','Bitte bestätigen Sie den Erhalt der Unterlagen.','ما الرد المناسب؟',['Ich widerrufe den Vertrag.','Ich habe keine Unterlagen bestellt.','Hiermit bestätige ich den Erhalt der Unterlagen.'],2,'bestätigen تعني يؤكد؛ Erhalt يعني الاستلام.'),
  ]),
  LifeMission('lost-bag','A2','لغز الحقيبة المفقودة','اتبع أدلة المفقودات وحدد الحقيبة الصحيحة.',true,[
    LifeStep('description','Mia: Meine Tasche ist blau. Darin sind ein Buch und ein Schlüssel.','ما وصف حقيبة ميا؟',['زرقاء وبها كتاب ومفتاح','حمراء وبها هاتف','سوداء وفارغة'],0,'blau أزرق؛ darin تعني بداخلها.'),
    LifeStep('clue','Fundbüro: A: rote Tasche. B: blaue Tasche mit Buch und Schlüssel. C: blaue Tasche mit Handy.','أي حقيبة تطابق جميع الأدلة؟',['A','C','B'],2,'B تطابق اللون والمحتويات معًا.'),
    LifeStep('report','Bitte holen Sie die Tasche am Schalter 2 ab.','من أين تستلم الحقيبة؟',['الرصيف 2','الشباك 2','الطابق 2'],1,'Schalter شباك خدمة؛ abholen يستلم شيئًا.'),
  ]),
  LifeMission('library','B1','لغز كتاب المكتبة','راجع الإشعار وسجل الإرجاع دون اتهام أحد.',true,[
    LifeStep('date','Rückgabe bis 12. Mai. Der Scanner meldet: Buch zurückgegeben am 10. Mai.','هل تشير السجلات إلى تأخر الإرجاع؟',['نعم','لا، أعيد قبل الموعد','لا يمكن قراءة التاريخ'],1,'bis حتى؛ 10 مايو يسبق 12 مايو.'),
    LifeStep('note','Das Buch wurde im falschen Regal gefunden.','ما التفسير الذي تدعمه الملاحظة؟',['الكتاب سُرق','الكتاب لم يُطبع','وُجد الكتاب على رف غير صحيح'],2,'falsches Regal يعني رفًا غير صحيح؛ لا يثبت وجود سرقة.'),
    LifeStep('conclusion','Die Ausleihe ist abgeschlossen; der Standort wird korrigiert.','ما الاستنتاج المدعوم؟',['انتهت الإعارة ويُصحح الموقع','يجب شراء كتاب آخر','الإعارة مستمرة'],0,'abgeschlossen تعني مكتملة؛ korrigiert تعني يُصحح.'),
  ]),
  LifeMission('archive','C1','لغز الأرشيف','ميّز بين الوقائع والادعاءات عند قراءة التقارير.',true,[
    LifeStep('claim','Der Zeuge behauptet, er habe das Dokument am Montag gesehen.','ما الذي يثبته النص مباشرة؟',['أن الوثيقة شوهدت حتمًا','أن الشاهد يدّعي رؤيتها يوم الاثنين','أن الوثيقة مزورة'],1,'behauptet وhabe (Konjunktiv I) ينقلان ادعاءً، لا يثبتان صحته.'),
    LifeStep('evidence','Das Protokoll belegt lediglich den Zugang zum Raum, nicht die Einsicht in das Dokument.','ما حدود الدليل؟',['يثبت قراءة الوثيقة','ينفي دخول الغرفة','يثبت الدخول فقط'],2,'lediglich تعني فقط؛ nicht die Einsicht ينفي إثبات الاطلاع.'),
    LifeStep('conclusion','Weitere Belege liegen bislang nicht vor.','اختر الاستنتاج الحذر.',['Die Behauptung ist bisher nicht ausreichend belegt.','Die Behauptung ist definitiv falsch.','Das Dokument wurde sicher gelesen.'],0,'غياب أدلة إضافية لا يثبت أن الادعاء خاطئ، بل أنه غير مدعوم بما يكفي.'),
  ]),
  LifeMission('contract','C1','قراءة عرض عمل','افهم الشروط والقيود في عرض عمل خيالي.',false,[
    LifeStep('condition','Das Angebot steht unter dem Vorbehalt der Zustimmung des Betriebsrats.','هل العرض نهائي؟',['نعم، دون شروط','لا، مشروط بموافقة مجلس العاملين','أُلغي العرض'],1,'unter dem Vorbehalt تعني رهن الموافقة أو خاضعًا لشرط.'),
    LifeStep('period','Die zunächst befristete Stelle kann bei entsprechendem Bedarf entfristet werden.','ما الذي ينص عليه العرض؟',['الوظيفة دائمة حتمًا','يمنع تمديد الوظيفة','قد تصبح الوظيفة غير محددة المدة عند الحاجة'],2,'kann يدل على الإمكان لا الضمان، وentfristet تعني إزالة التحديد الزمني.'),
    LifeStep('request','Die Einzelheiten der Vergütung sind noch zu klären.','اختر طلب توضيح مناسبًا.',['Könnten Sie die Vergütungsbedingungen näher erläutern?','Die Vergütung wurde bereits überwiesen.','Ich verzichte auf jede Auskunft.'],0,'näher erläutern تعني شرحًا بمزيد من التفصيل.'),
  ]),
  LifeMission('civic','C2','حوار في المجلس البلدي','حلّل مقترحًا عامًا وحدود نتائجه.',false,[
    LifeStep('proposal','Der Entwurf sieht vor, die Maßnahme zunächst probeweise einzuführen.','ما مضمون المقترح؟',['تطبيق دائم وفوري','تطبيق تجريبي في البداية','إلغاء الإجراء نهائيًا'],1,'probeweise تعني على سبيل التجربة، وzunächst تعني في البداية.'),
    LifeStep('constraint','Eine Ausweitung käme allenfalls bei nachgewiesener Wirksamkeit in Betracht.','متى يمكن التفكير في التوسع؟',['حتى دون نتائج','عند اعتراض السكان فقط','على أقصى تقدير عند إثبات الفعالية'],2,'allenfalls تحدد الإمكان بشدة؛ nachgewiesen تعني مُثبت.'),
    LifeStep('response','Die Stellungnahmen fallen durchaus unterschiedlich aus.','اختر تلخيصًا دقيقًا.',['Die Rückmeldungen sind keineswegs einheitlich.','Alle Rückmeldungen stimmen überein.','Es gab keinerlei Rückmeldungen.'],0,'keineswegs einheitlich تعني أنها ليست موحدة إطلاقًا؛ الآراء متباينة.'),
  ]),
  LifeMission('keys','A1','لغز المفتاح','استخدم وصف المفتاح ومكانه لتحديد المفتاح المناسب.',true,[
    LifeStep('owner','Paul: Mein Schlüssel ist klein und silbern.','كيف يبدو مفتاح بول؟',['كبير وأسود','صغير وفضي','صغير وأحمر'],1,'klein صغير، وsilbern فضي.'),
    LifeStep('location','Auf dem Tisch: ein großer Schlüssel. In der Schublade: ein kleiner silberner Schlüssel.','أين المفتاح المطابق؟',['في الدرج','على الطاولة','في الحديقة'],0,'Schublade تعني درجًا؛ فيها مفتاح صغير فضي.'),
    LifeStep('return','Paul wartet vor der Tür.','أين ينتظر بول؟',['في السيارة','في المكتبة','أمام الباب'],2,'vor der Tür تعني أمام الباب.'),
  ]),
  LifeMission('parcel','B2','لغز الطرد المتأخر','افصل بين سجل الشحن وتوقعات وصول الطرد.',true,[
    LifeStep('status','Die Sendung wurde am Montag angekündigt, jedoch erst am Mittwoch abgeholt.','متى استُلم الطرد للنقل؟',['الأربعاء','الاثنين','لم يُستلم قط'],0,'angekündigt يعني أُعلن عنه، وabgeholt يعني استُلم.'),
    LifeStep('scan','Die Sendungsverfolgung weist lediglich einen Eingang im Verteilzentrum aus.','ما الذي يثبته التتبع؟',['أن المستلم وقّع','أنه وصل إلى مركز التوزيع فقط','أنه فُقد'],1,'lediglich تعني فقط؛ Verteilzentrum مركز التوزيع.'),
    LifeStep('claim','Ein Zustellnachweis liegt noch nicht vor.','ما الاستنتاج الصحيح؟',['تم التسليم دون شك','الطرد مسروق دون شك','لا يوجد بعد إثبات تسليم'],2,'noch nicht vorliegen تعني أن الإثبات غير متوفر بعد، لا أن الطرد فُقد.'),
  ]),
  LifeMission('research','C2','لغز الاستنتاج المتسرّع','حلل حججًا متعارضة وميّز السببية عن الارتباط.',true,[
    LifeStep('correlation','Seit der Umstellung gingen die Fehlermeldungen zurück; gleichzeitig sank die Zahl der Anfragen.','ما الذي يمكن الجزم به؟',['التغيير وحده سبب الانخفاض','تزامن انخفاض البلاغات والاستفسارات','لم يحدث أي انخفاض'],1,'gleichzeitig يدل على التزامن، لا يثبت السببية.'),
    LifeStep('alternative','Eine Kontrollgruppe fehlt; saisonale Einflüsse wurden nicht berücksichtigt.','ما النقص المنهجي؟',['غياب مجموعة ضابطة وعدم مراعاة الموسمية','وجود عينات كثيرة جدًا','عدم وجود أي بيانات'],0,'Kontrollgruppe مجموعة ضابطة؛ saisonale Einflüsse تأثيرات موسمية.'),
    LifeStep('verdict','Die Befunde sind mit mehreren Erklärungen vereinbar.','اختر الخلاصة الأدق.',['Nur eine Erklärung ist denkbar.','Die Befunde sind bedeutungslos.','Eine eindeutige Ursache lässt sich daraus nicht ableiten.'],2,'vereinbar تعني متوافق؛ لا يمكن استنتاج سبب واحد قاطع من المعطيات.'),
  ]),
  LifeMission('city-airport','A1','في المطار','اقرأ بطاقة الرحلة واتبع تعليمات المطار.',false,[
    LifeStep('gate','Flug LH 123 nach Berlin: Gate B12.','إلى أي بوابة تذهب؟',['A12','B12','B21'],1,'Gate B12 هي بوابة الرحلة إلى برلين.'),
    LifeStep('boarding','Das Boarding beginnt um 14:30 Uhr.','متى يبدأ الصعود إلى الطائرة؟',['14:30','13:40','15:30'],0,'beginnt تعني يبدأ؛ 14:30 هي الساعة الثانية والنصف بعد الظهر.'),
    LifeStep('change','Achtung: Ihr Flug geht jetzt von Gate B15 ab.','ما الذي تغير؟',['الوجهة','رقم الرحلة','بوابة المغادرة إلى B15'],2,'jetzt von Gate B15 تعني أن المغادرة الآن من البوابة B15.'),
  ]),
  LifeMission('city-bank','A2','زيارة البنك','افهم إرشادات فتح حساب وحجز موعد في بنك خيالي.',false,[
    LifeStep('documents','Bitte bringen Sie zum Termin Ihren Ausweis mit.','ماذا يطلب الموظف إحضاره؟',['بطاقة الهوية','تذكرة القطار','فاتورة المطعم'],0,'Ausweis يعني وثيقة الهوية؛ mitbringen تعني إحضار شيء معك.'),
    LifeStep('fee','Das Konto kostet fünf Euro im Monat.','ما الرسوم المذكورة؟',['خمسة يورو في السنة','خمسة يورو شهريًا','خمسون يورو شهريًا'],1,'im Monat تعني شهريًا.'),
    LifeStep('appointment','Am Dienstag haben wir keinen freien Termin. Am Mittwoch um zehn Uhr ist ein Termin möglich.','ما الموعد المتاح؟',['الثلاثاء الساعة العاشرة','الأربعاء الساعة الثانية','الأربعاء الساعة العاشرة'],2,'möglich تعني ممكن أو متاح؛ الأربعاء الساعة العاشرة هو الموعد المقترح.'),
  ]),
];
String lifeStepId(LifeMission m,LifeStep s)=>'${m.id}:${s.id}';
AcademyEvidence lifeMissionEvidence(Learning l,LifeMission m)=>academyEvidence(l,'life_mission',m.steps.map((s)=>lifeStepId(m,s)));
/// Round choices are separate from latest-answer review evidence.
String lifeRoundKey(LifeMission m)=>'studio.academy.life-round.v1.${m.id}';
List<int> loadLifeRound(Learning l,LifeMission m){
  try{
    final raw=jsonDecode(l.prefs.getString(lifeRoundKey(m))??'[]');
    if(raw is List&&raw.length<=m.steps.length){
      for(int i=0;i<raw.length;i++){
        final choice=raw[i];
        if(choice is! int||choice<0||choice>=m.steps[i].options.length)return [];
      }
      return List<int>.from(raw);
    }
  }catch(_){}
  return [];
}
Future<void> saveLifeRound(Learning l,LifeMission m,List<int> choices)async{
  if(choices.length>m.steps.length)throw StateError('Invalid round length');
  for(int i=0;i<choices.length;i++){
    if(choices[i]<0||choices[i]>=m.steps[i].options.length)throw StateError('Invalid choice');
  }
  if(!await l.prefs.setString(lifeRoundKey(m),jsonEncode(choices)))throw StateError('Save failed');
}
int lifeRoundScore(LifeMission m,List<int> choices)=>choices.indexed.where((e)=>e.$2==m.steps[e.$1].correct).length;
String lifeRoundStatus(Learning l,LifeMission m){
  final choices=loadLifeRound(l,m);
  if(choices.isEmpty)return 'ابدأ المهمة';
  if(choices.length==m.steps.length)return 'جولة مكتملة · ${lifeRoundScore(m,choices)}/${m.steps.length}';
  return 'تابع من الخطوة ${choices.length+1}';
}
List<LifeMission> lifeMissionsFor(String level,bool detective){
  final missions=academyLifeMissions.where((m)=>m.detective==detective).toList();
  final index=Learning.levels.indexOf(level);
  missions.sort((a,b){
    final da=(Learning.levels.indexOf(a.level)-index).abs(),db=(Learning.levels.indexOf(b.level)-index).abs();
    final byDistance=da.compareTo(db);
    return byDistance!=0?byDistance:a.id.compareTo(b.id);
  });
  return missions;
}

class AcademyLifeHub extends StatefulWidget {
  const AcademyLifeHub({super.key,required this.l,required this.detective});
  final Learning l;
  final bool detective;
  @override State<AcademyLifeHub> createState()=>_AcademyLifeHubState();
}
class _AcademyLifeHubState extends State<AcademyLifeHub>{
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text(widget.detective?'المحقق الألماني':'عِش في ألمانيا')),
    body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
      LinaCoach(title:widget.detective?'اقرأ الأدلة قبل الاستنتاج':'مهمات الحياة اليومية',
        message:'اختر مهمة تناسب مستواك. كل الإجابات تحفظ محليًا ويمكنك تصحيح الأخطاء في المراجعة.',mood:'welcome'),
      const SizedBox(height:12),
      for(final m in lifeMissionsFor(widget.l.level,widget.detective))
        Padding(padding:const EdgeInsets.only(bottom:8),child:GlassPanel(child:ListTile(
          key:ValueKey('life-mission:${m.id}'),contentPadding:EdgeInsets.zero,
          leading:Icon(widget.detective?Icons.search:Icons.map_outlined),
          title:Text(m.title),subtitle:caption('${m.level} · ${m.goal}\n${lifeRoundStatus(widget.l,m)} · ${lifeMissionEvidence(widget.l,m).correct}/${m.steps.length} صحيحة في آخر المحاولات'),
          trailing:const Icon(Icons.chevron_left),
          onTap:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyLifePage(l:widget.l,mission:m)));if(mounted)setState((){});},
        ))),
      caption('مواقف وأدلة خيالية للتدريب اللغوي، وليست إرشادات قانونية أو طبية أو شهادات مستوى.'),
    ])));
}

class AcademyLifePage extends StatefulWidget{
  const AcademyLifePage({super.key,required this.l,required this.mission});
  final Learning l;
  final LifeMission mission;
  @override State<AcademyLifePage> createState()=>_AcademyLifePageState();
}
class _AcademyLifePageState extends State<AcademyLifePage>{
  late List<int> choices=loadLifeRound(widget.l,widget.mission);
  late int at=choices.length<widget.mission.steps.length?choices.length:widget.mission.steps.length-1;
  int get score=>lifeRoundScore(widget.mission,choices);
  int? selected;
  bool busy=false;
  late bool done=choices.length==widget.mission.steps.length;
  String error='';
  LifeStep get step=>widget.mission.steps[at];
  Future<void> answer(int option)async{
    if(busy||selected!=null||done)return;
    final ok=option==step.correct;
    setState((){busy=true;error='';});
    try{
      final updated=[...choices,option];
      await saveAcademyAnswer(widget.l,'life_mission',lifeStepId(widget.mission,step),ok);
      await saveLifeRound(widget.l,widget.mission,updated);
      if(mounted)setState((){choices=updated;selected=option;});
    }catch(_){if(mounted)setState(()=>error='تعذّر حفظ الإجابة. أعد المحاولة.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> restart()async{
    if(busy)return;
    setState((){busy=true;error='';});
    try{
      await saveLifeRound(widget.l,widget.mission,[]);
      if(mounted)setState((){choices=[];at=0;selected=null;done=false;});
    }catch(_){if(mounted)setState(()=>error='تعذّر بدء جولة جديدة. حاول مرة أخرى.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  void next(){
    if(busy||selected==null)return;
    setState((){if(at+1==widget.mission.steps.length){done=true;}else{at++;selected=null;}});
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text(widget.mission.title)),
    body:GlassBackdrop(child:ListView(key:ValueKey('life-$at-$done'),padding:const EdgeInsets.all(16),children:[
      if(done)...[
        LinaCoach(title:'انتهت المهمة',message:'أجبت بشكل صحيح عن $score من ${widget.mission.steps.length} خطوات في هذه الجولة. يمكنك إعادة التدريب دون خصم نقاط.',mood:'cheer'),
        const SizedBox(height:12),
        for(final s in widget.mission.steps)Padding(padding:const EdgeInsets.only(bottom:8),child:GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          german(s.evidence),Text(s.options[s.correct]),caption(s.explanation),
        ]))),
        if(error.isNotEmpty)Text(error),
        PrismAction(label:'أعد المهمة',icon:Icons.refresh,onTap:busy?null:restart),
        TextButton(onPressed:()=>Navigator.pop(context),child:const Text('العودة إلى المهمات')),
      ]else...[
        Text('${widget.mission.level} · الخطوة ${at+1} من ${widget.mission.steps.length}'),
        const SizedBox(height:6),progress(at/widget.mission.steps.length),
        const SizedBox(height:12),
        if(at>0)GlassPanel(child:ExpansionTile(
          title:Text(widget.mission.detective?'دفتر الأدلة السابقة':'الوثائق السابقة'),
          children:[for(int i=0;i<at;i++)Padding(padding:const EdgeInsets.all(8),child:Column(
            crossAxisAlignment:CrossAxisAlignment.stretch,children:[Text('الخطوة ${i+1}'),german(widget.mission.steps[i].evidence)]))],
        )),
        const SizedBox(height:8),
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          heading(widget.mission.detective?'الدليل':'الوثيقة الألمانية'),
          const SizedBox(height:8),german(step.evidence,size:20),
          Align(alignment:AlignmentDirectional.centerEnd,child:IconButton(tooltip:'استمع إلى النص',onPressed:()=>speak(context,step.evidence),icon:const Icon(Icons.volume_up_outlined))),
          heading(step.question),
          for(int i=0;i<step.options.length;i++)Padding(padding:const EdgeInsets.only(top:8),child:OutlinedButton(
            key:ValueKey('life-option:$i'),onPressed:busy||selected!=null?null:()=>answer(i),child:Text(step.options[i],textAlign:TextAlign.center))),
          if(busy)const LinearProgressIndicator(),
          if(error.isNotEmpty)Text(error),
          if(selected!=null)...[
            const SizedBox(height:12),heading(selected==step.correct?'إجابة صحيحة':'لنتعلم من الخطأ'),
            Text('الإجابة الصحيحة: ${step.options[step.correct]}'),caption(step.explanation),
          ],
        ])),
        if(selected!=null)...[const SizedBox(height:12),PrismAction(label:at+1==widget.mission.steps.length?'عرض النتيجة':'الخطوة التالية',icon:Icons.arrow_forward,onTap:next)],
      ],
    ])));
}

/// Transparent local recommendation: actual latest mistakes, not cloud AI.
List<AcademyWeakness> lifeCoachRecommendations(Learning l){
  final rows=academyWeaknesses(l);
  rows.sort((a,b){final n=b.errors.compareTo(a.errors);return n!=0?n:a.id.compareTo(b.id);});
  return rows.take(5).toList();
}
class AcademyLifeCoach extends StatefulWidget{
  const AcademyLifeCoach({super.key,required this.l});
  final Learning l;
  @override State<AcademyLifeCoach> createState()=>_AcademyLifeCoachState();
}
class _AcademyLifeCoachState extends State<AcademyLifeCoach>{
  Future<void> open(Widget page)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>page));
    if(mounted)setState((){});
  }
  @override Widget build(BuildContext context){
    final rows=lifeCoachRecommendations(widget.l);
    return Scaffold(appBar:AppBar(title:const Text('توصيات لينا')),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
      LinaCoach(title:'خطة تدريبك الشخصية',message:rows.isEmpty?'لا توجد أخطاء مسجلة حاليًا. ابدأ الحصة اليومية أو تدرب في المدينة.':'رتبت لك التدريبات حسب عدد الأخطاء المسجلة في آخر محاولة. ابدأ بالأول ثم صحح الباقي.',mood:'welcome'),
      const SizedBox(height:12),
      for(final row in rows)Padding(padding:const EdgeInsets.only(bottom:8),child:GlassPanel(child:ListTile(title:Text(row.title),subtitle:caption('${row.group} · ${row.errors} أخطاء'),onTap:()=>open(row.page()),trailing:const Icon(Icons.chevron_left)))),
      PrismAction(label:'حصتي اليومية مع لينا',icon:Icons.today_outlined,onTap:()=>open(AcademyDailyStudyPage(l:widget.l))),
      TextButton(onPressed:()=>open(AcademyTeacherPage(l:widget.l)),child:const Text('معلم لينا الشخصي')),
      TextButton(onPressed:()=>open(AcademyReviewPage(l:widget.l)),child:const Text('كل المراجعات')),
      caption('توصيات محلية مبنية على النتائج المسجلة، لا تستخدم نموذجًا سحابيًا ولا تدّعي قياس الطلاقة.'),
    ])));
  }
}
