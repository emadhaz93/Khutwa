part of 'main.dart';

// Original vector character, not a stock image or a screenshot.
// Short, finite entrance animation respects reduced-motion settings.
class LinaPortrait extends StatelessWidget{
  const LinaPortrait({super.key,this.mood='welcome',this.size=120});
  final String mood;final double size;
  @override Widget build(BuildContext context)=>Semantics(image:true,label:'لينا، مرشدتك التعليمية',child:TweenAnimationBuilder<double>(key:ValueKey(mood),tween:Tween(begin:0,end:1),duration:Duration(milliseconds:MediaQuery.of(context).disableAnimations?0:650),curve:Curves.easeOutBack,builder:(context,v,_)=>SizedBox(width:size,height:size,child:CustomPaint(painter:LinaPainter(mood,v.clamp(0.0,1.0).toDouble())))));
}
class LinaPainter extends CustomPainter{
  LinaPainter(this.mood,this.phase);final String mood;final double phase;
  @override void paint(Canvas c,Size s){
    c.save();c.scale(s.width/180,s.height/180);
    const skin=Color(0xffedb48e),skinLight=Color(0xffffd2ac),hair=Color(0xff342f4c),jacket=Color(0xff9e91ea),shirt=Color(0xffe0fa90);
    void oval(double x,double y,double w,double h,Color color)=>c.drawOval(Rect.fromLTWH(x,y,w,h),Paint()..color=color);
    void rr(double x,double y,double w,double h,double r,Color color)=>c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x,y,w,h),Radius.circular(r)),Paint()..color=color);
    void path(Path p,Color color)=>c.drawPath(p,Paint()..color=color);
    void line(double x,double y,double x2,double y2,Color color,double width)=>c.drawLine(Offset(x,y),Offset(x2,y2),Paint()..color=color..strokeWidth=width..strokeCap=StrokeCap.round);
    final halo=Rect.fromCircle(center:const Offset(90,90),radius:79);
    c.drawCircle(const Offset(90,90),79,Paint()..shader=const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xff4a4f78),Color(0xff282f4b)]).createShader(halo));
    c.drawCircle(const Offset(90,90),72,Paint()..color=const Color(0xff777b9e)..style=PaintingStyle.stroke..strokeWidth=1);
    for(final p in [const Offset(28,45),const Offset(145,25),const Offset(153,98)]){line(p.dx-4,p.dy,p.dx+4,p.dy,const Color(0xffd6f969),1.7);line(p.dx,p.dy-4,p.dx,p.dy+4,const Color(0xffd6f969),1.7);}
    c.save();c.translate(0,8*(1-phase));c.clipPath(Path()..addOval(halo));
    // Silhouette and soft shoulder shadows.
    oval(37,27,105,110,hair);
    path(Path()..moveTo(31,180)..quadraticBezierTo(34,126,65,120)..lineTo(113,120)..quadraticBezierTo(147,124,153,180)..close(),jacket);
    path(Path()..moveTo(68,119)..lineTo(112,119)..lineTo(121,180)..lineTo(60,180)..close(),shirt);
    path(Path()..moveTo(65,121)..lineTo(76,145)..lineTo(58,156)..lineTo(68,180)..lineTo(36,180)..quadraticBezierTo(38,138,65,121),const Color(0xffb8aafa));
    path(Path()..moveTo(114,122)..lineTo(103,145)..lineTo(124,158)..lineTo(117,180)..lineTo(151,180)..quadraticBezierTo(144,137,114,122),const Color(0xff8275cc));
    rr(75,102,29,33,12,skin);oval(76,108,27,10,const Color(0xffd99577));
    oval(49,77,17,24,skin);oval(116,77,16,24,skin);
    // Face and sweep of the hair.
    c.drawOval(const Rect.fromLTWH(56,39,68,84),Paint()..shader=const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[skinLight,skin]).createShader(const Rect.fromLTWH(56,39,68,84)));
    path(Path()..moveTo(50,83)..quadraticBezierTo(37,24,84,24)..quadraticBezierTo(136,16,135,75)..quadraticBezierTo(107,61,100,46)..quadraticBezierTo(82,73,55,82)..close(),hair);
    path(Path()..moveTo(53,54)..quadraticBezierTo(68,22,105,33)..quadraticBezierTo(82,31,59,69)..close(),const Color(0xff59516d));
    // Eyes, eyebrows and expression.
    line(65,77,78,75,hair,2.5);line(102,75,114,77,hair,2.5);
    if(mood=='success'){
      c.drawArc(const Rect.fromLTWH(66,80,13,12),3.14,3.14,false,Paint()..color=hair..style=PaintingStyle.stroke..strokeWidth=2.6..strokeCap=StrokeCap.round);
      c.drawArc(const Rect.fromLTWH(102,80,13,12),3.14,3.14,false,Paint()..color=hair..style=PaintingStyle.stroke..strokeWidth=2.6..strokeCap=StrokeCap.round);
    }else{
      oval(68,81,8,11,hair);oval(104,81,8,11,hair);oval(70,82,2.5,3,Colors.white);oval(106,82,2.5,3,Colors.white);
    }
    oval(61,94,12,5,const Color(0xffe89e93));oval(108,94,12,5,const Color(0xffe89e93));
    line(89,89,87,96,const Color(0xffc4876d),1.7);
    final smile=Path()..moveTo(78,102)..quadraticBezierTo(90,mood=='thinking'?104:118,103,102);
    c.drawPath(smile,Paint()..color=const Color(0xffa75b62)..style=PaintingStyle.stroke..strokeWidth=2.7..strokeCap=StrokeCap.round);
    oval(52,98,5,7,shirt);oval(122,98,5,7,shirt);
    // Headset and miniature brand badge.
    c.drawArc(const Rect.fromLTWH(48,32,86,85),3.2,2.95,false,Paint()..color=const Color(0xff9189c5)..strokeWidth=4..style=PaintingStyle.stroke);
    rr(46,70,9,23,5,const Color(0xffaaa0e6));rr(126,70,9,23,5,const Color(0xffaaa0e6));
    line(130,90,119,101,hair,2.4);oval(114,98,8,5,hair);
    rr(121,147,16,17,5,navy);rr(124,155,3,4,1,shirt);rr(128,152,3,4,1,shirt);rr(132,149,3,4,1,shirt);
    c.restore();c.restore();
  }
  @override bool shouldRepaint(covariant LinaPainter oldDelegate)=>oldDelegate.mood!=mood||oldDelegate.phase!=phase;
}

