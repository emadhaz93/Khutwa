import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:video_player/video_player.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'learning.dart';
import 'story_content.dart';
part 'practice.dart';
part 'listening.dart';
part 'reference_art.dart';
part 'reference_ui.dart';
part 'speaking.dart';
part 'daily_life.dart';
part 'journey_design.dart';
part 'grammar_library.dart';
part 'noun_lexicon.dart';
part 'word_lab.dart';
part 'level_academy.dart';
part 'training_center.dart';
part 'training_content.dart';
part 'progress_vault.dart';
part 'study_plan.dart';
part 'conversation_course.dart';
part 'city_world.dart';
part 'onboarding.dart';
part 'international_course.dart';
part 'language_library.dart';
part 'lina_journey.dart';
part 'story_adventure.dart';
part 'advanced_games.dart';
part 'method_chapter.dart';
part 'media_studio.dart';
part 'logic_quests.dart';
part 'clubs.dart';
part 'partner_chat.dart';
part 'rewards.dart';
part 'interactive_games.dart';
part 'exam_center.dart';
part 'cloud_account.dart';

const ink=Color(0xff141f35), teal=Color(0xff31765c), cream=Color(0xfff5f6fa), mint=Color(0xffe5f6c8), line=Color(0xffdfe3ed), muted=Color(0xff56647a), gold=Color(0xffd6f969), navy=Color(0xff141f35);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try{runApp(KhutwaApp(learning:await Learning.load()));}
  catch(_){runApp(const MaterialApp(home:Scaffold(body:Center(child:Text('تعذر تحميل المحتوى التعليمي. أعد تثبيت النسخة الصحيحة.')))));}
}
class KhutwaApp extends StatelessWidget{
  const KhutwaApp({super.key,required this.learning});
  final Learning learning;
  @override Widget build(BuildContext context)=>MaterialApp(
    title:'خطوة',debugShowCheckedModeBanner:false,locale:const Locale('ar'),
    supportedLocales:const [Locale('ar'),Locale('en'),Locale('fr')],
    localizationsDelegates:GlobalMaterialLocalizations.delegates,
    theme:ThemeData(useMaterial3:true,colorScheme:ColorScheme.fromSeed(seedColor:teal,surface:cream),scaffoldBackgroundColor:cream,fontFamily:'NotoSansArabic',fontFamilyFallback:const ['NotoSans'],
      textTheme:const TextTheme(headlineMedium:TextStyle(fontSize:27,fontWeight:FontWeight.w800,color:ink),titleLarge:TextStyle(fontSize:20,fontWeight:FontWeight.w700,color:ink),bodyMedium:TextStyle(fontSize:15,color:ink,height:1.5)),
      filledButtonTheme:FilledButtonThemeData(style:FilledButton.styleFrom(backgroundColor:teal,foregroundColor:Colors.white,minimumSize:const Size.fromHeight(53),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),textStyle:const TextStyle(fontFamily:'NotoSansArabic',fontFamilyFallback:['NotoSans'],fontWeight:FontWeight.bold,fontSize:16))),
      navigationBarTheme:NavigationBarThemeData(backgroundColor:Colors.white,indicatorColor:mint,height:70,labelTextStyle:WidgetStateProperty.all(const TextStyle(fontSize:10,fontWeight:FontWeight.w600)))),
    home:Shell(learning:learning));
}
Widget german(String text,{double size=18,FontWeight weight=FontWeight.w600})=>Text(text,textDirection:TextDirection.ltr,textAlign:TextAlign.left,style:TextStyle(fontFamily:'NotoSans',fontSize:size,fontWeight:weight,color:ink,height:1.45));
Widget caption(String text)=>Text(text,style:const TextStyle(color:muted,fontSize:12,height:1.5));
Widget heading(String text)=>Text(text,style:const TextStyle(fontSize:19,fontWeight:FontWeight.w800,color:ink));
Widget art(Unit u,{double height=160})=>ClipRRect(borderRadius:BorderRadius.circular(18),child:Image.asset(u.image,height:height,width:double.infinity,fit:BoxFit.cover,errorBuilder:(_,__,___)=>Container(height:height,color:mint,child:const Center(child:Icon(Icons.auto_stories_rounded,color:teal,size:54)))));
Widget panel(Widget child,{Color color=Colors.white,EdgeInsets padding=const EdgeInsets.all(16)})=>Container(padding:padding,decoration:BoxDecoration(color:color,borderRadius:BorderRadius.circular(21),border:Border.all(color:line)),child:child);
Widget badge(String label,{Color color=mint})=>Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:5),decoration:BoxDecoration(color:color,borderRadius:BorderRadius.circular(30)),child:Text(label,style:const TextStyle(fontSize:12,color:teal,fontWeight:FontWeight.w700)));
Widget progress(double value)=>ClipRRect(borderRadius:BorderRadius.circular(9),child:LinearProgressIndicator(value:value.clamp(0.0,1.0).toDouble(),minHeight:9,backgroundColor:line,color:teal));
Widget fullButton(String text,VoidCallback? tap,{IconData? icon})=>SizedBox(width:double.infinity,child:FilledButton(onPressed:tap,child:Row(mainAxisAlignment:MainAxisAlignment.center,children:[if(icon!=null)...[Icon(icon,size:20),const SizedBox(width:8)],Flexible(child:Text(text))])));
Future<void> speak(BuildContext context,String text,{String locale='de-DE'}) async {
  try{
    final tts=FlutterTts();final ready=await tts.isLanguageAvailable(locale);
    if(ready!=true&&ready!=1){throw StateError('German voice unavailable');}
    await tts.setLanguage(locale);await tts.setSpeechRate(.43);await tts.speak(text);
  }catch(_){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('الصوت الألماني غير متاح. فعّله من إعدادات النطق في جهازك.')));}
}
class Shell extends StatefulWidget{
  const Shell({super.key,required this.learning});final Learning learning;
  @override State<Shell> createState()=>_ShellState();
}
class _ShellState extends State<Shell>{
  final cloudSession=CloudBackupApi();
  @override void dispose(){cloudSession.clear();super.dispose();}
  int tab=0;bool reading=false,welcomed=false;late bool fullGerman=l.prefs.getBool('studio.fullGerman')??(l.uiLang=='ar');String? browseLevel;String query='';String conversationLevel='all';
  Learning get l=>widget.learning;
  Future<void> setup() async {
    final result=await Navigator.push<bool>(context,MaterialPageRoute(builder:(_)=>SetupPage(l:l)));
    if(mounted&&result==true)setState((){browseLevel=l.level;fullGerman=l.prefs.getBool('studio.fullGerman')??(l.uiLang=='ar');tab=0;});
  }
  Future<void> chooseGermanWorkspace(bool full)async{
    try{if(!await l.prefs.setBool('studio.fullGerman',full))throw StateError('Save failed');if(mounted)setState((){fullGerman=full;tab=0;});}
    catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذر حفظ اختيار الواجهة.')));}
  }
  Future<void> open(Unit unit)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>BriefPage(l:l,unit:unit)));
    if(mounted)setState((){});
  }
  Future<void> review()async{
    final items=l.due().map((e)=>QuestionRef(l.byId(e.unit)!,e.index)).toList();
    if(items.isEmpty)return;
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>ExercisePage(l:l,items:items)));
    if(mounted)setState((){});
  }
  @override Widget build(BuildContext context){
    if(!l.started){if(!welcomed)return WelcomePage(l:l,onStart:()=>setState(()=>welcomed=true));return SetupPage(l:l,onDone:()=>setState((){}));}
    if(l.international&&(!fullGerman||l.targetLang!='de'))return InternationalHome(l:l,onSettings:setup,onBackup:()=>openExtra(ProgressVault(l:l)),onAccount:()=>openExtra(CloudAccountPage(l:l,session:cloudSession)),onLanguages:()=>openExtra(LanguageLibrary(l:l)),onFullGerman:l.targetLang=='de'?()=>chooseGermanWorkspace(true):null);
    return Scaffold(
      body:DecoratedBox(decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xfff5f6fa),Color(0xfff9f9fc),Color(0xffedf0f7)])),child:SafeArea(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:600),child:ListView(key:ValueKey(tab),padding:const EdgeInsets.fromLTRB(16,14,16,22),children: switch(tab){0=>home(),1=>path(),2=>reviews(),3=>conversations(),_=>profile()}))))),
      bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),destinations:const [
        NavigationDestination(icon:Icon(Icons.home_outlined),selectedIcon:Icon(Icons.home_rounded),label:'الرئيسية'),
        NavigationDestination(icon:Icon(Icons.route_outlined),selectedIcon:Icon(Icons.route_rounded),label:'المسار'),
        NavigationDestination(icon:Icon(Icons.refresh_rounded),label:'المراجعة'),
        NavigationDestination(icon:Icon(Icons.forum_outlined),selectedIcon:Icon(Icons.forum_rounded),label:'المحادثة'),
        NavigationDestination(icon:Icon(Icons.person_outline_rounded),selectedIcon:Icon(Icons.person_rounded),label:'ملفي')]));
  }
  Widget title(String h,String sub)=>Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(h,style:Theme.of(context).textTheme.headlineMedium),caption(sub)])),badge(l.level)]);
  Future<void> openExtra(Widget page)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>page));
    if(mounted)setState((){});
  }
  List<Widget> home(){
    final u=l.next,all=l.forLevel(l.level),done=all.where((x)=>l.completed.containsKey(x.id)).length,doneToday=l.challenges[l.challengeKey()],xp=learningXp(l);
    final scene=recommendedScenario(l);
    return [
      Row(children:[InkWell(onTap:()=>setState(()=>tab=4),customBorder:const CircleBorder(),child:Semantics(button:true,label:'فتح الملف الشخصي',child:learnerAvatar(42))),const SizedBox(width:9),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('KHUTWA',textDirection:TextDirection.ltr,style:TextStyle(letterSpacing:2,fontSize:11,fontWeight:FontWeight.w800,color:muted)),Text(l.name.isEmpty?'أهلًا بك':'أهلًا ${l.name}',style:const TextStyle(fontSize:23,fontWeight:FontWeight.w800,color:ink))])),IconButton(onPressed:()=>openExtra(LanguageLibrary(l:l)),icon:const Icon(Icons.language_rounded,color:ink),tooltip:'أكاديميات خطوة'),badge(l.level)]),
      if(l.international&&l.targetLang=='de')...[
        const SizedBox(height:8),glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('الأكاديمية الألمانية الكاملة'),caption('المنهج الموسع متاح حاليًا بالشرح العربي. اختيارات لغتك محفوظة.'),TextButton(onPressed:()=>chooseGermanWorkspace(false),child:const Text('العودة للدروس المترجمة'))])),
      ],
      const SizedBox(height:15),
      LinaCoachCard(l:l,onOpen:()=>openExtra(FirstSessionPage(l:l))),
      const SizedBox(height:15),
      Row(children:[Expanded(child:stat(Icons.bolt_rounded,'خبرتك', '$xp XP',const Color(0xffedf8d9),teal)),const SizedBox(width:8),Expanded(child:stat(Icons.local_fire_department_rounded,'أيام متتالية','${l.streak}',const Color(0xffffeadc),const Color(0xffb8582b)))]),
      const SizedBox(height:16),Row(children:[Expanded(child:heading('خطوتك التالية')),TextButton(onPressed:()=>setState(()=>tab=1),child:const Text('مساري'))]),
      Material(color:Colors.white,borderRadius:BorderRadius.circular(24),child:Padding(padding:const EdgeInsets.all(11),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Stack(children:[art(u,height:144),Positioned(top:9,right:9,child:badge(l.level,color:Colors.white))]),
        const SizedBox(height:10),Text(u.title,style:const TextStyle(fontSize:21,fontWeight:FontWeight.w800)),caption(u.goal),
        const SizedBox(height:10),fullButton(l.draft(u)!=null?'تابع من حيث توقفت':l.completed.containsKey(u.id)?'أعد التدريب':'ابدأ التعلم',()=>open(u),icon:Icons.play_arrow_rounded)
      ]))),
      const SizedBox(height:12),InkWell(onTap:()=>openExtra(MethodLibraryPage(l:l)),borderRadius:BorderRadius.circular(22),child:glass(Row(children:[const CircleAvatar(radius:28,backgroundColor:gold,child:Icon(Icons.menu_book_rounded,color:navy)),const SizedBox(width:11),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('منهاج خطوة الخاص'),caption('A1 · فصلان مترابطان من المنهاج الخاص')])),const Icon(Icons.chevron_left,color:teal)]))),
      const SizedBox(height:15),heading('اكتشف عالمك'),const SizedBox(height:9),
      Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Expanded(child:FeatureTile(title:'عالم خطوة',subtitle:'6 أحياء · 18 مهمة',icon:Icons.public,color:const Color(0xffe5efdd),artwork:const CustomPaint(painter:CityBuildingPainter(0,Color(0xffc77c45))),onTap:()=>openExtra(CityWorld(l:l)))),
        const SizedBox(width:9),
        Expanded(child:FeatureTile(title:'مختبر الألعاب',subtitle:'الذاكرة والاستماع',icon:Icons.sports_esports_rounded,color:const Color(0xffe7e3fb),artwork:const CustomPaint(painter:WordGameIllustration()),onTap:()=>openExtra(GamesHub(l:l))))
      ]),
      const SizedBox(height:10),
      InkWell(onTap:()=>openExtra(RewardsPage(l:l)),borderRadius:BorderRadius.circular(22),child:glass(Row(children:[const CircleAvatar(radius:28,backgroundColor:gold,child:Icon(Icons.emoji_events_rounded,color:navy)),const SizedBox(width:11),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('إنجازاتي وأوسمتي'),caption('أوسمة من إنجازك الحقيقي · ${achievements(l).where((a)=>a.earned).length}/8')])),const Icon(Icons.chevron_left,color:teal)]))),
      const SizedBox(height:10),
      InkWell(onTap:()=>openExtra(ClubsPage(l:l,session:cloudSession)),borderRadius:BorderRadius.circular(22),child:glass(Row(children:[const CircleAvatar(radius:28,backgroundColor:mint,child:Icon(Icons.groups_rounded,color:teal)),const SizedBox(width:11),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('أندية خطوة'),caption('صفوف تدريبية للمحادثة · تحدٍ أسبوعي')])),const Icon(Icons.chevron_left,color:teal)]))),
      const SizedBox(height:10),
      InkWell(onTap:()=>openExtra(MediaStudioPage(l:l)),borderRadius:BorderRadius.circular(22),child:glass(Row(children:[const CircleAvatar(radius:28,backgroundColor:gold,child:Icon(Icons.headphones_rounded,color:navy)),const SizedBox(width:11),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('استوديو خطوة'),caption('بودكاست · فيديو · محاكاة صوتية')])),const Icon(Icons.chevron_left,color:teal)]))),
      const SizedBox(height:10),
      InkWell(onTap:()=>openExtra(QuestLibrary(l:l)),borderRadius:BorderRadius.circular(22),child:glass(Row(children:[const CircleAvatar(radius:28,backgroundColor:mint,child:Icon(Icons.psychology_outlined,color:teal)),const SizedBox(width:11),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('مهمات التفكير'),caption('حلّ المواقف واستنتج الإجابة بالألمانية')])),const Icon(Icons.chevron_left,color:teal)]))),
      const SizedBox(height:10),
      InkWell(onTap:()=>openExtra(StoryLibrary(l:l)),borderRadius:BorderRadius.circular(22),child:glass(Row(children:[const CircleAvatar(radius:29,backgroundColor:gold,child:Icon(Icons.auto_stories_rounded,color:navy,size:29)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('قصص خطوة'),caption('6 مغامرات · قرارات ونهايات تتغير حسب ردك')])),const Icon(Icons.chevron_left,color:teal)]))),
      const SizedBox(height:10),
      InkWell(onTap:()=>openScenario(scene),borderRadius:BorderRadius.circular(20),child:glass(Row(children:[SizedBox(width:73,child:sceneArt(scene,height:73)),const SizedBox(width:11),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[caption('محادثة تناسب مستواك وهدفك'),heading(scene.title),caption(scene.level)])),const Icon(Icons.chevron_left,color:teal)]))),
      const SizedBox(height:14),heading('تقدّمك'),const SizedBox(height:8),
      glass(Row(children:[SizedBox(width:108,child:RingProgress(value:all.isEmpty?0:done/all.length,level:l.level)),const SizedBox(width:14),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('${l.today.clamp(0,l.goal)} / ${l.goal} دروس اليوم',style:const TextStyle(fontWeight:FontWeight.w800)),const SizedBox(height:8),progress(l.today/l.goal),const SizedBox(height:7),caption('${l.due().length} تمرينًا مستحقًا للمراجعة'),TextButton(onPressed:()=>setState(()=>tab=2),child:const Text('راجع ما تعلمته'))]))])),
      const SizedBox(height:12),
      InkWell(onTap:()=>openExtra(DailyHub(l:l)),borderRadius:BorderRadius.circular(21),child:glass(Row(children:[const CircleAvatar(backgroundColor:gold,child:Icon(Icons.bolt_rounded,color:navy)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('تحدي اليوم'),caption(doneToday==null?'خمس أسئلة تتكيف مع مستواك':'أكملت التحدي · $doneToday / 5')])),Icon(doneToday==null?Icons.chevron_left:Icons.check_circle,color:teal)]))),
      const SizedBox(height:13),InkWell(onTap:()=>openExtra(ExamCenter(l:l,initialLevel:l.level)),borderRadius:BorderRadius.circular(20),child:glass(Row(children:[const CircleAvatar(backgroundColor:gold,child:Icon(Icons.fact_check_outlined,color:navy)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('مركز الامتحانات'),caption('نموذجان لكل مستوى · نتائج وتصحيح')])),const Icon(Icons.chevron_left,color:teal)]))),const SizedBox(height:13),heading('أدوات التعلّم'),const SizedBox(height:8),planEntry(),const SizedBox(height:9),trainingEntry(),const SizedBox(height:9),grammarEntry(),const SizedBox(height:9),InkWell(onTap:()=>openExtra(LexiconPage(l:l)),borderRadius:BorderRadius.circular(18),child:glass(Row(children:[const CircleAvatar(backgroundColor:mint,child:Icon(Icons.translate_rounded,color:teal)),const SizedBox(width:10),Expanded(child:heading('قاموس خطوة')),const Icon(Icons.chevron_left,color:teal)]))),const SizedBox(height:9),
      InkWell(onTap:()=>openExtra(LifeGuide(l:l)),borderRadius:BorderRadius.circular(18),child:glass(Row(children:[const CircleAvatar(backgroundColor:mint,child:Icon(Icons.map_outlined,color:teal)),const SizedBox(width:10),Expanded(child:heading('دليل الحياة')),const Icon(Icons.chevron_left,color:teal)]))),
      const SizedBox(height:9),languageEntry(),const SizedBox(height:8),caption('نقاط الخبرة: 30 لكل درس متقن و20 لكل محادثة أو قصة متقنة؛ لا تُضاعَف عند تكرار الإنجاز.')
    ];
  }
  Widget shortcut(IconData icon,String label,Color bg,Color color,VoidCallback tap)=>InkWell(onTap:tap,borderRadius:BorderRadius.circular(20),child:glass(Column(children:[Icon(icon,color:color,size:31),const SizedBox(height:5),Text(label,textAlign:TextAlign.center,style:const TextStyle(color:ink,fontSize:12,fontWeight:FontWeight.w700))]),color:bg,padding:const EdgeInsets.symmetric(vertical:12,horizontal:4)));
  Widget stat(IconData icon,String title,String value,Color background,Color accent)=>panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Icon(icon,color:accent,size:21),const SizedBox(width:5),Expanded(child:caption(title))]),const SizedBox(height:7),FittedBox(fit:BoxFit.scaleDown,alignment:AlignmentDirectional.centerStart,child:Text(value,textDirection:TextDirection.ltr,style:TextStyle(fontSize:25,fontWeight:FontWeight.w800,color:accent)))]),color:background,padding:const EdgeInsets.all(12));
  List<Widget> path(){
    final level=browseLevel??l.level,all=l.forLevel(level),done=all.where((x)=>l.completed.containsKey(x.id)).length;
    final list=l.forLevel(level,reading:reading).where((u)=>[u.title,u.subtitle,...u.words.expand((x)=>x)].join(' ').toLowerCase().contains(query.toLowerCase())).toList();
    return [title('مسار التعلّم','اختر محطتك في رحلة الألمانية.'),const SizedBox(height:10),
      if(all.isNotEmpty)pathNext(all.firstWhere((u)=>!l.completed.containsKey(u.id),orElse:()=>all.first)),
      const SizedBox(height:10),LevelWorld(learning:l,selected:level,onSelect:openLevel),
      const SizedBox(height:12),cityEntry(),const SizedBox(height:12),panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('مستوى $level'),const SizedBox(height:8),progress(done/all.length),const SizedBox(height:6),caption('$done من ${all.length} دروس')]),color:mint),
      const SizedBox(height:13),SegmentedButton<bool>(segments:const [ButtonSegment(value:false,label:Text('الدروس'),icon:Icon(Icons.school_outlined)),ButtonSegment(value:true,label:Text('القراءة'),icon:Icon(Icons.menu_book_outlined))],selected:{reading},onSelectionChanged:(v)=>setState(()=>reading=v.first)),
      const SizedBox(height:12),TextField(onChanged:(v)=>setState(()=>query=v),decoration:InputDecoration(prefixIcon:const Icon(Icons.search),hintText:'ابحث عن درس أو مفردة',filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(15),borderSide:const BorderSide(color:line)))),
      const SizedBox(height:14),if(list.isEmpty)caption('لا توجد نتائج. جرّب كلمة أخرى.'),
      trainingEntry(),const SizedBox(height:10),grammarEntry(),const SizedBox(height:10),wordLabEntry(),const SizedBox(height:12),LessonRoad(units:list,learning:l,onOpen:open),
    ];
  }
  Future<void> openLevel(String level)async{
    setState(()=>browseLevel=level);
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>LevelAcademy(l:l,level:level)));
    if(mounted)setState((){});
  }
  Widget languageEntry()=>InkWell(onTap:()=>openExtra(LanguageLibrary(l:l)),borderRadius:BorderRadius.circular(20),child:glass(Row(children:[const CircleAvatar(backgroundColor:gold,child:Icon(Icons.language,color:navy)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('أكاديميات خطوة'),caption('الألمانية · الإنجليزية والفرنسية التجريبيتان')])),const Icon(Icons.chevron_left,color:teal)])));
  Widget cityEntry()=>InkWell(onTap:()=>openExtra(CityWorld(l:l)),borderRadius:BorderRadius.circular(22),child:Container(padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:const Color(0xffdcebd8),borderRadius:BorderRadius.circular(22),border:Border.all(color:Colors.white)),child:Row(children:[
    const SizedBox(width:83,height:72,child:CustomPaint(painter:CityBuildingPainter(0,Color(0xffc77c45)))),const SizedBox(width:9),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('عالم خطوة'),caption('زُر 6 أحياء · ${scenarios.length} مهمة محادثة'),const SizedBox(height:5),caption('${cityDistricts.fold<int>(0,(n,d)=>n+d.mastered(l))} مهمة متقنة')])),const Icon(Icons.chevron_left,color:teal)
  ])));
  Widget planEntry()=>InkWell(onTap:()=>openExtra(StudyPlan(l:l)),borderRadius:BorderRadius.circular(20),child:glass(Row(children:[const CircleAvatar(backgroundColor:mint,child:Icon(Icons.explore_rounded,color:teal)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('خطتي التعليمية'),caption('جلسة مرتبة حسب تقدمك · اختبار استرشادي')])),const Icon(Icons.chevron_left,color:teal)])));
  Widget trainingEntry()=>InkWell(onTap:()=>openExtra(TrainingCenter(l:l)),borderRadius:BorderRadius.circular(20),child:glass(Row(children:[const CircleAvatar(backgroundColor:gold,child:Icon(Icons.workspace_premium_rounded,color:navy)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('مركز المهارات'),caption('12 تدريبًا في القراءة والكتابة · A1–C2')])),const Icon(Icons.chevron_left,color:teal)])));
  Widget wordLabEntry()=>Row(children:[Expanded(child:InkWell(onTap:()=>openExtra(LexiconPage(l:l)),borderRadius:BorderRadius.circular(20),child:glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Icon(Icons.translate_rounded,color:teal,size:29),const SizedBox(height:7),heading('قاموس خطوة'),caption('${lexicon(l).length} مدخلًا · بحث ونطق')]),padding:const EdgeInsets.all(12)))),const SizedBox(width:8),Expanded(child:InkWell(onTap:()=>openExtra(GamesHub(l:l)),borderRadius:BorderRadius.circular(20),child:glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Icon(Icons.sports_esports_rounded,color:coral,size:29),const SizedBox(height:7),heading('مختبر الألعاب'),caption('تحدّ الذاكرة والاستماع')]),color:const Color(0xffffeedb),padding:const EdgeInsets.all(12))))]);
  Widget grammarEntry()=>InkWell(onTap:()=>openExtra(GrammarLibrary(l:l)),borderRadius:BorderRadius.circular(20),child:glass(Row(children:[const CircleAvatar(backgroundColor:mint,child:Icon(Icons.auto_stories_rounded,color:teal)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('أكاديمية القواعد'),caption('24 وحدة مشروحة بالعربية · A1–C2')])),const Icon(Icons.chevron_left,color:teal)])));
  Widget pathNext(Unit u)=>InkWell(onTap:()=>open(u),borderRadius:BorderRadius.circular(20),child:glass(Row(children:[SizedBox(width:55,child:art(u,height:55)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[caption('درسك التالي'),Text(u.title,style:const TextStyle(fontSize:15,fontWeight:FontWeight.w800,color:ink)),caption(l.draft(u)!=null?'استكمل جلستك المحفوظة':'ابدأ مباشرة')])),const CircleAvatar(backgroundColor:teal,child:Icon(Icons.play_arrow_rounded,color:Colors.white))]),padding:const EdgeInsets.all(10)));
  Future<void> openScenario(Scenario scene)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>DialoguePage(l:l,scene:scene)));
    if(mounted)setState((){});
  }
  Future<void> openWords()async{
    final words=l.wordsDue();if(words.isEmpty)return;
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>VocabularyPage(l:l,words:words)));
    if(mounted)setState((){});
  }
  List<Widget> conversations()=>[
    title('تحدث بالألمانية','تدرّب على مواقف ستحتاجها في الحياة.'),const SizedBox(height:13),
    panel(Row(children:[SizedBox(width:92,child:sceneArt(scenarios.first,height:110)),const SizedBox(width:12),const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('تدرّب مع لينا',style:TextStyle(fontSize:21,fontWeight:FontWeight.w800,color:Colors.white)),SizedBox(height:5),Text('استمع إلى السؤال واختر الرد، ثم كرّره بصوتك.',style:TextStyle(color:Color(0xffd6ece3),fontSize:13))]))]),color:navy),
    const SizedBox(height:13),InkWell(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ListeningLibrary())),borderRadius:BorderRadius.circular(20),child:panel(Row(children:[const CircleAvatar(backgroundColor:mint,child:Icon(Icons.headphones_rounded,color:teal)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('استماع بتسجيلات بشرية'),caption('حوارات مترجمة دون إنترنت')])),const Icon(Icons.chevron_left,color:teal)]))),const SizedBox(height:12),InkWell(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>SpeakingPage(unit:l.byId('cafe')??l.next,phrases:const [['Ich möchte einen Kaffee, bitte.','أود قهوة من فضلك.'],['Ein Glas Wasser, bitte.','كأس ماء من فضلك.'],['Die Rechnung, bitte.','الحساب من فضلك.']]))),borderRadius:BorderRadius.circular(20),child:panel(Row(children:[const CircleAvatar(backgroundColor:mint,child:Icon(Icons.mic_rounded,color:teal)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('مختبر النطق'),caption('استمع، تحدّث وقارن النص الملتقط')])),const Icon(Icons.chevron_left,color:teal)]))),const SizedBox(height:15),heading('اختر موقفك'),const SizedBox(height:6),
    caption('${scenarios.length} موقفًا عمليًا · ${l.conversations.length} أنجزتها'),
    Wrap(spacing:5,runSpacing:4,children:[ChoiceChip(label:const Text('الكل'),selected:conversationLevel=='all',onSelected:(_)=>setState(()=>conversationLevel='all')),for(final level in Learning.levels)ChoiceChip(label:Text(level),selected:conversationLevel==level,onSelected:(_)=>setState(()=>conversationLevel=level))]),
    const SizedBox(height:9),
    ...scenarios.where((scene)=>conversationLevel=='all'||scene.level==conversationLevel).map((scene)=>Padding(padding:const EdgeInsets.only(bottom:10),child:InkWell(onTap:()=>openScenario(scene),borderRadius:BorderRadius.circular(20),child:panel(Row(children:[SizedBox(width:72,child:sceneArt(scene,height:76)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading(scene.title),caption('${scene.level} · ${scene.turns.length} أدوار'),if(l.conversations.containsKey(scene.id))Text('أفضل نتيجة: ${l.conversations[scene.id]} / ${scene.turns.length}',style:const TextStyle(color:teal,fontSize:12,fontWeight:FontWeight.bold))else const Text('ابدأ التدريب',style:TextStyle(color:teal,fontSize:12,fontWeight:FontWeight.bold))])),const Icon(Icons.chevron_left,color:teal)]),padding:const EdgeInsets.all(11))))),
    caption('محادثات موجّهة للتدريب، وليست مدرّبًا حرًا بالذكاء الاصطناعي.')
  ];
  Future<void> quickPractice()async{
    final items=l.practiceQuestions();
    if(items.isEmpty)return;
    await openExtra(ExercisePage(l:l,items:items.map((r)=>QuestionRef(l.byId(r.unit)!,r.index)).toList(),practiceOnly:true));
  }
  List<Widget> reviews(){
    final due=l.due(),words=l.wordsDue(),future=l.scheduledReviews(),practice=l.practiceQuestions();
    return [title('مراجعتك الذكية','ثبّت الألمانية التي تعلّمتها.'),const SizedBox(height:13),
      Container(padding:const EdgeInsets.all(17),decoration:BoxDecoration(borderRadius:BorderRadius.circular(24),gradient:const LinearGradient(colors:[deepTeal,teal])),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('جلسة المراجعة',style:TextStyle(fontSize:21,color:Colors.white,fontWeight:FontWeight.w800)),const SizedBox(height:7),
        Row(children:[Expanded(child:reviewNumber('${due.length}','تمارين مستحقة',Icons.refresh_rounded)),const SizedBox(width:10),Expanded(child:reviewNumber('${words.length}','بطاقات كلمات',Icons.style_rounded))]),
        const SizedBox(height:12),Text(due.isEmpty?'لا توجد أخطاء مستحقة الآن. يمكنك مواصلة التدريب.':'حان وقت تثبيت إجاباتك السابقة.',style:const TextStyle(color:Colors.white,fontSize:12))
      ])),const SizedBox(height:12),
      if(due.isNotEmpty)...[reviewAction(Icons.refresh_rounded,'مراجعة الأخطاء','${due.length} سؤالًا حسب موعد التكرار','ابدأ المراجعة',review),const SizedBox(height:10)],
      reviewAction(Icons.style_rounded,'بطاقات المفردات',words.isEmpty?'ستظهر البطاقات بعد إكمال الدروس.':'${words.length} كلمات جاهزة للتكرار','راجع الكلمات',words.isEmpty?null:openWords),const SizedBox(height:10),
      reviewAction(Icons.bolt_rounded,'تدريب سريع',practice.isEmpty?'أكمل درسًا لتتمكن من التدرب على محتواه.':'${practice.length} أسئلة من دروسك المكتملة، دون تغيير مواعيد المراجعة.',practice.isEmpty?'تعلّم درسًا جديدًا':'ابدأ التدريب',practice.isEmpty?()=>open(l.next):quickPractice),
      const SizedBox(height:14),heading('المراجعات القادمة'),const SizedBox(height:8),
      if(future.isEmpty)glass(caption('لا توجد مراجعات مجدولة حاليًا. عند تصحيح خطأ، سيظهر موعد مراجعته هنا.')),
      ...future.take(10).map((r)=>Padding(padding:const EdgeInsets.only(bottom:7),child:glass(Row(children:[const Icon(Icons.event_available_outlined,color:teal),const SizedBox(width:8),Expanded(child:Text(l.byId(r.unit)!.steps[r.index].question,style:const TextStyle(fontSize:13))),Text(r.due,textDirection:TextDirection.ltr,style:const TextStyle(fontSize:11,color:muted))])))),
      if(due.isNotEmpty)...[const SizedBox(height:12),heading('تمارين تحتاج انتباهك'),const SizedBox(height:8),...due.take(25).map((r)=>Padding(padding:const EdgeInsets.only(bottom:8),child:glass(Row(children:[const Icon(Icons.auto_stories,color:teal),const SizedBox(width:10),Expanded(child:Text(l.byId(r.unit)!.steps[r.index].question))]))))]
    ];
  }
  Widget reviewNumber(String number,String label,IconData icon)=>Container(padding:const EdgeInsets.all(10),decoration:BoxDecoration(color:Colors.white.withValues(alpha:.15),borderRadius:BorderRadius.circular(15)),child:Column(children:[Icon(icon,color:Colors.white,size:23),Text(number,style:const TextStyle(fontFamily:'NotoSans',fontSize:27,color:Colors.white,fontWeight:FontWeight.w800)),Text(label,style:const TextStyle(fontSize:12,color:Colors.white))]));
  Widget reviewAction(IconData icon,String title,String sub,String label,VoidCallback? action)=>glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[CircleAvatar(backgroundColor:mint,child:Icon(icon,color:teal)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading(title),caption(sub)]))]),const SizedBox(height:10),fullButton(label,action)]));
  List<Widget> profile(){
    final all=l.forLevel(l.level),done=all.where((u)=>l.completed.containsKey(u.id)).length;
    final learned=l.units.where((u)=>l.completed.containsKey(u.id)).expand((u)=>u.words.map((w)=>w.first.toLowerCase())).toSet().length;
    final now=DateTime.now();
    final week=List.generate(7,(i){final d=DateTime(now.year,now.month,now.day+i-6);return (d.weekday,l.days[Learning.date(d)]?.length??0);});
    final active=week.where((v)=>v.$2>0).length;
    return [
      Row(children:[Expanded(child:Text('ملفي',style:Theme.of(context).textTheme.headlineMedium)),IconButton(onPressed:setup,tooltip:'الإعدادات',icon:const Icon(Icons.settings_outlined))]),
      const SizedBox(height:9),glass(Row(children:[learnerAvatar(72),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading(l.name.isEmpty?'متعلم خطوة':l.name),const SizedBox(height:5),badge('مستوى ${l.level}'),caption('كل خطوة تقرّبك من هدفك')]))]),color:const Color(0xffd3edf0)),
      const SizedBox(height:10),glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('تقدّم الرحلة'),const SizedBox(height:7),Row(children:[Expanded(child:progress(done/all.length)),const SizedBox(width:8),Text('${(100*done/all.length).round()}%',textDirection:TextDirection.ltr,style:const TextStyle(fontFamily:'NotoSans',fontWeight:FontWeight.w800,color:ink))]),const SizedBox(height:6),caption('$done من ${all.length} دروس مكتملة')])),
      const SizedBox(height:10),Row(children:[Expanded(child:profileMetric(Icons.menu_book_outlined,'$learned','مفردة',teal)),const SizedBox(width:6),Expanded(child:profileMetric(Icons.school_outlined,'${l.completed.length}','درس مكتمل',const Color(0xffde8b2d))),const SizedBox(width:6),Expanded(child:profileMetric(Icons.calendar_month_outlined,'${l.days.length}','يوم تعلم',coral))]),
      const SizedBox(height:12),glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('إنجازاتي'),const SizedBox(height:13),Row(children:[JourneyMedal(title:'أول درس',icon:Icons.star_rounded,earned:l.completed.isNotEmpty,color:coral),JourneyMedal(title:'3 أيام',icon:Icons.local_fire_department_rounded,earned:l.streak>=3,color:const Color(0xffe2a321)),JourneyMedal(title:'أول محادثة',icon:Icons.forum_rounded,earned:l.conversations.isNotEmpty,color:teal)])])),
      const SizedBox(height:10),glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('نشاطي الأسبوعي'),const SizedBox(height:8),Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('$active أيام',style:const TextStyle(fontSize:19,fontWeight:FontWeight.w800,color:teal)),caption('من أصل 7 أيام')])),Expanded(flex:2,child:Row(crossAxisAlignment:CrossAxisAlignment.end,children:week.map((v)=>Expanded(child:Column(mainAxisAlignment:MainAxisAlignment.end,children:[Container(width:13,height:v.$2==0?12.0:(20+v.$2.clamp(0,5)*7.0).toDouble(),decoration:BoxDecoration(color:v.$2>0?teal:const Color(0xffbcdce0),borderRadius:BorderRadius.circular(5))),const SizedBox(height:4),caption(['','ن','ث','ر','خ','ج','س','ح'][v.$1])]))).toList()))])])),
      const SizedBox(height:12),InkWell(onTap:()=>openExtra(CloudAccountPage(l:l,session:cloudSession)),borderRadius:BorderRadius.circular(20),child:glass(Row(children:[const CircleAvatar(backgroundColor:mint,child:Icon(Icons.account_circle_outlined,color:teal)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('حساب المشترك'),caption(CloudBackupApi.configured?'حفظ واستعادة تقدم الحساب':'ملف محلي · السحابة غير مفعلة')])),const Icon(Icons.chevron_left,color:teal)]))),const SizedBox(height:10),InkWell(onTap:()=>openExtra(ProgressVault(l:l)),borderRadius:BorderRadius.circular(20),child:glass(Row(children:[const CircleAvatar(backgroundColor:mint,child:Icon(Icons.shield_outlined,color:teal)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('حماية تقدمي'),caption('نسخ واستعادة بيانات التعلم')])),const Icon(Icons.chevron_left,color:teal)]))),const SizedBox(height:10),InkWell(onTap:()=>openExtra(const PrivacyPage()),borderRadius:BorderRadius.circular(20),child:glass(Row(children:[const CircleAvatar(backgroundColor:mint,child:Icon(Icons.privacy_tip_outlined,color:teal)),const SizedBox(width:10),Expanded(child:heading('الخصوصية وبياناتك')),const Icon(Icons.chevron_left,color:teal)]))),const SizedBox(height:12),caption('التقدم والإنجازات حسب نشاطك الفعلي. بياناتك محفوظة على هذا الجهاز.')
    ];
  }
  Widget profileMetric(IconData icon,String number,String label,Color color)=>glass(Column(children:[Icon(icon,color:color,size:25),const SizedBox(height:4),FittedBox(fit:BoxFit.scaleDown,child:Text(number,textDirection:TextDirection.ltr,style:const TextStyle(fontFamily:'NotoSans',color:ink,fontSize:24,fontWeight:FontWeight.w800))),Text(label,textAlign:TextAlign.center,style:const TextStyle(color:muted,fontSize:10))]),padding:const EdgeInsets.symmetric(horizontal:4,vertical:10));

}
class SetupPage extends StatefulWidget{
  const SetupPage({super.key,required this.l,this.onDone});final Learning l;final VoidCallback? onDone;
  @override State<SetupPage> createState()=>_SetupPageState();
}
class _SetupPageState extends State<SetupPage>{
  late final TextEditingController name=TextEditingController(text:widget.l.name);
  late String level=widget.l.level,lang=widget.l.uiLang,teach=widget.l.started?widget.l.teachLang:widget.l.uiLang,purpose=widget.l.purpose,target=widget.l.targetLang;
  late int minutes=widget.l.minutes;
  int step=0;bool busy=false;
  String t(String a,String e,String f)=>tr(lang,a,e,f);
  @override void dispose(){name.dispose();super.dispose();}
  void next(){if(!busy&&step<7){FocusScope.of(context).unfocus();setState(()=>step=target!='de'&&step==3?5:step+1);}}
  void back(){if(busy)return;if(step>0)setState(()=>step=target!='de'&&step==5?3:step-1);else if(widget.onDone==null)Navigator.pop(context);}
  Future<void> placement()async{
    final result=await Navigator.push<String>(context,MaterialPageRoute(builder:(_)=>LanguageQuiz(lang:lang)));
    if(mounted&&result!=null){setState(()=>level=result);next();}
  }
  Future<void> done()async{
    if(busy)return;setState(()=>busy=true);
    final l=widget.l,old=(l.name,l.level,l.goal,l.started,l.uiLang,l.teachLang,l.purpose,l.minutes,l.targetLang);
    l.name=name.text.trim();if(target=='de')l.level=level;l.targetLang=target;l.goal=minutes<=5?1:minutes<=15?2:3;l.started=true;l.uiLang=lang;l.teachLang=teach;l.purpose=purpose;l.minutes=minutes;
    try{await l.save();}
    catch(_){l.name=old.$1;l.level=old.$2;l.goal=old.$3;l.started=old.$4;l.uiLang=old.$5;l.teachLang=old.$6;l.purpose=old.$7;l.minutes=old.$8;l.targetLang=old.$9;if(mounted){setState(()=>busy=false);ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(t('تعذر الحفظ','Save failed','Échec de l’enregistrement'))));}return;}
    if(!mounted)return;if(widget.onDone!=null){widget.onDone!();}else{Navigator.pop(context,true);}
  }
  Widget dropdown(String key,Map<String,String> options,ValueChanged<String> choose)=>DropdownButtonFormField<String>(
    key:ValueKey(key),isExpanded:true,decoration:InputDecoration(filled:true,fillColor:Colors.white,contentPadding:const EdgeInsets.all(18),border:OutlineInputBorder(borderRadius:BorderRadius.circular(18),borderSide:const BorderSide(color:line))),
    hint:Text(t('اختر من القائمة','Choose from the list','Choisir dans la liste')),items:options.entries.map((e)=>DropdownMenuItem(value:e.key,child:Text(e.value))).toList(),
    onChanged:(v){if(v!=null){choose(v);next();}});
  Widget choice(String title,IconData icon,VoidCallback choose,{String? sub,bool selected=false})=>Padding(padding:const EdgeInsets.only(bottom:10),child:Material(color:selected?mint:Colors.white,borderRadius:BorderRadius.circular(18),child:InkWell(onTap:choose,borderRadius:BorderRadius.circular(18),child:Container(padding:const EdgeInsets.symmetric(horizontal:15,vertical:14),decoration:BoxDecoration(borderRadius:BorderRadius.circular(18),border:Border.all(color:selected?teal:line)),child:Row(children:[
    CircleAvatar(radius:21,backgroundColor:const Color(0xffeef0f7),child:Icon(icon,color:navy,size:21)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontSize:16,fontWeight:FontWeight.w700)),if(sub!=null)caption(sub)])),Icon(Icons.chevron_right,color:muted)
  ])))));
  Widget titleBlock(String title,String sub,IconData icon)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Container(width:60,height:60,decoration:BoxDecoration(color:navy,borderRadius:BorderRadius.circular(19)),child:Icon(icon,color:gold,size:30)),const SizedBox(height:18),
    Text(title,style:const TextStyle(fontSize:28,fontWeight:FontWeight.w800,height:1.3,color:ink)),const SizedBox(height:8),Text(sub,style:const TextStyle(color:muted,fontSize:15,height:1.55)),const SizedBox(height:22)
  ]);
  Widget summaryRow(String label,String value,int to)=>Padding(padding:const EdgeInsets.only(bottom:9),child:InkWell(onTap:()=>setState(()=>step=to),child:glass(Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[caption(label),Text(value,style:const TextStyle(fontWeight:FontWeight.w700,fontSize:16))])),const Icon(Icons.edit_outlined,color:teal,size:19)]))));
  Widget screen(){
    switch(step){
      case 0:return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[titleBlock(t('لغة التطبيق','Interface language','Langue de l’interface'),t('اختر اللغة التي تريد رؤية التطبيق بها.','Choose the language for your app interface.','Choisissez la langue de votre interface.'),Icons.language_rounded),dropdown('interface',languageNames,(v){lang=v;if(!widget.l.started)teach=v;})]);
      case 1:return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[titleBlock(t('بأي لغة نعلّمك؟','Teaching language','Langue d’apprentissage'),t('هذه لغة الشرح والترجمة، ويمكن أن تختلف عن لغة التطبيق.','This is the language for explanations and translations.','C’est la langue des explications et des traductions.'),Icons.translate_rounded),dropdown('teaching',languageNames,(v)=>teach=v),const SizedBox(height:12),caption(t('المنهج الألماني الموسع بالعربية؛ الشرح الإنجليزي والفرنسي متاح حاليًا للمسار الأولي.','The extended German course is in Arabic; English and French explanations are currently available in the starter course.','Le parcours allemand étendu est en arabe ; les explications en anglais et français sont disponibles dans le parcours initial.'))]);
      case 2:return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[titleBlock(t('أي لغة تريد تعلمها؟','Which language do you want to learn?','Quelle langue souhaitez-vous apprendre ?'),t('اختر أكاديميتك. يمكنك تغييرها لاحقًا.','Pick your academy. You can switch later.','Choisissez votre académie. Vous pourrez en changer.'),Icons.public_rounded),dropdown('target',{for(final v in Learning.targets)v:targetName(v,lang)},(v)=>target=v),const SizedBox(height:12),caption(t('الألمانية: المسار الرئيسي A1–C2. الإنجليزية والفرنسية: ثلاث وحدات أولية A1 لكل لغة.','German: main A1–C2 academy. English and French: three A1 starter units each.','Allemand : académie principale A1–C2. Anglais et français : trois unités initiales A1 chacun.'))]);
      case 3:return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[titleBlock(t('ما هدفك؟','What is your goal?','Quel est votre objectif ?'),t('اختر السبب الأقرب لك.','Choose the reason that fits you.','Choisissez la raison qui vous correspond.'),Icons.flag_outlined),for(final v in Learning.purposes)choice(purposeText(lang,v),{'daily':Icons.chat_bubble_outline,'work':Icons.work_outline,'study':Icons.school_outlined,'exam':Icons.fact_check_outlined,'travel':Icons.flight_takeoff}[v]!,(){purpose=v;next();},selected:purpose==v)]);
      case 4:return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[titleBlock(t('اختر مستواك','Choose your level','Choisissez votre niveau'),t('ابدأ من المكان المناسب، لا من الصفر بالضرورة.','Start where you belong, not necessarily from scratch.','Commencez à votre niveau, pas forcément de zéro.'),Icons.insights_rounded),Wrap(spacing:8,runSpacing:8,children:[for(final v in Learning.levels)SizedBox(width:92,height:54,child:OutlinedButton(style:OutlinedButton.styleFrom(backgroundColor:v==level?mint:Colors.white),onPressed:(){level=v;next();},child:Text(v,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:18))))]),const SizedBox(height:15),choice(t('لست متأكدًا؟ اختبر مستواك','Not sure? Take a level quiz','Un doute ? Faites le test'),Icons.quiz_outlined,placement,sub:t('اختبار استرشادي قصير','Short advisory quiz','Test indicatif court'))]);
      case 5:return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[titleBlock(t('كم دقيقة يوميًا؟','Minutes per day?','Combien de minutes par jour ?'),t('اختر وقتًا يناسب يومك.','Choose a pace that fits your day.','Choisissez un rythme adapté à votre journée.'),Icons.timer_outlined),for(final v in [5,10,15,20])choice(t('$v دقائق','$v minutes','$v minutes'),Icons.schedule_rounded,(){minutes=v;next();},selected:minutes==v)]);
      case 6:return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[titleBlock(t('كيف نناديك؟','What should we call you?','Comment vous appeler ?'),t('اسمك اختياري. لا تحتاج إلى حساب.','Your name is optional. No account needed.','Votre nom est facultatif. Aucun compte nécessaire.'),Icons.person_outline_rounded),TextField(controller:name,maxLength:30,textInputAction:TextInputAction.next,onSubmitted:(_)=>next(),decoration:InputDecoration(labelText:t('الاسم (اختياري)','Name (optional)','Nom (facultatif)'),filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(18))))]);
      default:return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[titleBlock(t('رحلتك جاهزة','Your journey is ready','Votre parcours est prêt'),t('راجع اختياراتك قبل البدء.','Review your choices before starting.','Vérifiez vos choix avant de commencer.'),Icons.rocket_launch_outlined),summaryRow(t('لغة التطبيق','Interface','Interface'),languageNames[lang]!,0),summaryRow(t('لغة التدريس','Teaching language','Langue d’apprentissage'),languageNames[teach]!,1),summaryRow(t('اللغة المستهدفة','Target language','Langue cible'),targetName(target,lang),2),summaryRow(t('الهدف','Goal','Objectif'),purposeText(lang,purpose),3),if(target=='de')summaryRow(t('المستوى','Level','Niveau'),level,4),summaryRow(t('الوقت اليومي','Daily time','Temps quotidien'),t('$minutes دقائق','$minutes min','$minutes min'),5),summaryRow(t('الاسم','Name','Nom'),name.text.trim().isEmpty?t('اختياري','Optional','Facultatif'):name.text.trim(),6)]);
    }
  }
  @override Widget build(BuildContext context){
    final total=target=='de'?8:7,shown=target!='de'&&step>4?step:step+1;
    final reduced=MediaQuery.of(context).disableAnimations;
    return Directionality(textDirection:lang=='ar'?TextDirection.rtl:TextDirection.ltr,child:Scaffold(backgroundColor:cream,body:SafeArea(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:520),child:Padding(padding:const EdgeInsets.fromLTRB(20,10,20,16),child:Column(children:[
      Row(children:[IconButton(onPressed:step>0||widget.onDone==null?back:null,icon:const Icon(Icons.arrow_back_rounded),tooltip:t('رجوع','Back','Retour')),const SizedBox(width:8),Expanded(child:progress(shown/total)),const SizedBox(width:12),Text('$shown / $total',textDirection:TextDirection.ltr,style:const TextStyle(color:muted,fontWeight:FontWeight.w700))]),
      const SizedBox(height:18),
      Expanded(child:AnimatedSwitcher(duration:Duration(milliseconds:reduced?0:240),transitionBuilder:(child,animation)=>FadeTransition(opacity:animation,child:SlideTransition(position:Tween<Offset>(begin:const Offset(.035,0),end:Offset.zero).animate(animation),child:child)),child:SingleChildScrollView(key:ValueKey(step),padding:const EdgeInsets.only(bottom:12),child:screen()))),
      if(step==6)fullButton(t('متابعة','Continue','Continuer'),next,icon:Icons.arrow_forward_rounded),
      if(step==7)fullButton(t('ابدأ رحلتي','Start my journey','Commencer mon parcours'),busy?null:done,icon:Icons.arrow_forward_rounded)
    ])))))));
  }
}
class BriefPage extends StatelessWidget{
  const BriefPage({super.key,required this.l,required this.unit});final Learning l;final Unit unit;
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('قبل الدرس')),body:ListView(padding:const EdgeInsets.all(18),children:[art(unit,height:180),const SizedBox(height:13),badge(unit.level),const SizedBox(height:8),Text(unit.title,style:Theme.of(context).textTheme.headlineMedium),caption(unit.goal),const SizedBox(height:17),if(unit.grammar.isNotEmpty)...[panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('شرح القاعدة'),const SizedBox(height:8),Text(unit.grammar,style:const TextStyle(height:1.85,fontSize:14))]),color:mint),const SizedBox(height:15)],if(unit.pairs.isNotEmpty)...[heading('الأمثلة والنص المترجم'),const SizedBox(height:10),...unit.pairs.map((p)=>Padding(padding:const EdgeInsets.only(bottom:8),child:panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Expanded(child:german(p[0],size:16)),IconButton(onPressed:()=>speak(context,p[0]),icon:const Icon(Icons.volume_up_outlined,color:teal),tooltip:'استمع إلى المثال')]),const SizedBox(height:4),Text(p[1])]))))],heading('مفردات الجلسة'),const SizedBox(height:8),...unit.words.map((w)=>Padding(padding:const EdgeInsets.only(bottom:8),child:panel(Row(children:[IconButton.filledTonal(onPressed:()=>speak(context,w[0]),icon:const Icon(Icons.volume_up_outlined),tooltip:'استمع'),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[german(w[0]),caption(w[1])]))])))),if(unit.words.isNotEmpty)...[const SizedBox(height:12),OutlinedButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>SpeakingPage(unit:unit,phrases:unit.words))),icon:const Icon(Icons.mic_rounded),label:const Text('تدرّب على النطق'))],const SizedBox(height:14),caption('${unit.steps.length} تمارين · تحتاج ${unit.threshold} إجابات صحيحة لإكمال الدرس.')]),bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(16),child:fullButton(l.draft(unit)!=null?'استكمل التمارين':'ابدأ التمارين',()async{final result=await Navigator.push<bool>(context,MaterialPageRoute(builder:(_)=>ExercisePage(l:l,items:List.generate(unit.steps.length,(i)=>QuestionRef(unit,i)),unit:unit)));if(context.mounted)Navigator.pop(context,result);},icon:Icons.arrow_back_rounded))));
}
class QuestionRef{const QuestionRef(this.unit,this.index);final Unit unit;final int index;Exercise get exercise=>unit.steps[index];}
class ExercisePage extends StatefulWidget{
  const ExercisePage({super.key,required this.l,required this.items,this.unit,this.challengeKey,this.practiceOnly=false});final Learning l;final List<QuestionRef> items;final Unit? unit;final String? challengeKey;final bool practiceOnly;
  @override State<ExercisePage> createState()=>_ExercisePageState();
}
class _ExercisePageState extends State<ExercisePage>{
  int at=0,score=0;bool checked=false,right=false,finished=false,saving=false;String selected='';final order=<int>[];final journal=<Map<String,String>>[];final controller=TextEditingController();
  QuestionRef get ref=>widget.items[at];Exercise get e=>ref.exercise;
  String get answer=>e.kind=='order'?order.map((i)=>e.options[i]).join(' '):e.kind=='write'?controller.text:selected;
  bool get ready=>e.kind=='order'?order.length==e.options.length:answer.trim().isNotEmpty;
  @override void initState(){
    super.initState();
    final u=widget.unit,d=widget.unit==null?null:widget.l.draft(widget.unit!);
    if(u==null||d==null)return;
    at=d['at'] as int;score=d['score'] as int;checked=d['checked'] as bool;
    journal.addAll((d['journal'] as List).map((v)=>Map<String,String>.from(v)));
    if(checked){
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
  void checkpoint(){
    final u=widget.unit;if(u==null)return;
    widget.l.drafts[u.id]={'at':at,'score':score,'checked':checked,'order':List<int>.of(order),'journal':journal.map((v)=>Map<String,String>.of(v)).toList()};
  }
  @override void dispose(){controller.dispose();super.dispose();}
  Future<void> persist()async{try{await widget.l.save();}catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذر حفظ التقدم.')));}}
  Future<void> check() async{
    if(saving||checked||!ready)return;
    setState((){right=e.accepts(answer);checked=true;saving=true;if(right)score++;journal.add({'answer':answer,'expected':e.answer,'why':e.why,'right':right?'yes':'no'});if(!widget.practiceOnly)widget.l.record(ref.unit,ref.index,right);checkpoint();});if(right){HapticFeedback.lightImpact();}await persist();if(mounted)setState(()=>saving=false);
  }
  Future<void> next()async{
    if(!checked||saving)return;
    if(at+1==widget.items.length){setState(()=>saving=true);if(widget.unit!=null){widget.l.finish(widget.unit!,score);widget.l.drafts.remove(widget.unit!.id);}if(widget.challengeKey!=null)widget.l.finishChallenge(widget.challengeKey!,score);await persist();if(mounted)setState((){finished=true;saving=false;});return;}
    setState((){at++;checked=false;right=false;selected='';order.clear();controller.clear();saving=true;checkpoint();});await persist();if(mounted)setState(()=>saving=false);
  }
  @override Widget build(BuildContext context){
    if(finished)return result();
    final kind={'listen':'استماع','choose':'فهم واختيار','order':'ترتيب الجملة','write':'كتابة'}[e.kind]??'تدريب';
    return Scaffold(appBar:AppBar(leading:IconButton(icon:const Icon(Icons.close_rounded),onPressed:()=>Navigator.pop(context)),title:Semantics(label:'تقدم الجلسة',child:Row(children:List.generate(widget.items.length,(i)=>Expanded(child:Container(height:8,margin:const EdgeInsets.symmetric(horizontal:2),decoration:BoxDecoration(borderRadius:BorderRadius.circular(6),color:i<at||i==at&&checked?teal:i==at?const Color(0xff79c9b3):line)))))),actions:[Padding(padding:const EdgeInsetsDirectional.only(end:18),child:Text('${at+1} / ${widget.items.length}',textDirection:TextDirection.ltr))]),body:ListView(padding:const EdgeInsets.all(18),children:[
      glass(Row(children:[SizedBox(width:60,child:art(ref.unit,height:66)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[badge(widget.practiceOnly?'تدريب حر':widget.challengeKey!=null?'تحدي اليوم':widget.unit==null?'مراجعة':'${ref.unit.level} · $kind'),const SizedBox(height:5),Text(ref.unit.title,style:const TextStyle(color:ink,fontSize:17,fontWeight:FontWeight.w800)),caption(ref.unit.goal)]))]),padding:const EdgeInsets.all(10)),
      const SizedBox(height:14),Text(kind,style:const TextStyle(color:teal,fontSize:12,fontWeight:FontWeight.w800)),const SizedBox(height:4),heading(e.question),const SizedBox(height:5),caption({'listen':'استمع ثم اختر المعنى المناسب.','choose':'اختر إجابة واحدة.','order':'اضغط الكلمات بالترتيب الصحيح.','write':'اكتب إجابتك بالألمانية.'}[e.kind]??'أكمل هذا التمرين.'),
      if(e.german!=null)...[const SizedBox(height:10),panel(Column(children:[Row(children:[IconButton.filled(onPressed:()=>speak(context,e.german!),icon:const Icon(Icons.volume_up_rounded),tooltip:'استمع بالألمانية'),const SizedBox(width:9),Expanded(child:Text(e.kind=='listen'?'استمع بالألمانية':e.german!,textDirection:e.kind=='listen'?TextDirection.rtl:TextDirection.ltr))]),if(e.kind=='listen')ExpansionTile(tilePadding:EdgeInsets.zero,title:caption('أظهر النص الألماني'),children:[german(e.german!)])]),color:mint)],
      const SizedBox(height:13),if(e.kind=='order')...[
        panel(Directionality(textDirection:TextDirection.ltr,child:Wrap(spacing:7,runSpacing:7,children:order.isEmpty?[caption('رتّب الكلمات هنا')]:order.asMap().entries.map((v)=>InputChip(label:Text(e.options[v.value]),onDeleted:checked?null:()=>setState(()=>order.removeAt(v.key)))).toList()))),
        const SizedBox(height:12),Directionality(textDirection:TextDirection.ltr,child:Wrap(spacing:8,runSpacing:8,children:List.generate(e.options.length,(i)=>ActionChip(label:Text(e.options[i]),onPressed:checked||order.contains(i)?null:()=>setState(()=>order.add(i)))))),
      ]else if(e.kind=='write') TextField(controller:controller,enabled:!checked,textDirection:TextDirection.ltr,onChanged:(_)=>setState((){}),decoration:const InputDecoration(hintText:'Schreiben …',border:OutlineInputBorder(),filled:true,fillColor:Colors.white))else ...e.options.map((o)=>Padding(padding:const EdgeInsets.only(bottom:9),child:option(o))),
      if(checked)...[const SizedBox(height:9),panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[LinaPortrait(size:45,mood:right?'success':'thinking'),const SizedBox(width:8),Expanded(child:heading(right?'أحسنت!':'تعلّم من الخطأ'))]),if(!right)...[const SizedBox(height:6),Text('الصحيح: ${e.answer}')],const SizedBox(height:5),Text(e.why),
        if(!right)...[const SizedBox(height:9),TextButton.icon(onPressed:()=>showModalBottomSheet<void>(context:context,isScrollControlled:true,showDragHandle:true,builder:(_)=>LessonHelp(unit:ref.unit,exercise:e)),icon:const Icon(Icons.lightbulb_outline_rounded),label:const Text('افهم الخطأ مع لينا'))]
      ]),color:right?mint:const Color(0xffffeee4))],
    ]),bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(16),child:fullButton(checked?'متابعة':'تحقق من الإجابة',saving?null:checked?next:ready?check:null))));
  }
  Widget option(String o){final yes=o==e.answer,chosen=selected==o;final Color bg=checked&&yes?mint:checked&&chosen?const Color(0xffffe9dc):chosen?mint:Colors.white;return InkWell(onTap:checked?null:()=>setState(()=>selected=o),borderRadius:BorderRadius.circular(16),child:AnimatedContainer(duration:const Duration(milliseconds:160),padding:const EdgeInsets.symmetric(vertical:15,horizontal:13),decoration:BoxDecoration(color:bg,borderRadius:BorderRadius.circular(16),border:Border.all(color:chosen||checked&&yes?teal:line,width:chosen?1.8:1)),child:Row(children:[Icon(checked&&yes?Icons.check_circle_rounded:checked&&chosen?Icons.cancel_rounded:chosen?Icons.radio_button_checked:Icons.radio_button_unchecked,color:checked&&chosen&&!yes?coral:chosen||checked&&yes?teal:muted,size:23),const SizedBox(width:10),Expanded(child:Text(o,style:const TextStyle(fontSize:16,fontWeight:FontWeight.w600)))])));}
  Widget result(){final passed=widget.unit==null||score>=widget.unit!.threshold;return Scaffold(body:SafeArea(child:ListView(padding:const EdgeInsets.all(22),children:[const SizedBox(height:24),Center(child:LinaPortrait(size:132,mood:passed?'success':'thinking')),const SizedBox(height:18),Text(passed?'خطوة رائعة!':'حاول مجددًا',textAlign:TextAlign.center,style:Theme.of(context).textTheme.headlineMedium),const SizedBox(height:12),panel(Column(children:[Text('$score / ${widget.items.length}',textDirection:TextDirection.ltr,style:const TextStyle(fontSize:38,fontWeight:FontWeight.w800,color:teal)),progress(score/widget.items.length),const SizedBox(height:9),caption(widget.practiceOnly?'تدريب إضافي دون تغيير التقدم أو مواعيد المراجعة.':widget.challengeKey!=null?'تم تسجيل نتيجتك في تحدي اليوم.':widget.unit==null?'تم تحديث مواعيد المراجعة.':passed?'تم حفظ إكمال الدرس.':'أخطاؤك محفوظة للمراجعة.') ])),const SizedBox(height:18),heading('دفتر الجلسة'),const SizedBox(height:8),...journal.map((j)=>Padding(padding:const EdgeInsets.only(bottom:8),child:panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(j['expected']!,style:const TextStyle(fontWeight:FontWeight.bold)),caption(j['why']!),if(j['right']=='no')caption('إجابتك: ${j['answer']}')]),color:j['right']=='yes'?mint:const Color(0xffffeee4)))),const SizedBox(height:16),
      if(!widget.practiceOnly&&journal.any((j)=>j['right']=='no'))...[fullButton('تدرّب على أخطائك الآن',()async{
        final missed=<QuestionRef>[for(int i=0;i<journal.length;i++)if(journal[i]['right']=='no')widget.items[i]];
        await Navigator.push(context,MaterialPageRoute(builder:(_)=>ExercisePage(l:widget.l,items:missed,practiceOnly:true)));
      },icon:Icons.replay_rounded),const SizedBox(height:8),caption('تدريب إضافي فقط، لا يغيّر نتيجة الدرس أو موعد المراجعة.'),const SizedBox(height:8)],
      fullButton('العودة إلى المسار',()=>Navigator.pop(context,passed))])));}
}

