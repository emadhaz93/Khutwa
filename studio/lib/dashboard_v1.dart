part of 'main.dart';

// Presentational components. All progress and actions are provided by Shell;
// this file does not write learner data or depend on the cloud.
class NextLessonHero extends StatelessWidget {
  const NextLessonHero({super.key,required this.unit,required this.level,required this.doneToday,required this.goal,required this.completed,required this.total,required this.action,required this.onStart,required this.onPath});
  final Unit unit;
  final String level,action;
  final int doneToday,goal,completed,total;
  final VoidCallback onStart,onPath;
  @override Widget build(BuildContext context) {
    final fraction=goal>0?(doneToday/goal).clamp(0.0,1.0).toDouble():0.0;
    return Container(
      key:const ValueKey('v1-next-lesson'),
      padding:const EdgeInsets.all(16),
      decoration:BoxDecoration(
        gradient:const LinearGradient(begin:Alignment.topRight,end:Alignment.bottomLeft,colors:[Color(0xff182c35),Color(0xff203f42)]),
        borderRadius:BorderRadius.circular(26),
      ),
      child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[
          const Expanded(child:Text('خطوتك التالية',style:TextStyle(color:Color(0xffc9e8d8),fontSize:13,fontWeight:FontWeight.w700))),
          Text('$level  •  $completed/$total',textDirection:TextDirection.ltr,style:const TextStyle(color:Colors.white70,fontSize:12)),
        ]),
        const SizedBox(height:10),
        Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(unit.title,style:const TextStyle(color:Colors.white,fontSize:23,height:1.35,fontWeight:FontWeight.w800)),
            const SizedBox(height:5),
            Text(unit.goal,style:const TextStyle(color:Color(0xffd5e3df),fontSize:13,height:1.5)),
          ])),
          const SizedBox(width:12),
          SizedBox(width:76,child:art(unit,height:76)),
        ]),
        const SizedBox(height:14),
        Semantics(label:'هدف اليوم: $doneToday من $goal دروس',child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Row(children:[const Expanded(child:Text('هدف اليوم',style:TextStyle(color:Colors.white70,fontSize:12))),Text('$doneToday / $goal',textDirection:TextDirection.ltr,style:const TextStyle(color:Colors.white,fontSize:13,fontWeight:FontWeight.w700))]),
          const SizedBox(height:6),
          ClipRRect(borderRadius:BorderRadius.circular(6),child:LinearProgressIndicator(value:fraction,minHeight:7,color:gold,backgroundColor:const Color(0xff476364))),
        ])),
        const SizedBox(height:14),
        SizedBox(width:double.infinity,child:FilledButton.icon(key:const ValueKey('v1-start-lesson'),onPressed:onStart,
          style:FilledButton.styleFrom(backgroundColor:gold,foregroundColor:navy,minimumSize:const Size.fromHeight(48)),
          icon:const Icon(Icons.play_arrow_rounded),label:Text(action,textAlign:TextAlign.center))),
        Align(alignment:AlignmentDirectional.centerStart,child:TextButton(onPressed:onPath,style:TextButton.styleFrom(foregroundColor:const Color(0xffd5e3df)),child:const Text('مساري'))),
      ]),
    );
  }
}

class DashboardHeading extends StatelessWidget {
  const DashboardHeading(this.title,this.subtitle,{super.key});
  final String title,subtitle;
  @override Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(title,style:const TextStyle(fontSize:21,fontWeight:FontWeight.w800,color:ink)),
    const SizedBox(height:2),
    caption(subtitle),
  ]);
}

class DashboardGroup extends StatelessWidget {
  const DashboardGroup({super.key,required this.children});
  final List<Widget> children;
  @override Widget build(BuildContext context)=>Material(
    color:Colors.white,
    shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(22),side:const BorderSide(color:line)),
    clipBehavior:Clip.antiAlias,
    child:Column(children:[
      for(int i=0;i<children.length;i++)...[
        if(i>0)const Divider(height:1,indent:14,endIndent:14,color:line),
        children[i],
      ],
    ]),
  );
}

class DashboardAction extends StatelessWidget {
  const DashboardAction({super.key,required this.icon,required this.title,required this.subtitle,required this.onTap});
  final IconData icon;
  final String title,subtitle;
  final VoidCallback onTap;
  @override Widget build(BuildContext context)=>Semantics(button:true,child:InkWell(onTap:onTap,child:Padding(
    padding:const EdgeInsets.symmetric(horizontal:14,vertical:12),
    child:Row(children:[
      Container(width:44,height:44,decoration:BoxDecoration(color:const Color(0xffedf5ef),borderRadius:BorderRadius.circular(13)),child:Icon(icon,color:teal,size:23)),
      const SizedBox(width:12),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(title,style:const TextStyle(fontSize:15,fontWeight:FontWeight.w700,color:ink)),
        const SizedBox(height:3),
        caption(subtitle),
      ])),
      const SizedBox(width:8),
      const Icon(Icons.chevron_left_rounded,color:muted,size:20),
    ]),
  )));
}
