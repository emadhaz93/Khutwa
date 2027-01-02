part of 'main.dart';

/// A different real recorded expression each calendar day. The text and
/// translation are tied to the same bundled recording, never synthesized.
class DailyHumanPhrase extends StatefulWidget {
  const DailyHumanPhrase({super.key,required this.bank});
  final Future<HumanVoiceBank> bank;
  @override State<DailyHumanPhrase> createState()=>_DailyHumanPhraseState();
}
class _DailyHumanPhraseState extends State<DailyHumanPhrase> with WidgetsBindingObserver {
  final player=HumanReferencePlayer();
  bool busy=false;
  String error='';
  @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);}
  @override void didChangeAppLifecycleState(AppLifecycleState state){
    if(state==AppLifecycleState.paused||state==AppLifecycleState.detached){
      unawaited(player.stop().catchError((Object _){}));
    }
  }
  @override void dispose(){WidgetsBinding.instance.removeObserver(this);unawaited(player.close().catchError((Object _){}));super.dispose();}
  Future<void> play(HumanClip clip)async{
    if(busy)return;
    setState((){busy=true;error='';});
    try{await player.play(clip.file);}
    catch(_){if(mounted)setState(()=>error='تعذّر تشغيل التسجيل. حاول مرة أخرى.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>FutureBuilder<HumanVoiceBank>(
    future:widget.bank,builder:(context,snap){
      final clips=snap.data?.questions;
      if(clips==null||clips.isEmpty)return const SizedBox.shrink();
      final now=DateTime.now();
      final day=DateTime.utc(now.year,now.month,now.day).difference(DateTime.utc(2026,1,1)).inDays;
      final clip=clips[day%clips.length].clip;
      return Padding(padding:const EdgeInsets.only(top:12),child:GlassPanel(
        color:const Color(0xffe9e6fc),padding:const EdgeInsets.all(12),
        child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Row(children:[
            Icon(Icons.graphic_eq_rounded,color:auroraNight(context)?const Color(0xffc1b5fa):const Color(0xff5947a0),size:20),
            const SizedBox(width:8),Expanded(child:heading('عبارة اليوم')),
            caption('صوت بشري'),
          ]),
          const SizedBox(height:8),
          Row(children:[
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
              german(clip.de,size:17),Text(clip.ar),
            ])),
            const SizedBox(width:8),
            IconButton.filled(tooltip:'استمع إلى عبارة اليوم',onPressed:busy?null:()=>play(clip),
              style:IconButton.styleFrom(backgroundColor:const Color(0xff5947a0),foregroundColor:Colors.white),
              icon:const Icon(Icons.play_arrow_rounded)),
          ]),
          if(error.isNotEmpty)Text(error),
        ]),
      ));
    });
}

/// Visual skill tiles grow with text; no fixed-height label clipping.
class SkillTile extends StatelessWidget{
  const SkillTile({super.key,required this.icon,required this.title,required this.detail,required this.color,required this.onTap,this.wide=false});
  final IconData icon;
  final String title,detail;
  final Color color;
  final VoidCallback onTap;
  final bool wide;
  @override Widget build(BuildContext context){
    final night=auroraNight(context);
    final art=PrismSkillArt(icon:icon,accent:color);
    final labels=Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:wide?CrossAxisAlignment.start:CrossAxisAlignment.center,children:[
      Text(title,textAlign:wide?TextAlign.start:TextAlign.center,style:TextStyle(fontSize:15,fontWeight:FontWeight.w800,color:auroraInk(context))),
      Text(detail,textAlign:wide?TextAlign.start:TextAlign.center,style:TextStyle(fontSize:11,color:auroraMuted(context),height:1.4)),
    ]);
    return Material(color:Colors.transparent,borderRadius:BorderRadius.circular(20),child:InkWell(
      onTap:onTap,borderRadius:BorderRadius.circular(20),child:Container(
        padding:const EdgeInsets.all(10),decoration:BoxDecoration(
          gradient:LinearGradient(begin:Alignment.topRight,end:Alignment.bottomLeft,colors:night?
            [Color.alphaBlend(color.withValues(alpha:.46),const Color(0xff241635)),Color.alphaBlend(color.withValues(alpha:.10),const Color(0xff141329))]:
            [Color.alphaBlend(color.withValues(alpha:.55),Colors.white),const Color(0xfff8f6fc)]),
          border:Border.all(color:night?color.withValues(alpha:.58):color.withValues(alpha:.85)),borderRadius:BorderRadius.circular(20),
          boxShadow:const [BoxShadow(color:Color(0x26090420),blurRadius:10,offset:Offset(0,4))]),
        child:wide?Row(children:[art,const SizedBox(width:10),Expanded(child:labels),Icon(Icons.chevron_left,color:auroraAccent(context))]):
          Column(mainAxisAlignment:MainAxisAlignment.center,children:[art,const SizedBox(height:5),labels]),
      )));
  }
}
Widget skillPair(Widget a,Widget b)=>IntrinsicHeight(child:Row(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
  Expanded(child:a),const SizedBox(width:10),Expanded(child:b),
]));

