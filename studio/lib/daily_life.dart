part of 'main.dart';

class LifeGuide extends StatefulWidget{
  const LifeGuide({super.key,required this.l});final Learning l;
  @override State<LifeGuide> createState()=>_LifeGuideState();
}
class _LifeGuideState extends State<LifeGuide>{
  String group='all',query='';bool saving=false;
  Future<void> toggle(String id)async{
    if(saving)return;
    final wasSaved = widget.l.favorites.contains(id);
    setState(() {
      saving = true;
      if (wasSaved) { widget.l.favorites.remove(id); }
      else { widget.l.favorites.add(id); }
    });
    try{await widget.l.save();}catch(_){
      if (wasSaved) { widget.l.favorites.add(id); }
      else { widget.l.favorites.remove(id); }
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذر حفظ المفضلة.')));}
    if(mounted)setState(()=>saving=false);
  }
  @override Widget build(BuildContext context){
    final q=query.toLowerCase().trim();
    final groups=phraseGroups.where((g)=>group=='all'||group=='saved'||group==g.id);
    final visible=groups.expand((g)=>g.phrases.asMap().entries.map((p)=>(group:g,id:'${g.id}:${p.key}',de:p.value[0],ar:p.value[1]))).where((p)=>(group!='saved'||widget.l.favorites.contains(p.id))&&('${p.de} ${p.ar} ${p.group.name}').toLowerCase().contains(q)).toList();
    return Scaffold(appBar:AppBar(title:const Text('دليل الحياة في ألمانيا')),body:SafeArea(child:ListView(padding:const EdgeInsets.all(18),children:[
      Container(clipBehavior:Clip.antiAlias,decoration:BoxDecoration(borderRadius:BorderRadius.circular(24),color:navy),child:Stack(children:[
        Positioned.fill(child:berlinPicture(height:150)),
        Positioned.fill(child:DecoratedBox(decoration:BoxDecoration(gradient:LinearGradient(colors:[navy.withValues(alpha:.65),navy.withValues(alpha:.95)])))),
        const Padding(padding:EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('الألمانية في جيبك',style:TextStyle(fontSize:24,fontWeight:FontWeight.w800,color:Colors.white)),SizedBox(height:5),Text('احفظ العبارة لتظهر في بطاقات المراجعة',style:TextStyle(color:Colors.white70,fontSize:13))]))
      ])),const SizedBox(height:14),
      TextField(onChanged:(v)=>setState(()=>query=v),decoration:InputDecoration(prefixIcon:const Icon(Icons.search),hintText:'ابحث بالعربية أو الألمانية',filled:true,fillColor:Theme.of(context).colorScheme.surfaceContainerHigh,border:OutlineInputBorder(borderRadius:BorderRadius.circular(16)))),
      const SizedBox(height:10),
      Wrap(spacing:6,runSpacing:4,children:[for(final entry in [('all','الكل'),('saved','المفضلة'),...phraseGroups.map((g)=>(g.id,g.name))])ChoiceChip(label:Text(entry.$2),selected:group==entry.$1,onSelected:(_)=>setState(()=>group=entry.$1))]),
      const SizedBox(height:12),caption('${visible.length} عبارة'),
      if(visible.isEmpty)const Padding(padding:EdgeInsets.all(20),child:Text('لا توجد عبارات مطابقة.')),
      for(final p in visible)Padding(padding:const EdgeInsets.only(bottom:9),child:panel(Row(children:[IconButton.filledTonal(onPressed:()=>speak(context,p.de),icon:const Icon(Icons.volume_up_rounded),tooltip:'استمع'),const SizedBox(width:8),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[caption(p.group.name),german(p.de,size:16),const SizedBox(height:5),Text(p.ar)])),IconButton(onPressed:saving?null:()=>toggle(p.id),icon:Icon(widget.l.favorites.contains(p.id)?Icons.bookmark_rounded:Icons.bookmark_border_rounded,color:auroraAccent(context)),tooltip:widget.l.favorites.contains(p.id)?'إزالة من المفضلة والبطاقات':'حفظ العبارة')]),padding:const EdgeInsets.all(10))),
    ])));
  }
}
class DailyHub extends StatefulWidget {
  const DailyHub({super.key,required this.l});
  final Learning l;
  @override
  State<DailyHub> createState() => _DailyHubState();
}

class _DailyHubState extends State<DailyHub> {
  bool opening = false;
  Learning get l => widget.l;

