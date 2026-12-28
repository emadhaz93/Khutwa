part of 'main.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key,required this.onStart});
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context)=>Scaffold(body:GlassBackdrop(
    child:SafeArea(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:520),
      child:LayoutBuilder(builder:(context,size)=>SingleChildScrollView(
        padding:const EdgeInsets.fromLTRB(24,24,24,16),
        child:ConstrainedBox(constraints:BoxConstraints(minHeight:(size.maxHeight-40).clamp(0.0,double.infinity).toDouble()),
          child:Column(mainAxisAlignment:MainAxisAlignment.spaceBetween,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            const Center(child:GlassMark()),
            const SizedBox(height:14),
            const Text('KHUTWA · LINA',textDirection:TextDirection.ltr,textAlign:TextAlign.center,
              style:TextStyle(fontSize:14,fontWeight:FontWeight.w800,letterSpacing:2,color:teal)),
            const SizedBox(height:7),
            const Text('خطوة لينا',textAlign:TextAlign.center,style:TextStyle(fontSize:32,fontWeight:FontWeight.w800,color:ink)),
            const SizedBox(height:18),
            GlassPanel(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
              ClipRRect(borderRadius:BorderRadius.circular(19),child:berlinPicture(height:(size.maxHeight*.29).clamp(150.0,245.0).toDouble())),
              const SizedBox(height:15),
              const Text('تعلّم الألمانية للحياة الحقيقية',textAlign:TextAlign.center,style:TextStyle(fontSize:23,fontWeight:FontWeight.w800,color:ink,height:1.5)),
              const SizedBox(height:8),
              const Text('أنا لينا. خطوة صغيرة كل يوم، نحو لغة تستخدمها بثقة.',textAlign:TextAlign.center,style:TextStyle(fontSize:15,color:muted,height:1.6)),
              const SizedBox(height:14),
            ])),
            const SizedBox(height:20),
            fullButton('ابدأ الآن',onStart,icon:Icons.arrow_forward_rounded),
            const SizedBox(height:10),
            Center(child:caption('تقدّمك محفوظ على جهازك دون حساب.')),
          ]),
        ),
      )),
    ))),
  ));
}

class GermanRibbon extends StatelessWidget {
  const GermanRibbon({super.key});
  @override
  Widget build(BuildContext context)=>const SizedBox(height:38,width:double.infinity,
    child:CustomPaint(painter:_FlagPainter()));
}

class _FlagPainter extends CustomPainter {
  const _FlagPainter();
  @override
  void paint(Canvas canvas,Size size) {
    final w=size.width,h=size.height;
    for(final (index,color) in const [Color(0xff182430),Color(0xffd93641),Color(0xffffca38)].indexed) {
      final dy=index*10.0;
      final path=Path()..moveTo(0,h)
          ..cubicTo(w*.56,h,w*.69,h*.27+dy,w,dy+2)
          ..lineTo(w,h)..close();
      canvas.drawPath(path,Paint()..color=color);
    }
  }
  @override bool shouldRepaint(_FlagPainter old)=>false;
}

