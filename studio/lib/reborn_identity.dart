part of 'main.dart';

// Original procedural artwork for Reborn. No external bitmap, traced logo,
// stock illustration, third-party character, or competitor reference.
class RebornWordmark extends StatelessWidget{
 const RebornWordmark({super.key,this.large=false});final bool large;
 @override Widget build(BuildContext context)=>Row(mainAxisSize:MainAxisSize.min,children:[
  SizedBox(width:large?36:20,height:large?36:20,child:const CustomPaint(painter:RebornMarkPainter())),
  SizedBox(width:large?8:5),
  Text('KHUTWA',textDirection:TextDirection.ltr,style:TextStyle(fontFamily:'NotoSans',fontSize:large?22:11,letterSpacing:large?2:1.4,fontWeight:FontWeight.w800,color:ink)),
 ]);
}
class RebornMarkPainter extends CustomPainter{
 const RebornMarkPainter();
 @override void paint(Canvas canvas,Size size){
  canvas.save();canvas.scale(size.width/100,size.height/100);
  canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(0,0,100,100),const Radius.circular(26)),Paint()..color=navy);
  final ribbon=Path()..moveTo(18,66)..lineTo(44,40)..lineTo(57,53)..lineTo(81,29)..lineTo(81,48)..lineTo(57,72)..lineTo(44,59)..lineTo(31,72)..close();
  canvas.drawPath(ribbon,Paint()..color=gold);
  canvas.drawCircle(const Offset(80,20),4,Paint()..color=const Color(0xff8ccfbc));
  canvas.restore();
 }
 @override bool shouldRepaint(covariant RebornMarkPainter oldDelegate)=>false;
}
class RebornOrbitPainter extends CustomPainter{
 const RebornOrbitPainter({this.variant=0});final int variant;
 @override void paint(Canvas canvas,Size size){
  canvas.save();
  final k=math.min(size.width,size.height)/100;
  canvas.translate((size.width-100*k)/2,(size.height-100*k)/2);canvas.scale(k,k);
  final origin=const Offset(50,50);
  final ring=Paint()..color=const Color(0xff8ccfbc)..style=PaintingStyle.stroke..strokeWidth=1.5;
  canvas.drawCircle(origin,42,ring);
  canvas.save();canvas.translate(50,50);canvas.rotate(-.53+variant*.13);
  canvas.drawOval(const Rect.fromLTWH(-46,-23,92,46),ring);
  canvas.drawOval(const Rect.fromLTWH(-23,-46,46,92),Paint()..color=const Color(0xff638e87)..style=PaintingStyle.stroke..strokeWidth=1);
  canvas.restore();
  final p=Path()..moveTo(18,56)..lineTo(42,34)..lineTo(55,47)..lineTo(77,25)..lineTo(77,44)..lineTo(55,66)..lineTo(42,53)..lineTo(29,66)..close();
  canvas.drawPath(p,Paint()..color=gold);
  canvas.drawCircle(const Offset(82,72),6,Paint()..color=const Color(0xffc6a5ff));
  canvas.drawCircle(const Offset(18,23),3,Paint()..color=gold);
  canvas.restore();
 }
 @override bool shouldRepaint(covariant RebornOrbitPainter oldDelegate)=>oldDelegate.variant!=variant;
}
class RebornWelcomeArtwork extends StatelessWidget{
 const RebornWelcomeArtwork({super.key});
 @override Widget build(BuildContext context)=>AspectRatio(aspectRatio:1.5,child:ClipRRect(
  borderRadius:BorderRadius.circular(30),child:ColoredBox(color:navy,child:Stack(children:[
   const Positioned.fill(child:CustomPaint(painter:RebornFieldPainter())),
   const Positioned.fill(child:Padding(padding:EdgeInsets.all(20),child:CustomPaint(painter:RebornOrbitPainter()))),
   PositionedDirectional(top:16,start:18,child:Text('01 / DISCOVER',textDirection:TextDirection.ltr,style:TextStyle(color:gold,fontFamily:'NotoSans',letterSpacing:1.1,fontSize:11,fontWeight:FontWeight.w700))),
   const PositionedDirectional(bottom:16,end:18,child:Text('HALLO · BONJOUR · HELLO',textDirection:TextDirection.ltr,style:TextStyle(color:Colors.white70,fontFamily:'NotoSans',fontSize:10,letterSpacing:.6))),
  ])),
 ));
}
class RebornFieldPainter extends CustomPainter{
 const RebornFieldPainter();
 @override void paint(Canvas c,Size s){
  final paint=Paint()..color=const Color(0xff29494b)..strokeWidth=1;
  for(double x=0;x<s.width;x+=24){c.drawLine(Offset(x,0),Offset(x,s.height),paint);}
  for(double y=0;y<s.height;y+=24){c.drawLine(Offset(0,y),Offset(s.width,y),paint);}
 }
 @override bool shouldRepaint(covariant RebornFieldPainter oldDelegate)=>false;
}
class RebornLessonArt extends StatelessWidget{
 const RebornLessonArt({super.key,required this.level,required this.seed,required this.height});
 final String level,seed;final double height;
 @override Widget build(BuildContext context){
  final v=seed.codeUnits.fold<int>(0,(a,b)=>(a+b)%7);
  return ClipRRect(borderRadius:BorderRadius.circular(18),child:SizedBox(width:double.infinity,height:height,child:ColoredBox(color:navy,child:CustomPaint(painter:RebornOrbitPainter(variant:v)))));
 }
}
class RebornAvatar extends StatelessWidget{
 const RebornAvatar({super.key,required this.size});final double size;
 @override Widget build(BuildContext context)=>Container(width:size,height:size,decoration:const BoxDecoration(color:mint,shape:BoxShape.circle),padding:EdgeInsets.all(size*.18),child:Icon(Icons.person_outline_rounded,size:size*.57,color:teal));
}
class RebornGuide extends StatelessWidget{
 const RebornGuide({super.key,required this.size,this.mood=0});final double size;final int mood;
 @override Widget build(BuildContext context)=>Semantics(image:true,label:'لينا، المرشدة التعليمية',child:SizedBox(width:size,height:size,child:TweenAnimationBuilder<double>(
  tween:Tween<double>(begin:0,end:mood==1?1:0),
  duration:MediaQuery.of(context).disableAnimations?Duration.zero:const Duration(milliseconds:320),curve:Curves.easeOutCubic,
  builder:(context,v,_)=>CustomPaint(painter:RebornGuidePainter(expression:v)),
 )));
}
class RebornGuidePainter extends CustomPainter{
 const RebornGuidePainter({this.expression=0});final double expression;
 @override void paint(Canvas c,Size s){
  c.save();final k=math.min(s.width,s.height)/100;c.translate((s.width-k*100)/2,(s.height-k*100)/2);c.scale(k,k);
  final sphere=const Rect.fromLTWH(3,3,94,94);
  c.drawCircle(const Offset(50,50),47,Paint()..shader=const RadialGradient(center:Alignment(-.35,-.45),colors:[Color(0xff416f69),Color(0xff142f33)]).createShader(sphere));
  c.drawOval(const Rect.fromLTWH(19,77,62,13),Paint()..color=const Color(0x660b2224));
  c.drawArc(const Rect.fromLTWH(8,8,84,84),-.8,3.5,false,Paint()..color=const Color(0xff8ccfbc)..style=PaintingStyle.stroke..strokeWidth=.7);
  final body=Path()..moveTo(32,72)..quadraticBezierTo(50,61,68,72)..lineTo(72,86)..quadraticBezierTo(50,95,28,86)..close();
  c.drawPath(body,Paint()..shader=const LinearGradient(colors:[Color(0xff8ccfbc),Color(0xff2b655d)],begin:Alignment.topLeft,end:Alignment.bottomRight).createShader(const Rect.fromLTWH(28,61,44,33)));
  c.save();c.translate(0,-expression*3);
  final shell=Path()..moveTo(50,12)..cubicTo(73,12,85,29,81,51)..cubicTo(79,68,65,79,50,78)..cubicTo(35,79,21,68,19,51)..cubicTo(15,29,27,12,50,12)..close();
  c.drawPath(shell,Paint()..shader=const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xfffff2c9),Color(0xffe9c36d),Color(0xffa87936)],stops:[0,.55,1]).createShader(const Rect.fromLTWH(18,12,64,66)));
  c.drawOval(const Rect.fromLTWH(29,17,25,7),Paint()..color=const Color(0x88ffffff));
  final visor=RRect.fromRectAndRadius(const Rect.fromLTWH(25,33,50,29),const Radius.circular(14));
  c.drawRRect(visor,Paint()..shader=const LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xff315c59),Color(0xff10282b)]).createShader(visor.outerRect));
  final eye=Paint()..color=const Color(0xffb7f0db)..strokeCap=StrokeCap.round..strokeWidth=2.7;
  for(final x in [39.0,61.0]){
   if(expression>.65){c.drawArc(Rect.fromLTWH(x-5,42,10,9),math.pi,math.pi,false,eye..style=PaintingStyle.stroke);}
   else{c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x-3,42,6,11-expression*3),const Radius.circular(3)),eye..style=PaintingStyle.fill);}
  }
  c.drawArc(Rect.fromLTWH(44,64,12,4+expression*4),0,math.pi,false,Paint()..color=navy..style=PaintingStyle.stroke..strokeWidth=1.7..strokeCap=StrokeCap.round);
  c.restore();
  c.drawCircle(const Offset(82,23),2.5+expression*1.5,Paint()..color=gold);
  if(expression>.65){
   final sparkle=Path()..moveTo(85,6)..lineTo(87,12)..lineTo(93,14)..lineTo(87,16)..lineTo(85,22)..lineTo(83,16)..lineTo(77,14)..lineTo(83,12)..close();
   c.drawPath(sparkle,Paint()..color=gold);
  }
  c.restore();
 }
 @override bool shouldRepaint(covariant RebornGuidePainter oldDelegate)=>oldDelegate.expression!=expression;
}

