part of 'main.dart';

class BrainTile{
  const BrainTile(this.pair,this.german,this.text);
  final int pair;
  final bool german;
  final String text;
}
List<BrainTile> brainBoard(List<MemoryWord> words,int seed){
  final tiles=<BrainTile>[
    for(final e in words.indexed)...[BrainTile(e.$1,true,e.$2.de),BrainTile(e.$1,false,e.$2.ar)]
  ];
  return tiles..shuffle(math.Random(seed));
}
class BrainRound{
  BrainRound(this.tiles);
  final List<BrainTile> tiles;
  final matched=<int>{};
  final open=<int>[];
  int turns=0;
  bool get done=>tiles.isNotEmpty&&matched.length==tiles.length;
  bool get waiting=>open.length==2;
  bool flip(int i){
    if(i<0||i>=tiles.length||waiting||matched.contains(i)||open.contains(i))return false;
    open.add(i);
    if(open.length==2){
      turns++;
      if(tiles[open[0]].pair==tiles[open[1]].pair&&tiles[open[0]].german!=tiles[open[1]].german){
        matched.addAll(open);open.clear();
      }
    }
    return true;
  }
  void closeWrong(){if(waiting)open.clear();}
}
String brainBestKey(String level,int pairs)=>'studio.brain.best.v1.$level.$pairs';
Future<void> saveBrainBest(Learning l,String level,int pairs,BrainRound round)async{
  if(!round.done||round.tiles.length!=2*pairs||round.turns<pairs||![4,6].contains(pairs))return;
  final key=brainBestKey(level,pairs),prev=l.prefs.getInt(key);
  if(prev==null||round.turns<prev){
    if(!await l.prefs.setInt(key,round.turns))throw StateError('Save failed');
  }
}
class AcademyBrainGame extends StatefulWidget{
  const AcademyBrainGame({super.key,required this.l});
  final Learning l;
  @override State<AcademyBrainGame> createState()=>_AcademyBrainGameState();
}
class _AcademyBrainGameState extends State<AcademyBrainGame>{
  late String level=widget.l.level;
  int pairs=4,serial=0;
  late int seed=math.Random().nextInt(1<<30);
  late BrainRound round=make();
  bool busy=false;
  String error='';
  BrainRound make(){
    final pool=memoryWords(widget.l,level);
    if(pool.length<pairs)return BrainRound([]);
    final start=(serial*pairs)%pool.length;
    return BrainRound(brainBoard(List.generate(pairs,(i)=>pool[(start+i)%pool.length]),seed+serial));
  }
  void reset({String? band,int? count}){
    if(busy)return;
    setState((){if(band!=null)level=band;if(count!=null)pairs=count;serial++;round=make();error='';});
  }
  Future<void> flip(int i)async{
    if(busy||!round.flip(i))return;
    setState(()=>error='');
    if(!round.done)return;
    await saveResult();
  }
  Future<void> saveResult()async{
    if(busy||!round.done)return;
    setState((){busy=true;error='';});
    try{await saveBrainBest(widget.l,level,pairs,round);}
    catch(_){if(mounted)setState(()=>error='تعذّر حفظ الرقم الشخصي.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context){
    final best=widget.l.prefs.getInt(brainBestKey(level,pairs));
    return Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),child:Scaffold(
      appBar:AppBar(title:const Text('Lina Brain')),
      body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
        LinaCoach(title:'تحدي البطاقات المقلوبة',message:'اقلب بطاقتين، واعثر على الكلمة الألمانية ومعناها. احفظ موقعهما إذا لم تتطابقا. لا يوجد عدّ تنازلي.',mood:'welcome'),
        const SizedBox(height:12),
        Wrap(spacing:6,children:[for(final band in Learning.levels)ChoiceChip(label:Text(band),selected:level==band,onSelected:busy?null:(_)=>reset(band:band))]),
        Wrap(spacing:6,children:[for(final n in [4,6])ChoiceChip(label:Text('$n أزواج'),selected:pairs==n,onSelected:busy?null:(_)=>reset(count:n))]),
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          heading('الأزواج: ${round.matched.length~/2} / $pairs'),
          Text('المحاولات: ${round.turns}'),
          if(best!=null)caption('أفضل رقم شخصي: $best محاولة'),
          if(round.tiles.isEmpty)const Text('لا توجد مفردات كافية لهذا المستوى.'),
        ])),
        const SizedBox(height:10),
        GridView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,mainAxisExtent:86,crossAxisSpacing:8,mainAxisSpacing:8),itemCount:round.tiles.length,itemBuilder:(context,i){
          final tile=round.tiles[i],matched=round.matched.contains(i),visible=matched||round.open.contains(i);
          return OutlinedButton(
            key:ValueKey('brain-card:$i'),
            onPressed:busy||matched||round.waiting||visible?null:()=>flip(i),
            style:OutlinedButton.styleFrom(padding:const EdgeInsets.all(6)),
            child:visible?Column(mainAxisAlignment:MainAxisAlignment.center,children:[
              if(matched)const Icon(Icons.check_circle_outline,size:16),
              Flexible(child:Text(tile.text,textAlign:TextAlign.center,textDirection:tile.german?TextDirection.ltr:TextDirection.rtl,maxLines:3,overflow:TextOverflow.ellipsis)),
            ]):Text('؟  ${i+1}',textAlign:TextAlign.center),
          );
        }),
        const SizedBox(height:10),
        if(round.waiting)...[
          caption('ليسا زوجًا مطابقًا. تذكّر مكانهما ثم أغلق البطاقتين.'),
          PrismAction(label:'أغلق البطاقتين',icon:Icons.flip, onTap:()=>setState(round.closeWrong)),
        ],
        if(round.done)LinaCoach(title:'أكملت لوحة الذاكرة!',message:'جمعت $pairs أزواج في ${round.turns} محاولة. حاول تحسين نتيجتك في لوحة جديدة.',mood:'cheer'),
        if(error.isNotEmpty)...[Text(error),TextButton(onPressed:busy?null:saveResult,child:const Text('أعد حفظ النتيجة'))],
        TextButton(onPressed:busy?null:()=>reset(),child:const Text('لوحة جديدة')),
        caption('النتيجة رقم شخصي في هذه اللعبة، ولا تقيس الذكاء أو مستوى اللغة.'),
      ])),
    ));
  }
}