  Future<void> start() async {
    if (opening) return;
    final now = DateTime.now();
    final key = l.challengeKey(now);
    final items = l.startChallenge(now);
    if (items.isEmpty) {
      setState(() {});
      return;
    }
    setState(() => opening = true);
    try {
      await l.save();
    } catch (_) {
      if (mounted) {
        setState(() => opening = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر حفظ التحدي. حاول مجددًا.')));
      }
      return;
    }
    if (!mounted) return;
    await Navigator.push(context, MaterialPageRoute(builder: (_) => ExercisePage(
      l:l, items:items.map((r) => QuestionRef(l.byId(r.unit)!, r.index)).toList(),
      challengeKey:key,
    )));
    if (mounted) setState(() => opening = false);
  }

  @override
  Widget build(BuildContext context) {
    final key=l.challengeKey(), score=l.challenges[key];
    final draft=l.activeChallenge(key);
    final answered = draft == null ? 0 : (draft['journal'] as List).length;
    final history = l.challenges.entries.where((v)=>v.key != key).toList()
        ..sort((a,b)=>b.key.compareTo(a.key));
    return Scaffold(appBar:AppBar(title:const Text('تحدي اليوم')),
      body:SafeArea(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:600),
        child:ListView(padding:const EdgeInsets.fromLTRB(18,8,18,24), children:[
          Container(padding:const EdgeInsets.all(22),
            decoration:BoxDecoration(borderRadius:BorderRadius.circular(26),
              gradient:const LinearGradient(begin:Alignment.topRight,end:Alignment.bottomLeft,colors:[navy,teal])),
            child:Column(children:[
              CircleAvatar(radius:32,backgroundColor:gold,
                child:Icon(score==null?Icons.bolt_rounded:Icons.emoji_events_rounded,size:38,color:navy)),
              const SizedBox(height:14),
              Text(score!=null?'أكملت تحدي اليوم!':draft!=null?'أكمل من حيث توقفت':'خمس خطوات نحو هدفك',
                textAlign:TextAlign.center,style:const TextStyle(color:Colors.white,fontSize:23,fontWeight:FontWeight.w800)),
              const SizedBox(height:8),
              Text(score!=null?'أجبت عن $score من 5 أسئلة بشكل صحيح':
                draft!=null?'حُفظت إجاباتك على $answered من 5 أسئلة':'خمسة أسئلة من مستواك، تبدأ بما حان وقت مراجعته.',
                textAlign:TextAlign.center,style:const TextStyle(color:Colors.white,fontSize:14)),
              const SizedBox(height:18),
              Row(textDirection: TextDirection.ltr, children:[
                for (int i=0;i<5;i++) Expanded(child:Padding(padding:const EdgeInsets.symmetric(horizontal:3),
                  child:Container(height:7,decoration:BoxDecoration(
                    color: i < (score!=null?5:answered) ? gold : Colors.white30, borderRadius:BorderRadius.circular(5))))),
              ]),
              const SizedBox(height:18),badge(l.level,color:Colors.white),
            ])),
          const SizedBox(height:16),
          fullButton(score!=null?'العودة للرئيسية':draft!=null?'استكمل التحدي':'ابدأ التحدي',
            opening ? null : score!=null ? () => Navigator.pop(context) : start,
            icon:score!=null?Icons.home_outlined:Icons.play_arrow_rounded),
          const SizedBox(height:14),
          panel(Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Icon(Icons.history_rounded,color:auroraAccent(context)), const SizedBox(width:10),
            Expanded(child:Text(score!=null?'ستجد الأسئلة التي أخطأت فيها في «دفتر أخطائي». يتجدّد التحدّي غدًا.':
              'يمكنك الخروج والعودة في اليوم نفسه. تُحفظ نتيجة واحدة لكل مستوى، ولا يُحتسب التحدّي درسًا.',
              style:TextStyle(fontSize:14,height:1.65,color:auroraInk(context)))),
          ]),color:mint),
          if(history.isNotEmpty)...[
            const SizedBox(height:22),heading('نتائجك السابقة'),const SizedBox(height:9),
            for(final entry in history.take(7))
              Padding(padding:const EdgeInsets.only(bottom:8),child:panel(Row(children:[
                badge(entry.key.split(':').last),const SizedBox(width:12),
                Expanded(child:Text(entry.key.split(':').first,textDirection:TextDirection.ltr)),
                Text('${entry.value} / 5',textDirection:TextDirection.ltr,
                  style:TextStyle(fontWeight:FontWeight.bold,color:auroraAccent(context))),
              ]))),
          ],
        ])))));
  }
}