class RebornSectionTitle extends StatelessWidget{
 const RebornSectionTitle({super.key,required this.index,required this.label,required this.title,required this.subtitle});
 final String index,label,title,subtitle;
 @override Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
  Row(children:[
   const RebornWordmark(),
   const Spacer(),
   Text('$index / $label',textDirection:TextDirection.ltr,style:const TextStyle(fontFamily:'NotoSans',fontSize:10,letterSpacing:1.1,color:teal,fontWeight:FontWeight.w700)),
  ]),
  const SizedBox(height:12),
  Text(title,style:const TextStyle(color:ink,fontSize:29,fontWeight:FontWeight.w800,height:1.3)),
  const SizedBox(height:4),Text(subtitle,style:const TextStyle(color:muted,fontSize:13,height:1.6)),
  const SizedBox(height:10),const Divider(height:1,color:line),
 ]);
}

class RebornTileGlyph extends CustomPainter{
 const RebornTileGlyph({required this.tone,required this.code,required this.accent});
 final int tone,code;final Color accent;
 @override void paint(Canvas c,Size s){
  c.save();c.scale(s.width/48,s.height/48);
  final p=Paint()..color=accent..strokeWidth=1.8..style=PaintingStyle.stroke..strokeCap=StrokeCap.round..strokeJoin=StrokeJoin.round;
  final fill=Paint()..color=accent.withValues(alpha:.13);
  final frame=RRect.fromRectAndRadius(const Rect.fromLTWH(3,3,42,42),const Radius.circular(13));
  c.drawRRect(frame,fill);
  final form=code%4;
  if(form==0){
   final q=Path()..moveTo(10,31)..lineTo(19,15)..lineTo(27,28)..lineTo(38,12);
   c.drawPath(q,p);c.drawCircle(const Offset(38,12),3,Paint()..color=accent);
  }else if(form==1){
   for(int i=0;i<5;i++){
    final x=11.0+6.5*i,h=7.0+((i+tone)%3)*6;
    c.drawLine(Offset(x,24-h),Offset(x,24+h),p);
   }
  }else if(form==2){
   c.drawCircle(const Offset(19,22),9,p);c.drawCircle(const Offset(29,26),9,p);
   c.drawCircle(const Offset(24,24),3,Paint()..color=accent);
  }else{
   final q=Path()..moveTo(24,8)..lineTo(39,24)..lineTo(24,40)..lineTo(9,24)..close();
   c.drawPath(q,p);c.drawLine(const Offset(15,24),const Offset(33,24),p);c.drawLine(const Offset(24,15),const Offset(24,33),p);
  }
  c.restore();
 }
 @override bool shouldRepaint(covariant RebornTileGlyph old)=>old.code!=code||old.tone!=tone||old.accent!=accent;
}
class RebornCommunityHero extends StatelessWidget{
 const RebornCommunityHero({super.key,required this.signedIn,required this.onConnect,required this.onAccount});
 final bool signedIn;final VoidCallback onConnect,onAccount;
 @override Widget build(BuildContext context)=>ClipRRect(borderRadius:BorderRadius.circular(24),child:ColoredBox(color:navy,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
  SizedBox(height:82,width:double.infinity,child:CustomPaint(painter:RebornConnectionPainter())),
  Padding(padding:const EdgeInsets.fromLTRB(16,0,16,14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   const Text('الأصدقاء وشركاء التعلم',style:TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.w800)),
   const SizedBox(height:5),
   Text(CloudBackupApi.communityPilot?'تجربة خاصة للحسابات المعتمدة.':'التواصل الاجتماعي ما زال في تجربة مغلقة.',style:const TextStyle(color:Colors.white70,fontSize:13,height:1.5)),
   const SizedBox(height:12),
   SizedBox(width:double.infinity,child:FilledButton(onPressed:onConnect,style:FilledButton.styleFrom(backgroundColor:gold,foregroundColor:navy),child:Text(signedIn?'تحقق من عضوية المجتمع':'سجل الدخول للمتابعة'))),
   if(signedIn)TextButton(onPressed:onAccount,style:TextButton.styleFrom(foregroundColor:Colors.white70),child:const Text('إدارة الحساب')),
  ])),
 ])));
}
class RebornConnectionPainter extends CustomPainter{
 const RebornConnectionPainter();
 @override void paint(Canvas c,Size s){
  final nodes=[Offset(s.width*.18,s.height*.55),Offset(s.width*.42,s.height*.34),Offset(s.width*.63,s.height*.64),Offset(s.width*.84,s.height*.3)];
  final p=Paint()..color=const Color(0xff8ccfbc)..style=PaintingStyle.stroke..strokeWidth=1.3;
  for(int i=0;i<nodes.length-1;i++){
   final a=nodes[i],b=nodes[i+1];
   c.drawPath(Path()..moveTo(a.dx,a.dy)..cubicTo((a.dx+b.dx)/2,a.dy,(a.dx+b.dx)/2,b.dy,b.dx,b.dy),p);
  }
  for(int i=0;i<nodes.length;i++){
   c.drawCircle(nodes[i],13,p);c.drawCircle(nodes[i],5,Paint()..color=i.isEven?gold:const Color(0xffc6a5ff));
  }
 }
 @override bool shouldRepaint(covariant RebornConnectionPainter old)=>false;
}

