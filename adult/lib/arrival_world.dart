part of 'main.dart';

// Original playable A1 chapter mission. All answers and art are authored here.
// Scores are independent of formal chapter/level assessments.
enum ArrivalMode { place, dialogue, tiles, audio, room, writing }
class ArrivalStage {
 const ArrivalStage(this.mode,this.station,this.task,this.german,this.options,this.answer,this.explanation,{this.help='',this.variants=const []});
 final ArrivalMode mode;final String station,task,german,answer,explanation,help;
 final List<String> options,variants;
 bool matches(String value)=>[answer,...variants].any((a)=>DialogueStep.normalize(a)==DialogueStep.normalize(value));
}
const arrivalStages=[
 ArrivalStage(ArrivalMode.place,'01 / الوصول','وصلتَ إلى مركز اللغة. أين تبدأ التسجيل؟','Sprachzentrum',['Büro','Empfang','Café'],'Empfang','Empfang هو الاستقبال. Büro مكتب، وCafé مقهى.',help:'ابحث عن كلمة الاستقبال: Empfang.'),
 ArrivalStage(ArrivalMode.dialogue,'02 / أول لقاء','الموظفة ترحب بك صباحًا. رد عليها بطريقة مناسبة.','Guten Morgen! Willkommen.',['Gute Nacht!','Guten Morgen!','Auf Wiedersehen!'],'Guten Morgen!','Guten Morgen تحية صباحية. Gute Nacht للوداع قبل النوم.',help:'الرد المناسب على تحية الصباح هو Guten Morgen.'),
 ArrivalStage(ArrivalMode.tiles,'03 / بطاقة الاسم','ركّب جملة: اسمي نور.','Wie heißen Sie?',['Noor.','heiße','Ich','wohne'],'Ich heiße Noor.','مع ich نقول heiße. الفعل المصرف يأتي بعد الفاعل في هذه الجملة.',help:'ابدأ بـ Ich ثم heiße ثم الاسم.'),
 ArrivalStage(ArrivalMode.audio,'04 / رقم التسجيل','استمع إلى الرقم الذي تقوله الموظفة ثم اختر بطاقة التسجيل.','Ihre Nummer ist drei, null, acht, zwei.',['3802','3082','3028'],'3082','drei = 3، null = 0، acht = 8، zwei = 2.',help:'drei ثلاثة، null صفر، acht ثمانية، zwei اثنان. استمع مرة أخرى.'),
 ArrivalStage(ArrivalMode.room,'05 / الممر','اقرأ اللوحة واتجه إلى قاعة الدرس الصحيحة.','Deutschkurs A1 · Raum 4 · 9 Uhr',['Raum 2','Raum 4','Raum 6'],'Raum 4','Raum 4 تعني القاعة رقم أربعة. الساعة 9 هي موعد بداية الدرس.',help:'رقم القاعة يأتي بعد كلمة Raum.'),
 ArrivalStage(ArrivalMode.writing,'06 / في القاعة','عرّف عن مكان سكنك: أسكن في بون.','Wo wohnen Sie?',[],'Ich wohne in Bonn.','wohnen يعني يسكن. مع ich نقول wohne، ثم in واسم المدينة.',help:'Ich + wohne + in + Bonn.',variants:['In Bonn wohne ich.']),
];
class ArrivalPortal extends StatelessWidget{
 const ArrivalPortal({super.key,required this.store});final Progress store;
 @override Widget build(BuildContext context)=>Material(color:const Color(0xff243c42),borderRadius:BorderRadius.circular(28),clipBehavior:Clip.antiAlias,child:InkWell(key:const ValueKey('arrival-portal'),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ArrivalMap(store:store))),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
  const AspectRatio(aspectRatio:2.65,child:CustomPaint(painter:ArrivalScenery(0))),
  Padding(padding:const EdgeInsets.fromLTRB(16,12,16,17),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Row(children:[Expanded(child:over('KHUTWA / INTERACTIVE WORLD')),if(store.arrivalBest!=null)Text('${store.arrivalBest}/6',style:const TextStyle(color:accent,fontWeight:FontWeight.w700))]),gap(6),
   title('اليوم الأول · مركز اللغة',size:23),gap(4),small('مهمة حيّة بالمشاهد: سجّل، تحدّث، اعثر على قاعتك.'),gap(12),
   Row(children:[const Icon(Icons.play_circle_fill_rounded,color:accent,size:28),const SizedBox(width:9),const Expanded(child:Text('ادخل المشهد',style:TextStyle(color:accent,fontWeight:FontWeight.w700))),const Icon(Icons.chevron_left,color:accent)]),
  ])),
 ])));
}
class ArrivalWorld extends StatefulWidget{
 const ArrivalWorld({super.key,required this.store,this.station});final Progress store;final int? station;
 @override State<ArrivalWorld> createState()=>_ArrivalWorldState();
}
class _ArrivalWorldState extends State<ArrivalWorld> with WidgetsBindingObserver{
 final tts=FlutterTts(),input=TextEditingController();
 late int at=widget.station??0;int token=0;bool checked=false,hint=false,playing=false,saving=false,done=false;String selected='',notice='';
 final tiles=<int>[],results=<bool>[],assisted=<bool>[];
 ArrivalStage get stage=>arrivalStages[at];
 String get response=>stage.mode==ArrivalMode.tiles?tiles.map((i)=>stage.options[i]).join(' '):stage.mode==ArrivalMode.writing?input.text:selected;
 int get score=>List.generate(results.length,(i)=>results[i]&&!assisted[i]?1:0).fold(0,(a,b)=>a+b);
 bool get last=>widget.station!=null||at+1==arrivalStages.length;
 @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);}
 Future<void> stop()async{try{await tts.stop().timeout(const Duration(seconds:2));}catch(_){}}
 @override void didChangeAppLifecycleState(AppLifecycleState state){if(state==AppLifecycleState.paused||state==AppLifecycleState.hidden||state==AppLifecycleState.detached){token++;stop();if(mounted)setState(()=>playing=false);}}
 Future<void> speak(String value)async{
  if(playing||saving)return;final id=++token;setState(()=>playing=true);
  try{await stop();if(!mounted||id!=token)return;await tts.setLanguage('de-DE').timeout(const Duration(seconds:3));if(!mounted||id!=token)return;await tts.setSpeechRate(.42).timeout(const Duration(seconds:3));if(!mounted||id!=token)return;await tts.awaitSpeakCompletion(true).timeout(const Duration(seconds:3));if(!mounted||id!=token)return;await tts.speak(value).timeout(const Duration(seconds:30));}
  catch(_){if(mounted&&id==token)setState(()=>notice='تعذر تشغيل الصوت. استخدم النص المساعد أو تحقق من صوت الألمانية في جهازك.');}
  finally{if(mounted&&id==token)setState(()=>playing=false);}
 }
 void check(){if(checked||playing||response.trim().isEmpty)return;FocusScope.of(context).unfocus();setState((){results.add(stage.matches(response));assisted.add(hint);checked=true;});}
 Future<void> next()async{if(!checked||saving||playing)return;token++;stop();if(!last){setState((){at++;checked=false;hint=false;notice='';selected='';tiles.clear();input.clear();});return;}setState(()=>saving=true);try{await widget.store.saveArrivalStations(widget.station??0,List.generate(results.length,(i)=>results[i]&&!assisted[i]));if(widget.station==null)await widget.store.saveArrival(score);if(mounted)setState(()=>done=true);}catch(_){if(mounted)setState(()=>notice='تعذر حفظ النتيجة؛ حاول مجددًا.');}finally{if(mounted)setState(()=>saving=false);}}
 @override void dispose(){WidgetsBinding.instance.removeObserver(this);token++;stop();input.dispose();super.dispose();}
 Widget choice(String option,int index,{bool door=false}){
  final active=selected==option;
  return Expanded(child:Semantics(button:true,selected:active,child:Material(color:active?accent:surface,borderRadius:BorderRadius.circular(16),child:InkWell(key:ValueKey('arrival-option-$index'),onTap:checked?null:()=>setState(()=>selected=option),borderRadius:BorderRadius.circular(16),child:Padding(padding:const EdgeInsets.symmetric(vertical:14,horizontal:5),child:Column(children:[
   if(door)...[Icon(stage.mode==ArrivalMode.place?[Icons.work_outline,Icons.support_agent,Icons.local_cafe_outlined][index]:Icons.meeting_room_outlined,color:active?bg:accent,size:29),gap(8)],
   Text(option,textDirection:TextDirection.ltr,textAlign:TextAlign.center,style:TextStyle(fontFamily:'NotoSans',fontWeight:FontWeight.w700,fontSize:14,color:active?bg:white)),
  ]))))));
 }
 @override Widget build(BuildContext context){
  if(done)return Scaffold(appBar:AppBar(title:const Text('نهاية المهمة')),body:ListView(padding:const EdgeInsets.all(22),children:[
   AspectRatio(aspectRatio:2.3,child:CustomPaint(painter:ArrivalScenery(widget.station??5))),gap(18),over('MISSION COMPLETE'),gap(9),title(widget.station==null?'وصلت إلى قاعة الدرس!':'أكملت تدريب المحطة',size:29),gap(6),title('$score / ${results.length}',size:42),small('مهام أنجزتها من أول محاولة دون مساعدة. هذه نتيجة تدريب المشهد وليست شهادة مستوى.'),gap(14),
   for(int i=0;i<results.length;i++)ListTile(contentPadding:EdgeInsets.zero,leading:Icon(results[i]&&!assisted[i]?Icons.check_circle_outline:Icons.refresh,color:results[i]&&!assisted[i]?accent:rust),title:Text(arrivalStages[(widget.station??0)+i].station),subtitle:small(results[i]?(assisted[i]?'تمت بمساعدة':'تمت دون مساعدة'):'راجع: ${arrivalStages[(widget.station??0)+i].answer}')),
   gap(8),OutlinedButton(onPressed:()=>Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>VoiceStudio(level:'A1',customPhrases:khutwaChapter01.phrases))),child:const Text('تدريب النطق الخاص بالفصل')),
  ]),bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(18),child:FilledButton(onPressed:()=>Navigator.pop(context),child:const Text('العودة للخريطة')))));
  return Scaffold(appBar:AppBar(title:const Text('أول يوم في مدينة جديدة'),actions:[Center(child:Padding(padding:const EdgeInsetsDirectional.only(end:18),child:over('${at+1} / ${arrivalStages.length}')))]),body:SingleChildScrollView(key:ValueKey(at),padding:const EdgeInsets.fromLTRB(16,8,16,22),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   Row(children:[for(int i=0;i<arrivalStages.length;i++)Expanded(child:Container(height:5,margin:const EdgeInsets.symmetric(horizontal:2),decoration:BoxDecoration(color:i<=at?accent:surface,borderRadius:BorderRadius.circular(4))))]),gap(12),
   ClipRRect(borderRadius:BorderRadius.circular(24),child:AspectRatio(aspectRatio:2.1,child:CustomPaint(painter:ArrivalScenery(at)))),gap(12),
   over(stage.station),gap(7),title(stage.task,size:21),gap(12),
   if(stage.mode==ArrivalMode.audio)block(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    OutlinedButton.icon(onPressed:playing?null:()=>speak(stage.german),icon:const Icon(Icons.volume_up_outlined),label:Text(playing?'يُشغّل الصوت':'استمع إلى الموظفة')),
    if(hint||checked)de(stage.german,size:17)else small('استمع أولًا. لا يظهر النص إلا بالمساعدة أو بعد الإجابة.'),
   ]))
   else block(Row(children:[Expanded(child:de(stage.german,size:19)),if(stage.mode==ArrivalMode.dialogue||stage.mode==ArrivalMode.tiles||stage.mode==ArrivalMode.writing)IconButton(onPressed:playing?null:()=>speak(stage.german),icon:const Icon(Icons.volume_up_outlined),tooltip:'استمع إلى العبارة')])),
   gap(12),
   if(stage.mode==ArrivalMode.tiles)...[
    Container(padding:const EdgeInsets.all(10),constraints:const BoxConstraints(minHeight:65),decoration:BoxDecoration(border:Border.all(color:accent.withValues(alpha:.4)),borderRadius:BorderRadius.circular(18)),child:Directionality(textDirection:TextDirection.ltr,child:Wrap(spacing:5,runSpacing:5,children:[for(final i in tiles)ActionChip(key:ValueKey('arrival-placed-$i'),onPressed:checked?null:()=>setState(()=>tiles.remove(i)),label:Text(stage.options[i])) ,if(tiles.isEmpty)const Text('Tippe auf die Wörter.')]))),gap(8),
    Directionality(textDirection:TextDirection.ltr,child:Wrap(spacing:6,runSpacing:6,children:[for(int i=0;i<stage.options.length;i++)if(!tiles.contains(i))ActionChip(key:ValueKey('arrival-tile-$i'),onPressed:checked?null:()=>setState(()=>tiles.add(i)),label:Text(stage.options[i]))])),
   ]else if(stage.mode==ArrivalMode.writing)TextField(key:const ValueKey('arrival-writing'),controller:input,enabled:!checked,textDirection:TextDirection.ltr,onChanged:(_)=>setState((){}),decoration:const InputDecoration(border:OutlineInputBorder(),hintText:'Deine Antwort …'))
   else if(stage.mode==ArrivalMode.dialogue)for(int i=0;i<stage.options.length;i++)Padding(padding:const EdgeInsets.only(bottom:7),child:OutlinedButton(key:ValueKey('arrival-option-$i'),style:OutlinedButton.styleFrom(backgroundColor:selected==stage.options[i]?const Color(0xff39574f):surface),onPressed:checked?null:()=>setState(()=>selected=stage.options[i]),child:de(stage.options[i],size:17)))
   else Row(crossAxisAlignment:CrossAxisAlignment.start,children:[for(int i=0;i<stage.options.length;i++)...[if(i>0)const SizedBox(width:7),choice(stage.options[i],i,door:stage.mode!=ArrivalMode.audio)]]),
   if(!checked)...[gap(8),TextButton.icon(onPressed:hint?null:()=>setState(()=>hint=true),icon:const Icon(Icons.lightbulb_outline),label:const Text('أحتاج مساعدة')),if(hint)block(Text(stage.help))],
   if(checked)...[gap(12),block(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Text(results.last?'أحسنت!':'تعلّم من هذه المحاولة',style:TextStyle(color:results.last?accent:rust,fontWeight:FontWeight.w800)),gap(6),de(stage.answer,size:20),gap(6),Text(stage.explanation),if(assisted.last)small('تم استخدام المساعدة؛ لا تُحسب نقطة مستقلة.')]))],
   if(notice.isNotEmpty)...[gap(),Text(notice,style:const TextStyle(color:rust))],
  ])),bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(16),child:FilledButton(onPressed:playing||saving?null:checked?next:response.trim().isEmpty?null:check,child:Text(checked?(last?'أنهِ المهمة':'تابع الرحلة'):'تحقق من الرد')))));
 }
}