class LessonHelp extends StatelessWidget{
  const LessonHelp({super.key,required this.unit,required this.exercise});
  final Unit unit;final Exercise exercise;
  @override Widget build(BuildContext context)=>SafeArea(child:FractionallySizedBox(heightFactor:.82,child:ListView(padding:const EdgeInsets.fromLTRB(18,0,18,20),children:[
    Row(children:[SizedBox(width:62,child:sceneArt(scenarios.first,height:66)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('لينا · شرح الدرس'),caption(unit.title)]))]),
    const SizedBox(height:12),glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('لماذا هذه الإجابة؟'),const SizedBox(height:7),Text(exercise.why,style:const TextStyle(height:1.7)),const SizedBox(height:8),Text('الصحيح: ${exercise.answer}',style:const TextStyle(fontWeight:FontWeight.w700,color:teal))]),color:mint),
    if(unit.grammar.isNotEmpty)...[const SizedBox(height:10),glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('تذكّر القاعدة'),const SizedBox(height:8),Text(unit.grammar,style:const TextStyle(height:1.7))]))],
    if(unit.pairs.isNotEmpty)...[const SizedBox(height:12),heading('أمثلة من نفس الدرس'),const SizedBox(height:7),for(final p in unit.pairs.take(4))Padding(padding:const EdgeInsets.only(bottom:8),child:glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Expanded(child:german(p[0],size:15)),IconButton(onPressed:()=>speak(context,p[0]),icon:const Icon(Icons.volume_up_outlined,color:teal),tooltip:'استمع للمثال')]),Text(p[1])])) )],
    const SizedBox(height:8),caption('الشرح مستخرج من المادة التعليمية لهذا الدرس، وليس ردًا مولّدًا بالذكاء الاصطناعي.'),const SizedBox(height:12),fullButton('فهمت، عُد للتمرين',()=>Navigator.pop(context))
  ])));
}

