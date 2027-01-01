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
    if(step<2){setState(()=>step++);return;}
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
  Widget pick(String title,bool selected,VoidCallback? tap,{IconData? icon}){
    final night=auroraNight(context);
    return Semantics(selected:selected,child:ChoiceChip(
      label:Text(title,style:TextStyle(fontWeight:FontWeight.w700,color:tap==null?auroraMuted(context):selected?Colors.white:auroraInk(context),fontSize:13)),
      avatar:icon==null?null:Icon(icon,size:17,color:selected?Colors.white:auroraAccent(context)),
      selected:selected,onSelected:tap==null||busy?null:(_)=>tap(),
      showCheckmark:icon==null,checkmarkColor:Colors.white,
      selectedColor:const Color(0xff7250b3),backgroundColor:night?const Color(0xff342b4e):const Color(0xffefedfa),
      disabledColor:night?const Color(0xff262235):const Color(0xffeeeef3),
      shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(15),side:BorderSide(color:selected?const Color(0xffac94ef):night?const Color(0xff5b4a7a):const Color(0xffd2cae9))),
      padding:const EdgeInsets.symmetric(horizontal:5,vertical:6),
    ));
  }
  Widget section(String title,IconData icon,List<Widget> children)=>GlassPanel(padding:const EdgeInsets.all(12),child:Column(
    crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Row(children:[Icon(icon,color:auroraAccent(context),size:21),const SizedBox(width:7),Expanded(child:heading(title))]),
      const SizedBox(height:8),...children,
    ]));
  Widget choices(List<Widget> items)=>Wrap(spacing:7,runSpacing:5,children:items);
  List<Widget> preferences()=>[
    section(tr('هدفك من الألمانية'),Icons.flag_outlined,[
      choices([for(final entry in prismPurposes.entries)pick(tr(entry.value),purpose==entry.key,()=>setState(()=>purpose=entry.key))]),
    ]),
    section(tr('وقت يومي مناسب لك'),Icons.schedule,[
      choices([for(final n in [5,10,15,20])pick('$n',minutes==n,()=>setState(()=>minutes=n))]),
      caption(tr('بالدقائق · يمكنك تغييره لاحقًا.')),
    ]),
    section(tr('مهارات إضافية'),Icons.track_changes,[
      choices([for(final entry in prismSkills.entries)pick(tr(entry.value),skills.contains(entry.key),()=>setState((){if(skills.contains(entry.key)){skills.remove(entry.key);}else{skills.add(entry.key);}}))]),
    ]),
    TextField(controller:name,maxLength:30,enabled:!busy,decoration:InputDecoration(labelText:tr('الاسم (اختياري)'),hintText:tr('كيف نناديك؟'),counterText:'',border:const OutlineInputBorder())),
  ];
  @override Widget build(BuildContext context)=>PopScope(canPop:false,onPopInvokedWithResult:(popped,_) {if(!popped)back();},child:Directionality(textDirection:native=='ar'?TextDirection.rtl:TextDirection.ltr,child:Scaffold(
    appBar:AppBar(leading:IconButton(tooltip:tr('رجوع'),onPressed:busy?null:back,icon:const Icon(Icons.arrow_back)),title:Text(tr(widget.l.started?'تعديل خطتي':'خطوتك الأولى'))),
    body:GlassBackdrop(child:SafeArea(bottom:false,child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:550),child:ListView(
      key:ValueKey(step),padding:const EdgeInsets.fromLTRB(16,10,16,20),keyboardDismissBehavior:ScrollViewKeyboardDismissBehavior.onDrag,children:[
        Row(children:[Expanded(child:progress((step+1)/3)),const SizedBox(width:12),caption('${step+1} / 3')]),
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
        ]else if(step==1)...[
          Icon(Icons.school_outlined,size:58,color:auroraAccent(context)),
          const SizedBox(height:12),
          Text(tr('من أين نبدأ؟'),style:TextStyle(fontSize:28,fontWeight:FontWeight.w800,color:auroraInk(context))),
          caption(tr('اسحب لاختيار المستوى · Scroll to choose')),
          const SizedBox(height:12),
          PrismWheel(key:const ValueKey('level-wheel'),values:Learning.levels,labels:Learning.levels,language:native,value:level,onChanged:(v)=>setState(()=>level=v)),
          const SizedBox(height:10),
          GlassPanel(child:Column(children:[heading(native=='ar'?bandNames[Learning.levels.indexOf(level)]:level),Text(prismSetupBand(native,Learning.levels.indexOf(level)),textAlign:TextAlign.center)])),
          TextButton.icon(onPressed:busy?null:placement,icon:const Icon(Icons.quiz_outlined),label:Text(tr('لا أعرف مستواي · اختبار اختياري'))),
        ]else...[
          heading(tr('خطتك الشخصية')),
          caption(tr('الاختيارات اختيارية، ويمكن تعديلها لاحقًا.')),
          const SizedBox(height:12),
          for(final child in preferences())Padding(padding:const EdgeInsets.only(bottom:10),child:child),
          caption('$level · $minutes · ${tr(prismPurposes[purpose]??'')}'),
        ],
        if(error.isNotEmpty)Text(error),
      ],
    ))))),
    bottomNavigationBar:SafeArea(top:false,child:Padding(padding:const EdgeInsets.fromLTRB(16,7,16,12),child:PrismAction(label:tr(step<2?'التالي':widget.l.started?'حفظ الخطة':'ابدأ رحلتي'),onTap:busy?null:next,icon:Icons.arrow_forward_rounded))),
  )));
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