// Hand-drawn vector scene: three connected areas of the same imaginary school.
class ArrivalScenery extends CustomPainter{
 const ArrivalScenery(this.stage);final int stage;
 @override void paint(Canvas c,Size size){
  c.save();c.scale(size.width/360,size.height/170);
  final wall=Paint()..shader=ui.Gradient.linear(const Offset(0,0),const Offset(360,170),[const Color(0xff29454b),const Color(0xff172c38)]);
  c.drawRect(const Rect.fromLTWH(0,0,360,170),wall);
  void rect(double x,double y,double w,double h,Color col,{double r=0})=>c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x,y,w,h),Radius.circular(r)),Paint()..color=col);
  void line(double x,double y,double x2,double y2,Color col,{double width=1})=>c.drawLine(Offset(x,y),Offset(x2,y2),Paint()..color=col..strokeWidth=width..strokeCap=StrokeCap.round);
  void label(String text,double x,double y,{double font=11,Color color=const Color(0xffe7e9dd)}){
   final p=TextPainter(text:TextSpan(text:text,style:TextStyle(fontFamily:'NotoSans',fontSize:font,color:color,fontWeight:FontWeight.w700)),textDirection:TextDirection.ltr)..layout();p.paint(c,Offset(x,y));p.dispose();
  }
  const cream=Color(0xffe5e5c5),teal=Color(0xff729b91),amber=Color(0xffe8b991),shade=Color(0xff1a2e36);
  rect(0,125,360,45,const Color(0xff26383c));for(int i=0;i<6;i++)line(i*80.0-60,170,180+(i-2)*20.0,125,const Color(0x2279a79b));
  if(stage==0){
   rect(43,13,272,117,const Color(0xffc2c8ad),r:4);rect(58,27,244,24,shade,r:3);label('SPRACHZENTRUM',107,31,font:14);
   for(int i=0;i<3;i++){final x=62.0+i*82;rect(x,57,68,70,teal,r:2);rect(x+6,61,56,61,shade);rect(x+10,66,48,47,const Color(0xff7ba8aa));label(['BÜRO','EMPFANG','CAFÉ'][i],x+9,80,font:9,color:shade);line(x+52,99,x+52,107,cream,width:2);}
   rect(0,131,360,8,const Color(0xff9caa94));rect(20,108,21,22,amber,r:4);for(int i=0;i<4;i++)c.drawOval(Rect.fromLTWH(15+i*5.0,88+i*2.0,12,22),Paint()..color=teal);
  }else if(stage==4){
   rect(8,10,344,115,const Color(0xff81958d),r:3);rect(92,16,176,22,shade,r:3);label('A1 · RAUM 4',135,20,font:13);
   for(int i=0;i<3;i++){final x=26.0+i*108;rect(x,45,92,83,shade,r:3);rect(x+6,51,80,77,const Color(0xff415b5e));rect(x+24,64,45,24,cream,r:3);label('RAUM ${2+i*2}',x+27,69,font:10,color:shade);line(x+74,99,x+74,106,amber,width:3);}
  }else if(stage==5){
   rect(22,12,220,75,const Color(0xff142e31),r:5);rect(27,17,210,65,const Color(0xff294947),r:3);label('Guten Morgen!',61,29,font:20);label('Ich wohne in ...',79,55,font:13);
   for(int i=0;i<3;i++){final x=28+i*111.0;rect(x,110,85,16,amber,r:3);rect(x+7,126,6,35,teal);rect(x+72,126,6,35,teal);rect(x+23,94,39,18,cream,r:2);line(x+28,99,x+56,99,shade);}
   c.drawCircle(const Offset(296,48),15,Paint()..color=amber);rect(278,64,36,44,teal,r:15);rect(265,106,62,10,amber,r:4);
  }else{
   rect(18,17,86,78,const Color(0xff6c8b8b),r:4);rect(24,22,74,68,const Color(0xffa5c0b3),r:3);line(61,22,61,90,shade,width:2);line(24,55,98,55,shade,width:2);
   rect(116,16,104,24,shade,r:4);label('EMPFANG',138,21,font:13);
   c.drawCircle(const Offset(176,65),19,Paint()..color=const Color(0xffd3a180));c.drawArc(const Rect.fromLTWH(155,40,42,37),3.14,3.14,true,Paint()..color=const Color(0xff26313c));
   rect(151,84,50,42,teal,r:15);line(169,67,170,67,shade,width:2);line(182,67,183,67,shade,width:2);line(173,74,181,74,shade);
   rect(99,109,203,43,const Color(0xffb98f68),r:4);rect(94,103,213,11,amber,r:4);rect(119,119,157,25,const Color(0xff8f7257),r:3);
   rect(235,65,51,38,shade,r:4);rect(239,69,43,30,const Color(0xffb8d4c1),r:2);label(stage==3?'NR.':'A1',250,76,font:12,color:shade);rect(258,99,7,7,shade);
   rect(27,106,34,25,amber,r:5);for(int i=0;i<4;i++)c.drawOval(Rect.fromLTWH(22+i*8.0,82+i%2*5.0,16,28),Paint()..color=teal);
  }
  c.restore();
 }
 @override bool shouldRepaint(covariant ArrivalScenery old)=>old.stage!=stage;
}

