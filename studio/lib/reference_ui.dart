part of 'main.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key, required this.onStart});
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 540),
      child: LayoutBuilder(builder: (context, size) {
        final heroHeight = (size.maxHeight * .36).clamp(190.0, 320.0).toDouble();
        return SingleChildScrollView(child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: size.maxHeight),
          child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(gradient: LinearGradient(
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [Color(0xffdbeeff), cream])),
              child: Column(children: [
                SizedBox(height: size.maxHeight < 700 ? 16 : 32),
                brandLogo(size: size.maxHeight < 700 ? 64 : 80),
                const SizedBox(height: 9),
                const Text('خطوة', style: TextStyle(fontSize: 35, fontWeight: FontWeight.w800, color: ink, height: 1.3)),
                const Text('Khutwa', textDirection: TextDirection.ltr,
                  style: TextStyle(fontFamily: 'NotoSans', fontSize: 21, fontWeight: FontWeight.w700, color: ink)),
                const SizedBox(height: 16),
                Stack(children: [
                  berlinPicture(height: heroHeight),
                  const Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(
                    gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                      colors: [Color(0xffe7f3fd), Colors.transparent, Colors.transparent, cream],
                      stops: [0, .12, .77, 1])))),
                ]),
              ]),
            ),
            const Padding(padding: EdgeInsets.fromLTRB(22, 10, 22, 4), child: Column(children: [
              Text('تعلّم الألمانية للحياة الحقيقية', textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, color: ink, fontWeight: FontWeight.w800, height: 1.5)),
              SizedBox(height: 9),
              Text('أنا لينا، سأرافقك من أول تحية إلى محادثتك الأولى في ألمانيا.',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: muted, height: 1.65)),
            ])),
            Padding(padding: const EdgeInsets.fromLTRB(22, 20, 22, 16), child: Column(children: [
              fullButton('ابدأ الآن', onStart, icon: Icons.arrow_back_rounded),
              const SizedBox(height: 10),
              caption('احفظ تقدّمك على هذا الجهاز من دون حساب.'),
              const SizedBox(height: 18), const GermanRibbon(),
            ])),
          ]),
        ));
      }),
    ))),
  );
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
    final next=learning.nextIn(units.first.level);
    final ordered=learning.forLevel(units.first.level);
    return LayoutBuilder(builder:(context,c){
      final w=c.maxWidth;final rowHeight=112.0 + (MediaQuery.textScalerOf(context).scale(15)-15).clamp(0, 48) * 4;
      final centers=List.generate(units.length,(i)=>Offset(w*(i.isEven ? 0.27 : 0.73),rowHeight*(i+.5)));
      return Stack(children:[
        Positioned.fill(child:CustomPaint(painter:RoadPainter(centers,learning,units))),
        Column(children:List.generate(units.length,(i){
          final u=units[i],done=learning.completed.containsKey(u.id),current=u.id==next.id && (!done || learning.draft(u)!=null);
          return SizedBox(height:rowHeight,child:Stack(children:[
            Positioned(left:centers[i].dx-39,top:rowHeight*.5-39,child:Semantics(button:true,label:u.title,child:InkWell(onTap:()=>onOpen(u),customBorder:const CircleBorder(),child:Stack(clipBehavior:Clip.none,children:[
              Container(width:78,height:78,padding:const EdgeInsets.all(4),decoration:BoxDecoration(shape:BoxShape.circle,color:done?const Color(0xffd1eddf):current?const Color(0xffffe9b5):const Color(0xffe4e9ef),border:Border.all(color:done||current?teal:const Color(0xffc6d0d9),width:current?3:1.5),boxShadow:[BoxShadow(color:ink.withValues(alpha:.13),blurRadius:9,offset:const Offset(0,4))]),child:ClipOval(child:ColorFiltered(colorFilter:ColorFilter.mode(done||current?Colors.transparent:const Color(0x70dce3eb),BlendMode.srcATop),child:Image.asset(u.image,fit:BoxFit.cover,alignment:u.id=='greetings'?Alignment.centerLeft:Alignment.center)))),
              if(done||current)Positioned(right:-3,bottom:-2,child:CircleAvatar(radius:12,backgroundColor:teal,child:Icon(done?Icons.check_rounded:Icons.play_arrow_rounded,color:Colors.white,size:16))),
            ])))),
            Positioned(left:i.isEven?w*.49:0,right:i.isEven?0:w*.49,top:19,bottom:10,child:InkWell(onTap:()=>onOpen(u),borderRadius:BorderRadius.circular(12),child:Column(mainAxisAlignment:MainAxisAlignment.center,crossAxisAlignment:CrossAxisAlignment.center,children:[
              Text('${ordered.indexOf(u)+1}',style:const TextStyle(fontSize:13,color:muted,fontWeight:FontWeight.w700)),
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
