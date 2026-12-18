part of 'main.dart';

// Original vector artwork. No imported images, no external asset requests.
class StudyBackdrop extends CustomPainter{
 const StudyBackdrop();
 @override void paint(Canvas c,Size s){
  final full=Offset.zero&s;c.drawRect(full,Paint()..color=bg);
  void glow(Offset o,double radius,Color tint){c.drawCircle(o,radius,Paint()..shader=ui.Gradient.radial(o,radius,[tint,Colors.transparent]));}
  glow(Offset(s.width*.10,s.height*.12),s.width*.85,const Color(0x77626185));
  glow(Offset(s.width*.96,s.height*.62),s.width*.70,const Color(0x4a576d66));
  for(int i=0;i<3;i++){final x=s.width*(.1+i*.42);c.drawPath(Path()..moveTo(x,0)..cubicTo(x-80,s.height*.28,x+170,s.height*.68,x-15,s.height),Paint()..color=const Color(0x0bffffff)..style=PaintingStyle.stroke..strokeWidth=1);}
 }
 @override bool shouldRepaint(covariant StudyBackdrop old)=>false;
}
class StudyHeader extends StatelessWidget{
 const StudyHeader({super.key,required this.store});final Progress store;
 @override Widget build(BuildContext context)=>Row(children:[
  const SizedBox(width:39,height:39,child:CustomPaint(painter:KhutwaMark())),
  const SizedBox(width:8),const Text('خطوة',style:TextStyle(fontSize:25,fontWeight:FontWeight.w800,height:1.15)),
  const Spacer(),
  OutlinedButton.icon(key:const ValueKey('study-level'),style:OutlinedButton.styleFrom(foregroundColor:white,side:const BorderSide(color:Color(0x35ffffff)),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(6))),onPressed:()=>showModalBottomSheet<void>(context:context,backgroundColor:surface,showDragHandle:true,builder:(sheet)=>SafeArea(child:Padding(padding:const EdgeInsets.all(22),child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   title('مستوى دراستك',size:23),gap(8),small('اختر المستوى المناسب لك. يحتفظ التطبيق بنتائج المستويات الأخرى.'),gap(),
   Wrap(spacing:8,runSpacing:8,children:[for(final level in academyLevels)ChoiceChip(label:Text(level),selected:level==store.studyLevel,onSelected:(_)async{try{await store.selectLevel(level);if(sheet.mounted)Navigator.pop(sheet);}catch(_){if(sheet.mounted)ScaffoldMessenger.of(sheet).showSnackBar(const SnackBar(content:Text('تعذر الحفظ.')));}})]),gap(12),
  ])))),icon:const Icon(Icons.language,size:17),label:Text('Deutsch · ${store.studyLevel}',textDirection:TextDirection.ltr,style:const TextStyle(fontFamily:'NotoSans',fontSize:12))),
 ]);
}
class KhutwaMark extends CustomPainter{
 const KhutwaMark();
 @override void paint(Canvas c,Size s){c.save();c.scale(s.width/46,s.height/46);final p=Paint()..color=accent..style=PaintingStyle.stroke..strokeWidth=4.5..strokeCap=StrokeCap.square..strokeJoin=StrokeJoin.miter;c.drawPath(Path()..moveTo(6,35)..lineTo(18,35)..lineTo(18,22)..lineTo(31,22)..lineTo(31,9)..lineTo(40,9),p);c.drawPath(Path()..moveTo(6,22)..lineTo(18,22)..lineTo(18,9),p..color=white);c.drawRect(const Rect.fromLTWH(35,32,5,5),Paint()..color=accent);c.restore();}
 @override bool shouldRepaint(covariant KhutwaMark old)=>false;
}
class StudySpace extends StatelessWidget{
 const StudySpace({super.key,required this.store,required this.onAcademy,required this.onCases,required this.onCase});
 final Progress store;final VoidCallback onAcademy,onCases;final ValueChanged<CaseFile> onCase;
 void push(BuildContext context,Widget screen)=>Navigator.push(context,MaterialPageRoute(builder:(_)=>screen));
 @override Widget build(BuildContext context){
  final level=store.studyLevel;
  final units=originalCourseUnits.where((u)=>u.level==level).toList();
  final next=suggestedUnit(store,level);
  final finished=units.where((u)=>store.academyBest(u.id)!=null).length;
  final mistakes=reviewSources.fold<int>(0,(n,u)=>n+store.mistakes(u).length);
  final exam=academyExams.firstWhere((u)=>u.level==level);
  final daily=cases.firstWhere((c)=>(store.best[c.id]??0)<c.steps.length,orElse:()=>cases.first);
  return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   over('KHUTWA / BEYOND WORDS'),gap(7),title('لغتك تتشكّل.',size:34),gap(4),small('كل درس يضيف علاقة جديدة إلى ذاكرتك اللغوية.'),gap(16),LanguageAtlasPortal(store:store),gap(20),
   if(level=='A1')...[ArrivalPortal(store:store),gap(12),AppointmentPortal(store:store),gap(20)],
   Container(decoration:BoxDecoration(borderRadius:BorderRadius.circular(30),gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xffd6e6c0),Color(0xffa9c5a9)])),child:Padding(padding:const EdgeInsets.all(19),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     Text('تابع التعلّم',style:TextStyle(color:bg.withValues(alpha:.78),fontSize:13,fontWeight:FontWeight.w600)),gap(10),Text(next.name,style:const TextStyle(color:bg,fontSize:24,fontWeight:FontWeight.w800,height:1.38)),gap(7),Text('${next.tasks.length} مهام · $level',style:const TextStyle(color:Color(0xff354c40),fontSize:12)),
    ])),const SizedBox(width:12),const SizedBox(width:91,height:100,child:CustomPaint(painter:StudyObject(kind:0)))]),
    gap(16),FilledButton(key:const ValueKey('continue-study'),style:FilledButton.styleFrom(backgroundColor:bg,foregroundColor:white),onPressed:()=>push(context,AcademyBrief(unit:next,store:store)),child:const Text('تابع الدرس')),
    gap(9),Text('$finished من ${units.length} وحدات متاحة تمت تجربتها',style:const TextStyle(color:Color(0xff354c40),fontSize:11)),
   ]))),gap(23),
   Row(children:[Expanded(child:title('مختبر المهارات',size:21)),TextButton(onPressed:onAcademy,child:const Text('كل الدروس'))]),gap(8),
   Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Expanded(child:StudyTile(label:'استوديو النطق',detail:'استمع وتحدّث',kind:1,tint:const Color(0xffc7c1f4),onTap:()=>push(context,VoiceStudio(level:level)))),
    const SizedBox(width:10),Expanded(child:StudyTile(label:'غرفة الامتحان',detail:'اختبار $level',kind:2,tint:const Color(0xffefceaa),onTap:()=>push(context,AcademyBrief(unit:exam,store:store)))),
   ]),gap(10),
   StudyTile(label:'دفتر الأخطاء',detail:mistakes==0?'راجع أخطاءك بعد الدراسة':'$mistakes مهام للمراجعة',kind:3,tint:accent,onTap:()=>push(context,ReviewBook(store:store)),wide:true),
   gap(24),Row(children:[Expanded(child:title('خارج الفصل',size:21)),TextButton(onPressed:onCases,child:const Text('كل المواقف'))]),gap(8),
   Container(padding:const EdgeInsets.all(15),decoration:BoxDecoration(color:const Color(0x992b303b),border:Border.all(color:const Color(0x24ffffff)),borderRadius:BorderRadius.circular(24)),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    AspectRatio(aspectRatio:3.5,child:CustomPaint(painter:AcademyCover(index:cases.indexOf(daily)))),
    gap(10),title(daily.title,size:20),small('${daily.level} · ${daily.minutes} دقائق'),gap(12),
    OutlinedButton(onPressed:()=>onCase(daily),child:const Text('ابدأ المحاكاة')),
   ])),
  ]);
 }
}
class StudyTile extends StatelessWidget{
 const StudyTile({super.key,required this.label,required this.detail,required this.kind,required this.tint,required this.onTap,this.wide=false});
 final String label,detail;final int kind;final Color tint;final VoidCallback onTap;final bool wide;
 @override Widget build(BuildContext context){
  final art=SizedBox(width:wide?58:70,height:wide?52:68,child:CustomPaint(painter:StudyObject(kind:kind,tint:tint)));
  final copy=Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(label,style:const TextStyle(fontSize:16,fontWeight:FontWeight.w700,color:white)),gap(4),small(detail)]);
  return Material(color:const Color(0x902d303d),borderRadius:BorderRadius.circular(22),child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(22),child:Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(border:Border.all(color:const Color(0x28ffffff)),borderRadius:BorderRadius.circular(22)),child:wide?Row(children:[art,const SizedBox(width:12),Expanded(child:copy),const Icon(Icons.chevron_left,color:subdued)]):Column(crossAxisAlignment:CrossAxisAlignment.start,children:[art,gap(8),copy,gap(5),Icon(Icons.arrow_back,size:17,color:tint)]))));
 }
}
class StudyObject extends CustomPainter{
 const StudyObject({required this.kind,this.tint=const Color(0xff344b40)});final int kind;final Color tint;
 @override void paint(Canvas c,Size s){
  c.save();c.scale(s.width/100,s.height/100);
  final outline=Paint()..color=tint..style=PaintingStyle.stroke..strokeWidth=2..strokeCap=StrokeCap.round..strokeJoin=StrokeJoin.round;
  void round(double x,double y,double w,double h,Color col,double r){c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x,y,w,h),Radius.circular(r)),Paint()..color=col);}
  if(kind==0){
   c.save();c.translate(45,48);c.rotate(-.18);round(-34,-35,64,74,const Color(0x44344b40),8);round(-27,-40,63,75,const Color(0xfff3f6dd),8);
   c.drawLine(const Offset(-16,-28),const Offset(-16,23),outline);
   for(int i=0;i<5;i++){c.drawLine(Offset(-6,-18+i*9.0),Offset(23-i%2*8.0,-18+i*9.0),outline);}
   c.restore();
   c.drawCircle(const Offset(76,20),12,Paint()..color=tint);c.drawPath(Path()..moveTo(70,20)..lineTo(75,25)..lineTo(82,16),Paint()..color=const Color(0xffe1efd4)..style=PaintingStyle.stroke..strokeWidth=2.6);
  }else if(kind==1){
   c.drawCircle(const Offset(50,50),38,Paint()..color=tint.withValues(alpha:.10));
   c.drawArc(const Rect.fromLTWH(20,17,60,64),3.14,3.14,false,outline..strokeWidth=5);
   round(15,47,14,26,tint,6);round(71,47,14,26,tint,6);
   for(int i=0;i<5;i++){final h=[12.0,24.0,38.0,24.0,12.0][i];round(33+i*8.0,51-h/2,3.5,h,tint,2);}
  }else if(kind==2){
   c.save();c.translate(51,49);c.rotate(.12);round(-28,-36,55,76,tint.withValues(alpha:.18),7);round(-34,-40,55,76,tint,7);c.drawLine(const Offset(-21,-22),const Offset(9,-22),Paint()..color=bg..strokeWidth=3);
   for(int i=0;i<3;i++){c.drawRect(Rect.fromLTWH(-23,-10+i*13.0,7,7),Paint()..style=PaintingStyle.stroke..color=bg..strokeWidth=1.6);c.drawLine(Offset(-10,-6+i*13.0),Offset(9,-6+i*13.0),Paint()..color=bg..strokeWidth=2);}
   c.restore();c.drawCircle(const Offset(76,71),18,Paint()..color=bg);c.drawCircle(const Offset(76,71),15,Paint()..color=tint);c.drawPath(Path()..moveTo(76,60)..lineTo(76,72)..lineTo(84,76),Paint()..color=bg..strokeWidth=2..style=PaintingStyle.stroke);
  }else{
   round(14,17,65,65,tint.withValues(alpha:.16),12);for(int i=0;i<3;i++){round(25,29+i*16.0,43-i*7.0,5,tint,3);}
   c.drawCircle(const Offset(76,70),17,Paint()..color=bg);c.drawArc(const Rect.fromLTWH(65,59,22,22),.5,5.2,false,outline..strokeWidth=3);c.drawPath(Path()..moveTo(83,55)..lineTo(85,65)..lineTo(75,63),outline);
  }
  c.restore();
 }
 @override bool shouldRepaint(covariant StudyObject old)=>old.kind!=kind||old.tint!=tint;
}
class LifeSpace extends StatelessWidget{
 const LifeSpace({super.key,required this.store,required this.onCase});final Progress store;final ValueChanged<CaseFile> onCase;
 @override Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
  over('02 / WORLD'),gap(6),title('العالم',size:32),small('استخدم الألمانية لإنجاز مهمة من الحياة.'),gap(22),
  title('رحلات المنهج',size:18),gap(8),
  FlatAction(key:const ValueKey('arrival-portal'),number:'01',name:'مركز اللغة',detail:'التسجيل والوصول إلى الصف · A1',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ArrivalMap(store:store)))),
  FlatAction(key:const ValueKey('appointment-portal'),number:'02',name:'موعد في المكتبة',detail:'الوقت والرسالة · A1',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AppointmentWorld(store:store)))),
  gap(25),title('حوارات الحياة اليومية',size:18),gap(7),
  for(int i=0;i<cases.length;i++)FlatAction(key:ValueKey('world-case-${cases[i].id}'),number:cases[i].level,name:cases[i].title,detail:store.best[cases[i].id]==null?'${cases[i].minutes} دقائق · حوار متفرع':'أفضل نتيجة ${store.best[cases[i].id]} / ${cases[i].steps.length}',onTap:()=>onCase(cases[i])),
 ]);
}