class ArrivalMap extends StatelessWidget{
 const ArrivalMap({super.key,required this.store});final Progress store;
 static const stops=[(0.22,0.84),(0.73,0.73),(0.25,0.56),(0.72,0.43),(0.26,0.27),(0.72,0.15)];
 static const labels=['المدخل','الاستقبال','بطاقة الاسم','رقم التسجيل','الممر','القاعة'];
 static const symbols=[Icons.door_front_door_outlined,Icons.support_agent,Icons.badge_outlined,Icons.hearing_outlined,Icons.signpost_outlined,Icons.school_outlined];
 void open(BuildContext context,[int? station])=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ArrivalWorld(store:store,station:station)));
 @override Widget build(BuildContext context)=>ListenableBuilder(listenable:store,builder:(context,_){
  final mastered=store.arrivalMastered;
  return Scaffold(appBar:AppBar(title:const Text('خريطة مركز اللغة')),body:ListView(padding:const EdgeInsets.fromLTRB(18,8,18,24),children:[
   over('KHUTWA / CAMPUS 01'),gap(8),title('طريقك إلى الفصل',size:31),gap(4),small('اختر محطة لتتدرّب عليها أو خض الرحلة كاملة. لا تُفتح أي شهادة بمجرد اللعب.'),gap(16),
   ClipRRect(borderRadius:BorderRadius.circular(28),child:AspectRatio(aspectRatio:.91,child:LayoutBuilder(builder:(context,box){
    final width=box.maxWidth,height=box.maxHeight,buttonWidth=(width*.37).clamp(80.0,134.0).toDouble();
    return Stack(children:[
     Positioned.fill(child:CustomPaint(painter:ArrivalMapArt(stops))),
     for(int i=0;i<stops.length;i++)Positioned(left:stops[i].$1*width-buttonWidth/2,top:stops[i].$2*height-28,width:buttonWidth,child:Material(color:mastered.contains(i)?accent:const Color(0xff304d51),borderRadius:BorderRadius.circular(17),elevation:3,child:InkWell(key:ValueKey('arrival-map-stop-$i'),onTap:()=>open(context,i),borderRadius:BorderRadius.circular(17),child:Padding(padding:const EdgeInsets.symmetric(vertical:8,horizontal:4),child:Column(mainAxisSize:MainAxisSize.min,children:[
      Icon(mastered.contains(i)?Icons.check_circle_outline:symbols[i],size:23,color:mastered.contains(i)?bg:accent),
      Text(labels[i],maxLines:1,overflow:TextOverflow.ellipsis,textAlign:TextAlign.center,style:TextStyle(color:mastered.contains(i)?bg:white,fontSize:12,fontWeight:FontWeight.w700)),
     ]))))),
    ]);
   }))),gap(16),
   Row(children:[Expanded(child:title('جواز المحطات',size:21)),over('${mastered.length} / ${arrivalStages.length}')]),gap(7),
   LinearProgressIndicator(value:mastered.length/arrivalStages.length),gap(8),small(mastered.length==arrivalStages.length?'أتقنت كل محطات هذه المهمة دون مساعدة.':'تُختم المحطة فقط عند الإجابة الصحيحة دون مساعدة. الختم لا يغيّر علامة المنهج.'),gap(16),
   FilledButton(key:const ValueKey('arrival-start'),onPressed:()=>open(context),child:const Text('ابدأ الرحلة الكاملة')),
   if(store.arrivalBest!=null)...[gap(8),small('أفضل نتيجة للرحلة الكاملة: ${store.arrivalBest} / ${arrivalStages.length}')],
  ]));
 });
}
class ArrivalMapArt extends CustomPainter{
 const ArrivalMapArt(this.stops);final List<(double,double)> stops;
 @override void paint(Canvas canvas,Size size){
  final area=Offset.zero&size;
  canvas.drawRect(area,Paint()..shader=ui.Gradient.linear(Offset.zero,Offset(size.width,size.height),[const Color(0xff29454b),const Color(0xff172c38)]));
  final w=size.width,h=size.height;
  final grid=Paint()..color=const Color(0x207ba8aa)..strokeWidth=1;
  for(double x=0;x<w;x+=24){canvas.drawLine(Offset(x,0),Offset(x,h),grid);}
  for(double y=0;y<h;y+=24){canvas.drawLine(Offset(0,y),Offset(w,y),grid);}
  void room(double x,double y,double a,double b){final r=RRect.fromRectAndRadius(Rect.fromLTWH(x*w,y*h,a*w,b*h),const Radius.circular(13));canvas.drawRRect(r,Paint()..color=const Color(0x445d8d86));canvas.drawRRect(r,Paint()..color=const Color(0x557ba8aa)..style=PaintingStyle.stroke..strokeWidth=1.5);}
  room(.04,.68,.40,.28);room(.54,.60,.41,.25);room(.04,.43,.40,.24);room(.54,.30,.41,.23);room(.04,.13,.40,.24);room(.54,.03,.41,.22);
  final path=Path()..moveTo(stops.first.$1*w,stops.first.$2*h);
  for(int i=1;i<stops.length;i++){final a=stops[i-1],b=stops[i];path.cubicTo(.50*w,a.$2*h,.50*w,b.$2*h,b.$1*w,b.$2*h);}
  canvas.drawPath(path,Paint()..color=const Color(0xff121e27)..style=PaintingStyle.stroke..strokeWidth=20..strokeCap=StrokeCap.round);
  canvas.drawPath(path,Paint()..color=const Color(0xffadc3ac)..style=PaintingStyle.stroke..strokeWidth=2.5..strokeCap=StrokeCap.round);
  for(final point in stops){final o=Offset(point.$1*w,point.$2*h);canvas.drawCircle(o,32,Paint()..color=const Color(0x339de7b7));}
 }
 @override bool shouldRepaint(covariant ArrivalMapArt old)=>old.stops!=stops;
}