/// Keep the daily overview useful even before the first completed lesson.
/// Counts describe actual completed work, not inferred language proficiency.
class LearningActivity extends StatelessWidget {
  const LearningActivity({super.key,required this.l});
  final Learning l;
  @override Widget build(BuildContext context){
    final mastered=linaAllModules.where((m)=>l.prefs.getBool(linaPassedKey(m))==true).length;
    final answered=l.attempted;
    return GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      heading('نشاطك التعليمي'),
      const SizedBox(height:10),
      _activity('التمارين الصحيحة',l.correct,answered),
      const SizedBox(height:12),
      _activity('مواقف المحادثة المكتملة',l.conversations.keys.where((id)=>scenarios.any((s)=>s.id==id)).length,scenarios.length),
      const SizedBox(height:12),
      _activity('وحدات لينا المجتازة',mastered,linaAllModules.length),
      const SizedBox(height:8),caption('هذه نتائج نشاطك داخل التطبيق، وليست تقييمًا معتمدًا لمستواك.'),
    ]));
  }
  Widget _activity(String label,int count,int total)=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    Row(children:[Expanded(child:Text(label)),caption('$count / $total')]),
    const SizedBox(height:6),progress(total==0?0:count/total),
  ]);
}

/// Two compact tiles, matching the design board: streak and daily target.
/// A daily route built from saved learning activity, not decorative progress.
enum LinaFlowStep {lesson,recall,challenge,complete}