class PrivacyPage extends StatelessWidget{
  const PrivacyPage({super.key});
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('الخصوصية وبياناتك')),body:ListView(padding:const EdgeInsets.all(18),children:[
    heading('خطوة · الخصوصية'),const SizedBox(height:8),
    for(final item in const [
      ['بيانات التعلم','يخزّن التطبيق الاسم الذي تختاره ومستواك وإجاباتك ونتائجك ومفضلتك ومسوداتك محليًا. لا يتطلب إنشاء حساب أو تسجيل الدخول.'],
      ['الصوت والميكروفون','الميكروفون اختياري للتدريب على الكلام فقط. تستخدم خطوة خدمة التعرّف على الكلام في نظام جهازك، التي قد تعالج الصوت عبر مزودها على الإنترنت. لا يخزن التطبيق ملفات تسجيل صوتي. وقد تعتمد قراءة النص الألماني أيضًا على خدمة النطق المثبتة.'],
      ['نسخ بياناتك','يمكنك نسخ رمز تقدمك من الملف الشخصي واستعادته في إصدار متوافق. الرمز غير مشفر؛ لا تشاركه مع أشخاص غير موثوقين. وقد تحتفظ أنظمة النسخ الاحتياطي في جهازك ببيانات حسب إعداداتها.'],
      ['التحكم والحذف','يمكنك تعطيل إذن الميكروفون من إعدادات Android. لحذف بيانات التطبيق المحلية استخدم إعدادات التطبيق في Android ثم مسح البيانات. صدّر تقدمك قبل ذلك إذا أردت الاحتفاظ به.'],
      ['الخدمات','لا توجد في هذا الإصدار حسابات سحابية أو إعلانات أو اشتراكات أو مدرّبة ذكاء اصطناعي متصلة بخادم خاص بخطوة.']
    ])Padding(padding:const EdgeInsets.only(bottom:10),child:glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading(item[0]),const SizedBox(height:6),Text(item[1],style:const TextStyle(height:1.7))]))),
    caption('هذه المعلومات تصف وظائف التطبيق الحالية. أي خدمات مستقبلية تحتاج تحديث الإفصاح قبل تفعيلها.')
  ]));
}
