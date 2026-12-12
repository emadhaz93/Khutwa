part of 'main.dart';

class ExamItem{
  const ExamItem(this.unit,this.index);
  final Unit unit;final int index;
  Exercise get question=>unit.steps[index];
}
List<ExamItem> examItems(Learning l,String level,int form){
  if(!Learning.levels.contains(level)||form<1||form>2)return [];
  final grammar=<ExamItem>[],meaning=<ExamItem>[],audio=<ExamItem>[];
  for(final u in l.forLevel(level).where((u)=>!u.id.startsWith('method-'))){
    for(int i=0;i<u.steps.length;i++){
      final q=u.steps[i];
      if(q.options.length<2||q.options.where((o)=>o==q.answer).length!=1)continue;
      final item=ExamItem(u,i);
      if(q.kind=='listen'&&q.german!=null&&q.german!.isNotEmpty)audio.add(item);
      else if(q.kind=='choose'){
        if(u.id.startsWith('studio-grammar-'))grammar.add(item);else meaning.add(item);
      }
    }
  }
  // Disjoint stable forms. Pick balanced sections from the original curriculum.
  List<ExamItem> pick(List<ExamItem> pool,int n,int salt){
    pool.shuffle(math.Random(903+salt+Learning.levels.indexOf(level)*101));
    return pool.skip((form-1)*n).take(n).toList();
  }
  return [...pick(grammar,6,1),...pick(meaning,6,2),...pick(audio,6,3)];
}
class ExamCenter extends StatefulWidget{
  const ExamCenter({super.key,required this.l,required this.initialLevel});final Learning l;final String initialLevel;
  @override State<ExamCenter> createState()=>_ExamCenterState();
}
class _ExamCenterState extends State<ExamCenter>{
  late String level=widget.initialLevel;
  Future<void> open(int form)async{
    final items=examItems(widget.l,level,form);
    if(items.isEmpty)return;
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>ExamPage(l:widget.l,level:level,form:form,items:items)));
    if(mounted)setState((){});
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('مركز الامتحانات')),body:ListView(padding:const EdgeInsets.all(16),children:[
    Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(color:navy,borderRadius:BorderRadius.circular(24)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Icon(Icons.fact_check_rounded,color:gold,size:38),const SizedBox(height:8),const Text('اختبر ما تعلمته',style:TextStyle(color:Colors.white,fontSize:26,fontWeight:FontWeight.w800)),const SizedBox(height:8),const Text('نموذجان لكل مستوى · القواعد والمفردات والاستماع · التصحيح بعد تسليم النموذج',style:TextStyle(color:Colors.white70))])),
    const SizedBox(height:12),Wrap(spacing:6,children:Learning.levels.map((v)=>ChoiceChip(label:Text(v),selected:v==level,onSelected:(_)=>setState(()=>level=v))).toList()),const SizedBox(height:14),
    for(final form in [1,2])...[
      glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('نموذج $form · $level'),caption('${examItems(widget.l,level,form).length} سؤالًا · بدون مؤقت إجباري'),if(widget.l.examScores.containsKey('$level-$form'))caption('أفضل نتيجة: ${widget.l.examScores['$level-$form']} / ${examItems(widget.l,level,form).length}'),const SizedBox(height:10),fullButton('ابدأ النموذج $form',()=>open(form),icon:Icons.fact_check_outlined)])),
      const SizedBox(height:10)
    ],
    glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('القراءة والكتابة'),caption('نصوص مع أسئلة فهم، ومهام كتابة بنماذج ومراجعة ذاتية.'),const SizedBox(height:9),fullButton('تدريب المهارات',()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>TrainingCenter(l:widget.l,initialLevel:level))))])),
    const SizedBox(height:12),caption('هذه اختبارات تدريبية مؤلفة من المنهج، لا امتحانات رسمية ولا شهادة CEFR. قسم الاستماع يستخدم النطق المتاح على الجهاز، والكتابة تُراجع ذاتيًا.')
  ]));
}
class ExamPage extends StatefulWidget{
  const ExamPage({super.key,required this.l,required this.level,required this.form,required this.items,this.methodChapter});
  final Learning l;final String level;final int form;final List<ExamItem> items;final String? methodChapter;
  @override State<ExamPage> createState()=>_ExamPageState();
}
class _ExamPageState extends State<ExamPage>{
  int at=0;bool done=false,busy=false,showText=false;final answers=<int,String>{};
  Exercise get q=>widget.items[at].question;
  int get score=>widget.items.asMap().entries.where((e)=>answers[e.key]==e.value.question.answer).length;
  void move(int index){setState((){at=index;showText=false;});}
  Future<void> finish()async{
    if(busy||answers.length!=widget.items.length)return;
    setState(()=>busy=true);
    try{if(widget.methodChapter!=null){await widget.l.saveMethod(widget.methodChapter!,score);}else{await widget.l.saveExam('${widget.level}-${widget.form}',score);}if(mounted)setState(()=>done=true);}
    catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذر حفظ النتيجة. حاول مرة أخرى.')));}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context){
    final n=widget.items.length;
    if(done)return Scaffold(appBar:AppBar(title:const Text('نتيجة الامتحان')),body:ListView(padding:const EdgeInsets.all(16),children:[
      Center(child:LinaPortrait(size:130,mood:score/n>=.8?'success':'thinking')),
      glass(Column(children:[heading('نتيجتك التدريبية'),Text('$score / $n',style:const TextStyle(fontSize:36,fontWeight:FontWeight.w800,color:teal)),progress(score/n),caption('هذه النتيجة لا تغيّر مستواك أو إتقان الدروس تلقائيًا.')])),
      const SizedBox(height:14),heading('التصحيح والتفسيرات'),const SizedBox(height:8),
      for(int i=0;i<n;i++)Padding(padding:const EdgeInsets.only(bottom:8),child:glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('${i+1}. ${widget.items[i].question.question}'),if(widget.items[i].question.kind=='listen')german(widget.items[i].question.german??''),caption('إجابتك: ${answers[i]}'),Text('الصحيح: ${widget.items[i].question.answer}'),caption(widget.items[i].question.why)]),color:answers[i]==widget.items[i].question.answer?mint:const Color(0xffffeadc))),
      fullButton(widget.methodChapter==null?'العودة للنماذج':'العودة للفصل',()=>Navigator.pop(context,true))
    ]));
    final options=[...q.options]..shuffle(math.Random(791+at+widget.form*13));
    return Scaffold(appBar:AppBar(title:Text(widget.methodChapter==null?'${widget.level} · نموذج ${widget.form}':'امتحان الفصل ${widget.methodChapter!.endsWith('02')?'A1.02':'A1.01'}')),body:ListView(padding:const EdgeInsets.all(16),children:[
      Row(children:[Expanded(child:progress(answers.length/n)),const SizedBox(width:10),caption('أجبت ${answers.length} من $n')]),const SizedBox(height:15),badge(q.kind=='listen'?'استماع':widget.items[at].unit.id.startsWith('studio-grammar-')?'قواعد وفهم':'مفردات وفهم'),const SizedBox(height:10),heading('السؤال ${at+1} من $n'),const SizedBox(height:10),Text(q.question,style:const TextStyle(fontSize:18,fontWeight:FontWeight.w700)),
      if(q.german!=null)...[const SizedBox(height:12),glass(Column(children:[IconButton.filled(onPressed:()=>speak(context,q.german!),icon:const Icon(Icons.volume_up_rounded),tooltip:'استمع'),if(q.kind!='listen'||showText)german(q.german!),if(q.kind=='listen')TextButton(onPressed:()=>setState(()=>showText=!showText),child:Text(showText?'أخفِ النص':'بديل نصي للاستماع'))]))],
      const SizedBox(height:12),
      for(final o in options)Padding(padding:const EdgeInsets.only(bottom:9),child:InkWell(onTap:busy?null:()=>setState(()=>answers[at]=o),borderRadius:BorderRadius.circular(16),child:glass(Row(children:[Icon(answers[at]==o?Icons.radio_button_checked:Icons.radio_button_unchecked,color:teal),const SizedBox(width:10),Expanded(child:Text(o,style:const TextStyle(fontSize:16)))]),color:answers[at]==o?mint:Colors.white))),
      const SizedBox(height:10),Wrap(spacing:5,children:[for(int i=0;i<n;i++)ChoiceChip(label:Text('${i+1}'),selected:i==at,backgroundColor:answers.containsKey(i)?mint:Colors.white,onSelected:busy?null:(_)=>move(i))])
    ]),bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(14),child:Row(children:[if(at>0)...[OutlinedButton(onPressed:busy?null:()=>move(at-1),child:const Text('السابق')),const SizedBox(width:8)],Expanded(child:fullButton(at+1==n?'سلّم الامتحان':'التالي',busy?null:at+1==n?(answers.length==n?finish:null):()=>move(at+1)))]))));
  }
}
