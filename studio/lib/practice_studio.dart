part of 'main.dart';

// Purpose-built practice surfaces. Original vector illustrations; all actions
// open existing working exercises, no speculative activity or fake statistics.
class PracticeStudioHeader extends StatelessWidget{
 const PracticeStudioHeader({super.key,required this.level});final String level;
 @override Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
  Row(children:[const RebornWordmark(),const Spacer(),Text('STUDIO / $level',textDirection:TextDirection.ltr,style:const TextStyle(fontFamily:'NotoSans',fontSize:11,letterSpacing:1.4,color:teal,fontWeight:FontWeight.w800))]),
  const SizedBox(height:10),
  const Text('مختبر المهارات',style:TextStyle(fontSize:32,height:1.3,fontWeight:FontWeight.w800,color:ink)),
  const Text('اختر كيف تريد أن تستخدم اللغة اليوم.',style:TextStyle(color:muted,fontSize:13,height:1.5)),
 ]);
}
class PracticeConversationStage extends StatelessWidget{
 const PracticeConversationStage({super.key,required this.onDialogue,required this.onShadow,required this.onPronounce,required this.onMedia});
 final VoidCallback onDialogue,onShadow,onPronounce,onMedia;
 @override Widget build(BuildContext context)=>ClipRRect(borderRadius:BorderRadius.circular(26),child:ColoredBox(color:const Color(0xff202c46),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
  Material(color:Colors.transparent,child:InkWell(onTap:onDialogue,child:Padding(padding:const EdgeInsets.fromLTRB(15,13,15,10),child:Row(children:[
   Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    const Text('01 / SPEAK',textDirection:TextDirection.ltr,style:TextStyle(color:Color(0xffc8baff),fontSize:10,letterSpacing:1.3,fontWeight:FontWeight.w800)),
    const SizedBox(height:7),
    const Text('المحادثات',style:TextStyle(color:Colors.white,fontSize:25,fontWeight:FontWeight.w800)),
    const SizedBox(height:5),const Text('تكلّم في موقف من الحياة',style:TextStyle(color:Colors.white70,fontSize:12,height:1.5)),
    const SizedBox(height:12),const Row(children:[Icon(Icons.play_circle_fill_rounded,color:Color(0xffd2c3ff),size:23),SizedBox(width:6),Flexible(child:Text('ابدأ الحوار',style:TextStyle(color:Color(0xffd2c3ff),fontSize:12,fontWeight:FontWeight.w800)))]),
   ])),
   const SizedBox(width:6),const SizedBox(width:118,height:132,child:CustomPaint(painter:PracticeScenePainter(city:false))),
  ])))),
  const Divider(height:1,color:Color(0xff49536c)),
  Padding(padding:const EdgeInsets.symmetric(horizontal:6),child:Row(children:[
   Expanded(child:PracticeStageAction(label:'Shadowing',icon:Icons.graphic_eq_rounded,onTap:onShadow)),
   const SizedBox(height:38,child:VerticalDivider(width:1,color:Color(0xff49536c))),
   Expanded(child:PracticeStageAction(label:'مختبر النطق',icon:Icons.mic_none_rounded,onTap:onPronounce)),
   const SizedBox(height:38,child:VerticalDivider(width:1,color:Color(0xff49536c))),
   Expanded(child:PracticeStageAction(label:'بودكاست وفيديو',icon:Icons.headphones_rounded,onTap:onMedia)),
  ])),
 ])));
}
class PracticeStageAction extends StatelessWidget{
 const PracticeStageAction({super.key,required this.label,required this.icon,required this.onTap});
 final String label;final IconData icon;final VoidCallback onTap;
 @override Widget build(BuildContext context)=>Material(color:Colors.transparent,child:InkWell(onTap:onTap,child:Padding(padding:const EdgeInsets.symmetric(horizontal:3,vertical:11),child:Column(children:[
  Icon(icon,color:const Color(0xffd2c3ff),size:23),const SizedBox(height:5),
  Text(label,textAlign:TextAlign.center,style:const TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.w700,height:1.25)),
 ]))));
}
class PracticeLedger extends StatelessWidget{
 const PracticeLedger({super.key,required this.due,required this.challenge,required this.onReview,required this.onDaily,required this.onExam,required this.onSkills});
 final int due;final int? challenge;final VoidCallback onReview,onDaily,onExam,onSkills;
 @override Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
  const Text('02 / FOCUS',textDirection:TextDirection.ltr,style:TextStyle(color:teal,fontSize:10,letterSpacing:1.3,fontWeight:FontWeight.w800)),
  const SizedBox(height:4),const Text('وقت التركيز',style:TextStyle(fontSize:22,fontWeight:FontWeight.w800,color:ink)),
  const SizedBox(height:8),
  Material(color:const Color(0xfff4ebd9),borderRadius:BorderRadius.circular(18),child:InkWell(onTap:onReview,borderRadius:BorderRadius.circular(18),child:Padding(padding:const EdgeInsets.all(13),child:Row(children:[
   Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('المراجعة',style:TextStyle(fontSize:17,fontWeight:FontWeight.w800,color:ink)),caption(due==0?'لا مراجعات مستحقة الآن':'تمارين مستحقة من سجلّك')])),
   Text('$due',textDirection:TextDirection.ltr,style:const TextStyle(fontFamily:'NotoSans',fontSize:31,fontWeight:FontWeight.w800,color:ink)),const SizedBox(width:10),const Icon(Icons.arrow_back_rounded,color:ink),
  ])))),
  PracticeUtilityRow(title:'تحدي اليوم',subtitle:challenge==null?'خمس أسئلة للتدريب':'نتيجتك: $challenge / 5',icon:Icons.bolt_rounded,onTap:onDaily),
  PracticeUtilityRow(title:'الامتحانات',subtitle:'نماذج حسب المستوى',icon:Icons.fact_check_outlined,onTap:onExam),
  PracticeUtilityRow(title:'مركز المهارات',subtitle:'القراءة والكتابة',icon:Icons.edit_note_rounded,onTap:onSkills),
 ]);
}
class PracticeUtilityRow extends StatelessWidget{
 const PracticeUtilityRow({super.key,required this.title,required this.subtitle,required this.icon,required this.onTap});
 final String title,subtitle;final IconData icon;final VoidCallback onTap;
 @override Widget build(BuildContext context)=>Column(children:[
  Material(color:Colors.transparent,child:InkWell(onTap:onTap,child:Padding(padding:const EdgeInsets.symmetric(vertical:10,horizontal:3),child:Row(children:[
   Icon(icon,color:teal,size:24),const SizedBox(width:12),
   Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(color:ink,fontSize:15,fontWeight:FontWeight.w800)),caption(subtitle)])),
   const Icon(Icons.chevron_left_rounded,color:muted,size:20),
  ])))),
  const Divider(height:1,color:line),
 ]);
}
class PracticeAdventureStage extends StatelessWidget{
 const PracticeAdventureStage({super.key,required this.completed,required this.onCity,required this.onDelivery});
 final int completed;final VoidCallback onCity,onDelivery;
 @override Widget build(BuildContext context)=>ClipRRect(borderRadius:BorderRadius.circular(24),child:ColoredBox(color:const Color(0xffdce9d9),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
  Material(color:Colors.transparent,child:InkWell(onTap:onCity,child:Padding(padding:const EdgeInsets.all(14),child:Row(children:[
   Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    const Text('03 / EXPLORE',textDirection:TextDirection.ltr,style:TextStyle(color:teal,fontSize:10,letterSpacing:1.3,fontWeight:FontWeight.w800)),
    const SizedBox(height:6),const Text('عالم خطوة',style:TextStyle(fontSize:24,fontWeight:FontWeight.w800,color:ink)),
    const SizedBox(height:4),const Text('اكتشف المدينة عبر مواقف لغوية',style:TextStyle(fontSize:12,color:muted,height:1.5)),
    const SizedBox(height:9),const Text('ادخل المدينة ←',style:TextStyle(color:teal,fontSize:12,fontWeight:FontWeight.w800)),
   ])),
   const SizedBox(width:6),const SizedBox(width:126,height:126,child:CustomPaint(painter:PracticeScenePainter(city:true))),
  ])))),
  Material(color:const Color(0xffc6dbc6),child:InkWell(onTap:onDelivery,child:Padding(padding:const EdgeInsets.all(13),child:Row(children:[
   const Icon(Icons.local_shipping_outlined,color:teal),const SizedBox(width:9),const Expanded(child:Text('مهمة التوصيل',style:TextStyle(color:ink,fontWeight:FontWeight.w800))),Text('$completed / ${deliveryMissions.length}',textDirection:TextDirection.ltr,style:const TextStyle(color:teal,fontWeight:FontWeight.w800)),const SizedBox(width:8),const Icon(Icons.chevron_left_rounded,color:teal),
  ])))),
 ])));
}
class PracticeScenePainter extends CustomPainter{
 const PracticeScenePainter({required this.city});final bool city;
 @override void paint(Canvas c,Size s){
  c.save();final k=math.min(s.width,s.height)/140;c.translate((s.width-k*140)/2,(s.height-k*140)/2);c.scale(k,k);
  void shape(List<Offset> points,Color color){final p=Path()..moveTo(points.first.dx,points.first.dy);for(final v in points.skip(1)){p.lineTo(v.dx,v.dy);}p.close();c.drawPath(p,Paint()..color=color);}
  void rounded(double x,double y,double w,double h,double r,Color color){c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x,y,w,h),Radius.circular(r)),Paint()..color=color);}
  if(city){
   shape(const [Offset(4,79),Offset(72,43),Offset(138,76),Offset(72,119)],const Color(0xff9cb69d));
   shape(const [Offset(4,79),Offset(72,119),Offset(72,130),Offset(4,90)],const Color(0xff6f8d78));
   shape(const [Offset(72,119),Offset(138,76),Offset(138,87),Offset(72,130)],const Color(0xff486e62));
   shape(const [Offset(25,68),Offset(87,105),Offset(106,94),Offset(43,58)],const Color(0xff527673));
   shape(const [Offset(51,105),Offset(118,67),Offset(103,59),Offset(35,96)],const Color(0xff527673));
   void building(double x,double y,double h,Color wall,Color roof){
    shape([Offset(x,y),Offset(x+20,y+11),Offset(x+20,y+11-h),Offset(x,y-h)],wall);
    shape([Offset(x+20,y+11),Offset(x+38,y),Offset(x+38,y-h),Offset(x+20,y+11-h)],Color.lerp(wall,Colors.black,.23)!);
    shape([Offset(x,y-h),Offset(x+18,y-11-h),Offset(x+38,y-h),Offset(x+20,y+11-h)],roof);
    for(int n=0;n<2;n++){rounded(x+4,y-h+7+n*10,6,5,1,const Color(0xffe5f0d2));}
   }
   building(17,74,30,const Color(0xffbc8059),const Color(0xfff4cb9b));
   building(79,68,44,const Color(0xff487d79),const Color(0xffb9dec9));
   building(68,99,27,const Color(0xffb7a068),const Color(0xffffe0a5));
   for(final o in [const Offset(17,95),const Offset(114,91),const Offset(52,60)]){c.drawOval(Rect.fromCenter(center:o,width:11,height:6),Paint()..color=const Color(0xff668e70));c.drawCircle(o.translate(0,-6),6,Paint()..color=const Color(0xff477e60));}
  }else{
   c.drawCircle(const Offset(70,70),62,Paint()..color=const Color(0xff303c59));
   c.drawCircle(const Offset(70,70),48,Paint()..color=const Color(0xff46516e)..style=PaintingStyle.stroke..strokeWidth=1);
   rounded(9,16,85,54,17,const Color(0xffc8baff));
   shape(const [Offset(23,64),Offset(23,78),Offset(42,64)],const Color(0xffc8baff));
   rounded(24,30,47,5,2,const Color(0xff443d66));rounded(24,41,55,5,2,const Color(0xff443d66));rounded(24,52,31,4,2,const Color(0xff443d66));
   rounded(51,75,80,43,15,const Color(0xffefce87));
   shape(const [Offset(102,112),Offset(117,126),Offset(117,110)],const Color(0xffefce87));
   for(int i=0;i<7;i++){final h=8+14*math.sin((i+1)*1.4).abs();rounded(62+i*8.5,96-h/2,4,h,2,const Color(0xff574b3e));}
   c.drawCircle(const Offset(116,22),5,Paint()..color=const Color(0xffefce87));c.drawCircle(const Offset(17,113),3,Paint()..color=const Color(0xffc8baff));
  }
  c.restore();
 }
 @override bool shouldRepaint(covariant PracticeScenePainter oldDelegate)=>oldDelegate.city!=city;
}
