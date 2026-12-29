part of 'main.dart';

// One soft, static background; only the dock uses a live backdrop blur.
// Text surfaces have an opaque fallback for non-glass pages.
class GlassBackdrop extends StatelessWidget{
  const GlassBackdrop({super.key,required this.child});
  final Widget child;
  @override Widget build(BuildContext context)=>Stack(fit:StackFit.expand,children:[
    DecoratedBox(decoration:BoxDecoration(gradient:LinearGradient(
      begin:Alignment.topRight,end:Alignment.bottomLeft,
      colors:auroraNight(context)?const [Color(0xff10172d),Color(0xff142b40),Color(0xff211c38)]:const [Color(0xffdbe8fa),Color(0xffeaf7f9),Color(0xffeee5fa)]))),
    const IgnorePointer(child:CustomPaint(painter:_GlassGlow())),
    child,
  ]);
}
class _GlassGlow extends CustomPainter{
  const _GlassGlow();
  @override void paint(Canvas canvas,Size size){
    for(final item in [
      (Offset(size.width*.84,size.height*.13),size.width*.72,const Color(0x664c79df)),
      (Offset(size.width*.08,size.height*.48),size.width*.68,const Color(0x5952c5cb)),
      (Offset(size.width*.86,size.height*.9),size.width*.73,const Color(0x598c75d7)),
    ]){
      final rect=Rect.fromCircle(center:item.$1,radius:item.$2);
      canvas.drawCircle(item.$1,item.$2,Paint()..shader=RadialGradient(colors:[item.$3,item.$3.withValues(alpha:0)]).createShader(rect));
    }
  }
  @override bool shouldRepaint(covariant _GlassGlow oldDelegate)=>false;
}
class GlassPanel extends StatelessWidget{
  const GlassPanel({super.key,required this.child,this.color=Colors.white,this.padding=const EdgeInsets.all(16)});
  final Widget child;
  final Color color;
  final EdgeInsets padding;
  @override Widget build(BuildContext context)=>Container(
    padding:padding,
    decoration:BoxDecoration(
      color:auroraNight(context)&&color.computeLuminance()>.42?const Color(0xe6273851):color==Colors.white?const Color(0xe0ffffff):color,
      borderRadius:BorderRadius.circular(24),
      border:Border.all(color:auroraNight(context)?const Color(0xff455776):const Color(0xfaffffff)),
      boxShadow:[BoxShadow(color:const Color(0xff24456e).withValues(alpha:.075),blurRadius:18,offset:const Offset(0,7))]),
    child:child,
  );
}
class GlassMark extends StatelessWidget{
  const GlassMark({super.key});
  @override Widget build(BuildContext context)=>Container(width:49,height:49,
    decoration:BoxDecoration(borderRadius:BorderRadius.circular(17),
      gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xffffffff),Color(0xffc2d9f9)]),
      border:Border.all(color:Colors.white),
      boxShadow:const [BoxShadow(color:Color(0x3346609e),blurRadius:12,offset:Offset(0,5))]),
    child:const Icon(Icons.auto_awesome_rounded,color:teal,size:27));
}
class GlassDock extends StatelessWidget{
  const GlassDock({super.key,required this.child});
  final Widget child;
  @override Widget build(BuildContext context){
    final reduce=MediaQuery.disableAnimationsOf(context)||MediaQuery.highContrastOf(context);
    return SafeArea(top:false,minimum:const EdgeInsets.fromLTRB(12,0,12,10),child:Center(heightFactor:1,child:ConstrainedBox(
      constraints:const BoxConstraints(maxWidth:580),child:Container(
        decoration:BoxDecoration(borderRadius:BorderRadius.circular(29),boxShadow:const [BoxShadow(color:Color(0x29233960),blurRadius:24,offset:Offset(0,6))]),
        child:ClipRRect(borderRadius:BorderRadius.circular(29),child:BackdropFilter(
          filter:ui.ImageFilter.blur(sigmaX:reduce?0:16,sigmaY:reduce?0:16),
          child:DecoratedBox(decoration:BoxDecoration(color:auroraNight(context)?const Color(0xf225354f):reduce?Colors.white:const Color(0xe8ffffff),border:Border.all(color:auroraNight(context)?const Color(0xff55718d):Colors.white),borderRadius:BorderRadius.circular(29)),child:child),
        )),
      ))));
  }
}
/// Compact editorial lesson banner: the large photograph no longer controls
/// the height of the dashboard. The only primary action remains the lesson.
class GlassLessonHero extends StatelessWidget{
  const GlassLessonHero({super.key,required this.image,required this.eyebrow,required this.title,required this.detail,required this.action,required this.onTap});
  final String image,eyebrow,title,detail,action;
  final VoidCallback onTap;
  @override Widget build(BuildContext context)=>Container(
    clipBehavior:Clip.antiAlias,
    decoration:BoxDecoration(borderRadius:BorderRadius.circular(24),
      gradient:const LinearGradient(begin:Alignment.topRight,end:Alignment.bottomLeft,colors:[Color(0xff38305e),Color(0xff202c49),Color(0xff173f49)]),
      border:Border.all(color:const Color(0xff7774a3)),
      boxShadow:const [BoxShadow(color:Color(0x40332e68),blurRadius:22,offset:Offset(0,9))]),
    child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Row(crossAxisAlignment:CrossAxisAlignment.center,children:[
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(eyebrow,style:const TextStyle(color:Color(0xffffc5a7),fontSize:12,fontWeight:FontWeight.w700)),
          const SizedBox(height:4),
          Text(title,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w800,fontSize:21,height:1.35)),
          const SizedBox(height:5),
          Text(detail,style:const TextStyle(color:Color(0xffe0e4f3),fontSize:12,height:1.45)),
        ])),
        const SizedBox(width:10),
        SizedBox(width:76,height:82,child:ClipRRect(borderRadius:BorderRadius.circular(17),
          child:Image.asset(image,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const ColoredBox(color:Color(0xff625c94),child:Icon(Icons.auto_stories,color:Colors.white,size:34))))),
      ]),
      const SizedBox(height:12),
      FilledButton.icon(onPressed:onTap,style:FilledButton.styleFrom(
        backgroundColor:const Color(0xffffbc9b),foregroundColor:const Color(0xff34243d),
        minimumSize:const Size.fromHeight(45),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(15))),
        icon:const Icon(Icons.play_arrow_rounded),label:Text(action)),
    ])),
  );
}
