part of 'main.dart';

/// A live review queue built only from recorded errors, independent of
/// scheduled core review. Retakes update the original evidence.
class AcademyWeakness{
  const AcademyWeakness(this.id,this.group,this.title,this.errors,this.page);
  final String id,group,title;
  final int errors;
  final Widget Function() page;
}
List<AcademyWeakness> academyWeaknesses(Learning l){
  final result=<AcademyWeakness>[];
  for(final t in academyTeacherTasks){
    final id=academyTeacherId(t);
    final n=(academyLastAnswer(l,'teacher',id)==false?1:0)+(t.recallPrompt.isNotEmpty&&academyLastAnswer(l,'teacher_recall',id)==false?1:0);
    if(n>0)result.add(AcademyWeakness('teacher:$id','المعلم الشخصي','${t.level} · ${t.title}',n,()=>AcademyTeacherPage(l:l,initialTask:t)));
  }
  for(final id in academyListening.keys){
    final u=l.byId(id);
    if(u!=null&&academyLastAnswer(l,'listen',id)==false)result.add(AcademyWeakness('listen:$id','الاستماع',u.title,1,()=>AcademyListeningPage(l:l,unit:u)));
  }
  for(final item in academyDictation){
    if(academyLastAnswer(l,'dictation',item.unit)==false)result.add(AcademyWeakness('dictation:${item.unit}','الإملاء',l.byId(item.unit)?.title??item.unit,1,()=>AcademyDictationPage(l:l,onlyUnit:item.unit)));
  }
  for(final word in academyPictureWords){
    for(final article in [false,true]){
      final kind=article?'picture_article':'picture';
      if(academyLastAnswer(l,kind,word)==false)result.add(AcademyWeakness('$kind:$word',article?'أدوات التعريف':'الصور',
        'سؤال الصورة ${academyPictureWords.indexOf(word)+1}',1,()=>AcademyPicturePage(l:l,practice:true,onlyWord:word,onlyArticle:article)));
    }
  }
  for(final s in advancedLessons){
    final n=s.questions.indexed.where((e)=>academyLastAnswer(l,'advanced',advancedQuestionId(s,e.$1))==false).length;
    if(n>0)result.add(AcademyWeakness('advanced:${s.id}','مختبر اللغة المتقدمة',s.title,n,()=>AcademyAdvancedPage(l:l,lesson:s)));
  }
  for(final level in Learning.levels){
    final wrong=memoryWords(l,level).where((w)=>academyLastAnswer(l,'memory_recall',recallWordId(level,w))==false).toList();
    if(wrong.isNotEmpty)result.add(AcademyWeakness('memory-recall:$level','الاسترجاع الكتابي','مفردات · $level',wrong.length,()=>AcademyRecallGame(l:l,initialLevel:level,initialWords:wrong.take(6).toList())));
  }
  for(final task in academyTransferTasks){
    if(academyLastAnswer(l,'transfer',task.id)==false)result.add(AcademyWeakness('transfer:${task.id}','التطبيق الإضافي',l.byId(task.unit)?.title??task.unit,1,()=>AcademyTransferPage(l:l,tasks:[task])));
  }
  for(final level in Learning.levels){
    final n=academySentencesFor(level).where((s)=>academyLastAnswer(l,'sentence_game',s.id)==false).length;
    if(n>0)result.add(AcademyWeakness('sentence-game:$level','تركيب الجمل','تركيب الجمل · $level',n,()=>AcademySentenceGame(l:l,level:level)));
  }
  for(final m in [...academyModules,...linaNewCareerModules,...linaDrivingModules]){
    final marks=academyModuleMarks(l,m);
    final n=marks?.where((v)=>!v).length??0;
    if(n>0)result.add(AcademyWeakness(m.id,m.exam?'نماذج الامتحانات':'اللغة المهنية',m.title,n,()=>AcademyModulePage(l:l,module:m)));
  }
  for(final mission in academyLifeMissions){
    final errors=mission.steps.where((s)=>academyLastAnswer(l,'life_mission',lifeStepId(mission,s))==false).length;
    if(errors>0)result.add(AcademyWeakness('life:${mission.id}',mission.detective?'المحقق الألماني':'عِش في ألمانيا',mission.title,errors,()=>AcademyLifePage(l:l,mission:mission)));
  }
  for(final level in Learning.levels){
    for(final sentences in [false,true]){
      final pool=typingItems(l,level,sentences);
      for(final mode in TypingMode.values){
        final wrong=pool.where((item)=>academyLastAnswer(l,typingKind(mode),item.id)==false).toList();
        if(wrong.isNotEmpty)result.add(AcademyWeakness('typing:$level:$sentences:${mode.name}','مختبر الكتابة',
          '$level · ${sentences?'جمل':'كلمات'} · ${typingModeLabel(mode)}',wrong.length,
          ()=>AcademyTypingPage(l:l,level:level,sentences:sentences,mode:mode,items:wrong.take(5).toList())));
      }
    }
  }
  for(final level in Learning.levels){
    final wrong=grammarDoctorItems.where((item)=>item.level==level&&academyLastAnswer(l,'grammar_doctor',item.id)==false).toList();
    if(wrong.isNotEmpty)result.add(AcademyWeakness('grammar-doctor:$level','طبيب القواعد',level,wrong.length,()=>AcademyGrammarDoctor(l:l,initialLevel:level,items:wrong)));
  }
  for(final room in linaEscapeRooms){
    final errors=room.steps.where((s)=>academyLastAnswer(l,'escape_room','${room.id}:${s.id}')==false).length;
    if(errors>0)result.add(AcademyWeakness('escape:${room.id}','غرفة الهروب',room.title,errors,()=>AcademyEscapePage(l:l,room:room)));
  }
  for(final episode in linaRadioEpisodes){
    if(academyLastAnswer(l,'radio',episode.id)==false)result.add(AcademyWeakness('radio:${episode.id}','راديو لينا',episode.title,1,()=>AcademyRadioPage(l:l,episode:episode)));
  }
  for(final trip in linaTimeTrips){
    final n=trip.gates.indexed.where((e)=>academyLastAnswer(l,'time_machine',timeGateId(trip,e.$1))==false).length;
    if(n>0)result.add(AcademyWeakness('time:${trip.id}','آلة الزمن اللغوية',trip.title,n,()=>AcademyTimePage(l:l,trip:trip)));
  }
  for(final room in cityRooms){
    final wrong=room.objects.where((o)=>academyLastAnswer(l,'city_objects',cityObjectId(room,o))==false).length;
    if(wrong>0)result.add(AcademyWeakness('city-objects:${room.id}','داخل المدينة',room.title,wrong,()=>AcademyCityRoom(l:l,room:room)));
  }
  final check=AcademyCheckResult.load(l);
  if(check!=null&&check.reviewUnits.isNotEmpty)result.add(AcademyWeakness('foundation-check','الاختبارات','اختبار الأساسيات A1',check.reviewUnits.length,()=>AcademyCheckPage(l:l)));
  return result;
}
class AcademyReviewPage extends StatefulWidget{
  const AcademyReviewPage({super.key,required this.l});
  final Learning l;
  @override State<AcademyReviewPage> createState()=>_AcademyReviewPageState();
}
class _AcademyReviewPageState extends State<AcademyReviewPage>{
  String? group;
  Future<void> open(AcademyWeakness entry)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>entry.page()));
    if(mounted)setState((){});
  }
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),child:Builder(builder:(context){
    final all=academyWeaknesses(widget.l);
    final groups=all.map((v)=>v.group).toSet();
    final selected=groups.contains(group)?group:null;
    final visible=all.where((v)=>selected==null||v.group==selected);
    return Scaffold(appBar:AppBar(title:const Text('مراجعة الأكاديمية')),
      body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
        LinaCoach(title:all.isEmpty?'لا توجد أخطاء مسجلة':'لنراجع ما يحتاج تثبيتًا',
          message:all.isEmpty?'ستظهر هنا الأخطاء بعد حل تدريبات الأكاديمية. عدم وجود أخطاء لا يعني إتقان اللغة.':'${all.length} موضوعًا أو تدريبًا يحتاج إعادة المحاولة، وفيها ${all.fold<int>(0,(n,v)=>n+v.errors)} إجابة غير صحيحة في آخر النتائج.',mood:'welcome'),
        const SizedBox(height:12),
        if(all.isNotEmpty)...[
          Wrap(spacing:6,runSpacing:4,children:[
            ChoiceChip(label:const Text('الكل'),selected:selected==null,onSelected:(_)=>setState(()=>group=null)),
            for(final g in groups)ChoiceChip(label:Text(g),selected:selected==g,onSelected:(_)=>setState(()=>group=g)),
          ]),
          const SizedBox(height:8),
          for(final item in visible)Padding(padding:const EdgeInsets.only(bottom:8),child:GlassPanel(child:ListTile(
            key:ValueKey('academy-weakness:${item.id}'),contentPadding:EdgeInsets.zero,title:Text(item.title),
            subtitle:caption('${item.group} · ${item.errors} إجابة تحتاج مراجعة'),
            trailing:const Icon(Icons.arrow_back_rounded),onTap:()=>open(item),
          ))),
        ],
        const SizedBox(height:12),
        caption('تختفي الأخطاء بعد تصحيح آخر نتيجة. نماذج الامتحانات والمسارات المهنية تعاد كاملة لحفظ نتيجة متسقة. المراجعة المتباعدة الأصلية مستقلة وتظل متاحة.'),
      ])));
  }));
}
