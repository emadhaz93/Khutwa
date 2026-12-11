part of 'main.dart';

String localText(List<String> values,String lang)=>values[lang=='fr'?2:lang=='en'?1:0];
class InternationalQuestion{
  const InternationalQuestion(this.prompt,this.options,this.correct);
  final String prompt;final List<String> options;final int correct;
}
class InternationalUnit{
  const InternationalUnit(this.level,this.id,this.titles,this.explanations,this.examples,this.questions);
  final String level,id;final List<String> titles,explanations;
  final List<List<String>> examples;final List<InternationalQuestion> questions;
}
const internationalUnits=<InternationalUnit>[
 InternationalUnit('A1','intl-hello',['التعارف','Introductions','Se présenter'],['عند التعارف استخدم Ich heiße للاسم وIch komme aus للبلد. الفعل المصرف في الجملة الخبرية يحتل الموقع الثاني.','Use Ich heiße for your name and Ich komme aus for your country. In a main statement the finite verb occupies the second position.','Utilisez Ich heiße pour le nom et Ich komme aus pour le pays. Dans une proposition principale déclarative, le verbe conjugué occupe la deuxième position.'],[['Ich heiße Lina.','اسمي لينا.','My name is Lina.','Je m\'appelle Lina.'],['Ich komme aus Jordanien.','أنا من الأردن.','I come from Jordan.','Je viens de Jordanie.']],[InternationalQuestion('Ich ___ Lina.',['heiße','heißt','heißen'],0),InternationalQuestion('Woher kommst du?',['Ich bin müde.','Guten Abend.','Ich komme aus Jordanien.'],2),InternationalQuestion('Du ___ aus Paris.',['kommen','komme','kommst'],2)]),
 InternationalUnit('A2','intl-past',['الأمس والماضي','Talking about yesterday','Parler du passé'],['يتكون Perfekt من haben أو sein مع اسم المفعول في نهاية الجملة. أفعال الانتقال مثل fahren غالبًا تستخدم sein.','The perfect tense uses haben or sein plus a past participle at the end. Verbs of movement such as fahren often use sein.','Le parfait se forme avec haben ou sein et un participe passé en fin de phrase. Les verbes de déplacement comme fahren emploient souvent sein.'],[['Ich bin nach Berlin gefahren.','ذهبت إلى برلين.','I went to Berlin.','Je suis allé à Berlin.'],['Wir haben gestern gekocht.','طبخنا أمس.','We cooked yesterday.','Nous avons cuisiné hier.']],[InternationalQuestion('Ich ___ gestern nach Hause gegangen.',['habe','bin','werde'],1),InternationalQuestion('Wir haben Pizza ___.',['essen','isst','gegessen'],2),InternationalQuestion('Sie ___ den Film gesehen.',['wird','ist','hat'],2)]),
 InternationalUnit('B1','intl-reason',['الأسباب والروابط','Giving reasons','Donner des raisons'],['مع weil يتأخر الفعل المصرف إلى نهاية الجملة التابعة، بينما denn لا يغير ترتيب الجملة الرئيسية.','With weil, the finite verb moves to the end of the subordinate clause. Denn keeps main-clause word order.','Avec weil, le verbe conjugué se place à la fin de la subordonnée. Denn conserve l\'ordre de la proposition principale.'],[['Ich bleibe zu Hause, weil ich krank bin.','أبقى في المنزل لأنني مريض.','I stay home because I am ill.','Je reste à la maison parce que je suis malade.'],['Ich gehe früh, denn ich muss arbeiten.','أغادر مبكرًا لأنني يجب أن أعمل.','I leave early because I have to work.','Je pars tôt car je dois travailler.']],[InternationalQuestion('Ich lerne Deutsch, weil ich in Berlin ___.',['wohne','ich wohne','wohnen'],0),InternationalQuestion('Ich komme später, denn ___.',['muss ich arbeiten','ich arbeiten muss','ich muss arbeiten'],2),InternationalQuestion('Er bleibt zu Hause, weil er müde ___.',['bist','sein','ist'],2)]),
 InternationalUnit('B2','intl-passive',['المبني للمجهول','The passive voice','La voix passive'],['يُستعمل werden مع اسم المفعول للمبني للمجهول الدال على عملية. في Perfekt تُستخدم صيغة worden، لا geworden.','The process passive uses werden with the past participle. In the perfect passive, use worden, not geworden.','Le passif d\'action se construit avec werden et le participe passé. Au parfait passif, on utilise worden et non geworden.'],[['Der Antrag wird geprüft.','يتم فحص الطلب.','The application is being reviewed.','La demande est en cours d\'examen.'],['Der Antrag ist geprüft worden.','تم فحص الطلب.','The application has been reviewed.','La demande a été examinée.']],[InternationalQuestion('Die Dokumente ___ morgen verschickt.',['werden','wird','hat'],0),InternationalQuestion('Der Vertrag ist unterschrieben ___.',['worden','werden','geworden'],0),InternationalQuestion('Die Rechnung wird ___.',['bezahle','bezahlt','bezahlen'],1)]),
 InternationalUnit('C1','intl-evidence',['التحفظ في الاستنتاج','Qualified conclusions','Nuancer une conclusion'],['فرّق بين الملاحظة والإثبات. تُظهر صيغة deutet darauf hin تحفظًا مناسبًا، وتُستخدم allerdings لإضافة قيد.','Distinguish evidence from proof. Deutet darauf hin signals a tentative inference; allerdings introduces a qualification.','Distinguez un indice d\'une preuve. Deutet darauf hin exprime une inférence prudente ; allerdings introduit une réserve.'],[['Die Daten deuten darauf hin, dass sich die Lage verbessert.','تشير البيانات إلى احتمال تحسن الوضع.','The data suggest that the situation is improving.','Les données suggèrent que la situation s\'améliore.'],['Ein kausaler Zusammenhang ist allerdings nicht belegt.','لكن العلاقة السببية غير مثبتة.','However, a causal link has not been established.','Cependant, aucun lien causal n\'a été établi.']],[InternationalQuestion('Die Ergebnisse ___ darauf hin, dass …',['deuten','zwingen','beweisen'],0),InternationalQuestion('Ein Zusammenhang ist noch kein ___ für Kausalität.',['Grundstück','Vertrag','Beweis'],2),InternationalQuestion('Die Daten sind interessant; ___ bleiben Fragen offen.',['damit immer','allerdings','deshalb niemals'],1)]),
 InternationalUnit('C2','intl-nuance',['الدقة والتوازن','Nuance and precision','Nuance et précision'],['تُستخدم zwar مع jedoch أو aber للاعتراف بحجة ثم تقييدها. hinreichend تعني كافيًا وليس مجرد ممكن.','Use zwar with jedoch or aber to acknowledge a point while qualifying it. Hinreichend means sufficient, not merely possible.','Utilisez zwar avec jedoch ou aber pour concéder un point tout en le nuançant. Hinreichend signifie suffisant, et non simplement possible.'],[['Der Einwand ist zwar berechtigt, jedoch nicht ausschlaggebend.','الاعتراض مبرر لكنه ليس حاسمًا.','The objection is valid, but not decisive.','L\'objection est certes justifiée, mais non décisive.'],['Die Nachfrage ist kein hinreichender Nachweis.','الطلب ليس إثباتًا كافيًا.','Demand is not sufficient evidence.','La demande ne constitue pas une preuve suffisante.']],[InternationalQuestion('Der Vorschlag ist zwar teuer, ___ langfristig sinnvoll.',['jedoch','weil','indem'],0),InternationalQuestion('Ein Indiz ist kein ___ Nachweis.',['hinreichenden','hinreichendem','hinreichender'],2),InternationalQuestion('Eine sachgerechte Entscheidung erfordert eine ___.',['Abfahrt','Abwägung','Ausrede'],1)])
];