class RebornDock extends StatelessWidget{
 const RebornDock({super.key,required this.selected,required this.onSelect});
 final int selected;final ValueChanged<int> onSelect;
 static const labels=['اليوم','الأكاديمية','التدريب','المجتمع','حسابي'];
 static const keys=['nav-home','nav-academy','nav-training','nav-community','nav-account'];
 @override Widget build(BuildContext context)=>SafeArea(top:false,child:Padding(
  padding:const EdgeInsets.fromLTRB(12,5,12,8),
  child:Material(color:navy,borderRadius:BorderRadius.circular(25),child:Padding(padding:const EdgeInsets.symmetric(horizontal:6,vertical:5),child:Row(children:[
   for(int i=0;i<5;i++)Expanded(child:Semantics(button:true,selected:selected==i,label:labels[i],child:InkWell(
    key:ValueKey(keys[i]),onTap:()=>onSelect(i),borderRadius:BorderRadius.circular(18),
    child:AnimatedContainer(duration:MediaQuery.of(context).disableAnimations?Duration.zero:const Duration(milliseconds:160),
     padding:const EdgeInsets.symmetric(vertical:7,horizontal:2),decoration:BoxDecoration(color:selected==i?const Color(0xff365c58):Colors.transparent,borderRadius:BorderRadius.circular(18)),
     child:Column(mainAxisSize:MainAxisSize.min,children:[
      CustomPaint(size:const Size(25,25),painter:SpaceIconPainter(i,selected==i?gold:const Color(0xffb4d2ca))),
      const SizedBox(height:5),Text(labels[i],maxLines:1,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:10,color:selected==i?gold:Colors.white70,fontWeight:selected==i?FontWeight.w800:FontWeight.w500)),
     ]),
    ),
   ))),
  ]))),
 ));
}
class RebornRibbonScene extends CustomPainter{
 const RebornRibbonScene();
 @override void paint(Canvas c,Size s){
  c.save();c.scale(s.width/152,s.height/146);
  final linePaint=Paint()..color=const Color(0xff426561)..style=PaintingStyle.stroke..strokeWidth=.8;
  for(int i=0;i<5;i++){c.drawOval(Rect.fromLTWH(12.0+i*6,8.0+i*6,130.0-i*12,130.0-i*12),linePaint);}
  void face(List<Offset> vertices,Color color){
   final path=Path()..moveTo(vertices.first.dx,vertices.first.dy);
   for(final v in vertices.skip(1)){path.lineTo(v.dx,v.dy);}path.close();c.drawPath(path,Paint()..color=color);
  }
  // Three folded blocks with distinct light-facing surfaces.
  for(int i=0;i<3;i++){
   final x=32.0+i*28,y=104.0-i*29;
   final a=Offset(x,y),b=Offset(x+29,y-15),d=Offset(x+48,y-3),e=Offset(x+19,y+12);
   final lift=Offset(0,-16.0-i*3);
   face([a,b,d,e],const Color(0xff0c2225));
   face([a,a+lift,e+lift,e],const Color(0xff8ccfbc));
   face([e,e+lift,d+lift,d],const Color(0xff477f73));
   face([a+lift,b+lift,d+lift,e+lift],i==2?gold:const Color(0xffc3e6d8));
  }
  c.drawCircle(const Offset(121,25),4,Paint()..color=gold);
  c.restore();
 }
 @override bool shouldRepaint(covariant RebornRibbonScene old)=>false;
}
class RebornDailyDesk extends StatelessWidget{
 const RebornDailyDesk({super.key,required this.due,required this.daily,required this.xp,required this.streak,required this.onReview,required this.onChallenge});
 final int due,xp,streak;final int? daily;final VoidCallback onReview,onChallenge;
 @override Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
  const DashboardHeading('تدريب اليوم','مهام قصيرة تكمل رحلتك.'),
  const SizedBox(height:8),const Divider(height:1,color:line),
  _DeskRow(number:'01',title:'راجع ما تعلمته',detail:due==0?'لا توجد تمارين مستحقة':'$due تمارين مستحقة',action:onReview,accent:teal),
  const Divider(height:1,color:line),
  _DeskRow(number:'02',title:'تحدي اليوم',detail:daily==null?'5 أسئلة جديدة':'نتيجتك $daily / 5',action:onChallenge,accent:const Color(0xff88651f)),
  const Divider(height:1,color:line),const SizedBox(height:13),
  Row(children:[
   Expanded(child:_DeskMetric(label:'خبرتك',value:'$xp XP')),
   Container(width:1,height:32,color:line),
   Expanded(child:_DeskMetric(label:'أيام متتالية',value:'$streak')),
  ]),
 ]);
}
class _DeskRow extends StatelessWidget{
 const _DeskRow({required this.number,required this.title,required this.detail,required this.action,required this.accent});
 final String number,title,detail;final VoidCallback action;final Color accent;
 @override Widget build(BuildContext context)=>Semantics(button:true,child:InkWell(onTap:action,child:Padding(padding:const EdgeInsets.symmetric(vertical:12),child:Row(children:[
  Text(number,style:TextStyle(fontFamily:'NotoSans',fontSize:23,fontWeight:FontWeight.w800,color:accent)),
  const SizedBox(width:13),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Text(title,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:15,color:ink)),caption(detail),
  ])),const SizedBox(width:8),const Icon(Icons.arrow_back_rounded,color:teal,size:20),
 ]))));
}
class _DeskMetric extends StatelessWidget{
 const _DeskMetric({required this.label,required this.value});final String label,value;
 @override Widget build(BuildContext context)=>Column(children:[Text(value,textDirection:TextDirection.ltr,style:const TextStyle(fontFamily:'NotoSans',fontSize:25,fontWeight:FontWeight.w800,color:ink)),caption(label)]);
}
