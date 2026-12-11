part of 'main.dart';

class GrammarLibrary extends StatefulWidget{
  const GrammarLibrary({super.key,required this.l});final Learning l;
  @override State<GrammarLibrary> createState()=>_GrammarLibraryState();
}
class _GrammarLibraryState extends State<GrammarLibrary>{
  late String level=widget.l.level;String query='';
  Future<void> open(Unit u)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>BriefPage(l:widget.l,unit:u)));
    if(mounted)setState((){});
  }
  @override Widget build(BuildContext context){
    final all=widget.l.units.where((u)=>u.id.startsWith('studio-grammar-')).toList();
    final done=all.where((u)=>widget.l.completed.containsKey(u.id)).length;
    final selected=all.where((u)=>u.level==level&&[u.title,u.subtitle,u.grammar,...u.words.expand((x)=>x)].join(' ').toLowerCase().contains(query.trim().toLowerCase())).toList();
    return Scaffold(appBar:AppBar(title:const Text('أكاديمية القواعد')),body:ListView(padding:const EdgeInsets.all(18),children:[
      Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(borderRadius:BorderRadius.circular(24),gradient:const LinearGradient(colors:[navy,deepTeal])),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Icon(Icons.auto_stories_rounded,color:gold,size:35),const SizedBox(height:9),
        const Text('افهم الألمانية، لا تحفظها فقط',style:TextStyle(color:Colors.white,fontSize:23,fontWeight:FontWeight.w800)),const SizedBox(height:6),
        Text('${all.length} وحدة · شرح عربي وأمثلة وتمارين',style:const TextStyle(color:Colors.white70,fontSize:13)),const SizedBox(height:12),
        progress(all.isEmpty?0:done/all.length),const SizedBox(height:6),Text('$done / ${all.length} مكتملة',style:const TextStyle(color:Colors.white,fontSize:12))
      ])),const SizedBox(height:13),
      Wrap(spacing:6,runSpacing:5,children:Learning.levels.map((v)=>ChoiceChip(label:Text(v,textDirection:TextDirection.ltr),selected:v==level,onSelected:(_)=>setState(()=>level=v))).toList()),
      const SizedBox(height:10),TextField(onChanged:(v)=>setState(()=>query=v),decoration:InputDecoration(prefixIcon:const Icon(Icons.search),hintText:'ابحث عن قاعدة أو كلمة',filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(16)))),
      const SizedBox(height:14),heading('قواعد $level'),const SizedBox(height:8),
      if(selected.isEmpty)caption('لا توجد نتائج في هذا المستوى.'),
      for(final u in selected)Padding(padding:const EdgeInsets.only(bottom:9),child:InkWell(onTap:()=>open(u),borderRadius:BorderRadius.circular(18),child:glass(Row(children:[
        CircleAvatar(backgroundColor:mint,child:Icon(widget.l.completed.containsKey(u.id)?Icons.check_circle:Icons.auto_stories_outlined,color:teal)),const SizedBox(width:10),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(u.title,style:const TextStyle(fontSize:16,fontWeight:FontWeight.w800)),german(u.subtitle,size:12),caption('${u.pairs.length} أمثلة · ${u.steps.length} تمارين')])),const Icon(Icons.chevron_left,color:teal)
      ])))),
      const SizedBox(height:10),caption('هذه وحدات تعليمية إضافية، وليست منهجًا معتمدًا أو ضمانًا لاجتياز امتحان رسمي.')
    ]));
  }
}
