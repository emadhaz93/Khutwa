part of 'main.dart';

// Lesson presentation components. Curriculum, grading and persistence remain
// in Learning and ExercisePage. No generated content or new data format.
class BriefPage extends StatefulWidget {
 const BriefPage({super.key,required this.l,required this.unit});
 final Learning l;final Unit unit;
 @override State<BriefPage> createState()=>_BriefPageState();
}
class _BriefPageState extends State<BriefPage>{
 Unit get unit=>widget.unit;
 int section=0;
 Future<void> start()async{
  final result=await Navigator.push<bool>(context,MaterialPageRoute(builder:(_)=>ExercisePage(l:widget.l,items:List.generate(unit.steps.length,(i)=>QuestionRef(unit,i)),unit:unit)));
  if(mounted)Navigator.pop(context,result);
 }
 @override Widget build(BuildContext context){
  final hasDraft=widget.l.draft(unit)!=null;
  return Scaffold(
   appBar:AppBar(title:const Text('الدرس'),actions:[Padding(padding:const EdgeInsetsDirectional.only(end:18),child:Center(child:Text(unit.level,style:const TextStyle(color:teal,fontWeight:FontWeight.w800))))]),
   body:ListView(padding:const EdgeInsets.fromLTRB(20,8,20,24),children:[
    Column(key:const ValueKey('v1-lesson-overview'),crossAxisAlignment:CrossAxisAlignment.start,children:[
     Text('DEUTSCH / ${unit.level}',textDirection:TextDirection.ltr,style:const TextStyle(fontFamily:'NotoSans',letterSpacing:1.4,fontSize:11,color:teal,fontWeight:FontWeight.w700)),
     const SizedBox(height:10),Text(unit.title,style:const TextStyle(fontSize:30,height:1.3,color:ink,fontWeight:FontWeight.w800)),
     const SizedBox(height:8),Text(unit.goal,style:const TextStyle(fontSize:15,color:muted,height:1.65)),
     const SizedBox(height:14),
     Wrap(spacing:16,runSpacing:6,children:[caption('${unit.steps.length} تمارين'),caption('${unit.words.length} مفردات'),caption('الإتقان: ${unit.threshold} / ${unit.steps.length}'),if(hasDraft)caption('جلسة محفوظة')]),
    ]),
    const SizedBox(height:17),
    SegmentedButton<int>(showSelectedIcon:false,segments:const [
     ButtonSegment(value:0,label:Text('الشرح')),ButtonSegment(value:1,label:Text('الأمثلة')),ButtonSegment(value:2,label:Text('المفردات')),
    ],selected:{section},onSelectionChanged:(v)=>setState(()=>section=v.first)),
    const SizedBox(height:20),
    if(section==0)...[
     const Text('شرح القاعدة',style:TextStyle(fontSize:21,fontWeight:FontWeight.w800,color:ink)),
     const SizedBox(height:9),
     if(unit.grammar.isNotEmpty)Text(unit.grammar,style:const TextStyle(fontSize:16,height:1.95,color:ink))
     else caption('هذا الدرس يعتمد على الأمثلة والممارسة المباشرة.'),
     if(unit.pairs.isNotEmpty)...[
      const SizedBox(height:22),const Divider(color:line,height:1),const SizedBox(height:14),
      const Text('مثال في السياق',style:TextStyle(fontSize:16,fontWeight:FontWeight.w800,color:ink)),
      LessonAudioRow(germanText:unit.pairs.first[0],translation:unit.pairs.first[1],tooltip:'استمع إلى المثال'),
      TextButton(onPressed:()=>setState(()=>section=1),child:const Text('عرض بقية الأمثلة')),
     ],
    ],
    if(section==1)...[
     const Text('الأمثلة والنص المترجم',style:TextStyle(fontSize:21,fontWeight:FontWeight.w800,color:ink)),
     const SizedBox(height:9),
     if(unit.pairs.isEmpty)caption('لا توجد أمثلة مستقلة لهذا الدرس.'),
     for(final p in unit.pairs)...[
      LessonAudioRow(germanText:p[0],translation:p[1],tooltip:'استمع إلى المثال'),const Divider(color:line,height:1),
     ],
    ],
    if(section==2)...[
     const Text('مفردات الجلسة',style:TextStyle(fontSize:21,fontWeight:FontWeight.w800,color:ink)),
     const SizedBox(height:9),
     if(unit.words.isEmpty)caption('لا توجد مفردات مستقلة لهذا الدرس.'),
     for(final w in unit.words)...[
      LessonAudioRow(germanText:w[0],translation:w[1],tooltip:'استمع'),const Divider(color:line,height:1),
     ],
     if(unit.words.isNotEmpty)...[
      const SizedBox(height:12),OutlinedButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>SpeakingPage(unit:unit,phrases:unit.words))),icon:const Icon(Icons.mic_none_rounded),label:const Text('تدرّب على النطق')),
     ],
    ],
   ]),
   bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.fromLTRB(20,10,20,14),child:fullButton(hasDraft?'استكمل التمارين':'ابدأ التمارين',start,icon:Icons.arrow_back_rounded))),
  );
 }
}

