part of 'main.dart';

class LevelMenu extends StatelessWidget {
  const LevelMenu({super.key, required this.value, required this.onPick});
  final String value;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
    tooltip: 'اختر المستوى', initialValue: value, onSelected: onPick,
    itemBuilder: (_) => [
      for (final level in Learning.levels)
        PopupMenuItem(value: level, child: Text(level, textDirection: TextDirection.ltr)),
    ],
    child: Container(alignment: Alignment.center, constraints: const BoxConstraints(minHeight: 48),
      child: DecoratedBox(decoration: BoxDecoration(color: teal, borderRadius: BorderRadius.circular(23)),
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(value, textDirection: TextDirection.ltr,
              style: const TextStyle(color: Colors.white, fontFamily: 'NotoSans', fontWeight: FontWeight.bold)),
            const Icon(Icons.keyboard_arrow_down, size: 18, color: Colors.white),
          ])))),
  );
}

class StudioLibrary extends StatefulWidget {
  const StudioLibrary({super.key, required this.l, required this.initialLevel});
  final Learning l;
  final String initialLevel;
  @override
  State<StudioLibrary> createState() => _StudioLibraryState();
}

class _StudioLibraryState extends State<StudioLibrary> {
  late String level = widget.initialLevel;
  String query = '';
  Future<void> visit(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    final scheme=Theme.of(context).colorScheme;
    final readings = l.forLevel(level, reading: true).where((u) =>
      [u.title, u.subtitle, ...u.pairs.expand((p) => p), ...u.words.expand((w) => w)]
          .join(' ').toLowerCase().contains(query)).toList();
    return Scaffold(appBar: AppBar(title: const Text('مكتبة خطوة')), body: SafeArea(child: Center(
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(padding: const EdgeInsets.fromLTRB(18, 6, 18, 28), children: [
          Material(color: scheme.surfaceContainer, borderRadius: BorderRadius.circular(18), child: Column(children: [
            ListTile(leading: Icon(Icons.headphones_rounded, color: auroraAccent(context)),
              title: const Text('حوارات مسموعة'), subtitle: const Text('صوت بشري مع ترجمة · دون إنترنت'),
              trailing: const Icon(Icons.chevron_left), onTap: () => visit(const ListeningLibrary())),
            const Divider(height: 1, indent: 16, endIndent: 16),
            ListTile(leading: Icon(Icons.video_library_outlined, color: auroraAccent(context)),
              title: const Text('دروس مصوّرة'), subtitle: const Text('فيديوهات تعليمية بالتسجيلات الأصلية'),
              trailing: const Icon(Icons.chevron_left), onTap: () => visit(AcademyCinemaHub(l:l))),
            const Divider(height: 1, indent: 16, endIndent: 16),
            ListTile(leading: Icon(Icons.school_outlined, color: auroraAccent(context)),
              title: const Text('مرجع القواعد'),
              subtitle: const Text('شرح الدروس بحسب المستوى والموضوع'),
              trailing: const Icon(Icons.chevron_left), onTap: () => visit(GrammarLibrary(l: l, initialLevel: level))),
          ])),
          const SizedBox(height: 18),
          Row(children: [Expanded(child: heading('قصص ومقالات')),
            LevelMenu(value: level, onPick: (v) => setState(() => level = v))]),
          const SizedBox(height: 8),
          TextField(onChanged: (s) => setState(() => query = s.toLowerCase().trim()),
            decoration: InputDecoration(prefixIcon: const Icon(Icons.search),hintText:'ابحث بالعربية أو الألمانية',
              filled: true, fillColor: scheme.surfaceContainerHigh,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: scheme.outlineVariant)))),
          const SizedBox(height: 12),
          if (readings.isEmpty) caption('لا توجد قراءة مطابقة في هذا المستوى.'),
          for (final u in readings) Padding(padding: const EdgeInsets.only(bottom: 10),
            child: Material(color: scheme.surfaceContainer, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17),side: BorderSide(color:scheme.outlineVariant)),
              child: InkWell(borderRadius: BorderRadius.circular(17), onTap: () => visit(BriefPage(l: l, unit: u)),
                child: Padding(padding: const EdgeInsets.all(14), child: Row(children: [
                  Icon(l.completed.containsKey(u.id) ? Icons.check_circle : Icons.auto_stories, color: auroraAccent(context)),
                  const SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,children:[
                    caption(u.kind == 'story' ? 'قصة' : 'مقال'), heading(u.title), german(u.subtitle, size: 14),
                  ])), Icon(Icons.chevron_left, color: auroraMuted(context)),
                ]))))),
        ])),
    )));
  }
}

