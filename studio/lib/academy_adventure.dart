part of 'main.dart';

/// QWERTZ keyboard for exercises, independent from the system keyboard.
TextEditingValue linaErase(TextEditingValue value){
  final s=value.selection;
  final start=s.isValid?s.start:value.text.length,end=s.isValid?s.end:value.text.length;
  if(start==end&&start==0)return value;
  final left=start==end?value.text.substring(0,start).characters.skipLast(1).toString().length:start;
  return TextEditingValue(text:value.text.replaceRange(left,end,''),selection:TextSelection.collapsed(offset:left));
}
class LinaGermanKeyboard extends StatelessWidget{
  const LinaGermanKeyboard({super.key,required this.upper,required this.enabled,required this.onKey,required this.onErase,required this.onShift});
  final bool upper,enabled;
  final ValueChanged<String> onKey;
  final VoidCallback onErase,onShift;
  @override Widget build(BuildContext context)=>Directionality(textDirection:TextDirection.ltr,child:Column(children:[
    for(final line in ['qwertzuiopü','asdfghjklöä','yxcvbnmß', '1234567890'])Row(children:[
      for(final c in line.characters)Expanded(child:Padding(padding:const EdgeInsets.all(1),child:OutlinedButton(
        style:OutlinedButton.styleFrom(padding:EdgeInsets.zero,minimumSize:const Size(0,40),tapTargetSize:MaterialTapTargetSize.shrinkWrap),
        onPressed:enabled?()=>onKey(upper?(c=='ß'?'ẞ':c.toUpperCase()):c):null,
        child:Text(upper?(c=='ß'?'ẞ':c.toUpperCase()):c,style:const TextStyle(fontSize:14)),
      ))),
    ]),
    Row(children:[
      IconButton(tooltip:'حروف كبيرة',onPressed:enabled?onShift:null,icon:Icon(upper?Icons.arrow_upward:Icons.keyboard_capslock)),
      for(final c in [',','.','?','!','-'])Expanded(child:TextButton(style:TextButton.styleFrom(padding:EdgeInsets.zero),onPressed:enabled?()=>onKey(c):null,child:Text(c))),
      Expanded(flex:3,child:OutlinedButton(onPressed:enabled?()=>onKey(' '):null,child:const Text('Space'))),
      IconButton(tooltip:'حذف حرف',onPressed:enabled?onErase:null,icon:const Icon(Icons.backspace_outlined)),
    ]),
  ]));
}