Scenario recommendedScenario(Learning l){
  final atLevel=scenarios.where((s)=>s.level==l.level).toList();
  final candidates=atLevel.isEmpty?scenarios:atLevel;
  const preferred={'work':['work','meeting','complaint'],'study':['course','seminar','debate','intro'],'travel':['travel','directions','hotel'],'exam':['intro','appointment','seminar','debate'],'daily':['order','bakery','shop','housing','repair']};
  final wanted=preferred[l.purpose]??preferred['daily']!;
  final matched=candidates.where((s)=>wanted.contains(s.id)).toList();
  final pool=matched.isEmpty?candidates:matched;
  return pool.firstWhere((s)=>(l.conversations[s.id]??0)<s.turns.length,orElse:()=>pool.first);
}
int learningXp(Learning l)=>l.completed.length*30+scenarios.where((s)=>(l.conversations[s.id]??0)>=s.turns.length).length*20+l.internationalScores.values.where((v)=>v==3).length*30+storyEpisodes.where((s)=>l.storyScores[s.id]==s.steps.length).length*20;
String coachMessage(Learning l){
  if(l.due().isNotEmpty)return 'في تمارين جاهزة للمراجعة. نثبّت اللي تعلمته قبل ما نكمل.';
  if(l.completed.isEmpty)return 'أنا لينا! سنبدأ من مستواك، ونتدرّب على موقف يناسب هدفك.';
  if(l.today>=l.goal)return 'رائع! حققت هدف الدروس اليوم. جرّب محادثة أو استرح.';
  return 'خطوة صغيرة اليوم تفرق بكرة. خلينا نكمّل الدرس التالي.';
}

