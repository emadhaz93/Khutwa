part of 'main.dart';

class Lexeme {
  const Lexeme({required this.de,required this.ar,required this.level,this.plural='',this.example='',this.translation='',this.unit});
  final String de,ar,level,plural,example,translation;final Unit? unit;
  String get key=>'lex:'+de.toLowerCase().trim()+'|'+ar.trim();
}
List<Lexeme> lexicon(Learning l){
  final map=<String,Lexeme>{};
  for(final r in nounLexicon){
    final w=Lexeme(level:r[0],de:'${r[1]} ${r[2]}',plural:r[3],ar:r[4],example:r[5],translation:r[6]);
    map[w.key]=w;
  }
  for(final u in l.units){
    for(final w in u.words){
      if(w.length<2||w[0].trim().isEmpty||w[1].trim().isEmpty)continue;
      final entry=Lexeme(de:w[0],ar:w[1],level:u.level,unit:u);
      if(!map.containsKey(entry.key)){map[entry.key]=entry;}
    }
  }
  return map.values.toList();
}
class LexiconPage extends StatefulWidget {
  const LexiconPage({super.key,required this.l});final Learning l;
  @override State<LexiconPage> createState()=>_LexiconPageState();
}
class _LexiconPageState extends State<LexiconPage>{
  String level='all',query='';bool saved=false,busy=false;
  late final entries=lexicon(widget.l);
  Future<void> toggle(Lexeme w)async{
    if(busy)return;
    setState((){busy=true;if(!widget.l.favorites.add(w.key))widget.l.favorites.remove(w.key);});
    try{await widget.l.save();}catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذر حفظ الكلمة.')));}
    if(mounted)setState(()=>busy=false);
  }
  @override Widget build(BuildContext context){
    final q=query.trim().toLowerCase();
    final visible=entries.where((w)=>(level=='all'||w.level==level)&&(!saved||widget.l.favorites.contains(w.key))&&[w.de,w.ar,w.plural].join(' ').toLowerCase().contains(q)).toList();
    return Scaffold(appBar:AppBar(title:const Text('قاموس خطوة')),body:Column(children:[
      Padding(padding:const EdgeInsets.fromLTRB(16,8,16,8),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        glass(Row(children:[const CircleAvatar(radius:25,backgroundColor:mint,child:Icon(Icons.translate_rounded,color:teal,size:27)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('الألمانية في متناول يدك'),caption('${entries.length} مدخلًا مميزًا باللفظ والمعنى · دون إنترنت')]))])),
        const SizedBox(height:10),TextField(onChanged:(v)=>setState(()=>query=v),decoration:InputDecoration(prefixIcon:const Icon(Icons.search),hintText:'ابحث بالعربية أو الألمانية',filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(16)))),
        const SizedBox(height:7),Wrap(spacing:5,runSpacing:2,children:[ChoiceChip(label:const Text('الكل'),selected:level=='all',onSelected:(_)=>setState(()=>level='all')),for(final v in Learning.levels)ChoiceChip(label:Text(v),selected:v==level,onSelected:(_)=>setState(()=>level=v))]),
        Row(children:[Expanded(child:caption('${visible.length} نتيجة')),FilterChip(label:const Text('المحفوظة'),avatar:const Icon(Icons.bookmark_outline,size:16),selected:saved,onSelected:(v)=>setState(()=>saved=v))])
      ])),
      Expanded(child:visible.isEmpty?const Center(child:Text('لا توجد كلمات مطابقة.')):ListView.builder(padding:const EdgeInsets.fromLTRB(16,0,16,18),itemCount:visible.length,itemBuilder:(context,i){
        final w=visible[i];return Padding(padding:const EdgeInsets.only(bottom:8),child:glass(ExpansionTile(tilePadding:EdgeInsets.zero,childrenPadding:const EdgeInsets.fromLTRB(4,0,4,10),title:Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[german(w.de,size:17),Text(w.ar,style:const TextStyle(fontSize:13))])),IconButton(onPressed:()=>speak(context,w.de),tooltip:'استمع للكلمة',icon:const Icon(Icons.volume_up_outlined,color:teal)),IconButton(onPressed:busy?null:()=>toggle(w),tooltip:'حفظ الكلمة',icon:Icon(widget.l.favorites.contains(w.key)?Icons.bookmark:Icons.bookmark_outline,color:teal))]),subtitle:caption(w.level),children:[
          if(w.example.isNotEmpty)...[if(w.plural.isNotEmpty)Align(alignment:AlignmentDirectional.centerStart,child:german('Plural: ${w.plural}',size:15)),const SizedBox(height:7),panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[german(w.example,size:16),Text(w.translation),TextButton.icon(onPressed:()=>speak(context,w.example),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع للمثال'))]))],
          if(w.unit!=null)OutlinedButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>BriefPage(l:widget.l,unit:w.unit!))),icon:const Icon(Icons.menu_book_outlined),label:const Text('افتح الدرس المرتبط'))
        ]),padding:const EdgeInsets.symmetric(horizontal:10,vertical:3)));
      }))
    ]));
  }
}