/// Resume unfinished work before suggesting fresh activities.
/// Recommendations never change the course order or award progress.
LinaFlowStep linaNextFlow(LinaDailyRoute route,{
  bool lessonDraft=false,bool recallDraft=false,bool challengeDraft=false,
}){
  if(lessonDraft&&!route.lessonDone)return LinaFlowStep.lesson;
  if(recallDraft&&!route.recallDone)return LinaFlowStep.recall;
  if(challengeDraft&&route.challengeScore==null)return LinaFlowStep.challenge;
  if(!route.lessonDone)return LinaFlowStep.lesson;
  if(!route.recallDone)return LinaFlowStep.recall;
  if(route.challengeScore==null)return LinaFlowStep.challenge;
  return LinaFlowStep.complete;
}
LinaFlowStep linaFlowFor(Learning l,DateTime now){
  final session=loadDailyStudy(l,now);
  return linaNextFlow(linaDailyRoute(l,now),lessonDraft:l.draft(l.next)!=null,
    recallDraft:session.marks.isNotEmpty&&!session.complete,
    challengeDraft:l.challengeDrafts.containsKey(l.challengeKey(now)));
}
String linaFlowHint(LinaFlowStep step)=>switch(step){
  LinaFlowStep.lesson=>'التالي: درس من المنهج',
  LinaFlowStep.recall=>'التالي: ثبّت الكلمات في ذاكرتك',
  LinaFlowStep.challenge=>'التالي: اختبر نفسك',
  LinaFlowStep.complete=>'أكملت خطتك اليوم',
};
Scenario? linaFlowConversation(Learning l){
  final matching=scenarios.where((s)=>s.level==l.level).toList();
  if(matching.isEmpty)return null;
  for(final scene in matching){
    if(l.dialogueDrafts.containsKey(scene.id))return scene;
  }
  for(final scene in matching){
    if(!l.conversations.containsKey(scene.id))return scene;
  }
  return matching.first;
}
class LinaDailyRoute {
  const LinaDailyRoute(this.lessonCount,this.lessonGoal,this.recallDone,this.challengeScore);
  final int lessonCount,lessonGoal;
  final bool recallDone;
  final int? challengeScore;
  bool get lessonDone=>lessonCount>=lessonGoal;
  int get completed=>[lessonDone,recallDone,challengeScore!=null].where((v)=>v).length;
}
LinaDailyRoute linaDailyRoute(Learning l,DateTime now)=>LinaDailyRoute(
  l.lessonsOn(now),math.max(1,l.goal),loadDailyStudy(l,now).complete,l.challenges[l.challengeKey(now)],
);
class LinaDailyJourney extends StatelessWidget{
  const LinaDailyJourney({super.key,required this.l,required this.openLesson,required this.openRecall,required this.openChallenge,this.openConversation});
  final Learning l;
  final VoidCallback openLesson,openRecall,openChallenge;
  final ValueChanged<Scenario>? openConversation;
  @override Widget build(BuildContext context){
    final now=DateTime.now(),route=linaDailyRoute(l,DateTime.now());
    final next=linaFlowFor(l,now);
    final scene=linaFlowConversation(l);
    Widget step(int number,IconData icon,String title,String detail,bool done,VoidCallback action)=>Padding(
      padding:const EdgeInsets.only(top:6),child:ListTile(contentPadding:EdgeInsets.zero,dense:true,
        leading:CircleAvatar(radius:20,backgroundColor:auroraAccent(context).withValues(alpha:.15),
          child:Icon(done?Icons.check_rounded:icon,color:auroraAccent(context),size:21)),
        title:Text('$number · $title',style:const TextStyle(fontWeight:FontWeight.w700)),
        subtitle:caption(detail),trailing:const Icon(Icons.chevron_left),onTap:action));
    return Padding(padding:const EdgeInsets.fromLTRB(16,0,16,12),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      progress(route.completed/3),
      const SizedBox(height:8),
      if(next!=LinaFlowStep.complete)...[
        caption(linaFlowHint(next)),
        const SizedBox(height:6),
        fullButton('ابدأ الخطوة التالية',switch(next){LinaFlowStep.lesson=>openLesson,LinaFlowStep.recall=>openRecall,LinaFlowStep.challenge=>openChallenge,LinaFlowStep.complete=>null},icon:Icons.play_arrow_rounded),
      ],
      step(1,Icons.auto_stories_outlined,'درس من المنهج','${route.lessonCount} من ${route.lessonGoal} دروس اليوم',route.lessonDone,openLesson),
      const Divider(height:1),
      step(2,Icons.psychology_outlined,'حصتي اليومية مع لينا',dailyStudyStatus(l),route.recallDone,openRecall),
      const Divider(height:1),
      step(3,Icons.bolt_outlined,'اختبر نفسك اليوم',route.challengeScore==null?'خمسة أسئلة تناسب مستواك':'نتيجتك ${route.challengeScore} من 5',route.challengeScore!=null,openChallenge),
      if(route.completed==3)...[
        const SizedBox(height:8),
        heading('أنجزت مهام اليوم كلها!'),
        caption('تقدّمك محفوظ. خذ استراحة أو جرّب محادثة إضافية إذا أحببت.'),
        if(scene!=null&&openConversation!=null)OutlinedButton.icon(
          onPressed:()=>openConversation!(scene),icon:const Icon(Icons.forum_outlined),
          label:Text('محادثة إضافية: ${scene.title}')),
      ],
    ]));
  }
}
/// The dashboard is a read-only projection of the existing local learning
/// records. The time budget is a suggestion, not a measured duration or a
/// promise that a full lesson fits within that time.
class LinaHomePlan {
  const LinaHomePlan({
    required this.minutes,required this.route,required this.recall,
    required this.questionDue,required this.wordDue,required this.moduleDue,
    required this.weakQuestions,required this.next,
  });
  final int minutes,questionDue,wordDue,moduleDue,weakQuestions;
  final LinaDailyRoute route;
  final DailyStudy recall;
  final LinaFlowStep next;
  int get dueCount=>questionDue+wordDue+moduleDue;
  bool get includesRecall=>minutes>=10;
  bool get includesChallenge=>minutes>=15;
  List<LinaFlowStep> get steps=>[
    LinaFlowStep.lesson,
    if(includesRecall)LinaFlowStep.recall,
    if(includesChallenge)LinaFlowStep.challenge,
  ];
  bool isDone(LinaFlowStep step)=>switch(step){
    LinaFlowStep.lesson=>route.lessonDone,
    LinaFlowStep.recall=>route.recallDone,
    LinaFlowStep.challenge=>route.challengeScore!=null,
    LinaFlowStep.complete=>true,
  };
  int get completed=>steps.where(isDone).length;
  double get ratio=>completed/steps.length;
}
LinaHomePlan linaHomePlan(Learning l,DateTime now){
  final minutes=const [5,10,15,20,30].contains(l.dailyMinutes)?l.dailyMinutes:5;
  final recall=loadDailyStudy(l,now);
  final route=linaDailyRoute(l,now);
  final questions=l.due(now),words=l.wordsDue(now),modules=linaDueModules(l,now:now);
  final unfinished=<LinaFlowStep>[
    if(!route.lessonDone)LinaFlowStep.lesson,
    if(minutes>=10&&!route.recallDone)LinaFlowStep.recall,
    if(minutes>=15&&route.challengeScore==null)LinaFlowStep.challenge,
  ];
  var next=unfinished.isEmpty?LinaFlowStep.complete:unfinished.first;
  if(unfinished.contains(LinaFlowStep.lesson)&&l.draft(l.next)!=null){
    next=LinaFlowStep.lesson;
  }else if(unfinished.contains(LinaFlowStep.recall)&&recall.marks.isNotEmpty){
    next=LinaFlowStep.recall;
  }else if(unfinished.contains(LinaFlowStep.challenge)&&l.challengeDrafts.containsKey(l.challengeKey(now))){
    next=LinaFlowStep.challenge;
  }else if(unfinished.contains(LinaFlowStep.recall)&&questions.any((q)=>q.stage==0&&l.byId(q.unit)?.level==l.level)){
    // The existing adaptive study session uses the most relevant weak lesson.
    next=LinaFlowStep.recall;
  }
  return LinaHomePlan(minutes:minutes,route:route,recall:recall,
    questionDue:questions.length,wordDue:words.length,moduleDue:modules.length,
    weakQuestions:questions.where((q)=>q.stage==0&&l.byId(q.unit)?.level==l.level).length,next:next);
}