class LinaCoachCard extends StatelessWidget{
  const LinaCoachCard({super.key,required this.l,required this.onOpen});final Learning l;final VoidCallback onOpen;
  @override Widget build(BuildContext context)=>Material(color:navy,borderRadius:BorderRadius.circular(26),child:InkWell(onTap:onOpen,borderRadius:BorderRadius.circular(26),child:Padding(padding:const EdgeInsets.all(14),child:Row(children:[
    LinaPortrait(size:114,mood:l.today>=l.goal?'success':'welcome'),const SizedBox(width:10),
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('LINA / GUIDE',textDirection:TextDirection.ltr,style:TextStyle(fontSize:10,letterSpacing:1.5,fontWeight:FontWeight.w700,color:gold)),const SizedBox(height:6),Text(coachMessage(l),style:const TextStyle(fontSize:14,height:1.55,fontWeight:FontWeight.w600,color:Colors.white)),const SizedBox(height:7),const Text('خطط جلستك مع لينا ←',style:TextStyle(fontSize:12,color:gold,fontWeight:FontWeight.bold))]))
  ]))));
}

class FirstSessionPage extends StatefulWidget{
  const FirstSessionPage({super.key,required this.l});final Learning l;
  @override State<FirstSessionPage> createState()=>_FirstSessionPageState();
}
class _FirstSessionPageState extends State<FirstSessionPage>{
  Learning get l=>widget.l;
  late final Unit unit=l.next;
  late final Scenario scene=recommendedScenario(l);
  bool lessonVisited=false,dialogueVisited=false,gameDone=false;
  bool get lessonDone=>lessonVisited;
  bool get dialogueDone=>dialogueVisited;
  int get done=> (lessonDone?1:0)+(dialogueDone?1:0)+(gameDone?1:0);
  Future<void> lesson()async{
    final result=await Navigator.push<bool>(context,MaterialPageRoute(builder:(_)=>BriefPage(l:l,unit:unit)));
    if(mounted&&result==true)setState(()=>lessonVisited=true);
  }
  Future<void> dialogue()async{
    final result=await Navigator.push<bool>(context,MaterialPageRoute(builder:(_)=>DialoguePage(l:l,scene:scene)));
    if(mounted&&result==true)setState(()=>dialogueVisited=true);
  }
  Future<void> game()async{
    final words=gameWords(l,l.level,seed:DateTime.now().millisecondsSinceEpoch,count:4);
    if(words.length<4){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('لا توجد كلمات كافية لهذه الجولة.')));return;}
    final result=await Navigator.push<bool>(context,MaterialPageRoute(builder:(_)=>WordMatchGame(words:words,sessionMode:true)));
    if(mounted&&result==true)setState(()=>gameDone=true);
  }
  Widget task(int n,String title,String sub,IconData icon,bool complete,VoidCallback tap)=>Padding(padding:const EdgeInsets.only(bottom:10),child:Material(color:Colors.white,borderRadius:BorderRadius.circular(20),child:InkWell(onTap:tap,borderRadius:BorderRadius.circular(20),child:Padding(padding:const EdgeInsets.all(14),child:Row(children:[
    CircleAvatar(radius:23,backgroundColor:complete?mint:const Color(0xffe8e5fb),child:Icon(complete?Icons.check_rounded:icon,color:navy)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[caption('المهمة $n'),heading(title),caption(sub)])),Icon(Icons.chevron_left,color:teal)
  ])))));
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('جلستك مع لينا')),body:ListView(padding:const EdgeInsets.all(18),children:[
    Container(padding:const EdgeInsets.all(17),decoration:BoxDecoration(color:navy,borderRadius:BorderRadius.circular(24)),child:Column(children:[
      LinaPortrait(size:154,mood:done==3?'success':'welcome'),
      Text(done==3?'أحسنت! أكملت المغامرة.':'خلينا نتعلم ونطبّق ونلعب!',textAlign:TextAlign.center,style:const TextStyle(color:Colors.white,fontSize:23,fontWeight:FontWeight.w800)),
      const SizedBox(height:7),Text('${l.level} · ${purposeText('ar',l.purpose)} · ${l.minutes} دقيقة هدفك اليومي',textAlign:TextAlign.center,style:const TextStyle(color:gold,fontSize:12)),
      const SizedBox(height:14),progress(done/3),const SizedBox(height:6),Text('$done / 3 مهام متقنة في هذه الجلسة',style:const TextStyle(color:Colors.white70))
    ])),
    const SizedBox(height:16),
    task(1,'تعلّم',unit.title,Icons.auto_stories_outlined,lessonDone,lesson),
    task(2,'طبّق في الحياة',scene.title,Icons.forum_outlined,dialogueDone,dialogue),
    task(3,'تحدّي الكلمات','اربط أربع كلمات بمعانيها',Icons.extension_rounded,gameDone,game),
    if(done==3)...[const SizedBox(height:6),glass(Column(children:[const Icon(Icons.workspace_premium_rounded,size:45,color:teal),heading('مغامرة مكتملة'),caption('خبرتك الكلية ${learningXp(l)} XP'),const SizedBox(height:10),fullButton('العودة للرئيسية',()=>Navigator.pop(context))]),color:mint)],
    const SizedBox(height:10),caption('تُحتسب المهمة بعد إتقان الدرس أو الحصول على جميع الردود الصحيحة، وإكمال لعبة الكلمات. نتائج الدرس والمحادثة تُحفظ؛ علامات مهام المغامرة مؤقتة لهذه الجلسة فقط.')
  ]));
}
class FeatureTile extends StatelessWidget{
  const FeatureTile({super.key,required this.title,required this.subtitle,required this.icon,required this.color,required this.onTap,this.artwork});
  final String title,subtitle;final IconData icon;final Color color;final VoidCallback onTap;final Widget? artwork;
  @override Widget build(BuildContext context)=>Material(color:color,borderRadius:BorderRadius.circular(22),child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(22),child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    SizedBox(height:76,width:double.infinity,child:artwork??Center(child:Icon(icon,size:48,color:navy))),
    Text(title,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:16,color:ink)),const SizedBox(height:3),caption(subtitle)
  ]))));
}

