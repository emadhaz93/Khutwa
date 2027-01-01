part of 'main.dart';

// Multilingual welcome is a greeting, not a claim of full UI localization.
const linaWelcomeGreetings=['أهلًا وسهلًا','Willkommen','Welcome','Bienvenue','Bienvenido','Benvenuto','Hoş geldiniz','Добро пожаловать','Bem-vindo','欢迎','ようこそ','환영합니다','स्वागत है','Selamat datang','Karibu','Welkom','Välkommen','Tervetuloa','Witamy','Ласкаво просимо','خوش آمدید','Καλώς ήρθατε','ยินดีต้อนรับ','Chào mừng','স্বাগতম','Maligayang pagdating','مرحبا','Velkommen'];
class WelcomePage extends StatelessWidget{
  const WelcomePage({super.key,required this.onStart,this.night=false,this.onToggle,this.onTry,this.onGlobal});
  final VoidCallback onStart;
  final bool night;
  final VoidCallback? onToggle,onTry,onGlobal;
  @override Widget build(BuildContext context)=>Scaffold(
    body:GlassBackdrop(child:SafeArea(bottom:false,child:Center(child:ConstrainedBox(
      constraints:const BoxConstraints(maxWidth:500),
      child:ListView(padding:const EdgeInsets.fromLTRB(20,12,20,20),children:[
        Row(children:[
          brandLogo(size:48),const SizedBox(width:10),
          Expanded(child:Text('KHUTWA LINA',textDirection:TextDirection.ltr,
            style:TextStyle(fontSize:16,letterSpacing:1,fontWeight:FontWeight.w800,color:auroraInk(context)))),
          if(onToggle!=null)IconButton(tooltip:night?'الثيم النهاري':'الثيم الليلي',onPressed:onToggle,icon:Icon(night?Icons.light_mode_outlined:Icons.dark_mode_outlined)),
        ]),
        if(onGlobal!=null)Padding(padding:const EdgeInsets.only(top:8),child:OutlinedButton.icon(
          onPressed:onGlobal,icon:const Icon(Icons.language),label:const Text('Learn German · Sprache wählen',textDirection:TextDirection.ltr))),
        const SizedBox(height:20),
        Center(child:brandLogo(size:110)),
        const SizedBox(height:8),
        Text('أهلًا وسهلًا',textAlign:TextAlign.center,style:TextStyle(fontSize:28,fontWeight:FontWeight.w800,color:auroraInk(context))),
        Text('Willkommen · Welcome',textAlign:TextAlign.center,textDirection:TextDirection.ltr,style:TextStyle(fontSize:19,fontWeight:FontWeight.bold,color:auroraAccent(context))),
        const SizedBox(height:10),
        Wrap(alignment:WrapAlignment.center,spacing:8,runSpacing:8,children:[
          for(final greeting in linaWelcomeGreetings.skip(3))
            Text(greeting,style:TextStyle(fontSize:13,color:auroraMuted(context))),
        ]),
        const SizedBox(height:10),
        ClipRRect(borderRadius:BorderRadius.circular(18),child:berlinPicture(height:100)),
        const SizedBox(height:20),
        Text('ألمانية للحياة.',style:TextStyle(fontSize:32,height:1.4,fontWeight:FontWeight.w900,color:auroraInk(context))),
        Text('تعلّم بثقة، خطوة بخطوة.',style:TextStyle(fontSize:20,fontWeight:FontWeight.w700,color:auroraAccent(context))),
        const SizedBox(height:8),
        Text('من أول كلمة إلى المحادثة. شرح بالعربية وتدريب ألماني يناسب مستواك.',style:TextStyle(fontSize:15,height:1.7,color:auroraMuted(context))),
        const SizedBox(height:20),
        for(final item in const [(Icons.school_outlined,'مسار من A1 إلى C2'),(Icons.headphones_rounded,'استمع وتحدث وطبّق'),(Icons.offline_bolt_outlined,'تعلّم دون حساب أو إنترنت')])
          Padding(padding:const EdgeInsets.only(bottom:10),child:Row(children:[
            Icon(item.$1,size:21,color:auroraAccent(context)),const SizedBox(width:10),Expanded(child:Text(item.$2)),
          ])),
      ]),
    )))),
    bottomNavigationBar:SafeArea(top:false,child:Align(alignment:Alignment.center,heightFactor:1,child:ConstrainedBox(
      constraints:const BoxConstraints(maxWidth:500),child:Padding(padding:const EdgeInsets.fromLTRB(20,8,20,12),child:Column(
        mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          PrismAction(label:'ابدأ الآن',onTap:onStart,icon:Icons.arrow_forward_rounded),
          if(onTry!=null)TextButton(onPressed:onTry,child:const Text('جرّب أول محادثة الآن')),
        ],
      )),
    ))),
  );
}

class GermanRibbon extends StatelessWidget {
  const GermanRibbon({super.key});
  @override
  Widget build(BuildContext context)=>const SizedBox(height:38,width:double.infinity,
    child:CustomPaint(painter:_FlagPainter()));
}

