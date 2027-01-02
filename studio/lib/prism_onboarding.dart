part of 'main.dart';

const prismPurposes={'life':'الحياة اليومية','work':'العمل','study':'الدراسة','travel':'السفر','exam':'امتحان اللغة'};
const prismSkills={'talk':'المحادثة','listen':'الاستماع','pronounce':'النطق','read':'القراءة','write':'الكتابة'};
const prismNative={'ar':'العربية','en':'English','de':'Deutsch','tr':'Türkçe','fr':'Français','es':'Español','other':'أخرى'};

/// Localized setup and written screening interface; existing course content is unchanged.
const _prismSetupLanguages=['en','de','tr','fr','es'];
const _prismSetupCopy=<String,List<String>>{
  "اختبار البداية":["Placement check","Einstufungstest","Seviye testi","Test de niveau","Prueba de nivel"],
  "نقطة بدايتك المقترحة":["Your suggested starting level","Dein empfohlenes Startniveau","Önerilen başlangıç seviyen","Votre niveau de départ conseillé","Tu nivel inicial recomendado"],
  "خلينا نعرف من وين تبدأ":["Find your starting level","Finde dein Startniveau","Başlangıç seviyeni bul","Trouvez votre niveau de départ","Encuentra tu nivel inicial"],
  "يمكنك قبول الاقتراح أو الرجوع واختيار مستواك.":["Accept the suggestion or go back and choose your level.","Übernimm die Empfehlung oder wähle dein Niveau selbst.","Öneriyi kabul et veya dönüp seviyeni seç.","Acceptez la suggestion ou choisissez votre niveau vous-même.","Acepta la sugerencia o vuelve y elige tu nivel."],
  "من 4 إلى 12 سؤالًا مكتوبًا، دون وقت محدد. ينتقل الاختبار إلى مستوى أصعب حسب إجاباتك.":["4 to 12 written questions, untimed. The test gets harder depending on your answers.","4 bis 12 schriftliche Fragen ohne Zeitlimit. Je nach Antworten wird der Test schwieriger.","Süre sınırı olmadan 4–12 yazılı soru. Yanıtlarına göre test zorlaşır.","4 à 12 questions écrites, sans limite de temps. La difficulté dépend de vos réponses.","De 4 a 12 preguntas escritas, sin límite de tiempo. La dificultad aumenta según tus respuestas."],
  "لا أعرف الإجابة":["I don't know","Ich weiß es nicht","Bilmiyorum","Je ne sais pas","No lo sé"],
  "إجابات صحيحة":["correct answers","richtige Antworten","doğru yanıt","bonnes réponses","respuestas correctas"],
  "أسئلة تم تجاوزها":["questions skipped","übersprungene Fragen","atlanan soru","questions ignorées","preguntas omitidas"],
  "اقتراح بداية مبني على أسئلة قواعد وفهم مكتوبة فقط. لا يقيس الاستماع أو المحادثة أو الكتابة الحرة، ولا يثبت مستوى CEFR. أقصى اقتراح هنا B2.":["Based only on written grammar and comprehension questions. It does not assess listening, speaking or free writing, and does not certify a CEFR level. The highest recommendation is B2.","Nur schriftliche Grammatik- und Verständnisfragen. Hörverstehen, Sprechen und freies Schreiben werden nicht geprüft; kein GER-Nachweis. Höchste Empfehlung: B2.","Yalnızca yazılı dil bilgisi ve anlama sorularına dayanır. Dinleme, konuşma veya serbest yazmayı ölçmez; CEFR düzeyini belgelemez. En yüksek öneri B2.","Uniquement des questions écrites de grammaire et de compréhension. Ne mesure ni l’écoute, ni l’oral, ni la rédaction libre ; ne certifie pas un niveau CECRL. Suggestion maximale : B2.","Solo se basa en preguntas escritas de gramática y comprensión. No evalúa escucha, conversación ni escritura libre y no certifica un nivel MCER. Recomendación máxima: B2."],
  "اعتمد المستوى المقترح":["Use suggested level","Empfohlenes Niveau übernehmen","Önerilen seviyeyi kullan","Utiliser le niveau conseillé","Usar el nivel recomendado"],
  "اختيار المستوى بنفسي":["Choose my own level","Niveau selbst wählen","Seviyemi kendim seç","Choisir mon niveau","Elegir mi nivel"],
  "الاختبار اختياري؛ لا تُحفظ إجاباتك ولا تتغير درجات الدروس.":["Optional. Your answers are not saved and lesson scores are unchanged.","Freiwillig. Antworten werden nicht gespeichert; Lektionsergebnisse bleiben unverändert.","İsteğe bağlıdır. Yanıtların kaydedilmez ve ders puanların değişmez.","Facultatif. Vos réponses ne sont pas enregistrées et vos scores restent inchangés.","Opcional. No se guardan tus respuestas ni cambian tus puntuaciones."],
  "رجوع":["Back","Zurück","Geri","Retour","Atrás"],
  "تعديل خطتي":["Edit my plan","Lernplan ändern","Planımı düzenle","Modifier mon plan","Editar mi plan"],
  "خطوتك الأولى":["Your first step","Dein erster Schritt","İlk adımın","Votre premier pas","Tu primer paso"],
  "من أين نبدأ؟":["Where should we start?","Wo fangen wir an?","Nereden başlayalım?","Par où commencer ?","¿Por dónde empezamos?"],
  "اسحب لاختيار المستوى · Scroll to choose":["Scroll to choose your level","Wische, um dein Niveau zu wählen","Seviyeni seçmek için kaydır","Faites défiler pour choisir votre niveau","Desliza para elegir tu nivel"],
  "لا أعرف مستواي · اختبار اختياري":["Not sure? Optional placement test","Unsicher? Optionaler Einstufungstest","Emin değil misin? İsteğe bağlı seviye testi","Un doute ? Test facultatif","¿Tienes dudas? Prueba opcional"],
  "خطتك الشخصية":["Your personal plan","Dein persönlicher Lernplan","Kişisel öğrenme planın","Votre plan personnalisé","Tu plan personal"],
  "الاختيارات اختيارية، ويمكن تعديلها لاحقًا.":["All choices are optional and can be changed later.","Alle Angaben sind freiwillig und später änderbar.","Tüm seçimler isteğe bağlıdır ve sonradan değiştirilebilir.","Tous les choix sont facultatifs et modifiables.","Todas las opciones son voluntarias y se pueden cambiar."],
  "هدفك من الألمانية":["Your goal for German","Dein Ziel für Deutsch","Almanca öğrenme hedefin","Votre objectif en allemand","Tu objetivo con el alemán"],
  "وقت يومي مناسب لك":["Daily study time","Tägliche Lernzeit","Günlük çalışma süresi","Temps d’étude quotidien","Tiempo de estudio diario"],
  "بالدقائق · يمكنك تغييره لاحقًا.":["Minutes · change anytime","Minuten · jederzeit änderbar","Dakika · istediğinde değiştir","Minutes · modifiable à tout moment","Minutos · cámbialos cuando quieras"],
  "مهارات إضافية":["Extra skills","Zusätzliche Fertigkeiten","Ek beceriler","Compétences supplémentaires","Habilidades adicionales"],
  "الاسم (اختياري)":["Name (optional)","Name (optional)","Ad (isteğe bağlı)","Prénom (facultatif)","Nombre (opcional)"],
  "كيف نناديك؟":["What should we call you?","Wie sollen wir dich nennen?","Sana nasıl hitap edelim?","Comment vous appeler ?","¿Cómo te llamamos?"],
  "التالي":["Next","Weiter","İleri","Suivant","Siguiente"],
  "حفظ الخطة":["Save plan","Plan speichern","Planı kaydet","Enregistrer le plan","Guardar plan"],
  "ابدأ رحلتي":["Start my journey","Lernreise starten","Öğrenmeye başla","Commencer mon parcours","Iniciar mi recorrido"],
  "تعذّر حفظ اختياراتك. حاول مجددًا.":["Could not save your choices. Try again.","Speichern fehlgeschlagen. Versuche es erneut.","Seçimler kaydedilemedi. Tekrar dene.","Impossible d’enregistrer. Réessayez.","No se pudieron guardar los cambios. Inténtalo de nuevo."],
  "الحياة اليومية":["Daily life","Alltag","Günlük yaşam","Vie quotidienne","Vida cotidiana"],
  "العمل":["Work","Arbeit","İş","Travail","Trabajo"],
  "الدراسة":["Study","Studium","Eğitim","Études","Estudios"],
  "السفر":["Travel","Reisen","Seyahat","Voyages","Viajes"],
  "امتحان اللغة":["Language exam","Sprachprüfung","Dil sınavı","Examen de langue","Examen de idioma"],
  "المحادثة":["Speaking","Sprechen","Konuşma","Expression orale","Conversación"],
  "الاستماع":["Listening","Hören","Dinleme","Compréhension orale","Escucha"],
  "النطق":["Pronunciation","Aussprache","Telaffuz","Prononciation","Pronunciación"],
  "القراءة":["Reading","Lesen","Okuma","Lecture","Lectura"],
  "الكتابة":["Writing","Schreiben","Yazma","Écriture","Escritura"],
  "الخيار السابق":["Previous option","Vorherige Option","Önceki seçenek","Option précédente","Opción anterior"],
  "الخيار التالي":["Next option","Nächste Option","Sonraki seçenek","Option suivante","Opción siguiente"],
};
const _prismSetupBands=<String,List<String>>{
  'en':["Basics and simple phrases","Everyday communication","Independent communication","Complex texts and discussion","Advanced academic and professional language","Precise and nuanced expression"],
  'de':["Grundlagen und einfache Sätze","Kommunikation im Alltag","Selbstständige Kommunikation","Komplexe Texte und Diskussionen","Anspruchsvolle Berufs- und Bildungssprache","Präziser und differenzierter Ausdruck"],
  'tr':["Temel ifadeler ve basit cümleler","Günlük iletişim","Bağımsız iletişim","Karmaşık metinler ve tartışmalar","İleri akademik ve mesleki dil","Hassas ve ayrıntılı ifade"],
  'fr':["Bases et phrases simples","Communication quotidienne","Communication autonome","Textes complexes et discussions","Langue académique et professionnelle avancée","Expression précise et nuancée"],
  'es':["Fundamentos y frases sencillas","Comunicación cotidiana","Comunicación independiente","Textos complejos y debates","Lengua académica y profesional avanzada","Expresión precisa y matizada"],
};
String prismSetupText(String language,String arabic){
  final at=_prismSetupLanguages.indexOf(language=='other'?'en':language);
  return at<0?arabic:(_prismSetupCopy[arabic]?[at]??arabic);
}
String prismSetupBand(String language,int index)=>_prismSetupBands[language=='other'?'en':language]?[index]??bandHints[index];

