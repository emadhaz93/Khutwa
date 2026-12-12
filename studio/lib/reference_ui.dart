part of 'main.dart';

class WelcomePage extends StatefulWidget{
  const WelcomePage({super.key,required this.onStart,this.l,this.onQuickStart});
  final VoidCallback onStart;final Learning? l;final ValueChanged<String>? onQuickStart;
  @override State<WelcomePage> createState()=>_WelcomePageState();
}
class _WelcomePageState extends State<WelcomePage>{
  late String lang=widget.l?.uiLang??'ar';
  String t(String a,String e,String f)=>tr(lang,a,e,f);
  @override Widget build(BuildContext context)=>Directionality(
    textDirection:lang=='ar'?TextDirection.rtl:TextDirection.ltr,
    child:Scaffold(backgroundColor:cream,body:SafeArea(child:Center(child:ConstrainedBox(
      constraints:const BoxConstraints(maxWidth:500),
      child:ListView(padding:const EdgeInsets.fromLTRB(22,20,22,24),children:[
        Row(children:[const RebornWordmark(large:true),const Spacer(),TextButton(onPressed:()async{
          final v=await showDialog<String>(context:context,builder:(c)=>SimpleDialog(title:Text(t('لغة الواجهة','Interface language','Langue de l’interface')),children:[
            for(final entry in languageNames.entries)SimpleDialogOption(onPressed:()=>Navigator.pop(c,entry.key),child:Text(entry.value)),
          ]));
          if(v!=null&&mounted)setState(()=>lang=v);
        },child:Text(languageNames[lang]??'العربية'))]),
        const SizedBox(height:22),
        const RebornWelcomeArtwork(),
        const SizedBox(height:24),
        Text(t('كل لغة عالم جديد.\nابدأ بخطوة.','Every language opens a world.\nTake the first step.','Chaque langue ouvre un monde.\nFaites le premier pas.'),style:const TextStyle(color:ink,fontSize:32,height:1.35,fontWeight:FontWeight.w800)),
        const SizedBox(height:10),
        Text(t('تعلّم، تواصل، واكتشف عالمك بإيقاعك.','Learn, connect and explore at your pace.','Apprenez, échangez et explorez à votre rythme.'),style:const TextStyle(color:muted,fontSize:15,height:1.6)),
        const SizedBox(height:22),
        fullButton(t('ابدأ الآن','Get started','Commencer'),widget.onQuickStart==null?widget.onStart:()=>widget.onQuickStart!(lang),icon:Icons.arrow_back_rounded),
        if(widget.onQuickStart!=null)TextButton(onPressed:widget.onStart,child:Text(t('تخصيص رحلتي','Customize my journey','Personnaliser mon parcours'))),
        const SizedBox(height:10),
        Text(t('تعلّم على طريقتك','Learn your way','Apprenez à votre rythme'),textAlign:TextAlign.center,style:const TextStyle(color:muted,fontSize:12)),
      ]),
    )))));

}

