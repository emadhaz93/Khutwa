part of 'main.dart';

class MediaEpisode{
  const MediaEpisode(this.title,this.level,this.lines,this.questions);
  final String title,level;final List<List<String>> lines;final List<BrainQuestion> questions;
}
const mediaEpisodes=[
 MediaEpisode('في طريقك إلى دورة اللغة','A1',[
  ['Hallo! Heute ist Montag. Lina steht um sieben Uhr auf.','مرحبًا! اليوم الاثنين. تنهض لينا الساعة السابعة.'],
  ['Sie frühstückt und fährt um acht Uhr mit dem Bus.','تتناول الفطور وتذهب بالحافلة الساعة الثامنة.'],
  ['Der Deutschkurs beginnt um neun Uhr. Lina kommt zehn Minuten früher.','تبدأ دورة الألمانية الساعة التاسعة. تصل لينا قبلها بعشر دقائق.'],
  ['Im Kurs begrüßt sie ihre Mitschüler. Sie fragt: Wie geht es euch?','في الدورة تحيي زملاءها وتسأل: كيف حالكم؟'],
  ['Nach dem Kurs wiederholt sie zu Hause drei neue Sätze.','بعد الدورة تراجع في المنزل ثلاث جمل جديدة.'],
 ],[
  BrainQuestion(prompt:'في أي ساعة تبدأ دورة اللغة؟',options:['07:00','09:00','08:00'],answer:'09:00',explanation:'Der Deutschkurs beginnt um neun Uhr.',audio:'Der Deutschkurs beginnt um neun Uhr.',source:'فهم الحلقة'),
  BrainQuestion(prompt:'بأي وسيلة تذهب لينا؟',options:['mit dem Bus','mit dem Zug','zu Fuß'],answer:'mit dem Bus',explanation:'تذهب بالحافلة.',audio:'Sie fährt mit dem Bus.',source:'فهم الحلقة'),
  BrainQuestion(prompt:'ماذا تفعل بعد الدورة؟',options:['Sie wiederholt drei Sätze.','Sie fährt zur Arbeit.','Sie kauft Brot.'],answer:'Sie wiederholt drei Sätze.',explanation:'تراجع ثلاث جمل جديدة.',audio:'Sie wiederholt drei neue Sätze.',source:'فهم الحلقة'),
 ]),
 MediaEpisode('تغيير موعد دون إرباك','A2',[
  ['Am Dienstag hat Karim einen Termin. Leider muss er länger arbeiten.','لدى كريم موعد يوم الثلاثاء. للأسف عليه أن يعمل وقتًا أطول.'],
  ['Er ruft im Büro an und sagt: Guten Tag, ich möchte meinen Termin verschieben.','يتصل بالمكتب ويقول: مرحبًا، أريد تغيير موعدي.'],
  ['Die Mitarbeiterin bietet Mittwoch um zehn Uhr oder Donnerstag um vierzehn Uhr an.','تقترح الموظفة الأربعاء الساعة العاشرة أو الخميس الساعة الرابعة عشرة.'],
  ['Karim entscheidet sich für Donnerstag, weil er am Mittwoch keine Zeit hat.','يختار كريم الخميس لأنه لا يملك وقتًا يوم الأربعاء.'],
  ['Zum Schluss wiederholt er den Termin und bedankt sich.','في النهاية يكرر الموعد ويشكر الموظفة.'],
 ],[
  BrainQuestion(prompt:'لماذا يريد كريم تغيير الموعد؟',options:['Er muss länger arbeiten.','Er ist im Urlaub.','Er ist krank.'],answer:'Er muss länger arbeiten.',explanation:'عليه العمل وقتًا أطول.',audio:'Er muss länger arbeiten.',source:'فهم الحلقة'),
  BrainQuestion(prompt:'أي موعد اختار؟',options:['Mittwoch, 10 Uhr','Donnerstag, 14 Uhr','Dienstag, 14 Uhr'],answer:'Donnerstag, 14 Uhr',explanation:'اختار الخميس الساعة 14:00.',audio:'Donnerstag um vierzehn Uhr.',source:'فهم الحلقة'),
  BrainQuestion(prompt:'ماذا يفعل في النهاية؟',options:['Er sagt den Kurs ab.','Er wiederholt den Termin und bedankt sich.','Er fragt nach dem Preis.'],answer:'Er wiederholt den Termin und bedankt sich.',explanation:'يؤكد الموعد ويشكر الموظفة.',audio:'Er wiederholt den Termin und bedankt sich.',source:'فهم الحلقة'),
 ]),
];
class MediaStudioPage extends StatefulWidget{
 const MediaStudioPage({super.key,required this.l});final Learning l;
 @override State<MediaStudioPage> createState()=>_MediaStudioPageState();
}
class _MediaStudioPageState extends State<MediaStudioPage>{
 int filter=0;
 void open(Widget page)=>Navigator.push(context,MaterialPageRoute(builder:(_)=>page));
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('استوديو خطوة')),body:ListView(padding:const EdgeInsets.fromLTRB(16,8,16,24),children:[
  const RebornSectionTitle(index:'05',label:'MEDIA',title:'استمع واكتشف',subtitle:'الصوت والصورة في مساحة تعلم واحدة.'),
  const SizedBox(height:14),
  Wrap(spacing:7,runSpacing:7,children:[
   for(final e in ['الكل','بودكاست','فيديو','Shadowing'].asMap().entries)
    ChoiceChip(label:Text(e.value),selected:filter==e.key,onSelected:(_)=>setState(()=>filter=e.key)),
  ]),
  if(filter==0||filter==1)...[
   const SizedBox(height:15),const DashboardHeading('بودكاست خطوة','حلقات بصوت اصطناعي من جهازك.'),
   const SizedBox(height:10),
   for(final e in mediaEpisodes.asMap().entries)Padding(padding:const EdgeInsets.only(bottom:10),child:MediaEditorialRow(index:e.key,title:e.value.title,detail:'${e.value.level} · ${e.value.lines.length} مقاطع · ${e.value.questions.length} أسئلة',action:'استمع للحلقة',kind:0,onTap:()=>open(PodcastPage(episode:e.value)))),
  ],
  if(filter==0||filter==2)...[
   const SizedBox(height:15),const DashboardHeading('فيديوهات خطوة التعليمية','دروس بصرية قصيرة دون صوت.'),
   const SizedBox(height:10),
   for(final n in [0,1])Padding(padding:const EdgeInsets.only(bottom:10),child:MediaEditorialRow(index:n,title:n==0?'التحية في المواقف اليومية':'كيف تقرأ الأعداد المركبة؟',detail:'A1 · فيديو بصري · مراجعة',action:'شاهد الدرس',kind:1,onTap:()=>open(MediaVideoPage(lesson:n)))),
  ],
  if(filter==0||filter==3)...[
   const SizedBox(height:15),const DashboardHeading('المحاكاة الصوتية','استمع للتسجيل ثم كرر بنفسك.'),
   const SizedBox(height:10),MediaEditorialRow(index:0,title:'Shadowing',detail:'تسجيلات التدريب الموجودة · تقييم ذاتي',action:'ابدأ المحاكاة الصوتية',kind:2,onTap:()=>open(const ShadowLibrary())),
  ],
  const SizedBox(height:12),caption('المحتوى متاح للتدريب. لا يوجد بث مباشر في الاستوديو المحلي. التسجيلات المستوردة ما زالت قيد مراجعة الحقوق التجارية.'),
 ]));
}
class MediaEditorialRow extends StatelessWidget{
 const MediaEditorialRow({super.key,required this.index,required this.title,required this.detail,required this.action,required this.kind,required this.onTap});
 final int index,kind;final String title,detail,action;final VoidCallback onTap;
 @override Widget build(BuildContext context)=>Material(color:Colors.white,borderRadius:BorderRadius.circular(19),clipBehavior:Clip.antiAlias,child:InkWell(onTap:onTap,child:Padding(padding:const EdgeInsets.all(11),child:Row(children:[
  SizedBox(width:83,height:104,child:ClipRRect(borderRadius:BorderRadius.circular(13),child:CustomPaint(painter:RebornMediaArt(kind:kind,variant:index)))),
  const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Text(title,style:const TextStyle(fontWeight:FontWeight.w800,color:ink,fontSize:16,height:1.45)),
   const SizedBox(height:4),caption(detail),const SizedBox(height:8),
   Row(children:[Expanded(child:Text(action,style:const TextStyle(fontWeight:FontWeight.w700,color:teal,fontSize:12))),const Icon(Icons.arrow_back_rounded,color:teal,size:17)]),
  ])),
 ])))));
}
class RebornMediaArt extends CustomPainter{
 const RebornMediaArt({required this.kind,required this.variant});final int kind,variant;
 @override void paint(Canvas c,Size s){
  c.save();c.scale(s.width/100,s.height/100);
  c.drawRect(const Rect.fromLTWH(0,0,100,100),Paint()..color=kind==1?const Color(0xff443c58):navy);
  final p=Paint()..color=const Color(0xff8ccfbc)..strokeWidth=1.4..style=PaintingStyle.stroke..strokeCap=StrokeCap.round;
  for(int i=0;i<4;i++){c.drawCircle(const Offset(50,50),18+i*10.0,p);}
  if(kind==1){
   final triangle=Path()..moveTo(39,28)..lineTo(72,50)..lineTo(39,72)..close();
   c.drawPath(triangle,Paint()..color=gold);
  }else{
   final bars=Paint()..color=gold..strokeWidth=4..strokeCap=StrokeCap.round;
   for(int i=0;i<9;i++){final x=18.0+i*8,h=5+24*math.sin((i+1+variant)*1.1).abs();c.drawLine(Offset(x,50-h),Offset(x,50+h),bars);}
  }
  c.drawCircle(const Offset(82,16),3,Paint()..color=const Color(0xffc6a5ff));
  c.restore();
 }
 @override bool shouldRepaint(covariant RebornMediaArt old)=>old.kind!=kind||old.variant!=variant;
}
class PodcastPage extends StatefulWidget{
 const PodcastPage({super.key,required this.episode});final MediaEpisode episode;
 @override State<PodcastPage> createState()=>_PodcastPageState();
}
class _PodcastPageState extends State<PodcastPage> with WidgetsBindingObserver{
 final tts=FlutterTts();int at=0,operation=0;bool transcript=false,translation=false,busy=false;double rate=.42;
 @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);}
 @override void didChangeAppLifecycleState(AppLifecycleState state){if(state!=AppLifecycleState.resumed)stop();}
 @override void dispose(){WidgetsBinding.instance.removeObserver(this);operation++;tts.stop();super.dispose();}
 Future<void> stop()async{
  operation++;if(mounted)setState(()=>busy=false);
  try{await tts.stop();}catch(_){}
 }
 Future<void> play()async{
  if(busy)return;final token=++operation;final text=widget.episode.lines[at][0];
  setState(()=>busy=true);
  try{
   await tts.setLanguage('de-DE');await tts.setSpeechRate(rate);await tts.awaitSpeakCompletion(true);
   if(!mounted||token!=operation)return;
   await tts.speak(text);
  }catch(_){if(mounted&&token==operation)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('الصوت الألماني غير متاح على الجهاز.')));}
  finally{if(mounted&&token==operation)setState(()=>busy=false);}
 }
 Future<void> move(int index)async{
  if(index<0||index>=widget.episode.lines.length)return;
  await stop();if(mounted)setState((){at=index;transcript=false;translation=false;});
 }
 @override Widget build(BuildContext context){
  final p=widget.episode,lines=p.lines;
  return Scaffold(appBar:AppBar(title:const Text('بودكاست خطوة')),body:ListView(padding:const EdgeInsets.all(16),children:[
   ClipRRect(borderRadius:BorderRadius.circular(24),child:ColoredBox(color:navy,child:Padding(padding:const EdgeInsets.all(17),child:Column(children:[
    Row(children:[Text(p.level,style:const TextStyle(color:gold,fontWeight:FontWeight.w800)),const Spacer(),const Text('KHUTWA AUDIO',style:TextStyle(color:Colors.white70,fontSize:11,letterSpacing:1.5))]),
    const SizedBox(height:12),SizedBox(width:100,height:100,child:CustomPaint(painter:RebornMediaArt(kind:0,variant:at))),
    const SizedBox(height:12),Text(p.title,textAlign:TextAlign.center,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w800,fontSize:22,height:1.4)),
    const SizedBox(height:5),Text('المقطع ${at+1} من ${lines.length}',style:const TextStyle(color:Colors.white70,fontSize:13)),
    const SizedBox(height:13),
    Row(children:[for(int i=0;i<lines.length;i++)Expanded(child:Padding(padding:const EdgeInsets.symmetric(horizontal:3),child:Semantics(button:true,selected:i==at,label:'المقطع ${i+1}',child:InkWell(onTap:()=>move(i),child:Container(height:12,decoration:BoxDecoration(color:i<=at?gold:const Color(0xff476364),borderRadius:BorderRadius.circular(6)))))))]),
    const SizedBox(height:8),
    Row(mainAxisAlignment:MainAxisAlignment.center,children:[
     IconButton(onPressed:at==0?null:()=>move(at-1),tooltip:'المقطع السابق',icon:const Icon(Icons.skip_previous_rounded),color:Colors.white,disabledColor:Colors.white24),
     const SizedBox(width:10),
     SizedBox(width:62,height:62,child:IconButton.filled(style:IconButton.styleFrom(backgroundColor:gold,foregroundColor:navy),onPressed:busy?stop:play,tooltip:busy?'إيقاف الصوت':'استمع للمقطع',icon:Icon(busy?Icons.stop_rounded:Icons.play_arrow_rounded,size:33))),
     const SizedBox(width:10),
     IconButton(onPressed:at+1==lines.length?null:()=>move(at+1),tooltip:'المقطع التالي',icon:const Icon(Icons.skip_next_rounded),color:Colors.white,disabledColor:Colors.white24),
    ]),
    const SizedBox(height:5),Text(busy?'جارٍ تشغيل الصوت':'استمع للمقطع',style:const TextStyle(color:gold,fontSize:12)),
   ])))),
   const SizedBox(height:14),const DashboardHeading('سرعة النطق','اختر السرعة قبل تشغيل المقطع.'),
   const SizedBox(height:6),Wrap(spacing:7,children:[
    for(final v in [(0.30,'بطيئة'),(0.42,'عادية'),(0.55,'أسرع')])ChoiceChip(label:Text(v.$2),selected:rate==v.$1,onSelected:busy?null:(_)=>setState(()=>rate=v.$1)),
   ]),
   const SizedBox(height:10),const Divider(color:line),
   TextButton(onPressed:()=>setState(()=>transcript=!transcript),child:Text(transcript?'إخفاء النص':'إظهار النص الألماني')),
   if(transcript)panel(german(lines[at][0],size:20)),
   TextButton(onPressed:()=>setState(()=>translation=!translation),child:Text(translation?'إخفاء الترجمة':'إظهار الترجمة')),
   if(translation)panel(Text(lines[at][1])),
   const SizedBox(height:10),
   if(at+1<lines.length)fullButton('المقطع التالي',()=>move(at+1))else fullButton('اختبر فهمك',()async{await stop();if(mounted)Navigator.push(context,MaterialPageRoute(builder:(_)=>BrainRound(title:'فهم البودكاست',questions:p.questions)));}),
   const SizedBox(height:12),caption('صوت اصطناعي من خدمة النطق الألماني في الجهاز. مؤشر المقاطع لا يمثل زمن تشغيل أو موجة صوتية فعلية.'),
  ]));
 }
}
class ShadowLibrary extends StatefulWidget{
 const ShadowLibrary({super.key});
 @override State<ShadowLibrary> createState()=>_ShadowLibraryState();
}
class _ShadowLibraryState extends State<ShadowLibrary>{
 late final Future<List<ListeningSession>> sessions=const ListeningLibrary().load();
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Shadowing · المحاكاة')),body:FutureBuilder<List<ListeningSession>>(future:sessions,builder:(context,s){
  if(s.hasError)return const Center(child:Text('تعذر تحميل التسجيلات.'));
  if(!s.hasData)return const Center(child:CircularProgressIndicator());
  return ListView(padding:const EdgeInsets.all(16),children:[
   glass(Text('اختر حوارًا. استمع إلى المقطع، أعده، ثم تحدث مع المتكلم أو بعده مباشرة. لا نلتقط صوتك هنا ولا نمنح درجة نطق.'),color:mint),const SizedBox(height:12),
   for(final session in s.data!.where((v)=>v.pairs.any((p)=>p['audio'] is String&&p['de'] is String)))Padding(padding:const EdgeInsets.only(bottom:9),child:glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[badge(session.level),heading(session.title),const SizedBox(height:8),fullButton('تدرّب على الحوار',()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ShadowPage(session:session))))])))
  ]);
 }));
}
class ShadowPage extends StatefulWidget{
 const ShadowPage({super.key,required this.session});final ListeningSession session;
 @override State<ShadowPage> createState()=>_ShadowPageState();
}
class _ShadowPageState extends State<ShadowPage>{
 final player=AudioPlayer();late final clips=widget.session.pairs.where((p)=>p['audio'] is String&&p['de'] is String).toList();
 int at=0;bool text=false,busy=false;final practiced=<int>{};
 @override void dispose(){player.dispose();super.dispose();}
 Future<void> play()async{
  if(busy||clips.isEmpty)return;setState(()=>busy=true);
  try{await player.stop();await player.play(AssetSource(clips[at]['audio'] as String));}
  catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذر تشغيل التسجيل.')));}
  finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> next()async{
  await player.stop();if(!mounted)return;
  if(at+1==clips.length){Navigator.pop(context);return;}
  setState((){at++;text=false;});
 }
 @override Widget build(BuildContext context){
  if(clips.isEmpty)return Scaffold(appBar:AppBar(title:const Text('المحاكاة')),body:const Center(child:Text('لا توجد مقاطع منفصلة.')));
  final clip=clips[at];
  return Scaffold(appBar:AppBar(title:Text(widget.session.title)),body:ListView(padding:const EdgeInsets.all(18),children:[
   heading('استمع ثم قلّد الإيقاع'),caption('المقطع ${at+1} / ${clips.length}'),progress(practiced.length/clips.length),const SizedBox(height:12),
   const Center(child:RebornGuide(size:100)),const SizedBox(height:10),
   fullButton('1 · استمع أو أعد التسجيل',busy?null:play,icon:Icons.replay_rounded),TextButton(onPressed:()=>player.stop(),child:const Text('أوقف الصوت')),
   TextButton(onPressed:()=>setState(()=>text=!text),child:Text(text?'أخفِ النص':'أظهر النص للمراجعة')),
   if(text)glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[german(clip['de'] as String,size:20),const SizedBox(height:6),Text(clip['ar']?.toString()??'')])),
   const SizedBox(height:12),glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('2 · كرّر بصوتك'),caption('قل الجملة مع التسجيل أو بعده مباشرة. ركّز على الإيقاع والنبرة، ولا تقلق من السرعة.'),CheckboxListTile(contentPadding:EdgeInsets.zero,value:practiced.contains(at),onChanged:(v)=>setState((){if(v==true){practiced.add(at);}else{practiced.remove(at);}}),title:const Text('كرّرت المقطع بنفسي'))]),color:mint),
   const SizedBox(height:12),fullButton(at+1==clips.length?'إنهاء التدريب':'3 · المقطع التالي',practiced.contains(at)?next:null),caption('${practiced.length} مقاطع مارستها بنفسك. هذا ليس تقييمًا آليًا للنطق.')
  ]));
 }
}
const videoQuestions=[
 [BrainQuestion(prompt:'تلتقي بموظف صباحًا. اختر التحية.',options:['Guten Morgen!','Tschüss!','Gute Nacht!'],answer:'Guten Morgen!',explanation:'Guten Morgen تحية الصباح.',audio:'Guten Morgen!',source:'مراجعة الفيديو'),BrainQuestion(prompt:'كيف تودع شخصًا رسميًا؟',options:['Auf Wiedersehen!','Guten Morgen!','Hallo!'],answer:'Auf Wiedersehen!',explanation:'توديع رسمي.',audio:'Auf Wiedersehen!',source:'مراجعة الفيديو')],
 [BrainQuestion(prompt:'كم يساوي vierundzwanzig؟',options:['42','24','20'],answer:'24',explanation:'vier = 4، zwanzig = 20.',audio:'vierundzwanzig',source:'مراجعة الفيديو'),BrainQuestion(prompt:'ما صيغة 53؟',options:['fünfunddreißig','dreiundfünfzig','fünfzig'],answer:'dreiundfünfzig',explanation:'الآحاد أولًا ثم العشرات.',audio:'dreiundfünfzig',source:'مراجعة الفيديو')]
];
class MediaVideoPage extends StatefulWidget{
 const MediaVideoPage({super.key,required this.lesson});final int lesson;
 @override State<MediaVideoPage> createState()=>_MediaVideoPageState();
}
class _MediaVideoPageState extends State<MediaVideoPage>{
 late final VideoPlayerController video=VideoPlayerController.asset('assets/media/lesson-${widget.lesson+1}.mp4');
 late final Future<void> loaded=video.initialize();
 @override void dispose(){video.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(widget.lesson==0?'التحيات':'الأعداد المركبة')),body:ListView(padding:const EdgeInsets.all(16),children:[
  FutureBuilder<void>(future:loaded,builder:(context,s){
   if(s.hasError)return const Text('تعذر تشغيل الفيديو على هذا الجهاز.');
   if(s.connectionState!=ConnectionState.done)return const Center(child:CircularProgressIndicator());
   return Column(children:[AspectRatio(aspectRatio:video.value.aspectRatio,child:VideoPlayer(video)),VideoProgressIndicator(video,allowScrubbing:true),ValueListenableBuilder<VideoPlayerValue>(valueListenable:video,builder:(context,v,_)=>Row(mainAxisAlignment:MainAxisAlignment.center,children:[IconButton(onPressed:()=>video.seekTo(Duration.zero),icon:const Icon(Icons.replay)),IconButton(onPressed:()async{if(v.isPlaying){await video.pause();}else{if(v.position>=v.duration)await video.seekTo(Duration.zero);await video.play();}},icon:Icon(v.isPlaying?Icons.pause:Icons.play_arrow))]))]);
  }),
  const SizedBox(height:12),glass(Text(widget.lesson==0?'Guten Morgen صباحًا، Guten Tag نهارًا، Guten Abend مساءً. Auf Wiedersehen للوداع الرسمي.':'الأعداد المركبة: الآحاد ثم und ثم العشرات. vierundzwanzig = 24، dreiundfünfzig = 53.'),color:mint),
  const SizedBox(height:12),fullButton('اختبر فهم الفيديو',()async{await video.pause();if(mounted)Navigator.push(context,MaterialPageRoute(builder:(_)=>BrainRound(title:'مراجعة الفيديو',questions:videoQuestions[widget.lesson])));})
 ]));
}
