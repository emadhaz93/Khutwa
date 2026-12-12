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
 const RebornGuide({super.key,required this.size});final double size;
 @override Widget build(BuildContext context)=>Semantics(image:true,label:'رمز لينا، المرشدة التعليمية',child:SizedBox(width:size,height:size,child:const CustomPaint(painter:RebornGuidePainter())));
}
class RebornGuidePainter extends CustomPainter{
 const RebornGuidePainter();
 @override void paint(Canvas c,Size s){
  c.save();c.scale(s.width/100,s.height/100);
  final p=Paint()..color=const Color(0xff274d4b);
  c.drawCircle(const Offset(50,50),48,p);
  c.drawCircle(const Offset(50,50),40,Paint()..style=PaintingStyle.stroke..strokeWidth=1.6..color=const Color(0xff8ccfbc));
  final head=Path()..moveTo(50,16)..cubicTo(77,16,86,45,75,63)..cubicTo(68,77,55,79,50,85)..cubicTo(45,79,32,77,25,63)..cubicTo(14,45,23,16,50,16)..close();
  c.drawPath(head,Paint()..color=gold);
  c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(25,38,50,24),const Radius.circular(12)),Paint()..color=navy);
  c.drawCircle(const Offset(39,50),4,Paint()..color=const Color(0xffa6dfd0));
  c.drawCircle(const Offset(61,50),4,Paint()..color=const Color(0xffa6dfd0));
  c.drawArc(const Rect.fromLTWH(44,65,12,7),0,math.pi,false,Paint()..color=navy..style=PaintingStyle.stroke..strokeWidth=2..strokeCap=StrokeCap.round);
  c.restore();
 }
 @override bool shouldRepaint(covariant RebornGuidePainter oldDelegate)=>false;
}
