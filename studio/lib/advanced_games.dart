part of 'main.dart';

// These games use actual curriculum data; no changes to lesson grades.
class MemoryBoard {
  MemoryBoard(this.words,{int seed=1}):deck=List<int>.generate(words.length*2,(i)=>i)..shuffle(math.Random(seed));
  final List<Lexeme> words;final List<int> deck;
  final matched=<int>{};int? first,second;int attempts=0;
  bool get awaiting=>second!=null;
  bool get complete=>matched.length==deck.length;
  bool exposed(int i)=>matched.contains(i)||i==first||i==second;
  bool get pairCorrect=>first!=null&&second!=null&&deck[first!]~/2==deck[second!]~/2;
  void reveal(int i){
    if(i<0||i>=deck.length||awaiting||exposed(i))return;
    if(first==null){first=i;return;}
    second=i;attempts++;
    if(pairCorrect){matched.add(first!);matched.add(second!);first=null;second=null;}
  }
  void closePair(){if(awaiting){first=null;second=null;}}
  String label(int i)=>deck[i].isEven?words[deck[i]~/2].de:words[deck[i]~/2].ar;
}
class MemoryGame extends StatefulWidget{
  const MemoryGame({super.key,required this.words,this.seed=1});final List<Lexeme> words;final int seed;
  @override State<MemoryGame> createState()=>_MemoryGameState();
}
class _MemoryGameState extends State<MemoryGame>{
  late final board=MemoryBoard(widget.words,seed:widget.seed);
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('ذاكرة الكلمات')),body:ListView(padding:const EdgeInsets.all(16),children:[
    Row(children:[Expanded(child:progress(board.matched.length/board.deck.length)),const SizedBox(width:12),caption('${board.matched.length~/2} / ${widget.words.length}')]),
    const SizedBox(height:14),
    Container(padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:navy,borderRadius:BorderRadius.circular(22)),child:Row(children:[LinaPortrait(size:66,mood:board.complete?'success':board.awaiting?'thinking':'welcome'),const SizedBox(width:10),Expanded(child:Text(board.complete?'رائع! وجدت كل الأزواج.':board.awaiting?'ليس الزوج الصحيح. احفظ مكانيهما ثم حاول مجددًا.':'اقلب بطاقتين، واحدة ألمانية والأخرى بمعناها العربي.',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w600)))])),
    const SizedBox(height:10),caption('${board.attempts} محاولة · ${board.matched.length~/2} زوج صحيح'),const SizedBox(height:12),
    GridView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),itemCount:board.deck.length,gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,crossAxisSpacing:9,mainAxisSpacing:9,childAspectRatio:1.55),itemBuilder:(context,i){
      final shown=board.exposed(i),done=board.matched.contains(i);
      return Semantics(button:true,label:shown?board.label(i):'بطاقة ${i+1} مخفية',child:Material(color:done?mint:shown?Colors.white:navy,borderRadius:BorderRadius.circular(18),child:InkWell(onTap:shown||board.awaiting?null:()=>setState(()=>board.reveal(i)),borderRadius:BorderRadius.circular(18),child:AnimatedSwitcher(duration:Duration(milliseconds:MediaQuery.of(context).disableAnimations?0:180),child:shown?Padding(key:ValueKey('shown-$i'),padding:const EdgeInsets.all(7),child:Center(child:Column(mainAxisSize:MainAxisSize.min,children:[if(done)const Icon(Icons.check_circle,color:teal,size:18),Flexible(child:Text(board.label(i),textDirection:board.deck[i].isEven?TextDirection.ltr:TextDirection.rtl,textAlign:TextAlign.center,style:const TextStyle(fontSize:15,fontWeight:FontWeight.w700)))]))):Center(key:ValueKey('hidden-$i'),child:const Icon(Icons.question_mark_rounded,color:gold,size:33))))));
    }),
    const SizedBox(height:16),
    if(board.awaiting)fullButton('اقلب البطاقتين مجددًا',()=>setState(board.closePair)),
    if(board.complete)fullButton('العودة للألعاب',()=>Navigator.pop(context,true))
  ]));
}

