part of 'main.dart';

class PrintMark extends CustomPainter{
  const PrintMark();
  @override void paint(Canvas c,Size s){
    c.save();c.scale(s.width/40,s.height/40);
    c.drawCircle(const Offset(29,6),5,Paint()..color=marker);
    final p=Paint()..color=accent;
    for(final y in [15.0,23.0,31.0]){
      c.drawPath(Path()..moveTo(1,y+1)..lineTo(14,y-4)..lineTo(25,y)..lineTo(39,y-5)
        ..lineTo(39,y+1)..lineTo(25,y+6)..lineTo(14,y+2)..lineTo(1,y+7)..close(),p);
    }
    c.restore();
  }
  @override bool shouldRepaint(PrintMark old)=>false;
}
class Home extends StatelessWidget{
  const Home({super.key,required this.store});
  final Progress store;
  @override Widget build(BuildContext context)=>FocusSpace(key:ValueKey(store.studyLevel),store:store);
}
class Masthead extends StatelessWidget{
  const Masthead({super.key,required this.store,required this.menu,required this.settings});
  final Progress store;
  final VoidCallback menu,settings;
  @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.symmetric(horizontal:16,vertical:6),
    child:Row(children:[
      const SizedBox(width:32,height:32,child:CustomPaint(painter:PrintMark())),const SizedBox(width:8),
      const Flexible(child:Text('خطوة',style:TextStyle(fontSize:25,height:1.45,fontWeight:FontWeight.bold,color:accent))),
      const Spacer(),
      IconButton(key:const ValueKey('reader-options'),tooltip:'إعدادات القراءة',onPressed:settings,icon:const Icon(Icons.text_fields_rounded,size:25)),
      const SizedBox(width:8),const SizedBox(height:20,child:VerticalDivider(width:1)),const SizedBox(width:6),
      TextButton(key:const ValueKey('contents'),onPressed:menu,child:Row(mainAxisSize:MainAxisSize.min,children:[
        if(MediaQuery.sizeOf(context).width>=350&&MediaQuery.textScalerOf(context).scale(1)<1.45) ...[const Text('الفهرس'),const SizedBox(width:8)],
        const Icon(Icons.menu_rounded,semanticLabel:'فهرس خطوة',size:24),
      ])),
    ]));
}

class Contents extends StatelessWidget{
  const Contents({super.key,required this.store,required this.scene});
  final Progress store; final Scene scene;
  @override Widget build(BuildContext context){
    final level=store.studyLevel;
    final due=store.dueToday(level);
    return SafeArea(child:FractionallySizedBox(heightFactor:.92,child:SingleChildScrollView(
      padding:const EdgeInsets.fromLTRB(22,4,22,24),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        Row(children:[Expanded(child:title('فهرس خطوة',size:24)),IconButton(onPressed:()=>Navigator.pop(context),tooltip:'إغلاق',icon:const Icon(Icons.close))]),
        gap(10),Wrap(spacing:6,runSpacing:4,children:[for(final l in academyLevels)
          ChoiceChip(label:Text(l),key:ValueKey('story-level-$l'),showCheckmark:false,selectedColor:accent,
          labelStyle:TextStyle(fontFamily:'NotoSans',fontWeight:FontWeight.bold,color:level==l?bg:ink),
          selected:level==l,onSelected:(_)async{
            if(level==l)return;
            final nav=Navigator.of(context);
            try{await store.selectLevel(l);if(context.mounted)nav.pop();}catch(_){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذّر حفظ المستوى')));}
          })]),
        gap(18),
        if(due.isNotEmpty)...[
          over('أولوية اليوم'),gap(6),
          FilledButton.icon(key:const ValueKey('priority-review'),onPressed:()=>Navigator.pop(context,due.first),
            icon:const Icon(Icons.history_rounded),label:Text('راجع الآن · ${due.length}')),
          gap(12),
        ],
        FlatAction(number:level,name:'أكمل دراستك',detail:'ارجع إلى المشهد التالي غير المكتمل',onTap:()=>Navigator.pop(context,store.initialScene(level))),
        gap(18),over('رسائل من برلين'),
        for(final s in season(level))ListTile(key:ValueKey('story-${s.id}'),contentPadding:EdgeInsets.zero,
          leading:Text('0${s.panel+1}',style:const TextStyle(fontSize:17,fontFamily:'NotoSerif',color:accent,fontWeight:FontWeight.bold)),
          title:Text(s.title),trailing:due.contains(s)?over('راجع الآن'):store.recall(s)!=null?const Icon(Icons.check_circle_outline,color:positive):s==scene?over('هنا الآن'):const Icon(Icons.chevron_left),
          onTap:()=>Navigator.pop(context,s)),
        gap(12),const Divider(),gap(16),over('أدوات الدراسة'),
        for(final d in [(1,'المنهج والاختبارات',Icons.menu_book_outlined),(4,'المحادثة والنطق',Icons.multitrack_audio),
          (2,'مواقف الحياة',Icons.near_me_outlined),(5,'دفتر الأخطاء',Icons.edit_note_rounded),
          (6,'خريطة المفاهيم',Icons.hub_outlined),(3,'تقدّمي ومراجعاتي',Icons.history_rounded),(7,'المراجع وطريقة التعلّم',Icons.auto_stories_outlined)])
          ListTile(key:ValueKey('dock-${d.$1}'),contentPadding:EdgeInsets.zero,leading:Icon(d.$3,color:accent),title:Text(d.$2),trailing:const Icon(Icons.chevron_left),onTap:()=>Navigator.pop(context,d.$1)),
      ]))));
  }
}