class LinaSmartHomeCard extends StatelessWidget{
  const LinaSmartHomeCard({super.key,required this.plan,required this.l,
    required this.openStep,required this.openReview,required this.editPlan,required this.openFocus});
  final LinaHomePlan plan;
  final Learning l;
  final ValueChanged<LinaFlowStep> openStep;
  final VoidCallback openReview,editPlan;
  final ValueChanged<PrismFocusPlan> openFocus;
  Widget task(BuildContext context,LinaFlowStep step){
    final finished=plan.isDone(step),next=plan.next==step;
    final icon=switch(step){
      LinaFlowStep.lesson=>Icons.auto_stories_outlined,
      LinaFlowStep.recall=>Icons.psychology_outlined,
      _=>Icons.bolt_outlined,
    };
    final label=switch(step){
      LinaFlowStep.lesson=>'درس من المنهج',
      LinaFlowStep.recall=>'استرجاع الكلمات',
      _=>'اختبر نفسك اليوم',
    };
    final detail=switch(step){
      LinaFlowStep.lesson=>'${plan.route.lessonCount} من ${plan.route.lessonGoal} دروس اليوم',
      LinaFlowStep.recall=>plan.recall.complete?'نتيجتك ${plan.recall.correct} من ${plan.recall.words.length}':plan.recall.unit.title,
      _=>plan.route.challengeScore==null?'خمسة أسئلة حسب مستواك':'نتيجتك ${plan.route.challengeScore} من 5',
    };
    return Semantics(button:true,label:finished?'مكتمل: $label':next?'الخطوة التالية: $label':label,
      child:ListTile(key:ValueKey('smart-home:${step.name}'),contentPadding:EdgeInsets.zero,
        leading:CircleAvatar(radius:18,backgroundColor:auroraAccent(context).withValues(alpha:.15),
          child:Icon(finished?Icons.check_rounded:icon,color:auroraAccent(context),size:20)),
        title:Text(label,style:TextStyle(fontWeight:next?FontWeight.w800:FontWeight.w600)),
        subtitle:caption(detail),trailing:Icon(finished?Icons.check_circle_outline:Icons.chevron_left,
          color:auroraAccent(context),size:20),onTap:()=>openStep(step)));
  }
  @override Widget build(BuildContext context){
    final focus=prismFocusPlans(l);
    final selected=focus.isEmpty?null:focus.first;
    return GlassPanel(padding:const EdgeInsets.all(14),child:Column(
      crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        Row(children:[
          Expanded(child:heading('خطة اليوم')),
          IconButton(tooltip:'تعديل الخطة الشخصية',onPressed:editPlan,
            icon:Icon(Icons.tune_rounded,color:auroraAccent(context))),
        ]),
        Wrap(spacing:8,runSpacing:5,children:[
          badge('${plan.minutes} دقيقة مستهدفة'),badge(l.level),
          if(prismPurposes.containsKey(l.learningPurpose))badge(prismPurposes[l.learningPurpose]!),
        ]),
        const SizedBox(height:10),
        Row(children:[Expanded(child:caption('أنجزت ${plan.completed} من ${plan.steps.length} مهام')),caption('${(plan.ratio*100).round()}%')]),
        const SizedBox(height:6),progress(plan.ratio),
        if(plan.next==LinaFlowStep.complete)...[
          const SizedBox(height:8),heading('أكملت خطتك اليوم!'),
          caption('تقدّمك محفوظ. يمكنك التوقف أو اختيار تدريب إضافي.'),
        ]else if(plan.weakQuestions>0&&plan.next==LinaFlowStep.recall)...[
          const SizedBox(height:8),caption('نراجع أولًا نقاط الضعف المسجلة في مستواك.'),
        ],
        for(final step in plan.steps)task(context,step),
        const Divider(height:12),
        ListTile(key:const ValueKey('smart-home:review'),contentPadding:EdgeInsets.zero,
          leading:Icon(Icons.refresh_rounded,color:auroraAccent(context)),
          title:const Text('مراجعة اليوم'),
          subtitle:caption(plan.dueCount==0?'لا مراجعات مستحقة الآن':'${plan.questionDue} تمارين · ${plan.wordDue} بطاقات · ${plan.moduleDue} وحدات لينا'),
          trailing:const Icon(Icons.chevron_left),onTap:openReview),
        if(selected!=null)ListTile(key:const ValueKey('smart-home:focus'),contentPadding:EdgeInsets.zero,
          leading:Icon(Icons.track_changes_rounded,color:auroraAccent(context)),
          title:Text('تدريب إضافي: ${prismSkills[selected.skill]??selected.skill}'),
          subtitle:caption(selected.label),trailing:const Icon(Icons.chevron_left),
          onTap:()=>openFocus(selected)),
        caption('المدة هدف مرن وليست وقتًا مقاسًا. يمكنك إكمال التمارين على راحتك.'),
      ]));
  }
}

