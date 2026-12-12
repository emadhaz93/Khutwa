part of 'main.dart';

class SpaceNavIcon extends StatelessWidget{
 const SpaceNavIcon(this.index,{super.key,this.active=false});
 final int index;final bool active;
 @override Widget build(BuildContext context)=>CustomPaint(size:const Size(26,26),painter:SpaceIconPainter(index,active?teal:muted));
}
class SpaceIconPainter extends CustomPainter{
 const SpaceIconPainter(this.index,this.color);final int index;final Color color;
 @override void paint(Canvas canvas,Size size){
  canvas.save();canvas.scale(size.width/26,size.height/26);
  final p=Paint()..color=color..style=PaintingStyle.stroke..strokeWidth=1.9..strokeCap=StrokeCap.round..strokeJoin=StrokeJoin.round;
  void path(List<Offset> a,{bool close=false}){final q=Path()..moveTo(a.first.dx,a.first.dy);for(final v in a.skip(1)){q.lineTo(v.dx,v.dy);}if(close)q.close();canvas.drawPath(q,p);}
  void circle(double x,double y,double r)=>canvas.drawCircle(Offset(x,y),r,p);
  switch(index){
   case 0: path(const [Offset(3,12),Offset(13,3),Offset(23,12),Offset(21,12),Offset(21,23),Offset(5,23),Offset(5,12)],close:true);path(const [Offset(10,23),Offset(10,16),Offset(16,16),Offset(16,23)]);break;
   case 1: path(const [Offset(3,5),Offset(10,5),Offset(13,8),Offset(16,5),Offset(23,5),Offset(23,21),Offset(16,21),Offset(13,23),Offset(10,21),Offset(3,21)],close:true);path(const [Offset(13,8),Offset(13,23)]);break;
   case 2: path(const [Offset(14,2),Offset(5,15),Offset(12,15),Offset(11,24),Offset(21,10),Offset(14,10)],close:true);break;
   case 3: circle(10,8,4);circle(20,10,3);canvas.drawArc(const Rect.fromLTWH(2,13,16,14),3.2,3.0,false,p);canvas.drawArc(const Rect.fromLTWH(15,15,10,11),3.8,2.4,false,p);break;
   default: circle(13,8,4.5);canvas.drawArc(const Rect.fromLTWH(4,14,18,15),3.15,3.1,false,p);
  }
  canvas.restore();
 }
 @override bool shouldRepaint(covariant SpaceIconPainter oldDelegate)=>oldDelegate.index!=index||oldDelegate.color!=color;
}
class SpaceBanner extends StatelessWidget{
 const SpaceBanner({super.key,required this.kicker,required this.title,required this.subtitle,required this.symbol});
 final String kicker,title,subtitle;final int symbol;
 @override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(borderRadius:BorderRadius.circular(28),gradient:const LinearGradient(colors:[Color(0xff102f36),Color(0xff22594e)])),child:Row(children:[
  Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Text(kicker,textDirection:TextDirection.ltr,style:const TextStyle(color:gold,letterSpacing:2,fontSize:11,fontWeight:FontWeight.w800)),
   const SizedBox(height:6),Text(title,style:const TextStyle(color:Colors.white,fontSize:27,height:1.35,fontWeight:FontWeight.w800)),
   const SizedBox(height:8),Text(subtitle,style:const TextStyle(color:Color(0xffd8e8df),fontSize:14,height:1.6)),
  ])),const SizedBox(width:12),
  Container(width:66,height:66,decoration:BoxDecoration(color:Colors.white.withValues(alpha:.09),borderRadius:BorderRadius.circular(22)),alignment:Alignment.center,child:CustomPaint(size:const Size(40,40),painter:SpaceIconPainter(symbol,gold))),
 ]));
}
class SpaceTilePair extends StatelessWidget{
 const SpaceTilePair({super.key,required this.first,required this.second});final Widget first,second;
 @override Widget build(BuildContext context)=>LayoutBuilder(builder:(context,c)=>c.maxWidth<280||MediaQuery.textScalerOf(context).scale(14)>21?Column(children:[first,const SizedBox(height:8),second]):Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Expanded(child:first),const SizedBox(width:9),Expanded(child:second)]));
}
class SpaceTile extends StatelessWidget{
 const SpaceTile({super.key,required this.icon,required this.title,required this.subtitle,required this.tone,required this.onTap});
 final IconData icon;final String title,subtitle;final int tone;final VoidCallback onTap;
 @override Widget build(BuildContext context){
  const colors=[Color(0xffdcefe5),Color(0xffffe9d3),Color(0xffeae4ff),Color(0xffdcebf9)];
  const accents=[Color(0xff20634d),Color(0xff8c4b24),Color(0xff6550a1),Color(0xff285c8a)];
  return Material(color:colors[tone],borderRadius:BorderRadius.circular(21),child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(21),child:Container(
   constraints:const BoxConstraints(minHeight:132),padding:const EdgeInsets.all(13),
   child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(children:[Container(width:40,height:40,decoration:BoxDecoration(color:Colors.white.withValues(alpha:.65),borderRadius:BorderRadius.circular(14)),child:Icon(icon,color:accents[tone],size:23)),const Spacer(),Icon(Icons.arrow_outward_rounded,size:17,color:accents[tone])]),
    const SizedBox(height:9),Text(title,style:const TextStyle(color:ink,fontSize:15,fontWeight:FontWeight.w800,height:1.4)),const SizedBox(height:3),Text(subtitle,style:TextStyle(color:accents[tone],fontSize:12,height:1.4)),
   ]),
  )));
 }
}
class PendingCommunityRow extends StatelessWidget{
 const PendingCommunityRow({super.key,required this.icon,required this.title,required this.detail});
 final IconData icon;final String title,detail;
 @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.all(13),child:Row(children:[
  Icon(icon,color:muted,size:24),const SizedBox(width:10),
  Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontWeight:FontWeight.w700,color:ink)),caption(detail)])),
  const SizedBox(width:8),const Text('غير متاح',style:TextStyle(color:muted,fontSize:11)),
 ]));
}