class DirectoryPage extends StatelessWidget{
  const DirectoryPage({super.key,required this.page,required this.store});
  final int page;final Progress store;
  @override Widget build(BuildContext context)=>ListenableBuilder(listenable:store,builder:(context,_){
    void open(CaseFile c)=>pushPage(context,Brief(c:c,store:store));
    return Scaffold(appBar:AppBar(title:Text({1:'المنهج',2:'مواقف الحياة',3:'تقدّمي',4:'التدريب'}[page]!),
      actions:[IconButton(onPressed:()=>readerSettings(context,store),tooltip:'إعدادات القراءة',icon:const Icon(Icons.text_fields_rounded))]),
      body:SingleChildScrollView(padding:const EdgeInsets.fromLTRB(22,8,22,32),child:switch(page){
        1=>AcademyPanel(store:store),
        2=>LifeSpace(store:store,onCase:open),
        4=>CoachSpace(store:store),
        _=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          StudyEvidence(store:store),gap(24),title('رسائل من برلين'),gap(8),small('مواعيد المراجعة والنتائج محفوظة على هذا الجهاز.'),
          for(final s in season(store.studyLevel))ListTile(contentPadding:EdgeInsets.zero,title:Text(s.title),
            subtitle:small(reviewDate(store,s)),trailing:Icon(store.recall(s)!=null?Icons.check_circle_outline:Icons.circle_outlined,color:accent),
            onTap:()=>Navigator.pop(context,s)),
          gap(14),ReviewEntry(store:store),gap(20),title('حوارات الحياة',size:20),
          for(final c in cases)CaseRow(c:c,best:store.best[c.id],onTap:()=>open(c)),
          gap(20),title('الدروس والاختبارات',size:20),
          for(final u in [...originalCourseUnits,...originalCourseExams,...restoredCourseUnits.where((u)=>store.academyBest(u.id)!=null)])
            if(store.academyBest(u.id)!=null)ListTile(contentPadding:EdgeInsets.zero,title:Text(u.name),
              subtitle:small('أفضل نتيجة ${store.academyBest(u.id)} / ${u.tasks.length}'),onTap:()=>pushPage(context,AcademyBrief(unit:u,store:store))),
          if([...originalCourseUnits,...originalCourseExams,...restoredCourseUnits].every((u)=>store.academyBest(u.id)==null))
            small('ستظهر نتائجك هنا بعد إكمال أول درس أو اختبار.'),
        ]),
      }));
  });
}
String reviewDate(Progress store,Scene s){
  final r=store.recall(s);
  if(r==null)return store.phaseOf(s)==0?'لم تبدأ بعد':'أكمل من حيث توقفت';
  final days=r.due-store.currentDay;
  final status=r.solo?'دون مساعدة':'مع تدريب إضافي';
  return days<=0?'حان وقت المراجعة':days==1?'$status · راجع غدًا':days==2?'$status · بعد غد':'$status · المراجعة بعد $days ${days<11?'أيام':'يومًا'}';
}
class FlatAction extends StatelessWidget{
  const FlatAction({super.key,required this.number,required this.name,required this.detail,required this.onTap});
  final String number,name,detail;final VoidCallback onTap;
  @override Widget build(BuildContext context)=>InkWell(onTap:onTap,child:Container(
    decoration:const BoxDecoration(border:Border(bottom:BorderSide(color:ruleColor))),
    padding:const EdgeInsets.symmetric(vertical:16),child:Row(children:[
      SizedBox(width:44,child:Text(number,textAlign:TextAlign.right,textDirection:TextDirection.ltr,style:const TextStyle(fontFamily:'NotoSerif',fontSize:16,color:accent,fontWeight:FontWeight.bold))),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[title(name,size:18),gap(3),small(detail)])),
      const SizedBox(width:5),const Icon(Icons.chevron_left_rounded,color:accent,size:20),
    ])));
}
class CoachSpace extends StatelessWidget{
 const CoachSpace({super.key,required this.store});final Progress store;
 @override Widget build(BuildContext context){
  final level=store.studyLevel;
  return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   title('تكلّم بصوتك',size:29),gap(6),
   small('استمع ثم سجّل ردّك وقارن ما التقطه الجهاز بالجملة. المقارنة للنص، ولا تقيس جودة النطق.'),gap(18),
   FilledButton.icon(key:const ValueKey('coach-voice'),onPressed:()=>pushPage(context,VoiceStudio(level:level)),
     icon:const Icon(Icons.mic_none_rounded),label:Text('ابدأ تدريب $level')),gap(24),
   over('من رسائل برلين'),
   for(final s in season(level))FlatAction(number:'0${s.panel+1}',name:s.title,detail:s.sentence,onTap:()=>pushPage(context,VoiceStudio(level:level,customPhrases:s.phrases))),
   gap(22),over('حوارات بلا خيارات'),
   for(final c in cases)FlatAction(number:c.level,name:c.title,detail:'رد بصوتك أو بالكتابة',onTap:()=>pushPage(context,SpokenDialogue(c:c,store:store))),
   if(khutwaChapters.any((c)=>c.level==level))...[gap(20),over('تدريب الفصل')],
   for(final chapter in khutwaChapters.where((c)=>c.level==level))FlatAction(number:chapter.number,name:chapter.name,detail:'عبارات النطق الخاصة بالفصل',onTap:()=>pushPage(context,VoiceStudio(level:level,customPhrases:chapter.phrases))),
  ]);
 }
}

 // Report evidence rather than treating lesson completion as language proficiency.