class InternationalHome extends StatefulWidget{
  const InternationalHome({super.key,required this.l,required this.onSettings,required this.onBackup,required this.onAccount,required this.onLanguages,this.onFullGerman});final Learning l;final VoidCallback onSettings,onBackup,onAccount,onLanguages;final VoidCallback? onFullGerman;
  @override State<InternationalHome> createState()=>_InternationalHomeState();
}
class _InternationalHomeState extends State<InternationalHome>{
  String t(String a,String e,String f)=>tr(widget.l.uiLang,a,e,f);
  Future<void> open(InternationalUnit u)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>InternationalLesson(l:widget.l,unit:u)));
    if(mounted)setState((){});
  }
  @override Widget build(BuildContext context){
    final l=widget.l,course=courseFor(l.targetLang);
    final done=course.where((u)=>(l.internationalScores[u.id]??0)==3).length;
    final active=course.firstWhere((u)=>u.level==l.targetLevel&&(l.internationalScores[u.id]??0)<3,orElse:()=>course.firstWhere((u)=>u.level==l.targetLevel,orElse:()=>course.first));
    return Directionality(textDirection:l.uiLang=='ar'?TextDirection.rtl:TextDirection.ltr,child:Scaffold(
      appBar:AppBar(title:const Text('KHUTWA'),actions:[IconButton(onPressed:widget.onLanguages,icon:const Icon(Icons.language),tooltip:t('اللغات','Languages','Langues')),IconButton(onPressed:widget.onSettings,icon:const Icon(Icons.tune),tooltip:t('الإعدادات','Settings','Paramètres'))]),
      body:ListView(padding:const EdgeInsets.all(18),children:[
        Container(padding:const EdgeInsets.all(22),decoration:BoxDecoration(color:const Color(0xff141f35),borderRadius:BorderRadius.circular(26)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(l.targetLang=='de'?t('رحلتك تبدأ هنا','Your German journey','Votre parcours allemand'):t('تعلّم ${targetName(l.targetLang,l.uiLang)}','Learn ${targetName(l.targetLang,l.uiLang)}','Apprendre : ${targetName(l.targetLang,l.uiLang)}'),style:const TextStyle(color:Colors.white,fontSize:28,fontWeight:FontWeight.w800)),
          const SizedBox(height:8),Text('${l.targetLevel} · ${purposeText(l.uiLang,l.purpose)} · ${l.minutes} min',style:const TextStyle(color:Color(0xffd6f969))),
          const SizedBox(height:16),fullButton(t('ابدأ درسك','Start your lesson','Commencer la leçon'),()=>open(active),icon:Icons.play_arrow_rounded)
        ])),
        if(widget.onFullGerman!=null)...[const SizedBox(height:12),glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading(t('الأكاديمية الألمانية الكاملة','Full German academy','Académie allemande complète')),caption(t('الرئيسية والمناهج والقصص والألعاب والامتحانات · الشرح العربي حاليًا','Home, courses, stories, games and exams · Arabic explanations for now','Accueil, cours, histoires, jeux et examens · explications en arabe pour le moment')),const SizedBox(height:9),fullButton(t('افتح الرئيسية الكاملة','Open full academy','Ouvrir l’académie complète'),widget.onFullGerman,icon:Icons.home_rounded)]))],
        const SizedBox(height:12),glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading(t('المسار متعدد اللغات','Multilingual starter course','Parcours multilingue initial')),caption(l.targetLang=='de'?t('6 وحدات مترجمة بالكامل، وحدة لكل مستوى. المنهج الموسع العربي منفصل حاليًا.','6 fully translated starter units, one per level. The full Arabic course is currently separate.','6 unités initiales traduites, une par niveau. Le parcours arabe complet est actuellement séparé.'):t('3 وحدات أولية من A1.','3 introductory A1 units.','3 unités d’introduction A1.')),const SizedBox(height:10),progress(done/course.length),caption('$done / ${course.length}')])),
        const SizedBox(height:12),for(final u in course)Padding(padding:const EdgeInsets.only(bottom:8),child:InkWell(onTap:()=>open(u),borderRadius:BorderRadius.circular(16),child:glass(Row(children:[CircleAvatar(backgroundColor:mint,child:Text(u.level)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading(localText(u.titles,l.teachLang)),caption('${l.internationalScores[u.id]??0} / 3')])),Icon((l.internationalScores[u.id]??0)==3?Icons.check_circle:Icons.chevron_right,color:teal)])))),
        OutlinedButton.icon(onPressed:widget.onAccount,icon:const Icon(Icons.account_circle_outlined),label:Text(t('حساب المشترك','Learner account','Compte apprenant'))),
        OutlinedButton.icon(onPressed:widget.onBackup,icon:const Icon(Icons.shield_outlined),label:Text(t('نسخ التقدم (واجهة عربية)','Progress backup (Arabic screen)','Sauvegarde (écran arabe)')))
      ])
    ));
  }
}
class InternationalLesson extends StatefulWidget{
  const InternationalLesson({super.key,required this.l,required this.unit});final Learning l;final InternationalUnit unit;
  @override State<InternationalLesson> createState()=>_InternationalLessonState();
}
class _InternationalLessonState extends State<InternationalLesson>{
  final answers=<int,int>{};bool finished=false,busy=false;
  String t(String a,String e,String f)=>tr(widget.l.uiLang,a,e,f);
  int get score=>widget.unit.questions.asMap().entries.where((e)=>answers[e.key]==e.value.correct).length;
  Future<void> finish()async{
    setState(()=>busy=true);
    try{await widget.l.saveInternational(widget.unit.id,score);if(mounted)setState(()=>finished=true);}
    catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(t('تعذر الحفظ','Save failed','Échec de l’enregistrement'))));}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context){
    final l=widget.l,u=widget.unit;
    return Directionality(textDirection:l.uiLang=='ar'?TextDirection.rtl:TextDirection.ltr,child:Scaffold(appBar:AppBar(title:Text(localText(u.titles,l.teachLang))),body:ListView(padding:const EdgeInsets.all(18),children:[
      badge(u.level),const SizedBox(height:10),heading(t('افهم القاعدة','Understand the rule','Comprendre la règle')),
      const SizedBox(height:8),glass(Text(localText(u.explanations,l.teachLang),textDirection:l.teachLang=='ar'?TextDirection.rtl:TextDirection.ltr,style:const TextStyle(height:1.7)),color:mint),
      const SizedBox(height:14),heading(t('أمثلة','Examples','Exemples')),
      for(final e in u.examples)Padding(padding:const EdgeInsets.only(top:8),child:glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Expanded(child:german(e[0])),IconButton(onPressed:()=>speak(context,e[0],locale:l.targetLang=='en'?'en-US':l.targetLang=='fr'?'fr-FR':'de-DE'),icon:const Icon(Icons.volume_up_outlined))]),Text(localText(e.sublist(1),l.teachLang),textDirection:l.teachLang=='ar'?TextDirection.rtl:TextDirection.ltr)]))),
      const SizedBox(height:16),heading(t('تدرّب','Practice','Entraînement')),
      for(int i=0;i<u.questions.length;i++)Padding(padding:const EdgeInsets.only(top:10),child:glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[german(u.questions[i].prompt),const SizedBox(height:8),
        for(int j=0;j<u.questions[i].options.length;j++)Padding(padding:const EdgeInsets.only(bottom:6),child:InkWell(onTap:finished||busy?null:()=>setState(()=>answers[i]=j),child:panel(Row(children:[Icon(answers[i]==j?Icons.radio_button_checked:Icons.radio_button_unchecked,color:teal),const SizedBox(width:8),Expanded(child:german(u.questions[i].options[j],size:15))]),color:finished&&j==u.questions[i].correct?mint:answers[i]==j?const Color(0xffeee9fc):Colors.white,padding:const EdgeInsets.all(10))))
      ]))),
      const SizedBox(height:14),
      if(finished)...[heading('${t('نتيجتك','Your result','Votre résultat')}: $score / 3'),const SizedBox(height:8),fullButton(t('العودة','Back','Retour'),()=>Navigator.pop(context))]
      else fullButton(t('تحقق من إجاباتك','Check answers','Vérifier les réponses'),answers.length==u.questions.length&&!busy?finish:null)
    ])));
  }
}
