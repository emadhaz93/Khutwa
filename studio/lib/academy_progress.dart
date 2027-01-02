part of 'main.dart';

/// Last scored practice answer per unique item; no CEFR or fluency estimate.
String academyAnswerKey(String kind,String unit)=>'studio.academy.answer.v1.$kind.$unit';
bool? academyLastAnswer(Learning l,String kind,String unit){
  final v=l.prefs.get(academyAnswerKey(kind,unit));
  return v is bool?v:null;
}
Future<void> saveAcademyAnswer(Learning l,String kind,String unit,bool correct)async{
  if(!await l.prefs.setBool(academyAnswerKey(kind,unit),correct))throw StateError('save failed');
}
class AcademyEvidence{
  const AcademyEvidence(this.attempted,this.correct,this.total);
  final int attempted,correct,total;
  int get notAttempted=>total-attempted;
}
AcademyEvidence academyEvidence(Learning l,String kind,Iterable<String> ids){
  final unique=ids.toSet();
  final answers=unique.map((id)=>academyLastAnswer(l,kind,id)).whereType<bool>().toList();
  return AcademyEvidence(answers.length,answers.where((a)=>a).length,unique.length);
}

class AcademyProgressPage extends StatefulWidget{
  const AcademyProgressPage({super.key,required this.l});
  final Learning l;
  @override State<AcademyProgressPage> createState()=>_AcademyProgressPageState();
}
class _AcademyProgressPageState extends State<AcademyProgressPage>{
  Learning get l=>widget.l;
  Future<void> open(Widget page)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>page));
    if(mounted)setState((){});
  }
  Widget completion(String title,int done,int total,String note,Widget page)=>Padding(
    padding:const EdgeInsets.only(bottom:8),child:GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Row(children:[Expanded(child:heading(title)),PrismRatio(done:done,total:total)]),
      const SizedBox(height:6),progress(total==0?0:done/total),
      const SizedBox(height:6),caption(note),
      TextButton(onPressed:()=>open(page),child:const Text('تابع التدريب')),
    ])));
  Widget evidence(String title,AcademyEvidence e,String note,VoidCallback onTap)=>Padding(
    padding:const EdgeInsets.only(bottom:8),child:GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      heading(title),const SizedBox(height:6),
      Text(e.attempted==0?'لم تبدأ هذا التدريب بعد':'${e.correct} من ${e.attempted} إجابة صحيحة في آخر محاولاتك لكل سؤال',key:ValueKey('academy-evidence:$title')),
      caption('${e.attempted} من ${e.total} أسئلة مجرّبة · ${e.notAttempted} لم تُجرّب'),
      const SizedBox(height:6),caption(note),
      TextButton(onPressed:onTap,child:const Text('تابع التدريب')),
    ])));
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),l.prefs.getBool(nightPreference)??true),child:Builder(builder:(context){
    final listen=academyEvidence(l,'listen',academyListening.keys);
    final dictate=academyEvidence(l,'dictation',academyDictation.map((i)=>i.unit));
    final saved=academyNouns.where((n)=>l.replyCards.containsKey(academyNounCardId(n))).length;
    final check=AcademyCheckResult.load(l);
    final nextListen=academyListening.keys.where((k)=>academyLastAnswer(l,'listen',k)!=true).firstOrNull;
    final listenUnit=nextListen==null?l.byId(academyListening.keys.first):l.byId(nextListen);
    return Scaffold(appBar:AppBar(title:const Text('تقدّمي في الأكاديمية')),
      body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
        LinaCoach(title:'اعرف ماذا تتدرّب بعد',message:'هذه نتائج تمارينك المسجلة على الجهاز. لا تمثل نسبة طلاقتك أو مستواك المعتمد.',mood:'welcome'),
        const SizedBox(height:12),
        GlassPanel(child:ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.today_outlined),
          title:const Text('حصتي اليومية مع لينا'),subtitle:caption(dailyStudyStatus(l)),
          trailing:const Icon(Icons.chevron_left),onTap:()=>open(AcademyDailyStudyPage(l:l)))),
        const SizedBox(height:8),
        completion('داخل مباني المدينة',cityRooms.where((r)=>cityRoomDone(l,r)).length,cityRooms.length,'تعرّف على الأشياء في المشهد من معناها الألماني.',AcademyGameCity(l:l)),
        completion('جولة بريد لينا',linaDeliveryAt(l),linaCityDeliveries.length,'اتبع التعليمات الألمانية واختر المبنى الصحيح.',AcademyGameCity(l:l)),
        evidence('آلة الزمن اللغوية',academyEvidence(l,'time_machine',linaTimeTrips.expand((t)=>t.gates.indexed.map((e)=>timeGateId(t,e.$1)))),
          'تمييز الزمن ومعنى الجمل في سياق قصصي.',()=>open(AcademyTimeHub(l:l))),
        GlassPanel(child:ListTile(leading:const Icon(Icons.badge_outlined),title:const Text('Lina Passport'),subtitle:caption('أختام الإنجازات الفعلية'),onTap:()=>open(AcademyPassport(l:l)))),
        evidence('راديو لينا',academyEvidence(l,'radio',linaRadioEpisodes.map((e)=>e.id)),'فهم حلقات قصيرة أصلية بصوت الجهاز.',()=>open(AcademyRadioHub(l:l))),
        completion('لغة القيادة',linaDrivingModules.where((x)=>academyModuleMarks(l,x)!=null).length,linaDrivingModules.length,
          'تدريبات لغوية، وليست اختبار قيادة رسميًا.',AcademyDrivingHub(l:l)),
        completion('الكلمات المتقاطعة',linaCrosswords.where((x)=>linaCrosswordDone(l,x)).length,linaCrosswords.length,
          'ألغاز مفردات مكتملة على هذا الجهاز.',AcademyCrosswordHub(l:l)),
        completion('غرف الهروب',linaEscapeRooms.where((x)=>linaEscapeAt(l,x)==x.steps.length).length,linaEscapeRooms.length,
          'غرف اجتاز الطالب جميع ألغازها.',AcademyEscapeHub(l:l)),
        evidence('طبيب القواعد',academyEvidence(l,'grammar_doctor',grammarDoctorItems.where((item)=>item.level==l.level).map((item)=>item.id)),
          'تصحيح نماذج نحوية محددة، وليس تحليلًا عامًا للنصوص.',()=>open(AcademyGrammarDoctor(l:l))),
        for(final mode in TypingMode.values)evidence('الكتابة · ${typingModeLabel(mode)}',
          academyEvidence(l,typingKind(mode),[for(final sentences in [false,true])...typingItems(l,l.level,sentences).map((item)=>item.id)]),
          'مطابقة النموذج الإملائي لمستواك؛ لا تقيس مهارة التعبير الحر.',()=>open(AcademyTypingHub(l:l))),
        evidence('مهمات الحياة في ألمانيا',academyEvidence(l,'life_mission',academyLifeMissions.where((m)=>!m.detective).expand((m)=>m.steps.map((s)=>lifeStepId(m,s)))),
          'فهم وثائق ومواقف تعليمية، وليس تقييمًا رسميًا للمستوى.',()=>open(AcademyLifeHub(l:l,detective:false))),
        evidence('المحقق الألماني',academyEvidence(l,'life_mission',academyLifeMissions.where((m)=>m.detective).expand((m)=>m.steps.map((s)=>lifeStepId(m,s)))),
          'استنتاج الحل من الأدلة المكتوبة.',()=>open(AcademyLifeHub(l:l,detective:true))),
        completion('معلم لينا الشخصي',academyTeacherFor(l.level).where((t)=>academyTeacherMastered(l,t)).length,academyTeacherFor(l.level).length,
          'موضوعات مستواك التي أجبت عن تدريباتها بشكل صحيح في آخر محاولة.',AcademyTeacherPage(l:l)),
        completion('التأسيس والقواعد',foundationTopics.where((t)=>foundationDone(l,t)).length,foundationTopics.length,
          'موضوعات أُكملت بعد تصحيح جميع الإجابات.',AcademyFoundationPage(l:l)),
        completion('تصريف الأفعال',academyVerbs.where((v)=>foundationDone(l,v.topic)).length,academyVerbs.length,
          'أفعال أكملت تدريبات تصريفها في المضارع.',AcademyVerbPage(l:l)),
        completion('المفردات المحفوظة',saved,academyNouns.length,
          'كلمات اخترت حفظها؛ لا يعني حفظها إتقانها.',AcademyDictionaryPage(l:l)),
        completion('القراءة والقصص',academyStories.where((s)=>academyStoryDone(l,s)).length,academyStories.length,
          'فصول أُكملت تدريبات الفهم والكتابة فيها.',AcademyStoriesPage(l:l)),
        evidence('الاستماع والفهم',listen,'فهم جمل قصيرة، وليس اختبار استماع شامل.',(){if(listenUnit!=null)open(AcademyListeningPage(l:l,unit:listenUnit));}),
        evidence('الإملاء',dictate,'مطابقة النص المسموع مع بدائل لوحة المفاتيح.',()=>open(AcademyDictationPage(l:l))),
        evidence('تعرّف الأشياء بالصور',academyEvidence(l,'picture',academyPictureWords),
          'اختيار الاسم الألماني من رسم تعليمي.',()=>open(AcademyPicturePage(l:l,practice:true))),
        evidence('أدوات تعريف الأشياء',academyEvidence(l,'picture_article',academyPictureWords),
          'استرجاع der وdie وdas بعد معرفة الاسم.',()=>open(AcademyPicturePage(l:l,practice:true))),
        completion('المحادثات الكتابية',academyWrittenScenes.where((s)=>academyWrittenBest(l,s)!=null).length,academyWrittenScenes.length,
          'مواقف تم إنهاؤها، وليست اختبار محادثة شفوية.',AcademyWrittenHub(l:l)),
        GlassPanel(child:ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.record_voice_over_outlined),
          title:const Text('التقليد الصوتي'),subtitle:caption('تكرار التسجيلات البشرية ومراجعة صوتك بنفسك'),
          trailing:const Icon(Icons.chevron_left),onTap:()=>open(AcademyShadowingHub(l:l)))),
        const SizedBox(height:8),
        GlassPanel(child:ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.video_library_outlined),
          title:const Text('سينما لينا'),subtitle:caption('فهم المشاهد واسترجاع العبارات'),
          trailing:const Icon(Icons.chevron_left),onTap:()=>open(AcademyCinemaHub(l:l)))),
        const SizedBox(height:8),
        completion('التطبيق الإضافي A1',academyTransferTasks.where((t)=>academyLastAnswer(l,'transfer',t.id)==true).length,academyTransferTasks.length,
          'تطبيقات كتابية مستقلة عن درجة الدرس.',AcademyTransferHub(l:l)),
        if(advancedFor(l.level).isNotEmpty)completion('مختبر اللغة المتقدمة',advancedFor(l.level).where((s)=>advancedCorrect(l,s)==s.questions.length).length,advancedFor(l.level).length,
          'دروس اكتملت إجابات فهمها وتحليلها. الكتابة الحرة تُراجع ذاتيًا.',AcademyAdvancedHub(l:l,level:l.level)),
        completion('تركيب الجمل',academySentencesFor(l.level).where((s)=>academyLastAnswer(l,'sentence_game',s.id)==true).length,academySentencesFor(l.level).length,
          'جمل مستواك التي رتّبتها بصورة صحيحة في آخر محاولة.',AcademyGamesHub(l:l)),
        completion('نماذج الامتحانات',academyModulesFor(true).where((m)=>academyModuleMarks(l,m)!=null).length,academyModulesFor(true).length,
          'نماذج قصيرة مكتملة، وليست شهادة مستوى.',AcademyModuleHub(l:l,exam:true)),
        completion('اللغة المهنية',academyModulesFor(false).where((m)=>academyModuleMarks(l,m)!=null).length,academyModulesFor(false).length,
          'مسارات لغوية مكتملة، لا تعني اعتمادًا مهنيًا.',AcademyModuleHub(l:l,exam:false)),
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          heading('اختبار الأساسيات المكتوب'),const SizedBox(height:8),
          Text(check==null?'لم تُكمل الاختبار بعد':'آخر نتيجة: ${check.score} / ${academyCheckItems.length}'),
          if(check!=null&&check.reviewUnits.isNotEmpty)...[
            const SizedBox(height:8),caption('موضوعات تحتاج مراجعتها بناءً على آخر اختبار:'),
            for(final id in check.reviewUnits)if(l.byId(id) case final u?)
              TextButton(onPressed:()=>open(BriefPage(l:l,unit:u)),child:Text(u.title)),
          ],
          TextButton(onPressed:()=>open(AcademyCheckPage(l:l)),child:const Text('اختبار الأساسيات')),
        ])),
        const SizedBox(height:12),caption('لا توجد نتيجة رقمية للنطق أو المحادثة الحرة؛ لم نُقيّمهما آليًا.'),
      ])));
  }));
}


