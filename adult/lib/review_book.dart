part of 'main.dart';

List<AcademyUnit> get reviewSources=>[...originalCourseUnits,...restoredCourseUnits,...originalCourseExams];
class ReviewEntry extends StatelessWidget{
 const ReviewEntry({super.key,required this.store});
 final Progress store;
 @override Widget build(BuildContext context){
  final count=reviewSources.fold<int>(0,(sum,u)=>sum+store.mistakes(u).length);
  return block(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   Row(children:[Expanded(child:title('دفتر الأخطاء',size:22)),const Icon(Icons.history_edu_outlined,color:accent,size:28)]),gap(8),
   small(count==0?'أكمل درسًا أو امتحانًا لتظهر هنا المهام التي تحتاج إلى مراجعة.':'لديك $count مهام تحتاج إلى مراجعة. أعد حلها دون تغيير نتيجتك السابقة.'),
   gap(12),OutlinedButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ReviewBook(store:store))),child:const Text('افتح دفتر الأخطاء')),
  ]));
 }
}
class ReviewBook extends StatelessWidget{
 const ReviewBook({super.key,required this.store});final Progress store;
 @override Widget build(BuildContext context)=>ListenableBuilder(listenable:store,builder:(context,_){
  final units=reviewSources.where((u)=>store.mistakes(u).isNotEmpty).toList();
  return Scaffold(appBar:AppBar(title:const Text('دفتر الأخطاء')),body:ListView(padding:const EdgeInsets.all(22),children:[
   over('PERSONAL REVIEW'),gap(12),title('تعلّم من أخطائك',size:30),gap(8),small('كل مراجعة تُحدّث قائمة المهام. الإجابة الصحيحة تزيل المهمة من الدفتر. لا تتغير نتيجة الامتحان الأصلية.'),gap(20),
   if(units.isEmpty)block(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[title('لا توجد مهام معلقة',size:20),gap(8),const Text('عندما تكمل درسًا أو اختبارًا وتخطئ، ستجد أسئلتك هنا.')])),
   for(final u in units)...[
    block(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
     over(u.level),gap(6),title(u.name,size:19),gap(8),small('${store.mistakes(u).length} مهام · ${u.exam?'من اختبار':'من درس'}'),gap(10),
     for(final kind in SkillKind.values)
      if(store.mistakes(u).any((i)=>u.tasks[i].kind==kind))Text('${u.tasks.firstWhere((t)=>t.kind==kind).label}: ${store.mistakes(u).where((i)=>u.tasks[i].kind==kind).length}',style:const TextStyle(color:subdued,fontSize:13)),
     gap(12),FilledButton(onPressed:(){final indices=store.mistakes(u);if(indices.isEmpty)return;Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyRun(unit:u,store:store,reviewIndices:indices)));},child:const Text('راجع الأخطاء')),
    ])),gap(12),
   ],
  ]));
 });
}
