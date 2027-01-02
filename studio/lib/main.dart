import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:record/record.dart';
import 'package:image_picker/image_picker.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'learning.dart';
import 'course_language.dart';
part 'practice.dart';
part 'review.dart';
part 'setup.dart';
part 'library.dart';
part 'listening.dart';
part 'human_voice.dart';
part 'illustrated_video.dart';
part 'reference_art.dart';
part 'reference_ui.dart';
part 'speaking.dart';
part 'voice_replay.dart';
part 'lina_method.dart';
part 'glass_ui.dart';
part 'dashboard.dart';
part 'aurora_identity.dart';
part 'prism_art.dart';
part 'prism_onboarding.dart';
part 'lina_global.dart';
part 'prism_placement.dart';
part 'lina_guided.dart';
part 'academy_listening.dart';
part 'academy_dictionary.dart';
part 'academy_pictures.dart';
part 'academy_match.dart';
part 'academy_check.dart';
part 'academy_stories.dart';
part 'academy_foundation.dart';
part 'academy_verbs.dart';
part 'academy_privacy.dart';
part 'academy_written.dart';
part 'academy_progress.dart';
part 'academy_teacher.dart';
part 'academy_modules.dart';
part 'lina_exam_room.dart';
part 'academy_review.dart';
part 'academy_shadowing.dart';
part 'academy_sentence_game.dart';
part 'academy_cinema.dart';
part 'academy_support.dart';
part 'academy_advanced.dart';
part 'academy_game_city.dart';
part 'academy_brain.dart';
part 'academy_social_world.dart';
part 'academy_typing.dart';
part 'academy_writing_plus.dart';
part 'academy_adventure.dart';
part 'academy_radio_career.dart';
part 'academy_time_machine.dart';
part 'academy_city_map.dart';
part 'academy_city_rooms.dart';
part 'academy_update.dart';
part 'academy_social.dart';
part 'academy_cloud.dart';
part 'academy_camera.dart';
part 'academy_online_cup.dart';
part 'academy_ai.dart';
part 'academy_life_missions.dart';
part 'academy_daily_study.dart';
part 'lina_first_experience.dart';
part 'academy_dictation.dart';
part 'lina_world.dart';
part 'daily_life.dart';
part 'lesson.dart';

