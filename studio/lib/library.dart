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
    final readings = l.forLevel(level, reading: true).where((u) =>
      [u.title, u.subtitle, ...u.pairs.expand((p) => p), ...u.words.expand((w) => w)]
          .join(' ').toLowerCase().contains(query)).toList();
    return Scaffold(appBar: AppBar(title: const Text('مكتبة خطوة')), body: SafeArea(child: Center(
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(padding: const EdgeInsets.fromLTRB(18, 6, 18, 28), children: [
          Material(color: mint, borderRadius: BorderRadius.circular(18), child: Column(children: [
            ListTile(leading: const Icon(Icons.auto_stories_outlined,color:teal),title:const Text('منهج لينا الخاص'),subtitle:const Text('خطوات لينا الخمس · دروس أصلية'),trailing:const Icon(Icons.chevron_left),onTap:()=>visit(LinaMethodHub(l:l))),
            const Divider(height: 1, indent: 16, endIndent: 16),
            ListTile(leading: const Icon(Icons.headphones_rounded, color: teal),
              title: const Text('حوارات مسموعة'), subtitle: const Text('صوت بشري مع ترجمة · دون إنترنت'),
              trailing: const Icon(Icons.chevron_left), onTap: () => visit(const ListeningLibrary())),
            const Divider(height: 1, indent: 16, endIndent: 16),
            ListTile(leading: const Icon(Icons.video_library_outlined, color: teal),
              title: const Text('دروس مصوّرة'), subtitle: const Text('فيديوهات تعليمية بالتسجيلات الأصلية'),
              trailing: const Icon(Icons.chevron_left), onTap: () => visit(const IllustratedVideoLibrary())),
            const Divider(height: 1, indent: 16, endIndent: 16),
            ListTile(leading: const Icon(Icons.school_outlined, color: teal),
              title: const Text('مرجع القواعد'),
              subtitle: const Text('شرح الدروس بحسب المستوى والموضوع'),
              trailing: const Icon(Icons.chevron_left), onTap: () => visit(GrammarLibrary(l: l, initialLevel: level))),
            const Divider(height: 1, indent: 16, endIndent: 16),
            ListTile(leading: const Icon(Icons.bookmarks_outlined, color: teal),
              title: const Text('دليل الحياة في ألمانيا'),
              subtitle: Text('48 عبارة · ${l.favorites.length} في المفضلة'),
              trailing: const Icon(Icons.chevron_left), onTap: () => visit(LifeGuide(l: l))),
          ])),
          const SizedBox(height: 18),
          Row(children: [Expanded(child: heading('قصص ومقالات')),
            LevelMenu(value: level, onPick: (v) => setState(() => level = v))]),
          const SizedBox(height: 8),
          TextField(onChanged: (s) => setState(() => query = s.toLowerCase().trim()),
            decoration: InputDecoration(prefixIcon: const Icon(Icons.search),hintText:'ابحث بالعربية أو الألمانية',
              filled: true, fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: line)))),
          const SizedBox(height: 12),
          if (readings.isEmpty) caption('لا توجد قراءة مطابقة في هذا المستوى.'),
          for (final u in readings) Padding(padding: const EdgeInsets.only(bottom: 10),
            child: Material(color: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17),side: const BorderSide(color:line)),
              child: InkWell(borderRadius: BorderRadius.circular(17), onTap: () => visit(BriefPage(l: l, unit: u)),
                child: Padding(padding: const EdgeInsets.all(14), child: Row(children: [
                  Icon(l.completed.containsKey(u.id) ? Icons.check_circle : Icons.auto_stories, color: teal),
                  const SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,children:[
                    caption(u.kind == 'story' ? 'قصة' : 'مقال'), heading(u.title), german(u.subtitle, size: 14),
                  ])), const Icon(Icons.chevron_left, color: muted),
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
