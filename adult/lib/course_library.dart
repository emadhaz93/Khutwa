part of 'main.dart';

class CourseLibraryEntry extends StatelessWidget{
 const CourseLibraryEntry({super.key,required this.store,required this.level});final Progress store;final String level;
 @override Widget build(BuildContext context){
  final count=restoredCourseUnits.where((u)=>u.level==level).length;
  return Material(color:surface,borderRadius:BorderRadius.circular(22),child:InkWell(key:const ValueKey('extended-course'),borderRadius:BorderRadius.circular(22),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>CourseLibrary(store:store,initialLevel:level))),child:Padding(padding:const EdgeInsets.all(17),child:Row(children:[
   const Icon(Icons.library_books_outlined,size:31,color:accent),const SizedBox(width:13),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[title('الأرشيف التعليمي',size:20),gap(6),small('$count دروس من المشروع السابق · خارج مسار منهج خطوة الجديد') ])),const Icon(Icons.chevron_left,color:accent),
  ]))));
 }
}
class CourseLibrary extends StatefulWidget{
 const CourseLibrary({super.key,required this.store,required this.initialLevel});final Progress store;final String initialLevel;
 @override State<CourseLibrary> createState()=>_CourseLibraryState();
}
class _CourseLibraryState extends State<CourseLibrary>{
 late String level=widget.initialLevel;String filter='all',query='';
 @override Widget build(BuildContext context)=>ListenableBuilder(listenable:widget.store,builder:(context,_){
  final all=restoredCourseUnits.where((u)=>u.level==level).toList();
  final visible=all.where((u)=>(filter=='all'||(filter=='grammar'?u.id.contains('studio-grammar-'):u.id.contains('method-de-')))&&[u.name,u.goal,...u.notes.expand((n)=>[n.$1,n.$2])].join(' ').toLowerCase().contains(query.trim().toLowerCase())).toList();
  final complete=all.where((u)=>(widget.store.academyBest(u.id)??-1)>=(u.tasks.length*.8).ceil()).length;
  return Scaffold(appBar:AppBar(title:const Text('الأرشيف التعليمي')),body:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   Padding(padding:const EdgeInsets.fromLTRB(20,8,20,12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    over('LEARNING LIBRARY'),gap(6),title('تعلّم القاعدة وطبّقها',size:26),gap(8),
    Wrap(spacing:6,runSpacing:4,children:[for(final v in academyLevels)ChoiceChip(key:ValueKey('library-$v'),label:Text(v),selected:v==level,onSelected:(_)=>setState(()=>level=v))]),gap(8),
    small('$complete / ${all.length} دروس متقنة · ${all.fold<int>(0,(n,u)=>n+u.tasks.length)} مهمة'),gap(7),LinearProgressIndicator(value:all.isEmpty?0:complete/all.length),gap(12),
    TextField(onChanged:(v)=>setState(()=>query=v),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'ابحث في القواعد والمفردات',border:OutlineInputBorder())),gap(8),
    Wrap(spacing:6,children:[for(final item in [('all','الكل'),('grammar','القواعد'),('method','المنهج')])ChoiceChip(label:Text(item.$2),selected:filter==item.$1,onSelected:(_)=>setState(()=>filter=item.$1))]),
   ])),
   Expanded(child:visible.isEmpty?const Center(child:Text('لا توجد دروس مطابقة للبحث.')):ListView.separated(padding:const EdgeInsets.fromLTRB(20,4,20,20),itemCount:visible.length,separatorBuilder:(_,i)=>gap(10),itemBuilder:(context,i){
    final u=visible[i],best=widget.store.academyBest(visible[i].id);
    return Material(color:surface,borderRadius:BorderRadius.circular(18),child:ListTile(key:ValueKey('library-unit-${u.id}'),contentPadding:const EdgeInsets.all(13),leading:Icon(u.id.contains('studio-grammar-')?Icons.rule_folder_outlined:Icons.auto_stories_outlined,color:accent),title:title(u.name,size:17),subtitle:small('${u.tasks.length} مهام · ${best==null?'لم تبدأ':'أفضل نتيجة $best / ${u.tasks.length}'}'),trailing:const Icon(Icons.chevron_left,color:accent),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyBrief(unit:u,store:widget.store)))));
   })),
  ]));
 });
}
