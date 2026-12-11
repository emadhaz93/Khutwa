part of 'main.dart';

class Turn {
  const Turn(this.question,this.translation,this.options,this.correct,this.explanation);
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
    Turn('Guten Tag! Was möchten Sie?','نهارك سعيد! ماذا ترغب؟',['Einen Kaffee, bitte.','Ich heiße Omar.'],0,'Einen Kaffee, bitte تعني قهوة من فضلك.'),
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
  ...extraScenarios
];

Widget sceneArt(Scenario s,{double height=100})=>ClipRRect(
  borderRadius:BorderRadius.circular(18),child:Image.asset('assets/art/${s.image}',height:height,width:double.infinity,fit:BoxFit.cover,
  errorBuilder:(_,__,___)=>Container(height:height,color:mint,child:const Center(child:Icon(Icons.chat_bubble_outline,color:teal,size:40)))));

class DialoguePage extends StatefulWidget{
  const DialoguePage({super.key,required this.l,required this.scene});
  final Learning l;final Scenario scene;
  @override State<DialoguePage> createState()=>_DialoguePageState();
}
class _DialoguePageState extends State<DialoguePage>{
  int at=0,score=0;int? chosen;bool hint=true,finished=false,saving=false,recall=false,revealed=false;
  final typed=TextEditingController();
  @override void dispose(){typed.dispose();super.dispose();}
  final replies=<int>[];
  Scenario get scene=>widget.scene;
  Turn get turn=>scene.turns[at];
  void choose(int i){if(chosen!=null)return;setState((){chosen=i;replies.add(i);if(i==turn.correct)score++;});}
  Future<void> advance()async{
    if(chosen==null||saving)return;
    if(at+1==scene.turns.length){
      setState(()=>saving=true);widget.l.finishConversation(scene.id,score);
      try{await widget.l.save();}catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذر حفظ النتيجة.'))); }
      if(mounted)setState((){finished=true;saving=false;});return;
    }
    setState((){at++;chosen=null;revealed=false;typed.clear();});
  }
  Widget bubble(String name,String text,{bool user=false})=>Align(alignment:user?AlignmentDirectional.centerEnd:AlignmentDirectional.centerStart,child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:300),child:Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:user?mint:Colors.white,border:Border.all(color:line),borderRadius:BorderRadius.circular(16)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[caption(name),const SizedBox(height:4),german(text,size:17)]))));
  @override Widget build(BuildContext context){
    if(finished)return Scaffold(appBar:AppBar(title:const Text('نتيجة المحادثة')),body:ListView(padding:const EdgeInsets.all(20),children:[
      const SizedBox(height:24),const CircleAvatar(radius:49,backgroundColor:mint,child:Icon(Icons.forum_rounded,color:teal,size:45)),const SizedBox(height:15),Text('أكملت المحادثة!',textAlign:TextAlign.center,style:Theme.of(context).textTheme.headlineMedium),const SizedBox(height:14),
      panel(Column(children:[Text('$score / ${scene.turns.length}',textDirection:TextDirection.ltr,style:const TextStyle(color:teal,fontSize:38,fontWeight:FontWeight.w800)),caption('ردود صحيحة من المحاولة الأولى'),const SizedBox(height:10),progress(score/scene.turns.length)])),const SizedBox(height:15),
      for(int i=0;i<scene.turns.length;i++)...[
        bubble(scene.role,scene.turns[i].question),const SizedBox(height:6),bubble('أنت',scene.turns[i].options[replies[i]],user:true),const SizedBox(height:6),
        if(replies[i]!=scene.turns[i].correct)panel(Text('الرد المناسب: ${scene.turns[i].options[scene.turns[i].correct]}'),color:const Color(0xffffeee4)),const SizedBox(height:12)],
      fullButton('موقف آخر',()=>Navigator.pop(context,score==scene.turns.length))]));
    return Scaffold(appBar:AppBar(title:const Text('محادثة عملية')),body:ListView(padding:const EdgeInsets.all(18),children:[
      ClipRRect(borderRadius:BorderRadius.circular(20),child:Stack(children:[scene.id=='order'?Image.memory(cafeBytes,height:246,width:double.infinity,fit:BoxFit.cover):sceneArt(scene,height:246),Positioned(top:9,right:9,child:badge('${scene.level} · ${scene.role}',color:Colors.white)),Positioned(bottom:10,left:10,right:10,child:panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Expanded(child:german(turn.question,size:16)),IconButton(onPressed:()=>speak(context,turn.question),icon:const Icon(Icons.volume_up_outlined,color:teal),tooltip:'استمع')]),if(hint)Text(turn.translation)]),padding:const EdgeInsets.all(10))) ])),
      const SizedBox(height:12),Row(children:[Expanded(child:progress((at+(chosen!=null?1:0))/scene.turns.length)),const SizedBox(width:10),caption('${at+1} / ${scene.turns.length}')]),
      if(at>0)ExpansionTile(title:Text('المحادثة السابقة · $at'),children:[for(int i=0;i<at;i++)...[
        bubble(scene.role,scene.turns[i].question),const SizedBox(height:7),bubble('أنت',scene.turns[i].options[replies[i]],user:true),const SizedBox(height:7)]]),
      const SizedBox(height:6),
      Row(children:[TextButton.icon(onPressed:()=>speak(context,turn.question),icon:const Icon(Icons.volume_up_rounded),label:const Text('استمع')),const Spacer(),TextButton(onPressed:()=>setState(()=>hint=!hint),child:Text(hint?'أخفِ الترجمة':'أظهر المعنى'))]),
      
      const SizedBox(height:9),SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('تحدّي الرد من الذاكرة'),subtitle:const Text('اكتب أولًا، ثم قارن بالخيارات.'),value:recall,onChanged:chosen!=null?null:(v)=>setState((){recall=v;revealed=false;})),
      if(recall&&chosen==null)...[
        TextField(controller:typed,textDirection:TextDirection.ltr,decoration:const InputDecoration(labelText:'Deine Antwort',border:OutlineInputBorder()),minLines:2,maxLines:4,onChanged:(_)=>setState((){})),
        const SizedBox(height:8),if(!revealed)fullButton('قارن بالردود',typed.text.trim().isEmpty?null:()=>setState(()=>revealed=true))
        else panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[caption('ردك المكتوب للتدريب'),german(typed.text,size:15),caption('قد تكون هناك صياغات صحيحة أخرى. اختر الرد الأنسب من الخيارات أدناه؛ لا يُقيّم النص الحر آليًا.')]),color:mint),
        const SizedBox(height:10)
      ],
      if(!recall||revealed||chosen!=null)...[heading('اختر ردك:'),const SizedBox(height:10),
      for(int i=0;i<turn.options.length;i++)Padding(padding:const EdgeInsets.only(bottom:9),child:InkWell(onTap:chosen==null?()=>choose(i):null,borderRadius:BorderRadius.circular(18),child:panel(Row(children:[Icon(chosen==i?Icons.radio_button_checked:Icons.radio_button_unchecked,color:teal),const SizedBox(width:9),Expanded(child:german(turn.options[i],size:16))]),color:chosen!=null&&i==turn.correct?mint:chosen==i?const Color(0xffffeee4):Colors.white))),
      ],
      if(chosen!=null)...[
        bubble('أنت',turn.options[chosen!],user:true),const SizedBox(height:10),
        panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading(chosen==turn.correct?'رد مناسب!':'جرّب هذا الرد'),german(turn.options[turn.correct]),const SizedBox(height:5),Text(turn.explanation),TextButton.icon(onPressed:()=>speak(context,turn.options[turn.correct]),icon:const Icon(Icons.volume_up_rounded),label:const Text('استمع وكرّر بصوتك'))]),color:chosen==turn.correct?mint:const Color(0xffffeee4))],
      const SizedBox(height:14),Center(child:Column(children:[
        Container(padding:const EdgeInsets.all(8),decoration:BoxDecoration(shape:BoxShape.circle,color:const Color(0xffd7f1ec),border:Border.all(color:Colors.white,width:2)),child:IconButton.filled(style:IconButton.styleFrom(backgroundColor:deepTeal,foregroundColor:Colors.white,minimumSize:const Size(66,66)),onPressed:chosen==null?null:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>SpeakingPage(unit:widget.l.byId('cafe')??widget.l.next,phrases:[[turn.options[turn.correct],turn.explanation]]))),icon:const Icon(Icons.mic_rounded,size:32),tooltip:'تدرّب على نطق الرد')),
        const SizedBox(height:5),caption(chosen==null?'اختر الرد أولًا لتتدرّب على نطقه':'اضغط وتدرّب على الرد الصحيح')
      ])),const SizedBox(height:9),caption('محادثة موجّهة. التعرّف على النص المنطوق يعتمد على خدمة الكلام في جهازك.')]),bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(16),child:fullButton('متابعة',chosen==null||saving?null:advance))));
  }
}
class VocabularyPage extends StatefulWidget{
  const VocabularyPage({super.key,required this.l,required this.words});final Learning l;final List<WordCard> words;
  @override State<VocabularyPage> createState()=>_VocabularyPageState();
}
class _VocabularyPageState extends State<VocabularyPage>{
  int at=0,known=0;bool reveal=false,saving=false;
  Future<void> rate(bool yes)async{
    if(!reveal||saving||at>=widget.words.length)return;
    setState(()=>saving=true);widget.l.rate(widget.words[at],yes);
    try{await widget.l.save();}catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذر حفظ موعد المراجعة.')));}
    if(mounted)setState((){if(yes)known++;at++;reveal=false;saving=false;});
  }
  @override Widget build(BuildContext context){
    final total=widget.words.length;
    if(at==total)return Scaffold(appBar:AppBar(title:const Text('المفردات')),body:ListView(padding:const EdgeInsets.all(20),children:[
      const SizedBox(height:30),const CircleAvatar(radius:45,backgroundColor:mint,child:Icon(Icons.auto_awesome,color:teal,size:42)),const SizedBox(height:20),Text('أكملت مراجعة المفردات',textAlign:TextAlign.center,style:Theme.of(context).textTheme.headlineMedium),const SizedBox(height:15),panel(Column(children:[heading('$known / $total'),caption('بطاقات تذكرتها بحسب تقييمك الشخصي')])),const SizedBox(height:15),fullButton('العودة للمراجعة',()=>Navigator.pop(context))]));
    final w=widget.words[at];
    return Scaffold(appBar:AppBar(title:const Text('بطاقات المفردات')),body:ListView(padding:const EdgeInsets.all(20),children:[
      progress(at/total),const SizedBox(height:9),caption('${at+1} / $total'),const SizedBox(height:18),
      panel(Column(children:[const SizedBox(height:30),const Icon(Icons.style_outlined,color:teal,size:37),const SizedBox(height:16),german(w.german,size:30,weight:FontWeight.w800),const SizedBox(height:8),IconButton.filledTonal(onPressed:()=>speak(context,w.german),icon:const Icon(Icons.volume_up_rounded),tooltip:'استمع'),const SizedBox(height:18),if(reveal)Text(w.arabic,style:const TextStyle(fontSize:25,fontWeight:FontWeight.bold,color:teal))else caption('حاول تذكّر المعنى قبل الكشف'),const SizedBox(height:30)])),
      const SizedBox(height:20),if(!reveal)fullButton('اكشف المعنى',()=>setState(()=>reveal=true))else ...[fullButton('تذكرتها',saving?null:()=>rate(true)),const SizedBox(height:10),OutlinedButton(onPressed:saving?null:()=>rate(false),child:const Text('لم أتذكرها'))],const SizedBox(height:12),caption('المفردات التي تتذكرها تعود بعد 1، 3، 7 ثم 14 يومًا.')]));
  }
}
