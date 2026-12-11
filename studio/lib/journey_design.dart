part of 'main.dart';

// New visual system: soft blue atmosphere, emerald actions and warm rewards.
const sky=Color(0xffdeeff5),deepTeal=Color(0xff075e59),coral=Color(0xffe8553d);
Widget glass(Widget child,{EdgeInsets padding=const EdgeInsets.all(13),Color color=const Color(0xfff4fafb)})=>Container(padding:padding,decoration:BoxDecoration(color:color,borderRadius:BorderRadius.circular(21),border:Border.all(color:Colors.white,width:1.4),boxShadow:const [BoxShadow(color:Color(0x14234756),blurRadius:12,offset:Offset(0,4))]),child:child);

class RingProgress extends StatelessWidget{
  const RingProgress({super.key,required this.value,required this.level});
  final double value;final String level;
  @override Widget build(BuildContext context)=>Semantics(label:'تقدم المستوى $level بنسبة ${(value*100).round()} بالمئة',child:AspectRatio(aspectRatio:1,child:LayoutBuilder(builder:(context,c)=>Stack(alignment:Alignment.center,children:[
    Positioned.fill(child:CustomPaint(painter:_RingPainter(value))),
    Column(mainAxisSize:MainAxisSize.min,children:[Text('${(value*100).round()}%',textDirection:TextDirection.ltr,style:TextStyle(fontFamily:'NotoSans',fontSize:c.maxWidth*.22,fontWeight:FontWeight.w800,color:ink)),Text(level,style:TextStyle(fontFamily:'NotoSans',fontSize:c.maxWidth*.13,fontWeight:FontWeight.w700,color:ink))])
  ]))));
}
class _RingPainter extends CustomPainter{
  _RingPainter(this.value);final double value;
  @override void paint(Canvas canvas,Size size){
    final radius=size.shortestSide*.39,center=size.center(Offset.zero);
    final rect=Rect.fromCircle(center:center,radius:radius);
    final track=Paint()..color=const Color(0xffd6e4e5)..style=PaintingStyle.stroke..strokeWidth=size.shortestSide*.092;
    canvas.drawCircle(center,radius,track);
    if(value>0){final arc=Paint()..shader=const SweepGradient(colors:[Color(0xff40d9a3),Color(0xff0a9a81),Color(0xff066059),Color(0xff40d9a3)]).createShader(rect)..style=PaintingStyle.stroke..strokeCap=StrokeCap.round..strokeWidth=track.strokeWidth;canvas.drawArc(rect,-1.5707963,6.2831853*value.clamp(0.0,1.0),false,arc);}
  }
  @override bool shouldRepaint(covariant _RingPainter oldDelegate)=>oldDelegate.value!=value;
}

