part of 'main.dart';

const bg=Color(0xfffcfaf7), surface=Color(0xfff1eeea), accent=Color(0xff5639b5),
  subdued=Color(0xff625b70), ink=Color(0xff241d35), rust=Color(0xffa52e24),
  marker=Color(0xffb8502a), ruleColor=Color(0xffd9d3df), tint=Color(0xffeee9fb),
  positive=Color(0xff00624e);

// Measured from the date of an actual recall. Opening a page never earns credit.
class Recall {
  const Recall(this.due,this.strength,this.solo);
  final int due,strength;
  final bool solo;
  static const intervals=[1,3,7,14,30];
  static int day(DateTime local)=>DateTime.utc(local.year,local.month,local.day).difference(DateTime.utc(2020)).inDays;
  Recall next(int today,bool unaided){
    if(today<due&&unaided)return this;
    final n=unaided?(strength+1).clamp(0,intervals.length-1).toInt():0;
    return Recall(today+intervals[n],n,unaided);
  }
}
extension StudyHistory on Progress {
  bool get large=>prefs.getBool('read.large')??false;
  bool get simple=>prefs.getBool('read.simple')??false;
  bool get slow=>prefs.getBool('read.slow')??false;
  String _story(String id)=>'adult.berlin.v1.$id';
  int get currentDay=>Recall.day(DateTime.now());
  Recall? recall(Scene s){
    final raw=prefs.getStringList(_story(s.id));
    if(raw==null||raw.length!=3)return null;
    final due=int.tryParse(raw[0]),box=int.tryParse(raw[1]);
    if(due==null||box==null||box<0||box>=Recall.intervals.length)return null;
    return Recall(due,box,raw[2]=='1');
  }
  List<Scene> dueToday(String level)=>season(level).where((s)=>(recall(s)?.due??(currentDay+1))<=currentDay).toList()
      ..sort((a,b)=>recall(a)!.due.compareTo(recall(b)!.due));
  Scene initialScene(String level){
    final list=season(level);
    final current=prefs.getString('scene.$level');
    final last=list.where((s)=>s.id==current).firstOrNull;
    if(last!=null&&(phaseOf(last)>0||recall(last)==null))return last;
    return list.where((s)=>recall(s)==null).firstOrNull??last??list.first;
  }
  int phaseOf(Scene s)=>(prefs.getInt('phase.${s.id}')??0).clamp(0,2).toInt();
  bool hadHelp(Scene s)=>prefs.getBool('help.${s.id}')??false;
}
class AdultApp extends StatelessWidget{
  const AdultApp({super.key,required this.store});
  final Progress store;
  @override Widget build(BuildContext context)=>ListenableBuilder(listenable:store,builder:(context,_)=>MaterialApp(
    debugShowCheckedModeBanner:false, locale:const Locale('ar'),
    supportedLocales:const [Locale('ar')],localizationsDelegates:GlobalMaterialLocalizations.delegates,
    title:'خطوة',theme:readingTheme(),
    builder:(context,child){
      final media=MediaQuery.of(context);
      final scale=store.large?TextScaler.linear(media.textScaler.scale(16)/16*1.2):media.textScaler;
      return MediaQuery(data:media.copyWith(textScaler:scale),child:ColoredBox(color:bg,child:Center(
        child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:700),child:child))));
    },home:Home(store:store)));
}
ThemeData readingTheme()=>ThemeData(
  useMaterial3:true,scaffoldBackgroundColor:bg,
  colorScheme:const ColorScheme.light(primary:accent,onPrimary:Colors.white,surface:bg,
    onSurface:ink,onSurfaceVariant:subdued,primaryContainer:tint,secondary:accent,secondaryContainer:tint,
    onSecondaryContainer:accent,error:rust,outline:ruleColor),
  fontFamily:'NotoSansArabic',fontFamilyFallback:const ['NotoSans'],
  textTheme:const TextTheme(bodyMedium:TextStyle(color:ink,fontSize:16,height:1.72),
    bodyLarge:TextStyle(color:ink,fontSize:17,height:1.65),
    titleMedium:TextStyle(color:ink,fontSize:17,height:1.5,fontWeight:FontWeight.bold)),
  iconTheme:const IconThemeData(color:ink),
  dividerTheme:const DividerThemeData(color:ruleColor,thickness:1,space:1),
  appBarTheme:const AppBarTheme(backgroundColor:bg,foregroundColor:ink,elevation:0,scrolledUnderElevation:0,
    systemOverlayStyle:SystemUiOverlayStyle.dark,
    titleTextStyle:TextStyle(fontFamily:'NotoSansArabic',fontFamilyFallback:['NotoSans'],fontSize:18,fontWeight:FontWeight.bold,color:ink)),
  progressIndicatorTheme:const ProgressIndicatorThemeData(color:accent,linearTrackColor:ruleColor,linearMinHeight:3),
  filledButtonTheme:FilledButtonThemeData(style:FilledButton.styleFrom(backgroundColor:accent,foregroundColor:Colors.white,
     disabledBackgroundColor:surface,disabledForegroundColor:subdued,
     minimumSize:const Size.fromHeight(54),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(12)),
     textStyle:const TextStyle(fontFamily:'NotoSansArabic',fontFamilyFallback:['NotoSans'],fontSize:16,fontWeight:FontWeight.bold))),
  outlinedButtonTheme:OutlinedButtonThemeData(style:OutlinedButton.styleFrom(foregroundColor:accent,
    minimumSize:const Size(48,50),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(10)),
    side:const BorderSide(color:ruleColor),textStyle:const TextStyle(fontFamily:'NotoSansArabic',fontFamilyFallback:['NotoSans'],fontSize:15,fontWeight:FontWeight.bold))),
  textButtonTheme:TextButtonThemeData(style:TextButton.styleFrom(foregroundColor:accent,minimumSize:const Size(48,48),
    textStyle:const TextStyle(fontFamily:'NotoSansArabic',fontFamilyFallback:['NotoSans'],fontWeight:FontWeight.bold,fontSize:15))),
  inputDecorationTheme:InputDecorationTheme(filled:true,fillColor:Colors.white,
    border:OutlineInputBorder(borderRadius:BorderRadius.circular(10))),
);
bool hasArabic(String s)=>RegExp(r'[\u0600-\u06ff]').hasMatch(s);
Widget over(String s)=>Text(s,textDirection:hasArabic(s)?TextDirection.rtl:TextDirection.ltr,
 style:TextStyle(fontFamily:hasArabic(s)?'NotoSansArabic':'NotoSans',fontSize:13,letterSpacing:hasArabic(s)?0:.8,color:accent,fontWeight:FontWeight.w700));