class PrismOnboarding extends StatefulWidget{
  const PrismOnboarding({super.key,required this.l,required this.onDone,required this.onBack});
  final Learning l;
  final VoidCallback onDone,onBack;
  @override State<PrismOnboarding> createState()=>_PrismOnboardingState();
}
class _PrismOnboardingState extends State<PrismOnboarding>{
  late final name=TextEditingController(text:widget.l.name);
  late String level=widget.l.level,native=widget.l.nativeLanguage,purpose=widget.l.learningPurpose;
  late int minutes=widget.l.dailyMinutes;
  late Set<String> skills={...widget.l.focusSkills};
  String tr(String value)=>prismSetupText(native,value);
  int step=0;
  bool busy=false;
  String error='';
  int get goal=>minutes<=5?1:minutes<=10?2:3;
  @override void dispose(){name.dispose();super.dispose();}
  void back(){if(busy)return;FocusScope.of(context).unfocus();if(step>0){setState(()=>step--);}else{widget.onBack();}}
  Future<void> next()async{
    if(busy)return;
    FocusScope.of(context).unfocus();
    if(step<4){setState(()=>step++);return;}
    final l=widget.l;
    final old=(l.name,l.level,l.goal,l.started,l.nativeLanguage,l.learningPurpose,l.dailyMinutes,l.focusSkills);
    setState((){busy=true;error='';});
    l.name=name.text.trim();l.level=level;l.goal=goal;l.started=true;
    l.nativeLanguage=native;l.learningPurpose=purpose;l.dailyMinutes=minutes;l.focusSkills=Set<String>.of(skills);
    try{await l.save();}
    catch(_){
      l.name=old.$1;l.level=old.$2;l.goal=old.$3;l.started=old.$4;l.nativeLanguage=old.$5;l.learningPurpose=old.$6;l.dailyMinutes=old.$7;l.focusSkills=old.$8;
      if(mounted)setState((){busy=false;error=tr('تعذّر حفظ اختياراتك. حاول مجددًا.');});
      return;
    }
    if(mounted)widget.onDone();
  }
  Future<void> placement()async{
    final result=await Navigator.push<String>(context,MaterialPageRoute(builder:(pageContext)=>Theme(
      data:auroraTheme(Theme.of(pageContext),auroraNight(context)),child:PrismPlacementPage(language:native))));
    if(mounted&&result!=null&&Learning.levels.contains(result))setState(()=>level=result);
  }
  String localized(String ar,String existing)=>native=='ar'?ar:tr(existing);
  String minuteLabel(int n){
    if(native=='ar')return '$n ${n==5||n==10?'دقائق':'دقيقة'}';
    final unit=const {'en':'min','de':'Min.','tr':'dk','fr':'min','es':'min'}[native]??'min';
    return '$n $unit';
  }
  Widget personalStep(){
    const purposes=['study','work','life','travel','exam'];
    const skillOrder=['talk','listen','read','write','pronounce'];
    const times=[5,10,15,20,30];
    final labels=step==2?[for(final p in purposes)tr(prismPurposes[p]!)]
      :step==3?[for(final n in times)minuteLabel(n)]
      :[for(final skill in skillOrder)tr(prismSkills[skill]!)];
    final icons=step==2?const [Icons.school_outlined,Icons.work_outline,Icons.coffee_outlined,Icons.flight_outlined,Icons.assignment_outlined]
      :step==3?List<IconData>.filled(times.length,Icons.timer_outlined)
      :const [Icons.forum_outlined,Icons.headphones,Icons.menu_book_outlined,Icons.edit_outlined,Icons.mic_none];
    final selected=step==2?{purposes.indexOf(purpose)}:step==3?{times.indexOf(minutes)}
      :{for(var i=0;i<skillOrder.length;i++)if(skills.contains(skillOrder[i]))i};
    final title=step==2?localized('ما هدفك من الألمانية؟','هدفك من الألمانية')
      :step==3?localized('كم وقتًا يناسبك يوميًا؟','وقت يومي مناسب لك')
      :localized('ما المهارة التي تريد تقويتها؟','مهارات إضافية');
    final subtitle=step==2?localized('اختر هدفك الرئيسي لتجربة تعليم مخصصة لك.','الاختيارات اختيارية، ويمكن تعديلها لاحقًا.')
      :step==3?localized('اختر المدة اليومية التي تريد تخصيصها للدراسة.','بالدقائق · يمكنك تغييره لاحقًا.')
      :localized('اختر مهارة إضافية للتركيز عليها في رحلتك التعليمية.','الاختيارات اختيارية، ويمكن تعديلها لاحقًا.');
    return PrismPreferenceStep(
      key:ValueKey('preference-$step'),language:native,step:step-1,
      title:title,subtitle:subtitle,labels:labels,icons:icons,selected:selected,
      onSelect:busy?null:(i)=>setState((){
        if(step==2){purpose=purposes[i];}
        else if(step==3){minutes=times[i];}
        else{skills={skillOrder[i]};}
      }),onBack:busy?null:back,onNext:busy?null:next,error:error,
      action:tr(step<4?'التالي':widget.l.started?'حفظ الخطة':'ابدأ رحلتي'),
      headingText:tr(widget.l.started?'تعديل خطتي':'خطوتك الأولى'),
    );
  }
  @override Widget build(BuildContext context)=>PopScope(canPop:false,onPopInvokedWithResult:(popped,_) {
    if(!popped)back();
  },child:Directionality(textDirection:native=='ar'?TextDirection.rtl:TextDirection.ltr,
    child:step>=2?personalStep():Scaffold(
    appBar:AppBar(leading:IconButton(tooltip:tr('رجوع'),onPressed:busy?null:back,icon:const Icon(Icons.arrow_back)),title:Text(tr(widget.l.started?'تعديل خطتي':'خطوتك الأولى'))),
    body:GlassBackdrop(child:SafeArea(bottom:false,child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:550),child:ListView(
      key:ValueKey(step),padding:const EdgeInsets.fromLTRB(16,10,16,20),keyboardDismissBehavior:ScrollViewKeyboardDismissBehavior.onDrag,children:[
        Row(children:[Expanded(child:progress((step+1)/2)),const SizedBox(width:12),caption('${step+1} / 2')]),
        const SizedBox(height:20),
        if(step==0)...[
          Icon(Icons.language_rounded,size:58,color:auroraAccent(context)),
          const SizedBox(height:12),
          heading('اختر لغتك · Choose your language'),
          caption('اسحب لأعلى أو لأسفل · Scroll to choose'),
          const SizedBox(height:12),
          PrismWheel(key:const ValueKey('language-wheel'),values:prismNative.keys.toList(),labels:prismNative.values.toList(),language:native,value:native,onChanged:(v)=>setState(()=>native=v)),
          const SizedBox(height:12),
          Text(linaGlobalCopy[native]?.notice??linaGlobalCopy['en']!.notice,textAlign:TextAlign.center),
        ]else...[
          Icon(Icons.school_outlined,size:58,color:auroraAccent(context)),
          const SizedBox(height:12),
          Text(tr('من أين نبدأ؟'),style:TextStyle(fontSize:28,fontWeight:FontWeight.w800,color:auroraInk(context))),
          caption(tr('اسحب لاختيار المستوى · Scroll to choose')),
          const SizedBox(height:12),
          PrismWheel(key:const ValueKey('level-wheel'),values:Learning.levels,labels:Learning.levels,language:native,value:level,onChanged:(v)=>setState(()=>level=v)),
          const SizedBox(height:10),
          GlassPanel(child:Column(children:[heading(native=='ar'?bandNames[Learning.levels.indexOf(level)]:level),Text(prismSetupBand(native,Learning.levels.indexOf(level)),textAlign:TextAlign.center)])),
          TextButton.icon(onPressed:busy?null:placement,icon:const Icon(Icons.quiz_outlined),label:Text(tr('لا أعرف مستواي · اختبار اختياري'))),
          TextField(controller:name,maxLength:30,enabled:!busy,
            decoration:InputDecoration(labelText:tr('الاسم (اختياري)'),hintText:tr('كيف نناديك؟'),counterText:'',border:const OutlineInputBorder())),
        ],
      ],
    ))))),
    bottomNavigationBar:SafeArea(top:false,child:Padding(padding:const EdgeInsets.fromLTRB(16,7,16,12),child:PrismAction(label:tr('التالي'),onTap:busy?null:next,icon:Icons.arrow_forward_rounded))),
  )));
}

