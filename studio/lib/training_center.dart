part of 'main.dart';

class TrainingQuestion {
  const TrainingQuestion(this.prompt,this.options,this.correct);
  final String prompt;final List<String> options;final int correct;
}
class TrainingPack {
  const TrainingPack(this.level,this.id,this.title,this.text,this.translation,this.questions,this.prompt,this.model,this.checks);
  final String level,id,title,text,translation,prompt,model;
  final List<TrainingQuestion> questions;final List<String> checks;
  String get readKey=>'studio.training.read.$id';
  String get draftKey=>'studio.training.write.$id';
}
class TrainingCenter extends StatefulWidget{
  const TrainingCenter({super.key,required this.l});final Learning l;
  @override State<TrainingCenter> createState()=>_TrainingCenterState();
}
class _TrainingCenterState extends State<TrainingCenter>{
  late String level=widget.l.level;
  Future<void> open(TrainingPack p,bool writing)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>writing?WritingLab(l:widget.l,pack:p):ReadingLab(l:widget.l,pack:p)));
    if(mounted)setState((){});
  }
  @override Widget build(BuildContext context){
    final packs=trainingPacks.where((p)=>p.level==level).toList();
    final completed=trainingPacks.where((p)=>widget.l.prefs.containsKey(p.readKey)).length;
    return Scaffold(appBar:AppBar(title:const Text('مركز المهارات')),body:ListView(padding:const EdgeInsets.all(16),children:[
      Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(borderRadius:BorderRadius.circular(24),gradient:const LinearGradient(colors:[navy,deepTeal])),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Icon(Icons.workspace_premium_rounded,color:gold,size:38),const SizedBox(height:9),const Text('الألمانية خارج الدرس',style:TextStyle(fontSize:24,fontWeight:FontWeight.w800,color:Colors.white)),
        const SizedBox(height:6),const Text('اقرأ نصوصًا واقعية، واكتب بنفسك، وقارن إجابتك بنموذج مشروح.',style:TextStyle(color:Colors.white70)),
        const SizedBox(height:12),progress(completed/trainingPacks.length),const SizedBox(height:5),Text('$completed / ${trainingPacks.length} تدريبات قراءة منجزة',style:const TextStyle(color:Colors.white))
      ])),const SizedBox(height:14),heading('مستوى التدريب'),Wrap(spacing:5,children:Learning.levels.map((v)=>ChoiceChip(label:Text(v),selected:v==level,onSelected:(_)=>setState(()=>level=v))).toList()),const SizedBox(height:12),
      for(final p in packs)Padding(padding:const EdgeInsets.only(bottom:12),child:glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        heading(p.title),const SizedBox(height:5),caption('نص مترجم · ${p.questions.length} أسئلة فهم · مهمة كتابة'),
        const SizedBox(height:10),if(widget.l.prefs.containsKey(p.readKey))caption('أفضل قراءة: ${widget.l.prefs.getInt(p.readKey)} / ${p.questions.length}'),
        const SizedBox(height:7),fullButton('تدريب القراءة',()=>open(p,false),icon:Icons.menu_book_rounded),
        const SizedBox(height:6),SizedBox(width:double.infinity,child:OutlinedButton.icon(onPressed:()=>open(p,true),icon:const Icon(Icons.edit_note_rounded),label:Text(widget.l.prefs.containsKey(p.draftKey)?'استكمل الكتابة':'تدريب الكتابة')))
      ]))),
      caption('تدريبات أصلية لتنمية المهارات، وليست نماذج امتحانات Goethe أو telc الرسمية أو تقييمًا معتمدًا للمستوى.')
    ]));
  }
}
class ReadingLab extends StatefulWidget{
  const ReadingLab({super.key,required this.l,required this.pack});final Learning l;final TrainingPack pack;
  @override State<ReadingLab> createState()=>_ReadingLabState();
}
class _ReadingLabState extends State<ReadingLab>{
  final answers=<int,int>{};bool finished=false,busy=false,translation=false;
  int get score=>widget.pack.questions.asMap().entries.where((q)=>answers[q.key]==q.value.correct).length;
  Future<void> finish()async{
    if(busy||finished||answers.length!=widget.pack.questions.length)return;
    setState(()=>busy=true);
    try{
      final old=widget.l.prefs.getInt(widget.pack.readKey)??0;
      if(!await widget.l.prefs.setInt(widget.pack.readKey,score>old?score:old))throw StateError('save');
      if(mounted)setState(()=>finished=true);
    }catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذر حفظ النتيجة. حاول مجددًا.')));}
    if(mounted)setState(()=>busy=false);
  }
  @override Widget build(BuildContext context){
    final p=widget.pack;
    return Scaffold(appBar:AppBar(title:Text(p.title)),body:ListView(padding:const EdgeInsets.all(16),children:[
      badge(p.level),const SizedBox(height:10),heading('اقرأ النص ثم أجب'),const SizedBox(height:8),
      glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(p.text,textDirection:TextDirection.ltr,textAlign:TextAlign.left,style:const TextStyle(fontFamily:'NotoSans',fontSize:17,height:1.65,color:ink)),const SizedBox(height:8),Wrap(spacing:6,children:[OutlinedButton.icon(onPressed:()=>speak(context,p.text),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع للنص')),TextButton(onPressed:()=>setState(()=>translation=!translation),child:Text(translation?'أخفِ الترجمة':'أظهر الترجمة'))]),if(translation)Text(p.translation,style:const TextStyle(height:1.7))])),
      const SizedBox(height:14),progress(answers.length/p.questions.length),const SizedBox(height:10),
      for(int i=0;i<p.questions.length;i++)Padding(padding:const EdgeInsets.only(bottom:12),child:glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        heading('${i+1}. ${p.questions[i].prompt}'),const SizedBox(height:8),
        for(int j=0;j<p.questions[i].options.length;j++)Padding(padding:const EdgeInsets.only(bottom:6),child:InkWell(onTap:finished||busy?null:()=>setState(()=>answers[i]=j),borderRadius:BorderRadius.circular(12),child:Container(padding:const EdgeInsets.all(10),decoration:BoxDecoration(borderRadius:BorderRadius.circular(12),color:finished&&j==p.questions[i].correct?mint:finished&&answers[i]==j?const Color(0xffffe8df):answers[i]==j?const Color(0xffdcefe8):Colors.white,border:Border.all(color:answers[i]==j?teal:line)),child:Row(children:[Icon(finished&&j==p.questions[i].correct?Icons.check_circle:finished&&answers[i]==j?Icons.cancel:answers[i]==j?Icons.radio_button_checked:Icons.radio_button_unchecked,color:teal,size:20),const SizedBox(width:8),Expanded(child:german(p.questions[i].options[j],size:14))])))),
        if(finished)caption('الإجابة الصحيحة: ${p.questions[i].options[p.questions[i].correct]}')
      ]))),
      if(finished)...[glass(Column(children:[const Icon(Icons.emoji_events_rounded,color:teal,size:43),heading('نتيجة الفهم: $score / ${p.questions.length}'),caption('تم حفظ أفضل نتيجة محليًا.')])) ,const SizedBox(height:10),fullButton('العودة للمركز',()=>Navigator.pop(context))]
      else fullButton('اعرض نتيجتي',answers.length==p.questions.length&&!busy?finish:null)
    ]));
  }
}
class WritingLab extends StatefulWidget{
  const WritingLab({super.key,required this.l,required this.pack});final Learning l;final TrainingPack pack;
  @override State<WritingLab> createState()=>_WritingLabState();
}
class _WritingLabState extends State<WritingLab>{
  late final controller=TextEditingController(text:widget.l.prefs.getString(widget.pack.draftKey)??'');
  final checked=<int>{};bool revealed=false,busy=false;
  @override void dispose(){controller.dispose();super.dispose();}
  Future<void> save()async{
    setState(()=>busy=true);
    try{if(!await widget.l.prefs.setString(widget.pack.draftKey,controller.text))throw StateError('save');if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تم حفظ مسودتك على الجهاز.')));}
    catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذر حفظ المسودة.')));}
    if(mounted)setState(()=>busy=false);
  }
  @override Widget build(BuildContext context){
    final p=widget.pack;
    return Scaffold(appBar:AppBar(title:const Text('مختبر الكتابة')),body:ListView(padding:const EdgeInsets.all(16),children:[
      badge(p.level),const SizedBox(height:10),heading(p.title),const SizedBox(height:8),glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('مهمتك'),const SizedBox(height:6),Text(p.prompt,style:const TextStyle(height:1.7))]),color:mint),
      const SizedBox(height:12),TextField(controller:controller,textDirection:TextDirection.ltr,minLines:5,maxLines:12,maxLength:3000,onChanged:(_)=>setState((){}),decoration:InputDecoration(hintText:'Schreiben Sie hier …',filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(16)))),
      fullButton('احفظ مسودتي',busy?null:save,icon:Icons.save_outlined),const SizedBox(height:8),
      OutlinedButton.icon(onPressed:controller.text.trim().isEmpty?null:()=>setState(()=>revealed=!revealed),icon:const Icon(Icons.lightbulb_outline),label:Text(revealed?'أخفِ النموذج':'قارن بالنموذج')),
      if(revealed)...[const SizedBox(height:10),glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('نموذج ممكن للإجابة'),const SizedBox(height:8),Text(p.model,textDirection:TextDirection.ltr,textAlign:TextAlign.left,style:const TextStyle(fontFamily:'NotoSans',fontSize:16,height:1.7)),TextButton.icon(onPressed:()=>speak(context,p.model),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع للنموذج'))])),const SizedBox(height:12),heading('راجع كتابتك بنفسك'),for(int i=0;i<p.checks.length;i++)CheckboxListTile(contentPadding:EdgeInsets.zero,title:Text(p.checks[i]),value:checked.contains(i),onChanged:(v)=>setState((){if(v==true){checked.add(i);}else{checked.remove(i);}})),caption('${checked.length} / ${p.checks.length} عناصر راجعتها بنفسك.')],
      const SizedBox(height:10),caption('هذا تقييم ذاتي، لا تصحيح آلي للألمانية ولا درجة امتحان رسمية. احفظ المسودة قبل مغادرة الصفحة.')
    ]));
  }
}