class SentencePuzzle{
  const SentencePuzzle(this.unit,this.index);
  final Unit unit;final int index;
  Exercise get question=>unit.steps[index];
}
List<SentencePuzzle> sentencePuzzles(Learning l,String level,{int seed=1,int count=5}){
  final pool=<SentencePuzzle>[];
  for(final u in l.forLevel(level)){for(int i=0;i<u.steps.length;i++){
    final q=u.steps[i];
    if(q.kind!='order'||q.options.length<3||q.options.length>10)continue;
    final expected=Exercise.normalize(q.answer).split(' ')..sort();
    final tokens=Exercise.normalize(q.options.join(' ')).split(' ')..sort();
    if(expected.join(' ')==tokens.join(' '))pool.add(SentencePuzzle(u,i));
  }}
  pool.shuffle(math.Random(seed));return pool.take(count).toList();
}
class SentenceGame extends StatefulWidget{
  const SentenceGame({super.key,required this.puzzles});final List<SentencePuzzle> puzzles;
  @override State<SentenceGame> createState()=>_SentenceGameState();
}
class _SentenceGameState extends State<SentenceGame>{
  int at=0,score=0;bool checked=false,finished=false;
  final chosen=<int>[];
  Exercise get q=>widget.puzzles[at].question;
  bool get correct=>q.accepts(chosen.map((i)=>q.options[i]).join(' '));
  @override Widget build(BuildContext context){
    if(finished)return Scaffold(appBar:AppBar(title:const Text('نتيجة الجولة')),body:ListView(padding:const EdgeInsets.all(20),children:[
      Center(child:LinaPortrait(size:145,mood:score==widget.puzzles.length?'success':'thinking')),heading('أكملت بناء الجمل!'),const SizedBox(height:14),glass(Column(children:[Text('$score / ${widget.puzzles.length}',style:const TextStyle(fontSize:38,fontWeight:FontWeight.w800,color:teal)),caption('إجابات صحيحة من المحاولة الأولى')])),const SizedBox(height:16),fullButton('العودة للألعاب',()=>Navigator.pop(context,true))]));
    return Scaffold(appBar:AppBar(title:const Text('مهندس الجمل')),body:ListView(padding:const EdgeInsets.all(18),children:[
      progress((at+(checked?1:0))/widget.puzzles.length),const SizedBox(height:10),caption('${at+1} / ${widget.puzzles.length} · ${widget.puzzles[at].unit.level}'),const SizedBox(height:16),heading('ابنِ الجملة الألمانية'),const SizedBox(height:10),Text(q.question),
      const SizedBox(height:14),glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[caption('جملتك'),const SizedBox(height:8),Directionality(textDirection:TextDirection.ltr,child:Wrap(spacing:6,runSpacing:6,children:chosen.isEmpty?[const Text('…')]:[for(int i=0;i<chosen.length;i++)InputChip(label:Text(q.options[chosen[i]]),onDeleted:checked?null:()=>setState(()=>chosen.removeAt(i))) ]))]),color:const Color(0xffe9edf8)),
      const SizedBox(height:14),Directionality(textDirection:TextDirection.ltr,child:Wrap(spacing:8,runSpacing:9,children:[for(int i=0;i<q.options.length;i++)ActionChip(label:Text(q.options[i]),onPressed:checked||chosen.contains(i)?null:()=>setState(()=>chosen.add(i)))])),
      if(checked)...[const SizedBox(height:16),glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[LinaPortrait(size:48,mood:correct?'success':'thinking'),const SizedBox(width:8),Expanded(child:heading(correct?'ترتيب صحيح!':'راجع ترتيب الكلمات'))]),Row(children:[Expanded(child:german(q.answer)),IconButton(onPressed:()=>speak(context,q.answer),icon:const Icon(Icons.volume_up_outlined),tooltip:'استمع')]),caption(q.why)]),color:correct?mint:const Color(0xffffeadc))]
    ]),bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(16),child:fullButton(checked?'متابعة':'تحقق من الجملة',checked?()=>setState((){if(at+1==widget.puzzles.length){finished=true;}else{at++;chosen.clear();checked=false;}}):chosen.length==q.options.length?()=>setState((){checked=true;if(correct){score++;HapticFeedback.lightImpact();}}):null))));
  }
}