class CrossWord{
  const CrossWord(this.answer,this.clue,this.row,this.col,this.down);
  final String answer,clue;
  final int row,col;
  final bool down;
  List<(int,int)> get cells=>List.generate(answer.length,(i)=>(row+(down?i:0),col+(down?0:i)));
}
class LinaCrossword{
  const LinaCrossword(this.id,this.level,this.words);
  final String id,level;
  final List<CrossWord> words;
}
const linaCrosswords=[
  LinaCrossword('home','A1',[CrossWord('HAUS','منزل',0,0,false),CrossWord('HUND','كلب',0,0,true),CrossWord('SONNE','شمس',0,3,true)]),
  LinaCrossword('travel','A2',[CrossWord('REISE','رحلة',0,0,false),CrossWord('RAD','دراجة / عجلة',0,0,true),CrossWord('ESSEN','طعام',0,4,true)]),
  LinaCrossword('work','B1',[CrossWord('BERUF','مهنة',0,0,false),CrossWord('BERICHT','تقرير',0,0,true),CrossWord('FRIST','مهلة',0,4,true)]),
  LinaCrossword('ideas','B2',[CrossWord('WISSEN','معرفة',0,0,false),CrossWord('WANDEL','تغيّر',0,0,true),CrossWord('NUTZEN','فائدة',0,5,true)]),
  LinaCrossword('language','C1',[CrossWord('DEUTUNG','تأويل',0,0,false),CrossWord('DARLEGUNG','عرض أو شرح مفصل',0,0,true),CrossWord('GRUNDLAGE','أساس',0,6,true)]),
  LinaCrossword('analysis','C2',[CrossWord('PRÄMISSE','مقدمة منطقية',0,0,false),CrossWord('PLAUSIBILITÄT','معقولية',0,0,true),CrossWord('EVIDENZ','دليل أو بيّنة',0,7,true)]),
];
Map<(int,int),String> crosswordSolution(LinaCrossword puzzle){
  final cells=<(int,int),String>{};
  for(final word in puzzle.words){
    for(final e in word.cells.indexed){
      final letter=word.answer[e.$1],old=cells[e.$2];
      if(old!=null&&old!=letter)throw StateError('Invalid crossing');
      cells[e.$2]=letter;
    }
  }
  return cells;
}
String linaCrosswordKey(LinaCrossword p)=>'studio.lina.crossword.v1.${p.id}';
bool linaCrosswordDone(Learning l,LinaCrossword p)=>l.prefs.getBool(linaCrosswordKey(p))==true;
bool crosswordSolved(LinaCrossword p,Map<(int,int),String> answers)=>crosswordSolution(p).entries.every((e)=>answers[e.key]==e.value);
class AcademyCrosswordHub extends StatefulWidget{
  const AcademyCrosswordHub({super.key,required this.l});
  final Learning l;
  @override State<AcademyCrosswordHub> createState()=>_AcademyCrosswordHubState();
}
class _AcademyCrosswordHubState extends State<AcademyCrosswordHub>{
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Lina Crossword')),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
    LinaCoach(title:'املأ شبكة الكلمات',message:'اختر مستوى ثم اقرأ التلميحات بالعربية. الحروف المشتركة تربط الكلمات. اكتب بالألمانية داخل الشبكة.',mood:'welcome'),
    for(final p in linaCrosswords)Padding(padding:const EdgeInsets.only(top:8),child:GlassPanel(child:ListTile(title:Text(p.level),subtitle:caption(linaCrosswordDone(widget.l,p)?'مكتمل':'3 كلمات متقاطعة'),leading:const Icon(Icons.grid_on),trailing:const Icon(Icons.chevron_left),onTap:()async{
      await Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyCrosswordPage(l:widget.l,puzzle:p)));if(mounted)setState((){});
    }))),
  ])));
}
class AcademyCrosswordPage extends StatefulWidget{
  const AcademyCrosswordPage({super.key,required this.l,required this.puzzle});
  final Learning l;
  final LinaCrossword puzzle;
  @override State<AcademyCrosswordPage> createState()=>_AcademyCrosswordPageState();
}
class _AcademyCrosswordPageState extends State<AcademyCrosswordPage>{
  late final solution=crosswordSolution(widget.puzzle);
  final answers=<(int,int),String>{};
  int active=0,index=0;
  bool busy=false,checked=false,done=false;
  String status='';
  CrossWord get word=>widget.puzzle.words[active];
  void select(int i)=>setState((){active=i;index=0;checked=false;status='';});
  void tapCell((int,int) cell){
    if(busy||done)return;
    var w=active;
    if(!word.cells.contains(cell))w=widget.puzzle.words.indexWhere((v)=>v.cells.contains(cell));
    if(w<0)return;
    setState((){active=w;index=word.cells.indexOf(cell);checked=false;status='';});
  }
  void type(String c){
    if(busy||done||!RegExp(r'^[A-ZÄÖÜẞ]$').hasMatch(c))return;
    setState((){answers[word.cells[index]]=c;if(index+1<word.cells.length)index++;checked=false;status='';});
  }
  void erase(){
    if(busy||done)return;
    setState((){if(!answers.containsKey(word.cells[index])&&index>0)index--;answers.remove(word.cells[index]);checked=false;status='';});
  }
  Future<void> check()async{
    if(busy||done)return;
    final ok=crosswordSolved(widget.puzzle,answers);
    setState((){checked=true;status=ok?'':'راجع المربعات غير المطابقة.';});
    if(!ok)return;
    setState(()=>busy=true);
    try{if(!await widget.l.prefs.setBool(linaCrosswordKey(widget.puzzle),true))throw StateError('Save failed');if(mounted)setState((){done=true;status='أحسنت! اكتملت الشبكة.';});}
    catch(_){if(mounted)setState(()=>status='تعذّر حفظ الإنجاز. حاول مجددًا.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context){
    final rows=solution.keys.map((e)=>e.$1).reduce(math.max)+1,cols=solution.keys.map((e)=>e.$2).reduce(math.max)+1;
    return Scaffold(appBar:AppBar(title:Text('Lina Crossword · ${widget.puzzle.level}')),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(12),children:[
      for(final e in widget.puzzle.words.indexed)ChoiceChip(label:Text('${e.$1+1}. ${e.$2.down?'عمودي':'أفقي'} · ${e.$2.clue}'),selected:active==e.$1,onSelected:busy||done?null:(_)=>select(e.$1)),
      const SizedBox(height:8),
      Directionality(textDirection:TextDirection.ltr,child:LayoutBuilder(builder:(context,box){
        final size=math.min(42.0,(box.maxWidth-2)/cols);
        return Center(child:Column(children:[for(int row=0;row<rows;row++)Row(mainAxisSize:MainAxisSize.min,children:[for(int col=0;col<cols;col++)
          if(!solution.containsKey((row,col)))SizedBox(width:size,height:size)
          else SizedBox(width:size,height:size,child:InkWell(onTap:()=>tapCell((row,col)),child:Container(
            margin:const EdgeInsets.all(1),decoration:BoxDecoration(border:Border.all(color:checked&&answers[(row,col)]!=solution[(row,col)]?Colors.orange:auroraAccent(context)),color:word.cells[index]==(row,col)?auroraAccent(context).withValues(alpha:.20):null,borderRadius:BorderRadius.circular(4)),
            alignment:Alignment.center,child:Text(answers[(row,col)]??'',style:const TextStyle(fontWeight:FontWeight.bold)),
          ))),
        ])]));
      })),
      const SizedBox(height:10),
      if(!done)LinaGermanKeyboard(upper:true,enabled:!busy,onKey:type,onErase:erase,onShift:(){}),
      if(!done)PrismAction(label:'تحقق من الشبكة',icon:Icons.check,onTap:busy?null:check),
      if(status.isNotEmpty)Text(status),
      if(done)TextButton(onPressed:()=>Navigator.pop(context),child:const Text('العودة إلى الألغاز')),
      caption('تُكتب الحروف الكبيرة داخل شبكة الكلمات. لا تُحفظ الأحرف غير المكتملة عند إغلاق اللعبة.'),
    ])));
  }
}