const ink=Color(0xff182842), teal=Color(0xff165b75), cream=Color(0xffedf2fa), mint=Color(0xffdeedf9), line=Color(0xffd4ddeb), muted=Color(0xff475970), gold=Color(0xfff9d48d), navy=Color(0xff233557);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try{runApp(KhutwaApp(learning:await Learning.load(),showGreeting:true));}
  catch(_){runApp(const LinaStartupRecovery());}
}
/// A failed asset/preferences load must not ask learners to uninstall or
/// clear their data. Retry the same read without writing a replacement.
class LinaStartupRecovery extends StatefulWidget {
  const LinaStartupRecovery({super.key,this.loadLearning=Learning.load});
  final Future<Learning> Function() loadLearning;
  @override State<LinaStartupRecovery> createState()=>_LinaStartupRecoveryState();
}
class _LinaStartupRecoveryState extends State<LinaStartupRecovery>{
  bool busy=false;
  Learning? learning;
  Future<void> retry()async{
    if(busy)return;
    setState(()=>busy=true);
    try{
      final result=await widget.loadLearning();
      if(mounted)setState(()=>learning=result);
    }catch(_){
      // Keep existing on-device data and allow another attempt.
    }finally{
      if(mounted)setState(()=>busy=false);
    }
  }
  @override Widget build(BuildContext context){
    final ready=learning;
    if(ready!=null)return KhutwaApp(learning:ready,showGreeting:true);
    return MaterialApp(title:'Khutwa Lina',debugShowCheckedModeBanner:false,
      locale:const Locale('ar'),supportedLocales:const [Locale('ar'),Locale('en')],
      localizationsDelegates:GlobalMaterialLocalizations.delegates,
      theme:ThemeData(useMaterial3:true,brightness:Brightness.dark,
        colorScheme:ColorScheme.fromSeed(seedColor:const Color(0xffc391f5),brightness:Brightness.dark),
        fontFamily:'NotoSansArabic',fontFamilyFallback:const ['NotoSans']),
      home:Scaffold(body:SafeArea(child:Center(child:ConstrainedBox(
        constraints:const BoxConstraints(maxWidth:420),child:SingleChildScrollView(
          padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,
            crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            const Icon(Icons.sync_problem_rounded,size:56),
            const SizedBox(height:20),
            Text(busy?'جاري تحميل المحتوى…':'تعذّر تحميل التطبيق',textAlign:TextAlign.center,
              style:const TextStyle(fontSize:23,fontWeight:FontWeight.w800)),
            const SizedBox(height:12),
            const Text('أعد المحاولة. لا تحذف التطبيق أو بياناته، حتى تحافظ على تقدّمك التعليمي.',textAlign:TextAlign.center),
            const SizedBox(height:20),
            if(busy)const LinearProgressIndicator()
            else FilledButton.icon(onPressed:retry,icon:const Icon(Icons.refresh_rounded),
              label:const Text('أعد المحاولة')),
            const SizedBox(height:12),
            const Text('إذا استمرت المشكلة، تحقّق من توفر مساحة تخزين وأعد تشغيل الجهاز.',textAlign:TextAlign.center),
          ])))))));
  }
}
final _themeChanges=ValueNotifier<int>(0);
class KhutwaApp extends StatelessWidget{
  const KhutwaApp({super.key,required this.learning,this.showGreeting=false});
  final Learning learning;
  final bool showGreeting;
  @override Widget build(BuildContext context)=>MaterialApp(
    title:'Khutwa Lina',debugShowCheckedModeBanner:false,locale:const Locale('ar'),
    builder:(context,child)=>ValueListenableBuilder<int>(valueListenable:_themeChanges,child:child,builder:(context,revision,child){
      final dark=learning.prefs.getBool(nightPreference)??true;
      return Theme(data:auroraTheme(Theme.of(context),dark),child:AnnotatedRegion<SystemUiOverlayStyle>(
      value:dark?SystemUiOverlayStyle.light.copyWith(statusBarColor:Colors.transparent,systemNavigationBarColor:const Color(0xff111123)):
      SystemUiOverlayStyle.dark.copyWith(
        statusBarColor:Colors.transparent, statusBarIconBrightness:Brightness.dark,
        systemNavigationBarColor:Colors.white,systemNavigationBarIconBrightness:Brightness.dark),
      child:linaUpdateConfigured?LinaUpdateGate(child:child!,check:()=>linaCheckUpdate(learning),openStore:linaOpenUpdateStore):child!));}),
    supportedLocales:const [Locale('ar'),Locale('en')],
    localizationsDelegates:GlobalMaterialLocalizations.delegates,
    theme:ThemeData(useMaterial3:true,colorScheme:ColorScheme.fromSeed(seedColor:teal,surface:cream),scaffoldBackgroundColor:cream,fontFamily:'NotoSansArabic',fontFamilyFallback:const ['NotoSans'],
      appBarTheme: const AppBarTheme(
        backgroundColor:cream,foregroundColor:ink,surfaceTintColor:Colors.transparent,elevation:0,
        systemOverlayStyle:SystemUiOverlayStyle(statusBarColor:Colors.transparent,
          statusBarIconBrightness:Brightness.dark,statusBarBrightness:Brightness.light)),
      textTheme:const TextTheme(headlineMedium:TextStyle(fontSize:27,fontWeight:FontWeight.w800,color:ink),titleLarge:TextStyle(fontSize:20,fontWeight:FontWeight.w700,color:ink),bodyMedium:TextStyle(fontSize:15,color:ink,height:1.5)),
      filledButtonTheme:FilledButtonThemeData(style:FilledButton.styleFrom(backgroundColor:teal,foregroundColor:Colors.white,minimumSize:const Size.fromHeight(53),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(22)),textStyle:const TextStyle(fontFamily:'NotoSansArabic',fontFamilyFallback:['NotoSans'],fontWeight:FontWeight.bold,fontSize:16))),
      navigationBarTheme:NavigationBarThemeData(backgroundColor:Colors.transparent,surfaceTintColor:Colors.transparent,indicatorColor:const Color(0xffd3e5fa),height:66,elevation:0,labelTextStyle:WidgetStateProperty.all(const TextStyle(fontSize:11,fontWeight:FontWeight.w700)))),
    home:showGreeting?LinaLaunchGreeting(playVideo:false,child:Shell(learning:learning)):Shell(learning:learning));
}
Widget german(String text,{double size=18,FontWeight weight=FontWeight.w600})=>Builder(builder:(context)=>Text(text,textDirection:TextDirection.ltr,textAlign:TextAlign.left,style:TextStyle(fontFamily:'NotoSans',fontSize:size,fontWeight:weight,color:auroraInk(context),height:1.45)));
Widget caption(String text)=>Builder(builder:(context)=>Text(text,style:TextStyle(color:auroraMuted(context),fontSize:12,height:1.5)));
Widget heading(String text)=>Builder(builder:(context)=>Text(text,style:TextStyle(fontSize:19,fontWeight:FontWeight.w800,color:auroraInk(context))));
Widget art(Unit u,{double height=160})=>ClipRRect(borderRadius:BorderRadius.circular(18),child:Image.asset(u.image,height:height,width:double.infinity,fit:BoxFit.cover,errorBuilder:(_,__,___)=>Container(height:height,color:mint,child:const Center(child:Icon(Icons.auto_stories_rounded,color:teal,size:54)))));
Widget panel(Widget child,{Color color=Colors.white,EdgeInsets padding=const EdgeInsets.all(16)})=>GlassPanel(color:color,padding:padding,child:child);
Widget badge(String label,{Color color=mint})=>Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:5),decoration:BoxDecoration(color:color,borderRadius:BorderRadius.circular(30)),child:Text(label,style:const TextStyle(fontSize:12,color:teal,fontWeight:FontWeight.w700)));
Widget progress(double value)=>Builder(builder:(context){
  final v=value.clamp(0.0,1.0).toDouble(),night=auroraNight(context);
  return Semantics(value:'${(v*100).round()}%',child:ClipRRect(borderRadius:BorderRadius.circular(8),
    child:LayoutBuilder(builder:(context,size)=>Container(height:7,color:night?const Color(0xff514262):line,
      child:Align(alignment:AlignmentDirectional.centerStart,child:Container(width:size.maxWidth*v,height:7,
        decoration:BoxDecoration(borderRadius:BorderRadius.circular(8),
          gradient:LinearGradient(colors:night?const [Color(0xffa77ae9),Color(0xffef91bc)]:const [Color(0xff7766bf),Color(0xff29899c)]))))))));
});
Widget fullButton(String text,VoidCallback? tap,{IconData? icon})=>SizedBox(width:double.infinity,child:FilledButton(onPressed:tap,child:Row(mainAxisAlignment:MainAxisAlignment.center,children:[if(icon!=null)...[Icon(icon,size:20),const SizedBox(width:8)],Flexible(child:Text(text))])));
Future<void> speak(BuildContext context,String text,{bool slow=false}) async {
  try{
    final tts=FlutterTts();final ready=await tts.isLanguageAvailable(germanCourseLanguage.voiceLocale);
    if(ready!=true&&ready!=1){throw StateError('German voice unavailable');}
    await tts.setLanguage(germanCourseLanguage.voiceLocale);await tts.setSpeechRate(slow ? .29 : .43);await tts.speak(text);
  }catch(_){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('الصوت الألماني غير متاح. فعّله من إعدادات النطق في جهازك.')));}
}
class Shell extends StatefulWidget{
  const Shell({super.key,required this.learning});final Learning learning;
  @override State<Shell> createState()=>_ShellState();
}
class _ShellState extends State<Shell>{
  int tab=0;bool welcomed=false,arabicAcademy=false;
  late final Future<HumanVoiceBank> dailyVoice=HumanVoiceBank.load();
  bool get night=>l.prefs.getBool(nightPreference)??true;
  bool get coachVoice=>l.prefs.getBool(coachPreference)??false;
  Color get shellInk=>night?const Color(0xffedf3ff):ink;
  Color get shellMuted=>night?const Color(0xffb5c4db):muted;
  Future<void> preference(String key,bool value)async{
    try{if(!await l.prefs.setBool(key,value))throw StateError('Save failed');if(key==nightPreference)_themeChanges.value++;if(mounted)setState((){});}
    catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذّر حفظ الإعداد.')));}
  }
  bool showPath=false,showConversations=false;
  String? practiceGroup;
  void selectTab(int value)=>setState((){tab=value;showPath=false;showConversations=false;practiceGroup=null;});
  void backSection()=>setState((){
    if(showPath){showPath=false;}
    else if(showConversations){showConversations=false;}
    else{practiceGroup=null;}
  });
  String? browseLevel;
  final search = TextEditingController();
  bool searching = false;
  @override void dispose() { search.dispose(); super.dispose(); }
  Learning get l=>widget.learning;
  Future<void> setup() async {
    final result=await Navigator.push<bool>(context,MaterialPageRoute(builder:(_)=>SetupPage(l:l)));
    if(mounted&&result==true)setState((){browseLevel=l.level;});
  }
  Future<void> open(Unit unit)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>linaGuidedLessons.containsKey(unit.id)&&!l.completed.containsKey(unit.id)?LinaGuidedPage(l:l,unit:unit):BriefPage(l:l,unit:unit)));
    if(mounted)setState((){});
  }
  void resume(Unit unit) => openExtra(ExercisePage(
    l:l, unit:unit, items:List.generate(unit.steps.length,(i)=>QuestionRef(unit,i)),
  ));
  Future<void> review()async{
    final items=l.due().map((e)=>QuestionRef(l.byId(e.unit)!,e.index)).toList();
    if(items.isEmpty)return;
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>ExercisePage(l:l,items:items)));
    if(mounted)setState((){});
  }
  @override Widget build(BuildContext context){
    if(!l.started){if(!welcomed)return Theme(data:auroraTheme(Theme.of(context),night),child:WelcomePage(onStart:()=>setState(()=>welcomed=true),onGlobal:()=>openExtra(LinaGlobalPage(l:l,initialLocale:ui.PlatformDispatcher.instance.locale.languageCode)),onTry:()async{final start=await Navigator.push<bool>(context,MaterialPageRoute(builder:(_)=>Theme(data:auroraTheme(Theme.of(context),night),child:LinaFirstExperience(l:l))));if(mounted&&start==true)setState(()=>welcomed=true);},night:night,onToggle:()=>preference(nightPreference,!night)));return Theme(data:auroraTheme(Theme.of(context),night),child:PrismOnboarding(l:l,onDone:()=>setState((){}),onBack:()=>setState(()=>welcomed=false)));}
    if(l.nativeLanguage!='ar'&&!arabicAcademy){
      return Theme(data:auroraTheme(Theme.of(context),night),child:LinaGlobalHome(
        l:l,openCourse:()=>openExtra(LinaGlobalPage(l:l,initialLesson:linaGlobalNextLesson(l,linaGlobalLanguage(l)))),
        openReview:()=>openExtra(LinaGlobalMemory(l:l,language:linaGlobalLanguage(l))),
        openPlan:editPersonalPlan,
        openArabic:()=>setState(()=>arabicAcademy=true),
      ));
    }
    return Theme(data:auroraTheme(Theme.of(context),night),child:AnnotatedRegion<SystemUiOverlayStyle>(
      value:night?SystemUiOverlayStyle.light.copyWith(statusBarColor:Colors.transparent,systemNavigationBarColor:const Color(0xff121e35)):SystemUiOverlayStyle.dark.copyWith(statusBarColor:Colors.transparent,systemNavigationBarColor:const Color(0xffeee7fb)),
      child:PopScope(canPop:!showPath&&!showConversations&&practiceGroup==null,
      onPopInvokedWithResult:(didPop,_) {if(!didPop)backSection();},
      child:Scaffold(
      extendBody:false,
      body:GlassBackdrop(child:SafeArea(bottom:false,child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:600),child:AuroraReveal(identity:'$tab-$showPath-$showConversations-$practiceGroup',child:ListView(key:ValueKey('$tab-$showPath-$showConversations-$practiceGroup'),padding:const EdgeInsets.fromLTRB(18,16,18,24),children: switch(tab){0=>showPath?path():home(),1=>reviews(),2=>showConversations?conversations():practiceHome(),_=>profile()})))))),
      bottomNavigationBar:DecoratedBox(decoration:BoxDecoration(gradient:LinearGradient(colors:night?const [Color(0xff111123),Color(0xff20182e)]:const [Color(0xffe8ebfa),Color(0xffeee7fb)])),child:GlassDock(child:NavigationBar(selectedIndex:tab,onDestinationSelected:selectTab,destinations:const [
        NavigationDestination(icon:Icon(Icons.home_outlined),selectedIcon:Icon(Icons.home_rounded),label:'الرئيسية'),
        NavigationDestination(icon:Icon(Icons.refresh_rounded),label:'المراجعة'),
        NavigationDestination(icon:Icon(Icons.forum_outlined),selectedIcon:Icon(Icons.forum_rounded),label:'تدرّب'),
        NavigationDestination(icon:Icon(Icons.person_outline_rounded),selectedIcon:Icon(Icons.person_rounded),label:'ملفي')])))))));
  }
  Widget title(String h,String sub)=>Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(h,style:TextStyle(fontSize:27,fontWeight:FontWeight.w800,color:shellInk)),caption(sub)])),badge(l.level)]);
  Future<void> openExtra(Widget page)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>page));
    if(mounted)setState((){});
  }
  void library([String? band]) => openExtra(LinaMediaCenter(l:l,initialLevel:band??l.level));

  Widget homeQuickAction(String id,String label,String detail,IconData icon,Color accent,VoidCallback action){
    return Semantics(button:true,child:Material(
      color:night?const Color(0xff29304a):Colors.white,
      shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(18),side:BorderSide(color:accent.withValues(alpha:.45))),
      clipBehavior:Clip.antiAlias,
      child:InkWell(key:ValueKey('home-action:$id'),onTap:action,child:Padding(
        padding:const EdgeInsets.all(10),
        child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Row(children:[
            Container(width:36,height:36,decoration:BoxDecoration(color:accent.withValues(alpha:.18),borderRadius:BorderRadius.circular(11)),child:Icon(icon,color:night?accent:shellInk,size:22)),
            const Spacer(),Icon(Icons.arrow_outward_rounded,size:17,color:shellMuted),
          ]),
          const SizedBox(height:7),
          Text(label,style:TextStyle(color:shellInk,fontSize:15,fontWeight:FontWeight.w800)),
          const SizedBox(height:3),Text(detail,style:TextStyle(color:shellMuted,fontSize:11)),
        ]),
      )),
    ));
  }
  Widget homeActivityGrid(){
    final language=linaGlobalLanguage(l);
    return LayoutBuilder(builder:(context,box){
      final columns=box.maxWidth<280?1:2;
      final width=(box.maxWidth-(columns-1)*10)/columns;
      return Wrap(spacing:10,runSpacing:10,children:[
        for(final item in <(String,String,String,IconData,Color,VoidCallback)>[
          ('global','أكاديمية لينا العالمية','${linaGlobalLessons.length} دروس · 6 لغات',Icons.language_rounded,const Color(0xffbda7f1),()=>openExtra(LinaGlobalPage(l:l,initialLesson:linaGlobalNextLesson(l,language)))),
          ('dialogues','محادثات لينا','مواقف حسب مستواك',Icons.forum_outlined,const Color(0xfff0ae95),()=>setState((){tab=2;practiceGroup='skills';showConversations=true;showPath=false;})),
          ('exam','امتحانات المستوى','نماذج تدريبية A1–C2',Icons.assignment_outlined,const Color(0xff94c9e9),()=>openExtra(LinaExamHub(l:l))),
          ('city','مدينة لينا','خريطة ورحلة مخصصة حسب مستواك',Icons.location_city_outlined,const Color(0xffa8d8b4),()=>openExtra(AcademyGameCity(l:l))),
          ('camera','كاميرا لينا','استخراج النص الألماني',Icons.document_scanner_outlined,const Color(0xffe5c68b),()=>openExtra(AcademyCameraPage(l:l))),
          ('social','الأصدقاء والدردشة',linaSocialConfigured?'تجربة مغلقة للحسابات':'يتطلب تفعيل الخدمة',Icons.people_outline,const Color(0xffdfaad8),()=>openExtra(AcademySocialPage(l:l))),
        ]) SizedBox(width:width,child:homeQuickAction(item.$1,item.$2,item.$3,item.$4,item.$5,item.$6)),
      ]);
    });
  }
  List<Widget> home() {
    final u = l.next;
    final band = l.forLevel(l.level);
    final done = band.where((v) => l.completed.containsKey(v.id)).length;
    final draft = l.draft(u);
    final plan=linaHomePlan(l,DateTime.now());
    final tutor=linaTutorPlan(l,DateTime.now());
    void openStep(LinaFlowStep step){
      switch(step){
        case LinaFlowStep.lesson: if(draft!=null){resume(u);}else{open(u);}break;
        case LinaFlowStep.recall: openExtra(AcademyDailyStudyPage(l:l));break;
        case LinaFlowStep.challenge: openExtra(DailyHub(l:l));break;
        case LinaFlowStep.complete: break;
      }
    }
    return [
      Row(children:[
        const LinaAvatar(size:54),
        const SizedBox(width:12),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(l.name.isEmpty?'أهلًا بك':'أهلًا ${l.name}',maxLines:1,overflow:TextOverflow.ellipsis,
            style:TextStyle(fontSize:23,fontWeight:FontWeight.w800,color:shellInk)),
          caption(plan.next==LinaFlowStep.complete?'أنجزت خطتك اليوم.':draft!=null?'نكمل من آخر تمرين.':'جهزنا خطتك حسب وقتك ومستواك.'),
        ])),
        IconButton(tooltip:'الوضع الليلي للواجهة',onPressed:()=>preference(nightPreference,!night),icon:Icon(night?Icons.light_mode_outlined:Icons.dark_mode_outlined,color:shellInk),constraints:const BoxConstraints(minWidth:44,minHeight:48),padding:EdgeInsets.zero),
        badge(l.level),
      ]),
      const SizedBox(height:12),
      if(plan.next!=LinaFlowStep.complete)
        GlassLessonHero(
          image:plan.next==LinaFlowStep.recall?plan.recall.unit.image:u.image,
          eyebrow:plan.next==LinaFlowStep.lesson?(draft!=null?'تابع الدرس':done==band.length?'مراجعة المستوى':'خطوتك اليوم'):'خطوتك التالية',
          title:switch(plan.next){
            LinaFlowStep.recall=>'استرجاع الكلمات',
            LinaFlowStep.challenge=>'اختبر نفسك اليوم',
            _=>u.title,
          },
          detail:switch(plan.next){
            LinaFlowStep.recall=>'${plan.recall.unit.title} · ${plan.recall.words.length} كلمات',
            LinaFlowStep.challenge=>'خمسة أسئلة من مستواك ${l.level}',
            _=>draft==null?u.goal:'التمرين ${(draft["at"] as int)+1} من ${u.steps.length}',
          },
          action:switch(plan.next){
            LinaFlowStep.recall=>'ابدأ الاسترجاع',
            LinaFlowStep.challenge=>'ابدأ التحدي',
            _=>draft!=null?'تابع من حيث توقفت':l.completed.containsKey(u.id)?'أعد التدريب':'ابدأ التعلم',
          },
          onTap:()=>openStep(plan.next),
        ),
      const SizedBox(height:12),
      LinaSmartHomeCard(plan:plan,l:l,openStep:openStep,openReview:()=>selectTab(1),
        editPlan:editPersonalPlan,openFocus:openFocus),
      const SizedBox(height:12),
      GlassPanel(child:ListTile(key:const ValueKey('home-personal-teacher'),contentPadding:EdgeInsets.zero,
        leading:const LinaAvatar(size:44),title:const Text('مدرّستك الشخصية لينا'),
        subtitle:caption(tutor.recommendation),
        trailing:const Icon(Icons.chevron_left),
        onTap:()=>openExtra(LinaPersonalTeacherPage(l:l)))),
      const SizedBox(height: 14),
      InkWell(onTap: () => setState(() {showPath=true;browseLevel=l.level;search.clear();searching=false;}), borderRadius: BorderRadius.circular(20),
        child: GlassPanel(padding:const EdgeInsets.all(12),child:Row(children:[
          const LinaGlyph(icon:Icons.local_library_outlined,accent:Color(0xffbcb8ec)),const SizedBox(width:10),
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            Row(children:[Expanded(child:heading('المسار')),PrismRatio(done:done,total:band.length)]),
            const SizedBox(height:6),progress(done / band.length),
          ])),const SizedBox(width:8),Icon(Icons.chevron_left,color:night?const Color(0xffd2b3ff):teal),
        ]))),
      const SizedBox(height:16),
      heading('استكشف أكاديمية لينا'),
      caption('تعلّم وتدرّب والعب — مباشرة من الرئيسية.'),
      const SizedBox(height:10),
      homeActivityGrid(),
      const SizedBox(height:12),
      const SizedBox(height:16),
      WeekPulse(l:l),
      const SizedBox(height:10),
      sectionLink('مكتبة لينا الإعلامية','شاهد واستمع واحفظ العبارات',Icons.video_library_outlined,()=>library()),
      sectionLink('تحليل مستواي','نتائج المهارات · تقدّمك · توصية لينا',Icons.insights_outlined,()=>openExtra(LinaAnalyticsPage(l:l))),
      sectionLink('الحفظ السريع','٣ كلمات من درس اليوم أو من مراجعاتك',Icons.bolt_rounded,()=>openExtra(QuickWords(l:l))),
      if(l.nativeLanguage!='ar')TextButton.icon(onPressed:()=>setState(()=>arabicAcademy=false),icon:const Icon(Icons.language),label:Text(linaGlobalHomeCopy[linaGlobalLanguage(l)]!.title)),
      if(l.level=='A1'&&draft==null&&done==0&&nextFoundationTopic(l)!=null)...[
        const SizedBox(height:8),
        GlassPanel(child:ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.school_outlined),
          title:const Text('جديد على الألمانية؟'),subtitle:caption('ابدأ بالأحرف والأصوات ثم تعلّم تكوين الجمل.'),
          trailing:const Icon(Icons.chevron_left),onTap:()=>openExtra(AcademyFoundationPage(l:l)))),
      ],
      const SizedBox(height:16),
      DailyHumanPhrase(bank:dailyVoice),
    ];
  }

  Future<void> editPersonalPlan()async{
    await Navigator.push(context,MaterialPageRoute(builder:(pageContext)=>Theme(
      data:auroraTheme(Theme.of(pageContext),night),
      child:PrismOnboarding(l:l,onDone:()=>Navigator.pop(pageContext),onBack:()=>Navigator.pop(pageContext)),
    )));
    if(mounted)setState((){browseLevel=l.level;arabicAcademy=false;});
  }
  void openFocus(PrismFocusPlan plan){
    if(plan.scene!=null){openExtra(DialoguePage(l:l,scene:plan.scene!));return;}
    if(plan.unit!=null){open(plan.unit!);return;}
    if(plan.refs.isNotEmpty){openExtra(ExercisePage(l:l,items:plan.refs));return;}
    if(plan.skill=='listen'){openExtra(ListeningLibrary(l:l));}
    else if(plan.skill=='pronounce'){openExtra(LinaVoiceLab(l:l));}
  }

  void runCoach(CoachPlan plan){
    switch(plan.kind){
      case 'errors':openExtra(ExercisePage(l:l,items:plan.refs));break;
      case 'words':openWords();break;
      case 'lina':openExtra(LinaMethodHub(l:l,reviewOnly:true));break;
      default:if(l.draft(l.next)!=null){resume(l.next);}else{open(l.next);}
    }
  }

  List<Widget> path() {
    final band = browseLevel ?? l.level;
    final all = l.forLevel(band);
    final done = all.where((u) => l.completed.containsKey(u.id)).length;
    final query = search.text.trim().toLowerCase();
    final visible = all.where((u) => [u.title, u.subtitle, ...u.words.expand((x) => x)]
        .join(' ').toLowerCase().contains(query)).toList();
    return [
      Row(children: [
        IconButton(tooltip:'رجوع إلى الرئيسية',onPressed:()=>setState(()=>showPath=false),icon:const Icon(Icons.arrow_back)),
        Expanded(child: heading('مسارك التعليمي')),
        LevelMenu(value: band, onPick: (v) => setState(() {browseLevel = v; search.clear();})),
      ]),
      const SizedBox(height: 7),
      Row(children: [
        Text('$band · ${(100 * done / all.length).round()}%', textDirection: TextDirection.ltr,
          style: TextStyle(color: shellInk, fontWeight: FontWeight.bold)),
        const SizedBox(width: 12), Expanded(child: progress(done / all.length)),
      ]),
      const SizedBox(height: 6),
      Row(children: [
        Expanded(child: caption('$done من أصل ${all.length} درسًا')),
        IconButton(tooltip: searching ? 'أغلق البحث' : 'ابحث في الدروس',
          onPressed: () => setState(() {searching = !searching; search.clear();}),
          icon: Icon(searching ? Icons.close : Icons.search)),
      ]),
      if (searching) TextField(controller: search, onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(hintText: 'ابحث عن درس أو مفردة', border: OutlineInputBorder())),
      if (visible.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Text('لم نجد درسًا مطابقًا. جرّب كلمة أخرى.')),
      if(query.isEmpty) Padding(padding:const EdgeInsets.only(bottom:12),child:panel(ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.auto_stories_outlined,color:teal),title:const Text('منهج لينا الخاص'),subtitle:const Text('٣ مهمات في كل مستوى · تحدّي الاسترجاع'),trailing:const Icon(Icons.chevron_left),onTap:()=>openExtra(LinaMethodHub(l:l,initialLevel:band))))),
      if(band=='A1'&&query.isEmpty)Padding(padding:const EdgeInsets.only(bottom:12),child:GlassPanel(child:ListTile(
        contentPadding:EdgeInsets.zero,leading:const Icon(Icons.school_outlined),
        title:const Text('ابدأ من الصفر'),subtitle:caption('الأحرف والأصوات والقواعد · ${foundationTopics.where((t)=>foundationDone(l,t)).length} من ${foundationTopics.length}'),
        trailing:const Icon(Icons.chevron_left),onTap:()=>openExtra(AcademyFoundationPage(l:l))))),
      LessonRoad(units: visible, learning: l, onOpen: open),
      if(query.isEmpty)Padding(padding:const EdgeInsets.only(top:12),child:GlassPanel(child:ListTile(
        contentPadding:EdgeInsets.zero,leading:const Icon(Icons.auto_stories_rounded),
        title:const Text('رحلة لينا في ألمانيا'),
        subtitle:caption('$band · ${academyStoriesFor(band).where((s)=>academyStoryDone(l,s)).length} من ${academyStoriesFor(band).length} فصول · قراءة وتطبيق'),
        trailing:const Icon(Icons.chevron_left),onTap:()=>openExtra(AcademyStoriesPage(l:l,initialLevel:band))))),
      if(band=='A1'&&query.isEmpty)Padding(padding:const EdgeInsets.only(top:12),child:GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        heading('اختبار الأساسيات A1'),
        const SizedBox(height:6),
        caption('13 سؤالًا في الموضوعات التأسيسية · راجع أخطاءك بعد الاختبار.'),
        if(AcademyCheckResult.load(l) case final result?)caption('آخر نتيجة: ${result.score} / ${academyCheckItems.length}'),
        OutlinedButton.icon(onPressed:()=>openExtra(AcademyCheckPage(l:l)),icon:const Icon(Icons.assignment_turned_in_outlined),label:const Text('ابدأ اختبار الأساسيات')),
      ]))),
    ];
  }

  Future<void> openScenario(Scenario scene)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>DialoguePage(l:l,scene:scene)));
    if(mounted)setState((){});
  }
  Future<void> openWords()async{
    final words=l.wordsDue();if(words.isEmpty)return;
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>VocabularyPage(l:l,words:words)));
    if(mounted)setState((){});
  }
  List<Widget> conversations() {
    final current = scenarios.where((s)=>l.dialogueDrafts.containsKey(s.id));
    final available = scenarios.where((s)=>!l.dialogueDrafts.containsKey(s.id));
    return [
      Row(children:[IconButton(tooltip:'رجوع إلى التدريب',onPressed:()=>setState(()=>showConversations=false),icon:const Icon(Icons.arrow_back)),Expanded(child:heading('المحادثات'))]),
      caption('اختر موقفًا مناسبًا لمستواك. يُحفظ كل ردّ.'),
      const SizedBox(height:10),
      GlassPanel(child:ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.edit_note_rounded),
        title:const Text('محادثات بالكتابة'),subtitle:caption('5 مواقف · 15 ردًا دون خيارات'),
        trailing:const Icon(Icons.chevron_left),onTap:()=>openExtra(AcademyWrittenHub(l:l)))),

      if(current.isNotEmpty)...[
        const SizedBox(height:20),heading('أكمل محادثتك'),const SizedBox(height:10),
        for(final s in current) sceneTile(s),
      ],
      if(available.isNotEmpty)...[
        const SizedBox(height:20),heading('اختر موقفك'),const SizedBox(height:10),
        for(final s in available) sceneTile(s),
      ],
      caption('محادثات موجّهة. يُحفظ اختيارك بعد كل ردّ.'),
    ];
  }

  Widget sectionLink(String title,String detail,IconData icon,VoidCallback action)=>Padding(
    padding:const EdgeInsets.only(bottom:10),child:GlassPanel(padding:const EdgeInsets.symmetric(horizontal:14,vertical:4),child:ListTile(
      contentPadding:EdgeInsets.zero,
      leading:CircleAvatar(radius:22,backgroundColor:auroraAccent(context).withValues(alpha:.14),
        child:Icon(icon,color:auroraAccent(context),size:23)),
      title:Text(title,style:const TextStyle(fontWeight:FontWeight.w700)),
      subtitle:caption(detail),trailing:const Icon(Icons.chevron_left),onTap:action,
    )));
  void choosePractice(String group)=>setState((){practiceGroup=group;showConversations=false;});
  List<_Training> trainingCatalog()=>[
    _Training('talk','skills','المحادثات','مواقف واقعية',Icons.forum_outlined,()=>setState((){practiceGroup='skills';showConversations=true;}),color:const Color(0xffeb9c9f)),
    _Training('listen','skills','الاستماع','صوت بشري',Icons.headphones_rounded,()=>openExtra(const ListeningLibrary()),color:const Color(0xffad93ee)),
    _Training('pronounce','skills','مختبر النطق','اسمع وسجّل وقارن',Icons.mic_none,()=>openExtra(LinaVoiceLab(l:l)),color:const Color(0xffe6a076)),
    _Training('write','skills','الكتابة','استرجع واكتب',Icons.edit_note_rounded,(){
            final refs=[for(final u in l.forLevel(l.level))for(int i=0;i<u.steps.length;i++)if(u.steps[i].kind=='write')QuestionRef(u,i)];
            if(refs.isNotEmpty)openExtra(ExercisePage(l:l,items:refs.take(5).toList()));else openExtra(AcademyTypingHub(l:l));
          },color:const Color(0xff8dc5e9)),
    _Training('typing','skills','مختبر الكتابة','نسخ وإكمال واسترجاع',Icons.keyboard_outlined,()=>openExtra(AcademyTypingHub(l:l))),
    _Training('shadow','skills','التقليد الصوتي','Shadowing · تسجيلات بشرية',Icons.record_voice_over_outlined,()=>openExtra(AcademyShadowingHub(l:l))),
    _Training('dictation','skills','الإملاء الألماني','استمع واكتب دون رؤية النص',Icons.hearing_outlined,()=>openExtra(AcademyDictationPage(l:l))),
    _Training('teacher','academy','معلم لينا الشخصي','ذاكرة تعليمية وشرح وتدريب حسب المستوى',Icons.school_outlined,()=>openExtra(LinaPersonalTeacherPage(l:l))),
    _Training('foundation','academy','التأسيس من الصفر','الحروف والأصوات والقواعد',Icons.abc,()=>openExtra(AcademyFoundationPage(l:l))),
    _Training('method','academy','منهج لينا الخاص','١٨ مهمة وتحدّيات استرجاع من A1 إلى C2',Icons.auto_stories_outlined,()=>openExtra(LinaMethodHub(l:l))),
    _Training('advanced','academy','مختبر اللغة المتقدمة','B1–C2 · قراءة وتحليل وكتابة',Icons.edit_note_rounded,()=>openExtra(AcademyAdvancedHub(l:l,level:l.level))),
    _Training('ai','academy','المدرس الذكي والحساب','Lina AI · الخدمات المتصلة عند تفعيلها',Icons.auto_awesome_outlined,()=>openExtra(AcademySocialPage(l:l))),
    _Training('quick','skills','حفظ كلمات الدرس','صوت وتلميح واسترجاع سريع',Icons.memory_rounded,()=>openExtra(QuickWords(l:l))),
    _Training('spatial','world','الحفظ السريع · 3D','حرّك المشهد وتذكّر مكان الكرة',Icons.view_in_ar_rounded,()=>openExtra(SpatialRecall(l:l))),
    _Training('game','world','Lina Game City','الخريطة والألعاب والمهمات اليومية',Icons.extension_outlined,()=>openExtra(AcademyGameCity(l:l))),
    _Training('city','world','ادخل المدينة','مواقف الحياة وجواز مدينة لينا',Icons.map_outlined,()=>openExtra(WorldPage(l:l))),
    _Training('life','world','دليل الحياة','عبارات تحتاجها في ألمانيا',Icons.travel_explore,()=>openExtra(LifeGuide(l:l))),
    _Training('challenge','world',l.challengeDrafts.containsKey(l.challengeKey())?'تابع التحدّي':'تحدي اليوم','خمسة أسئلة مركّزة',Icons.bolt_outlined,()=>openExtra(DailyHub(l:l))),
    _Training('social','world','الأصدقاء والبطولات','Lina Social · الخدمات المتصلة',Icons.people_outline,()=>openExtra(AcademySocialPage(l:l))),
    _Training('exam','exam','مركز الامتحانات','A1–C2 · محاكاة ونماذج تدريبية',Icons.assignment_outlined,()=>openExtra(LinaExamHub(l:l))),
    _Training('work','exam','اللغة المهنية','مواقف العمل حسب المسار',Icons.work_outline,()=>openExtra(AcademyModuleHub(l:l,exam:false))),
    _Training('library','tools','مكتبة لينا الإعلامية','فيديو · صوت · قصص · عبارات محفوظة',Icons.local_library_outlined,()=>library()),
    _Training('cinema','tools','سينما لينا','شاهد وافهم وكرّر',Icons.video_library_outlined,()=>openExtra(AcademyCinemaHub(l:l))),
    _Training('camera','tools','Lina Camera','قراءة النص الألماني وحفظ الكلمات',Icons.document_scanner_outlined,()=>openExtra(AcademyCameraPage(l:l))),
    _Training('dictionary','tools','قاموس لينا','الأسماء وأدوات التعريف والأمثلة',Icons.menu_book_rounded,()=>openExtra(AcademyDictionaryPage(l:l))),
  ];

  Future<void> findTraining(List<_Training> catalog)async{
    final chosen=await Navigator.push<_Training>(context,MaterialPageRoute(builder:(_)=>
      Theme(data:auroraTheme(Theme.of(context),night),child:_TrainingFinder(catalog:catalog,learning:l))));
    if(!mounted)return;
    setState((){});
    chosen?.open();
  }

  List<Widget> practiceHome(){
    final group=practiceGroup;
    final catalog=trainingCatalog();
    final pins=l.prefs.getStringList(_pinKey)??<String>[];
    final pinned=catalog.where((item)=>pins.contains(item.id)).toList();
    SkillTile skill(_Training item)=>SkillTile(icon:item.icon,title:item.name,detail:item.detail,color:item.color!,onTap:item.open);
    if(group==null)return [
      Row(children:[
        Expanded(child:heading('تدرّب مع لينا')),
        TextButton.icon(onPressed:()=>findTraining(catalog),icon:const Icon(Icons.search),label:const Text('بحث')),
      ]),
      if(pinned.isNotEmpty)...[
        caption('اختصاراتي'),
        Wrap(spacing:8,children:[for(final item in pinned)ActionChip(
          avatar:Icon(item.icon,size:18),label:Text(item.name),onPressed:item.open)]),
      ],
      const SizedBox(height:12),
      sectionLink('مهارات اللغة','محادثة · استماع · نطق · كتابة',Icons.forum_outlined,()=>choosePractice('skills')),
      sectionLink('الأكاديمية والمدرّس','شرح · قواعد · تأسيس · منهج لينا',Icons.school_outlined,()=>choosePractice('academy')),
      sectionLink('العالم والألعاب','الحفظ السريع · المدينة · تحديات',Icons.location_city_outlined,()=>choosePractice('world')),
      sectionLink('الامتحانات والعمل','نماذج تدريبية · لغة مهنية',Icons.assignment_outlined,()=>choosePractice('exam')),
      sectionLink('مكتبة وأدوات','قاموس · كاميرا · قراءة · فيديو',Icons.local_library_outlined,()=>choosePractice('tools')),
    ];
    final label=switch(group){'skills'=>'مهارات اللغة','academy'=>'الأكاديمية والمدرّس','world'=>'العالم والألعاب','exam'=>'الامتحانات والعمل',_=>'مكتبة وأدوات'};
    return [
      Row(children:[
        IconButton(tooltip:'رجوع إلى أقسام التدريب',onPressed:backSection,icon:const Icon(Icons.arrow_back)),
        Expanded(child:heading(label)),badge(l.level),
      ]),
      const SizedBox(height:14),
      if(group=='skills')...[
        skillPair(skill(catalog[0]),skill(catalog[1])),
        const SizedBox(height:10),
        skillPair(skill(catalog[2]),skill(catalog[3])),
        const SizedBox(height:12),
      ],
      for(final item in catalog)
        if(item.group==group&&item.color==null)
          sectionLink(item.name,item.detail,item.icon,item.open),
    ];
  }

  Widget sceneTile(Scenario scene) {
    final resume=l.dialogueDrafts.containsKey(scene.id);
    final best=l.conversations[scene.id];
    return Padding(padding:const EdgeInsets.only(bottom:11),child:Material(
      color:night?const Color(0xff293d56):Colors.white,shape:RoundedRectangleBorder(side:BorderSide(color:resume?teal:line),
        borderRadius:BorderRadius.circular(20)),
      child:InkWell(onTap:()=>openScenario(scene),borderRadius:BorderRadius.circular(20),
        child:Padding(padding:const EdgeInsets.all(10),child:Row(children:[
          SizedBox(width:76,child:sceneArt(scene,height:82,thumbnail:true)),
          const SizedBox(width:12),
          Expanded(child: Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(scene.title,style:TextStyle(fontWeight:FontWeight.w800,fontSize:16,height:1.45,color:shellInk)),
            const SizedBox(height:5),
            Text('${scene.level}  ·  ${scene.turns.length} أدوار',style:TextStyle(fontSize:12,color:shellMuted)),
            if(resume||best!=null) Text(resume?'تابع المحادثة':'أفضل نتيجة  $best / ${scene.turns.length}',
              style:TextStyle(fontWeight:FontWeight.w700,fontSize:12,color:night?const Color(0xff9de3e7):teal)),
          ])),
          const SizedBox(width:7),
          const CircleAvatar(radius:16,backgroundColor:mint,child:Icon(Icons.play_arrow_rounded,color:teal,size:21)),
        ])))));
  }

  List<Widget> reviews(){
    final coach=makeCoachPlan(l);
    return [
    ReviewHome(learning:l, questions:review, words:openWords,
      memory:(){final batch=l.memoryBatch(limit:l.dailyMinutes<=5?5:l.dailyMinutes<=10?10:15);openExtra(batch.isEmpty?AcademyDailyStudyPage(l:l):VocabularyPage(l:l,words:batch,smart:true));},
      notebook:()=>openExtra(ErrorNotebook(l:l)),academyReview:()=>openExtra(AcademyReviewPage(l:l)),
      learn:()=>l.draft(l.next)==null?open(l.next):resume(l.next),
      guide:()=>openExtra(LifeGuide(l:l)),linaReview:()=>openExtra(LinaMethodHub(l:l,reviewOnly:true))),
    if(coach.kind!='lesson')...[
      const SizedBox(height:10),
      sectionLink('توصية لينا للمراجعة',coach.title,Icons.auto_awesome,()=>runCoach(coach)),
    ],
  ];}
  List<Widget> profile(){
    final all=l.forLevel(l.level),done=all.where((u)=>l.completed.containsKey(u.id)).length,points=l.completed.values.fold<int>(0,(n,v)=>n+v*10)+l.conversations.values.fold<int>(0,(n,v)=>n+v*5);

    return [
      Row(children:[Expanded(child:Text('ملفي',style:TextStyle(fontSize:27,fontWeight:FontWeight.w800,color:shellInk))),IconButton(onPressed:setup,tooltip:'الإعدادات',icon:const Icon(Icons.settings_outlined))]),
      const SizedBox(height:12),
      Container(padding:const EdgeInsets.all(13),
        decoration:BoxDecoration(borderRadius:BorderRadius.circular(22),
          gradient:const LinearGradient(begin:Alignment.topRight,end:Alignment.bottomLeft,
            colors:[Color(0xff57397e),Color(0xff272039)])),
        child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Row(children:[
            CircleAvatar(radius:26,backgroundColor:mint,child:l.name.isEmpty
                ?const Icon(Icons.person_rounded,color:teal,size:29)
                : Text(l.name.characters.first.toUpperCase(),
                    style:const TextStyle(fontSize:23,color:teal,fontWeight:FontWeight.w800))),
            const SizedBox(width:12),
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(l.name.isEmpty?'متعلّم خطوة':l.name,maxLines:2,overflow:TextOverflow.ellipsis,
                style:const TextStyle(fontSize:18,fontWeight:FontWeight.w800,color:Colors.white)),
              Text(bandNames[Learning.levels.indexOf(l.level)],style:const TextStyle(fontSize:13,color:Colors.white)),
            ])),
            const SizedBox(width:6),badge(l.level,color:Colors.white),
          ]),
          const SizedBox(height:18),
          Row(children:[
            Expanded(child:Text('تقدّمي في ${l.level}',style:const TextStyle(fontWeight:FontWeight.w700,color:Colors.white))),
            Text('${(100*done/all.length).round()}%',textDirection:TextDirection.ltr,
              style:const TextStyle(fontSize:16,fontWeight:FontWeight.w800,color:gold)),
          ]),
          const SizedBox(height:9),
          ClipRRect(borderRadius:BorderRadius.circular(6),child:LinearProgressIndicator(
            value:done/all.length,minHeight:8,color:gold,backgroundColor:Colors.white24)),
          const SizedBox(height:9),
          Text('$done من أصل ${all.length} درسًا',style:const TextStyle(color:Colors.white,fontSize:13)),
        ])),
      const SizedBox(height:12),Row(children:[
        Expanded(child:profileMetric(Icons.local_fire_department_rounded,'${l.streak}','سلسلة الأيام',const Color(0xffe88823))),const SizedBox(width:6),
        Expanded(child:profileMetric(Icons.track_changes_rounded,'${l.lessonCount}','دروس مكتملة',const Color(0xffcd4847))),const SizedBox(width:6),
        Expanded(child:profileMetric(Icons.star_rounded,'$points','النقاط',const Color(0xffe5ae2c)))]),
      const SizedBox(height:16),
      profileSection('إنجازاتي',Icons.emoji_events_outlined,[
const SizedBox(height:10),panel(Row(children:[trophyTile('أول درس',Icons.star_rounded,l.lessonCount > 0),trophyTile('3 أيام',Icons.local_fire_department_rounded,l.streak>=3),trophyTile('أول محادثة',Icons.forum_rounded,l.conversations.isNotEmpty)])),
      const SizedBox(height:10),panel(Row(children:[trophyTile('3 دروس أسبوعيًا',Icons.flag_rounded,weeklyLessons(l)>=3),trophyTile('وحدة لينا',Icons.auto_awesome_rounded,linaAllModules.any((m)=>l.prefs.getBool(linaPassedKey(m))==true)),trophyTile('10 إجابات صحيحة',Icons.check_circle_outline,l.correct>=10)])),
      const SizedBox(height:10),GlassPanel(child:ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.verified_rounded,color:teal),title:const Text('جواز مدينة لينا'),subtitle:caption('${worldCompleted(l)} من ${scenarios.length} أختام'),trailing:const Icon(Icons.chevron_left),onTap:()=>openExtra(WorldPage(l:l)))),
      const SizedBox(height:12),caption('تكسب 10 نقاط لكل إجابة صحيحة في أفضل محاولة لوحدة مكتملة، و5 نقاط لكل ردّ صحيح في أفضل محاولة للمحادثة.'),const SizedBox(height:8),
      ]),
      profileSection('النشاط والتقدّم',Icons.insights_outlined,[
      const SizedBox(height:12),panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('آخر سبعة أيام'),const SizedBox(height:8),PrismWeekChart(l:l)])),
      const SizedBox(height:14),LearningActivity(l:l),
      const SizedBox(height:10),GlassPanel(child:ListTile(
        key:const ValueKey('profile-analytics'),contentPadding:EdgeInsets.zero,
        leading:Icon(Icons.insights_outlined,color:auroraAccent(context)),
        title:const Text('تحليل مستواي · Lina Analytics'),
        subtitle:caption('نتائج مهاراتك المسجلة وخطوتك التعليمية التالية'),
        trailing:const Icon(Icons.chevron_left),onTap:()=>openExtra(LinaAnalyticsPage(l:l)))),
      const SizedBox(height:10),GlassPanel(child:ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.insights_outlined),
        title:const Text('تقدّمي في الأكاديمية'),subtitle:caption('نتائج فعلية ومراجعة نقاط الضعف'),
        trailing:const Icon(Icons.chevron_left),onTap:()=>openExtra(AcademyProgressPage(l:l)))),
      ]),
      profileSection('خطتي وأهداف الأسبوع',Icons.event_note_outlined,[
      const SizedBox(height:10),PrismPersonalPlan(l:l,open:openFocus,edit:editPersonalPlan),
      const SizedBox(height:12),WeeklyMission(l:l,onTap:()=>selectTab(0)),
      ]),
      const SizedBox(height:18),heading('التفضيلات'),
      const SizedBox(height:12),GlassPanel(child:Column(children:[
        SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('الوضع الليلي للواجهة'),subtitle:caption('الرئيسية والمراجعة والتدريب والملف والمسار'),value:night,onChanged:(v)=>preference(nightPreference,v)),
        SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('تشجيع صوتي من لينا'),subtitle:caption('صوت عربي آلي اختياري بعد الإجابة'),value:coachVoice,onChanged:(v)=>preference(coachPreference,v)),
      ])),
      const SizedBox(height:10),GlassPanel(child:ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.notifications_none),title:const Text('سؤال التركيز اليومي'),subtitle:caption('إشعار اختياري بسؤال ألماني قابل للإجابة'),trailing:const Icon(Icons.chevron_left),onTap:()=>openExtra(const AcademyFocusSettings()))),
      const SizedBox(height:18),heading('الحساب والخصوصية'),const SizedBox(height:10),
      GlassPanel(child:ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.people_outline),
        title:const Text('Lina Social'),subtitle:caption(linaSocialConfigured?'الحساب والأصدقاء · اختبار مغلق':'المجتمع التعليمي · غير مفعّل على الخادم بعد'),
        trailing:const Icon(Icons.chevron_left),onTap:()=>openExtra(AcademySocialPage(l:l)))),
      caption('التعلّم المحلي لا يحتاج إلى حساب. المراسلات السحابية منفصلة عن تقدمك المحلي.'),
      const SizedBox(height:8),
      GlassPanel(child:ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.privacy_tip_outlined),
        title:const Text('الخصوصية وبياناتك'),subtitle:caption('التخزين المحلي واستخدام الميكروفون'),
        trailing:const Icon(Icons.chevron_left),onTap:()=>openExtra(AcademyPrivacyPage(l:l))))
    ];
  }
  Widget profileSection(String label,IconData icon,List<Widget> children)=>Padding(
    padding:const EdgeInsets.only(bottom:8),
    child:GlassPanel(padding:EdgeInsets.zero,child:ExpansionTile(
      key:PageStorageKey('profile-$label'),leading:Icon(icon,color:shellInk),
      shape:const Border(),collapsedShape:const Border(),
      childrenPadding:const EdgeInsets.fromLTRB(6,0,6,10),
      title:Text(label,style:const TextStyle(fontWeight:FontWeight.w700)),
      children:children,
    )));
  Widget profileMetric(IconData icon,String number,String label,Color color)=>panel(Column(children:[Icon(icon,color:color,size:26),const SizedBox(height:4),FittedBox(fit:BoxFit.scaleDown,child:Text(number,textDirection:TextDirection.ltr,style:TextStyle(color:shellInk,fontSize:23,fontWeight:FontWeight.w800))),Text(label,textAlign:TextAlign.center,style:TextStyle(color:shellMuted,fontSize:10))]),padding:const EdgeInsets.symmetric(horizontal:5,vertical:12));

}
class QuestionRef{const QuestionRef(this.unit,this.index);final Unit unit;final int index;Exercise get exercise=>unit.steps[index];}
class ExercisePage extends StatefulWidget{
  const ExercisePage({super.key,required this.l,required this.items,this.unit,this.challengeKey});final Learning l;final List<QuestionRef> items;final Unit? unit;final String? challengeKey;
  @override State<ExercisePage> createState()=>_ExercisePageState();
}
class _ExercisePageState extends State<ExercisePage>{
  final feedbackKey=GlobalKey();
  FlutterTts? coachTts;
  Future<void> cheer()async{
    if(widget.l.prefs.getBool(coachPreference)!=true)return;
    try{final tts=coachTts??=FlutterTts();final available=await tts.isLanguageAvailable('ar');if(!mounted||(available!=true&&available!=1))return;await tts.setLanguage('ar');await tts.setSpeechRate(.43);if(mounted)await tts.speak(right?'أحسنت! خطوة رائعة.':'محاولة جيدة. تعلّم من الخطأ وجرب مرة أخرى.');}catch(_){}
  }
  bool hint=false;
  void revealFeedback(){
    WidgetsBinding.instance.addPostFrameCallback((_){
      final target=feedbackKey.currentContext;
      if(mounted&&target!=null){
        Scrollable.ensureVisible(target, alignment:.9, duration:const Duration(milliseconds:240));
      }
    });
  }
  int at=0,score=0;bool checked=false,right=false,finished=false,saving=false;String selected='';final order=<int>[];final journal=<Map<String,String>>[];final controller=TextEditingController();
  QuestionRef get ref=>widget.items[at];Exercise get e=>ref.exercise;
  String get answer=>e.kind=='order'?order.map((i)=>e.options[i]).join(' '):e.kind=='write'?controller.text:selected;
  bool get ready=>e.kind=='order'?order.length==e.options.length:answer.trim().isNotEmpty;
  @override void initState(){
    super.initState();
    final u=widget.unit, key=widget.challengeKey;
    final d = u!=null ? widget.l.draft(u) : key==null ? null : widget.l.activeChallenge(key);
    if(d==null)return;
    at=d['at'] as int;score=d['score'] as int;checked=d['checked'] as bool;
    journal.addAll((d['journal'] as List).map((v)=>Map<String,String>.from(v)));
    if(checked){
      revealFeedback();
      right=journal.last['right']=='yes';
      final saved=journal.last['answer']!;
      if(e.kind=='write'){controller.text=saved;}
      else if(e.kind=='order'){
        final raw=d['order'];
        if(raw is List&&raw.every((v)=>v is int&&v>=0&&v<e.options.length)){
          order.addAll(raw.cast<int>());
        }
      }else{selected=saved;}
    }
  }
  void checkpoint() {
    final state = <String,dynamic>{
      'at':at,'score':score,'checked':checked,'order':List<int>.of(order),
      'journal':journal.map((v)=>Map<String,String>.of(v)).toList(),
    };
    final u=widget.unit, key=widget.challengeKey;
    if (u!=null) {
      widget.l.drafts.remove(u.id);
      widget.l.drafts[u.id] = state;
    } else if (key!=null && !widget.l.challenges.containsKey(key)) {
      widget.l.challengeDrafts[key] = {
        ...state,
        'refs':[for(final r in widget.items) {'unit':r.unit.id,'index':r.index}],
      };
    }
  }
  @override void dispose(){unawaited(coachTts?.stop().then<void>((_){}).catchError((Object _) {})??Future<void>.value());controller.dispose();super.dispose();}
  bool saveFailed=false;
  Future<void> persist() async {
    try {
      await widget.l.save();
      saveFailed=false;
    } catch (_) {
      saveFailed=true;
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content:Text('تعذّر حفظ التقدّم على الجهاز. حاول مرة أخرى.')));
    }
  }
  Future<void> retrySave() async {
    if (saving) return;
    setState(()=>saving=true);
    await persist();
    if(mounted) setState(()=>saving=false);
  }
  Future<void> check() async{
    if(saving||checked||!ready)return;
    FocusScope.of(context).unfocus();
    setState((){right=e.accepts(answer);checked=true;saving=true;if(right)score++;journal.add({'answer':answer,'expected':e.solution??e.answer,'why':e.usage==null?e.why:'${e.usage}\n${e.why}','right':right?'yes':'no'});widget.l.record(ref.unit,ref.index,right,answer:answer);checkpoint();});revealFeedback();if(right){HapticFeedback.lightImpact();}unawaited(cheer());await persist();if(mounted)setState(()=>saving=false);
  }
  Future<void> next()async{
    if(!checked||saving)return;
    if(coachTts!=null)unawaited(coachTts!.stop().then<void>((_){}).catchError((Object _){}));
    if(at+1==widget.items.length){setState(()=>saving=true);if(widget.unit!=null){widget.l.finish(widget.unit!,score);widget.l.drafts.remove(widget.unit!.id);}if(widget.challengeKey!=null)widget.l.finishChallenge(widget.challengeKey!,score);await persist();if(mounted)setState((){finished=true;saving=false;});return;}
    setState((){at++;hint=false;checked=false;right=false;selected='';order.clear();controller.clear();saving=true;checkpoint();});await persist();if(mounted)setState(()=>saving=false);
  }
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),child:Builder(builder:themed));
  Widget themed(BuildContext context){
    if(finished)return result(context);
    final kind={'listen':'استماع','choose':'فهم واختيار','order':'ترتيب الجملة','write':'كتابة'}[e.kind]??'تدريب';
    return Scaffold(appBar:AppBar(leading:IconButton(icon:const Icon(Icons.close_rounded),onPressed:()=>Navigator.pop(context)),title:progress((at+(checked?1:0))/widget.items.length),actions:[if(widget.challengeKey==null)IconButton(tooltip:'مساعدة في الدرس',onPressed:saving?null:()=>openStudySupport(context,widget.l,ref.unit),icon:const Icon(Icons.help_outline)),Padding(padding:const EdgeInsetsDirectional.only(end:18),child:Text('${at+1} / ${widget.items.length}',textDirection:TextDirection.ltr))]),body:GlassBackdrop(child:SingleChildScrollView(key:ValueKey(at),padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Flexible(child:badge(widget.challengeKey!=null?'تحدي اليوم':widget.unit==null?'مراجعة':'${ref.unit.level} · $kind',color:Colors.white)),const SizedBox(width:8),const Icon(Icons.auto_awesome,color:gold)]),const SizedBox(height:10),Text(ref.unit.title,style:const TextStyle(color:Colors.white,fontSize:21,fontWeight:FontWeight.w800)),Text(ref.unit.goal,style:const TextStyle(color:Color(0xffcbe7df),fontSize:13))]),color:navy),
      const SizedBox(height:18),heading(e.question),
      if(ref.unit.kind!='lesson')
        Align(alignment:AlignmentDirectional.centerStart,child:TextButton.icon(
          onPressed:()=>showReading(context,ref.unit),icon:const Icon(Icons.menu_book_rounded),
          label:const Text('ارجع إلى النص'))),
      if(e.solution!=null)...[
        const SizedBox(height:14),panel(german(checked?e.solution!:e.german!,size:19),color:mint),
        if(!checked)Align(alignment:AlignmentDirectional.centerStart,child:TextButton.icon(
          onPressed:()=>setState(()=>hint=!hint),icon:const Icon(Icons.lightbulb_outline_rounded),
          label:Text(hint?'إخفاء التلميح':'أحتاج تلميحًا'))),
        if(hint&&!checked) Text('الحرف الأول «${e.answer[0]}»  ·  عدد الكلمات ${e.answer.split(' ').length}'),
      ] else if(e.german!=null)...[
        const SizedBox(height:10),panel(Column(children:[
          Row(children:[
            IconButton.filled(onPressed:()=>speak(context,e.german!),
              icon:const Icon(Icons.volume_up_rounded),tooltip:'استمع بالألمانية'),
            const SizedBox(width:9),
            Expanded(child:e.kind=='listen'&&!checked?const Text('استمع بالألمانية'):german(e.german!,size:16)),
            IconButton(onPressed:()=>speak(context,e.german!,slow:true),
              icon:const Icon(Icons.slow_motion_video_rounded,color:teal),tooltip:'استمع ببطء'),
          ]),
          if(e.kind=='listen'&&!checked) ExpansionTile(tilePadding:EdgeInsets.zero,
            title:caption('أظهر النص الألماني'),children:[german(e.german!)]),
        ]),color:mint)],
      const SizedBox(height:13),if(e.kind=='order')...[
        panel(Directionality(textDirection:TextDirection.ltr,child:Wrap(spacing:7,runSpacing:7,children:order.isEmpty?[caption('رتّب الكلمات هنا')]:order.asMap().entries.map((v)=>InputChip(label:Text(e.options[v.value]),onDeleted:checked?null:()=>setState(()=>order.removeAt(v.key)))).toList()))),
        const SizedBox(height:12),Directionality(textDirection:TextDirection.ltr,child:Wrap(spacing:8,runSpacing:8,children:List.generate(e.options.length,(i)=>ActionChip(label:Text(e.options[i]),onPressed:checked||order.contains(i)?null:()=>setState(()=>order.add(i)))))),
      ]else if(e.kind=='write') TextField(controller:controller,autocorrect:false,enableSuggestions:false,enabled:!checked,textDirection:TextDirection.ltr,onChanged:(_)=>setState((){}),decoration:InputDecoration(hintText:'Schreiben …',border:const OutlineInputBorder(),filled:true,fillColor:auroraNight(context)?const Color(0xff302640):Colors.white))else ...e.options.map((o)=>Padding(padding:const EdgeInsets.only(bottom:9),child:option(context,o))),
      if(checked)...[
        const SizedBox(height:9),KeyedSubtree(key:feedbackKey,
          child:panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Row(children:[
              LinaAvatar(size:46,mood:right?'cheer':'retry'),
              const SizedBox(width:8),Expanded(child:heading(right?'أحسنت!':'تعلّم من الخطأ')),
              if(e.solution!=null) IconButton(tooltip:'استمع إلى الجملة كاملة',
                onPressed:()=>speak(context,e.solution!),icon:const Icon(Icons.volume_up_rounded,color:teal)),
            ]),
            if(!right)...[const SizedBox(height:6),Text('الصحيح: ${e.answer}')],
            if(right&&e.kind=='write'&&answer.trim()!=e.answer)Text('الكتابة القياسية «${e.answer}»'),
            if(right&&e.kind=='order'&&answer!=e.answer)Text('ترتيب آخر صحيح «${e.answer}»'),
            if(e.usage!=null)usageExample(context,e.usage!),
            const SizedBox(height:5),Text(e.why,style:const TextStyle(height:1.65)),
          ]),color:auroraNight(context)?(right?const Color(0xff21433f):const Color(0xff4c2e40)):(right?mint:const Color(0xffffeee4)))),
      ],
    ]))),bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(16),child:PrismAction(label:checked?'متابعة':'تحقق من الإجابة',onTap:saving?null:checked?next:ready?check:null,icon:checked?Icons.arrow_forward_rounded:Icons.check_rounded))));
  }
  Widget option(BuildContext context,String o){
    final yes=o==e.answer,chosen=selected==o,night=auroraNight(context);
    final correct=checked&&yes,wrong=checked&&chosen&&!yes;
    final Color accent=correct?(night?const Color(0xff8de2bd):const Color(0xff17765a)):wrong?(night?const Color(0xffffb4a0):const Color(0xffa74736)):auroraAccent(context);
    final Color bg=night?(correct?const Color(0xff21433f):wrong?const Color(0xff4c2e40):chosen?const Color(0xff4a3664):const Color(0xff2b243f)):(correct?mint:wrong?const Color(0xffffe9dc):chosen?const Color(0xffede5fa):Colors.white);
    return Semantics(selected:chosen,button:true,child:InkWell(onTap:checked?null:()=>setState(()=>selected=o),borderRadius:BorderRadius.circular(18),child:AnimatedContainer(
      duration:MediaQuery.disableAnimationsOf(context)?Duration.zero:const Duration(milliseconds:170),
      padding:const EdgeInsets.symmetric(vertical:14,horizontal:13),
      decoration:BoxDecoration(color:bg,borderRadius:BorderRadius.circular(18),border:Border.all(color:chosen||correct?accent:night?const Color(0xff5c4a75):line,width:chosen||correct?1.7:1)),
      child:Row(children:[Icon(correct?Icons.check_circle_rounded:wrong?Icons.cancel_outlined:chosen?Icons.radio_button_checked:Icons.radio_button_unchecked,color:chosen||correct?accent:auroraMuted(context),size:21),
        const SizedBox(width:10),Expanded(child:RegExp(r'[ء-ي]').hasMatch(o)?Text(o,style:const TextStyle(fontSize:16,fontWeight:FontWeight.w600)):german(o,size:16))]),
    )));
  }
  Widget result(BuildContext context){
    final passed=widget.unit==null?score==widget.items.length:score>=widget.unit!.threshold;
    final title=widget.challengeKey!=null?'نتيجة التحدّي':passed?'خطوة رائعة!':widget.unit==null?'انتهت المراجعة':'حاول مجددًا';
    final returnText=widget.challengeKey!=null?'العودة إلى التحدّي':widget.unit==null?'العودة للمراجعة':'العودة إلى المسار';
    return Scaffold(body:GlassBackdrop(child:SafeArea(child:ListView(padding:const EdgeInsets.all(22),children:[const SizedBox(height:24),LinaAvatar(size:110,mood:passed?'cheer':'retry'),const SizedBox(height:18),Text(title,textAlign:TextAlign.center,style:Theme.of(context).textTheme.headlineMedium),const SizedBox(height:12),panel(Column(children:[Text('$score / ${widget.items.length}',textDirection:TextDirection.ltr,style:TextStyle(fontSize:38,fontWeight:FontWeight.w800,color:auroraAccent(context))),progress(score/widget.items.length),const SizedBox(height:9),caption(saveFailed?'لم تُحفظ النتيجة على الجهاز.':widget.challengeKey!=null?'تم تسجيل نتيجتك في تحدي اليوم.':widget.unit==null?'تم تحديث مواعيد المراجعة.':passed?'تم حفظ إكمال الدرس.':'أخطاؤك محفوظة للمراجعة.') ])),const SizedBox(height:18),if(saveFailed)...[
      fullButton('أعد محاولة الحفظ',saving?null:retrySave),
      const SizedBox(height:14),
    ],heading('دفتر الجلسة'),const SizedBox(height:8),...journal.map((j)=>Padding(padding:const EdgeInsets.only(bottom:8),child:panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(j['expected']!,style:const TextStyle(fontWeight:FontWeight.bold)),caption(j['why']!),if(j['right']=='no')caption('إجابتك: ${j['answer']}')]),color:j['right']=='yes'?mint:const Color(0xffffeee4)))),const SizedBox(height:16),PrismAction(label:returnText,onTap:()=>Navigator.pop(context),icon:Icons.arrow_back_rounded)]))));}
}