class StudyEvidence extends StatelessWidget {
 const StudyEvidence({super.key,required this.store});
 final Progress store;
 @override Widget build(BuildContext context) {
  final level=store.studyLevel;
  final units=originalCourseUnits.where((u)=>u.level==level).toList();
  final scenes=season(level);
  final completed=units.where((u)=>store.academyBest(u.id)!=null).length;
  final mastered=units.where((u)=>(store.academyBest(u.id)??-1)>=u.tasks.length*.8 && store.mistakes(u).isEmpty).length;
  final errors=units.fold<int>(0,(sum,u)=>sum+store.mistakes(u).length);
  final independent=scenes.where((s)=>store.recall(s)?.solo==true).length;
  final due=store.dueToday(level).length;
  Widget line(String label,int count,int total)=>Padding(
   padding:const EdgeInsets.symmetric(vertical:9),
   child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    Row(children:[Expanded(child:Text(label)),Text('$count / $total',textDirection:TextDirection.ltr,style:const TextStyle(fontWeight:FontWeight.bold,color:accent))]),
    gap(7),LinearProgressIndicator(value:total==0?0.0:count/total,color:accent,backgroundColor:tint),
   ]));
  return Column(key:const ValueKey('study-evidence'),crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   over('سجل التعلّم · $level'),gap(8),title('ماذا أتقنت؟',size:29),gap(6),
   small('مؤشرات من إجاباتك الفعلية، وليست شهادة مستوى لغوي.'),gap(12),
   line('دروس جربتها',completed,units.length),
   line('دروس بنتيجة ٨٠٪ فأكثر دون أخطاء معلقة',mastered,units.length),
   line('مواقف أنجزتها دون مساعدة',independent,scenes.length),
   const Divider(),gap(8),
   Text('مراجعات مستحقة: $due · أخطاء معلقة: $errors'),
   gap(12),
   if(due>0)FilledButton(onPressed:()=>Navigator.pop(context,store.dueToday(level).first),child:const Text('ابدأ المراجعة المستحقة'))
   else if(errors>0)FilledButton(onPressed:()=>pushPage(context,ReviewBook(store:store)),child:const Text('تدرّب على أخطائك'))
   else FilledButton(onPressed:()=>pushPage(context,AcademyBrief(unit:suggestedUnit(store,level),store:store)),child:const Text('تابع التعلّم')),
  ]);
 }
}