class JourneyLandscape extends CustomPainter{
  const JourneyLandscape({this.road=true,this.nodes=const []});final bool road;final List<Offset> nodes;
  @override void paint(Canvas canvas,Size size){
    final w=size.width,h=size.height;
    canvas.drawRect(Offset.zero&size,Paint()..shader=const LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xffb6ddeb),Color(0xffedf7f5)]).createShader(Offset.zero&size));
    void hill(Color color,double y,double bend){
      final p=Path()..moveTo(0,h*y)..cubicTo(w*.25,h*(y-bend),w*.65,h*(y+bend),w,h*(y-.04))..lineTo(w,h)..lineTo(0,h)..close();
      canvas.drawPath(p,Paint()..color=color);
    }
    // Distant skyline.
    final buildings=Paint()..color=const Color(0xff91c4cc);
    for(int i=0;i<12;i++){final x=w*(i/12),bh=h*(.035+(i%4)*.012);canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x,h*.32-bh,w*.064,bh),const Radius.circular(2)),buildings);}
    hill(const Color(0xffa8dad1),.32,.13);hill(const Color(0xff83c7bf),.49,.15);hill(const Color(0xff5fb8b0),.72,.14);
    if(road){
      final p=Path();
      if(nodes.isNotEmpty){p.moveTo(nodes.first.dx,nodes.first.dy);for(int i=1;i<nodes.length;i++){final a=nodes[i-1],b=nodes[i],mid=(a.dy+b.dy)/2;p.cubicTo(a.dx,mid,b.dx,mid,b.dx,b.dy);}}
      else {p.moveTo(w*.28,h*.32);p.cubicTo(w*.83,h*.35,w*.83,h*.45,w*.65,h*.49);p.cubicTo(w*.1,h*.53,w*.1,h*.64,w*.35,h*.68);p.cubicTo(w*.85,h*.71,w*.92,h*.82,w*.66,h*.87);}
      canvas.drawPath(p,Paint()..style=PaintingStyle.stroke..strokeWidth=21..strokeCap=StrokeCap.round..color=const Color(0xffbcebe5));
      canvas.drawPath(p,Paint()..style=PaintingStyle.stroke..strokeWidth=14..strokeCap=StrokeCap.round..color=const Color(0xff238d88));
      final dash=Paint()..style=PaintingStyle.stroke..strokeWidth=2..strokeCap=StrokeCap.round..color=Colors.white;
      for(final m in p.computeMetrics()){for(double x=0;x<m.length;x+=12){canvas.drawPath(m.extractPath(x,(x+6).clamp(0.0,m.length).toDouble()),dash);}}
    }
    for(final t in const [(0.10,.45,.85),(.91,.49,1.05),(.14,.69,1.0),(.87,.72,.65),(.12,.93,.8)]){
      final x=w*t.$1,y=h*t.$2,r=11*t.$3;
      canvas.drawLine(Offset(x,y),Offset(x,y-27*t.$3),Paint()..color=const Color(0xff376e68)..strokeWidth=3);
      canvas.drawOval(Rect.fromCenter(center:Offset(x,y-22*t.$3),width:r*1.8,height:r*3.2),Paint()..color=const Color(0xff2d9381));
      canvas.drawOval(Rect.fromCenter(center:Offset(x-4,y-29*t.$3),width:r,height:r*1.4),Paint()..color=const Color(0xff53b79b));
    }
  }
  @override bool shouldRepaint(covariant JourneyLandscape oldDelegate)=>oldDelegate.road!=road||oldDelegate.nodes!=nodes;
}
class LevelWorld extends StatelessWidget{
  const LevelWorld({super.key,required this.learning,required this.selected,required this.onSelect});
  final Learning learning;final String selected;final ValueChanged<String> onSelect;
  @override Widget build(BuildContext context)=>ClipRRect(borderRadius:BorderRadius.circular(24),child:SizedBox(height:440,child:LayoutBuilder(builder:(context,c){
    final w=c.maxWidth;
    final locations=List.generate(6,(i)=>Offset(w*(i.isEven?0.25:0.75),112.0+i*58));
    return Stack(children:[
      Positioned.fill(child:CustomPaint(painter:JourneyLandscape(nodes:locations))),
      Positioned(top:12,right:13,left:13,child:Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('رحلتك في ألمانيا',style:TextStyle(fontSize:19,fontWeight:FontWeight.w800,color:ink)),caption('اضغط على أي محطة لفتح أكاديميتها.')])),const SizedBox(width:8),const SizedBox(width:72,height:58,child:CustomPaint(painter:BerlinGatePainter()))])),
      for(int i=0;i<Learning.levels.length;i++)...[
        Positioned(left:locations[i].dx-27,top:locations[i].dy-27,child:levelNode(Learning.levels[i])),
        Positioned(left:i.isEven?w*.44:10,right:i.isEven?10:w*.44,top:locations[i].dy-22,child:stationLabel(i)),
      ],
    ]);
  })));
  Widget stationLabel(int i){
    final level=Learning.levels[i],all=learning.units.where((u)=>u.level==level).toList(),done=all.where((u)=>learning.completed.containsKey(u.id)).length;
    return InkWell(onTap:()=>onSelect(level),borderRadius:BorderRadius.circular(12),child:Container(padding:const EdgeInsets.symmetric(horizontal:7,vertical:5),decoration:BoxDecoration(color:Colors.white.withValues(alpha:.91),borderRadius:BorderRadius.circular(12)),child:Row(children:[
      Icon(levelLandmarks[i],color:deepTeal,size:20),const SizedBox(width:5),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(levelThemes[i],maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w800,color:ink)),Text('$done / ${all.length} وحدات',style:const TextStyle(fontSize:10,color:muted))]))
    ])));
  }
  Widget levelNode(String level){
    final all=learning.units.where((u)=>u.level==level).toList(),done=all.where((u)=>learning.completed.containsKey(u.id)).length,complete=all.isNotEmpty&&done==all.length,active=learning.level==level;
    final fraction=all.isEmpty?0.0:done/all.length;
    return Semantics(button:true,selected:active,label:'افتح المستوى $level، $done من ${all.length} وحدات',child:InkWell(onTap:()=>onSelect(level),customBorder:const CircleBorder(),child:Container(width:54,height:54,decoration:BoxDecoration(shape:BoxShape.circle,color:active?deepTeal:const Color(0xfff1f8fa),border:Border.all(color:complete?gold:Colors.white,width:3),boxShadow:const [BoxShadow(color:Color(0x29315f64),blurRadius:8,offset:Offset(0,3))]),child:Stack(clipBehavior:Clip.none,alignment:Alignment.center,children:[
      if(fraction>0)Positioned.fill(child:Padding(padding:const EdgeInsets.all(2),child:CircularProgressIndicator(value:fraction,strokeWidth:3,color:active?gold:teal,backgroundColor:Colors.transparent))),
      Text(level,style:TextStyle(fontFamily:'NotoSans',fontSize:17,fontWeight:FontWeight.w800,color:active?Colors.white:ink)),
      if(complete)const Positioned(bottom:-4,right:-5,child:CircleAvatar(radius:10,backgroundColor:teal,child:Icon(Icons.check,color:Colors.white,size:14)))
      else if(active)const Positioned(bottom:-3,right:-4,child:CircleAvatar(radius:9,backgroundColor:gold,child:Icon(Icons.play_arrow_rounded,color:navy,size:13)))
    ]))));
  }
}
class BerlinGatePainter extends CustomPainter{
  const BerlinGatePainter();
  @override void paint(Canvas canvas,Size size){
    canvas.save();canvas.scale(size.width/100,size.height/80);
    final shadow=Paint()..color=const Color(0x25365e66);
    canvas.drawOval(const Rect.fromLTWH(4,66,93,12),shadow);
    void rect(double x,double y,double w,double h,Color c)=>canvas.drawRect(Rect.fromLTWH(x,y,w,h),Paint()..color=c);
    const sandstone=Color(0xffe4bc77),light=Color(0xffffe2a6),dark=Color(0xffad8148);
    rect(8,64,84,5,dark);rect(12,59,76,5,sandstone);
    for(int i=0;i<6;i++){final x=15.0+i*13;rect(x,28,8,31,dark);rect(x,28,5,31,light);rect(x-1,27,10,4,sandstone);rect(x-1,56,10,3,sandstone);}
    rect(10,22,80,8,sandstone);rect(6,18,88,5,light);rect(14,13,72,5,dark);
    rect(37,9,26,4,sandstone);rect(43,5,14,5,const Color(0xff367d71));
    final horse=Paint()..color=const Color(0xff27675d);
    for(double x=39;x<=60;x+=7){canvas.drawCircle(Offset(x,5),3,horse);}
    canvas.restore();
  }
  @override bool shouldRepaint(covariant BerlinGatePainter oldDelegate)=>false;
}
class JourneyMedal extends StatelessWidget{
  const JourneyMedal({super.key,required this.title,required this.icon,required this.earned,required this.color});
  final String title;final IconData icon;final bool earned;final Color color;
  @override Widget build(BuildContext context)=>Expanded(child:Column(children:[
    SizedBox(width:65,height:72,child:Stack(alignment:Alignment.center,children:[
      Positioned(bottom:0,child:CustomPaint(size:const Size(40,32),painter:_MedalRibbon(earned?color:const Color(0xffaebbc2)))),
      Positioned(top:0,child:Container(width:58,height:58,decoration:BoxDecoration(shape:BoxShape.circle,gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:earned?[Color.lerp(color,Colors.white,.55)!,color]:const [Color(0xfff3f6f7),Color(0xffb9c8ce)]),border:Border.all(color:earned?Color.lerp(color,Colors.white,.5)!:const Color(0xffe3ebef),width:4),boxShadow:const [BoxShadow(color:Color(0x2237515c),blurRadius:5,offset:Offset(0,3))]),child:Icon(earned?icon:Icons.lock_rounded,color:earned?Colors.white:const Color(0xff83949e),size:27)))
    ])),const SizedBox(height:5),Text(title,textAlign:TextAlign.center,style:const TextStyle(color:ink,fontSize:11,fontWeight:FontWeight.w700))
  ]));
}
class _MedalRibbon extends CustomPainter{
  const _MedalRibbon(this.color);final Color color;
  @override void paint(Canvas canvas,Size size){final w=size.width,h=size.height;final p=Path()..moveTo(0,0)..lineTo(w,0)..lineTo(w,h)..lineTo(w*.75,h*.76)..lineTo(w*.5,h)..lineTo(w*.25,h*.76)..lineTo(0,h)..close();canvas.drawPath(p,Paint()..color=color);}
  @override bool shouldRepaint(covariant _MedalRibbon oldDelegate)=>oldDelegate.color!=color;
}