Widget title(String s,{double size=26})=>Text(s,style:TextStyle(color:ink,fontWeight:FontWeight.w700,fontSize:size,height:1.5));
Widget small(String s)=>Text(s,textDirection:hasArabic(s)?TextDirection.rtl:TextDirection.ltr,style:const TextStyle(fontSize:14,color:subdued,height:1.65));
Widget de(String s,{double size=21})=>Text(s,textDirection:hasArabic(s)?TextDirection.rtl:TextDirection.ltr,textAlign:TextAlign.start,
  style:TextStyle(fontFamily:hasArabic(s)?'NotoSansArabic':'NotoSans',fontSize:size,color:ink,height:1.5,fontWeight:FontWeight.w600));
Widget gap([double h=16])=>SizedBox(height:h);
Widget block(Widget child,{Color color=surface})=>Container(width:double.infinity,padding:const EdgeInsets.all(16),
  decoration:BoxDecoration(color:color,borderRadius:BorderRadius.circular(8)),child:child);
void pushPage(BuildContext context,Widget page)=>Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>page));

class SourceLink extends StatelessWidget{
  const SourceLink(this.source,{super.key});
  final ReadingSource source;
  Future<void> open(BuildContext context)async{
    try{if(await launchUrl(Uri.parse(source.url),mode:LaunchMode.externalApplication))return;}catch(_){}
    if(context.mounted)showDialog<void>(context:context,builder:(c)=>AlertDialog(title:const Text('انسخ رابط المرجع'),
      content:SelectableText(source.url,textDirection:TextDirection.ltr),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('تم'))]));
  }
  @override Widget build(BuildContext context)=>ListTile(contentPadding:EdgeInsets.zero,
    title:Text(source.title,textDirection:TextDirection.ltr,style:const TextStyle(fontFamily:'NotoSans',color:accent,fontWeight:FontWeight.bold,fontSize:15)),
    subtitle:small(source.use),trailing:const Icon(Icons.open_in_new,size:20,color:accent),onTap:()=>open(context));
}
class SourcesPage extends StatelessWidget{
  const SourcesPage({super.key});
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('كيف أُعدّت الدروس؟')),
    body:ListView(padding:const EdgeInsets.all(22),children:[
       title('من أين جاءت الأمثلة؟'),gap(8),
       const Text('كتبنا حوارات برلين وتمارينها لتطبيق خطوة. يفتح كل مشهد مرجعًا لنقطته اللغوية. المستويات تقديرات تدريبية، ولا تمنح هذه التمارين شهادة.'),
       gap(20),over('المفردات والقواعد'),
       for(final s in [wordList,shoppingGrammar,timeGrammar,cafeGrammar,trainGrammar,orderGrammar,endGrammar,potentialGrammar,reportGrammar,contrastGrammar])...[SourceLink(s),const Divider()],
       gap(24),over('بناء الدرس والمراجعة'),const SourceLink(storyMethod),const SourceLink(reviewMethod),
       gap(),small('الأرشيف دروس إضافية مستقلة. تحتاج بقية مواد المنهج إلى تدقيق تربوي منفصل قبل النشر التجاري.'),
    ]));
}
class ReaderOptions extends StatelessWidget {
  const ReaderOptions({super.key,required this.store});
  final Progress store;
  @override Widget build(BuildContext context)=>SafeArea(child:ListenableBuilder(listenable:store,builder:(context,_)=>SingleChildScrollView(
    padding:const EdgeInsets.fromLTRB(20,16,20,24),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      title('اضبط القراءة',size:23),gap(8),
      for(final option in [('large','تكبير النص',store.large),('simple','القراءة بلا رسومات',store.simple),('slow','إبطاء النطق الألماني في القصة',store.slow)])
        SwitchListTile(contentPadding:EdgeInsets.zero,title:Text(option.$2),value:option.$3,onChanged:(v)=>store.setReading(option.$1,v)),
      gap(),FilledButton(onPressed:()=>Navigator.pop(context),child:const Text('تم')),
    ]))));
}
void readerSettings(BuildContext context,Progress store)=>showModalBottomSheet<void>(context:context,showDragHandle:true,isScrollControlled:true,
  builder:(_)=>ReaderOptions(store:store));

const shoppingGrammar=ReadingSource('IDS grammis · Indefiniter Artikel','أداة التنكير وتصريفها مع المذكر والمؤنث والمحايد في الفصل الثالث.','https://grammis.ids-mannheim.de/systematische-grammatik/372');
