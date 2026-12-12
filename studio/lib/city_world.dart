part of 'main.dart';

class CityDistrict {
  const CityDistrict(this.name,this.de,this.goal,this.ids,this.color,this.icon);
  final String name,de,goal;
  final List<String> ids;
  final Color color;
  final IconData icon;
  List<Scenario> get missions=>ids.map((id)=>scenarios.firstWhere((s)=>s.id==id)).toList();
  int mastered(Learning l)=>missions.where((s)=>(l.conversations[s.id]??0)>=s.turns.length).length;
}
const cityDistricts=[
  CityDistrict('المقهى والساحة','Café & Platz','تعارف واطلب الطعام والشراب.',['intro','order','bakery'],Color(0xffc77c45),Icons.coffee_rounded),
  CityDistrict('محطة السفر','Bahnhof','اطلب تذكرة واعثر على وجهتك وسجّل الوصول.',['travel','directions','hotel'],Color(0xff417eac),Icons.train_rounded),
  CityDistrict('حي السكن','Wohnviertel','ابحث عن شقة واتفق على إصلاح.',['housing','repair'],Color(0xffb46e54),Icons.home_rounded),
  CityDistrict('مركز الخدمات','Stadtzentrum','تسوّق واحجز موعدًا وتحدث مع الطبيب.',['doctor','appointment','shop','return'],Color(0xff508c78),Icons.local_hospital_rounded),
  CityDistrict('حي الأعمال','Arbeitswelt','تقدّم للعمل وناقش المقترحات والشكاوى.',['work','meeting','complaint'],Color(0xff6876a5),Icons.business_center_rounded),
  CityDistrict('الحرم الجامعي','Campus','اختر دورة وناقش بحثًا وحججًا متقدمة.',['course','seminar','debate'],Color(0xff96804c),Icons.school_rounded),
];
class CityWorld extends StatefulWidget{
  const CityWorld({super.key,required this.l});final Learning l;
  @override State<CityWorld> createState()=>_CityWorldState();
}
class _CityWorldState extends State<CityWorld>{
  Future<void> visit(CityDistrict d)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>DistrictPage(l:widget.l,district:d)));
    if(mounted)setState((){});
  }
  @override Widget build(BuildContext context){
    final done=cityDistricts.fold<int>(0,(n,d)=>n+d.mastered(widget.l));
    return Scaffold(appBar:AppBar(title:const Text('عالم خطوة')),body:ListView(padding:const EdgeInsets.all(14),children:[
      Container(padding:const EdgeInsets.all(17),decoration:BoxDecoration(borderRadius:BorderRadius.circular(22),gradient:const LinearGradient(colors:[navy,deepTeal])),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('مدينتك الألمانية',style:TextStyle(fontSize:24,fontWeight:FontWeight.w800,color:Colors.white)),
        const SizedBox(height:5),const Text('اختَر مبنى، وادخل إلى مهمة لغوية حقيقية.',style:TextStyle(color:Colors.white70)),
        const SizedBox(height:12),progress(done/scenarios.length),const SizedBox(height:5),
        Text('$done / ${scenarios.length} مهمة بإجابات صحيحة كاملة',style:const TextStyle(color:Colors.white,fontSize:12))
      ])),
      const SizedBox(height:12),
      ClipRRect(borderRadius:BorderRadius.circular(22),child:LayoutBuilder(builder:(context,c){
        final w=c.maxWidth;
        final height=w<310?600.0:564.0;
        final h=height/3;
        final tileWidth=(w-48)/2;
        return SizedBox(height:height,child:Stack(children:[
          const Positioned.fill(child:CustomPaint(painter:CityStreetPainter())),
          for(int i=0;i<cityDistricts.length;i++)
            Positioned(left:12+(i%2)*(tileWidth+24),top:9+(i~/2)*h,width:tileWidth,height:h-18,
              child:DistrictBuilding(district:cityDistricts[i],index:i,done:cityDistricts[i].mastered(widget.l),onTap:()=>visit(cityDistricts[i])))
        ]));
      })),
      const SizedBox(height:12),DeliveryGameEntry(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>DeliveryGamePage(learning:widget.l)))),const SizedBox(height:12),caption('تُحتسب المهمة متقنة عند الحصول على جميع الردود الصحيحة في المحادثة. لا تُمنح إنجازات لمجرد زيارة المبنى. تستطيع دخول جميع الأحياء دون قفل أو شراء.')
    ]));
  }
}
class DistrictBuilding extends StatelessWidget{
  const DistrictBuilding({super.key,required this.district,required this.index,required this.done,required this.onTap});
  final CityDistrict district;final int index,done;final VoidCallback onTap;
  @override Widget build(BuildContext context)=>Semantics(button:true,label:'زيارة ${district.name}، $done من ${district.ids.length} مهام',child:Material(color:Colors.transparent,child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(17),child:Column(children:[
    Expanded(child:Stack(children:[
      Positioned.fill(child:CustomPaint(painter:CityBuildingPainter(index,district.color))),
      Positioned(top:3,right:2,child:Container(padding:const EdgeInsets.all(5),decoration:BoxDecoration(color:done==district.ids.length?teal:Colors.white,shape:BoxShape.circle),child:Icon(done==district.ids.length?Icons.check_rounded:district.icon,color:done==district.ids.length?Colors.white:district.color,size:19)))
    ])),
    Container(width:double.infinity,padding:const EdgeInsets.symmetric(horizontal:3,vertical:5),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(12),boxShadow:const [BoxShadow(color:Color(0x222d514a),blurRadius:4,offset:Offset(0,2))]),child:Column(children:[
      Text(district.name,textAlign:TextAlign.center,maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(color:ink,fontWeight:FontWeight.w800,fontSize:12)),
      Text(district.de,textDirection:TextDirection.ltr,textAlign:TextAlign.center,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontFamily:'NotoSans',fontSize:10,color:muted)),
      Text('$done / ${district.ids.length}',textDirection:TextDirection.ltr,style:const TextStyle(fontFamily:'NotoSans',fontWeight:FontWeight.w700,fontSize:11,color:teal))
    ]))
  ]))));
}
class CityStreetPainter extends CustomPainter{
  const CityStreetPainter();
  @override void paint(Canvas canvas,Size size){
    final w=size.width,h=size.height;
    canvas.drawRect(Offset.zero&size,Paint()..color=const Color(0xffcde4cf));
    for(int i=0;i<3;i++){
      final y=i*h/3;
      for(int j=0;j<2;j++){
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(j*w/2+7,y+5,w/2-14,h/3-12),const Radius.circular(17)),Paint()..color=const Color(0xffe4efdc));
      }
    }
    final road=Paint()..color=const Color(0xff839b99)..strokeWidth=20..strokeCap=StrokeCap.round;
    canvas.drawLine(Offset(w/2,0),Offset(w/2,h),road);
    for(int i=1;i<3;i++){canvas.drawLine(Offset(0,h*i/3),Offset(w,h*i/3),road);}
    final marks=Paint()..color=const Color(0xfff8f5da)..strokeWidth=1.8;
    for(double y=6;y<h;y+=18){canvas.drawLine(Offset(w/2,y),Offset(w/2,y+8),marks);}
    for(int i=1;i<3;i++){for(double x=5;x<w;x+=18){canvas.drawLine(Offset(x,h*i/3),Offset(x+8,h*i/3),marks);}}
    for(final x in [5.0,w-5]){
      for(double y=30;y<h;y+=43){
        canvas.drawCircle(Offset(x,y),5,Paint()..color=const Color(0xff71ae85));
        canvas.drawCircle(Offset(x-1,y-2),3,Paint()..color=const Color(0xff9ccc99));
      }
    }
  }
  @override bool shouldRepaint(covariant CityStreetPainter oldDelegate)=>false;
}
class CityBuildingPainter extends CustomPainter{
  const CityBuildingPainter(this.index,this.accent);final int index;final Color accent;
  @override void paint(Canvas canvas,Size size){
    canvas.save();canvas.scale(size.width/140,size.height/114);
    final dark=Color.lerp(accent,Colors.black,.22)!;
    final light=Color.lerp(accent,Colors.white,.60)!;
    void rect(double x,double y,double w,double h,Color c,{double r=0}){
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x,y,w,h),Radius.circular(r)),Paint()..color=c);
    }
    void poly(List<Offset> pts,Color c){final p=Path()..moveTo(pts.first.dx,pts.first.dy);for(final q in pts.skip(1)){p.lineTo(q.dx,q.dy);}p.close();canvas.drawPath(p,Paint()..color=c);}
    void window(double x,double y,double w,double h){
      rect(x-1,y-1,w+2,h+2,const Color(0xfffff6e3),r:1);
      rect(x,y,w,h,const Color(0xff91c6d5),r:1);
      rect(x+w/2-.6,y,1.2,h,Colors.white);
      rect(x,y+h/2-.6,w,1.2,Colors.white);
    }
    canvas.drawOval(const Rect.fromLTWH(5,94,131,14),Paint()..color=const Color(0x24436851));
    rect(18,89,105,9,const Color(0xffafc7aa),r:3);
    if(index==1){
      rect(13,43,114,47,light,r:3);rect(10,38,120,8,dark,r:3);
      rect(52,14,36,29,accent,r:2);rect(49,12,42,7,dark,r:2);
      canvas.drawCircle(const Offset(70,29),9,Paint()..color=Colors.white);
      canvas.drawLine(const Offset(70,29),const Offset(70,23),Paint()..color=navy..strokeWidth=1.5);
      canvas.drawLine(const Offset(70,29),const Offset(75,30),Paint()..color=navy..strokeWidth=1.5);
      for(int x=0;x<4;x++){window(20+x*25.0,51,16,18);}
      rect(56,71,28,19,dark,r:2);
    }else if(index==4){
      rect(30,13,80,79,light,r:3);rect(25,9,90,6,dark,r:2);
      for(int row=0;row<4;row++){for(int col=0;col<3;col++){window(39+col*21.0,20+row*15.0,13,10);}}
      rect(61,78,18,14,dark,r:2);
    }else if(index==5){
      rect(19,35,102,57,light,r:2);
      poly(const [Offset(12,36),Offset(70,8),Offset(128,36)],dark);
      rect(16,34,108,6,accent);
      for(int col=0;col<4;col++){rect(27+col*25.0,40,9,46,const Color(0xffffedcb));}
      rect(59,49,22,38,dark,r:1);rect(13,87,114,5,accent);rect(9,93,122,4,dark);
    }else{
      rect(23,40,94,52,light,r:2);
      poly(const [Offset(15,42),Offset(70,10),Offset(125,42)],dark);
      rect(19,39,102,6,accent,r:1);
      if(index==3){
        rect(52,44,36,20,Colors.white,r:3);rect(67,47,6,14,const Color(0xffd55555));rect(63,51,14,6,const Color(0xffd55555));
        window(30,53,16,17);window(94,53,16,17);rect(60,72,20,20,dark,r:2);
      }else if(index==0){
        window(32,53,25,21);window(83,53,25,21);rect(61,60,18,32,dark,r:2);
        for(int j=0;j<8;j++){rect(25+j*11.0,45,11,8,j.isEven?accent:const Color(0xffffefd7),r:1);}
        rect(9,82,27,4,dark,r:2);rect(21,86,3,10,dark);rect(104,82,27,4,dark,r:2);rect(117,86,3,10,dark);
      }else{
        window(33,50,20,19);window(87,50,20,19);
        rect(60,65,20,27,dark,r:2);window(62,33,16,13);rect(96,17,8,17,accent);
        for(int j=0;j<3;j++){rect(25+j*10.0,83,8,8,const Color(0xff73a77d),r:3);}
      }
    }
    canvas.restore();
  }
  @override bool shouldRepaint(covariant CityBuildingPainter oldDelegate)=>oldDelegate.index!=index||oldDelegate.accent!=accent;
}
class DistrictPage extends StatefulWidget{
  const DistrictPage({super.key,required this.l,required this.district});final Learning l;final CityDistrict district;
  @override State<DistrictPage> createState()=>_DistrictPageState();
}
class _DistrictPageState extends State<DistrictPage>{
  Future<void> enter(Scenario scene)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>DialoguePage(l:widget.l,scene:scene)));
    if(mounted)setState((){});
  }
  @override Widget build(BuildContext context){
    final d=widget.district,done=d.mastered(widget.l);
    return Scaffold(appBar:AppBar(title:Text(d.name)),body:ListView(padding:const EdgeInsets.all(16),children:[
      glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Center(child:SizedBox(width:170,height:132,child:CustomPaint(painter:CityBuildingPainter(cityDistricts.indexOf(d),d.color)))),
        german(d.de,size:23),const SizedBox(height:4),heading(d.name),Text(d.goal),
        const SizedBox(height:10),progress(done/d.ids.length),caption('$done / ${d.ids.length} مهام متقنة')
      ]),color:Color.lerp(d.color,Colors.white,.88)!),
      const SizedBox(height:14),heading('مهام الحي'),const SizedBox(height:9),
      for(final s in d.missions)Padding(padding:const EdgeInsets.only(bottom:9),child:InkWell(onTap:()=>enter(s),borderRadius:BorderRadius.circular(17),child:glass(Row(children:[
        CircleAvatar(backgroundColor:mint,child:Icon((widget.l.conversations[s.id]??0)>=s.turns.length?Icons.check_rounded:Icons.chat_bubble_outline,color:teal)),
        const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading(s.title),caption('${s.level} · ${s.turns.length} أدوار'),caption(widget.l.conversations.containsKey(s.id)?'أفضل نتيجة ${widget.l.conversations[s.id]} / ${s.turns.length}':'مهمة جديدة')])),const Icon(Icons.chevron_left,color:teal)
      ])))),
      caption('تدرب على المحادثة الموجهة ثم استخدم تحدّي الرد من الذاكرة. التقدم مشترك مع أكاديمية المحادثة.')
    ]));
  }
}
