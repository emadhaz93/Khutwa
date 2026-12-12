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
    return ClipRRect(
      key:const ValueKey('v1-next-lesson'),
      borderRadius:BorderRadius.circular(29),
      child:ColoredBox(color:navy,child:Stack(children:[
        const PositionedDirectional(top:0,end:0,width:152,height:146,child:IgnorePointer(child:CustomPaint(painter:RebornRibbonScene()))),
        Padding(padding:const EdgeInsets.fromLTRB(17,13,17,12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Row(children:[
            const Expanded(child:Text('خطوتك التالية',style:TextStyle(color:Color(0xffbce3d3),fontSize:12,fontWeight:FontWeight.w700))),
            DecoratedBox(decoration:BoxDecoration(color:navy.withValues(alpha:.94),borderRadius:BorderRadius.circular(9)),child:Padding(padding:const EdgeInsets.symmetric(horizontal:7,vertical:4),child:Text('$level  /  $completed من $total',style:const TextStyle(color:gold,fontSize:11,fontWeight:FontWeight.w700)))),
          ]),
          const SizedBox(height:10),
          Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(unit.title,style:const TextStyle(color:Colors.white,fontSize:25,height:1.28,fontWeight:FontWeight.w800)),
              const SizedBox(height:5),Text(unit.goal,style:const TextStyle(color:Color(0xffe3ede7),fontSize:13,height:1.5)),
            ])),
            const SizedBox(width:88),
          ]),
          const SizedBox(height:13),
          Semantics(label:'هدف اليوم: $doneToday من $goal دروس',child:Row(children:[
            Text('$doneToday / $goal',textDirection:TextDirection.ltr,style:const TextStyle(color:gold,fontFamily:'NotoSans',fontSize:15,fontWeight:FontWeight.w800)),
            const SizedBox(width:10),
            Expanded(child:ClipRRect(borderRadius:BorderRadius.circular(5),child:LinearProgressIndicator(value:fraction,minHeight:5,color:gold,backgroundColor:const Color(0xff476364)))),
            const SizedBox(width:8),const Text('هدف اليوم',style:TextStyle(color:Colors.white70,fontSize:11)),
          ])),
          const SizedBox(height:12),
          Row(children:[
            Expanded(child:FilledButton.icon(key:const ValueKey('v1-start-lesson'),onPressed:onStart,
              style:FilledButton.styleFrom(backgroundColor:gold,foregroundColor:navy,minimumSize:const Size.fromHeight(48)),
              icon:const Icon(Icons.arrow_back_rounded,size:18),label:Text(action,textAlign:TextAlign.center))),
            const SizedBox(width:6),
            TextButton(onPressed:onPath,style:TextButton.styleFrom(foregroundColor:Colors.white),child:const Text('مساري')),
          ]),
        ])),
      ])),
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
