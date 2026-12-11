part of 'main.dart';

class StudyPlan extends StatefulWidget{
  const StudyPlan({super.key,required this.l});final Learning l;
  @override State<StudyPlan> createState()=>_StudyPlanState();
}
class _StudyPlanState extends State<StudyPlan>{
  Learning get l=>widget.l;
  Future<void> open(Widget page)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>page));
    if(mounted)setState((){});
  }
  @override Widget build(BuildContext context){
    final due=l.due(),words=l.wordsDue(),next=l.next;
    final all=l.forLevel(l.level),done=all.where((u)=>l.completed.containsKey(u.id)).length;
    final draft=l.draft(next);
    final remaining=(l.goal-l.today).clamp(0,l.goal);
    return Scaffold(appBar:AppBar(title:const Text('خطتي التعليمية')),body:ListView(padding:const EdgeInsets.all(16),children:[
      Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(borderRadius:BorderRadius.circular(24),gradient:const LinearGradient(colors:[navy,deepTeal])),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Icon(Icons.explore_rounded,color:gold,size:39),const SizedBox(height:8),const Text('تعلّم بتركيز',style:TextStyle(color:Colors.white,fontSize:26,fontWeight:FontWeight.w800)),
        const SizedBox(height:6),Text('${l.level} · هدفك ${l.goal} درس يوميًا',style:const TextStyle(color:Colors.white70)),const SizedBox(height:12),progress(l.today/l.goal),const SizedBox(height:7),Text(remaining==0?'حققت هدف اليوم!':'متبقٍ $remaining من هدف اليوم',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w700))
      ])),const SizedBox(height:15),heading('ترتيب مقترح لجلسة اليوم'),const SizedBox(height:9),
      if(draft!=null)...[planTile('أكمل ما بدأت','${next.title} · استكمل المسودة',Icons.play_circle_fill_rounded,()=>open(BriefPage(l:l,unit:next))),const SizedBox(height:8)],
      if(due.isNotEmpty)...[planTile('ثبّت أخطاءك','${due.length} تمرينًا مستحقًا',Icons.refresh_rounded,()=>open(ExercisePage(l:l,items:due.take(10).map((r)=>QuestionRef(l.byId(r.unit)!,r.index)).toList()))),const SizedBox(height:8)],
      if(draft==null)...[planTile('تقدّم في المنهج',next.title,Icons.menu_book_rounded,()=>open(BriefPage(l:l,unit:next))),const SizedBox(height:8)],
      if(words.isNotEmpty)...[planTile('مفرداتك المستحقة','${words.length} كلمة جاهزة للتكرار.',Icons.style_rounded,()=>open(VocabularyPage(l:l,words:words))),const SizedBox(height:8)],
      planTile('طبّق ما تعلمته','قراءة وكتابة حسب مستواك',Icons.edit_note_rounded,()=>open(TrainingCenter(l:l))),
      const SizedBox(height:8),planTile('استكشف مستواك','اختبار استرشادي قصير من 12 سؤالًا',Icons.fact_check_outlined,()=>open(PlacementPage(l:l))),
      const SizedBox(height:15),glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('تقدّم المنهج'),const SizedBox(height:8),progress(done/all.length),caption('$done من ${all.length} دروس مكتملة')])),
      const SizedBox(height:10),caption('الخطة تُرتب حسب المسودة والمراجعات والهدف الفعلي. ليست خطة مدرّب بشري أو ذكاء اصطناعي.')
    ]));
  }
  Widget planTile(String title,String sub,IconData icon,VoidCallback? tap)=>InkWell(onTap:tap,borderRadius:BorderRadius.circular(18),child:glass(Row(children:[CircleAvatar(backgroundColor:mint,child:Icon(icon,color:teal)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading(title),caption(sub)])),if(tap!=null)const Icon(Icons.chevron_left,color:teal)])));
}
class PlacementItem{
  const PlacementItem(this.level,this.prompt,this.options,this.correct);
  final String level,prompt;final List<String> options;final int correct;
}
const placementItems=[
  PlacementItem('A1','Ich ___ aus Jordanien.',['bist','komme','kommen'],1),
  PlacementItem('A1','ما السؤال عن السعر؟',['Wie spät ist es?','Wo wohnst du?','Wie viel kostet das?'],2),
  PlacementItem('A2','Gestern ___ ich mit dem Bus gefahren.',['bin','habe','werde'],0),
  PlacementItem('A2','Ich fahre mit ___ Zug.',['den','dem','der'],1),
  PlacementItem('B1','Ich bleibe zu Hause, weil ich krank ___.',['ich bin','sein','bin'],2),
  PlacementItem('B1','Das ist der Mann, ___ ich gestern gesehen habe.',['den','der','dem'],0),
  PlacementItem('B2','Der Antrag ist geprüft ___.',['geworden','worden','werden'],1),
  PlacementItem('B2','Es regnet, trotzdem ___ wir spazieren.',['wir gehen','gegangen','gehen'],2),
  PlacementItem('C1','Aufgrund ___ Kosten wurde das Projekt verschoben.',['steigender','steigenden','steigende'],0),
  PlacementItem('C1','ما الصياغة الأكثر تحفظًا عند عدم كفاية الأدلة؟',['Das ist eindeutig bewiesen.','Die Ergebnisse deuten darauf hin.','Das gilt ausnahmslos.'],1),
  PlacementItem('C2','Eine hohe Nachfrage ist ein Indiz, aber kein ___ Nachweis.',['hinreichenden','hinreichendem','hinreichender'],2),
  PlacementItem('C2','اختر التعبير الألماني الاصطلاحي الطبيعي.',['Maßnahmen ergreifen','Maßnahmen essen','Maßnahmen sprechen'],0),
];
String placementRecommendation(List<int> answers){
  int index=0;
  for(int i=0;i<Learning.levels.length;i++){
    if(answers.length<2*i+2||answers[2*i]!=placementItems[2*i].correct||answers[2*i+1]!=placementItems[2*i+1].correct)return Learning.levels[index];
    if(index<Learning.levels.length-1)index++;
  }
  return 'C2';
}
class PlacementPage extends StatefulWidget{
  const PlacementPage({super.key,required this.l});final Learning l;
  @override State<PlacementPage> createState()=>_PlacementPageState();
}
class _PlacementPageState extends State<PlacementPage>{
  final answers=<int>[];int? selected;bool busy=false;
  Future<void> useLevel(String level)async{
    if(busy)return;
    final old=widget.l.level;setState(()=>busy=true);widget.l.level=level;
    try{await widget.l.save();if(mounted)Navigator.pop(context,true);}
    catch(_){widget.l.level=old;if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذر حفظ المستوى.')));}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context){
    final done=answers.length==placementItems.length;
    if(done){
      final level=placementRecommendation(answers),score=answers.asMap().entries.where((e)=>e.value==placementItems[e.key].correct).length;
      return Scaffold(appBar:AppBar(title:const Text('نتيجة الاختبار الاسترشادي')),body:ListView(padding:const EdgeInsets.all(18),children:[
        glass(Column(children:[const Icon(Icons.flag_rounded,color:teal,size:45),heading('محطة البداية المقترحة'),Text(level,style:const TextStyle(fontFamily:'NotoSans',fontSize:46,fontWeight:FontWeight.w800,color:teal)),caption('$score / 12 إجابة صحيحة')])),
        const SizedBox(height:12),caption('يعتمد الاقتراح على أول مستوى لم تجب عن سؤاليه إجابة صحيحة. هذا اختبار قصير للقواعد والفهم، وليس تحديدًا رسميًا لمستوى CEFR أو تقييمًا للكلام والاستماع.'),
        const SizedBox(height:12),for(int i=0;i<Learning.levels.length;i++)Padding(padding:const EdgeInsets.only(bottom:6),child:glass(Row(children:[Expanded(child:Text(Learning.levels[i])),badge('${(answers[i*2]==placementItems[i*2].correct?1:0)+(answers[i*2+1]==placementItems[i*2+1].correct?1:0)} / 2')]))),
        const SizedBox(height:10),fullButton('اعتمد $level كبداية',busy?null:()=>useLevel(level)),TextButton(onPressed:busy?null:()=>Navigator.pop(context),child:const Text('احتفظ بمستواي الحالي'))
      ]));
    }
    final q=placementItems[answers.length];
    return Scaffold(appBar:AppBar(title:const Text('استكشف مستواك')),body:ListView(padding:const EdgeInsets.all(18),children:[
      progress(answers.length/placementItems.length),const SizedBox(height:9),caption('السؤال ${answers.length+1} من 12 · ${q.level}'),const SizedBox(height:15),
      glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('اختر الإجابة المناسبة'),const SizedBox(height:10),Text(q.prompt,style:const TextStyle(fontSize:19,fontWeight:FontWeight.w700))])),
      const SizedBox(height:14),for(int i=0;i<q.options.length;i++)Padding(padding:const EdgeInsets.only(bottom:8),child:InkWell(onTap:()=>setState(()=>selected=i),child:glass(Row(children:[Icon(selected==i?Icons.radio_button_checked:Icons.radio_button_unchecked,color:teal),const SizedBox(width:10),Expanded(child:Text(q.options[i],style:const TextStyle(fontSize:16)))]),color:selected==i?mint:Colors.white))),
      const SizedBox(height:12),fullButton('التالي',selected==null?null:()=>setState((){answers.add(selected!);selected=null;})),const SizedBox(height:8),caption('لا يغيّر الاختبار نتائج الدروس أو مستوى حسابك إلا بعد موافقتك.')
    ]));
  }
}