class LessonFact extends StatelessWidget{
  const LessonFact({super.key,required this.icon,required this.label});
  final IconData icon;
  final String label;
  @override Widget build(BuildContext context)=>Container(
    padding:const EdgeInsets.symmetric(horizontal:9,vertical:6),
    decoration:BoxDecoration(color:const Color(0xff365152),borderRadius:BorderRadius.circular(12)),
    child:Row(mainAxisSize:MainAxisSize.min,children:[
      Icon(icon,size:16,color:gold),const SizedBox(width:5),
      Text(label,style:const TextStyle(color:Colors.white,fontSize:12)),
    ]),
  );
}

class LessonAudioRow extends StatelessWidget{
  const LessonAudioRow({super.key,required this.germanText,required this.translation,required this.tooltip});
  final String germanText,translation,tooltip;
  @override Widget build(BuildContext context)=>Padding(
    padding:const EdgeInsets.symmetric(vertical:14,horizontal:1),
    child:Row(children:[
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        german(germanText,size:17),
        const SizedBox(height:5),
        Text(translation,textAlign:TextAlign.start,style:const TextStyle(color:muted,fontSize:14,height:1.5)),
      ])),
      const SizedBox(width:10),
      IconButton(onPressed:()=>speak(context,germanText),tooltip:tooltip,icon:const Icon(Icons.volume_up_outlined,color:teal)),
    ]),
  );
}

class LessonQuestionHeader extends StatelessWidget{
 const LessonQuestionHeader({super.key,required this.unit,required this.mode,required this.kind,required this.question});
 final Unit unit;final String mode,kind,question;
 @override Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
  Text(unit.title,style:const TextStyle(color:muted,fontSize:13,height:1.4)),
  const SizedBox(height:16),
  Text(kind,style:const TextStyle(color:teal,fontSize:12,fontWeight:FontWeight.w800)),
  const SizedBox(height:7),
  Text(question,style:const TextStyle(color:ink,fontSize:25,height:1.45,fontWeight:FontWeight.w800)),
 ]);
}

class LessonAnswerOption extends StatelessWidget{
  const LessonAnswerOption({super.key,required this.value,required this.selected,required this.checked,required this.correct,required this.onTap});
  final String value;
  final bool selected,checked,correct;
  final VoidCallback? onTap;
  @override Widget build(BuildContext context){
    final wrong=checked&&selected&&!correct;
    final right=checked&&correct;
    final active=selected||right;
    final accent=wrong?const Color(0xffa34432):teal;
    final background=wrong?const Color(0xffffeee4):active?const Color(0xffe4f0e9):Colors.white;
    return Semantics(button:true,selected:selected,enabled:onTap!=null,
      child:Material(color:Colors.transparent,child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(12),child:AnimatedContainer(
        duration:MediaQuery.of(context).disableAnimations?Duration.zero:const Duration(milliseconds:140),
        constraints:const BoxConstraints(minHeight:58),
        padding:const EdgeInsets.symmetric(vertical:13,horizontal:14),
        decoration:BoxDecoration(color:background,borderRadius:BorderRadius.circular(12),border:Border.all(color:active?accent:line,width:active?2:1)),
        child:Row(children:[
          Icon(right?Icons.check_circle_rounded:wrong?Icons.cancel_rounded:selected?Icons.radio_button_checked:Icons.radio_button_unchecked,color:active?accent:muted,size:23),
          const SizedBox(width:12),
          Expanded(child:Text(value,style:const TextStyle(fontSize:16,fontWeight:FontWeight.w600,height:1.5))),
        ]),
      ))),
    );
  }
}
