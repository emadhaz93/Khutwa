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
            ListTile(leading: const Icon(Icons.headphones_rounded, color: teal),
              title: const Text('حوارات مسموعة'), subtitle: const Text('صوت بشري مع ترجمة · دون إنترنت'),
              trailing: const Icon(Icons.chevron_left), onTap: () => visit(const ListeningLibrary())),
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
