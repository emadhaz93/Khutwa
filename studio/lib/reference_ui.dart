part of 'main.dart';

class WelcomePage extends StatelessWidget{
  const WelcomePage({super.key,required this.onStart});
  final VoidCallback onStart;
  @override Widget build(BuildContext context)=>Scaffold(body:SafeArea(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:520),child:LayoutBuilder(builder:(context,limits)=>SingleChildScrollView(child:ConstrainedBox(constraints:BoxConstraints(minHeight:limits.maxHeight),child:Column(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
    Container(width:double.infinity,decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xffd7eafa),Color(0xfff6f8fb)])),child:Column(children:[
      const SizedBox(height:28),brandLogo(size:88),const SizedBox(height:8),
      const Text('خطوة',style:TextStyle(fontSize:36,fontWeight:FontWeight.w800,color:ink,height:1.1)),
      const Text('Khutwa',textDirection:TextDirection.ltr,style:TextStyle(fontSize:23,fontWeight:FontWeight.w700,color:ink,fontFamily:'sans-serif')),
      const SizedBox(height:14),
      Stack(children:[berlinPicture(height:230),Positioned.fill(child:DecoratedBox(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Colors.transparent,Colors.transparent,const Color(0xfff6f8fb)],stops:const [0,.72,1]))))]),
      const Padding(padding:EdgeInsets.fromLTRB(18,0,18,15),child:Text('تعلّم الألمانية\nبأسلوب عملي وممتع',textAlign:TextAlign.center,style:TextStyle(color:ink,fontSize:25,fontWeight:FontWeight.w800,height:1.45))),
    ])),
    Padding(padding:const EdgeInsets.fromLTRB(22,15,22,18),child:Column(children:[
      fullButton('ابدأ الآن',onStart,icon:Icons.arrow_back_rounded),const SizedBox(height:10),
      caption('أنشئ ملفك التعليمي على هذا الجهاز.'),
      const SizedBox(height:12),
      const GermanRibbon(),
    ]))
  ]))))))));
}
class GermanRibbon extends StatelessWidget{
  const GermanRibbon({super.key});
  @override Widget build(BuildContext context)=>ClipRRect(borderRadius:BorderRadius.circular(20),child:const SizedBox(height:12,child:Column(children:[Expanded(child:ColoredBox(color:Color(0xff19222a),child:SizedBox(width:double.infinity))),Expanded(child:ColoredBox(color:Color(0xffde343f),child:SizedBox(width:double.infinity))),Expanded(child:ColoredBox(color:Color(0xffffcc42),child:SizedBox(width:double.infinity)))])));
}
class LessonRoad extends StatelessWidget{
  const LessonRoad({super.key,required this.units,required this.learning,required this.onOpen});
  final List<Unit> units;final Learning learning;final void Function(Unit) onOpen;
  @override Widget build(BuildContext context){
    if(units.isEmpty)return const SizedBox.shrink();
    final next=units.indexWhere((u)=>!learning.completed.containsKey(u.id));
    return LayoutBuilder(builder:(context,c){
      final w=c.maxWidth;const rowHeight=112.0;
      final centers=List.generate(units.length,(i)=>Offset(w*(i.isEven ? 0.27 : 0.73),rowHeight*(i+.5)));
      return Stack(children:[
        Positioned.fill(child:CustomPaint(painter:RoadPainter(centers,learning,units))),
        Column(children:List.generate(units.length,(i){
          final u=units[i],done=learning.completed.containsKey(u.id),current=i==next;
          return SizedBox(height:rowHeight,child:Stack(children:[
            Positioned(left:centers[i].dx-39,top:16,child:Semantics(button:true,label:u.title,child:InkWell(onTap:()=>onOpen(u),customBorder:const CircleBorder(),child:Stack(clipBehavior:Clip.none,children:[
              Container(width:78,height:78,padding:const EdgeInsets.all(4),decoration:BoxDecoration(shape:BoxShape.circle,color:done?const Color(0xffd1eddf):current?const Color(0xffffe9b5):const Color(0xffe4e9ef),border:Border.all(color:done||current?teal:const Color(0xffc6d0d9),width:current?3:1.5),boxShadow:[BoxShadow(color:ink.withValues(alpha:.13),blurRadius:9,offset:const Offset(0,4))]),child:ClipOval(child:ColorFiltered(colorFilter:ColorFilter.mode(done||current?Colors.transparent:const Color(0xffadb5bd),BlendMode.saturation),child:u.id=='greetings'?berlinPicture(height:70):art(u,height:70)))),
              if(done||current)Positioned(right:-3,bottom:-2,child:CircleAvatar(radius:12,backgroundColor:teal,child:Icon(done?Icons.check_rounded:Icons.play_arrow_rounded,color:Colors.white,size:16))),
            ])))),
            Positioned(left:i.isEven?w*.49:0,right:i.isEven?0:w*.49,top:19,bottom:10,child:InkWell(onTap:()=>onOpen(u),borderRadius:BorderRadius.circular(12),child:Column(mainAxisAlignment:MainAxisAlignment.center,crossAxisAlignment:CrossAxisAlignment.center,children:[
              Text('${i+1}',style:const TextStyle(fontSize:13,color:muted,fontWeight:FontWeight.w700)),
              Text(u.title,textAlign:TextAlign.center,maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(color:ink,fontWeight:FontWeight.w800,fontSize:15,height:1.3)),
              if(current)const Text('خطوتك التالية',style:TextStyle(color:teal,fontSize:11,fontWeight:FontWeight.bold)),
            ]))),
          ]));
        }))
      ]);
    });
  }
}
class RoadPainter extends CustomPainter{
  RoadPainter(this.points,this.learning,this.units);
  final List<Offset> points;final Learning learning;final List<Unit> units;
  @override void paint(Canvas canvas,Size size){
    for(int i=0;i<points.length-1;i++){
      final a=points[i],b=points[i+1],mid=(a.dy+b.dy)/2;
      final path=Path()..moveTo(a.dx,a.dy)..cubicTo(a.dx,mid,b.dx,mid,b.dx,b.dy);
      final paint=Paint()..style=PaintingStyle.stroke..strokeWidth=5..strokeCap=StrokeCap.round..color=(learning.completed.containsKey(units[i].id)?const Color(0xff86c8b4):const Color(0xffc7d0da));
      canvas.drawPath(path,paint);
    }
  }
  @override bool shouldRepaint(covariant RoadPainter oldDelegate)=>true;
}
Widget trophyTile(String name,IconData icon,bool earned)=>Expanded(child:Column(children:[
  Container(width:65,height:65,decoration:BoxDecoration(shape:BoxShape.circle,gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:earned?const [Color(0xffffe7a4),Color(0xffe5a119)]:const [Color(0xfff0f2f4),Color(0xffcdd4da)]),border:Border.all(color:earned?const Color(0xffefb646):const Color(0xffcbd3db),width:3)),child:Icon(earned?icon:Icons.lock_rounded,color:earned?Colors.white:const Color(0xff87939f),size:31)),const SizedBox(height:6),Text(name,textAlign:TextAlign.center,style:const TextStyle(fontSize:11,color:ink,fontWeight:FontWeight.w700))
]));