class GrammarLibrary extends StatefulWidget {
  const GrammarLibrary({super.key, required this.l, required this.initialLevel});
  final Learning l;
  final String initialLevel;
  @override
  State<GrammarLibrary> createState()=>_GrammarLibraryState();
}

class _GrammarLibraryState extends State<GrammarLibrary>{
  late String level=widget.initialLevel;
  String query='';
  @override
  Widget build(BuildContext context){
    final lessons=widget.l.forLevel(level).where((u)=>u.kind=='lesson'&&u.grammar.trim().isNotEmpty).toList();
    final visible=lessons.where((u)=>[u.title,u.subtitle,u.grammar,u.goal,...u.pairs.expand((p)=>p)]
      .join(' ').toLowerCase().contains(query)).toList();
    return Scaffold(appBar:AppBar(title:const Text('مرجع القواعد')),
      body:SafeArea(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:600),
        child:ListView(padding:const EdgeInsets.all(16),children:[
          Row(children:[Expanded(child:heading('القواعد في سياقها')),LevelMenu(value:level,onPick:(v)=>setState(()=>level=v))]),
          const SizedBox(height:8),
          caption('ارجع إلى شرح أي درس دون تغيير تقدمك، ثم افتح أمثلته وتمارينه عند الحاجة.'),
          const SizedBox(height:12),
          TextField(onChanged:(s)=>setState(()=>query=s.trim().toLowerCase()),
            decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'ابحث في القواعد',border:OutlineInputBorder())),
          const SizedBox(height:12),
          caption('${visible.length} / ${lessons.length} دروس تحتوي على شرح قواعد'),
          if(visible.isEmpty)Padding(padding:const EdgeInsets.symmetric(vertical:20),child:caption('لا يوجد شرح مطابق في هذا المستوى.')),
          for(final unit in visible)
            Padding(padding:const EdgeInsets.only(bottom:10),child:panel(
              ExpansionTile(key:ValueKey(unit.id),tilePadding:EdgeInsets.zero,
                title:Text(unit.title,style:const TextStyle(fontWeight:FontWeight.w700)),
                subtitle:german(unit.subtitle,size:14),
                childrenPadding:const EdgeInsets.only(bottom:10),
                expandedCrossAxisAlignment:CrossAxisAlignment.stretch,
                children:[
                  Text(unit.grammar,style:const TextStyle(height:1.75)),
                  const SizedBox(height:10),
                  if(unit.pairs.isNotEmpty)...[
                    caption('مثال من الدرس'),
                    Row(children:[Expanded(child:german(unit.pairs.first[0],size:16)),
                      IconButton(tooltip:'استمع إلى المثال',onPressed:()=>speak(context,unit.pairs.first[0]),icon:const Icon(Icons.volume_up_outlined))]),
                    Text(unit.pairs.first[1]),
                  ],
                  const SizedBox(height:10),
                  OutlinedButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>BriefPage(l:widget.l,unit:unit))),
                    child:const Text('افتح الدرس')),
                ],
              ),
            )),
        ]),
      ))),
    );
  }
}


