part of 'main.dart';

class Achievement {
 const Achievement(this.title,this.description,this.icon,this.current,this.target);
 final String title,description;final IconData icon;final int current,target;
 bool get earned=>current>=target;
}
List<Achievement> achievements(Learning l,{DateTime? now}){
 final mastered=l.completed.keys.where((id)=>l.byId(id)!=null).length;
 final conversations=scenarios.where((s)=>(l.conversations[s.id]??0)>=s.turns.length).length;
 final stories=storyEpisodes.where((s)=>l.storyScores[s.id]==s.steps.length).length;
 final exams=l.examScores.values.where((v)=>v>=15).length;
 final chapters=l.methodScores.values.where((v)=>v>=7).length;
 final weekly=weeklyLessonIds(l,now:now).length;
 return [
  Achievement('الخطوة الأولى','أتقن درسًا واحدًا',Icons.flag_rounded,mastered,1),
  Achievement('رحلة المعرفة','أتقن عشرة دروس مختلفة',Icons.menu_book_rounded,mastered,10),
  Achievement('بطل الأكاديمية','أتقن خمسين درسًا مختلفًا',Icons.school_rounded,mastered,50),
  Achievement('صوت واثق','أكمل ثلاث محادثات تدريبية بنتيجة كاملة',Icons.forum_rounded,conversations,3),
  Achievement('مستكشف القصص','حقق النتيجة الكاملة في ثلاث قصص مختلفة',Icons.auto_stories_rounded,stories,3),
  Achievement('نجمة الامتحان','حقق 15 من 18 في نموذجين مختلفين',Icons.fact_check_rounded,exams,2),
  Achievement('رائد منهاج خطوة','حقق 7 من 8 في امتحاني الفصلين',Icons.workspace_premium_rounded,chapters,2),
  Achievement('ساعي المدينة','أكمل مهمات التوصيل الثلاث المختلفة',Icons.local_shipping_outlined,l.deliveryBest.length,3),
  Achievement('تحدي الأسبوع','أتقن خمسة دروس مختلفة هذا الأسبوع',Icons.calendar_today_rounded,weekly,5),
 ];
}
class RewardsPage extends StatefulWidget{
 const RewardsPage({super.key,required this.l});final Learning l;
 @override State<RewardsPage> createState()=>_RewardsPageState();
}
class _RewardsPageState extends State<RewardsPage>{
 int filter=0;
 void detail(Achievement a,int i)=>showModalBottomSheet<void>(context:context,showDragHandle:true,builder:(context)=>SafeArea(child:SingleChildScrollView(padding:const EdgeInsets.fromLTRB(20,0,20,24),child:Column(children:[
  SizedBox(width:145,height:145,child:CustomPaint(painter:RebornMedalPainter(index:i,earned:a.earned))),
  const SizedBox(height:8),Text(a.title,style:const TextStyle(fontSize:24,fontWeight:FontWeight.w800,color:ink)),
  const SizedBox(height:8),Text(a.description,textAlign:TextAlign.center),
  const SizedBox(height:12),progress((a.current/a.target).clamp(0.0,1.0).toDouble()),
  const SizedBox(height:8),Text('${a.current.clamp(0,a.target)} / ${a.target}',style:const TextStyle(color:teal,fontWeight:FontWeight.w800)),
  const SizedBox(height:6),caption(a.earned?'تم اكتساب الوسام من نشاطك الفعلي.':'أكمل الهدف لتحصل على الوسام.'),
  const SizedBox(height:12),fullButton('إغلاق',()=>Navigator.pop(context)),
 ]))));
 @override Widget build(BuildContext context){
  final items=achievements(widget.l),earned=items.where((a)=>a.earned).length;
  final visible=items.asMap().entries.where((e)=>filter==0||(filter==1?e.value.earned:!e.value.earned)).toList();
  return Scaffold(appBar:AppBar(title:const Text('إنجازاتي وأوسمتي')),body:ListView(padding:const EdgeInsets.all(16),children:[
   const RebornSectionTitle(index:'06',label:'COLLECTION',title:'كل خطوة إنجاز',subtitle:'مجموعة أوسمة تتشكل من رحلتك الحقيقية.'),
   const SizedBox(height:14),Row(children:[
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     const Text('أوسمتك',style:TextStyle(color:muted,fontSize:12)),
     Text('$earned / ${items.length}',textDirection:TextDirection.ltr,style:const TextStyle(fontFamily:'NotoSans',fontSize:38,color:ink,fontWeight:FontWeight.w800)),
     caption('${learningXp(widget.l)} XP'),
    ])),
    SizedBox(width:95,height:95,child:CustomPaint(painter:RebornMedalPainter(index:0,earned:earned>0))),
   ]),
   progress(earned/items.length),const SizedBox(height:14),
   Wrap(spacing:7,runSpacing:7,children:[
    for(final e in ['الكل','المكتسبة','قيد التقدم'].asMap().entries)
     ChoiceChip(label:Text(e.value),selected:filter==e.key,onSelected:(_)=>setState(()=>filter=e.key)),
   ]),
   const SizedBox(height:12),
   if(visible.isEmpty)panel(const Text('لا توجد أوسمة في هذا التصنيف حاليًا.')),
   LayoutBuilder(builder:(context,c){
    final columns=c.maxWidth>=480?3:2;
    return Wrap(spacing:8,runSpacing:8,children:[
     for(final e in visible)SizedBox(width:(c.maxWidth-(columns-1)*8)/columns,child:Material(
      color:Colors.white,borderRadius:BorderRadius.circular(18),clipBehavior:Clip.antiAlias,
      child:InkWell(onTap:()=>detail(e.value,e.key),child:Padding(padding:const EdgeInsets.all(10),child:Column(children:[
       SizedBox(width:83,height:83,child:CustomPaint(painter:RebornMedalPainter(index:e.key,earned:e.value.earned))),
       const SizedBox(height:6),Text(e.value.title,textAlign:TextAlign.center,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:14,color:ink)),
       const SizedBox(height:5),Text(e.value.earned?'تم الإنجاز':'${e.value.current.clamp(0,e.value.target)} / ${e.value.target}',style:TextStyle(fontSize:12,color:e.value.earned?teal:muted)),
      ]))),
     )),
    ]);
   }),
   const SizedBox(height:14),caption('الأوسمة مشتقة من نشاطك الفعلي. وسام الأسبوع يعاد احتسابه كل أسبوع. لا قيمة نقدية أو شراء للأوسمة.'),
  ]));
 }
}
class RebornMedalPainter extends CustomPainter{
 const RebornMedalPainter({required this.index,required this.earned});final int index;final bool earned;
 @override void paint(Canvas c,Size s){
  c.save();final k=math.min(s.width,s.height)/100;c.translate((s.width-100*k)/2,(s.height-100*k)/2);c.scale(k,k);
  final tone=earned?const Color(0xff176358):const Color(0xff7c8581);
  final light=earned?gold:const Color(0xffd7dcd9);
  final shadow=earned?const Color(0xffa87c39):const Color(0xff9da7a2);
  final center=const Offset(50,43);
  void polygon(List<Offset> points,Color color){final p=Path()..moveTo(points.first.dx,points.first.dy);for(final q in points.skip(1)){p.lineTo(q.dx,q.dy);}p.close();c.drawPath(p,Paint()..color=color);}
  polygon(const [Offset(24,62),Offset(12,94),Offset(32,85),Offset(44,96),Offset(51,68)],tone);
  polygon(const [Offset(76,62),Offset(88,94),Offset(68,85),Offset(56,96),Offset(49,68)],tone);
  final ring=Path();
  for(int n=0;n<12;n++){
   final angle=(n*math.pi/6)-math.pi/2;
   final radius=n.isEven?39.0:35.0;
   final p=center+Offset(math.cos(angle)*radius,math.sin(angle)*radius);
   if(n==0){ring.moveTo(p.dx,p.dy);}else{ring.lineTo(p.dx,p.dy);}
  }ring.close();
  c.save();c.translate(0,3);c.drawPath(ring,Paint()..color=shadow);c.restore();
  c.drawPath(ring,Paint()..shader=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[light,shadow,light]).createShader(const Rect.fromLTWH(10,4,80,78)));
  c.drawCircle(center,28,Paint()..color=earned?navy:const Color(0xffeef0ed));
  c.drawCircle(center,25,Paint()..color=shadow..style=PaintingStyle.stroke..strokeWidth=.9);
  final p=Paint()..color=earned?light:tone..style=PaintingStyle.stroke..strokeWidth=2.8..strokeCap=StrokeCap.round..strokeJoin=StrokeJoin.round;
  switch(index%3){
   case 0:
    c.drawPath(Path()..moveTo(33,49)..lineTo(44,36)..lineTo(51,44)..lineTo(66,29),p);c.drawCircle(const Offset(66,29),3,Paint()..color=p.color);break;
   case 1:
    for(int n=0;n<3;n++){c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(31+n*12.0,32+n*3.0,9,20-n*2.0),const Radius.circular(3)),p);}break;
   default:
    c.drawCircle(center,13,p);c.drawPath(Path()..moveTo(38,43)..lineTo(47,52)..lineTo(63,33),p);
  }
  if(!earned)c.drawCircle(const Offset(72,67),5,Paint()..color=tone);
  c.restore();
 }
 @override bool shouldRepaint(covariant RebornMedalPainter old)=>old.index!=index||old.earned!=earned;
}