class WeekPulse extends StatelessWidget{
  const WeekPulse({super.key,required this.l});
  final Learning l;
  @override Widget build(BuildContext context){
    final now=DateTime.now(),night=auroraNight(context);
    final active=auroraAccent(context),goal=l.goal<1?1:l.goal;
    final ratio=(l.today/goal).clamp(0.0,1.0).toDouble();
    return IntrinsicHeight(child:Row(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Expanded(flex:5,child:GlassPanel(padding:const EdgeInsets.all(10),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        Row(children:[const Icon(Icons.local_fire_department_rounded,color:Color(0xffed9967),size:21),const SizedBox(width:4),
          Expanded(child:Text('${l.streak} يومًا متتاليًا',style:TextStyle(fontSize:13,fontWeight:FontWeight.w800,color:auroraInk(context))))]),
        const Spacer(),const SizedBox(height:8),
        Row(children:[for(int i=0;i<7;i++)Expanded(child:Builder(builder:(context){
          final d=DateTime(now.year,now.month,now.day+i-6),n=l.lessonsOn(d);
          return Column(children:[
            Container(width:18,height:18,decoration:BoxDecoration(shape:BoxShape.circle,
              color:n>0?const Color(0xffc264a1):night?const Color(0xff514463):const Color(0xffe5ddef),
              border:Border.all(color:i==6?const Color(0xffe9a277):Colors.transparent)),
              child:Icon(n>0?Icons.check_rounded:Icons.remove_rounded,size:11,color:n>0?Colors.white:auroraMuted(context))),
            const SizedBox(height:3),Text(const ['','ن','ث','ر','خ','ج','س','ح'][d.weekday],style:TextStyle(fontSize:10,color:auroraMuted(context))),
          ]);
        }))]),
      ]))),
      const SizedBox(width:8),
      Expanded(flex:3,child:GlassPanel(padding:const EdgeInsets.all(9),child:Column(children:[
        Text('هدف اليوم',style:TextStyle(fontSize:12,fontWeight:FontWeight.w700,color:auroraInk(context))),
        const SizedBox(height:5),
        SizedBox(width:47,height:47,child:Stack(alignment:Alignment.center,children:[
          CircularProgressIndicator(value:ratio,strokeWidth:5,color:active,backgroundColor:night?const Color(0xff554361):line),
          Text('${(100*ratio).round()}%',style:TextStyle(fontSize:11,fontWeight:FontWeight.w800,color:auroraInk(context)),textDirection:TextDirection.ltr),
        ])),
        const SizedBox(height:3),PrismRatio(done:l.today,total:goal),
      ]))),
    ]));
  }
}

class PrismWeekChart extends StatelessWidget{
  const PrismWeekChart({super.key,required this.l});
  final Learning l;
  @override Widget build(BuildContext context){
    final now=DateTime.now(),days=List.generate(7,(i)=>DateTime(now.year,now.month,now.day+i-6));
    final counts=days.map(l.lessonsOn).toList(),max=counts.fold<int>(1,(a,b)=>a>b?a:b);
    return Row(children:[for(int i=0;i<7;i++)Expanded(child:Column(children:[
      caption('${counts[i]}'),
      const SizedBox(height:3),
      SizedBox(height:55,child:Align(alignment:Alignment.bottomCenter,child:Container(
        width:17,height:counts[i]==0?3:55*counts[i]/max,
        decoration:BoxDecoration(borderRadius:BorderRadius.circular(5),
          gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,
            colors:counts[i]==0?const [Color(0xff9485b1),Color(0xff665980)]:const [Color(0xffee9bc7),Color(0xff9474e1)])),
      ))),
      const SizedBox(height:5),caption(const ['','ن','ث','ر','خ','ج','س','ح'][days[i].weekday]),
    ]))]);
  }
}
