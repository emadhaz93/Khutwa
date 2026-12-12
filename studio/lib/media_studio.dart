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
class MediaStudioPage extends StatelessWidget{
 const MediaStudioPage({super.key,required this.l});final Learning l;
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('استوديو خطوة')),body:ListView(padding:const EdgeInsets.all(16),children:[
  glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('اسمع، شاهد، وتحدّث'),caption('تعلّم من الصوت والنص والفيديو، ثم اختبر فهمك.')]),color:mint),
  const SizedBox(height:14),heading('بودكاست خطوة'),caption('حلقات تعليمية أصلية بصوت آلي من جهازك.'),
  for(final episode in mediaEpisodes)Padding(padding:const EdgeInsets.only(top:8),child:glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[badge(episode.level),heading(episode.title),caption('5 مقاطع · نص وترجمة · 3 أسئلة فهم'),const SizedBox(height:8),fullButton('استمع للحلقة',()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>PodcastPage(episode:episode))),icon:Icons.headphones_rounded)]))),
  const SizedBox(height:15),heading('Shadowing · المحاكاة الصوتية'),caption('استمع إلى تسجيل بشري قصير، ثم كرره مباشرة وقارن نطقك بنفسك.'),const SizedBox(height:8),fullButton('ابدأ المحاكاة الصوتية',()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ShadowLibrary())),icon:Icons.record_voice_over_rounded),
  const SizedBox(height:15),heading('فيديوهات خطوة التعليمية'),caption('فيديوهات بصرية أصلية قصيرة مع شرح مكتوب، دون صوت.'),const SizedBox(height:8),
  for(final lesson in [0,1])Padding(padding:const EdgeInsets.only(bottom:8),child:glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading(lesson==0?'التحية في المواقف اليومية':'كيف تقرأ الأعداد المركبة؟'),caption('A1 · فيديو بصري · مراجعة تفاعلية'),const SizedBox(height:8),fullButton('شاهد الدرس',()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>MediaVideoPage(lesson:lesson))),icon:Icons.play_circle_outline)]))),
  const SizedBox(height:10),caption('هذه مواد تدريبية. لا يوجد اتصال بمعلّم أو بث مباشر في الاستوديو المحلي.')
 ]));
}
class PodcastPage extends StatefulWidget{
 const PodcastPage({super.key,required this.episode});final MediaEpisode episode;
 @override State<PodcastPage> createState()=>_PodcastPageState();
}
class _PodcastPageState extends State<PodcastPage>{
 final tts=FlutterTts();int at=0;bool transcript=false,translation=false,busy=false;
 @override void dispose(){tts.stop();super.dispose();}
 Future<void> play()async{
  if(busy)return;
  setState(()=>busy=true);
  try{await tts.setLanguage('de-DE');await tts.setSpeechRate(.42);await tts.awaitSpeakCompletion(true);await tts.speak(widget.episode.lines[at][0]);}
  catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('الصوت الألماني غير متاح على الجهاز.')));}
  finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> move(int index)async{await tts.stop();if(mounted)setState((){at=index;busy=false;transcript=false;translation=false;});}
 @override Widget build(BuildContext context){
  final p=widget.episode,lines=p.lines;
  return Scaffold(appBar:AppBar(title:Text(p.title)),body:ListView(padding:const EdgeInsets.all(18),children:[
   Center(child:LinaPortrait(size:122)),badge(p.level),const SizedBox(height:8),heading('المقطع ${at+1} من ${lines.length}'),progress((at+1)/lines.length),const SizedBox(height:12),
   fullButton(busy?'إيقاف الصوت':'استمع للمقطع',busy?()async{await tts.stop();if(mounted)setState(()=>busy=false);}:play,icon:busy?Icons.stop:Icons.play_arrow_rounded),
   const SizedBox(height:8),TextButton(onPressed:()=>setState(()=>transcript=!transcript),child:Text(transcript?'إخفاء النص':'إظهار النص الألماني')),
   if(transcript)glass(german(lines[at][0],size:20)),
   TextButton(onPressed:()=>setState(()=>translation=!translation),child:Text(translation?'إخفاء الترجمة':'إظهار الترجمة')),
   if(translation)glass(Text(lines[at][1])),
   const SizedBox(height:12),Row(children:[if(at>0)Expanded(child:OutlinedButton(onPressed:()=>move(at-1),child:const Text('السابق'))),if(at>0)const SizedBox(width:8),if(at+1<lines.length)Expanded(child:fullButton('المقطع التالي',()=>move(at+1)))else Expanded(child:fullButton('اختبر فهمك',()async{await tts.stop();if(mounted)Navigator.push(context,MaterialPageRoute(builder:(_)=>BrainRound(title:'فهم البودكاست',questions:p.questions)));}))]),
   const SizedBox(height:15),caption('صوت اصطناعي من خدمة النطق الألماني في الجهاز، وليس تسجيلًا بشريًا.')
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
   Center(child:LinaPortrait(size:126)),const SizedBox(height:10),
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
