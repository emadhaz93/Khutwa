part of 'main.dart';

class PhraseGroup {
  const PhraseGroup(this.id,this.name,this.phrases);
  final String id,name;final List<List<String>> phrases;
}
const phraseGroups=<PhraseGroup>[
  PhraseGroup('first','التعارف',[['Guten Tag, ich heiße …','مرحبًا، اسمي …'],['Ich komme aus Jordanien.','أنا من الأردن.'],['Ich lerne Deutsch.','أنا أتعلم الألمانية.'],['Können Sie bitte langsamer sprechen?','هل يمكنك التحدث ببطء أكثر؟'],['Ich habe das nicht verstanden.','لم أفهم ذلك.'],['Können Sie das bitte wiederholen?','هل يمكنك تكرار ذلك من فضلك؟']]),
  PhraseGroup('travel','المواصلات',[['Wo ist der nächste Bahnhof?','أين أقرب محطة قطار؟'],['Eine Fahrkarte nach Berlin, bitte.','تذكرة إلى برلين من فضلك.'],['Von welchem Gleis fährt der Zug ab?','من أي رصيف يغادر القطار؟'],['Muss ich umsteigen?','هل يجب أن أبدّل القطار؟'],['Wann kommt der nächste Bus?','متى تصل الحافلة التالية؟'],['Ist dieser Platz frei?','هل هذا المقعد شاغر؟']]),
  PhraseGroup('shop','التسوق',[['Wie viel kostet das?','كم سعر هذا؟'],['Kann ich mit Karte bezahlen?','هل يمكنني الدفع بالبطاقة؟'],['Haben Sie das in einer anderen Größe?','هل لديكم هذا بمقاس آخر؟'],['Kann ich das anprobieren?','هل يمكنني تجربته؟'],['Ich suche Brot und Milch.','أبحث عن الخبز والحليب.'],['Kann ich bitte den Kassenbon haben?','هل يمكنني الحصول على الإيصال؟']]),
  PhraseGroup('housing','السكن',[['Ich suche eine Wohnung.','أبحث عن شقة.'],['Wie hoch ist die Warmmiete?','كم الإيجار شامل التكاليف الإضافية؟'],['Sind Strom und Internet inbegriffen?','هل الكهرباء والإنترنت مشمولان؟'],['Wie hoch ist die Kaution?','كم مبلغ التأمين؟'],['Wann kann ich die Wohnung besichtigen?','متى يمكنني معاينة الشقة؟'],['Ab wann ist die Wohnung frei?','من أي تاريخ تتوفر الشقة؟']]),
  PhraseGroup('work','العمل والدراسة',[['Ich möchte mich bewerben.','أرغب في التقدم بطلب.'],['Ich habe Erfahrung in diesem Bereich.','لدي خبرة في هذا المجال.'],['Welche Unterlagen brauchen Sie?','ما الوثائق التي تحتاجونها؟'],['Wann beginnt der Kurs?','متى تبدأ الدورة؟'],['Ich möchte einen Termin vereinbaren.','أرغب في حجز موعد.'],['Können Sie mir das schriftlich geben?','هل يمكنك إعطائي ذلك كتابيًا؟']]),
  PhraseGroup('doctor','الصحة',[['Ich brauche einen Arzt.','أحتاج إلى طبيب.'],['Ich habe seit gestern Fieber.','لدي حمى منذ الأمس.'],['Ich habe hier Schmerzen.','لدي ألم هنا.'],['Ich bin gegen Penicillin allergisch.','لدي حساسية من البنسلين.'],['Ich nehme diese Medikamente.','أتناول هذه الأدوية.'],['Bitte rufen Sie einen Krankenwagen.','اتصلوا بالإسعاف من فضلكم.']]),
  PhraseGroup('office','المواعيد والدوائر',[['Ich habe einen Termin um zehn Uhr.','لدي موعد الساعة العاشرة.'],['Wo muss ich dieses Formular abgeben?','أين يجب أن أسلّم هذا النموذج؟'],['Ich brauche Hilfe beim Ausfüllen.','أحتاج مساعدة في تعبئة النموذج.'],['Welche Dokumente fehlen noch?','ما الوثائق التي لا تزال ناقصة؟'],['Kann ich einen neuen Termin bekommen?','هل يمكنني الحصول على موعد جديد؟'],['Vielen Dank für Ihre Hilfe.','شكرًا جزيلًا على مساعدتك.']]),
  PhraseGroup('food','المطعم',[['Ich hätte gern die Speisekarte.','أود قائمة الطعام.'],['Ich esse kein Schweinefleisch.','لا آكل لحم الخنزير.'],['Ist das vegetarisch?','هل هذا نباتي؟'],['Ein Glas Wasser, bitte.','كأس ماء من فضلك.'],['Die Rechnung, bitte.','الحساب من فضلك.'],['Kann ich das zum Mitnehmen haben?','هل يمكنني أخذه معي؟']])
];

