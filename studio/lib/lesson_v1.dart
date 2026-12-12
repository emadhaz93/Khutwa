part of 'main.dart';

// Lesson presentation components. Curriculum, grading and persistence remain
// in Learning and ExercisePage. No generated content or new data format.
class BriefPage extends StatelessWidget {
  const BriefPage({super.key,required this.l,required this.unit});
  final Learning l;
  final Unit unit;
  Future<void> start(BuildContext context) async {
    final result=await Navigator.push<bool>(context,MaterialPageRoute(builder:(_)=>ExercisePage(l:l,items:List.generate(unit.steps.length,(i)=>QuestionRef(unit,i)),unit:unit)));
    if(context.mounted)Navigator.pop(context,result);
  }
  @override Widget build(BuildContext context){
    final hasDraft=l.draft(unit)!=null;
    return Scaffold(
      appBar:AppBar(title:const Text('قبل الدرس')),
      body:ListView(padding:const EdgeInsets.fromLTRB(18,8,18,24),children:[
        Container(
          key:const ValueKey('v1-lesson-overview'),
          padding:const EdgeInsets.all(16),
          decoration:BoxDecoration(
            gradient:const LinearGradient(begin:Alignment.topRight,end:Alignment.bottomLeft,colors:[Color(0xff182c35),Color(0xff203f42)]),
            borderRadius:BorderRadius.circular(26),
          ),
          child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Row(children:[
              const Expanded(child:Text('رحلة التعلّم',style:TextStyle(color:Color(0xffc9e8d8),fontSize:12,fontWeight:FontWeight.w700))),
              Text(unit.level,textDirection:TextDirection.ltr,style:const TextStyle(color:gold,fontWeight:FontWeight.w800)),
            ]),
            const SizedBox(height:10),
            Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                Text(unit.title,style:const TextStyle(color:Colors.white,fontSize:25,height:1.35,fontWeight:FontWeight.w800)),
                const SizedBox(height:8),
                Text(unit.goal,style:const TextStyle(color:Color(0xffd5e3df),height:1.6,fontSize:14)),
              ])),
              const SizedBox(width:12),SizedBox(width:82,child:art(unit,height:92)),
            ]),
            const SizedBox(height:14),
            Wrap(spacing:8,runSpacing:8,children:[
              LessonFact(icon:Icons.checklist_rounded,label:'${unit.steps.length} تمارين'),
              LessonFact(icon:Icons.translate_rounded,label:'${unit.words.length} مفردات'),
              if(hasDraft)const LessonFact(icon:Icons.bookmark_rounded,label:'جلسة محفوظة'),
            ]),
          ]),
        ),
        const SizedBox(height:18),
        if(unit.grammar.isNotEmpty)...[
          const DashboardHeading('شرح القاعدة','افهم الفكرة قبل أن تطبّقها'),
          const SizedBox(height:8),
          panel(Text(unit.grammar,style:const TextStyle(height:1.9,fontSize:15)),color:const Color(0xfff0f6ed)),
          const SizedBox(height:20),
        ],
        if(unit.pairs.isNotEmpty)...[
          const DashboardHeading('الأمثلة والنص المترجم','استمع إلى الجملة واقرأ معناها'),
          const SizedBox(height:8),
          DashboardGroup(children:[
            for(final p in unit.pairs)LessonAudioRow(germanText:p[0],translation:p[1],tooltip:'استمع إلى المثال'),
          ]),
          const SizedBox(height:20),
        ],
        const DashboardHeading('مفردات الجلسة','استمع وكرّر الكلمات قبل بدء التمارين'),
        const SizedBox(height:8),
        if(unit.words.isNotEmpty)...[
          DashboardGroup(children:[
            for(final w in unit.words)LessonAudioRow(germanText:w[0],translation:w[1],tooltip:'استمع'),
          ]),
          const SizedBox(height:12),
          OutlinedButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>SpeakingPage(unit:unit,phrases:unit.words))),icon:const Icon(Icons.mic_rounded),label:const Text('تدرّب على النطق')),
        ]else caption('لا توجد قائمة مفردات مستقلة لهذا الدرس.'),
        const SizedBox(height:18),
        panel(Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
          const Icon(Icons.flag_outlined,color:teal),const SizedBox(width:10),
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            heading('هدف الإتقان'),
            caption('تحتاج ${unit.threshold} من ${unit.steps.length} إجابات صحيحة لإكمال الدرس. يمكنك مراجعة أخطائك بعد التدريب.'),
          ])),
        ])),
      ]),
      bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.fromLTRB(18,10,18,14),child:fullButton(hasDraft?'استكمل التمارين':'ابدأ التمارين',()=>start(context),icon:Icons.arrow_back_rounded))),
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
    padding:const EdgeInsets.fromLTRB(12,9,12,9),
    child:Row(children:[
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        german(germanText,size:17),
        const SizedBox(height:5),
        Text(translation,textAlign:TextAlign.start,style:const TextStyle(color:muted,fontSize:14,height:1.5)),
      ])),
      const SizedBox(width:10),
      IconButton.filledTonal(onPressed:()=>speak(context,germanText),tooltip:tooltip,icon:const Icon(Icons.volume_up_outlined,color:teal)),
    ]),
  );
}

class LessonQuestionHeader extends StatelessWidget{
  const LessonQuestionHeader({super.key,required this.unit,required this.mode,required this.kind,required this.question});
  final Unit unit;
  final String mode,kind,question;
  @override Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(children:[
      SizedBox(width:44,child:art(unit,height:44)),const SizedBox(width:10),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(mode,style:const TextStyle(color:teal,fontWeight:FontWeight.w700,fontSize:12)),
        Text(unit.title,maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(color:muted,fontSize:13)),
      ])),
    ]),
    const SizedBox(height:18),
    Text(kind,style:const TextStyle(color:teal,fontSize:12,fontWeight:FontWeight.w800)),
    const SizedBox(height:5),
    Text(question,style:const TextStyle(color:ink,fontSize:24,height:1.45,fontWeight:FontWeight.w800)),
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
    final background=wrong?const Color(0xffffeee4):active?const Color(0xffe9f5de):Colors.white;
    return Semantics(button:true,selected:selected,enabled:onTap!=null,
      child:Material(color:Colors.transparent,child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(18),child:AnimatedContainer(
        duration:MediaQuery.of(context).disableAnimations?Duration.zero:const Duration(milliseconds:140),
        constraints:const BoxConstraints(minHeight:58),
        padding:const EdgeInsets.symmetric(vertical:13,horizontal:14),
        decoration:BoxDecoration(color:background,borderRadius:BorderRadius.circular(18),border:Border.all(color:active?accent:line,width:active?2:1)),
        child:Row(children:[
          Icon(right?Icons.check_circle_rounded:wrong?Icons.cancel_rounded:selected?Icons.radio_button_checked:Icons.radio_button_unchecked,color:active?accent:muted,size:23),
          const SizedBox(width:12),
          Expanded(child:Text(value,style:const TextStyle(fontSize:16,fontWeight:FontWeight.w600,height:1.5))),
        ]),
      ))),
    );
  }
}
