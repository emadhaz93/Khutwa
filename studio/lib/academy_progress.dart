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