/// Reuse the existing flashcard scheduler. The same bilingual phrase from
/// a video, story or recording has one stable key, with no playback tracking.
String linaMediaPhraseId(String de,String ar)=>'media:${base64Url.encode(utf8.encode(jsonEncode([de.trim(),ar.trim()])))}';
Future<void> toggleLinaMediaPhrase(Learning l,String de,String ar)async{
  de=de.trim();ar=ar.trim();
  if(de.isEmpty||ar.isEmpty)throw ArgumentError('Missing translation');
  final id=linaMediaPhraseId(de,ar),previous=l.replyCards[id],schedule=l.cards[id];
  if(previous==null){l.replyCards[id]=[de,ar];}
  else{l.replyCards.remove(id);l.cards.remove(id);}
  try{await l.save();}
  catch(_){
    if(previous==null){l.replyCards.remove(id);}else{l.replyCards[id]=previous;}
    if(schedule!=null)l.cards[id]=schedule;
    rethrow;
  }
}
class LinaMediaPhraseButton extends StatefulWidget{
  const LinaMediaPhraseButton({super.key,required this.l,required this.de,required this.ar});
  final Learning l;
  final String de,ar;
  @override State<LinaMediaPhraseButton> createState()=>_LinaMediaPhraseButtonState();
}
class _LinaMediaPhraseButtonState extends State<LinaMediaPhraseButton>{
  bool busy=false;
  Future<void> toggle()async{
    if(busy)return;
    setState(()=>busy=true);
    try{await toggleLinaMediaPhrase(widget.l,widget.de,widget.ar);}
    catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذّر حفظ العبارة. حاول مرة أخرى.')));}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context){
    final saved=widget.l.replyCards.containsKey(linaMediaPhraseId(widget.de,widget.ar));
    return TextButton.icon(onPressed:busy?null:toggle,icon:Icon(saved?Icons.bookmark:Icons.bookmark_border),
      label:Text(saved?'إزالة من بطاقات المراجعة':'احفظ العبارة للمراجعة'));
  }
}
class LinaMediaSavedPage extends StatefulWidget{
  const LinaMediaSavedPage({super.key,required this.l});
  final Learning l;
  @override State<LinaMediaSavedPage> createState()=>_LinaMediaSavedPageState();
}
class _LinaMediaSavedPageState extends State<LinaMediaSavedPage>{
  String query='';
  @override Widget build(BuildContext context){
    final saved=widget.l.allWords.where((w)=>w.id.startsWith('media:')).toList();
    final shown=saved.where((w)=>'${w.german} ${w.arabic}'.toLowerCase().contains(query)).toList();
    return Scaffold(appBar:AppBar(title:const Text('عباراتي المحفوظة')),
      body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
        caption('${saved.length} عبارة محفوظة · تظهر أيضًا في بطاقات المراجعة المعتادة.'),
        const SizedBox(height:10),
        TextField(onChanged:(v)=>setState(()=>query=v.trim().toLowerCase()),decoration:const InputDecoration(
          prefixIcon:Icon(Icons.search),hintText:'ابحث في عباراتك')),
        if(shown.isEmpty)const Padding(padding:EdgeInsets.all(12),child:Text('لا توجد عبارات مطابقة. احفظ عبارة من الفيديو أو الصوت أو القصة.')),
        for(final word in shown)Padding(padding:const EdgeInsets.only(top:8),child:GlassPanel(
          child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            german(word.german,size:20),Text(word.arabic),
            TextButton.icon(onPressed:()=>speak(context,word.german),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع بصوت الجهاز')),
            TextButton.icon(onPressed:()async{
              try{await toggleLinaMediaPhrase(widget.l,word.german,word.arabic);if(mounted)setState((){});}
              catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذّر إزالة العبارة.')));}
            },icon:const Icon(Icons.delete_outline),label:const Text('إزالة العبارة')),
          ]))),
      ])));
  }
}
enum LinaMediaKind {video,audio,story,radio}
class LinaMediaEntry{
  const LinaMediaEntry(this.kind,this.title,this.level,this.searchText,this.open,{this.art,this.status=''});
  final LinaMediaKind kind;
  final String title,level,searchText,status;
  final String? art;
  final Widget Function() open;
}
class LinaMediaCatalog{
  const LinaMediaCatalog(this.sessions,this.videos);
  final List<ListeningSession> sessions;
  final List<IllustratedVideoLesson> videos;
  static Future<LinaMediaCatalog> load()async=>LinaMediaCatalog(await const ListeningLibrary().load(),await IllustratedVideoLesson.load());
}
List<LinaMediaEntry> linaMediaEntries(Learning l,LinaMediaCatalog catalog){
  final entries=<LinaMediaEntry>[];
  final scenes=buildCinemaScenes(catalog.videos,catalog.sessions);
  String pairText(ListeningSession s)=>s.pairs.map((p)=>'${p['de']} ${p['ar']}').join(' ');
  for(final v in catalog.videos){
    if(v.sourceIndex<0||v.sourceIndex>=catalog.sessions.length)continue;
    final session=catalog.sessions[v.sourceIndex];
    final scene=scenes.where((s)=>s.video.sourceIndex==v.sourceIndex).firstOrNull;
    entries.add(LinaMediaEntry(LinaMediaKind.video,v.title,v.level,'${v.subtitle} ${pairText(session)}',
      ()=>IllustratedVideoPage(lesson:v,l:l,cinemaScene:scene),art:v.art,
      status:scene==null?'فيديو بصوت بشري':'${cinemaCorrect(l,scene)} / ${scene.questions.length} إجابات صحيحة'));
  }
  for(final s in catalog.sessions){
    entries.add(LinaMediaEntry(LinaMediaKind.audio,s.title,s.level,'${s.subtitle} ${pairText(s)}',
      ()=>ListeningPage(session:s,l:l),art:s.art,status:'تسجيل بشري مدمج'));
  }
  for(final s in academyStories){
    entries.add(LinaMediaEntry(LinaMediaKind.story,s.title,s.level,'${s.context} ${s.lines.expand((p)=>p).join(' ')}',
      ()=>AcademyStoryPage(l:l,story:s),status:academyStoryDone(l,s)?'تدريبات الفصل مكتملة':'قصة مع تدريب فهم'));
  }
  for(final e in linaRadioEpisodes){
    entries.add(LinaMediaEntry(LinaMediaKind.radio,e.title,e.level,'${e.de} ${e.ar}',
      ()=>AcademyRadioPage(l:l,episode:e),status:switch(academyLastAnswer(l,'radio',e.id)){
        true=>'إجابة الفهم صحيحة',false=>'راجع سؤال الفهم',null=>'حلقة بصوت الجهاز',
      }));
  }
  return entries;
}
bool linaMediaMatches(LinaMediaEntry entry,String level,LinaMediaKind? kind,String query){
  return (level=='all'||entry.level==level)&&(kind==null||entry.kind==kind)
    &&'${entry.title} ${entry.searchText}'.toLowerCase().contains(query.trim().toLowerCase());
}
class LinaMediaCenter extends StatefulWidget{
  const LinaMediaCenter({super.key,required this.l,this.initialLevel,this.loader=LinaMediaCatalog.load});
  final Learning l;
  final String? initialLevel;
  final Future<LinaMediaCatalog> Function() loader;
  @override State<LinaMediaCenter> createState()=>_LinaMediaCenterState();
}
class _LinaMediaCenterState extends State<LinaMediaCenter>{
  late String level=widget.initialLevel??widget.l.level;
  late Future<LinaMediaCatalog> catalog=widget.loader();
  LinaMediaKind? kind;
  String query='';
  Future<void> open(Widget page)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>page));
    if(mounted)setState((){});
  }
  String label(LinaMediaKind k)=>switch(k){
    LinaMediaKind.video=>'الفيديو',LinaMediaKind.audio=>'الاستماع',
    LinaMediaKind.story=>'القصص',LinaMediaKind.radio=>'الراديو',
  };
  IconData icon(LinaMediaKind k)=>switch(k){
    LinaMediaKind.video=>Icons.movie_outlined,LinaMediaKind.audio=>Icons.headphones_rounded,
    LinaMediaKind.story=>Icons.auto_stories_outlined,LinaMediaKind.radio=>Icons.radio_outlined,
  };
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Lina Media Center')),
    body:GlassBackdrop(child:FutureBuilder<LinaMediaCatalog>(future:catalog,builder:(context,snap){
      final all=linaMediaEntries(widget.l,snap.data??const LinaMediaCatalog([],[]));
      final visible=all.where((e)=>linaMediaMatches(e,level,kind,query)).toList();
      final count=widget.l.replyCards.keys.where((k)=>k.startsWith('media:')).length;
      return ListView(padding:const EdgeInsets.all(16),children:[
        LinaCoach(title:'شاهد واستمع واقرأ',message:'ابحث عن محتوى يناسب مستواك، وأظهر الترجمة عند الحاجة. احفظ العبارات التي تريد مراجعتها لاحقًا.',mood:'welcome'),
        const SizedBox(height:10),
        GlassPanel(child:ListTile(key:const ValueKey('media:saved'),contentPadding:EdgeInsets.zero,
          leading:Icon(Icons.bookmark_outline,color:auroraAccent(context)),
          title:const Text('عباراتي المحفوظة'),subtitle:caption('$count عبارة في بطاقات المراجعة'),
          trailing:const Icon(Icons.chevron_left),onTap:()=>open(LinaMediaSavedPage(l:widget.l)))),
        const SizedBox(height:8),
        TextField(onChanged:(v)=>setState(()=>query=v),decoration:const InputDecoration(
          prefixIcon:Icon(Icons.search),hintText:'ابحث بالعربية أو الألمانية')),
        const SizedBox(height:10),
        Wrap(spacing:6,children:[
          ChoiceChip(label:const Text('كل المستويات'),selected:level=='all',onSelected:(_)=>setState(()=>level='all')),
          for(final band in Learning.levels)ChoiceChip(label:Text(band),selected:level==band,onSelected:(_)=>setState(()=>level=band)),
        ]),
        Wrap(spacing:6,children:[
          ChoiceChip(label:const Text('الكل'),selected:kind==null,onSelected:(_)=>setState(()=>kind=null)),
          for(final k in LinaMediaKind.values)ChoiceChip(key:ValueKey('media:kind:${k.name}'),
            label:Text(label(k)),selected:kind==k,onSelected:(_)=>setState(()=>kind=k)),
        ]),
        const SizedBox(height:10),
        if(snap.connectionState!=ConnectionState.done)const LinearProgressIndicator(),
        if(snap.hasError)...[
          caption('تعذّر تحميل فهرس الفيديو والصوت. القصص والراديو متاحان.'),
          TextButton(onPressed:()=>setState(()=>catalog=widget.loader()),child:const Text('أعد المحاولة')),
        ],
        caption('${visible.length} محتوى مطابق'),
        if(visible.isEmpty)const Text('لا يوجد محتوى مطابق. جرّب كل المستويات أو عبارة بحث أخرى.'),
        for(final e in visible)Padding(padding:const EdgeInsets.only(top:8),child:GlassPanel(
          child:ListTile(contentPadding:EdgeInsets.zero,
            leading:e.art==null?Icon(icon(e.kind),color:auroraAccent(context)):ClipRRect(borderRadius:BorderRadius.circular(8),
              child:Image.asset('assets/${e.art}',width:60,height:48,fit:BoxFit.cover,
                errorBuilder:(_,__,___)=>Icon(icon(e.kind),color:auroraAccent(context)))),
            title:Text(e.title),subtitle:caption('${label(e.kind)} · ${e.level} · ${e.status}'),
            trailing:const Icon(Icons.chevron_left),onTap:()=>open(e.open())))),
        const SizedBox(height:12),
        TextButton.icon(onPressed:()=>open(StudioLibrary(l:widget.l,initialLevel:level=='all'?widget.l.level:level)),
          icon:const Icon(Icons.library_books_outlined),label:const Text('مكتبة القراءة ومرجع القواعد')),
        caption('الفيديوهات رسوم توضيحية بصوت بشري، ونصوصها مرجعية غير متزامنة. حلقات الراديو بصوت الجهاز. المحتوى المدمج يعمل دون إنترنت؛ صوت الجهاز يعتمد على الأصوات المثبتة.'),
      ]);
    })));
}