/// Five visible choices matching the supplied Prism concept, with tap, drag,
/// and accessible arrow alternatives. On a small display the page can scroll.
class PrismPreferenceStep extends StatefulWidget {
  const PrismPreferenceStep({super.key,required this.language,required this.step,
    required this.title,required this.subtitle,required this.labels,required this.icons,
    required this.selected,required this.onSelect,required this.onBack,required this.onNext,
    required this.action,required this.headingText,required this.error});
  final String language,title,subtitle,action,headingText,error;
  final int step;
  final List<String> labels;
  final List<IconData> icons;
  final Set<int> selected;
  final ValueChanged<int>? onSelect;
  final VoidCallback? onBack,onNext;
  @override State<PrismPreferenceStep> createState()=>_PrismPreferenceStepState();
}
class _PrismPreferenceStepState extends State<PrismPreferenceStep> {
  double drag=0;
  int get current=>widget.selected.isEmpty?0:widget.selected.first;
  String tr(String ar)=>prismSetupText(widget.language,ar);
  void select(int i){
    if(i<0||i>=widget.labels.length||widget.onSelect==null)return;
    HapticFeedback.selectionClick();
    widget.onSelect!(i);
  }
  Widget arrow(int offset){
    final enabled=widget.onSelect!=null&&current+offset>=0&&current+offset<widget.labels.length;
    return IconButton(
      tooltip:tr(offset<0?'الخيار السابق':'الخيار التالي'),
      onPressed:enabled?()=>select(current+offset):null,
      icon:Icon(offset<0?Icons.keyboard_double_arrow_up_rounded:Icons.keyboard_double_arrow_down_rounded,
        size:29,color:enabled?const Color(0xffdcb1ff):const Color(0xff76658e)),
    );
  }
  Widget option(int i,double rowHeight){
    final active=widget.selected.contains(i);
    final distance=(i-current).abs();
    return Semantics(button:true,selected:active,child:Padding(
      padding:EdgeInsets.symmetric(horizontal:active?0:distance==1?10:20,vertical:3),
      child:Material(color:Colors.transparent,child:InkWell(
        borderRadius:BorderRadius.circular(26),
        onTap:widget.onSelect==null?null:()=>select(i),
        child:AnimatedContainer(duration:const Duration(milliseconds:160),
          constraints:BoxConstraints(minHeight:rowHeight+(active?8:0)),
          padding:const EdgeInsets.symmetric(horizontal:14,vertical:6),
          decoration:BoxDecoration(
            borderRadius:BorderRadius.circular(26),
            gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
              colors:active?const [Color(0xffb06bd7),Color(0xff6348ac),Color(0xff7652c5)]
                :const [Color(0xff302747),Color(0xff25223e),Color(0xff342b50)]),
            border:Border.all(color:active?const Color(0xfff3cfff):const Color(0xff40345c),width:active?2:1),
            boxShadow:active?const [BoxShadow(color:Color(0x88bf73ff),blurRadius:17,spreadRadius:1)]:const [],
          ),
          child:Row(children:[
            Icon(widget.icons[i],color:active?Colors.white:const Color(0xffc19bed),size:30),
            const SizedBox(width:10),
            Expanded(child:Text(widget.labels[i],textAlign:TextAlign.center,
              style:TextStyle(fontSize:active?21:18,height:1.3,color:Colors.white,fontWeight:FontWeight.w700))),
            const SizedBox(width:8),
            SizedBox(width:24,child:active?const Icon(Icons.check_circle,color:Colors.white,size:24):null),
          ]),
        ),
      )),
    ));
  }
  @override Widget build(BuildContext context){
    final rtl=widget.language=='ar';
    final swipe=rtl?'اسحب للأعلى أو للأسفل للاختيار':const {
      'en':'Swipe up or down to choose','de':'Wische nach oben oder unten',
      'tr':'Seçmek için yukarı veya aşağı kaydır','fr':'Balayez vers le haut ou le bas',
      'es':'Desliza hacia arriba o abajo',
    }[widget.language]??'Swipe up or down to choose';
    return Scaffold(backgroundColor:const Color(0xff18142e),body:DecoratedBox(
      decoration:const BoxDecoration(gradient:RadialGradient(center:Alignment(-.85,.45),radius:1.3,
        colors:[Color(0xff43215f),Color(0xff211936),Color(0xff17142d)],stops:[0,.47,1])),
      child:SafeArea(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:540),
        child:LayoutBuilder(builder:(context,box){
          final rowHeight=(box.maxHeight*.071).clamp(46.0,68.0).toDouble();
          return Padding(padding:const EdgeInsets.fromLTRB(16,4,16,12),child:Column(children:[
            Row(children:[
              IconButton(tooltip:tr('رجوع'),onPressed:widget.onBack,
                icon:Icon(rtl?Icons.arrow_forward_rounded:Icons.arrow_back_rounded,color:Colors.white)),
              Expanded(child:Text(widget.headingText,textAlign:TextAlign.center,
                style:const TextStyle(color:Colors.white,fontSize:24,fontWeight:FontWeight.w700))),
              const SizedBox(width:48),
            ]),
            const SizedBox(height:10),
            Row(textDirection:TextDirection.ltr,children:[
              Text('${widget.step} / 3',style:const TextStyle(color:Colors.white,fontSize:15,fontWeight:FontWeight.w600)),
              const SizedBox(width:12),
              Expanded(child:ClipRRect(borderRadius:BorderRadius.circular(20),child:SizedBox(height:9,
                child:Stack(fit:StackFit.expand,children:[
                  const ColoredBox(color:Color(0xff4b4268)),
                  Align(alignment:Alignment.centerLeft,child:FractionallySizedBox(widthFactor:widget.step/3,
                    child:const DecoratedBox(decoration:BoxDecoration(gradient:LinearGradient(colors:[Color(0xffae75f8),Color(0xffd58bda)]))))),
                ])))),
            ]),
            const SizedBox(height:14),
            Expanded(child:SingleChildScrollView(child:Column(children:[
              Text(widget.title,textAlign:TextAlign.center,
                style:const TextStyle(color:Colors.white,fontSize:26,height:1.4,fontWeight:FontWeight.w800)),
              const SizedBox(height:4),
              Text(widget.subtitle,textAlign:TextAlign.center,
                style:const TextStyle(color:Color(0xffd9cfe9),fontSize:14,height:1.5)),
              const SizedBox(height:18),
              Container(margin:const EdgeInsets.symmetric(horizontal:10),padding:const EdgeInsets.fromLTRB(8,0,8,0),
                decoration:BoxDecoration(borderRadius:BorderRadius.circular(38),
                  gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
                    colors:[Color(0xff302344),Color(0xff211a39),Color(0xff352453)]),
                  border:Border.all(color:const Color(0xff7854a7),width:1.6)),
                child:Column(children:[
                  arrow(-1),
                  GestureDetector(behavior:HitTestBehavior.opaque,
                    onVerticalDragStart:(_)=>drag=0,
                    onVerticalDragUpdate:(d)=>drag+=d.delta.dy,
                    onVerticalDragEnd:(_){if(drag.abs()>24)select(current+(drag<0?1:-1));drag=0;},
                    child:Column(children:[for(var i=0;i<widget.labels.length;i++)option(i,rowHeight)])),
                  arrow(1),
                ])),
              const SizedBox(height:16),
              Row(mainAxisAlignment:MainAxisAlignment.center,children:[
                const Icon(Icons.swipe_vertical,color:Color(0xffc49bed),size:23),
                const SizedBox(width:8),
                Flexible(child:Text(swipe,textAlign:TextAlign.center,style:const TextStyle(color:Color(0xffd9cfe9),fontSize:13))),
              ]),
              if(widget.error.isNotEmpty)Padding(padding:const EdgeInsets.only(top:8),
                child:Text(widget.error,style:const TextStyle(color:Color(0xffffb6c8)))),
            ]))),
            const SizedBox(height:12),
            PrismAction(label:widget.action,onTap:widget.onNext,icon:Icons.arrow_forward_rounded),
          ]));
        }),
      ))),
    ));
  }
}

