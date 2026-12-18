part of 'main.dart';

// Brand direction: a flat editorial workspace. One recommended action,
// separate functional spaces, no mission cards above the current lesson.
class IdentityDock extends StatelessWidget{
 const IdentityDock({super.key,required this.selected,required this.onSelect});
 final int selected;final ValueChanged<int> onSelect;
 static const destinations=[(0,'اليوم',Icons.explore_outlined),(1,'المنهج',Icons.menu_book_outlined),(4,'تدريب',Icons.graphic_eq),(2,'العالم',Icons.public),(3,'سجلي',Icons.person_outline)];
 @override Widget build(BuildContext context)=>Material(color:bg,child:SafeArea(top:false,child:Container(decoration:const BoxDecoration(border:Border(top:BorderSide(color:Color(0xff3c3e43)))),child:Row(children:[
  for(final d in destinations)Expanded(child:Semantics(selected:d.$1==selected,button:true,child:InkWell(key:ValueKey('dock-${d.$1}'),onTap:()=>onSelect(d.$1),child:Padding(padding:const EdgeInsets.fromLTRB(2,0,2,10),child:Column(mainAxisSize:MainAxisSize.min,children:[
   Container(height:3,width:29,color:d.$1==selected?accent:Colors.transparent),gap(9),Icon(d.$3,size:23,color:d.$1==selected?accent:subdued),gap(3),Text(d.$2,maxLines:1,style:TextStyle(fontSize:11,fontWeight:d.$1==selected?FontWeight.w700:FontWeight.w400,color:d.$1==selected?white:subdued)),
  ]))))),
 ]))));
}
class FocusSpace extends StatelessWidget{
 const FocusSpace({super.key,required this.store,required this.onAcademy,required this.onWorld,required this.onCoach});
 final Progress store;final VoidCallback onAcademy,onWorld,onCoach;
 void open(BuildContext c,Widget page)=>Navigator.push(c,MaterialPageRoute(builder:(_)=>page));
 @override Widget build(BuildContext context){
  final level=store.studyLevel,next=suggestedUnit(store,store.studyLevel);
  final units=originalCourseUnits.where((u)=>u.level==level).toList();
  final mastered=units.where((u)=>(store.academyBest(u.id)??-1)>=(u.tasks.length*.8).ceil()).length;
  final errors=reviewSources.where((u)=>u.level==level).fold<int>(0,(n,u)=>n+store.mistakes(u).length);
  final chapter=khutwaChapters.where((c)=>c.lessons.any((u)=>u.id==next.id)||c.transfer.id==next.id).firstOrNull;
  final track=chapter?.lessons??units;
  final current=track.indexWhere((u)=>u.id==next.id);
  return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   const Divider(color:Color(0xff3c3e43),height:1),gap(12),
   Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[small('مسار التعلّم'),gap(2),const Text('الألمانية',style:TextStyle(fontSize:29,height:1.3,fontWeight:FontWeight.w800,color:white))])),Text(level,textDirection:TextDirection.ltr,style:const TextStyle(fontFamily:'NotoSans',fontSize:45,height:1,fontWeight:FontWeight.w700,color:accent,letterSpacing:-2))]),
   gap(14),
   Container(color:const Color(0xffe9e2d5),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    Padding(padding:const EdgeInsets.fromLTRB(18,13,18,0),child:Row(children:[Expanded(child:Text(chapter==null?'درس من المستوى':'الفصل ${chapter.number} / ${chapter.name}',maxLines:2,style:const TextStyle(color:Color(0xff53534e),fontSize:11,fontWeight:FontWeight.w700))),const SizedBox(width:8),const SizedBox(width:34,height:25,child:CustomPaint(painter:RibbonMark()))])),
    Padding(padding:const EdgeInsets.fromLTRB(18,11,18,0),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('خطوتك التالية',style:TextStyle(fontSize:12,color:Color(0xff53534e))),gap(4),Text(next.name,style:const TextStyle(fontSize:25,height:1.35,fontWeight:FontWeight.w800,color:bg)),gap(6),Text(next.goal,maxLines:3,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Color(0xff454842),fontSize:12,height:1.6))])),
    Padding(padding:const EdgeInsets.fromLTRB(18,8,18,6),child:SizedBox(height:45,child:CustomPaint(painter:LearningRibbon(track.map((u)=>(store.academyBest(u.id)??-1)>=(u.tasks.length*.8).ceil()).toList(),current)))),
    Padding(padding:const EdgeInsets.fromLTRB(18,0,18,14),child:FilledButton(key:const ValueKey('continue-study'),style:FilledButton.styleFrom(backgroundColor:bg,foregroundColor:white,minimumSize:const Size.fromHeight(48)),onPressed:()=>open(context,AcademyBrief(unit:next,store:store)),child:Row(children:[Expanded(child:Text(next.exam?'ابدأ اختبار الفصل':'تابع الدرس')),const Icon(Icons.arrow_back_rounded,size:19)]))),
   ])),gap(15),
   Row(children:[Expanded(child:small('أُتقنت ${mastered} من ${units.length} وحدات متاحة')),TextButton(onPressed:onAcademy,child:const Text('كل الدروس'))]),
   gap(10),const Divider(color:Color(0xff3c3e43),height:1),gap(15),
   title('مساحتك اليوم',size:18),gap(4),
   FlatAction(key:const ValueKey('language-atlas'),number:'01',name:'ذاكرة اللغة',detail:'خريطة المفاهيم والتقدم',onTap:()=>open(context,LanguageAtlas(store:store,level:level))),
   FlatAction(number:'02',name:'المراجعة',detail:errors==0?'تدريباتك السابقة':'$errors مهام تحتاج إلى مراجعة',onTap:()=>open(context,ReviewBook(store:store))),
   FlatAction(number:'03',name:'المحادثة والنطق',detail:'استمع وتحدث باللغة الألمانية',onTap:onCoach),
   FlatAction(number:'04',name:'التطبيق في الحياة',detail:'المواقف والعالم التفاعلي',onTap:onWorld),
  ]);
 }
}
class FlatAction extends StatelessWidget{
 const FlatAction({super.key,required this.number,required this.name,required this.detail,required this.onTap});
 final String number,name,detail;final VoidCallback onTap;
 @override Widget build(BuildContext context)=>Material(color:Colors.transparent,child:InkWell(onTap:onTap,child:Container(decoration:const BoxDecoration(border:Border(bottom:BorderSide(color:Color(0xff3a3e45)))),padding:const EdgeInsets.symmetric(vertical:12),child:Row(children:[
  SizedBox(width:35,child:Text(number,textDirection:TextDirection.ltr,style:const TextStyle(fontFamily:'NotoSans',fontSize:12,color:accent,fontWeight:FontWeight.w700))),
  Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(name,style:const TextStyle(color:white,fontWeight:FontWeight.w700,fontSize:15)),gap(2),small(detail)])),const SizedBox(width:5),const Icon(Icons.arrow_back_rounded,color:subdued,size:17),
 ]))));
}
class CoachSpace extends StatelessWidget{
 const CoachSpace({super.key,required this.store});final Progress store;
 void open(BuildContext context,Widget page)=>Navigator.push(context,MaterialPageRoute(builder:(_)=>page));
 @override Widget build(BuildContext context){
  final level=store.studyLevel;
  return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   over('03 / PRACTICE'),gap(6),title('مساحة التحدث',size:32),small('تدريب موجّه بالألمانية · ليس مكالمة مباشرة أو تقييمًا صوتيًا متخصصًا.'),gap(15),
   Container(color:surface,padding:const EdgeInsets.all(17),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    const SizedBox(height:55,child:CustomPaint(painter:VoiceLines())),gap(12),de('Hören. Sprechen. Verstehen.',size:23),gap(8),small('استمع، رد بصوتك، وقارن النص الذي التقطه الجهاز.'),gap(13),FilledButton(key:const ValueKey('coach-voice'),onPressed:()=>open(context,VoiceStudio(level:level)),child:Text('ابدأ تدريب $level')),
   ])),gap(20),
   title('حوارات بلا خيارات',size:19),gap(7),
   for(final c in cases)FlatAction(number:c.level,name:c.title,detail:'رد بصوتك أو بالكتابة',onTap:()=>open(context,SpokenDialogue(c:c,store:store))),
   gap(20),title('تدريب الفصل',size:19),gap(5),
   for(final chapter in khutwaChapters.where((c)=>c.level==level))FlatAction(number:chapter.number,name:chapter.name,detail:'عبارات النطق الخاصة بالفصل',onTap:()=>open(context,VoiceStudio(level:level,customPhrases:chapter.phrases))),
  ]);
 }
}
class RibbonMark extends CustomPainter{
 const RibbonMark();
 @override void paint(Canvas c,Size s){
  final p=Paint()..color=bg..style=PaintingStyle.stroke..strokeWidth=2;
  c.drawPath(Path()..moveTo(0,s.height*.8)..lineTo(s.width*.35,s.height*.8)..lineTo(s.width*.35,s.height*.4)..lineTo(s.width*.7,s.height*.4)..lineTo(s.width*.7,0)..lineTo(s.width,0),p);
 }
 @override bool shouldRepaint(covariant RibbonMark old)=>false;
}
class LearningRibbon extends CustomPainter{
 const LearningRibbon(this.done,this.current);final List<bool> done;final int current;
 @override void paint(Canvas c,Size size){
  if(done.isEmpty)return;
  final n=done.length,step=size.width/n;
  final y=size.height*.45;
  final line=Paint()..color=const Color(0xffaba69b)..strokeWidth=1.2;
  c.drawLine(Offset(step/2,y),Offset(size.width-step/2,y),line);
  for(int i=0;i<n;i++){final x=step*(i+.5);
   if(i==current)c.drawRect(Rect.fromCenter(center:Offset(x,y),width:18,height:18),Paint()..color=const Color(0xffbb7451));
   else c.drawRect(Rect.fromCenter(center:Offset(x,y),width:9,height:9),Paint()..color=done[i]?const Color(0xff375c56):const Color(0xffbbb7ac));
   final p=TextPainter(text:TextSpan(text:'${i+1}',style:const TextStyle(fontFamily:'NotoSans',fontSize:9,color:Color(0xff454842))),textDirection:TextDirection.ltr)..layout();p.paint(c,Offset(x-p.width/2,y+12));p.dispose();
  }
 }
 @override bool shouldRepaint(covariant LearningRibbon old)=>true;
}
class VoiceLines extends CustomPainter{
 const VoiceLines();
 @override void paint(Canvas c,Size s){
  const bars=[9.0,17.0,26.0,38.0,18.0,29.0,48.0,33.0,14.0,23.0,42.0,32.0,20.0,9.0,29.0,47.0,27.0,18.0,10.0];
  for(int i=0;i<bars.length;i++){final x=s.width*(i+.5)/bars.length;final h=bars[i]*s.height/55;c.drawLine(Offset(x,(s.height-h)/2),Offset(x,(s.height+h)/2),Paint()..color=i%3==0?accent:subdued..strokeWidth=2..strokeCap=StrokeCap.round);}
 }
 @override bool shouldRepaint(covariant VoiceLines old)=>false;
}
