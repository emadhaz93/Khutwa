part of 'main.dart';

// A language atlas of actual lesson relationships, not a proficiency score.
// Each node represents an independently authored course unit. Edges connect
// consecutive chapter lessons or shared linguistic concepts, not inferred AI.
enum AtlasState { newUnit, attempted, mastered, review }
class AtlasNode{
 const AtlasNode(this.unit,this.label,this.concept,this.x,this.y);
 final AcademyUnit unit;final String label,concept;final double x,y;
 AtlasState state(Progress p){
  if(p.mistakes(unit).isNotEmpty)return AtlasState.review;
  final result=p.academyBest(unit.id);
  if(result==null)return AtlasState.newUnit;
  return result>=(unit.tasks.length*.8).ceil()?AtlasState.mastered:AtlasState.attempted;
 }
}
const atlasLabels=['التحية','الاسم','المكان','التسجيل','القاعة','الساعة','الأيام','الروتين','الموعد','الرسالة','الطلب','السعر','الكمية','النفي','الدفع'];
const atlasConcepts=['Guten Morgen','heißen / sein','aus / in','Zahlen','Wo? / um','halb / Viertel','am / um','aufstehen','Zeit haben','später','einen / ein','kosten','Kilo / Liter','kein / ohne','bezahlen'];
List<AtlasNode> atlasFor(String level){
 if(level=='A1'){
  final units=khutwaChapters.where((c)=>c.level=='A1').expand((c)=>c.lessons).toList();
  return List.generate(units.length,(i){return AtlasNode(units[i],atlasLabels[i],atlasConcepts[i],i.isEven ? .27 : .73,(i+1)/(units.length+1));});
 }
 final units=originalCourseUnits.where((u)=>u.level==level).toList();
 return List.generate(units.length,(i)=>AtlasNode(units[i],units[i].name,units[i].level,.5, .18+(i+1)*.55/(units.length+1)));
}
List<(int,int)> atlasEdges(String level){
 final n=atlasFor(level).length;
 if(level!='A1')return [for(int i=1;i<n;i++)(i-1,i)];
 return [for(int i=1;i<5;i++)(i-1,i),for(int i=6;i<10;i++)(i-1,i),(4,5),(3,5),(4,6),(2,7),(1,8),(5,8),(6,9),for(int i=10;i<n;i++)(i-1,i),(0,10),(10,13)];
}
Color atlasColor(AtlasState state)=>switch(state){
 AtlasState.newUnit=>const Color(0xff49516a),
 AtlasState.attempted=>const Color(0xff163cbb),
 AtlasState.mastered=>const Color(0xff00624e),
 AtlasState.review=>const Color(0xffac321d),
};
String atlasStatus(AtlasState state)=>switch(state){
 AtlasState.newUnit=>'لم تبدأ',AtlasState.attempted=>'قيد التعلّم',AtlasState.mastered=>'أُتقن التمرين',AtlasState.review=>'يحتاج مراجعة',
};
class LanguageAtlasPortal extends StatelessWidget{
 const LanguageAtlasPortal({super.key,required this.store});final Progress store;
 @override Widget build(BuildContext context){
  final nodes=atlasFor(store.studyLevel);
  final complete=nodes.where((n)=>n.state(store)==AtlasState.mastered).length;
  return Material(color:const Color(0xfff1ede4),borderRadius:BorderRadius.circular(5),clipBehavior:Clip.antiAlias,child:InkWell(key:const ValueKey('language-atlas'),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>LanguageAtlas(store:store,level:store.studyLevel))),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   SizedBox(height:165,child:CustomPaint(painter:AtlasArt(nodes:nodes,edges:atlasEdges(store.studyLevel),states:nodes.map((n)=>n.state(store)).toList(),preview:true))),
   Padding(padding:const EdgeInsets.fromLTRB(15,0,15,15),child:Row(children:[
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[over('LANGUAGE ATLAS'),gap(4),title('ذاكرة اللغة',size:23),small('$complete من ${nodes.length} وحدات متقنة · استكشف الروابط')])),
    const Icon(Icons.arrow_outward_rounded,color:accent,size:28),
   ])),
  ])));
 }
}
class LanguageAtlas extends StatefulWidget{
 const LanguageAtlas({super.key,required this.store,required this.level});final Progress store;final String level;
 @override State<LanguageAtlas> createState()=>_LanguageAtlasState();
}
class _LanguageAtlasState extends State<LanguageAtlas>{
 int selected=0;
 @override Widget build(BuildContext context)=>ListenableBuilder(listenable:widget.store,builder:(context,_){
  final nodes=atlasFor(widget.level),edges=atlasEdges(widget.level),store=widget.store;
  final states=nodes.map((n)=>n.state(store)).toList(),n=nodes[selected];
  final linked=<int>{for(final e in edges)if(e.$1==selected)e.$2 else if(e.$2==selected)e.$1};
  final errors=store.mistakes(n.unit);
  return Scaffold(appBar:AppBar(title:const Text('ذاكرة اللغة')),body:ListView(padding:const EdgeInsets.fromLTRB(18,8,18,24),children:[
   over('ATLAS / DEUTSCH / ${widget.level}'),gap(7),title('شبكة ما تعلّمته',size:29),gap(6),small('اضغط على مفهوم لاكتشاف درسه والروابط مع مفاهيم أخرى. تُلوّن الخريطة حسب نتائجك الفعلية.'),gap(14),
   Wrap(spacing:10,runSpacing:8,children:[for(final state in AtlasState.values)Row(mainAxisSize:MainAxisSize.min,children:[Container(width:9,height:9,color:atlasColor(state)),const SizedBox(width:5),small(atlasStatus(state))])]),gap(12),
   Container(decoration:BoxDecoration(color:const Color(0xfff3efe5),border:Border.all(color:const Color(0xffc8c7c4))),child:LayoutBuilder(builder:(context,box){
    final width=box.maxWidth,height=widget.level=='A1'?nodes.length*58.0:280.0;
    final nodeWidth=(width*.35).clamp(90.0,125.0).toDouble();
    return SizedBox(height:height,child:Stack(children:[
     Positioned.fill(child:CustomPaint(painter:AtlasArt(nodes:nodes,edges:edges,states:states,selected:selected))),
     for(int i=0;i<nodes.length;i++)Positioned(left:nodes[i].x*width-nodeWidth/2,top:nodes[i].y*height-22,width:nodeWidth,child:Semantics(selected:i==selected,button:true,child:Material(color:i==selected?atlasColor(states[i]):const Color(0xffffffff),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(3),side:BorderSide(color:atlasColor(states[i]),width:i==selected?2:1)),child:InkWell(key:ValueKey('atlas-node-$i'),onTap:()=>setState(()=>selected=i),child:Padding(padding:const EdgeInsets.symmetric(horizontal:3,vertical:7),child:Column(mainAxisSize:MainAxisSize.min,children:[
      Text(nodes[i].label,maxLines:1,overflow:TextOverflow.ellipsis,textAlign:TextAlign.center,style:TextStyle(color:i==selected?bg:ink,fontSize:12,fontWeight:FontWeight.w700)),
      Text(nodes[i].concept,textDirection:TextDirection.ltr,maxLines:1,overflow:TextOverflow.ellipsis,textAlign:TextAlign.center,style:TextStyle(color:i==selected?bg:atlasColor(states[i]),fontFamily:'NotoSans',fontSize:10)),
     ])))))),
    ]));
   })),gap(17),
   Container(key:const ValueKey('atlas-detail'),padding:const EdgeInsets.all(15),decoration:BoxDecoration(border:Border(left:BorderSide(color:atlasColor(states[selected]),width:4)),color:surface),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    over(atlasStatus(states[selected])),gap(6),title(n.unit.name,size:22),gap(6),Text(n.unit.goal),gap(9),de(n.concept,size:17),
    if(linked.isNotEmpty)...[gap(12),small('مفاهيم مرتبطة'),gap(5),Wrap(spacing:6,runSpacing:6,children:[for(final i in linked)ActionChip(label:Text(nodes[i].label),onPressed:()=>setState(()=>selected=i))])],
    gap(14),FilledButton(key:const ValueKey('atlas-open-lesson'),onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyBrief(unit:n.unit,store:store))),child:const Text('افتح الدرس')),
    if(errors.isNotEmpty)...[gap(8),OutlinedButton(key:const ValueKey('atlas-review'),onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyRun(unit:n.unit,store:store,reviewIndices:errors))),child:Text('راجع ${errors.length} من أخطائك'))],
   ])),gap(10),small('الروابط مؤلفة ضمن المنهج؛ إتقان التمرين لا يعني إتقان اللغة أو اجتياز المستوى.'),
  ]));
 });
}
class AtlasArt extends CustomPainter{
 const AtlasArt({required this.nodes,required this.edges,required this.states,this.selected=-1,this.preview=false});
 final List<AtlasNode> nodes;final List<(int,int)> edges;final List<AtlasState> states;final int selected;final bool preview;
 @override void paint(Canvas c,Size size){
  final w=size.width,h=size.height;
  final grid=Paint()..color=const Color(0x184f8397)..strokeWidth=.7;
  for(double x=0;x<w;x+=20){c.drawLine(Offset(x,0),Offset(x,h),grid);}
  for(double y=0;y<h;y+=20){c.drawLine(Offset(0,y),Offset(w,y),grid);}
  Offset point(int i)=>Offset(nodes[i].x*w,nodes[i].y*h);
  for(final e in edges){
   final a=point(e.$1),b=point(e.$2),active=e.$1==selected||e.$2==selected;
   final strong=states[e.$1]==AtlasState.mastered&&states[e.$2]==AtlasState.mastered;
   final stroke=Paint()..color=active?const Color(0xff193fbe):strong?const Color(0xff00624e):const Color(0xff8995ad)..style=PaintingStyle.stroke..strokeWidth=active?2:1;
   c.drawPath(Path()..moveTo(a.dx,a.dy)..lineTo(a.dx,(a.dy+b.dy)/2)..lineTo(b.dx,(a.dy+b.dy)/2)..lineTo(b.dx,b.dy),stroke);
  }
  for(int i=0;i<nodes.length;i++){
   final pos=point(i),color=atlasColor(states[i]);
   c.drawCircle(pos,preview?14:22,Paint()..color=color.withValues(alpha:.14));
   if(preview){final side=states[i]==AtlasState.mastered?8.0:5.0;c.drawRect(Rect.fromCenter(center:pos,width:side*2,height:side*2),Paint()..color=color);c.drawCircle(pos,side+4,Paint()..color=color.withValues(alpha:.65)..style=PaintingStyle.stroke..strokeWidth=1);}
  }
 }
 @override bool shouldRepaint(covariant AtlasArt old)=>true;
}