/// A finite, snap-to-item wheel. Arrow controls provide a non-gesture alternative.
class PrismWheel extends StatefulWidget{
  const PrismWheel({super.key,required this.values,required this.labels,required this.value,required this.onChanged,this.language='ar'});
  final String language;
  final List<String> values,labels;
  final String value;
  final ValueChanged<String> onChanged;
  @override State<PrismWheel> createState()=>_PrismWheelState();
}
class _PrismWheelState extends State<PrismWheel>{
  late final controller=FixedExtentScrollController(initialItem:widget.values.indexOf(widget.value).clamp(0,widget.values.length-1).toInt());
  @override void dispose(){controller.dispose();super.dispose();}
  @override void didUpdateWidget(covariant PrismWheel old){
    super.didUpdateWidget(old);
    final target=widget.values.indexOf(widget.value);
    if(target>=0&&controller.hasClients&&controller.selectedItem!=target)controller.jumpToItem(target);
  }
  void move(int offset){
    if(!controller.hasClients)return;
    final next=(controller.selectedItem+offset).clamp(0,widget.values.length-1).toInt();
    controller.animateToItem(next,duration:const Duration(milliseconds:250),curve:Curves.easeOutCubic);
  }
  @override Widget build(BuildContext context){
    final at=widget.values.indexOf(widget.value);
    return Column(children:[
      IconButton(tooltip:prismSetupText(widget.language,'الخيار السابق'),onPressed:at>0?()=>move(-1):null,icon:const Icon(Icons.keyboard_arrow_up)),
      SizedBox(height:210,child:Stack(alignment:Alignment.center,children:[
        IgnorePointer(child:Container(height:70,decoration:BoxDecoration(borderRadius:BorderRadius.circular(22),
          color:auroraAccent(context).withValues(alpha:.12),border:Border.all(color:auroraAccent(context),width:1.5)))),
        ListWheelScrollView.useDelegate(controller:controller,itemExtent:70,diameterRatio:1.6,perspective:.003,
          physics:const FixedExtentScrollPhysics(),onSelectedItemChanged:(i){
            if(widget.value!=widget.values[i]){HapticFeedback.selectionClick();widget.onChanged(widget.values[i]);}
          },childDelegate:ListWheelChildBuilderDelegate(childCount:widget.values.length,builder:(context,i){
            final selected=widget.value==widget.values[i];
            return Semantics(selected:selected,child:Center(child:Text(widget.labels[i],textAlign:TextAlign.center,
              style:TextStyle(fontSize:selected?28:20,fontWeight:selected?FontWeight.w800:FontWeight.w500,
                color:selected?auroraInk(context):auroraMuted(context)))));
          })),
      ])),
      IconButton(tooltip:prismSetupText(widget.language,'الخيار التالي'),onPressed:at<widget.values.length-1?()=>move(1):null,icon:const Icon(Icons.keyboard_arrow_down)),
    ]);
  }
}