List<Lexeme> gameWords(Learning l,String level,{int seed=1,int count=4}){
  final pool=lexicon(l).where((w)=>w.level==level).toList();
  if(pool.isEmpty||count<=0)return [];
  final start=seed.abs()%pool.length;
  final de=<String>{},ar=<String>{},result=<Lexeme>[];
  for(final w in [...pool.skip(start),...pool.take(start)]){
    if(de.contains(w.de.toLowerCase())||ar.contains(w.ar))continue;
    de.add(w.de.toLowerCase());ar.add(w.ar);result.add(w);if(result.length==count)break;
  }
  return result;
}
class GamesHub extends StatefulWidget{
  const GamesHub({super.key,required this.l});final Learning l;
  @override State<GamesHub> createState()=>_GamesHubState();
}
class _GamesHubState extends State<GamesHub>{
  late String level=widget.l.level;
  int round=0;
  Future<void> play(bool audio)async{
    final words=gameWords(widget.l,level,seed:DateTime.now().millisecondsSinceEpoch+round++,count:6);
    if(words.length<4)return;
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>audio?WordSoundGame(words:words):WordMatchGame(words:words.take(4).toList())));
  }
  Future<void> memory()async{final words=gameWords(widget.l,level,seed:DateTime.now().millisecondsSinceEpoch+round++,count:4);if(words.length<4)return;await Navigator.push(context,MaterialPageRoute(builder:(_)=>MemoryGame(words:words,seed:round)));}
  Future<void> sentences()async{final puzzles=sentencePuzzles(widget.l,level,seed:DateTime.now().millisecondsSinceEpoch+round++);if(puzzles.isEmpty){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('لا توجد جمل ترتيب مناسبة في هذا المستوى حاليًا.')));return;}await Navigator.push(context,MaterialPageRoute(builder:(_)=>SentenceGame(puzzles:puzzles)));}
  Future<void> brain(bool spelling)async{
    final seed=DateTime.now().millisecondsSinceEpoch+round++;
    final questions=spelling?spellingRound(widget.l,level,seed:seed):gapRound(widget.l,level,seed:seed);
    if(questions.isEmpty){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('لا توجد أسئلة مناسبة في هذا المستوى.')));return;}
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>BrainRound(title:spelling?'الكلمة الناقصة':'إكمال الفراغ',questions:questions)));
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('مختبر الألعاب')),body:ListView(padding:const EdgeInsets.all(18),children:[
    Container(padding:const EdgeInsets.all(22),decoration:BoxDecoration(borderRadius:BorderRadius.circular(24),gradient:const LinearGradient(colors:[navy,deepTeal])),child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(Icons.sports_esports_rounded,color:gold,size:43),SizedBox(height:10),Text('تعلّم، العب، وتذكّر!',style:TextStyle(fontSize:26,fontWeight:FontWeight.w800,color:Colors.white)),SizedBox(height:7),Text('جولات قصيرة بكلمات من أكاديمية خطوة.',style:TextStyle(color:Colors.white70))])),
    const SizedBox(height:13),heading('اختر المستوى'),Wrap(spacing:6,children:Learning.levels.map((v)=>ChoiceChip(label:Text(v),selected:v==level,onSelected:(_)=>setState(()=>level=v))).toList()),const SizedBox(height:14),
    gameTile('جسر الكلمات','طابق الكلمات الألمانية مع معانيها العربية.',Icons.extension_rounded,const Color(0xffe0f3ea),()=>play(false)),
    const SizedBox(height:10),gameTile('أذن ألمانية','استمع للكلمة واختر معناها الصحيح.',Icons.headphones_rounded,const Color(0xffffebd2),()=>play(true)),
    const SizedBox(height:10),gameTile('ذاكرة الكلمات','اقلب البطاقات المخفية واعثر على الأزواج.',Icons.style_rounded,const Color(0xffe7e3fb),memory),
    const SizedBox(height:10),gameTile('مهندس الجمل','رتّب الكلمات لبناء جملة من منهجك.',Icons.construction_rounded,const Color(0xffe0f3ea),sentences),
    const SizedBox(height:10),gameTile('الكلمة الناقصة','اختر الحرف الناقص باستخدام المعنى، ثم استمع للنطق.',Icons.spellcheck_rounded,const Color(0xffffebd2),()=>brain(true)),
    const SizedBox(height:10),gameTile('إكمال الفراغ','تحديات من المنهج مع أولوية لأخطائك ومراجعاتك.',Icons.psychology_alt_rounded,const Color(0xffe7e3fb),()=>brain(false)),
    const SizedBox(height:10),gameTile('مغامرة المدينة','استمع إلى الاتجاهات وحرّك شخصيتك على خريطة تفاعلية.',Icons.map_outlined,const Color(0xffe0f3ea),()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>CityRouteGame(level:level)))),
    const SizedBox(height:10),gameTile('سوق خطوة','املأ سلة التسوق ونفذ الطلب ضمن الميزانية.',Icons.shopping_basket_outlined,const Color(0xffffebd2),()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>MarketGame(level:level)))),
    const SizedBox(height:13),caption('هذه جولات تدريب مستقلة؛ لا تغيّر نتائج الدروس أو مواعيد المراجعة.')
  ]));
  Widget gameTile(String title,String desc,IconData icon,Color bg,VoidCallback tap)=>glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[CircleAvatar(radius:28,backgroundColor:bg,child:Icon(icon,size:30,color:ink)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading(title),caption(desc)]))]),const SizedBox(height:12),fullButton('العب الآن',tap,icon:Icons.play_arrow_rounded)]));
}
class WordMatchGame extends StatefulWidget {
  const WordMatchGame({super.key,required this.words,this.sessionMode=false});final List<Lexeme> words;final bool sessionMode;
  @override State<WordMatchGame> createState()=>_WordMatchGameState();
}
class _WordMatchGameState extends State<WordMatchGame>{
  int? selected;int mistakes=0;String feedback='اختر كلمة ألمانية ثم معناها.';final matched=<int>{};
  late final rightOrder=List<int>.generate(widget.words.length,(i)=>i).reversed.toList();
  void choose(int i){
    if(selected==null||matched.contains(i))return;
    setState((){
      if(selected==i){matched.add(i);feedback='أحسنت! زوج صحيح.';HapticFeedback.lightImpact();}
      else{mistakes++;feedback='حاول مرة أخرى.';}
      selected=null;
    });
  }
  @override Widget build(BuildContext context){
    final n=widget.words.length,done=matched.length==n;
    return Scaffold(appBar:AppBar(title:const Text('جسر الكلمات')),body:ListView(padding:const EdgeInsets.all(16),children:[
      progress(matched.length/n),const SizedBox(height:10),caption('${matched.length} / $n أزواج · $mistakes محاولات غير صحيحة'),const SizedBox(height:15),
      heading(done?'أكملت الجولة!':'اربط كل كلمة بمعناها'),const SizedBox(height:8),
      Text(feedback,style:const TextStyle(color:teal,fontWeight:FontWeight.w700)),const SizedBox(height:15),
      Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Expanded(child:Column(children:[for(int i=0;i<n;i++)tile(widget.words[i].de,matched.contains(i),selected==i,()=>setState(()=>selected=i),true)])),
        const SizedBox(width:9),
        Expanded(child:Column(children:[for(final i in rightOrder)tile(widget.words[i].ar,matched.contains(i),false,()=>choose(i),false)]))
      ]),
      if(done)...[const SizedBox(height:18),fullButton(widget.sessionMode?'أكمل المغامرة':'جولة أخرى',()=>Navigator.pop(context,true))]
    ]));
  }
  Widget tile(String label,bool done,bool active,VoidCallback tap,bool germanSide)=>Padding(padding:const EdgeInsets.only(bottom:9),child:InkWell(onTap:done?null:tap,borderRadius:BorderRadius.circular(16),child:AnimatedContainer(duration:const Duration(milliseconds:160),constraints:const BoxConstraints(minHeight:80),width:double.infinity,padding:const EdgeInsets.all(9),decoration:BoxDecoration(color:done?mint:active?const Color(0xffc7e7f4):Colors.white,borderRadius:BorderRadius.circular(16),border:Border.all(color:active?teal:line,width:active?2:1)),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[if(done)const Icon(Icons.check_circle,color:teal,size:18),Text(label,textDirection:germanSide?TextDirection.ltr:TextDirection.rtl,textAlign:TextAlign.center,style:const TextStyle(fontSize:15,fontWeight:FontWeight.w700))]))));
}
class WordSoundGame extends StatefulWidget{
  const WordSoundGame({super.key,required this.words});final List<Lexeme> words;
  @override State<WordSoundGame> createState()=>_WordSoundGameState();
}
class _WordSoundGameState extends State<WordSoundGame>{
  int at=0,score=0;String? pick;bool show=false,finished=false;
  @override Widget build(BuildContext context){
    final w=widget.words[at];
    final options=[w.ar,...widget.words.where((v)=>v.key!=w.key).map((v)=>v.ar).take(3)];
    final rotated=[...options.skip(at%options.length),...options.take(at%options.length)];
    return Scaffold(appBar:AppBar(title:const Text('أذن ألمانية')),body:ListView(padding:const EdgeInsets.all(18),children:[
      progress(finished?1:at/widget.words.length),const SizedBox(height:15),
      if(finished)...[const Icon(Icons.emoji_events_rounded,color:teal,size:80),heading('أكملت تدريب الاستماع'),Text('$score / ${widget.words.length}',style:const TextStyle(fontSize:35,fontWeight:FontWeight.bold)),fullButton('العودة للألعاب',()=>Navigator.pop(context))]
      else ...[heading('ما معنى الكلمة التي تسمعها؟'),const SizedBox(height:16),Center(child:IconButton.filled(onPressed:()=>speak(context,w.de),style:IconButton.styleFrom(minimumSize:const Size(90,90),backgroundColor:teal),icon:const Icon(Icons.volume_up_rounded,color:Colors.white,size:46),tooltip:'استمع للكلمة')),TextButton(onPressed:()=>setState(()=>show=true),child:const Text('أظهر الكلمة إذا لم يتوفر الصوت')),if(show)Center(child:german(w.de,size:24)),const SizedBox(height:15),
      for(final option in rotated)Padding(padding:const EdgeInsets.only(bottom:8),child:InkWell(onTap:pick!=null?null:()=>setState((){pick=option;if(option==w.ar)score++;}),child:glass(Row(children:[Icon(pick!=null&&option==w.ar?Icons.check_circle:pick==option?Icons.cancel:Icons.radio_button_unchecked,color:teal),const SizedBox(width:10),Expanded(child:Text(option))]),color:pick!=null&&option==w.ar?mint:pick==option?const Color(0xffffe9dc):Colors.white))),
      if(pick!=null)...[caption('${w.de} — ${w.ar}'),const SizedBox(height:12),fullButton('متابعة',()=>setState((){if(at+1==widget.words.length){finished=true;}else{at++;pick=null;show=false;}}))]]
    ]));
  }
}
