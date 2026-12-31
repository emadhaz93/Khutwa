part of 'main.dart';

// Each scene is an original illustrated 2D room. Objects are real touch targets.
class CityObject{
  const CityObject(this.id,this.de,this.ar,this.icon,this.x,this.y,this.color);
  final String id,de,ar;
  final IconData icon;
  final double x,y;
  final Color color;
}
class CityRoom{
  const CityRoom(this.id,this.title,this.de,this.wall,this.floor,this.objects);
  final String id,title,de;
  final Color wall,floor;
  final List<CityObject> objects;
}
const cityRooms=[
  CityRoom('home','داخل المنزل','Wohnzimmer',Color(0xffedcfa9),Color(0xffbb8d69),[
    CityObject('sofa','das Sofa','الأريكة',Icons.weekend_outlined,.25,.67,Color(0xff9b6ab5)),
    CityObject('lamp','die Lampe','المصباح',Icons.lightbulb_outline,.79,.33,Color(0xffd69a42)),
    CityObject('book','das Buch','الكتاب',Icons.menu_book_outlined,.25,.30,Color(0xff537b9d)),
    CityObject('clock','die Uhr','الساعة',Icons.access_time,.75,.67,Color(0xff608d74)),
  ]),
  CityRoom('school','داخل الأكاديمية','Klassenzimmer',Color(0xffbad4ee),Color(0xff9ba9bc),[
    CityObject('board','die Tafel','السبورة',Icons.co_present_outlined,.24,.30,Color(0xff487a69)),
    CityObject('pen','der Stift','القلم',Icons.edit_outlined,.76,.30,Color(0xffcb9454)),
    CityObject('bag','die Tasche','الحقيبة',Icons.backpack_outlined,.24,.69,Color(0xff956ac0)),
    CityObject('chair','der Stuhl','الكرسي',Icons.chair_alt_outlined,.76,.69,Color(0xffa9734e)),
  ]),
  CityRoom('adventure','داخل بيت المغامرات','Abenteuerhaus',Color(0xffd4c5eb),Color(0xff9f91b4),[
    CityObject('map','die Karte','الخريطة',Icons.map_outlined,.25,.30,Color(0xffb18b48)),
    CityObject('key','der Schlüssel','المفتاح',Icons.vpn_key_outlined,.75,.30,Color(0xffa88139)),
    CityObject('case','der Koffer','حقيبة السفر',Icons.work_outline,.25,.69,Color(0xff986c4d)),
    CityObject('light','die Taschenlampe','المصباح اليدوي',Icons.flashlight_on_outlined,.75,.69,Color(0xff586f99)),
  ]),
  CityRoom('arcade','داخل صالة الألعاب','Spielhalle',Color(0xffefc0d5),Color(0xffb586b7),[
    CityObject('ball','der Ball','الكرة',Icons.sports_soccer,.25,.30,Color(0xff538d84)),
    CityObject('puzzle','das Puzzle','الأحجية',Icons.extension_outlined,.75,.30,Color(0xffa26eb5)),
    CityObject('screen','der Bildschirm','الشاشة',Icons.monitor_outlined,.25,.69,Color(0xff627cad)),
    CityObject('cup','der Pokal','الكأس',Icons.emoji_events_outlined,.75,.69,Color(0xffb48a3a)),
  ]),
  CityRoom('media','داخل الاستوديو','Radiostudio',Color(0xffb9dde0),Color(0xff90a6ae),[
    CityObject('radio','das Radio','الراديو',Icons.radio_outlined,.25,.30,Color(0xff7b6c9f)),
    CityObject('microphone','das Mikrofon','الميكروفون',Icons.mic_none,.75,.30,Color(0xff577b8e)),
    CityObject('headphones','der Kopfhörer','سماعة الرأس',Icons.headphones_outlined,.25,.69,Color(0xffa87962)),
    CityObject('camera','die Kamera','الكاميرا',Icons.photo_camera_outlined,.75,.69,Color(0xff537e87)),
  ]),
  CityRoom('work','داخل المكتب','Büro',Color(0xffc6e0c2),Color(0xff9bb19c),[
    CityObject('computer','der Computer','الحاسوب',Icons.computer_outlined,.25,.30,Color(0xff58789d)),
    CityObject('calendar','der Kalender','التقويم',Icons.calendar_month_outlined,.75,.30,Color(0xffae7657)),
    CityObject('phone','das Telefon','الهاتف',Icons.phone_outlined,.25,.69,Color(0xff68876d)),
    CityObject('document','das Dokument','الوثيقة',Icons.description_outlined,.75,.69,Color(0xff9673a5)),
  ]),
];
String cityObjectId(CityRoom room,CityObject object)=>'${room.id}:${object.id}';
String cityRoomKey(CityRoom room)=>'studio.lina.room.v1.${room.id}';
String linaCityDailyRoomKey(CityRoom room)=>'studio.lina.room.last-completed.v1.${room.id}';
List<CityRoom> linaCityDailyRooms(DateTime date){
  final day=DateTime.utc(date.year,date.month,date.day).difference(DateTime.utc(2026,1,1)).inDays;
  final start=(day*3)%cityRooms.length;
  return List.generate(3,(i)=>cityRooms[(start+i)%cityRooms.length]);
}
bool linaCityRoomToday(Learning l,CityRoom room,DateTime date)=>l.prefs.getString(linaCityDailyRoomKey(room))==Learning.date(date);
bool cityRoomDone(Learning l,CityRoom room)=>l.prefs.getBool(cityRoomKey(room))==true;
List<CityObject> cityRoomQueue(Learning l,CityRoom room){
  final items=List<CityObject>.of(room.objects);
  items.sort((a,b){
    int rank(CityObject o)=>switch(academyLastAnswer(l,'city_objects',cityObjectId(room,o))){false=>0,null=>1,true=>2};
    final n=rank(a).compareTo(rank(b));
    return n!=0?n:room.objects.indexOf(a).compareTo(room.objects.indexOf(b));
  });
  return items;
}
Future<void> saveCityRoom(Learning l,CityRoom room,Set<String> solved,{DateTime? now})async{
  if(!room.objects.every((o)=>solved.contains(o.id)))throw StateError('Incomplete room');
  if(!await l.prefs.setBool(cityRoomKey(room),true))throw StateError('Save failed');
  if(!await l.prefs.setString(linaCityDailyRoomKey(room),Learning.date(now??DateTime.now())))throw StateError('Daily save failed');
}
class AcademyCityRoom extends StatefulWidget{
  const AcademyCityRoom({super.key,required this.l,required this.room});
  final Learning l;
  final CityRoom room;
  @override State<AcademyCityRoom> createState()=>_AcademyCityRoomState();
}
class _AcademyCityRoomState extends State<AcademyCityRoom>{
  bool hunt=false,busy=false,done=false;
  final seen=<String>{},solved=<String>{};
  CityObject? selected;
  late List<CityObject> queue=cityRoomQueue(widget.l,widget.room);
  String feedback='';
  int at=0,tries=0;
  CityObject? get target=>hunt&&!done&&at<queue.length?queue[at]:null;
  Future<void> tap(CityObject object)async{
    if(busy||done)return;
    if(!hunt){setState((){selected=object;seen.add(object.id);});return;}
    final current=target;if(current==null)return;
    final right=object.id==current.id;
    setState(()=>busy=true);
    try{
      await saveAcademyAnswer(widget.l,'city_objects',cityObjectId(widget.room,current),right);
      if(!mounted)return;
      setState((){tries++;selected=object;feedback=right?'أحسنت! ${object.de}':'هذا ${object.de}، والمطلوب ${current.de}. حاول مرة أخرى.';});
      if(right){
        final next={...solved,object.id};
        final finished=next.length==widget.room.objects.length;
        if(finished)await saveCityRoom(widget.l,widget.room,next);
        if(mounted)setState((){solved.add(object.id);at++;done=finished;});
      }
    }catch(_){if(mounted)setState(()=>feedback='تعذّر حفظ النتيجة. حاول مرة أخرى.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  void start(){setState((){hunt=true;done=false;selected=null;solved.clear();queue=cityRoomQueue(widget.l,widget.room);at=0;tries=0;feedback='';});}
  @override Widget build(BuildContext context){
    final room=widget.room,obj=selected,goal=target;
    return Scaffold(appBar:AppBar(title:Text(room.title)),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(14),children:[
      heading(room.de),caption(hunt?'ابحث عن الشيء المطلوب والمس صورته.':'استكشف الغرفة: المس كل شيء لتتعلم اسمه.'),
      if(goal!=null)GlassPanel(child:Row(children:[Expanded(child:german('Finde: ${goal.de}',size:24)),IconButton(tooltip:'استمع إلى الكلمة',onPressed:()=>speak(context,goal.de),icon:const Icon(Icons.volume_up_outlined))])),
      const SizedBox(height:8),
      ClipRRect(borderRadius:BorderRadius.circular(20),child:AspectRatio(aspectRatio:1.12,child:LayoutBuilder(builder:(context,box){
        final w=box.maxWidth,h=box.maxHeight,tile=math.min(w*.30,h*.35);
        return Stack(children:[
          Positioned.fill(child:CustomPaint(painter:_CityRoomPainter(room))),
          for(final o in room.objects)Positioned(left:o.x*w-tile/2,top:o.y*h-tile/2,width:tile,height:tile,child:Semantics(
            button:true,label:o.ar,selected:obj==o,child:InkWell(
              key:ValueKey('room-object:${o.id}'),onTap:busy||done?null:()=>tap(o),borderRadius:BorderRadius.circular(16),
              child:AnimatedContainer(duration:MediaQuery.disableAnimationsOf(context)?Duration.zero:const Duration(milliseconds:160),
                decoration:BoxDecoration(color:o.color.withValues(alpha:.94),borderRadius:BorderRadius.circular(16),
                  border:Border.all(color:obj==o?const Color(0xffffe6a1):Colors.white.withValues(alpha:.65),width:obj==o?3:1.5),
                  boxShadow:const [BoxShadow(color:Color(0x44000000),offset:Offset(3,5),blurRadius:4)]),
                child:Stack(children:[
                  Center(child:Icon(o.icon,color:Colors.white,size:tile*.57)),
                  if((!hunt&&seen.contains(o.id))||(hunt&&solved.contains(o.id)))const Positioned(top:5,right:5,child:Icon(Icons.check_circle,color:Color(0xffffe6a1),size:19)),
                ]),
              ),
            ),
          )),
        ]);
      }))),
      const SizedBox(height:10),
      if(!hunt)...[
        progress(seen.length/room.objects.length),caption('${seen.length}/${room.objects.length} أشياء اكتشفتها'),
        if(obj!=null)GlassPanel(child:Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[german(obj.de,size:24),Text(obj.ar)])),IconButton(tooltip:'انطق الاسم',onPressed:()=>speak(context,obj.de),icon:const Icon(Icons.volume_up_outlined))])),
        PrismAction(label:'ابدأ تحدّي الأشياء',icon:Icons.search,onTap:seen.length==room.objects.length?start:null),
      ]else...[
        progress(solved.length/room.objects.length),caption('${solved.length}/${room.objects.length} · ${tries} محاولات'),
        if(feedback.isNotEmpty)Text(feedback),
        if(done)...[
          LinaCoach(title:'استكشفت المبنى!',message:'وجدت جميع الأشياء المطلوبة. تم حفظ الإنجاز في تقدمك.',mood:'cheer'),
          PrismAction(label:'أعد التحدّي',icon:Icons.refresh,onTap:start),
        ],
        TextButton(onPressed:busy?null:()=>setState((){hunt=false;done=false;selected=null;feedback='';}),child:const Text('العودة إلى الاستكشاف')),
      ],
      if(busy)const LinearProgressIndicator(),
      caption('الأشياء رسومات رمزية تعليمية، والنتيجة تقيس التعرّف على هذه الكلمات فقط.'),
    ])));
  }
}
class _CityRoomPainter extends CustomPainter{
  const _CityRoomPainter(this.room);
  final CityRoom room;
  @override void paint(Canvas c,Size s){
    final p=Paint()..isAntiAlias=true;
    void box(Rect r,Color color,double radius){p.color=color;c.drawRRect(RRect.fromRectAndRadius(r,Radius.circular(radius)),p);}
    final w=s.width,h=s.height;
    p.shader=LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color.lerp(room.wall,Colors.white,.40)!,room.wall]).createShader(Rect.fromLTWH(0,0,w,h*.58));
    c.drawRect(Rect.fromLTWH(0,0,w,h*.58),p);p.shader=null;
    box(Rect.fromLTWH(0,h*.58,w,h*.42),room.floor,0);
    p.color=room.floor.withValues(alpha:.8);p.strokeWidth=1;
    for(int i=0;i<7;i++){c.drawLine(Offset(w*.5+(i-3)*w*.08,h*.58),Offset((i-1)*w*.25,h),p);}
    box(Rect.fromLTWH(w*.39,h*.09,w*.22,h*.28),const Color(0xfff4e6d1),5);
    box(Rect.fromLTWH(w*.405,h*.105,w*.19,h*.25),const Color(0xff94c9e2),3);
    p.color=const Color(0xfff4e6d1);p.strokeWidth=3;
    c.drawLine(Offset(w*.5,h*.10),Offset(w*.5,h*.36),p);
    c.drawLine(Offset(w*.405,h*.23),Offset(w*.595,h*.23),p);
    box(Rect.fromLTWH(w*.07,h*.52,w*.86,h*.045),Color.lerp(room.floor,Colors.black,.2)!,4);
    box(Rect.fromLTWH(w*.34,h*.73,w*.32,h*.20),room.wall.withValues(alpha:.8),16);
    p.color=const Color(0x33ffffff);p.style=PaintingStyle.stroke;p.strokeWidth=2;
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*.36,h*.75,w*.28,h*.16),const Radius.circular(12)),p);p.style=PaintingStyle.fill;
    // Distinct trim and wall emblem by district.
    box(Rect.fromLTWH(w*.05,h*.04,w*.90,h*.024),Color.lerp(room.wall,Colors.black,.16)!,2);
    box(Rect.fromLTWH(w*.05,h*.94,w*.90,h*.018),Color.lerp(room.floor,Colors.white,.2)!,2);
  }
  @override bool shouldRepaint(covariant _CityRoomPainter oldDelegate)=>oldDelegate.room!=room;
}