class PrismAction extends StatelessWidget{
  const PrismAction({super.key,required this.label,required this.onTap,required this.icon});
  final String label;
  final VoidCallback? onTap;
  final IconData icon;
  @override Widget build(BuildContext context)=>Container(
    decoration:BoxDecoration(borderRadius:BorderRadius.circular(26),
      gradient:LinearGradient(begin:Alignment.topRight,end:Alignment.bottomLeft,colors:onTap==null?const [Color(0xff777584),Color(0xff555362)]:const [Color(0xff7354ad),Color(0xff235b83),Color(0xff227b90)]),
      border:Border.all(color:const Color(0xffd4c6f6),width:1.4),
      boxShadow:const [BoxShadow(color:Color(0x446d65cc),blurRadius:16,offset:Offset(0,5))]),
    child:FilledButton.icon(
      onPressed:onTap,icon:Icon(icon,size:20),label:Text(label),
      style:FilledButton.styleFrom(backgroundColor:Colors.transparent,disabledBackgroundColor:Colors.transparent,
        foregroundColor:Colors.white,disabledForegroundColor:const Color(0xffe3dfee),
        minimumSize:const Size.fromHeight(52),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(25))),
    ),
  );
}

/// Extra practice respects the selected band and purpose; it never replaces
/// the next core lesson or the existing due-review queue.
class PrismFocusPlan {
  const PrismFocusPlan(this.skill,this.label,{this.scene,this.unit,this.refs=const []});
  final String skill,label;
  final Scenario? scene;
  final Unit? unit;
  final List<QuestionRef> refs;
}
List<PrismFocusPlan> prismFocusPlans(Learning l){
  final result=<PrismFocusPlan>[];
  final selected=l.focusSkills.isEmpty?prismSkills.keys.toSet():l.focusSkills;
  for(final skill in prismSkills.keys.where(selected.contains)){
    switch(skill){
      case 'talk':
        final pool=scenarios.where((s)=>s.level==l.level).toList();
        final preferred=const {
          'life':['intro','order','shop','doctor','housing'],
          'travel':['travel','order','appointment'],
          'work':['work','meeting_b2','appointment'],
          'study':['evidence_c1','meeting_b2'],
          'exam':<String>[],
        }[l.learningPurpose]??const <String>[];
        if(pool.isNotEmpty){
          final matches=pool.where((s)=>preferred.contains(s.id)).toList();
          final candidates=matches.isEmpty?pool:matches;
          final scene=candidates.firstWhere((s)=>!worldMastered(l,s),orElse:()=>candidates.first);
          result.add(PrismFocusPlan(skill,scene.title,scene:scene));
        }
        break;
      case 'listen':
        result.add(const PrismFocusPlan('listen','تسجيلات بشرية'));
        break;
      case 'pronounce':
        result.add(const PrismFocusPlan('pronounce','مختبر النطق'));
        break;
      case 'read':
        final pool=l.forLevel(l.level,reading:true);
        if(pool.isNotEmpty){
          final u=pool.firstWhere((u)=>!l.completed.containsKey(u.id),orElse:()=>pool.first);
          result.add(PrismFocusPlan(skill,u.title,unit:u));
        }
        break;
      case 'write':
        final refs=[for(final u in l.forLevel(l.level))for(int i=0;i<u.steps.length;i++)if(u.steps[i].kind=='write')QuestionRef(u,i)];
        if(refs.isNotEmpty)result.add(PrismFocusPlan(skill,'استرجاع وكتابة',refs:refs.take(5).toList()));
        break;
    }
  }
  return result;
}

