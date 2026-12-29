part of 'main.dart';

/// Authored written roleplay with constrained communicative tasks. Matching
/// example replies and alternatives is not evaluation of unrestricted speech.
class AcademyReply{
  const AcademyReply(this.question,this.translation,this.goal,this.model,this.meaning,this.note,{this.aliases=const []});
  final String question,translation,goal,model,meaning,note;
  final List<String> aliases;
  bool accepts(String text)=>Exercise({'kind':'write','q':goal,'answer':model,'why':note,'aliases':aliases}).accepts(text);
}
class AcademyWrittenScene{
  const AcademyWrittenScene(this.id,this.title,this.role,this.replies);
  final String id,title,role;
  final List<AcademyReply> replies;
}
const academyWrittenScenes=[
  AcademyWrittenScene('classroom','التعارف في دورة اللغة','زميلة الدورة',[
    AcademyReply('Hallo! Wie heißt du?','مرحبًا! ما اسمك؟','في هذا الدور اسمك سامي. عرّف بنفسك.','Ich heiße Sami.','اسمي سامي.','ich heiße للتعريف بالاسم.',aliases:['Mein Name ist Sami.','Ich bin Sami.']),
    AcademyReply('Woher kommst du?','من أين أنت؟','قل إنك من الأردن.','Ich komme aus Jordanien.','أنا من الأردن.','aus قبل بلد المنشأ.',aliases:['Aus Jordanien.']),
    AcademyReply('Wo wohnst du jetzt?','أين تسكن الآن؟','قل إنك تسكن في برلين.','Ich wohne in Berlin.','أسكن في برلين.','in قبل مدينة السكن.',aliases:['In Berlin.','Ich wohne jetzt in Berlin.']),
  ]),
  AcademyWrittenScene('cafe','طلب وجبة','النادل',[
    AcademyReply('Was möchten Sie trinken?','ماذا تريد أن تشرب؟','اطلب شايًا من فضلك.','Einen Tee, bitte.','شايًا من فضلك.','Tee مذكر في النصب، لذلك einen.',aliases:['Ich möchte einen Tee.','Ich möchte einen Tee, bitte.','Ich hätte gern einen Tee.','Ich nehme einen Tee.']),
    AcademyReply('Mit Milch oder ohne Milch?','مع حليب أم دونه؟','اطلبه دون حليب.','Ohne Milch, bitte.','دون حليب، من فضلك.','ohne تعني دون.',aliases:['Ohne Milch.','Bitte ohne Milch.']),
    AcademyReply('Möchten Sie noch etwas?','هل تريد شيئًا آخر؟','قل لا، شكرًا.','Nein, danke.','لا، شكرًا.','Nein للنفي في الرد القصير.',aliases:['Nein, vielen Dank.','Nein, danke schön.']),
  ]),
  AcademyWrittenScene('station','شراء تذكرة سفر','موظف المحطة',[
    AcademyReply('Wohin möchten Sie fahren?','إلى أين تريد السفر؟','اطلب تذكرة إلى هامبورغ.','Eine Fahrkarte nach Hamburg, bitte.','تذكرة إلى هامبورغ، من فضلك.','nach قبل اسم المدينة الوجهة.',aliases:['Ich möchte eine Fahrkarte nach Hamburg.','Ich hätte gern eine Fahrkarte nach Hamburg.']),
    AcademyReply('Hin und zurück?','ذهاب وإياب؟','أجب بأنك تريد الذهاب فقط.','Nur hin, bitte.','ذهاب فقط، من فضلك.','nur تعني فقط.',aliases:['Nur hin.','Ich möchte nur hin.']),
    AcademyReply('Der Zug fährt von Gleis drei.','ينطلق القطار من المسار الثالث.','اشكر الموظف.','Vielen Dank!','شكرًا جزيلًا!','يمكن الرد بشكر قصير.',aliases:['Danke!','Danke schön!','Danke sehr!']),
  ]),
  AcademyWrittenScene('shopping','في متجر الملابس','موظفة المتجر',[
    AcademyReply('Kann ich Ihnen helfen?','هل أستطيع مساعدتك؟','قل إنك تبحث عن سترة.','Ich suche eine Jacke.','أبحث عن سترة.','eine مع Jacke المؤنثة.',aliases:['Ja, ich suche eine Jacke.']),
    AcademyReply('Welche Größe brauchen Sie?','أي مقاس تحتاج؟','اطلب مقاس M.','Größe M, bitte.','مقاس M، من فضلك.','Größe تعني المقاس.',aliases:['Ich brauche Größe M.','M, bitte.']),
    AcademyReply('Hier ist die Jacke.','هذه السترة.','اسأل إن كنت تستطيع تجربتها.','Kann ich die Jacke anprobieren?','هل أستطيع تجربة السترة؟','بعد kann يأتي المصدر anprobieren في النهاية.',aliases:['Kann ich sie anprobieren?','Darf ich die Jacke anprobieren?','Darf ich sie anprobieren?']),
  ]),
  AcademyWrittenScene('health','في العيادة','الطبيبة',[
    AcademyReply('Was fehlt Ihnen?','ممّ تعاني؟','قل إن لديك صداعًا.','Ich habe Kopfschmerzen.','لدي صداع.','Ich habe مع اسم العرض.',aliases:['Ich habe Kopfweh.']),
    AcademyReply('Seit wann haben Sie Kopfschmerzen?','منذ متى لديك صداع؟','قل منذ أمس.','Seit gestern.','منذ أمس.','seit تعني منذ.',aliases:['Seit gestern habe ich Kopfschmerzen.','Ich habe seit gestern Kopfschmerzen.']),
    AcademyReply('Haben Sie auch Fieber?','هل لديك حمى أيضًا؟','قل إنك لا تعاني من الحمى.','Ich habe kein Fieber.','ليست لدي حمى.','Fieber محايد، لذلك kein.',aliases:['Nein, ich habe kein Fieber.','Nein, kein Fieber.']),
  ]),
];
String academyWrittenKey(AcademyWrittenScene scene)=>'studio.academy.written.v1.'+scene.id;
int? academyWrittenBest(Learning l,AcademyWrittenScene scene){
  final v=l.prefs.getInt(academyWrittenKey(scene));
  return v!=null&&v>=0&&v<=scene.replies.length?v:null;
}
Future<void> saveAcademyWrittenBest(Learning l,AcademyWrittenScene scene,int score)async{
  if(score<0||score>scene.replies.length)throw ArgumentError.value(score);
  final best=academyWrittenBest(l,scene);
  if(best!=null&&best>=score)return;
  if(!await l.prefs.setInt(academyWrittenKey(scene),score))throw StateError('save failed');
}
class AcademyWrittenHub extends StatefulWidget{
  const AcademyWrittenHub({super.key,required this.l});
  final Learning l;
  @override State<AcademyWrittenHub> createState()=>_AcademyWrittenHubState();
}
class _AcademyWrittenHubState extends State<AcademyWrittenHub>{
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),child:Builder(builder:(context)=>Scaffold(
    appBar:AppBar(title:const Text('محادثات بالكتابة')),
    body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
      LinaCoach(title:'ردّ بنفسك دون خيارات',message:'اقرأ كلام الطرف الآخر واكتب ردًا يناسب المهمة. نقارن ردك بنماذج وبدائل محددة.',mood:'welcome'),
      const SizedBox(height:12),
      for(final scene in academyWrittenScenes)Padding(padding:const EdgeInsets.only(bottom:8),child:GlassPanel(child:ListTile(
        contentPadding:EdgeInsets.zero,leading:const Icon(Icons.forum_outlined),
        title:Text(scene.title),subtitle:caption(academyWrittenBest(widget.l,scene)==null?'3 ردود مكتوبة':'أفضل تطابق: ${academyWrittenBest(widget.l,scene)} / 3'),
        trailing:const Icon(Icons.chevron_left),
        onTap:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyWrittenPage(l:widget.l,scene:scene)));if(mounted)setState((){});},
      ))),
    ])))));
}
class AcademyWrittenPage extends StatefulWidget{
  const AcademyWrittenPage({super.key,required this.l,required this.scene});
  final Learning l;
  final AcademyWrittenScene scene;
  @override State<AcademyWrittenPage> createState()=>_AcademyWrittenPageState();
}
class _AcademyWrittenPageState extends State<AcademyWrittenPage>{
  final input=TextEditingController();
  final answers=<String>[];
  final marks=<bool>[];
  int at=0;
  bool translation=false,checked=false,finished=false,saving=false;
  String error='';
  AcademyReply get reply=>widget.scene.replies[at];
  int get score=>marks.where((m)=>m).length;
  @override void dispose(){input.dispose();super.dispose();}
  Future<void> next()async{
    if(saving)return;
    if(!checked){
      if(input.text.trim().isEmpty)return;
      FocusScope.of(context).unfocus();
      setState((){answers.add(input.text.trim());marks.add(reply.accepts(input.text));checked=true;});
      return;
    }
    if(at+1<widget.scene.replies.length){
      setState((){at++;input.clear();translation=false;checked=false;});return;
    }
    setState((){saving=true;error='';});
    try{
      await saveAcademyWrittenBest(widget.l,widget.scene,score);
      if(mounted)setState(()=>finished=true);
    }catch(_){if(mounted)setState(()=>error='تعذّر حفظ النتيجة. حاول مرة أخرى.');}
    finally{if(mounted)setState(()=>saving=false);}
  }
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),child:Builder(builder:(context)=>Scaffold(
    appBar:AppBar(title:Text(widget.scene.title)),
    body:GlassBackdrop(child:ListView(key:ValueKey('$at-$finished'),padding:const EdgeInsets.all(16),children:[
      if(finished)...[
        LinaCoach(title:'أكملت المحادثة الكتابية',message:'طابق $score من ${widget.scene.replies.length} ردود أحد النماذج المحددة. راجع ردودك أدناه.',mood:'cheer'),
        const SizedBox(height:12),
        for(int i=0;i<answers.length;i++)Padding(padding:const EdgeInsets.only(bottom:8),child:GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          german(widget.scene.replies[i].question),
          caption(marks[i]?'ردك مطابق لأحد النماذج':'ردك يحتاج مقارنة بالنموذج'),
          german(answers[i]),caption('النموذج'),german(widget.scene.replies[i].model),
          Text(widget.scene.replies[i].meaning),Text(widget.scene.replies[i].note),
        ]))),
        PrismAction(label:'إنهاء التدريب الكتابي',onTap:()=>Navigator.pop(context),icon:Icons.arrow_back_rounded),
      ]else...[
        Row(children:[Expanded(child:progress(at/widget.scene.replies.length)),const SizedBox(width:10),PrismRatio(done:at+1,total:widget.scene.replies.length)]),
        const SizedBox(height:12),
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          caption(widget.scene.role),german(reply.question,size:21),
          if(translation)Text(reply.translation),
          TextButton.icon(onPressed:()=>speak(context,reply.question),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع بصوت الجهاز')),
          TextButton(onPressed:()=>setState(()=>translation=!translation),child:Text(translation?'أخفِ المعنى':'أظهر المعنى')),
          const Divider(),heading(reply.goal),
          const SizedBox(height:8),
          TextField(controller:input,enabled:!checked,autocorrect:false,enableSuggestions:false,textDirection:TextDirection.ltr,
            onChanged:(_)=>setState((){}),decoration:const InputDecoration(hintText:'Deutsch …',border:OutlineInputBorder())),
          if(checked)...[
            const SizedBox(height:12),
            heading(marks.last?'أحسنت! رد مطابق':'قارن ردك بالنموذج'),
            german(reply.model),Text(reply.meaning),Text(reply.note),
            if(!marks.last)caption('قد توجد إجابات صحيحة أخرى غير موجودة في نماذج هذا التدريب.'),
          ],
        ])),
        if(error.isNotEmpty)Text(error),
      ],
      const SizedBox(height:8),caption('تدريب كتابي موجّه، لا يقيم المحادثة الحرة أو النطق ولا يغيّر درجات المسار.'),
    ])),
    bottomNavigationBar:finished?null:SafeArea(child:Padding(padding:const EdgeInsets.all(16),child:PrismAction(
      label:!checked?'تحقق من الرد':at+1==widget.scene.replies.length?'عرض النتيجة':'الرد التالي',
      onTap:saving||!checked&&input.text.trim().isEmpty?null:next,icon:Icons.arrow_forward_rounded))),
  )));
}
