import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'learning.dart';
part 'practice.dart';
part 'review.dart';
part 'setup.dart';
part 'library.dart';
part 'listening.dart';
part 'illustrated_video.dart';
part 'reference_art.dart';
part 'reference_ui.dart';
part 'speaking.dart';
part 'voice_replay.dart';
part 'daily_life.dart';
part 'lesson.dart';

const ink=Color(0xff132e45), teal=Color(0xff007b66), cream=Color(0xfff5f8fc), mint=Color(0xffe0f4ed), line=Color(0xffdce7e0), muted=Color(0xff536c6b), gold=Color(0xfff9d48d), navy=Color(0xff183f4a);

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
    builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor:Colors.transparent, statusBarIconBrightness:Brightness.dark,
        systemNavigationBarColor:Colors.white,systemNavigationBarIconBrightness:Brightness.dark),
      child:child!),
    supportedLocales:const [Locale('ar'),Locale('en')],
    localizationsDelegates:GlobalMaterialLocalizations.delegates,
    theme:ThemeData(useMaterial3:true,colorScheme:ColorScheme.fromSeed(seedColor:teal,surface:cream),scaffoldBackgroundColor:cream,fontFamily:'NotoSansArabic',fontFamilyFallback:const ['NotoSans'],
      appBarTheme: const AppBarTheme(
        backgroundColor:cream,foregroundColor:ink,
        systemOverlayStyle:SystemUiOverlayStyle(statusBarColor:Colors.transparent,
          statusBarIconBrightness:Brightness.dark,statusBarBrightness:Brightness.light)),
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
Future<void> speak(BuildContext context,String text,{bool slow=false}) async {
  try{
    final tts=FlutterTts();final ready=await tts.isLanguageAvailable('de-DE');
    if(ready!=true&&ready!=1){throw StateError('German voice unavailable');}
    await tts.setLanguage('de-DE');await tts.setSpeechRate(slow ? .29 : .43);await tts.speak(text);
  }catch(_){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('الصوت الألماني غير متاح. فعّله من إعدادات النطق في جهازك.')));}
}
class Shell extends StatefulWidget{
  const Shell({super.key,required this.learning});final Learning learning;
  @override State<Shell> createState()=>_ShellState();
}
class _ShellState extends State<Shell>{
  int tab=0;bool welcomed=false;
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
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>BriefPage(l:l,unit:unit)));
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
    if(!l.started){if(!welcomed)return WelcomePage(onStart:()=>setState(()=>welcomed=true));return SetupPage(l:l,onDone:()=>setState((){}),onBack:()=>setState(()=>welcomed=false));}
    return Scaffold(
      body:SafeArea(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:600),child:ListView(key:ValueKey(tab),padding:const EdgeInsets.fromLTRB(18,16,18,22),children: switch(tab){0=>home(),1=>path(),2=>reviews(),3=>conversations(),_=>profile()})))),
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
  void library([String? band]) => openExtra(StudioLibrary(l: l, initialLevel: band ?? l.level));

  List<Widget> home() {
    final u = l.next;
    final band = l.forLevel(l.level);
    final done = band.where((v) => l.completed.containsKey(v.id)).length;
    final goalMet = l.today >= l.goal;
    final draft = l.draft(u);
    final due = l.due().length + l.wordsDue().length;
    final pending = l.activeChallenge(l.challengeKey());
    return [
      Row(children: [
        brandLogo(size: 42), const SizedBox(width: 10),
        Expanded(child: Text(l.name.isEmpty ? 'أهلًا بك' : 'أهلًا ${l.name}',
          maxLines: 1, overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: ink))),
        TextButton.icon(onPressed: () => library(), icon: const Icon(Icons.local_library_outlined),
          label: const Text('المكتبة')),
      ]),
      const SizedBox(height: 8),
      Row(children: [
        Icon(goalMet ? Icons.check_circle : Icons.track_changes_rounded, color: teal, size: 20),
        const SizedBox(width: 6),
        Expanded(child: Text(goalMet ? 'أكملت هدف اليوم' : l.today==0 ? 'هدف اليوم · ${goalLabels[l.goal-1]}' : 'هدف اليوم  ${l.today} من ${l.goal}',
          style: const TextStyle(fontSize: 13, color: ink, fontWeight: FontWeight.w700))),
        const Icon(Icons.local_fire_department_rounded, color: Color(0xffdd842b), size: 21),
        const SizedBox(width: 4),
        Text(l.streak == 0 ? 'ابدأ اليوم' : l.streak==1?'يوم واحد':l.streak==2?'يومان متتاليان':l.streak>10?'${l.streak} يومًا':'${l.streak} أيام متتالية',
          style: const TextStyle(fontSize: 12, color: muted)),
      ]),
      const SizedBox(height: 13),
      Container(clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(23),
          border: Border.all(color: line)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          AspectRatio(aspectRatio:2.19,child:Image.asset(u.image,fit:BoxFit.cover,alignment:const Alignment(0,-.42))),
          Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 14), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(draft != null ? 'تابع الدرس' : done == band.length ? 'مراجعة المستوى' : 'خطوتك اليوم',
                  style: const TextStyle(color: teal, fontSize: 12, fontWeight: FontWeight.w700))),
                badge(l.level),
              ]),
              const SizedBox(height: 4),
              Text(u.title, style: const TextStyle(fontSize: 22, color: ink, height: 1.45, fontWeight: FontWeight.w800)),
              caption(draft == null ? u.goal : 'التمرين ${(draft["at"] as int) + 1} من ${u.steps.length}'),
              const SizedBox(height: 12),
              fullButton(draft != null ? 'تابع من حيث توقفت' : l.completed.containsKey(u.id) ? 'أعد التدريب' : 'ابدأ التعلم',
                () => draft != null ? resume(u) : open(u), icon: Icons.arrow_forward_rounded),
            ])),
        ])),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(child: heading('تدرّب مع لينا')),
        TextButton(onPressed: () => setState(() => tab = 1), child: const Text('كل الدروس')),
      ]),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: shortcut(Icons.forum_rounded, 'محادثة', mint, teal,
          () => openScenario(scenarioFor(u) ?? scenarios.first))),
        const SizedBox(width: 8),
        Expanded(child: shortcut(Icons.bolt_rounded, pending==null?'تحدي اليوم':'تابع التحدّي', const Color(0xffffedcd), const Color(0xff9b610c),
          () => openExtra(DailyHub(l: l)), done: l.challenges.containsKey(l.challengeKey()))),
        const SizedBox(width: 8),
        Expanded(child: shortcut(Icons.map_rounded, 'دليل الحياة', const Color(0xffe1eaf8), const Color(0xff375e93),
          () => openExtra(LifeGuide(l: l)))),
      ]),
      if (due > 0) ...[
        const SizedBox(height: 16),
        ListTile(tileColor: mint, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          leading: const Icon(Icons.refresh, color: teal), title: const Text('مراجعة اليوم'),
          subtitle: Text('${l.due().length} تمارين · ${l.wordsDue().length} بطاقات'),
          trailing: const Icon(Icons.chevron_left), onTap: () => setState(() => tab = 2)),
      ],
      const SizedBox(height: 14),
      InkWell(onTap: () => setState(() => tab = 1), borderRadius: BorderRadius.circular(20),
        child: panel(Column(children: [
          Row(children: [Expanded(child: heading('تقدّمك في ${l.level}')), caption('$done من ${band.length}')]),
          const SizedBox(height: 10), progress(done / band.length),
        ]))),
    ];
  }

  Widget shortcut(IconData icon,String label,Color bg,Color color,VoidCallback tap,{bool done=false}) =>
    Semantics(button:true, child:InkWell(onTap:tap, borderRadius:BorderRadius.circular(17), child:Column(children:[
      Container(height:55,width:double.infinity,decoration:BoxDecoration(color:bg,borderRadius:BorderRadius.circular(17)),
        child:Stack(alignment:Alignment.center,children:[Icon(icon,color:color,size:27),
          if(done)const Positioned(top:6,right:6,child:Icon(Icons.check_circle,color:teal,size:15))])),
      const SizedBox(height:6),Text(label,textAlign:TextAlign.center,style:const TextStyle(color:ink,fontSize:12,fontWeight:FontWeight.w700))
    ])));

  List<Widget> path() {
    final band = browseLevel ?? l.level;
    final all = l.forLevel(band);
    final done = all.where((u) => l.completed.containsKey(u.id)).length;
    final query = search.text.trim().toLowerCase();
    final visible = all.where((u) => [u.title, u.subtitle, ...u.words.expand((x) => x)]
        .join(' ').toLowerCase().contains(query)).toList();
    return [
      Row(children: [
        Expanded(child: heading('مسارك التعليمي')),
        LevelMenu(value: band, onPick: (v) => setState(() {browseLevel = v; search.clear();})),
      ]),
      const SizedBox(height: 7),
      Row(children: [
        Text('$band · ${(100 * done / all.length).round()}%', textDirection: TextDirection.ltr,
          style: const TextStyle(color: ink, fontWeight: FontWeight.bold)),
        const SizedBox(width: 12), Expanded(child: progress(done / all.length)),
      ]),
      const SizedBox(height: 6),
      Row(children: [
        Expanded(child: caption('$done من أصل ${all.length} درسًا')),
        TextButton.icon(onPressed: () => library(band), icon: const Icon(Icons.auto_stories_outlined, size: 19),
          label: const Text('القراءة')),
        IconButton(tooltip: searching ? 'أغلق البحث' : 'ابحث في الدروس',
          onPressed: () => setState(() {searching = !searching; search.clear();}),
          icon: Icon(searching ? Icons.close : Icons.search)),
      ]),
      if (searching) TextField(controller: search, onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(hintText: 'ابحث عن درس أو مفردة', border: OutlineInputBorder())),
      if (visible.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Text('لم نجد درسًا مطابقًا. جرّب كلمة أخرى.')),
      LessonRoad(units: visible, learning: l, onOpen: open),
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
      title('تحدّث بالألمانية','استمع للسؤال، اختر ردّك ثم جرّب قوله بصوتك.'),
      const SizedBox(height:18),
      IntrinsicHeight(child:Row(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        talkTool(Icons.headphones_rounded,'استمع لحوار','تسجيلات مع ترجمة',
          mint,teal,()=>openExtra(const ListeningLibrary())),
        const SizedBox(width:10),
        talkTool(Icons.mic_rounded,'مختبر النطق','بالصوت أو الكتابة',
          const Color(0xffe2edfb),const Color(0xff294f82),()=>openExtra(
            SpeakingPage(unit:l.byId('cafe')??l.next,phrases:const [
              ['Ich möchte einen Kaffee, bitte.','أود قهوة من فضلك.'],
              ['Ein Glas Wasser, bitte.','كأس ماء من فضلك.'],
              ['Die Rechnung, bitte.','الحساب من فضلك.'],
            ]))),
      ])),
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

  Widget talkTool(IconData icon,String name,String hint,Color background,Color foreground,VoidCallback tap) =>
    Expanded(child:Material(color:background,borderRadius:BorderRadius.circular(19),
      child:InkWell(onTap:tap,borderRadius:BorderRadius.circular(19),
        child:Padding(padding:const EdgeInsets.symmetric(horizontal:10,vertical:14),
          child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
            Icon(icon,size:29,color:foreground),
            const SizedBox(height:8),
            Text(name,textAlign:TextAlign.center,style:TextStyle(fontWeight:FontWeight.w800,fontSize:16,color:foreground)),
            const SizedBox(height:2),Text(hint,textAlign:TextAlign.center,
              style:const TextStyle(fontSize:12,color:ink)),
          ])))));

  Widget sceneTile(Scenario scene) {
    final resume=l.dialogueDrafts.containsKey(scene.id);
    final best=l.conversations[scene.id];
    return Padding(padding:const EdgeInsets.only(bottom:11),child:Material(
      color:Colors.white,shape:RoundedRectangleBorder(side:BorderSide(color:resume?teal:line),
        borderRadius:BorderRadius.circular(20)),
      child:InkWell(onTap:()=>openScenario(scene),borderRadius:BorderRadius.circular(20),
        child:Padding(padding:const EdgeInsets.all(10),child:Row(children:[
          SizedBox(width:76,child:sceneArt(scene,height:82,thumbnail:true)),
          const SizedBox(width:12),
          Expanded(child: Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(scene.title,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:16,height:1.45,color:ink)),
            const SizedBox(height:5),
            Text('${scene.level}  ·  ${scene.turns.length} أدوار',style:const TextStyle(fontSize:12,color:muted)),
            if(resume||best!=null) Text(resume?'تابع المحادثة':'أفضل نتيجة  $best / ${scene.turns.length}',
              style:const TextStyle(fontWeight:FontWeight.w700,fontSize:12,color:teal)),
          ])),
          const SizedBox(width:7),
          const CircleAvatar(radius:16,backgroundColor:mint,child:Icon(Icons.play_arrow_rounded,color:teal,size:21)),
        ])))));
  }

  List<Widget> reviews()=>[
    ReviewHome(learning:l, questions:review, words:openWords,
      notebook:()=>openExtra(ErrorNotebook(l:l)),
      learn:()=>l.draft(l.next)==null?open(l.next):resume(l.next),
      guide:()=>openExtra(LifeGuide(l:l))),
  ];
  List<Widget> profile(){
    final all=l.forLevel(l.level),done=all.where((u)=>l.completed.containsKey(u.id)).length,points=l.completed.values.fold<int>(0,(n,v)=>n+v*10)+l.conversations.values.fold<int>(0,(n,v)=>n+v*5);
    final weekly=List.generate(7,(i){final now=DateTime.now(),d=DateTime(now.year,now.month,now.day+i-6),n=l.lessonsOn(d);return Expanded(child:Column(children:[caption(['','ن','ث','ر','خ','ج','س','ح'][d.weekday]),const SizedBox(height:5),CircleAvatar(radius:14,backgroundColor:n>0?teal:line,child:Text(n>0?'$n':'–',style:TextStyle(color:n>0?Colors.white:muted,fontSize:11)))]));});
    return [
      Row(children:[Expanded(child:Text('ملفي',style:Theme.of(context).textTheme.headlineMedium)),IconButton(onPressed:setup,tooltip:'الإعدادات',icon:const Icon(Icons.settings_outlined))]),
      const SizedBox(height:12),
      Container(padding:const EdgeInsets.all(17),
        decoration:BoxDecoration(borderRadius:BorderRadius.circular(22),
          gradient:const LinearGradient(begin:Alignment.topRight,end:Alignment.bottomLeft,
            colors:[Color(0xff105551),Color(0xff143648)])),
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
      const SizedBox(height:16),heading('إنجازاتي'),const SizedBox(height:10),panel(Row(children:[trophyTile('أول درس',Icons.star_rounded,l.lessonCount > 0),trophyTile('3 أيام',Icons.local_fire_department_rounded,l.streak>=3),trophyTile('أول محادثة',Icons.forum_rounded,l.conversations.isNotEmpty)])),
      const SizedBox(height:16),panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('آخر سبعة أيام'),const SizedBox(height:12),Row(children:weekly)])),
      const SizedBox(height:12),caption('تكسب 10 نقاط لكل إجابة صحيحة في أفضل محاولة لوحدة مكتملة، و5 نقاط لكل ردّ صحيح في أفضل محاولة للمحادثة.'),const SizedBox(height:8),
      caption('بياناتك محفوظة على هذا الجهاز. الإصدار التجريبي لا يتضمن حسابًا سحابيًا.')
    ];
  }
  Widget profileMetric(IconData icon,String number,String label,Color color)=>panel(Column(children:[Icon(icon,color:color,size:26),const SizedBox(height:4),FittedBox(fit:BoxFit.scaleDown,child:Text(number,textDirection:TextDirection.ltr,style:const TextStyle(color:ink,fontSize:23,fontWeight:FontWeight.w800))),Text(label,textAlign:TextAlign.center,style:const TextStyle(color:muted,fontSize:10))]),padding:const EdgeInsets.symmetric(horizontal:5,vertical:12));

}
class QuestionRef{const QuestionRef(this.unit,this.index);final Unit unit;final int index;Exercise get exercise=>unit.steps[index];}
class ExercisePage extends StatefulWidget{
  const ExercisePage({super.key,required this.l,required this.items,this.unit,this.challengeKey});final Learning l;final List<QuestionRef> items;final Unit? unit;final String? challengeKey;
  @override State<ExercisePage> createState()=>_ExercisePageState();
}
class _ExercisePageState extends State<ExercisePage>{
  final feedbackKey=GlobalKey();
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
  @override void dispose(){controller.dispose();super.dispose();}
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
    setState((){right=e.accepts(answer);checked=true;saving=true;if(right)score++;journal.add({'answer':answer,'expected':e.solution??e.answer,'why':e.usage==null?e.why:'${e.usage}\n${e.why}','right':right?'yes':'no'});widget.l.record(ref.unit,ref.index,right,answer:answer);checkpoint();});revealFeedback();if(right){HapticFeedback.lightImpact();}await persist();if(mounted)setState(()=>saving=false);
  }
  Future<void> next()async{
    if(!checked||saving)return;
    if(at+1==widget.items.length){setState(()=>saving=true);if(widget.unit!=null){widget.l.finish(widget.unit!,score);widget.l.drafts.remove(widget.unit!.id);}if(widget.challengeKey!=null)widget.l.finishChallenge(widget.challengeKey!,score);await persist();if(mounted)setState((){finished=true;saving=false;});return;}
    setState((){at++;hint=false;checked=false;right=false;selected='';order.clear();controller.clear();saving=true;checkpoint();});await persist();if(mounted)setState(()=>saving=false);
  }
  @override Widget build(BuildContext context){
    if(finished)return result();
    final kind={'listen':'استماع','choose':'فهم واختيار','order':'ترتيب الجملة','write':'كتابة'}[e.kind]??'تدريب';
    return Scaffold(appBar:AppBar(leading:IconButton(icon:const Icon(Icons.close_rounded),onPressed:()=>Navigator.pop(context)),title:progress((at+(checked?1:0))/widget.items.length),actions:[Padding(padding:const EdgeInsetsDirectional.only(end:18),child:Text('${at+1} / ${widget.items.length}',textDirection:TextDirection.ltr))]),body:SingleChildScrollView(key:ValueKey(at),padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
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
      ]else if(e.kind=='write') TextField(controller:controller,autocorrect:false,enableSuggestions:false,enabled:!checked,textDirection:TextDirection.ltr,onChanged:(_)=>setState((){}),decoration:const InputDecoration(hintText:'Schreiben …',border:OutlineInputBorder(),filled:true,fillColor:Colors.white))else ...e.options.map((o)=>Padding(padding:const EdgeInsets.only(bottom:9),child:option(o))),
      if(checked)...[
        const SizedBox(height:9),KeyedSubtree(key:feedbackKey,
          child:panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Row(children:[
              Icon(right?Icons.check_circle:Icons.info_outline,color:right?teal:Colors.brown),
              const SizedBox(width:8),Expanded(child:heading(right?'أحسنت!':'تعلّم من الخطأ')),
              if(e.solution!=null) IconButton(tooltip:'استمع إلى الجملة كاملة',
                onPressed:()=>speak(context,e.solution!),icon:const Icon(Icons.volume_up_rounded,color:teal)),
            ]),
            if(!right)...[const SizedBox(height:6),Text('الصحيح: ${e.answer}')],
            if(right&&e.kind=='write'&&answer.trim()!=e.answer)Text('الكتابة القياسية «${e.answer}»'),
            if(right&&e.kind=='order'&&answer!=e.answer)Text('ترتيب آخر صحيح «${e.answer}»'),
            if(e.usage!=null)usageExample(context,e.usage!),
            const SizedBox(height:5),Text(e.why,style:const TextStyle(height:1.65)),
          ]),color:right?mint:const Color(0xffffeee4))),
      ],
    ])),bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(16),child:fullButton(checked?'متابعة':'تحقق من الإجابة',saving?null:checked?next:ready?check:null))));
  }
  Widget option(String o){final yes=o==e.answer,chosen=selected==o;final Color bg=checked&&yes?mint:checked&&chosen?const Color(0xffffe9dc):chosen?mint:Colors.white;return InkWell(onTap:checked?null:()=>setState(()=>selected=o),borderRadius:BorderRadius.circular(16),child:Container(padding:const EdgeInsets.symmetric(vertical:15,horizontal:13),decoration:BoxDecoration(color:bg,borderRadius:BorderRadius.circular(16),border:Border.all(color:chosen||checked&&yes?teal:line,width:chosen?1.8:1)),child:Row(children:[Icon(chosen?Icons.radio_button_checked:Icons.radio_button_unchecked,color:chosen?teal:muted,size:21),const SizedBox(width:10),Expanded(child:RegExp(r'[ء-ي]').hasMatch(o)?Text(o,style:const TextStyle(fontSize:16,fontWeight:FontWeight.w600)):german(o,size:16))])));}
  Widget result(){
    final passed=widget.unit==null?score==widget.items.length:score>=widget.unit!.threshold;
    final title=widget.challengeKey!=null?'نتيجة التحدّي':passed?'خطوة رائعة!':widget.unit==null?'انتهت المراجعة':'حاول مجددًا';
    final returnText=widget.challengeKey!=null?'العودة إلى التحدّي':widget.unit==null?'العودة للمراجعة':'العودة إلى المسار';
    return Scaffold(body:SafeArea(child:ListView(padding:const EdgeInsets.all(22),children:[const SizedBox(height:24),CircleAvatar(radius:55,backgroundColor:passed?mint:gold,child:Icon(passed?Icons.emoji_events_rounded:Icons.refresh_rounded,color:teal,size:55)),const SizedBox(height:18),Text(title,textAlign:TextAlign.center,style:Theme.of(context).textTheme.headlineMedium),const SizedBox(height:12),panel(Column(children:[Text('$score / ${widget.items.length}',textDirection:TextDirection.ltr,style:const TextStyle(fontSize:38,fontWeight:FontWeight.w800,color:teal)),progress(score/widget.items.length),const SizedBox(height:9),caption(saveFailed?'لم تُحفظ النتيجة على الجهاز.':widget.challengeKey!=null?'تم تسجيل نتيجتك في تحدي اليوم.':widget.unit==null?'تم تحديث مواعيد المراجعة.':passed?'تم حفظ إكمال الدرس.':'أخطاؤك محفوظة للمراجعة.') ])),const SizedBox(height:18),if(saveFailed)...[
      fullButton('أعد محاولة الحفظ',saving?null:retrySave),
      const SizedBox(height:14),
    ],heading('دفتر الجلسة'),const SizedBox(height:8),...journal.map((j)=>Padding(padding:const EdgeInsets.only(bottom:8),child:panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(j['expected']!,style:const TextStyle(fontWeight:FontWeight.bold)),caption(j['why']!),if(j['right']=='no')caption('إجابتك: ${j['answer']}')]),color:j['right']=='yes'?mint:const Color(0xffffeee4)))),const SizedBox(height:16),fullButton(returnText,()=>Navigator.pop(context))])));}
}