class EscapeStep{
  const EscapeStep(this.id,this.clue,this.question,this.answer,this.hint);
  final String id,clue,question,answer,hint;
}
class EscapeRoom{
  const EscapeRoom(this.id,this.level,this.title,this.steps);
  final String id,level,title;
  final List<EscapeStep> steps;
}
const linaEscapeRooms=[
  EscapeRoom('station','A1','محطة القطار',[EscapeStep('door','Der Schlüssel liegt auf dem Tisch.','اكتب الاسم الألماني للطاولة دون أداة التعريف.','Tisch','auf dem Tisch = على الطاولة.'),EscapeStep('gate','Der Zug fährt um acht Uhr.','اكتب رقم الساعة بالأرقام.','8','acht = ثمانية.'),EscapeStep('exit','Der Ausgang ist links.','اكتب الاتجاه المذكور بالألمانية.','links','links = يسارًا.')]),
  EscapeRoom('hotel','A2','غرفة الفندق',[EscapeStep('key','Ihr Zimmer ist im dritten Stock.','اكتب رقم الطابق بالأرقام.','3','dritten = الثالث.'),EscapeStep('note','Bitte melden Sie sich an der Rezeption.','اكتب اسم مكان الاستقبال دون أداة التعريف.','Rezeption','Rezeption = الاستقبال.'),EscapeStep('door','Die Tür ist nicht offen, sondern geschlossen.','اكتب الصفة الألمانية التي تعني مغلق.','geschlossen','geschlossen = مغلق.')]),
  EscapeRoom('library','B1','مكتبة المدينة',[EscapeStep('shelf','Die Bücher müssen bis Freitag zurückgegeben werden.','اكتب اسم يوم آخر موعد بالألمانية.','Freitag','bis Freitag = حتى الجمعة.'),EscapeStep('note','Der Raum ist wegen einer Reparatur gesperrt.','اكتب الاسم الألماني لسبب الإغلاق دون أداة تعريف.','Reparatur','wegen = بسبب.'),EscapeStep('exit','Benutzen Sie bitte den Nebeneingang.','اكتب اسم المدخل المطلوب دون أداة تعريف.','Nebeneingang','Nebeneingang = المدخل الجانبي.')]),
  EscapeRoom('archive','B2','الأرشيف المغلق',[EscapeStep('time','Der Zugang wird frühestens um 14 Uhr gewährt.','اكتب الساعة بالأرقام.','14','frühestens = في أقرب وقت.'),EscapeStep('paper','Eine schriftliche Genehmigung ist erforderlich.','اكتب اسم الإذن المطلوب دون أداة تعريف.','Genehmigung','Genehmigung = موافقة أو إذن.'),EscapeStep('code','Die Freigabe erfolgt nach der Überprüfung.','اكتب اسم الإجراء الذي يسبق السماح بالدخول.','Überprüfung','Überprüfung = التحقق.')]),
  EscapeRoom('office','C1','مكتب الوثائق',[EscapeStep('condition','Der Zugang steht unter dem Vorbehalt einer Bestätigung.','اكتب الاسم الذي يعني تأكيدًا دون أداة تعريف.','Bestätigung','unter dem Vorbehalt = رهن شرط.'),EscapeStep('record','Die Angaben wurden lediglich vorläufig erfasst.','اكتب الكلمة التي تعني مؤقتًا.','vorläufig','vorläufig = مبدئيًا أو مؤقتًا.'),EscapeStep('exit','Die Unterlagen sind unverzüglich vorzulegen.','اكتب الكلمة التي تعني دون تأخير.','unverzüglich','unverzüglich = فورًا.')]),
  EscapeRoom('research','C2','مختبر الاستنتاج',[EscapeStep('premise','Die Schlussfolgerung beruht auf einer ungesicherten Prämisse.','اكتب الاسم الألماني للمقدمة المنطقية دون أداة التعريف.','Prämisse','Prämisse = مقدمة منطقية.'),EscapeStep('proof','Der Befund ist nicht hinreichend belegt.','اكتب الكلمة التي تعني بما يكفي.','hinreichend','hinreichend = بصورة كافية.'),EscapeStep('limit','Eine Verallgemeinerung wäre voreilig.','اكتب اسم العملية التي يحذر منها النص دون أداة تعريف.','Verallgemeinerung','Verallgemeinerung = تعميم.')]),
  EscapeRoom('market','A1','السوق',[EscapeStep('fruit','Ich kaufe drei Äpfel.','كم تفاحة؟ اكتب العدد بالأرقام.','3','drei = ثلاثة.'),EscapeStep('price','Das Brot kostet zwei Euro.','اكتب الاسم الألماني للخبز دون أداة تعريف.','Brot','das Brot = الخبز.'),EscapeStep('pay','Ich bezahle mit Karte.','اكتب الاسم الألماني للبطاقة دون أداة تعريف.','Karte','mit Karte = بالبطاقة.')]),
  EscapeRoom('clinic','A2','مكتب المواعيد',[EscapeStep('day','Ihr Termin wurde auf Mittwoch verschoben.','اكتب اليوم الجديد بالألمانية.','Mittwoch','verschieben = نقل الموعد.'),EscapeStep('time','Bitte kommen Sie zehn Minuten früher.','اكتب عدد الدقائق بالأرقام.','10','früher = أبكر.'),EscapeStep('papers','Bringen Sie bitte Ihre Unterlagen mit.','اكتب الاسم الألماني للمستندات بصيغة الجمع.','Unterlagen','Unterlagen = مستندات.')]),
  EscapeRoom('workshop','B1','ورشة التدريب',[EscapeStep('notice','Die Anmeldung ist bis zum 15. März möglich.','اكتب اسم الشهر بالألمانية.','März','bis zum يحدد الموعد النهائي.'),EscapeStep('change','Bei einer Absage informieren wir Sie per E-Mail.','اكتب الاسم الألماني للإلغاء دون أداة تعريف.','Absage','Absage = إلغاء.'),EscapeStep('proof','Nach dem Kurs erhalten Sie eine Teilnahmebescheinigung.','اكتب الاسم الألماني لشهادة المشاركة دون أداة تعريف.','Teilnahmebescheinigung','Teilnahmebescheinigung تثبت المشاركة.')]),
  EscapeRoom('townhall','B2','مجلس المدينة',[EscapeStep('proposal','Der Vorschlag wurde unter bestimmten Auflagen angenommen.','اكتب الاسم الألماني للشروط المفروضة بصيغة الجمع.','Auflagen','unter Auflagen = مع شروط ملزمة.'),EscapeStep('review','Die Maßnahme soll zunächst befristet erprobt werden.','اكتب الكلمة التي تعني محددة المدة.','befristet','befristet = محدد المدة.'),EscapeStep('decision','Die endgültige Entscheidung hängt von der Auswertung ab.','اكتب الاسم الألماني لتقييم النتائج دون أداة تعريف.','Auswertung','von etwas abhängen = يعتمد على شيء.')]),
  EscapeRoom('seminar','C1','قاعة الندوة',[EscapeStep('method','Die Stichprobe ist nicht repräsentativ.','اكتب الاسم الألماني للعينة دون أداة تعريف.','Stichprobe','Stichprobe = عينة.'),EscapeStep('caution','Die Ergebnisse sind mit Vorsicht zu interpretieren.','اكتب الاسم الألماني للحذر دون أداة تعريف.','Vorsicht','mit Vorsicht = بحذر.'),EscapeStep('inference','Ein kausaler Zusammenhang lässt sich daraus nicht ableiten.','اكتب الفعل في المصدر الذي يعني يستنتج.','ableiten','aus etwas ableiten = يستنتج من شيء.')]),
  EscapeRoom('editorial','C2','غرفة التحرير',[EscapeStep('precision','Die Aussage bedarf einer begrifflichen Präzisierung.','اكتب الاسم الألماني للتحديد الدقيق دون أداة تعريف.','Präzisierung','Präzisierung = تحديد أدق.'),EscapeStep('scope','Die Schlussfolgerung ist nur eingeschränkt übertragbar.','اكتب الكلمة التي تعني بصورة محدودة.','eingeschränkt','eingeschränkt = بشكل محدود.'),EscapeStep('revision','Der Einwand wurde in der überarbeiteten Fassung berücksichtigt.','اكتب صيغة المصدر من berücksichtigt.','berücksichtigen','berücksichtigen = يأخذ بعين الاعتبار.')]),
];
List<EscapeRoom> linaEscapeRoomsFor(String? level)=>linaEscapeRooms.where((r)=>level==null||r.level==level).toList(growable:false);
String linaEscapeKey(EscapeRoom r)=>'studio.lina.escape.v1.${r.id}';
int linaEscapeAt(Learning l,EscapeRoom r)=>(l.prefs.getInt(linaEscapeKey(r))??0).clamp(0,r.steps.length).toInt();
Future<void> linaEscapeAnswer(Learning l,EscapeRoom room,int index,String answer)async{
  if(index<0||index>=room.steps.length||index!=linaEscapeAt(l,room))throw StateError('Invalid step');
  final step=room.steps[index],ok=typingMatches(room.steps[index].answer,answer);
  await saveAcademyAnswer(l,'escape_room','${room.id}:${step.id}',ok);
  if(ok&&!await l.prefs.setInt(linaEscapeKey(room),index+1))throw StateError('Save failed');
}
class AcademyEscapeHub extends StatefulWidget{
  const AcademyEscapeHub({super.key,required this.l});
  final Learning l;
  @override State<AcademyEscapeHub> createState()=>_AcademyEscapeHubState();
}
class _AcademyEscapeHubState extends State<AcademyEscapeHub>{
  String? level;
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Lina Escape Room')),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
    LinaCoach(title:'مغامرة الأبواب',message:'حل ثلاثة ألغاز لغوية في كل غرفة لفتح الباب التالي. لا مؤقت ولا عقوبة. التقدم محفوظ محليًا.',mood:'welcome'),
    const SizedBox(height:8),
    Wrap(spacing:6,runSpacing:4,children:[
      ChoiceChip(label:const Text('كل المستويات'),selected:level==null,onSelected:(_)=>setState(()=>level=null)),
      for(final band in Learning.levels)ChoiceChip(label:Text(band),selected:level==band,onSelected:(_)=>setState(()=>level=band)),
    ]),
    caption('${linaEscapeRoomsFor(level).where((r)=>linaEscapeAt(widget.l,r)==r.steps.length).length} / ${linaEscapeRoomsFor(level).length} غرف مكتملة'),
    for(final room in linaEscapeRoomsFor(level))Padding(padding:const EdgeInsets.only(top:8),child:GlassPanel(child:ListTile(leading:Icon(linaEscapeAt(widget.l,room)==room.steps.length?Icons.lock_open:Icons.lock_outline),title:Text(room.title),subtitle:caption('${room.level} · ${linaEscapeAt(widget.l,room)}/${room.steps.length}'),onTap:()async{
      await Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyEscapePage(l:widget.l,room:room)));if(mounted)setState((){});
    }))),
  ])));
}
class AcademyEscapePage extends StatefulWidget{
  const AcademyEscapePage({super.key,required this.l,required this.room});
  final Learning l;
  final EscapeRoom room;
  @override State<AcademyEscapePage> createState()=>_AcademyEscapePageState();
}
class _AcademyEscapePageState extends State<AcademyEscapePage>{
  late int at=linaEscapeAt(widget.l,widget.room);
  final input=TextEditingController();
  bool hint=false,busy=false,replaying=false;String status='';
  @override void dispose(){input.dispose();super.dispose();}
  Future<void> check()async{
    if(busy||at>=widget.room.steps.length||input.text.trim().isEmpty)return;
    setState(()=>busy=true);
    try{
      final prev=at;
      if(replaying){
        final ok=typingMatches(widget.room.steps[at].answer,input.text);
        if(mounted)setState((){
          if(ok){at++;input.clear();hint=false;status='فتحت الباب!';}
          else{hint=true;status='حاول مرة أخرى باستخدام التلميح.';}
        });
        return;
      }
      await linaEscapeAnswer(widget.l,widget.room,at,input.text);
      if(mounted)setState((){at=linaEscapeAt(widget.l,widget.room);if(at>prev){input.clear();hint=false;status='فتحت الباب!';}else{hint=true;status='حاول مرة أخرى باستخدام التلميح.';}});
    }catch(_){if(mounted)setState(()=>status='تعذّر حفظ الإجابة.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context){
    final done=at>=widget.room.steps.length,step=done?null:widget.room.steps[at];
    return Scaffold(appBar:AppBar(title:Text(widget.room.title)),bottomNavigationBar:done?null:SafeArea(child:Padding(padding:const EdgeInsets.all(12),child:PrismAction(label:'افتح الباب',icon:Icons.lock_open,onTap:busy||input.text.trim().isEmpty?null:check))),
      body:GlassBackdrop(child:ListView(key:ValueKey(at),padding:const EdgeInsets.all(16),children:[
        Icon(done?Icons.emoji_events_outlined:Icons.lock_outline,size:80,color:auroraAccent(context)),
        Text('${widget.room.level} · $at/${widget.room.steps.length}'),progress(at/widget.room.steps.length),
        if(replaying)caption('إعادة تدريب · لا تغيّر الإنجاز المحفوظ'),
        if(status.isNotEmpty)Text(status),
        if(step==null)...[
          heading('نجحت في الخروج!'),
          caption('إنجازك محفوظ. يمكنك إعادة التدريب دون تغيير سجل تقدمك.'),
          const SizedBox(height:8),
          fullButton('أعد المغامرة',()=>setState((){replaying=true;at=0;input.clear();hint=false;status='';}),icon:Icons.replay),
          TextButton(onPressed:()=>Navigator.pop(context),child:const Text('العودة إلى الغرف')),
        ]
        else...[
          GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[heading('الدليل'),german(step.clue,size:24),Text(step.question)])),
          TextField(key:const ValueKey('escape-input'),controller:input,enabled:!busy,textDirection:TextDirection.ltr,autocorrect:false,enableSuggestions:false,onChanged:(_)=>setState((){}),decoration:const InputDecoration(labelText:'Deutsch',border:OutlineInputBorder())),
          TextButton(onPressed:()=>setState(()=>hint=!hint),child:Text(hint?'أخفِ التلميح':'أحتاج تلميحًا')),
          if(hint)Text(step.hint),
        ],
      ])));
  }
}