class GermanRibbon extends StatelessWidget{
  const GermanRibbon({super.key});
  @override Widget build(BuildContext context)=>ClipRRect(borderRadius:BorderRadius.circular(20),child:const SizedBox(height:12,child:Column(children:[Expanded(child:ColoredBox(color:Color(0xff19222a),child:SizedBox(width:double.infinity))),Expanded(child:ColoredBox(color:Color(0xffde343f),child:SizedBox(width:double.infinity))),Expanded(child:ColoredBox(color:Color(0xffffcc42),child:SizedBox(width:double.infinity)))])));
}
class LessonRoad extends StatelessWidget{
  const LessonRoad({super.key,required this.units,required this.learning,required this.onOpen});
  final List<Unit> units;final Learning learning;final void Function(Unit) onOpen;
  @override Widget build(BuildContext context){
    if(units.isEmpty)return const SizedBox.shrink();
    final next=units.indexWhere((u)=>!learning.completed.containsKey(u.id));
    return LayoutBuilder(builder:(context,c){
      final w=c.maxWidth;const rowHeight=112.0;
      final centers=List.generate(units.length,(i)=>Offset(w*(i.isEven ? 0.27 : 0.73),rowHeight*(i+.5)));
      return Stack(children:[
        Positioned.fill(child:CustomPaint(painter:RoadPainter(centers,learning,units))),
        Column(children:List.generate(units.length,(i){
          final u=units[i],done=learning.completed.containsKey(u.id),current=i==next;
          return SizedBox(height:rowHeight,child:Stack(children:[
            Positioned(left:centers[i].dx-39,top:16,child:Semantics(button:true,label:u.title,child:InkWell(onTap:()=>onOpen(u),customBorder:const CircleBorder(),child:Stack(clipBehavior:Clip.none,children:[
              Container(width:78,height:78,padding:const EdgeInsets.all(4),decoration:BoxDecoration(shape:BoxShape.circle,color:done?const Color(0xffd1eddf):current?const Color(0xffffe9b5):const Color(0xffe4e9ef),border:Border.all(color:done||current?teal:const Color(0xffc6d0d9),width:current?3:1.5),boxShadow:[BoxShadow(color:ink.withValues(alpha:.13),blurRadius:9,offset:const Offset(0,4))]),child:ClipOval(child:ColorFiltered(colorFilter:ColorFilter.mode(done||current?Colors.transparent:const Color(0xffadb5bd),BlendMode.saturation),child:art(u,height:70)))),
              if(done||current)Positioned(right:-3,bottom:-2,child:CircleAvatar(radius:12,backgroundColor:teal,child:Icon(done?Icons.check_rounded:Icons.play_arrow_rounded,color:Colors.white,size:16))),
            ])))),
            Positioned(left:i.isEven?w*.49:0,right:i.isEven?0:w*.49,top:19,bottom:10,child:InkWell(onTap:()=>onOpen(u),borderRadius:BorderRadius.circular(12),child:Column(mainAxisAlignment:MainAxisAlignment.center,crossAxisAlignment:CrossAxisAlignment.center,children:[
              Text('${i+1}',style:const TextStyle(fontSize:13,color:muted,fontWeight:FontWeight.w700)),
              Text(u.title,textAlign:TextAlign.center,maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(color:ink,fontWeight:FontWeight.w800,fontSize:15,height:1.3)),
              if(current)const Text('خطوتك التالية',style:TextStyle(color:teal,fontSize:11,fontWeight:FontWeight.bold)),
            ]))),
          ]));
        }))
      ]);
    });
  }
}
class RoadPainter extends CustomPainter{
  RoadPainter(this.points,this.learning,this.units);
  final List<Offset> points;final Learning learning;final List<Unit> units;
  @override void paint(Canvas canvas,Size size){
    for(int i=0;i<points.length-1;i++){
      final a=points[i],b=points[i+1],mid=(a.dy+b.dy)/2;
      final path=Path()..moveTo(a.dx,a.dy)..cubicTo(a.dx,mid,b.dx,mid,b.dx,b.dy);
      final paint=Paint()..style=PaintingStyle.stroke..strokeWidth=5..strokeCap=StrokeCap.round..color=(learning.completed.containsKey(units[i].id)?const Color(0xff86c8b4):const Color(0xffc7d0da));
      canvas.drawPath(path,paint);
    }
  }
  @override bool shouldRepaint(covariant RoadPainter oldDelegate)=>true;
}
Widget trophyTile(String name,IconData icon,bool earned)=>Expanded(child:Column(children:[
  Container(width:65,height:65,decoration:BoxDecoration(shape:BoxShape.circle,gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:earned?const [Color(0xffffe7a4),Color(0xffe5a119)]:const [Color(0xfff0f2f4),Color(0xffcdd4da)]),border:Border.all(color:earned?const Color(0xffefb646):const Color(0xffcbd3db),width:3)),child:Icon(earned?icon:Icons.lock_rounded,color:earned?Colors.white:const Color(0xff87939f),size:31)),const SizedBox(height:6),Text(name,textAlign:TextAlign.center,style:const TextStyle(fontSize:11,color:ink,fontWeight:FontWeight.w700))
]));