class LifeGuide extends StatefulWidget{
  const LifeGuide({super.key,required this.l});final Learning l;
  @override State<LifeGuide> createState()=>_LifeGuideState();
}
class _LifeGuideState extends State<LifeGuide>{
  String group='all',query='';bool saving=false;
  Future<void> toggle(String id)async{
    if(saving)return;
    setState((){saving=true;if(!widget.l.favorites.add(id))widget.l.favorites.remove(id);});
    try{await widget.l.save();}catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذر حفظ المفضلة.')));}
    if(mounted)setState(()=>saving=false);
  }
  @override Widget build(BuildContext context){
    final q=query.toLowerCase().trim();
    final groups=phraseGroups.where((g)=>group=='all'||group=='saved'||group==g.id);
    final visible=groups.expand((g)=>g.phrases.asMap().entries.map((p)=>(group:g,id:'${g.id}:${p.key}',de:p.value[0],ar:p.value[1]))).where((p)=>(group!='saved'||widget.l.favorites.contains(p.id))&&('${p.de} ${p.ar} ${p.group.name}').toLowerCase().contains(q)).toList();
    return Scaffold(appBar:AppBar(title:const Text('دليل الحياة في ألمانيا')),body:SafeArea(child:ListView(padding:const EdgeInsets.all(18),children:[
      Container(clipBehavior:Clip.antiAlias,decoration:BoxDecoration(borderRadius:BorderRadius.circular(24),color:navy),child:Stack(children:[
        Positioned.fill(child:berlinPicture(height:150)),
        Positioned.fill(child:DecoratedBox(decoration:BoxDecoration(gradient:LinearGradient(colors:[navy.withValues(alpha:.65),navy.withValues(alpha:.95)])))),
        const Padding(padding:EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('الألمانية في جيبك',style:TextStyle(fontSize:24,fontWeight:FontWeight.w800,color:Colors.white)),SizedBox(height:5),Text('48 عبارة عملية · استمع واحفظ المفضلة',style:TextStyle(color:Colors.white70,fontSize:13))]))
      ])),const SizedBox(height:14),
      TextField(onChanged:(v)=>setState(()=>query=v),decoration:InputDecoration(prefixIcon:const Icon(Icons.search),hintText:'ابحث بالعربية أو الألمانية',filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(16)))),
      const SizedBox(height:10),
      Wrap(spacing:6,runSpacing:4,children:[for(final entry in [('all','الكل'),('saved','المفضلة'),...phraseGroups.map((g)=>(g.id,g.name))])ChoiceChip(label:Text(entry.$2),selected:group==entry.$1,onSelected:(_)=>setState(()=>group=entry.$1))]),
      const SizedBox(height:12),caption('${visible.length} عبارة'),
      if(visible.isEmpty)const Padding(padding:EdgeInsets.all(20),child:Text('لا توجد عبارات مطابقة.')),
      for(final p in visible)Padding(padding:const EdgeInsets.only(bottom:9),child:panel(Row(children:[IconButton.filledTonal(onPressed:()=>speak(context,p.de),icon:const Icon(Icons.volume_up_rounded),tooltip:'استمع'),const SizedBox(width:8),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[caption(p.group.name),german(p.de,size:16),const SizedBox(height:5),Text(p.ar)])),IconButton(onPressed:saving?null:()=>toggle(p.id),icon:Icon(widget.l.favorites.contains(p.id)?Icons.bookmark_rounded:Icons.bookmark_border_rounded,color:teal),tooltip:'حفظ العبارة')]),padding:const EdgeInsets.all(10))),
    ])));
  }
}
class DailyHub extends StatelessWidget{
  const DailyHub({super.key,required this.l});final Learning l;
  @override Widget build(BuildContext context){
    final key=l.challengeKey(),score=l.challenges[key],items=l.dailyChallenge();
    return Scaffold(appBar:AppBar(title:const Text('تحدي اليوم')),body:ListView(padding:const EdgeInsets.all(20),children:[
      Container(padding:const EdgeInsets.all(24),decoration:BoxDecoration(borderRadius:BorderRadius.circular(26),gradient:const LinearGradient(begin:Alignment.topRight,end:Alignment.bottomLeft,colors:[navy,teal])),child:Column(children:[
        const CircleAvatar(radius:42,backgroundColor:gold,child:Icon(Icons.bolt_rounded,size:50,color:navy)),const SizedBox(height:15),
        Text(score==null?'خمس خطوات نحو هدفك':'أكملت تحدي اليوم!',textAlign:TextAlign.center,style:const TextStyle(color:Colors.white,fontSize:25,fontWeight:FontWeight.w800)),const SizedBox(height:8),
        Text(score==null?'أسئلة من مستواك مع أولوية للأخطاء السابقة.':'نتيجتك: $score / 5',textAlign:TextAlign.center,style:const TextStyle(color:Colors.white70,fontSize:15)),const SizedBox(height:16),badge(l.level,color:Colors.white)
      ])),const SizedBox(height:18),
      fullButton(score!=null?'العودة للرئيسية':'ابدأ التحدي',score!=null?()=>Navigator.pop(context):items.length!=5?null:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>ExercisePage(l:l,items:items.map((r)=>QuestionRef(l.byId(r.unit)!,r.index)).toList(),challengeKey:key)));if(context.mounted)Navigator.pop(context);},icon:Icons.bolt_rounded),
      const SizedBox(height:12),caption('تُحفظ أول نتيجة لكل يوم ومستوى. لا تُحتسب هذه الأسئلة كدرس مكتمل.'),const SizedBox(height:20),heading('نتائجك السابقة'),const SizedBox(height:8),
      for(final entry in (l.challenges.entries.toList()..sort((a,b)=>b.key.compareTo(a.key))).take(7))Padding(padding:const EdgeInsets.only(bottom:8),child:panel(Row(children:[Expanded(child:Text(entry.key,textDirection:TextDirection.ltr)),badge('${entry.value} / 5')]))),
    ]));
  }
}
