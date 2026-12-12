part of 'main.dart';

// Original finite-state spatial puzzle. No lesson grade or paid currency.
class DeliveryMission{
 const DeliveryMission(this.id,this.title,this.instruction,this.translation,this.start,this.pickup,this.destination,this.blocked,this.budget,this.pickupName,this.destinationName);
 final String id,title,instruction,translation,pickupName,destinationName;
 final int start,pickup,destination,budget;
 final Set<int> blocked;
}
const deliveryMissions=[
 DeliveryMission('bread','توصيل الخبز','Hole das Brot in der Bäckerei ab. Bring es danach zum Haus.','خذ الخبز من المخبز، ثم أوصله إلى المنزل.',12,2,15,{5,9},10,'Bäckerei','Haus'),
 DeliveryMission('books','كتب إلى المدرسة','Hole das Paket an der Bibliothek ab. Bring es zur Schule. Vermeide die Baustellen.','خذ الطرد من المكتبة وأوصله إلى المدرسة. تجنب مواقع البناء.',0,7,14,{2,6,10},12,'Bibliothek','Schule'),
 DeliveryMission('station','مهمة محطة القطار','Hole die Unterlagen im Büro ab und bringe sie zum Bahnhof. Plane einen kurzen Weg.','خذ المستندات من المكتب وأوصلها إلى محطة القطار. خطط لمسار قصير.',15,4,3,{6,9,13},11,'Büro','Bahnhof'),
];
class DeliveryBoard{
 DeliveryBoard(this.mission):position=mission.start;
 final DeliveryMission mission;
 int position,moves=0;
 final visited=<int>{};
 bool loaded=false,delivered=false;
 int get remaining=>mission.budget-moves;
 bool get exhausted=>remaining==0&&!delivered;
 bool adjacent(int n)=>n>=0&&n<16&&((position~/4-n~/4).abs()+(position%4-n%4).abs()==1);
 bool canMove(int n)=>!delivered&&!exhausted&&adjacent(n)&&!mission.blocked.contains(n);
 bool move(int n){
  if(!canMove(n))return false;
  visited.add(position);position=n;moves++;
  if(n==mission.pickup)loaded=true;
  if(n==mission.destination&&loaded)delivered=true;
  return true;
 }
}
class DeliveryGameEntry extends StatelessWidget{
 const DeliveryGameEntry({super.key,required this.onTap});final VoidCallback onTap;
 @override Widget build(BuildContext context)=>Material(color:navy,borderRadius:BorderRadius.circular(22),clipBehavior:Clip.antiAlias,child:InkWell(onTap:onTap,child:Padding(padding:const EdgeInsets.all(14),child:Row(children:[
  SizedBox(width:86,height:86,child:CustomPaint(painter:DeliveryTileArt(index:2,current:true,blocked:false,pickup:false,destination:false,loaded:true))),
  const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   const Text('KHUTWA / QUEST',style:TextStyle(color:gold,fontSize:10,letterSpacing:1.2,fontWeight:FontWeight.w700)),
   const SizedBox(height:5),const Text('مهمة التوصيل',style:TextStyle(color:Colors.white,fontSize:21,fontWeight:FontWeight.w800)),
   const SizedBox(height:4),const Text('خطط لمسارك واجمع الطرد وسلّمه.',style:TextStyle(color:Colors.white70,fontSize:12)),
   const SizedBox(height:8),const Text('ابدأ المغامرة ←',style:TextStyle(color:gold,fontWeight:FontWeight.w800,fontSize:12)),
  ])),
 ]))));
}
class DeliveryGamePage extends StatefulWidget{
 const DeliveryGamePage({super.key,this.learning});final Learning? learning;@override State<DeliveryGamePage> createState()=>_DeliveryGamePageState();
}
class _DeliveryGamePageState extends State<DeliveryGamePage>{
 int at=0;late DeliveryBoard board=DeliveryBoard(deliveryMissions[0]);
 bool translation=false,saving=false,saveFailed=false;
 Future<void> saveResult()async{
  final learning=widget.learning;if(learning==null||saving||!board.delivered)return;
  setState((){saving=true;saveFailed=false;});
  try{await learning.saveDelivery(board.mission.id,board.moves);}catch(_){if(mounted)setState(()=>saveFailed=true);}
  finally{if(mounted)setState(()=>saving=false);}
 }
 void move(int i){setState(()=>board.move(i));if(board.delivered)saveResult();}
 void reset()=>setState((){board=DeliveryBoard(deliveryMissions[at]);translation=false;saveFailed=false;});
 void next()=>setState((){at=(at+1)%deliveryMissions.length;board=DeliveryBoard(deliveryMissions[at]);translation=false;saveFailed=false;});
 String label(int i){
  if(board.position==i)return 'موقعك الحالي';
  if(board.mission.blocked.contains(i))return 'طريق مغلق';
  if(i==board.mission.pickup)return 'استلام الطرد، ${board.mission.pickupName}';
  if(i==board.mission.destination)return 'وجهة التسليم، ${board.mission.destinationName}';
  return 'شارع';
 }
 @override Widget build(BuildContext context){
  final m=board.mission;
  return Scaffold(appBar:AppBar(title:const Text('مهمة التوصيل')),body:ListView(padding:const EdgeInsets.all(14),children:[
   Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    caption('QUEST 0${at+1} / ${deliveryMissions.length}'),heading(m.title),
   ])),Text('${board.remaining}',style:const TextStyle(fontFamily:'NotoSans',fontWeight:FontWeight.w800,fontSize:32,color:teal)),const SizedBox(width:4),caption('خطوات\nمتبقية')]),
   if(widget.learning!=null)...[const SizedBox(height:6),caption('أفضل نتيجة: ${widget.learning!.deliveryBest[m.id]?.toString()??'لم تُكمل بعد'} · ${widget.learning!.deliveryBest.length} / ${deliveryMissions.length} مهام مكتملة')],
   const SizedBox(height:8),panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    german(m.instruction,size:17),
    Wrap(spacing:8,children:[
     TextButton.icon(onPressed:()=>speak(context,m.instruction),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع')),
     TextButton(onPressed:()=>setState(()=>translation=!translation),child:Text(translation?'إخفاء الترجمة':'إظهار الترجمة')),
    ]),
    if(translation)Text(m.translation),
   ])),
   const SizedBox(height:10),
   Row(children:[
    Expanded(child:Text(board.loaded?'✓ تم استلام الطرد':'1 · استلم الطرد',style:TextStyle(fontWeight:FontWeight.w800,color:board.loaded?teal:muted,fontSize:12))),
    Expanded(child:Text(board.delivered?'✓ تم التسليم':'2 · أوصل الطرد',style:TextStyle(fontWeight:FontWeight.w800,color:board.delivered?teal:muted,fontSize:12))),
   ]),
   const SizedBox(height:8),
   Directionality(textDirection:TextDirection.ltr,child:Container(
    padding:const EdgeInsets.all(8),
    decoration:BoxDecoration(color:navy,borderRadius:BorderRadius.circular(20)),
    child:LayoutBuilder(builder:(context,c){
      final tile=(c.maxWidth-12)/4;
      final duration=MediaQuery.of(context).disableAnimations?Duration.zero:const Duration(milliseconds:190);
      return SizedBox(height:tile*4+12,child:Stack(children:[
        Positioned.fill(child:GridView.builder(
          physics:const NeverScrollableScrollPhysics(),padding:EdgeInsets.zero,itemCount:16,
          gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:4,mainAxisSpacing:4,crossAxisSpacing:4),
          itemBuilder:(context,i){
            final current=board.position==i,blocked=m.blocked.contains(i),reachable=board.canMove(i);
            final marked=i==m.pickup||i==m.destination;
            return Semantics(button:reachable,selected:current,label:'${label(i)}، صف ${i~/4+1} عمود ${i%4+1}',child:Material(
              color:Colors.transparent,borderRadius:BorderRadius.circular(10),clipBehavior:Clip.antiAlias,
              child:InkWell(key:ValueKey('delivery-cell-$i'),onTap:reachable?()=>move(i):null,
                child:AnimatedContainer(duration:duration,color:current?gold:blocked?const Color(0xff45595a):reachable?const Color(0xffd7e8dd):board.visited.contains(i)?const Color(0xffadc7b8):const Color(0xff78968f),
                  child:Stack(fit:StackFit.expand,children:[
                    if(!current)Padding(padding:EdgeInsets.only(bottom:marked?15:0),child:CustomPaint(painter:DeliveryTileArt(index:i,current:false,blocked:blocked,pickup:i==m.pickup,destination:i==m.destination,loaded:board.loaded))),
                    if(marked)Positioned(left:2,right:2,bottom:2,child:DecoratedBox(
                      decoration:BoxDecoration(color:navy,borderRadius:BorderRadius.circular(4)),
                      child:Padding(padding:const EdgeInsets.symmetric(horizontal:2,vertical:2),child:FittedBox(fit:BoxFit.scaleDown,child:Text(i==m.pickup?m.pickupName:m.destinationName,style:const TextStyle(color:Colors.white,fontSize:11,fontFamily:'NotoSans',fontWeight:FontWeight.w700)))))),
                    if(reachable)const Positioned(top:4,right:4,child:Icon(Icons.circle,size:7,color:teal)),
                  ]),
                ),
              ),
            ));
          },
        )),
        AnimatedPositioned(
          key:const ValueKey('delivery-vehicle'),
          duration:duration,curve:Curves.easeOutCubic,
          left:(board.position%4)*(tile+4),top:(board.position~/4)*(tile+4),
          width:tile,height:tile,
          child:IgnorePointer(child:ExcludeSemantics(child:Padding(
            padding:EdgeInsets.only(bottom:board.position==m.pickup||board.position==m.destination?15:0),
            child:CustomPaint(painter:DeliveryTileArt(index:board.position,current:true,blocked:false,pickup:false,destination:false,loaded:board.loaded)),
          ))),
        ),
      ]));
    }),
   )),
   const SizedBox(height:10),
   Row(children:[
    Expanded(child:Text('01 · ${m.pickupName}',textDirection:TextDirection.ltr,style:const TextStyle(fontFamily:'NotoSans',fontSize:13,fontWeight:FontWeight.w800,color:teal))),
    const Icon(Icons.arrow_forward_rounded,size:18,color:muted),
    Expanded(child:Text('02 · ${m.destinationName}',textDirection:TextDirection.ltr,textAlign:TextAlign.end,style:const TextStyle(fontFamily:'NotoSans',fontSize:13,fontWeight:FontWeight.w800,color:teal))),
   ]),
   const SizedBox(height:8),
   if(board.delivered)...[panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('أحسنت! أوصلت الطرد بنجاح.'),caption('عدد الخطوات: ${board.moves}'),if(saving)caption('جارٍ حفظ النتيجة…'),if(saveFailed)...[caption('تعذر حفظ النتيجة. حاول مجددًا.'),TextButton(onPressed:saveResult,child:const Text('إعادة الحفظ'))]else if(widget.learning!=null&&!saving)caption('تم حفظ أفضل نتيجة')]),color:mint),const SizedBox(height:8),fullButton(at+1<deliveryMissions.length?'المهمة التالية':'إنهاء المغامرة',saving||saveFailed?null:at+1<deliveryMissions.length?next:()=>Navigator.pop(context,true))]
   else if(board.exhausted)...[panel(const Text('نفدت الخطوات. جرّب مسارًا أقصر.'),color:const Color(0xffffeee4))]
   else caption('اضغط على مربع مجاور. لا يمكنك عبور مواقع البناء. الوصول إلى الوجهة قبل جمع الطرد لا يكمل المهمة.'),
   TextButton(onPressed:saving?null:reset,child:const Text('إعادة المهمة')),
   caption('مغامرة تخطيط فردية دون مؤقت أو شراء. تحفظ أفضل نتيجة في ملف تقدمك دون تغيير درجات الدروس أو نقاط الخبرة.'),
  ]));
 }
}
class DeliveryTileArt extends CustomPainter{
 const DeliveryTileArt({required this.index,required this.current,required this.blocked,required this.pickup,required this.destination,required this.loaded});
 final int index;final bool current,blocked,pickup,destination,loaded;
 @override void paint(Canvas c,Size s){
  c.save();final k=math.min(s.width,s.height)/100;c.translate((s.width-100*k)/2,(s.height-100*k)/2);c.scale(k,k);
  void poly(List<Offset> vertices,Color color){final p=Path()..moveTo(vertices.first.dx,vertices.first.dy);for(final v in vertices.skip(1)){p.lineTo(v.dx,v.dy);}p.close();c.drawPath(p,Paint()..color=color);}
  void block(double x,double y,double w,double h,Color top,Color front){
   final a=Offset(x,y),b=Offset(x+w,y-12),d=Offset(x+w+17,y-2),e=Offset(x+17,y+10),lift=Offset(0,-h);
   poly([a,e,e+lift,a+lift],front);poly([e,d,d+lift,e+lift],Color.lerp(front,Colors.black,.2)!);poly([a+lift,b+lift,d+lift,e+lift],top);
  }
  if(current){
   c.drawOval(const Rect.fromLTWH(16,71,67,14),Paint()..color=const Color(0x550c2225));
   block(18,62,40,20,const Color(0xfff1d78d),const Color(0xff176358));
   c.drawCircle(const Offset(34,77),8,Paint()..color=navy);c.drawCircle(const Offset(70,70),8,Paint()..color=navy);
   if(loaded)block(36,46,19,15,const Color(0xffffe6a4),const Color(0xffb88642));
  }else if(blocked){
   for(int i=0;i<3;i++){block(14.0+i*16,70-i*8.0,15,12,gold,const Color(0xffa16a3d));}
  }else if(pickup||destination){
   block(15,72,47,37,pickup?gold:const Color(0xff8ccfbc),const Color(0xff23504b));
   c.drawCircle(const Offset(64,31),11,Paint()..color=pickup?const Color(0xffc6a5ff):gold);
  }else{
   block(20,70,33,16+(index%3)*8.0,const Color(0xffc1e0d2),const Color(0xff477f73));
   c.drawCircle(const Offset(78,77),8,Paint()..color=const Color(0xff23504b));
  }
  c.restore();
 }
 @override bool shouldRepaint(covariant DeliveryTileArt old)=>old.index!=index||old.current!=current||old.blocked!=blocked||old.pickup!=pickup||old.destination!=destination||old.loaded!=loaded;
}
