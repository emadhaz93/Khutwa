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
  @override Widget build(BuildContext context)=>StudyDesk(store:store);
}
class Masthead extends StatelessWidget{
  const Masthead({super.key,required this.store,required this.menu,required this.settings,this.exit});
  final Progress store;
  final VoidCallback menu,settings;
  final VoidCallback? exit;
  @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.symmetric(horizontal:16,vertical:6),
    child:Row(children:[
      if(exit!=null)IconButton(onPressed:exit,tooltip:'العودة إلى مساحة الدراسة',icon:const Icon(Icons.arrow_back_rounded))
      else ...[const SizedBox(width:28,height:28,child:CustomPaint(painter:PrintMark())),const SizedBox(width:8)],
      const Flexible(child:Text('جلسة تطبيقية',style:TextStyle(fontSize:17,height:1.4,fontWeight:FontWeight.bold,color:ink))),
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
        gap(10),LevelStrip(store:store,prefix:'story-level-',closeOnChange:true),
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


// The desk is a real entry point, separate from the distraction-free exercise route.
class LevelStrip extends StatelessWidget {
 const LevelStrip({super.key,required this.store,required this.prefix,this.closeOnChange=false});
 final Progress store;
 final String prefix;
 final bool closeOnChange;
 @override Widget build(BuildContext context)=>LayoutBuilder(builder:(context,box){
  final columns=box.maxWidth>=480?6:3;
  final width=(box.maxWidth-6*(columns-1))/columns;
  return Directionality(textDirection:TextDirection.ltr,child:Wrap(spacing:6,runSpacing:6,children:[
   for(final level in academyLevels)SizedBox(width:width,child:Semantics(selected:store.studyLevel==level,button:true,
    child:Material(color:store.studyLevel==level?accent:surface,borderRadius:BorderRadius.circular(9),
     child:InkWell(key:ValueKey('$prefix$level'),borderRadius:BorderRadius.circular(9),onTap:()async{
       if(store.studyLevel==level)return;
       final nav=Navigator.of(context);
       try{await store.selectLevel(level);if(context.mounted&&closeOnChange)nav.pop();}
       catch(_){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذّر حفظ المستوى')));}
     },child:Padding(padding:const EdgeInsets.symmetric(vertical:10,horizontal:2),
      child:Text(level,textAlign:TextAlign.center,style:TextStyle(fontFamily:'NotoSans',fontWeight:FontWeight.bold,
       color:store.studyLevel==level?Colors.white:ink,fontSize:14)))))))
  ]));
 });
}
class StudyDesk extends StatefulWidget {
 const StudyDesk({super.key,required this.store});
 final Progress store;
 @override State<StudyDesk> createState()=>_StudyDeskState();
}
class _StudyDeskState extends State<StudyDesk> {
 Progress get store=>widget.store;
 int tab=0;
 void practice(BuildContext context,{Scene? scene})=>Navigator.of(context).push(MaterialPageRoute<void>(
  builder:(_)=>ListenableBuilder(listenable:store,builder:(context,_)=>FocusSpace(
   key:ValueKey(store.studyLevel),store:store,initial:scene?.level==store.studyLevel?scene:null,
   onExit:()=>Navigator.of(context).pop()))));
 Future<void> directory(BuildContext context,int page)async{
  final dest=switch(page){
   5=>ReviewBook(store:store),6=>LanguageAtlas(store:store,level:store.studyLevel),7=>const SourcesPage(),
   _=>DirectoryPage(page:page,store:store),
  };
  final result=await Navigator.of(context).push<Object>(MaterialPageRoute<Object>(builder:(_)=>dest));
  if(context.mounted&&result is Scene&&result.level==store.studyLevel)practice(context,scene:result);
 }
 @override Widget build(BuildContext context){
  final level=store.studyLevel, unit=journeySuggestedUnit(store,store.studyLevel);
  final units=originalCourseUnits.where((u)=>u.level==level).toList();
  final completed=units.where((u)=>lessonExerciseReady(store,u)&&lessonVocabularyReady(store,u)).length;
  final due=store.dueToday(level);
  final wordDue=store.dueWords(level);
  final words=lessonWords(unit);
  final preview=words.where((w)=>store.wordMemory(w)==null||store.wordMemory(w)!.failed).firstOrNull??words.firstOrNull;
  final errors=reviewSources.where((u)=>u.level==level).fold<int>(0,(sum,u)=>sum+store.mistakes(u).length);
  return Scaffold(bottomNavigationBar:NavigationBar(height:66,selectedIndex:tab,backgroundColor:bg,indicatorColor:tint,
    onDestinationSelected:(i)=>setState(()=>tab=i),destinations:const [
      NavigationDestination(key:ValueKey('main-tab-0'),icon:Icon(Icons.home_outlined),selectedIcon:Icon(Icons.home_rounded),label:'الرئيسية'),
      NavigationDestination(key:ValueKey('main-tab-1'),icon:Icon(Icons.menu_book_outlined),selectedIcon:Icon(Icons.menu_book_rounded),label:'المنهج'),
      NavigationDestination(key:ValueKey('main-tab-2'),icon:Icon(Icons.record_voice_over_outlined),selectedIcon:Icon(Icons.record_voice_over_rounded),label:'تدريب'),
      NavigationDestination(key:ValueKey('main-tab-3'),icon:Icon(Icons.history_rounded),label:'مراجعة'),
    ]),body:SafeArea(child:tab!=0?SingleChildScrollView(key:ValueKey('desk-tab-$tab'),padding:const EdgeInsets.fromLTRB(18,12,18,24),child:switch(tab){
     1=>AcademyPanel(store:store),
     2=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[title('طبّق اللغة',size:24),gap(10),
        FilledButton.icon(onPressed:()=>practice(context),icon:const Icon(Icons.forum_outlined),label:const Text('ابدأ موقفًا تفاعليًا')),
        gap(10),OutlinedButton.icon(onPressed:()=>directory(context,2),icon:const Icon(Icons.near_me_outlined),label:const Text('مواقف الحياة')),
        gap(24),CoachSpace(store:store)]),
     _=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[title('مراجعتك',size:24),gap(8),small('استرجع ما تعلّمته وصحّح أخطاءك.'),gap(16),
       if(due.isNotEmpty)FilledButton.icon(key:const ValueKey('tab-due'),onPressed:()=>practice(context,scene:due.first),icon:const Icon(Icons.history_rounded),label:Text('راجع الآن · ${due.length}'))
       else small('لا توجد مراجعات مستحقة للمواقف الآن.'),gap(12),
       if(store.dueWords(level).isNotEmpty)...[
         FilledButton.icon(key:const ValueKey('tab-vocab'),onPressed:()=>pushPage(context,WordPractice(store:store,items:store.dueWords(level))),icon:const Icon(Icons.psychology_outlined),label:Text('كلمات للمراجعة · ${store.dueWords(level).length}')),gap(10),
       ],
       OutlinedButton.icon(key:const ValueKey('tab-errors'),onPressed:()=>directory(context,5),icon:const Icon(Icons.edit_note),label:Text('دفتر الأخطاء · $errors')),gap(12),
       OutlinedButton.icon(onPressed:()=>directory(context,3),icon:const Icon(Icons.insights_outlined),label:const Text('سجل الإتقان والنتائج')),gap(16),
       for(final item in season(level))ListTile(title:Text(item.title),subtitle:small(reviewDate(store,item)),leading:const Icon(Icons.history_edu_outlined),onTap:()=>practice(context,scene:item)),
     ]),
    }):SingleChildScrollView(key:const ValueKey('study-desk'),padding:const EdgeInsets.fromLTRB(18,8,18,24),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   Row(children:[
    const SizedBox(width:28,height:28,child:CustomPaint(painter:PrintMark())),const SizedBox(width:8),
    Expanded(child:Text('خطوة',style:const TextStyle(fontSize:23,fontWeight:FontWeight.bold,color:ink))),
    OutlinedButton.icon(key:const ValueKey('desk-level-menu'),onPressed:()=>showModalBottomSheet<void>(context:context,showDragHandle:true,builder:(c)=>SafeArea(child:Padding(
      padding:const EdgeInsets.fromLTRB(20,8,20,24),child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
       title('اختر مستوى الألمانية',size:22),gap(12),LevelStrip(store:store,prefix:'desk-level-',closeOnChange:true),
      ])))),icon:const Icon(Icons.expand_more,size:18),label:Text(level)),
    IconButton(key:const ValueKey('desk-settings'),tooltip:'إعدادات القراءة',onPressed:()=>readerSettings(context,store),icon:const Icon(Icons.tune_rounded)),
   ]),
   gap(10),
   Row(children:[
    Expanded(child:Text('الألمانية · $level',style:const TextStyle(color:subdued,fontSize:13,fontWeight:FontWeight.w600))),
    TextButton(onPressed:()=>directory(context,3),child:Text('$completed من ${units.length} دروس',style:const TextStyle(fontSize:13))),
   ]),
   LinearProgressIndicator(value:units.isEmpty?0.0:completed/units.length,minHeight:4,borderRadius:BorderRadius.circular(4)),
   gap(16),
   if(preview!=null) ...[
     DecoratedBox(decoration:const BoxDecoration(border:Border(bottom:BorderSide(color:ruleColor))),
      child:Padding(padding:const EdgeInsets.only(bottom:16),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        over('عبارتك التالية'),gap(6),
        Text(preview.term.german,textDirection:TextDirection.ltr,textAlign:TextAlign.left,
         style:const TextStyle(fontFamily:'NotoSans',color:ink,fontSize:29,height:1.22,fontWeight:FontWeight.w800)),
        gap(8),Text(preview.term.arabic,style:const TextStyle(fontSize:15,color:subdued,height:1.5)),
      ]))),
     gap(12),
   ],
   Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
     Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
       over(unit.exam?'مهمة الفصل':'درسك التالي'),gap(3),title(unit.name,size:22),small(unit.goal),
     ])),
     const SizedBox(width:10),
     FilledButton(key:const ValueKey('desk-lesson'),style:FilledButton.styleFrom(minimumSize:const Size(90,54),padding:const EdgeInsets.symmetric(horizontal:14)),
       onPressed:()=>pushPage(context,unit.exam?AcademyBrief(unit:unit,store:store):LearningJourney(unit:unit,store:store)),
       child:Text(unit.exam?'اختبر':'ابدأ')),
   ]),
   gap(12),
   Row(children:[
    Expanded(child:TextButton.icon(key:const ValueKey('desk-practice'),onPressed:()=>practice(context),icon:const Icon(Icons.forum_outlined,size:19),label:const Text('محادثة تطبيقية',style:TextStyle(fontSize:13)))),
    const SizedBox(width:4),
    Expanded(child:TextButton.icon(key:const ValueKey('desk-review'),onPressed:()=>setState(()=>tab=3),
      icon:const Icon(Icons.history_rounded,size:19),label:Text(due.length+wordDue.length>0?'راجع (${due.length+wordDue.length})':'المراجعة',style:const TextStyle(fontSize:13)))),
   ]),
   const Divider(),gap(6),
   Row(children:[Expanded(child:title('مسار التعلّم',size:22)),TextButton(onPressed:()=>setState(()=>tab=1),child:const Text('كل الدروس'))]),
   for(final chapter in khutwaChapters.where((c)=>c.level==level))...[
    CourseTrail(name:chapter.name,number:chapter.number,units:[...chapter.lessons,chapter.transfer],store:store,current:unit,
      onOpen:(u)=>pushPage(context,u.exam?AcademyBrief(unit:u,store:store):LearningJourney(unit:u,store:store))),gap(16),
   ],
   CourseTrail(name:level=='A1'?'تدريبات إضافية':'وحدات المستوى',number:level,units:academyUnits.where((u)=>u.level==level).toList(),
     store:store,current:unit,onOpen:(u)=>pushPage(context,u.exam?AcademyBrief(unit:u,store:store):LearningJourney(unit:u,store:store))),
   gap(12),small('المسار يعرض المحتوى المتاح حاليًا؛ لا يمثل منهجًا مكتملًا أو شهادة مستوى.'),
   gap(10),Row(children:[Expanded(child:TextButton.icon(onPressed:()=>directory(context,6),icon:const Icon(Icons.hub_outlined),label:const Text('خريطة المفاهيم'))),
     Expanded(child:TextButton.icon(onPressed:()=>directory(context,7),icon:const Icon(Icons.auto_stories_outlined),label:const Text('المراجع')))]),
  ]))));
 }
}
class DeskStep extends StatelessWidget{
 const DeskStep({super.key,required this.number,required this.label,required this.detail,required this.caption,required this.icon,required this.onTap});
 final String number,label,detail,caption;final IconData icon;final VoidCallback onTap;
 @override Widget build(BuildContext context)=>Material(color:Colors.transparent,child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(10),child:Container(
  padding:const EdgeInsets.symmetric(vertical:8),decoration:const BoxDecoration(border:Border(bottom:BorderSide(color:ruleColor))),child:Row(children:[
   Container(width:43,height:49,decoration:BoxDecoration(color:tint,borderRadius:BorderRadius.circular(9)),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
    Icon(icon,size:20,color:accent),Text(number,style:const TextStyle(fontFamily:'NotoSans',fontSize:10,fontWeight:FontWeight.bold,color:accent)),
   ])),const SizedBox(width:12),
   Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[over(label),title(detail,size:16),small(caption)])),
   const Icon(Icons.chevron_left,color:accent),
  ]))));
}

