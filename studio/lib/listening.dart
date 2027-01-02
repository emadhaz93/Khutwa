part of 'main.dart';
class ListeningSession {
  ListeningSession(Map<String,dynamic> m): title=m['title'],subtitle=m['subtitle'],level=m['level'],audio=m['audio'],art=m['art'],prompt=m['prompt']??'',reveal=m['reveal']??'',pairs=(m['pairs'] as List).map((p)=>Map<String,dynamic>.from(p)).toList();
  final String title,subtitle,level,audio,art,prompt,reveal;
  final List<Map<String,dynamic>> pairs;
}
class ListeningLibrary extends StatefulWidget{
  const ListeningLibrary({super.key,this.loader});
  final Future<List<ListeningSession>> Function()? loader;
  Future<List<ListeningSession>> load()async{
    if(loader!=null)return loader!();
    final data=jsonDecode(await rootBundle.loadString('assets/listening.json')) as List;
    return data.map((m)=>ListeningSession(Map<String,dynamic>.from(m))).toList();
  }
  @override State<ListeningLibrary> createState()=>_ListeningLibraryState();
}
class _ListeningLibraryState extends State<ListeningLibrary>{
  late Future<List<ListeningSession>> sessions=widget.load();
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('الاستماع الحقيقي')),
    body:FutureBuilder<List<ListeningSession>>(future:sessions,builder:(context,snap){
      if(snap.hasError)return Center(child:Column(mainAxisSize:MainAxisSize.min,children:[
        const Text('تعذر فتح التسجيلات.'),
        TextButton.icon(onPressed:(){final next=widget.load();setState((){sessions=next;});},icon:const Icon(Icons.refresh),label:const Text('إعادة المحاولة')),
      ]));
      if(!snap.hasData)return const Center(child:CircularProgressIndicator());
      final items=snap.data!;
      return ListView.builder(padding:const EdgeInsets.all(18),itemCount:items.length+2,itemBuilder:(context,index){
        if(index==0)return Padding(padding:const EdgeInsets.only(bottom:14),child:panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('ألمانية كما تسمعها في الحياة'),const SizedBox(height:7),caption('تسجيلات بشرية مدمجة مع النص والترجمة، تعمل دون إنترنت.')]),color:mint));
        if(index==1)return Padding(padding:const EdgeInsets.only(bottom:12),child:panel(ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.hearing,color:teal),title:const Text('اختبر فهمك بالصوت البشري'),subtitle:const Text('استمع دون نص، ثم اختر المعنى'),trailing:const Icon(Icons.chevron_left),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>HumanListeningDrill(bank:HumanVoiceBank(items)))))));
        final s=items[index-2];
        return Padding(padding:const EdgeInsets.only(bottom:10),child:InkWell(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ListeningPage(session:s))),borderRadius:BorderRadius.circular(20),child:panel(Row(children:[const CircleAvatar(backgroundColor:mint,child:Icon(Icons.headphones_rounded,color:teal)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading(s.title),german(s.subtitle,size:13),caption(s.level)])),const Icon(Icons.chevron_left,color:teal)]))));
      });
    }),
  );
}
class ListeningPage extends StatefulWidget {
  const ListeningPage({super.key,required this.session});final ListeningSession session;
  @override State<ListeningPage> createState()=>_ListeningPageState();
}
class _ListeningPageState extends State<ListeningPage>{
  final player=AudioPlayer();String? current;bool busy=false;
  @override void dispose(){player.dispose();super.dispose();}
  Future<void> play(String file)async{
    if(busy)return;setState(()=>busy=true);
    try{
      if(current==file&&player.state==PlayerState.playing){await player.pause();}
      else if(current==file&&player.state==PlayerState.paused){await player.resume();}
      else{await player.stop();await player.play(AssetSource(file));current=file;}
    }catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذر تشغيل المقطع.')));}
    if(mounted)setState(()=>busy=false);
  }
  Widget control(String file)=>StreamBuilder<PlayerState>(stream:player.onPlayerStateChanged,initialData:player.state,builder:(context,snap){
    final playing=current==file&&snap.data==PlayerState.playing;
    return OutlinedButton.icon(onPressed:busy?null:()=>play(file),icon:Icon(playing?Icons.pause_rounded:Icons.play_arrow_rounded),label:Text(playing?'إيقاف مؤقت':'استمع'));
  });
  @override Widget build(BuildContext context){
    final s=widget.session;
    return Scaffold(appBar:AppBar(title:Text(s.title)),body:ListView(padding:const EdgeInsets.all(18),children:[
      ClipRRect(borderRadius:BorderRadius.circular(18),child:Image.asset('assets/${s.art}',height:170,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const SizedBox(height:90,child:Icon(Icons.headphones_rounded,size:45,color:teal)))),
      const SizedBox(height:12),badge(s.level),const SizedBox(height:9),heading(s.title),german(s.subtitle),const SizedBox(height:14),
      panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[heading('استمع إلى الحوار كاملًا'),const SizedBox(height:8),control(s.audio),if(s.prompt.isNotEmpty)...[const SizedBox(height:10),Text(s.prompt)],if(s.reveal.isNotEmpty)ExpansionTile(title:const Text('تحقّق من فهمك'),children:[Text(s.reveal)])]),color:mint),
      const SizedBox(height:15),heading('النص والترجمة'),const SizedBox(height:8),
      for(final p in s.pairs)Padding(padding:const EdgeInsets.only(bottom:8),child:panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[german(p['de'] as String),const SizedBox(height:6),Text(p['ar'] as String),if(p['audio'] is String)control(p['audio'] as String)]))),
    ]));
  }
}