class _FlagPainter extends CustomPainter {
  const _FlagPainter();
  @override
  void paint(Canvas canvas,Size size) {
    final w=size.width,h=size.height;
    for(final (index,color) in const [Color(0xff182430),Color(0xffd93641),Color(0xffffca38)].indexed) {
      final dy=index*10.0;
      final path=Path()..moveTo(0,h)
          ..cubicTo(w*.56,h,w*.69,h*.27+dy,w,dy+2)
          ..lineTo(w,h)..close();
      canvas.drawPath(path,Paint()..color=color);
    }
  }
  @override bool shouldRepaint(_FlagPainter old)=>false;
}

class LessonRoad extends StatelessWidget{
  const LessonRoad({super.key,required this.units,required this.learning,required this.onOpen});
  final List<Unit> units;final Learning learning;final void Function(Unit) onOpen;
  @override Widget build(BuildContext context){
    if(units.isEmpty)return const SizedBox.shrink();
    final next=learning.nextIn(units.first.level);
    final ordered=learning.forLevel(units.first.level);
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      for(final u in units)...[
        if(ordered.indexOf(u)%4==0)
          Padding(padding:const EdgeInsets.fromLTRB(0,12,0,8),child:Row(children:[
            const Icon(Icons.flag_outlined,color:Color(0xffad8644),size:19),const SizedBox(width:7),
            Expanded(child:heading('المرحلة ${ordered.indexOf(u)~/4+1}')),
            caption('${ordered.skip((ordered.indexOf(u)~/4)*4).take(4).where((v)=>learning.completed.containsKey(v.id)).length} / ${ordered.skip((ordered.indexOf(u)~/4)*4).take(4).length}'),
          ])),
        Padding(padding:const EdgeInsets.only(bottom:8),child:Material(color:Colors.transparent,child:InkWell(
          onTap:()=>onOpen(u),borderRadius:BorderRadius.circular(22),
          child:GlassPanel(padding:const EdgeInsets.all(10),color:u.id==next.id?mint:Colors.white,
            child:Row(children:[
              SizedBox(width:52,height:52,child:ClipRRect(borderRadius:BorderRadius.circular(15),child:Image.asset(u.image,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const ColoredBox(color:mint,child:Icon(Icons.book,color:teal))))),
              const SizedBox(width:10),
              Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                caption('الدرس ${ordered.indexOf(u)+1}'),
                Text(u.title,style:TextStyle(color:auroraInk(context),fontSize:16,fontWeight:FontWeight.w800)),
                if(u.id==next.id)caption('خطوتك التالية')else if(learning.completed.containsKey(u.id))caption('مكتمل'),
              ])),
              Icon(learning.completed.containsKey(u.id)?Icons.check_circle_rounded:u.id==next.id?Icons.play_circle_fill:Icons.chevron_left,color:auroraAccent(context),size:25),
            ])),
        ))),
      ],
      caption('يمكنك فتح أي درس. نوصي باتباع الترتيب لتثبيت المهارات.'),
    ]);
  }
}

class RoadPainter extends CustomPainter{
  RoadPainter(this.points,this.learning,this.units);
  final List<Offset> points;final Learning learning;final List<Unit> units;
  @override void paint(Canvas canvas,Size size){
    for(int i=0;i<points.length-1;i++){
      final a=points[i],b=points[i+1],mid=(a.dy+b.dy)/2;
      final path=Path()..moveTo(a.dx,a.dy)..cubicTo(a.dx,mid+25,b.dx,mid-25,b.dx,b.dy);
      final paint=Paint()..style=PaintingStyle.stroke..strokeWidth=3.5..strokeCap=StrokeCap.round..color=(learning.completed.containsKey(units[i].id)?const Color(0xff86c8b4):const Color(0xffc7d0da));
      canvas.drawPath(path,paint);
    }
  }
  @override bool shouldRepaint(covariant RoadPainter oldDelegate)=>true;
}
Widget trophyTile(String name,IconData icon,bool earned)=>Expanded(child:Semantics(
  label:earned?'حصلت على وسام $name':'وسام $name غير مكتسب',
  excludeSemantics:true,
  child:Column(children:[
    Stack(clipBehavior:Clip.none,children:[
      Container(width:52,height:52,decoration:BoxDecoration(shape:BoxShape.circle,
        gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
          colors:earned?const [Color(0xffffedb6),Color(0xffefaa17)]:const [Color(0xfff2f6f9),Color(0xffdae3ec)]),
        border:Border.all(color:earned?const Color(0xffe5a218):const Color(0xffccd7e0),width:2)),
        child:Icon(icon,color:earned?const Color(0xff8f5000):const Color(0xff718498),size:29)),
      Positioned(right:-2,bottom:-1,child:CircleAvatar(radius:10,
        backgroundColor:earned?teal:const Color(0xff687c8e),
        child:Icon(earned?Icons.check:Icons.lock_rounded,color:Colors.white,size:12))),
    ]),
    const SizedBox(height:8),Text(name,textAlign:TextAlign.center,
      style:const TextStyle(fontSize:12,fontWeight:FontWeight.w700)),
  ])));