class CourseTrail extends StatelessWidget {
 const CourseTrail({super.key,required this.name,required this.number,required this.units,required this.store,required this.current,required this.onOpen});
 final String name,number;
 final List<AcademyUnit> units;
 final Progress store;
 final AcademyUnit current;
 final ValueChanged<AcademyUnit> onOpen;
 bool done(AcademyUnit u)=>lessonExerciseReady(store,u)&&(u.exam||lessonVocabularyReady(store,u));
 @override Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   Row(children:[
     Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
       over('الفصل $number'),gap(3),title(name,size:18),
     ])),
     Text('${units.where(done).length} من ${units.length}',style:const TextStyle(fontSize:12,fontWeight:FontWeight.w600,color:subdued)),
   ]),gap(10),
   for(int i=0;i<units.length;i++)node(units[i],i),
 ]);
 Widget node(AcademyUnit u,int i){
   final passed=done(u),active=u.id==current.id;
   return Semantics(button:true,label:'${u.name}، ${passed?'اجتزت المعيار':active?'الدرس التالي':'متاح'}',
    child:InkWell(key:ValueKey('trail-${u.id}'),onTap:()=>onOpen(u),borderRadius:BorderRadius.circular(10),
      child:IntrinsicHeight(child:Row(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        SizedBox(width:34,child:Column(children:[
          Container(width:30,height:30,alignment:Alignment.center,decoration:BoxDecoration(
           color:active?accent:passed?tint:bg,shape:BoxShape.circle,border:Border.all(color:active?accent:passed?positive:ruleColor,width:1.5)),
           child:passed?const Icon(Icons.check_rounded,size:17,color:positive):Text('${i+1}'.padLeft(2,'0'),
            style:TextStyle(fontFamily:'NotoSans',fontWeight:FontWeight.bold,fontSize:11,color:active?Colors.white:subdued))),
          if(i+1<units.length)Expanded(child:Container(width:1.5,color:ruleColor)),
        ])),
        const SizedBox(width:10),
        Expanded(child:Padding(padding:const EdgeInsets.only(bottom:10),child:Container(
          padding:const EdgeInsets.symmetric(horizontal:12,vertical:9),decoration:BoxDecoration(color:active?tint:Colors.transparent,borderRadius:BorderRadius.circular(10)),
          child:Row(children:[
           Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.center,children:[
            Text(u.name,style:TextStyle(fontSize:15,height:1.5,fontWeight:active?FontWeight.bold:FontWeight.w500,color:ink)),
            Text(u.exam?'اختبار مستقل':active?'تابع من هنا':passed?'اجتزت المعيار':'شرح وتطبيق',style:const TextStyle(fontSize:11,color:subdued)),
           ])),
           const SizedBox(width:5),
           Icon(active?Icons.play_arrow_rounded:u.exam?Icons.flag_outlined:Icons.chevron_left_rounded,color:active?accent:subdued,size:20),
          ]))))),
      ]))));
 }
}
