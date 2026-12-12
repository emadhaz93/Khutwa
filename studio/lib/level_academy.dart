part of 'main.dart';

const levelThemes=['أساسيات الحياة','الاستقلال اليومي','التواصل بثقة','العمل والدراسة','اللغة الأكاديمية','الدقة والإتقان'];
const levelLandmarks=[Icons.coffee_rounded,Icons.train_rounded,Icons.storefront_rounded,Icons.business_center_rounded,Icons.account_balance_rounded,Icons.school_rounded];
class LevelAcademy extends StatefulWidget{
  const LevelAcademy({super.key,required this.l,required this.level});
  final Learning l;final String level;
  @override State<LevelAcademy> createState()=>_LevelAcademyState();
}
class _LevelAcademyState extends State<LevelAcademy>{
  String section='all',query='';bool saving=false;
  Future<void> open(Unit u)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>BriefPage(l:widget.l,unit:u)));
    if(mounted)setState((){});
  }
  Future<void> activateLevel()async{
    if(saving)return;
    final previous=widget.l.level;
    setState(()=>saving=true);
    widget.l.level=widget.level;
    try{await widget.l.save();}
    catch(_){widget.l.level=previous;if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذر حفظ المستوى.')));}
    if(mounted)setState(()=>saving=false);
  }
  String category(Unit u)=>u.id.startsWith('studio-grammar-')?'grammar':u.kind=='lesson'?'lesson':'reading';
  @override Widget build(BuildContext context){
    final l=widget.l,level=widget.level;
    final all=l.units.where((u)=>u.level==level).toList(),done=all.where((u)=>l.completed.containsKey(u.id)).length;
    final next=all.where((u)=>u.kind=='lesson'&&!l.completed.containsKey(u.id)).firstOrNull;
    final i=Learning.levels.indexOf(level);
    final visible=all.where((u)=>(section=='all'||category(u)==section)&&[u.title,u.subtitle,u.goal,...u.words.expand((w)=>w)].join(' ').toLowerCase().contains(query.trim().toLowerCase())).toList();
    return Scaffold(appBar:AppBar(title:Text('أكاديمية $level')),body:ListView(padding:const EdgeInsets.all(16),children:[
      Container(padding:const EdgeInsets.all(17),decoration:BoxDecoration(borderRadius:BorderRadius.circular(24),gradient:const LinearGradient(colors:[navy,deepTeal])),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(level,style:const TextStyle(fontFamily:'NotoSans',fontSize:32,color:Colors.white,fontWeight:FontWeight.w800)),Text(levelThemes[i],style:const TextStyle(fontSize:19,color:Colors.white,fontWeight:FontWeight.w700))])),CircleAvatar(radius:32,backgroundColor:const Color(0xffc6eee3),child:Icon(levelLandmarks[i],size:33,color:deepTeal))]),
        const SizedBox(height:12),progress(all.isEmpty?0.0:done/all.length),const SizedBox(height:7),Text('$done / ${all.length} وحدات مكتملة · ${all.fold<int>(0,(n,u)=>n+u.steps.length)} تمرينًا',style:const TextStyle(color:Colors.white,fontSize:12)),
        const SizedBox(height:10),if(l.level==level)const Text('هذا مستواك النشط',style:TextStyle(color:Color(0xffb8f0d8),fontWeight:FontWeight.w700))else SizedBox(width:double.infinity,child:FilledButton(style:FilledButton.styleFrom(backgroundColor:Colors.white,foregroundColor:deepTeal),onPressed:saving?null:activateLevel,child:const Text('اجعل هذا مستواي')))
      ])),
      const SizedBox(height:13),
      if(next!=null)...[glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[caption('المحطة التالية'),heading(next.title),caption(next.goal),const SizedBox(height:10),fullButton(l.draft(next)!=null?'استكمل الدرس':'ابدأ الدرس التالي',()=>open(next),icon:Icons.play_arrow_rounded)])),const SizedBox(height:12)],
      if(level=='A1')...[glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('منهاج خطوة الخاص'),caption('فصلان · 14 درسًا ومهارات ومهمات وامتحانان مستقلان.'),const SizedBox(height:9),fullButton('افتح المنهاج الخاص',()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>MethodLibraryPage(l:l)));if(mounted)setState((){});},icon:Icons.menu_book_outlined)])),const SizedBox(height:12)],
      glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('امتحانات المستوى $level'),caption('نموذجان مستقلان للتدريب والتقييم مع تصحيح مفصل.'),const SizedBox(height:9),fullButton('مركز الامتحانات',()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ExamCenter(l:l,initialLevel:level))),icon:Icons.fact_check_outlined)])),const SizedBox(height:12),
      heading('استكشف المحطات'),const SizedBox(height:8),
      Wrap(spacing:6,runSpacing:4,children:[for(final c in [('all','الكل'),('lesson','الدروس'),('grammar','القواعد'),('reading','القراءة')])ChoiceChip(label:Text('${c.$2} (${all.where((u)=>c.$1=='all'||category(u)==c.$1).length})'),selected:section==c.$1,onSelected:(_)=>setState(()=>section=c.$1))]),
      const SizedBox(height:8),TextField(onChanged:(v)=>setState(()=>query=v),decoration:InputDecoration(prefixIcon:const Icon(Icons.search),hintText:'ابحث عن محطة أو كلمة',filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(15)))),
      const SizedBox(height:10),caption('${visible.length} وحدة'),
      if(visible.isEmpty)glass(caption('لا توجد وحدات مطابقة.')),
      for(final u in visible)Padding(padding:const EdgeInsets.only(bottom:8),child:InkWell(onTap:()=>open(u),borderRadius:BorderRadius.circular(18),child:glass(Row(children:[
        SizedBox(width:58,child:art(u,height:62)),const SizedBox(width:10),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(u.title,style:const TextStyle(fontSize:15,fontWeight:FontWeight.w800)),caption(u.goal),caption('${u.steps.length} تمارين · ${l.completed.containsKey(u.id)?'مكتمل':l.draft(u)!=null?'قيد التعلم':'متاح'}')])),
        Icon(l.completed.containsKey(u.id)?Icons.check_circle_rounded:Icons.chevron_left,color:teal)
      ]),padding:const EdgeInsets.all(10))))
    ]));
  }
}