class LessonRoad extends StatelessWidget{
  const LessonRoad({super.key,required this.units,required this.learning,required this.onOpen});
  final List<Unit> units;final Learning learning;final void Function(Unit) onOpen;
  @override Widget build(BuildContext context){
    if(units.isEmpty)return const SizedBox.shrink();
    final next=learning.nextIn(units.first.level);
    final ordered=learning.forLevel(units.first.level);
    return LayoutBuilder(builder:(context,c){
      final w=c.maxWidth;final rowHeight=105.0 + (MediaQuery.textScalerOf(context).scale(15)-15).clamp(0, 48) * 4;
      final centers=List.generate(units.length,(i)=>Offset(w*(i.isEven ? 0.27 : 0.73),rowHeight*(i+.5)));
      return Stack(children:[
        Positioned.fill(child:CustomPaint(painter:RoadPainter(centers,learning,units))),
        Column(children:List.generate(units.length,(i){
          final u=units[i],done=learning.completed.containsKey(u.id),current=u.id==next.id && (!done || learning.draft(u)!=null);
          return SizedBox(height:rowHeight,child:Stack(children:[
            Positioned(left:centers[i].dx-39,top:rowHeight*.5-39,child:Semantics(button:true,label:u.title,child:InkWell(onTap:()=>onOpen(u),customBorder:const CircleBorder(),child:Stack(clipBehavior:Clip.none,children:[
              Container(width:78,height:78,padding:const EdgeInsets.all(4),decoration:BoxDecoration(shape:BoxShape.circle,color:done?const Color(0xffd1eddf):current?const Color(0xffffe9b5):const Color(0xffe4e9ef),border:Border.all(color:done||current?teal:const Color(0xffc6d0d9),width:current?3:1.5),boxShadow:[BoxShadow(color:ink.withValues(alpha:.13),blurRadius:9,offset:const Offset(0,4))]),child:ClipOval(child:ColorFiltered(colorFilter:ColorFilter.mode(done||current?Colors.transparent:const Color(0x1edce3eb),BlendMode.srcATop),child:Image.asset(u.image,fit:BoxFit.cover,alignment:u.id=='greetings'?Alignment.centerLeft:Alignment.center)))),
              if(done||current)Positioned(right:-3,bottom:-2,child:CircleAvatar(radius:12,backgroundColor:teal,child:Icon(done?Icons.check_rounded:Icons.play_arrow_rounded,color:Colors.white,size:16))),
            ])))),
            Positioned(left:i.isEven?w*.49:0,right:i.isEven?0:w*.49,top:19,bottom:10,child:InkWell(onTap:()=>onOpen(u),borderRadius:BorderRadius.circular(12),child:Column(mainAxisAlignment:MainAxisAlignment.center,crossAxisAlignment:CrossAxisAlignment.center,children:[
              Text('الدرس ${ordered.indexOf(u)+1}',style:TextStyle(fontSize:11.5,color:current?teal:muted,fontWeight:FontWeight.w700)),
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
      final path=Path()..moveTo(a.dx,a.dy)..cubicTo(a.dx,mid+25,b.dx,mid-25,b.dx,b.dy);
      final paint=Paint()..style=PaintingStyle.stroke..strokeWidth=3.5..strokeCap=StrokeCap.round..color=(learning.completed.containsKey(units[i].id)?const Color(0xff86c8b4):const Color(0xffc7d0da));
      canvas.drawPath(path,paint);
    }
  }
  @override bool shouldRepaint(covariant RoadPainter oldDelegate)=>true;
}
Widget trophyTile(String name,IconData icon,bool earned)=>Expanded(child:Semantics(
  label:earned?'حصلت على وسام $name':'وسام $name غير مكتسب',
  excludeSemantics:true,
  child:Column(children:[
    Stack(clipBehavior:Clip.none,children:[
      Container(width:52,height:52,decoration:BoxDecoration(shape:BoxShape.circle,
        gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
          colors:earned?const [Color(0xffffedb6),Color(0xffefaa17)]:const [Color(0xfff2f6f9),Color(0xffdae3ec)]),
        border:Border.all(color:earned?const Color(0xffe5a218):const Color(0xffccd7e0),width:2)),
        child:Icon(icon,color:earned?const Color(0xff8f5000):const Color(0xff718498),size:29)),
      Positioned(right:-2,bottom:-1,child:CircleAvatar(radius:10,
        backgroundColor:earned?teal:const Color(0xff687c8e),
        child:Icon(earned?Icons.check:Icons.lock_rounded,color:Colors.white,size:12))),
    ]),
    const SizedBox(height:8),Text(name,textAlign:TextAlign.center,
      style:const TextStyle(fontSize:12,color:ink,fontWeight:FontWeight.w700)),
  ])));