class WordGameIllustration extends CustomPainter{
  const WordGameIllustration();
  @override void paint(Canvas c,Size s){
    c.save();c.translate(s.width/2,s.height/2);
    final scale=(s.shortestSide/90).clamp(.0,1.2).toDouble();c.scale(scale);
    void card(double angle,double x,double y,Color color,Color mark,bool tick){
      c.save();c.translate(x,y);c.rotate(angle);
      final rect=RRect.fromRectAndRadius(const Rect.fromLTWH(-26,-34,52,68),const Radius.circular(11));
      c.drawRRect(rect.shift(const Offset(2,4)),Paint()..color=const Color(0x25392e70));
      c.drawRRect(rect,Paint()..color=color);
      c.drawRRect(rect.deflate(4),Paint()..color=mark.withValues(alpha:.4)..style=PaintingStyle.stroke..strokeWidth=1.2);
      if(tick){
        final p=Path()..moveTo(-11,0)..lineTo(-3,8)..lineTo(13,-10);
        c.drawPath(p,Paint()..color=mark..style=PaintingStyle.stroke..strokeWidth=4..strokeCap=StrokeCap.round..strokeJoin=StrokeJoin.round);
      }else{
        c.drawCircle(Offset.zero,12,Paint()..color=mark);
        c.drawCircle(Offset.zero,5,Paint()..color=color);
      }
      c.restore();
    }
    card(-.24,-19,1,const Color(0xff9186d8),Colors.white,false);
    card(.19,22,-1,const Color(0xffd6f969),navy,true);
    c.restore();
  }
  @override bool shouldRepaint(covariant WordGameIllustration oldDelegate)=>false;
}