class BattleQuestion{
  const BattleQuestion(this.word,this.options,this.correct);
  final MemoryWord word;
  final List<String> options;
  final int correct;
}
List<BattleQuestion> battleQuestions(List<MemoryWord> pool,int seed){
  if(pool.length<10)return [];
  final shuffled=List<MemoryWord>.from(pool)..shuffle(math.Random(seed));
  final rng=math.Random(seed+1);
  return List.generate(10,(i){
    final w=shuffled[i],options=[w.ar,shuffled[(i+1)%shuffled.length].ar,shuffled[(i+2)%shuffled.length].ar]..shuffle(rng);
    return BattleQuestion(w,options,options.indexOf(w.ar));
  });
}
class LocalBattleRound{
  LocalBattleRound(this.questions);
  final List<BattleQuestion> questions;
  int at=0;
  final score=[0,0];
  int? selected;
  bool get done=>at>=questions.length;
  int get player=>at%2;
  bool answer(int choice){
    if(done||selected!=null||choice<0||choice>=questions[at].options.length)return false;
    selected=choice;
    if(choice==questions[at].correct)score[player]++;
    return true;
  }
  bool next(){
    if(done||selected==null)return false;
    at++;selected=null;return true;
  }
}
class AcademyLocalBattle extends StatefulWidget{
  const AcademyLocalBattle({super.key,required this.l});
  final Learning l;
  @override State<AcademyLocalBattle> createState()=>_AcademyLocalBattleState();
}
class _AcademyLocalBattleState extends State<AcademyLocalBattle>{
  late String level=widget.l.level;
  late LocalBattleRound round=create();
  bool handover=true;
  LocalBattleRound create()=>LocalBattleRound(battleQuestions(memoryWords(widget.l,level),math.Random().nextInt(1<<30)));
  void reset([String? band])=>setState((){if(band!=null)level=band;round=create();handover=true;});
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),child:Scaffold(
    appBar:AppBar(title:const Text('Lina Battle')),
    bottomNavigationBar:round.done||handover||round.selected==null?null:SafeArea(child:Padding(padding:const EdgeInsets.all(12),child:PrismAction(label:round.at+1==round.questions.length?'النتيجة':'سلّم الهاتف للاعب الآخر',icon:Icons.arrow_forward,onTap:()=>setState((){round.next();handover=true;})))),
    body:GlassBackdrop(child:ListView(key:ValueKey('battle-${round.at}-$handover'),padding:const EdgeInsets.all(16),children:[
      LinaCoach(title:'تحدي لاعبين على هاتف واحد',message:'يتناوب لاعبان على عشرة أسئلة مختلفة من المستوى نفسه. كل لاعب يجيب عن خمسة أسئلة. الدقة أهم من السرعة.',mood:'cheer'),
      const SizedBox(height:10),
      if(round.at==0&&handover)Wrap(spacing:6,children:[for(final band in Learning.levels)ChoiceChip(label:Text(band),selected:band==level,onSelected:(_)=>reset(band))]),
      GlassPanel(child:Row(children:[Expanded(child:Text('اللاعب 1: ${round.score[0]}')),Expanded(child:Text('اللاعب 2: ${round.score[1]}'))])),
      const SizedBox(height:12),
      if(round.questions.isEmpty)const Text('لا توجد أسئلة كافية لهذا المستوى.')
      else if(round.done)...[
        LinaCoach(title:round.score[0]==round.score[1]?'تعادل!':'فاز اللاعب ${round.score[0]>round.score[1]?1:2}',message:'النتيجة النهائية ${round.score[0]} – ${round.score[1]} من خمس إجابات لكل لاعب.',mood:'cheer'),
        PrismAction(label:'تحدٍ جديد',icon:Icons.refresh,onTap:()=>reset()),
      ]else if(handover)...[
        heading('دور اللاعب ${round.player+1}'),
        Text('السؤال ${round.at+1} من ${round.questions.length}'),
        PrismAction(label:'أنا جاهز',icon:Icons.play_arrow,onTap:()=>setState(()=>handover=false)),
      ]else...[
        Text('اللاعب ${round.player+1} · السؤال ${round.at+1} من ${round.questions.length}'),
        const SizedBox(height:8),
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          heading('اختر المعنى'),german(round.questions[round.at].word.de,size:24),
          for(final e in round.questions[round.at].options.indexed)
            Padding(padding:const EdgeInsets.only(top:8),child:OutlinedButton(key:ValueKey('battle-option:${e.$1}'),onPressed:round.selected!=null?null:()=>setState(()=>round.answer(e.$1)),child:Text(e.$2))),
          if(round.selected!=null)...[
            const SizedBox(height:8),heading(round.selected==round.questions[round.at].correct?'إجابة صحيحة':'تعلّم من الإجابة'),
            Text('المعنى الصحيح: ${round.questions[round.at].word.ar}'),
          ],
        ])),
      ],
      const SizedBox(height:12),caption('منافسة محلية فقط، دون حسابات أو اتصال بالأصدقاء عبر الشبكة. لا تحفظ نتائج اللاعبين في سجل الطالب.'),
    ])),
  ));
}