/// Each indicator has its own denominator and evidence source. In particular,
/// best guided-dialogue answers, latest written answers and subjective audio
/// reviews are never combined into a proficiency score.
enum LinaAnalyticsSkill {talk,listen,read,write,grammar,pronounce}
enum LinaAnalyticsAction {review,lesson,talk,listen,read,write,grammar,pronounce}
class LinaSkillEvidence {
  const LinaSkillEvidence(this.skill,this.correct,this.observed,this.available,this.note);
  final LinaAnalyticsSkill skill;
  final int correct,observed,available;
  final String note;
  int? get percent=>observed==0||skill==LinaAnalyticsSkill.pronounce?null:(100*correct/observed).round();
  int get needsPractice=>observed-correct;
  String get label=>switch(skill){
    LinaAnalyticsSkill.talk=>'المحادثة الموجهة',
    LinaAnalyticsSkill.listen=>'الاستماع',
    LinaAnalyticsSkill.read=>'القراءة وفهم الوثائق',
    LinaAnalyticsSkill.write=>'الكتابة والاسترجاع',
    LinaAnalyticsSkill.grammar=>'القواعد',
    LinaAnalyticsSkill.pronounce=>'النطق · تقييم ذاتي',
  };
}
class LinaAnalyticsDay{
  const LinaAnalyticsDay(this.date,this.lessons);
  final DateTime date;
  final int lessons;
}
class LinaAnalyticsSnapshot{
  const LinaAnalyticsSnapshot({required this.level,required this.skills,
    required this.week,required this.lessonsDone,required this.lessonsTotal,
    required this.due,required this.wordsDue,required this.cityDone,required this.cityTotal,
    required this.dailyDone,required this.dailyTotal,required this.action,required this.reason});
  final String level,reason;
  final List<LinaSkillEvidence> skills;
  final List<LinaAnalyticsDay> week;
  final int lessonsDone,lessonsTotal,wordsDue,cityDone,cityTotal,dailyDone,dailyTotal;
  final List<DueItem> due;
  final LinaAnalyticsAction action;
  int get activeDays=>week.where((d)=>d.lessons>0).length;
  int get weeklyCompletions=>week.fold(0,(n,d)=>n+d.lessons);
}
LinaAnalyticsSnapshot linaAnalytics(Learning l,DateTime now){
  final level=l.level;
  final lessons=l.forLevel(level);
  final conversations=scenarios.where((s)=>s.level==level).toList();
  var talkCorrect=0,talkObserved=0,talkAvailable=0;
  for(final scene in conversations){
    talkAvailable+=scene.turns.length;
    final score=l.conversations[scene.id];
    if(score!=null&&score>=0&&score<=scene.turns.length){
      talkCorrect+=score;talkObserved+=scene.turns.length;
    }
  }
  final listen=academyEvidence(l,'listen',academyListening.keys.where((id)=>l.byId(id)?.level==level));
  final read=academyEvidence(l,'life_mission',academyLifeMissions.where((m)=>m.level==level)
    .expand((m)=>m.steps.map((s)=>lifeStepId(m,s))));
  final write=academyEvidence(l,typingKind(TypingMode.recall),[
    for(final sentences in [false,true])...typingItems(l,level,sentences).map((t)=>t.id),
  ]);
  final topics=academyTeacherFor(level);
  final grammar=academyEvidence(l,'teacher',topics.map(academyTeacherId));
  final grammarRecall=academyEvidence(l,'teacher_recall',topics.where((t)=>t.recallPrompt.isNotEmpty).map(academyTeacherId));
  final targets=linaVoiceTargets(level);
  final ratings=targets.map((t)=>linaVoiceReview(l,t)).whereType<bool>().toList();
  final skills=[
    LinaSkillEvidence(LinaAnalyticsSkill.talk,talkCorrect,talkObserved,talkAvailable,'أفضل نتيجة محفوظة لكل حوار موجّه مكتمل، لا تقيس المحادثة الشفوية الحرة.'),
    LinaSkillEvidence(LinaAnalyticsSkill.listen,listen.correct,listen.attempted,listen.total,'آخر إجابة لكل تمرين فهم مسموع في مستواك.'),
    LinaSkillEvidence(LinaAnalyticsSkill.read,read.correct,read.attempted,read.total,'آخر إجابة في مهمات قراءة الوثائق والأدلة داخل المدينة.'),
    LinaSkillEvidence(LinaAnalyticsSkill.write,write.correct,write.attempted,write.total,'آخر إجابة في استرجاع الكلمات والجمل كتابةً؛ لا يقيس التعبير الحر.'),
    LinaSkillEvidence(LinaAnalyticsSkill.grammar,grammar.correct+grammarRecall.correct,
      grammar.attempted+grammarRecall.attempted,grammar.total+grammarRecall.total,'آخر إجابة في تدريبات القواعد والاسترجاع الكتابي لدى المدرّسة.'),
    LinaSkillEvidence(LinaAnalyticsSkill.pronounce,ratings.where((r)=>!r).length,ratings.length,targets.length,'تقييمك الشخصي بعد الاستماع إلى تسجيلك، وليس درجة صوتية آلية.'),
  ];
  final week=[for(int i=6;i>=0;i--)
    LinaAnalyticsDay(DateTime(now.year,now.month,now.day-i),l.lessonsOn(DateTime(now.year,now.month,now.day-i)))];
  final due=l.due(now).where((r)=>l.byId(r.unit)?.level==level).toList();
  final daily=linaHomePlan(l,now);
  final city=linaCityJourney(l,now);
  final tutor=academyTeacherNext(l,level);
  final tutorReason=academyTeacherReason(l,tutor);
  var action=LinaAnalyticsAction.lesson;
  var reason='تابع الدرس التالي في مسارك التعليمي.';
  LinaAnalyticsAction skillAction(LinaAnalyticsSkill s)=>switch(s){
    LinaAnalyticsSkill.talk=>LinaAnalyticsAction.talk,LinaAnalyticsSkill.listen=>LinaAnalyticsAction.listen,
    LinaAnalyticsSkill.read=>LinaAnalyticsAction.read,LinaAnalyticsSkill.write=>LinaAnalyticsAction.write,
    LinaAnalyticsSkill.grammar=>LinaAnalyticsAction.grammar,LinaAnalyticsSkill.pronounce=>LinaAnalyticsAction.pronounce,
  };
  String focusKey(LinaAnalyticsSkill s)=>switch(s){
    LinaAnalyticsSkill.talk=>'talk',LinaAnalyticsSkill.listen=>'listen',
    LinaAnalyticsSkill.read=>'read',LinaAnalyticsSkill.write=>'write',
    LinaAnalyticsSkill.pronounce=>'pronounce',LinaAnalyticsSkill.grammar=>'grammar',
  };
  if(due.isNotEmpty){
    action=LinaAnalyticsAction.review;
    reason='لديك ${due.length} سؤال مراجعة مستحق في مستواك.';
  }else if(tutorReason==AcademyTeacherReason.correction||tutorReason==AcademyTeacherReason.recall){
    action=LinaAnalyticsAction.grammar;
    reason=academyTeacherReasonLabel(tutorReason);
  }else{
    // Respect the selected focus before other recorded practice needs.
    // No sorting or comparison of unrelated accuracy percentages.
    final focused=skills.where((s)=>l.focusSkills.contains(focusKey(s.skill))).toList();
    final others=skills.where((s)=>!l.focusSkills.contains(focusKey(s.skill))).toList();
    final candidate=[...focused,...others].where((s)=>s.needsPractice>0).firstOrNull;
    final untouched=focused.where((s)=>s.observed==0&&s.available>0).firstOrNull;
    if(candidate!=null){
      action=skillAction(candidate.skill);
      reason=candidate.skill==LinaAnalyticsSkill.pronounce?'حددت أهدافًا صوتية تحتاج إلى مزيد من التدريب.'
        :'راجع تدريبات ${candidate.label} التي لم تجب عنها بشكل صحيح.';
    }else if(untouched!=null){
      action=skillAction(untouched.skill);
      reason='ابدأ تدريب ${untouched.label} وفق المهارة التي اخترتها؛ لا توجد نتائج كافية بعد.';
    }
  }
  return LinaAnalyticsSnapshot(level:level,skills:skills,week:week,
    lessonsDone:lessons.where((u)=>l.completed.containsKey(u.id)).length,lessonsTotal:lessons.length,
    due:due,wordsDue:l.wordsDue(now).length,cityDone:city.where((m)=>m.state==LinaCityMissionState.mastered).length,
    cityTotal:city.length,dailyDone:daily.completed,dailyTotal:daily.steps.length,action:action,reason:reason);
}