class AppointmentMission{
 const AppointmentMission(this.prompt,this.translation,this.slots,this.answer,this.why);
 final String prompt,translation,why;final List<String> slots;final int answer;
}
const appointmentMissions=[
 AppointmentMission('Am Montag arbeite ich bis 14 Uhr. Der Kurs beginnt um 16 Uhr. Wann habe ich Zeit?','أعمل يوم الاثنين حتى الثانية، وتبدأ الدورة الساعة الرابعة. متى لدي وقت؟',['Montag · 13:00','Montag · 15:00','Montag · 16:30'],1,'الساعة الثالثة بين نهاية العمل وبداية الدورة.'),
 AppointmentMission('Am Dienstag bin ich frei. Die Praxis ist von 9 bis 12 Uhr geöffnet.','الثلاثاء أنا متفرغ. العيادة مفتوحة من التاسعة حتى الثانية عشرة.',['Dienstag · 08:30','Dienstag · 11:00','Dienstag · 13:00'],1,'الساعة الحادية عشرة ضمن ساعات عمل العيادة.'),
 AppointmentMission('Der Zug fährt um 18 Uhr. Ich muss spätestens 20 Minuten vorher am Bahnhof sein.','يغادر القطار الساعة السادسة مساءً. يجب أن أصل المحطة قبلها بعشرين دقيقة على الأقل.',['17:30','17:50','18:05'],0,'الساعة 17:30 تمنحك ثلاثين دقيقة قبل المغادرة.'),
];
class AppointmentGame extends StatefulWidget{
 const AppointmentGame({super.key});
 @override State<AppointmentGame> createState()=>_AppointmentGameState();
}
class _AppointmentGameState extends State<AppointmentGame>{
 int at=0,score=0;int? selected;bool checked=false,showTranslation=false,finished=false;
 void verify(){if(selected==null||checked)return;setState((){checked=true;if(selected==appointmentMissions[at].answer)score++;});}
 void next(){if(!checked)return;setState((){if(at==appointmentMissions.length-1){finished=true;}else{at++;selected=null;checked=false;showTranslation=false;}});}
 @override Widget build(BuildContext context){
  final mission=appointmentMissions[at];
  return Scaffold(appBar:AppBar(title:const Text('مهمة المواعيد')),body:ListView(padding:const EdgeInsets.all(16),children:[
   if(finished)...[
    const SpaceBanner(kicker:'MISSION COMPLETE',title:'أنهيت مهمة المواعيد',subtitle:'تدرّبت على فهم الوقت واتخاذ القرار.',symbol:2),
    const SizedBox(height:16),heading('نتيجتك: $score / ${appointmentMissions.length}'),const SizedBox(height:8),caption('تدريب إضافي، لا يغيّر نتيجة الدروس أو مستواك.'),
    const SizedBox(height:12),fullButton('العب من جديد',()=>setState((){at=0;score=0;selected=null;checked=false;showTranslation=false;finished=false;})),
   ]else...[
    const SpaceBanner(kicker:'TIME MISSION',title:'اختر الموعد المناسب',subtitle:'اقرأ أو استمع للموقف ثم قرر.',symbol:2),
    const SizedBox(height:12),caption('المهمة ${at+1} / ${appointmentMissions.length}'),progress((at+1)/appointmentMissions.length),const SizedBox(height:10),
    panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     german(mission.prompt,size:19),TextButton.icon(onPressed:()=>speak(context,mission.prompt),icon:const Icon(Icons.volume_up_rounded),label:const Text('استمع')),
     TextButton(onPressed:()=>setState(()=>showTranslation=!showTranslation),child:Text(showTranslation?'إخفاء الترجمة':'إظهار الترجمة')),
     if(showTranslation)Text(mission.translation),
    ])),const SizedBox(height:12),
    for(int i=0;i<mission.slots.length;i++)Padding(padding:const EdgeInsets.only(bottom:8),child:LessonAnswerOption(value:mission.slots[i],selected:selected==i,checked:checked,correct:mission.answer==i,onTap:checked?null:()=>setState(()=>selected=i))),
    if(checked)...[panel(Text(mission.why),color:selected==mission.answer?mint:const Color(0xffffeee4)),const SizedBox(height:10)],
    fullButton(checked?'التالي':'تحقق من الموعد',checked?next:selected==null?null:verify),
   ],
  ]));
 }
}
