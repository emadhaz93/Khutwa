part of 'main.dart';

class WelcomePage extends StatelessWidget{
  const WelcomePage({super.key,required this.onStart,this.night=false,this.onToggle,this.onTry});
  final VoidCallback onStart;
  final bool night;
  final VoidCallback? onToggle,onTry;
  @override Widget build(BuildContext context)=>Scaffold(body:GlassBackdrop(child:SafeArea(child:Center(child:ConstrainedBox(
    constraints:const BoxConstraints(maxWidth:500),
    child:SingleChildScrollView(padding:const EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Row(children:[
        Text('KHUTWA · LINA',textDirection:TextDirection.ltr,style:TextStyle(fontSize:13,letterSpacing:1.5,fontWeight:FontWeight.w800,color:auroraAccent(context))),
        const Spacer(),
        if(onToggle!=null)IconButton(tooltip:night?'الثيم النهاري':'الثيم الليلي',onPressed:onToggle,icon:Icon(night?Icons.light_mode_outlined:Icons.dark_mode_outlined,color:auroraInk(context))),
      ]),
      const SizedBox(height:14),
      Center(child:brandLogo(size:104)),
      const SizedBox(height:14),
      Text('Khutwa Lina',textDirection:TextDirection.ltr,textAlign:TextAlign.center,style:TextStyle(fontSize:32,fontWeight:FontWeight.w800,color:auroraInk(context))),
      const SizedBox(height:6),
      Text('أهلًا وسهلًا! رحلتك إلى الألمانية تبدأ هنا',textAlign:TextAlign.center,style:TextStyle(color:auroraMuted(context),fontSize:15)),
      const SizedBox(height:20),
      GlassPanel(padding:const EdgeInsets.all(10),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        ClipRRect(borderRadius:BorderRadius.circular(15),child:berlinPicture(height:130)),
        const SizedBox(height:12),
        Text('تعلّم الألمانية للحياة الحقيقية',textAlign:TextAlign.center,style:TextStyle(fontSize:20,fontWeight:FontWeight.w800,color:auroraInk(context))),
        const SizedBox(height:6),
        Text('أنا لينا. خطوة صغيرة كل يوم، نحو لغة تستخدمها بثقة.',textAlign:TextAlign.center,style:TextStyle(color:auroraMuted(context),fontSize:13,height:1.5)),
        const SizedBox(height:6),
      ])),
      const SizedBox(height:18),
      if(onTry!=null)...[
        PrismAction(label:'جرّب أول محادثة الآن',onTap:onTry,icon:Icons.play_circle_outline),
        const SizedBox(height:6),
        TextButton(onPressed:onStart,child:const Text('ابدأ الآن')),
      ]else PrismAction(label:'ابدأ الآن',onTap:onStart,icon:Icons.arrow_forward_rounded),
      const SizedBox(height:10),
      Center(child:caption('تقدّمك محفوظ على جهازك دون حساب.')),
    ])),
  )))));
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
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      for(final u in units)...[
        if(ordered.indexOf(u)%4==0)
          Padding(padding:const EdgeInsets.fromLTRB(0,12,0,8),child:Row(children:[
            const Icon(Icons.flag_outlined,color:Color(0xffad8644),size:19),const SizedBox(width:7),
            Expanded(child:heading('المرحلة ${ordered.indexOf(u)~/4+1}')),
            caption('${ordered.skip((ordered.indexOf(u)~/4)*4).take(4).where((v)=>learning.completed.containsKey(v.id)).length} / ${ordered.skip((ordered.indexOf(u)~/4)*4).take(4).length}'),
          ])),
        Padding(padding:const EdgeInsets.only(bottom:8),child:Material(color:Colors.transparent,child:InkWell(
          onTap:()=>onOpen(u),borderRadius:BorderRadius.circular(22),
          child:GlassPanel(padding:const EdgeInsets.all(10),color:u.id==next.id?mint:Colors.white,
            child:Row(children:[
              SizedBox(width:52,height:52,child:ClipRRect(borderRadius:BorderRadius.circular(15),child:Image.asset(u.image,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const ColoredBox(color:mint,child:Icon(Icons.book,color:teal))))),
              const SizedBox(width:10),
              Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                caption('الدرس ${ordered.indexOf(u)+1}'),
                Text(u.title,style:TextStyle(color:auroraInk(context),fontSize:16,fontWeight:FontWeight.w800)),
                if(u.id==next.id)caption('خطوتك التالية')else if(learning.completed.containsKey(u.id))caption('مكتمل'),
              ])),
              Icon(learning.completed.containsKey(u.id)?Icons.check_circle_rounded:u.id==next.id?Icons.play_circle_fill:Icons.chevron_left,color:auroraAccent(context),size:25),
            ])),
        ))),
      ],
      caption('يمكنك فتح أي درس. نوصي باتباع الترتيب لتثبيت المهارات.'),
    ]);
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
      style:const TextStyle(fontSize:12,fontWeight:FontWeight.w700)),
  ])));