class LinaAnalyticsPage extends StatefulWidget{
  const LinaAnalyticsPage({super.key,required this.l});
  final Learning l;
  @override State<LinaAnalyticsPage> createState()=>_LinaAnalyticsPageState();
}
class _LinaAnalyticsPageState extends State<LinaAnalyticsPage>{
  Learning get l=>widget.l;
  Future<void> open(Widget page)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>page));
    if(mounted)setState((){});
  }
  void train(LinaAnalyticsAction action,LinaAnalyticsSnapshot data){
    switch(action){
      case LinaAnalyticsAction.review:
        final refs=<QuestionRef>[];
        for(final item in data.due.take(5)){
          final unit=l.byId(item.unit);
          if(unit!=null&&item.index>=0&&item.index<unit.steps.length)refs.add(QuestionRef(unit,item.index));
        }
        if(refs.isNotEmpty)open(ExercisePage(l:l,items:refs));
        break;
      case LinaAnalyticsAction.lesson:open(BriefPage(l:l,unit:l.next));break;
      case LinaAnalyticsAction.talk:
        final pool=scenarios.where((s)=>s.level==l.level).toList();
        final scene=pool.where((s)=>l.dialogueDrafts.containsKey(s.id)).firstOrNull
          ??pool.where((s)=>l.conversations.containsKey(s.id)&&!worldMastered(l,s)).firstOrNull
          ??linaFlowConversation(l);
        if(scene!=null)open(DialoguePage(l:l,scene:scene));
        break;
      case LinaAnalyticsAction.listen:
        final ids=academyListening.keys.where((id)=>l.byId(id)?.level==l.level).toList();
        final id=ids.where((id)=>academyLastAnswer(l,'listen',id)==false).firstOrNull
          ??ids.where((id)=>academyLastAnswer(l,'listen',id)==null).firstOrNull??ids.firstOrNull;
        if(id!=null&&l.byId(id)!=null){open(AcademyListeningPage(l:l,unit:l.byId(id)!));}
        else{open(const ListeningLibrary());}
        break;
      case LinaAnalyticsAction.read:open(LinaCityJourneyPage(l:l));break;
      case LinaAnalyticsAction.write:open(AcademyTypingHub(l:l));break;
      case LinaAnalyticsAction.grammar:open(LinaPersonalTeacherPage(l:l));break;
      case LinaAnalyticsAction.pronounce:open(LinaVoiceLab(l:l));break;
    }
  }
  LinaAnalyticsAction actionFor(LinaAnalyticsSkill s)=>switch(s){
    LinaAnalyticsSkill.talk=>LinaAnalyticsAction.talk,LinaAnalyticsSkill.listen=>LinaAnalyticsAction.listen,
    LinaAnalyticsSkill.read=>LinaAnalyticsAction.read,LinaAnalyticsSkill.write=>LinaAnalyticsAction.write,
    LinaAnalyticsSkill.grammar=>LinaAnalyticsAction.grammar,LinaAnalyticsSkill.pronounce=>LinaAnalyticsAction.pronounce,
  };
  Widget skillCard(LinaSkillEvidence s,LinaAnalyticsSnapshot data){
    final voice=s.skill==LinaAnalyticsSkill.pronounce;
    return Padding(padding:const EdgeInsets.only(bottom:8),child:GlassPanel(
      padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        Row(children:[Expanded(child:heading(s.label)),
          if(s.percent!=null)Text('${s.percent}%',style:TextStyle(color:auroraAccent(context),fontWeight:FontWeight.bold)),
        ]),
        const SizedBox(height:6),
        if(s.observed==0)const Text('لا توجد نتائج مسجلة بعد')
        else if(voice)Text('${s.correct} أكثر ارتياحًا · ${s.needsPractice} تحتاج تدريبًا')
        else...[
          Text('${s.correct} من ${s.observed} إجابات صحيحة'),
          const SizedBox(height:5),progress(s.correct/s.observed),
        ],
        caption('${s.observed} من ${s.available} أهداف لها نتائج مسجلة'),
        const SizedBox(height:4),caption(s.note),
        TextButton.icon(key:ValueKey('analytics:skill:${s.skill.name}'),
          onPressed:()=>train(actionFor(s.skill),data),icon:const Icon(Icons.arrow_forward_rounded),label:const Text('تدرّب على هذه المهارة')),
      ])));
  }
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),l.prefs.getBool(nightPreference)??true),
    child:Builder(builder:(context){
      final data=linaAnalytics(l,DateTime.now());
      return Scaffold(appBar:AppBar(title:const Text('Lina Analytics · تحليلي')),
        body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
          LinaCoach(title:'اعرف تقدمك خطوة بخطوة',
            message:'هذه مؤشرات من نشاطك الفعلي. لا نخلط بين درجات التمارين ومستوى اللغة أو جودة النطق.',mood:'welcome'),
          const SizedBox(height:12),
          GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            heading('مساري التعليمي · ${data.level}'),
            caption('المستوى الذي اخترته، وليس مستوى مقاسًا تلقائيًا.'),
            const SizedBox(height:8),
            Text('الدروس المجتازة: ${data.lessonsDone} / ${data.lessonsTotal}'),
            const SizedBox(height:5),progress(data.lessonsTotal==0?0:data.lessonsDone/data.lessonsTotal),
            const SizedBox(height:10),
            Text('خطة اليوم: ${data.dailyDone} / ${data.dailyTotal} مهام'),
            Text('مهمات المدينة الصحيحة بالكامل: ${data.cityDone} / ${data.cityTotal}'),
            Text('المراجعات المستحقة في مستواك: ${data.due.length}'),
            Text('بطاقات الكلمات المتاحة للمراجعة أو التعلم: ${data.wordsDue}'),
          ])),
          const SizedBox(height:12),
          GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            heading('توصية لينا التالية'),const SizedBox(height:6),Text(data.reason),
            const SizedBox(height:8),PrismAction(key:const ValueKey('analytics:recommendation'),
              label:'ابدأ التدريب المقترح',onTap:()=>train(data.action,data),icon:Icons.play_arrow_rounded),
          ])),
          const SizedBox(height:12),
          GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            heading('آخر سبعة أيام'),
            caption('${data.activeDays} أيام فيها دروس مجتازة · ${data.weeklyCompletions} إنجازات يومية للدروس'),
            const SizedBox(height:8),PrismWeekChart(l:l),
            caption('الرسم يعرض الدروس المجتازة فقط، وليس ساعات الدراسة أو جميع الأنشطة.'),
          ])),
          const SizedBox(height:14),heading('نتائج المهارات'),
          caption('النسبة داخل كل بطاقة تخص الإجابات المسجلة فيها فقط. لا تمثل طلاقتك ولا تُجمع في نسبة عامة.'),
          const SizedBox(height:8),
          for(final skill in data.skills)skillCard(skill,data),
          GlassPanel(child:ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.insights_outlined),
            title:const Text('التقرير التفصيلي للأكاديمية'),subtitle:caption('نتائج بقية التدريبات والألعاب والامتحانات'),
            trailing:const Icon(Icons.chevron_left),onTap:()=>open(AcademyProgressPage(l:l)))),
        ])));
    }));
}