class PrismPersonalPlan extends StatelessWidget{
  const PrismPersonalPlan({super.key,required this.l,required this.open,required this.edit});
  final Learning l;
  final ValueChanged<PrismFocusPlan> open;
  final VoidCallback edit;
  @override Widget build(BuildContext context){
    final plans=prismFocusPlans(l);
    return GlassPanel(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Row(children:[
        const LinaAvatar(size:44),const SizedBox(width:8),
        Expanded(child:heading('خطتي الشخصية')),
        IconButton(tooltip:'تعديل الخطة الشخصية',onPressed:edit,icon:const Icon(Icons.tune_rounded)),
      ]),
      caption('${prismPurposes[l.learningPurpose]} · ${l.dailyMinutes} دقيقة مستهدفة · ${l.level}'),
      const SizedBox(height:5),
      if(plans.isEmpty)caption('تابع الدرس التالي؛ لا توجد تدريبات إضافية مطابقة للاختيار حاليًا.'),
      for(final plan in plans)ListTile(contentPadding:EdgeInsets.zero,dense:true,
        title:Text(plan.label),subtitle:caption(prismSkills[plan.skill]??''),trailing:const Icon(Icons.chevron_left),onTap:()=>open(plan)),
      caption('تدريب اختياري بعد درسك؛ مراجعاتك المستحقة تبقى كما هي.'),
    ]));
  }
}