const _pinKey='lina.training.shortcuts.v1';
class _Training {
  const _Training(this.id,this.group,this.name,this.detail,this.icon,this.open,{this.color});
  final String id,group,name,detail;
  final IconData icon;
  final VoidCallback open;
  final Color? color;
  bool matches(String query){
    const aliases={'camera':'كاميرا تصوير','game':'العاب مدينة','challenge':'تحدي اليوم','talk':'محادثة حوار','listen':'صوت','dictionary':'معجم كلمات','exam':'اختبار امتحان','cinema':'فيديو','pronounce':'تسجيل'};
    String clean(String s)=>s.toLowerCase().replaceAll(RegExp('[ً-ٟـ]'),'').replaceAll(RegExp('[أإآ]'),'ا').replaceAll('ة','ه');
    final haystack=clean('$name $detail ${aliases[id]??''}');
    return clean(query.trim()).split(RegExp(r'\s+')).every((word)=>haystack.contains(word));
  }
}
class _TrainingFinder extends StatefulWidget {
  const _TrainingFinder({required this.catalog,required this.learning});
  final List<_Training> catalog;
  final Learning learning;
  @override State<_TrainingFinder> createState()=>_TrainingFinderState();
}
class _TrainingFinderState extends State<_TrainingFinder>{
  final input=TextEditingController();
  late final pins=(widget.learning.prefs.getStringList(_pinKey)??<String>[]).where((id)=>widget.catalog.any((item)=>item.id==id)).toSet();
  bool saving=false;
  @override void dispose(){input.dispose();super.dispose();}
  Future<void> toggle(String id)async{
    final messenger=ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    final next={...pins};
    if(!next.remove(id))next.add(id);
    if(next.length>3){
      messenger.showSnackBar(const SnackBar(content:Text('يمكنك تثبيت 3 اختصارات. أزل أحدها أولًا.')));
      return;
    }
    setState(()=>saving=true);
    try{
      if(!await widget.learning.prefs.setStringList(_pinKey,next.toList()))throw StateError('save');
      pins..clear()..addAll(next);
    }catch(_){
      if(mounted)messenger.showSnackBar(const SnackBar(content:Text('تعذّر حفظ الاختصارات. حاول مجددًا.')));
    }finally{if(mounted)setState(()=>saving=false);}
  }
  @override Widget build(BuildContext context){
    final results=widget.catalog.where((item)=>item.matches(input.text)).toList();
    return Scaffold(appBar:AppBar(title:const Text('بحث في التدريبات')),
      body:GlassBackdrop(child:SafeArea(child:Column(children:[
        Padding(padding:const EdgeInsets.all(14),child:TextField(
          controller:input,autofocus:true,onChanged:(_)=>setState((){}),
          decoration:InputDecoration(hintText:'مثلاً نطق أو قاموس',prefixIcon:const Icon(Icons.search),
            suffixIcon:input.text.isEmpty?null:IconButton(tooltip:'مسح البحث',onPressed:()=>setState(input.clear),icon:const Icon(Icons.close))))),
        caption('ثبّت حتى 3 اختصارات في تدرّب · ${pins.length} من 3'),
        Expanded(child:results.isEmpty?const Center(child:Text('جرّب كلمة أخرى')):ListView.builder(
          key:ValueKey(input.text),keyboardDismissBehavior:ScrollViewKeyboardDismissBehavior.onDrag,
          itemCount:results.length,itemBuilder:(context,index){
            final item=results[index],pinned=pins.contains(item.id);
            return ListTile(leading:Icon(item.icon),title:Text(item.name),subtitle:Text(item.detail),
              onTap:()=>Navigator.pop(context,item),
              trailing:IconButton(tooltip:pinned?'إزالة الاختصار':'تثبيت اختصار',
                icon:Icon(pinned?Icons.push_pin:Icons.push_pin_outlined),onPressed:saving?null:()=>toggle(item.id)));
          })),
      ]))));
  }
}