class WriterTask{
  const WriterTask(this.level,this.title,this.prompt,this.checklist,this.model);
  final String level,title,prompt,model;
  final List<String> checklist;
}
const linaWriterTasks=[
  WriterTask('A1','رسالة لصديق','اكتب رسالة قصيرة لصديق تخبره أنك تتعلم الألمانية وتسأله عن حاله.', ['التحية','معلومة عن تعلمك','سؤال عن حاله','الختام'],'Hallo Alex,\nwie geht es dir? Ich lerne Deutsch.\nViele Grüße\nSam'),
  WriterTask('A2','تغيير موعد','اطلب تغيير موعد بطريقة مهذبة واقترح موعدًا آخر.', ['تحية رسمية','سبب التواصل','اقتراح وقت بديل','ختام مهذب'],'Guten Tag,\nleider kann ich am Montag nicht kommen. Wäre Dienstag um 10 Uhr möglich?\nVielen Dank.\nMit freundlichen Grüßen\nSam'),
  WriterTask('B1','استفسار عن دورة','استفسر عن مواعيد دورة اللغة وتكلفتها وكيفية التسجيل.', ['موضوع واضح','سؤال عن الوقت','سؤال عن السعر والتسجيل','ختام رسمي'],'Sehr geehrte Damen und Herren,\nich interessiere mich für Ihren Deutschkurs. Könnten Sie mir bitte mitteilen, wann der Kurs beginnt, wie viel er kostet und wie ich mich anmelden kann?\nVielen Dank im Voraus.\nMit freundlichen Grüßen\nSam'),
  WriterTask('B2','طلب عمل','اكتب رسالة تستفسر عن وظيفة وتذكر خبرة ذات صلة وتطلب مقابلة.', ['إشارة إلى الوظيفة','خبرة مناسبة','طلب مقابلة','ختام رسمي'],'Sehr geehrte Damen und Herren,\nmit Interesse habe ich Ihre Stellenanzeige gelesen. Ich habe bereits Erfahrung in der Kundenbetreuung und arbeite gerne im Team. Über die Möglichkeit eines persönlichen Gesprächs würde ich mich sehr freuen.\nMit freundlichen Grüßen\nSam'),
  WriterTask('C1','شكوى بناءة','صف مشكلة في خدمة خيالية، ووضح أثرها واقترح حلًا مع الحفاظ على أسلوب مهني.', ['وصف محدد','أثر المشكلة','اقتراح واقعي','أسلوب مهني'],'Sehr geehrte Damen und Herren,\nleider wurde die vereinbarte Leistung nicht zum angekündigten Termin erbracht. Dadurch musste ich meine Planung kurzfristig ändern. Ich wäre Ihnen dankbar, wenn Sie mir einen verbindlichen Ersatztermin nennen könnten.\nMit freundlichen Grüßen\nSam'),
  WriterTask('C2','مقترح مهني','اكتب مقترحًا لتحسين إجراء عمل، مع توضيح الفوائد والقيود وطريقة التقييم.', ['مقترح محدد','مبررات','قيود محتملة','طريقة تقييم'],'Sehr geehrte Damen und Herren,\nich rege an, das neue Verfahren zunächst im Rahmen eines Pilotprojekts zu erproben. Zwar könnte die Umstellung den Abstimmungsaufwand verringern; ihre tatsächliche Wirksamkeit sollte jedoch anhand vorab definierter Kriterien überprüft werden. Erst auf dieser Grundlage wäre über eine Ausweitung zu entscheiden.\nMit freundlichen Grüßen\nSam'),
];
class AcademyWriterHub extends StatelessWidget{
  const AcademyWriterHub({super.key,required this.l});
  final Learning l;
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Lina Writer')),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
    LinaCoach(title:'أكاديمية المراسلات',message:'اكتب رسالة من إنشائك، ثم قارنها بنموذج مقترح وراجع عناصرها بنفسك. لا يوجد تصحيح آلي شامل ولا تُرسل الرسالة لأي جهة.',mood:'welcome'),
    for(final task in linaWriterTasks)Padding(padding:const EdgeInsets.only(top:8),child:GlassPanel(child:ListTile(title:Text(task.title),subtitle:Text(task.level),leading:const Icon(Icons.mail_outline),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyWriterPage(task:task)))))),
  ])));
}
class AcademyWriterPage extends StatefulWidget{
  const AcademyWriterPage({super.key,required this.task});
  final WriterTask task;
  @override State<AcademyWriterPage> createState()=>_AcademyWriterPageState();
}
class _AcademyWriterPageState extends State<AcademyWriterPage>{
  final input=TextEditingController();final checked=<int>{};bool compare=false;
  @override void dispose(){input.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(widget.task.title)),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
    GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[heading(widget.task.level),Text(widget.task.prompt)])),
    const SizedBox(height:12),
    TextField(key:const ValueKey('writer-input'),controller:input,minLines:6,maxLines:12,maxLength:4000,textDirection:TextDirection.ltr,onChanged:(_)=>setState((){}),decoration:const InputDecoration(labelText:'Meine Nachricht',border:OutlineInputBorder())),
    PrismAction(label:compare?'أخفِ النموذج':'قارن بالنموذج',icon:Icons.compare_arrows,onTap:input.text.trim().isEmpty?null:()=>setState(()=>compare=!compare)),
    if(compare)...[
      GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[heading('نموذج مقترح'),german(widget.task.model),caption('قد تكون رسالتك صحيحة بأسلوب مختلف. قارن الفكرة والبنية واللغة.') ])),
      heading('راجع رسالتك بنفسك'),
      for(final e in widget.task.checklist.indexed)CheckboxListTile(value:checked.contains(e.$1),title:Text(e.$2),onChanged:(v)=>setState((){if(v==true){checked.add(e.$1);}else{checked.remove(e.$1);}})),
      Text('${checked.length}/${widget.task.checklist.length} عناصر راجعتها بنفسك'),
    ],
    caption('هذا تمرين ذاتي؛ لا تُمنح درجة آلية، ولا يُحفظ نصك أو يُرسل إلى الإنترنت.'),
  ])));
}
