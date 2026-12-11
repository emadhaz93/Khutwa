part of 'main.dart';

class WelcomePage extends StatefulWidget{
  const WelcomePage({super.key,required this.onStart,this.l});
  final VoidCallback onStart;final Learning? l;
  @override State<WelcomePage> createState()=>_WelcomePageState();
}
class _WelcomePageState extends State<WelcomePage>{
  late String lang=widget.l?.uiLang??'ar';
  String t(String a,String e,String f)=>tr(lang,a,e,f);
  @override Widget build(BuildContext context)=>Directionality(textDirection:lang=='ar'?TextDirection.rtl:TextDirection.ltr,child:Scaffold(backgroundColor:const Color(0xff141f35),body:SafeArea(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:500),child:ListView(padding:const EdgeInsets.fromLTRB(22,20,22,24),children:[
    Row(children:[const Text('KHUTWA',style:TextStyle(fontFamily:'NotoSans',fontSize:26,letterSpacing:2,color:Colors.white,fontWeight:FontWeight.w800)),const Spacer(),Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:5),decoration:BoxDecoration(color:const Color(0xffd6f969),borderRadius:BorderRadius.circular(18)),child:const Text('DE',style:TextStyle(fontWeight:FontWeight.w800,color:Color(0xff141f35))))]),
    const SizedBox(height:16),Wrap(spacing:6,children:languageNames.entries.map((v)=>ChoiceChip(label:Text(v.value),selected:lang==v.key,onSelected:(_)=>setState((){lang=v.key;widget.l?.uiLang=lang;}),selectedColor:const Color(0xffd6f969),backgroundColor:Colors.white)).toList()),
    const SizedBox(height:22),Text(t('الألمانية.\nخطوة تغيّر رحلتك.','German.\nOne step changes everything.','L’allemand.\nUn pas change tout.'),style:const TextStyle(color:Colors.white,fontSize:31,height:1.24,fontWeight:FontWeight.w800)),
    const SizedBox(height:10),Text(t('ابدأ من مستواك، وتعلّم بلغتك وبإيقاعك.','Start at your level. Learn in your language, at your pace.','Commencez à votre niveau, dans votre langue, à votre rythme.'),style:const TextStyle(color:Color(0xffb9c7df),fontSize:15,height:1.5)),
    const SizedBox(height:20),WelcomeFilm(lang:lang),
    const SizedBox(height:22),SizedBox(width:double.infinity,child:FilledButton.icon(style:FilledButton.styleFrom(backgroundColor:const Color(0xffd6f969),foregroundColor:const Color(0xff141f35),minimumSize:const Size.fromHeight(54)),onPressed:widget.onStart,icon:const Icon(Icons.arrow_forward_rounded),label:Text(t('ابدأ الآن','Get started','Commencer')))),
    const SizedBox(height:10),Text(t('مسارك الخاص · A1–C2','Your own path · A1–C2','Votre parcours · A1–C2'),textAlign:TextAlign.center,style:const TextStyle(color:Color(0xffb9c7df),fontSize:12))
  ]))))));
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
              Container(width:78,height:78,padding:const EdgeInsets.all(4),decoration:BoxDecoration(shape:BoxShape.circle,color:done?const Color(0xffd1eddf):current?const Color(0xffffe9b5):const Color(0xffe4e9ef),border:Border.all(color:done||current?teal:const Color(0xffc6d0d9),width:current?3:1.5),boxShadow:[BoxShadow(color:ink.withValues(alpha:.13),blurRadius:9,offset:const Offset(0,4))]),child:ClipOval(child:ColorFiltered(colorFilter:ColorFilter.mode(done||current?Colors.transparent:const Color(0xffadb5bd),BlendMode.saturation),child:u.id=='greetings'?berlinPicture(height:70):art(u,height:70)))),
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
