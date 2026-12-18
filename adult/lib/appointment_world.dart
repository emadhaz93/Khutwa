part of 'main.dart';

// Original chapter 02 transfer game. The timetable is fictional.
class MeetingSlot {
 const MeetingSlot(this.day,this.hour,this.open,this.free);
 final int day,hour;final bool open,free;
 bool get valid=>open&&free;
}
const meetingDays=['Montag','Dienstag','Mittwoch'];
const meetingHours=[14,15,16];
const meetingSlots=[
 MeetingSlot(0,14,true,false),MeetingSlot(0,15,true,false),MeetingSlot(0,16,false,true),
 MeetingSlot(1,14,true,false),MeetingSlot(1,15,true,true),MeetingSlot(1,16,true,false),
 MeetingSlot(2,14,false,true),MeetingSlot(2,15,false,true),MeetingSlot(2,16,false,true),
];
String slotLabel(MeetingSlot slot)=>'am ${meetingDays[slot.day]} um ${slot.hour} Uhr';
bool validClock(int hour,int minute)=>hour==15&&minute==30;
bool validMessage(String reply)=>['Wir treffen uns um halb vier.','Wir treffen uns um 15:30 Uhr.','Wir treffen uns um fünfzehn Uhr dreißig.','Um halb vier treffen wir uns.'].any((s)=>DialogueStep.normalize(s)==DialogueStep.normalize(reply));
class AppointmentPortal extends StatelessWidget{
 const AppointmentPortal({super.key,required this.store});final Progress store;
 @override Widget build(BuildContext context)=>Material(color:const Color(0xff33394d),borderRadius:BorderRadius.circular(23),child:InkWell(key:const ValueKey('appointment-portal'),borderRadius:BorderRadius.circular(23),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AppointmentWorld(store:store))),child:Padding(padding:const EdgeInsets.all(15),child:Row(children:[
  const SizedBox(width:65,height:65,child:CustomPaint(painter:MeetingClock(3,30))),
  const SizedBox(width:13),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[over('KHUTWA / WORLD 02'),gap(6),title('موعد في المكتبة',size:19),small(store.appointmentBest==null?'لعبة الوقت والجدول والرسالة':'أفضل نتيجة: ${store.appointmentBest} / 3')])),const Icon(Icons.chevron_left,color:accent),
 ]))));
}
class AppointmentWorld extends StatefulWidget{
 const AppointmentWorld({super.key,required this.store});final Progress store;
 @override State<AppointmentWorld> createState()=>_AppointmentWorldState();
}
class _AppointmentWorldState extends State<AppointmentWorld> with WidgetsBindingObserver{
 final tts=FlutterTts(),message=TextEditingController();final results=<bool>[];
 int at=0,hour=14,minute=0,epoch=0;MeetingSlot? chosen;bool checked=false,hint=false,playing=false,saving=false,done=false;String error='';
 int get score=>results.where((v)=>v).length;
 bool get correct=>at==0?chosen?.valid==true:at==1?validClock(hour,minute):validMessage(message.text);
 bool get ready=>at==0?chosen!=null:at==1?true:message.text.trim().isNotEmpty;
 @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);}
 Future<void> stop()async{try{await tts.stop().timeout(const Duration(seconds:2));}catch(_){}}
 @override void didChangeAppLifecycleState(AppLifecycleState state){if(state==AppLifecycleState.paused||state==AppLifecycleState.hidden||state==AppLifecycleState.detached){epoch++;stop();if(mounted)setState(()=>playing=false);}}
 Future<void> listen()async{
  if(playing||checked)return;final token=++epoch;setState(()=>playing=true);
  try{await stop();if(!mounted||token!=epoch)return;await tts.setLanguage('de-DE').timeout(const Duration(seconds:3));if(!mounted||token!=epoch)return;await tts.setSpeechRate(.42).timeout(const Duration(seconds:3));if(!mounted||token!=epoch)return;await tts.awaitSpeakCompletion(true).timeout(const Duration(seconds:3));if(!mounted||token!=epoch)return;await tts.speak('Ich komme etwas später. Treffen wir uns um halb vier?').timeout(const Duration(seconds:30));}
  catch(_){if(mounted&&token==epoch)setState(()=>error='الصوت غير متاح. يمكنك استخدام المساعدة النصية.');}
  finally{if(mounted&&token==epoch)setState(()=>playing=false);}
 }
 void check(){if(!ready||checked||playing)return;FocusScope.of(context).unfocus();setState((){results.add(correct&&!hint);checked=true;});}
 Future<void> advance()async{
  if(!checked||saving||playing)return;epoch++;stop();
  if(at<2){setState((){at++;checked=false;hint=false;error='';});return;}
  setState(()=>saving=true);try{await widget.store.saveAppointment(score);if(mounted)setState(()=>done=true);}catch(_){if(mounted)setState(()=>error='تعذر الحفظ. حاول مجددًا.');}finally{if(mounted)setState(()=>saving=false);}
 }
 @override void dispose(){WidgetsBinding.instance.removeObserver(this);epoch++;stop();message.dispose();super.dispose();}
 Widget table(){
  const ink=Color(0xffe7e5dc);
  return Container(padding:const EdgeInsets.all(11),decoration:BoxDecoration(color:surface,borderRadius:BorderRadius.circular(20)),child:Column(children:[
   Row(children:[const SizedBox(width:44),for(final day in meetingDays)Expanded(child:Text(day,textAlign:TextAlign.center,textDirection:TextDirection.ltr,style:const TextStyle(fontFamily:'NotoSans',fontSize:11,color:ink,fontWeight:FontWeight.w700)))]),gap(8),
   for(final time in meetingHours)Padding(padding:const EdgeInsets.only(bottom:7),child:Row(children:[
    SizedBox(width:44,child:Text('$time:00',textDirection:TextDirection.ltr,style:const TextStyle(fontFamily:'NotoSans',fontSize:11,color:subdued))),
    for(int day=0;day<meetingDays.length;day++)Expanded(child:Padding(padding:const EdgeInsets.symmetric(horizontal:3),child:slot(meetingSlots.firstWhere((s)=>s.day==day&&s.hour==time)))),
   ])),
   gap(6),small('offen / geschlossen = مفتوح / مغلق'),small('frei / belegt = متاح / مشغول'),
  ]));
 }
 Widget slot(MeetingSlot slot){
  final selected=chosen==slot;
  return Material(color:selected?accent:const Color(0xff3b404e),borderRadius:BorderRadius.circular(10),child:InkWell(key:ValueKey('meeting-slot-${slot.day}-${slot.hour}'),onTap:checked?null:()=>setState(()=>chosen=slot),borderRadius:BorderRadius.circular(10),child:Padding(padding:const EdgeInsets.symmetric(vertical:12,horizontal:2),child:Column(children:[
   Text(slot.open?'offen':'geschlossen',maxLines:1,textDirection:TextDirection.ltr,style:TextStyle(fontFamily:'NotoSans',fontSize:10,color:selected?bg:white,fontWeight:FontWeight.w700)),
   gap(4),Text(slot.free?'frei':'belegt',textDirection:TextDirection.ltr,style:TextStyle(fontFamily:'NotoSans',fontSize:10,color:selected?bg:subdued)),
  ]))));
 }
 @override Widget build(BuildContext context){
  if(done)return Scaffold(appBar:AppBar(title:const Text('نتيجة موعد المكتبة')),body:ListView(padding:const EdgeInsets.all(22),children:[
   const SizedBox(height:160,child:CustomPaint(painter:MeetingClock(3,30))),gap(16),over('MISSION / 02'),gap(8),title('رتّبت موعد الدراسة',size:30),title('$score / 3',size:42),small('عدد المهام الصحيحة من أول محاولة دون مساعدة. لا تُضاف إلى علامة الامتحان.'),gap(16),
   for(int i=0;i<results.length;i++)ListTile(contentPadding:EdgeInsets.zero,leading:Icon(results[i]?Icons.check_circle_outline:Icons.refresh,color:results[i]?accent:rust),title:Text(['قراءة الجدول','فهم الساعة','رسالة التأكيد'][i]),subtitle:small(results[i]?'نجحت دون مساعدة':'أعد التدريب لترسيخ المهارة')),
  ]),bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(18),child:FilledButton(onPressed:()=>Navigator.pop(context),child:const Text('العودة لمساحتي')))));
  return Scaffold(appBar:AppBar(title:const Text('موعد في المكتبة'),actions:[Padding(padding:const EdgeInsetsDirectional.only(end:16),child:Center(child:over('${at+1} / 3')))]),body:SingleChildScrollView(key:ValueKey(at),padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   LinearProgressIndicator(value:(at+(checked?1:0))/3),gap(14),
   if(at==0)...[over('01 / TIMETABLE'),gap(8),title('جدولان، موعد واحد',size:26),gap(6),small('اختر وقتًا تكون فيه المكتبة مفتوحة وفادي متفرغًا. كل خلية تجمع حالة المكان وحالة فادي.'),gap(14),table(),if(chosen!=null)...[gap(8),de(slotLabel(chosen!),size:17)]]
   else if(at==1)...[over('02 / LISTEN & SET'),gap(8),title('فادي غيّر الموعد',size:26),gap(6),small('استمع إلى الرسالة واضبط عقربي الساعة. اختر الساعة بنظام 24 ساعة والدقائق.'),gap(12),
    OutlinedButton.icon(onPressed:playing||checked?null:listen,icon:const Icon(Icons.volume_up_outlined),label:Text(playing?'يُشغّل الصوت':'استمع إلى فادي')),
    if(hint||checked)de('Ich komme etwas später. Treffen wir uns um halb vier?',size:17),
    gap(8),SizedBox(height:172,child:CustomPaint(painter:MeetingClock(hour%12,minute))),gap(8),
    Center(child:de('${hour.toString().padLeft(2,'0')}:${minute.toString().padLeft(2,'0')}',size:34)),
    Row(children:[Expanded(child:Column(children:[small('الساعة'),Slider(value:hour.toDouble(),min:13,max:17,divisions:4,label:'$hour',onChanged:checked?null:(v)=>setState(()=>hour=v.round()))])),Expanded(child:Column(children:[small('الدقائق'),Slider(value:minute.toDouble(),min:0,max:45,divisions:3,label:'$minute',onChanged:checked?null:(v)=>setState(()=>minute=v.round()))]))]),
   ]
   else...[over('03 / MESSAGE'),gap(8),title('أكّد الموعد برسالة',size:26),gap(8),block(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[small('Fadi'),gap(7),de('Treffen wir uns um halb vier?',size:20)])),gap(12),small('اكتب بالألمانية: نلتقي الساعة الثالثة والنصف. يمكنك استخدام صيغة الساعة الرسمية أو halb.'),gap(12),TextField(key:const ValueKey('meeting-message'),controller:message,enabled:!checked,textDirection:TextDirection.ltr,maxLines:3,onChanged:(_)=>setState((){}),decoration:const InputDecoration(border:OutlineInputBorder(),hintText:'Wir treffen uns …'))],
   gap(8),if(!checked)TextButton.icon(onPressed:hint?null:()=>setState(()=>hint=true),icon:const Icon(Icons.lightbulb_outline),label:const Text('مساعدة')),
   if(hint&&!checked)block(Text(['ابحث عن الخلية التي تجمع offen وfrei.','halb vier تعني 15:30 في هذا السياق.','Wir treffen uns um halb vier.'][at])),
   if(checked)...[gap(12),block(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Text(correct?'أحسنت!':'راجع الموعد',style:TextStyle(color:correct?accent:rust,fontWeight:FontWeight.w800)),gap(8),de(['am Dienstag um 15 Uhr','halb vier = 15:30','Wir treffen uns um halb vier.'][at],size:19),gap(6),Text(['الثلاثاء الساعة الثالثة هو الوقت الوحيد الذي يجمع مكانًا مفتوحًا وفادي متفرغًا.','halb vier تعني نصف الطريق إلى الساعة الرابعة، وليس الرابعة والنصف.','um مع الساعة المحددة. Wir treffen uns تعني نلتقي.'][at]),if(hint)small('استخدمت المساعدة؛ لا تُحسب نقطة مستقلة.')]))],
   if(error.isNotEmpty)...[gap(8),Text(error,style:const TextStyle(color:rust))],
  ])),bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(18),child:FilledButton(onPressed:playing||saving?null:checked?advance:ready?check:null,child:Text(checked?(at==2?'احفظ نتيجة الموعد':'تابع الموعد'):'تحقق من الإجابة')))));
 }
}
class MeetingClock extends CustomPainter{
 const MeetingClock(this.hour,this.minute);final int hour,minute;
 @override void paint(Canvas c,Size size){
  final center=size.center(Offset.zero),r=(size.shortestSide/2-5).clamp(1.0,1000.0).toDouble();
  c.drawCircle(center,r,Paint()..color=const Color(0xffd5dec3));c.drawCircle(center,r-3,Paint()..color=const Color(0xff31454b)..style=PaintingStyle.stroke..strokeWidth=1);
  for(int i=0;i<12;i++){c.save();c.translate(center.dx,center.dy);c.rotate(i*3.141592653589793/6);c.drawLine(Offset(0,-r+8),Offset(0,-r+14),Paint()..color=const Color(0xff31454b)..strokeWidth=2);c.restore();}
  void hand(double angle,double length,double stroke,Color color){c.save();c.translate(center.dx,center.dy);c.rotate(angle);c.drawLine(Offset.zero,Offset(0,-r*length),Paint()..color=color..strokeWidth=stroke..strokeCap=StrokeCap.round);c.restore();}
  hand((hour%12+minute/60)*3.141592653589793/6,.48,5,const Color(0xff27363b));hand(minute*3.141592653589793/30,.77,3,const Color(0xff27363b));c.drawCircle(center,4,Paint()..color=const Color(0xff27363b));
 }
 @override bool shouldRepaint(covariant MeetingClock old)=>old.hour!=hour||old.minute!=minute;
}
