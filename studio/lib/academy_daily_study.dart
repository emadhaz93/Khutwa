part of 'main.dart';

/// A small, resumable study session based on a real curriculum unit.
String dailyStudyDate(DateTime date)=>'${date.year}-${date.month.toString().padLeft(2,'0')}-${date.day.toString().padLeft(2,'0')}';
String dailyStudyKey(String level,DateTime date)=>'studio.academy.daily-study.v1.$level.${dailyStudyDate(date)}';
List<MemoryWord> dailyStudyWords(Unit u,int limit){
  final seenDe=<String>{},seenAr=<String>{},out=<MemoryWord>[];
  for(final pair in u.words){
    if(pair.length<2||pair[0].trim().isEmpty||pair[1].trim().isEmpty)continue;
    final de=Exercise.normalize(pair[0]),ar=Exercise.normalize(pair[1]);
    if(seenDe.contains(de)||seenAr.contains(ar))continue;
    seenDe.add(de);seenAr.add(ar);out.add(MemoryWord(pair[0],pair[1]));
    if(out.length==limit)break;
  }
  return out;
}
class DailyStudy {
  DailyStudy(this.unit,this.limit,this.marks);
  final Unit unit;
  final int limit;
  final List<bool> marks;
  List<MemoryWord> get words=>dailyStudyWords(unit,limit);
  bool get complete=>words.isNotEmpty&&marks.length==words.length;
  int get correct=>marks.where((v)=>v).length;
}
Unit linaAdaptiveStudyUnit(Learning l,DateTime date){
  final next=l.next;
  if(l.draft(next)!=null)return next;
  final counts=<String,int>{};
  for(final item in l.due(date)){
    final unit=l.byId(item.unit);
    if(item.stage==0&&unit!=null&&unit.level==l.level&&unit.kind=='lesson'&&dailyStudyWords(unit,3).isNotEmpty){
      counts.update(unit.id,(n)=>n+1,ifAbsent:()=>1);
    }
  }
  Unit? best;
  int highest=0;
  for(final unit in l.forLevel(l.level)){
    final n=counts[unit.id]??0;
    if(n>highest){best=unit;highest=n;}
  }
  return best??next;
}
DailyStudy loadDailyStudy(Learning l,DateTime date){
  final key=dailyStudyKey(l.level,date);
  try{
    final raw=jsonDecode(l.prefs.getString(key)??'{}');
    if(raw is Map){
      final unit=l.byId(raw['unit'] is String?raw['unit'] as String:'');
      final limit=raw['limit'],marks=raw['marks'];
      if(unit!=null&&unit.level==l.level&&unit.kind=='lesson'&&limit is int&&[3,4,6].contains(limit)&&marks is List&&marks.every((v)=>v is bool)&&marks.length<=dailyStudyWords(unit,limit).length){
        return DailyStudy(unit,limit,List<bool>.from(marks));
      }
    }
  }catch(_){}
  final limit=l.dailyMinutes<=5?3:l.dailyMinutes<=10?4:6;
  return DailyStudy(linaAdaptiveStudyUnit(l,date),limit,[]);
}
Future<void> saveDailyStudy(Learning l,DateTime date,DailyStudy session)async{
  if(session.unit.level!=l.level||session.unit.kind!='lesson'||![3,4,6].contains(session.limit)||session.marks.length>session.words.length)throw StateError('Invalid study session');
  if(!await l.prefs.setString(dailyStudyKey(l.level,date),jsonEncode({'unit':session.unit.id,'limit':session.limit,'marks':session.marks})))throw StateError('Save failed');
}
/// Match the chosen session words back to their canonical curriculum IDs.
List<WordCard> dailyStudyCards(DailyStudy session){
  final unit=session.unit;
  return [
    for(final word in session.words)
      if(unit.words.indexWhere((pair)=>pair.length>=2&&pair[0]==word.de&&pair[1]==word.ar) case final index when index>=0)
        WordCard('${unit.id}:$index',word.de,word.ar),
  ];
}
/// Explicit enrollment; never reset a card that already has a schedule.
/// All changes are saved together in the existing learning snapshot.
Future<int> enrollDailyStudyCards(Learning l,DailyStudy session,{DateTime? now})async{
  if(!session.complete||session.unit.level!=l.level)throw StateError('Incomplete or mismatched study session');
  final words=dailyStudyCards(session);
  if(words.length!=session.words.length)throw StateError('Unmatched curriculum word');
  final added=<String>[];
  try{
    for(final entry in words.indexed){
      final word=entry.$2;
      if(l.cards.containsKey(word.id))continue;
      l.rate(word,session.marks[entry.$1],now:now);
      added.add(word.id);
    }
    if(added.isNotEmpty)await l.save();
    return added.length;
  }catch(_){
    for(final id in added)l.cards.remove(id);
    rethrow;
  }
}
String dailyStudyStatus(Learning l){
  final session=loadDailyStudy(l,DateTime.now());
  return session.complete?'أكملت جلسة اليوم · ${session.correct}/${session.words.length}':session.marks.isEmpty?'درس موجّه وتمرين استرجاع':'تابع من حيث توقفت · ${session.marks.length}/${session.words.length}';
}
class AcademyDailyStudyPage extends StatefulWidget{
  const AcademyDailyStudyPage({super.key,required this.l,this.date});
  final Learning l;
  final DateTime? date;
  @override State<AcademyDailyStudyPage> createState()=>_AcademyDailyStudyPageState();
}
class _AcademyDailyStudyPageState extends State<AcademyDailyStudyPage>{
  late final date=widget.date??DateTime.now();
  late DailyStudy session=loadDailyStudy(widget.l,date);
  late int stage=session.complete?2:session.marks.isNotEmpty?1:0;
  final input=TextEditingController();
  bool busy=false,translated=false,hint=false;
  bool? right;
  String status='';
  int? answeredIndex;
  List<MemoryWord> get words=>session.words;
  MemoryWord get current=>words[answeredIndex??session.marks.length];
  @override void dispose(){input.dispose();super.dispose();}
  Future<void> start()async{
    if(busy||words.isEmpty)return;
    setState((){busy=true;status='';});
    try{await saveDailyStudy(widget.l,date,session);if(mounted)setState(()=>stage=1);}
    catch(_){if(mounted)setState(()=>status='تعذّر حفظ الجلسة. حاول مرة أخرى.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> check({bool skipped=false})async{
    if(busy||right!=null||(!skipped&&input.text.trim().isEmpty)||session.complete)return;
    FocusScope.of(context).unfocus();
    final index=session.marks.length;
    final ok=!skipped&&acceptsMemoryWord(words[index],input.text);
    final next=DailyStudy(session.unit,session.limit,[...session.marks,ok]);
    setState((){busy=true;status='';});
    try{await saveDailyStudy(widget.l,date,next);if(mounted)setState((){session=next;answeredIndex=index;right=ok;});}
    catch(_){if(mounted)setState(()=>status='تعذّر حفظ الإجابة. حاول مرة أخرى.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> enroll()async{
    if(busy||!session.complete)return;
    setState((){busy=true;status='';});
    try{
      await enrollDailyStudyCards(widget.l,session);
      if(mounted)setState(()=>status='أُضيفت كلمات الجلسة إلى ذاكرة لينا. المواعيد السابقة محفوظة.');
    }catch(_){
      if(mounted)setState(()=>status='تعذّر حفظ البطاقات. حاول مرة أخرى.');
    }finally{if(mounted)setState(()=>busy=false);}
  }
  void next(){
    if(busy||right==null)return;
    setState((){right=null;answeredIndex=null;input.clear();hint=false;status='';if(session.complete)stage=2;});
  }
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),child:Builder(builder:(context)=>Scaffold(
    appBar:AppBar(title:const Text('حصتي اليومية مع لينا')),
    body:GlassBackdrop(child:ListView(key:ValueKey('$stage-${session.marks.length}'),padding:const EdgeInsets.all(16),children:[
      if(stage==0)...[
        LinaCoach(title:session.unit.title,message:session.unit.goal,mood:'welcome'),
        if(session.unit.id!=widget.l.next.id)caption('جلسة مراجعة مخصصة: نثبّت درسًا سابقًا قبل متابعة المسار. لا يتغير ترتيب الدروس الأساسية.'),
        const SizedBox(height:12),
        if(session.unit.grammar.isNotEmpty)GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[heading('افهم القاعدة'),Text(session.unit.grammar)])),
        const SizedBox(height:8),
        if(session.unit.pairs.isNotEmpty)GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          heading('استمع إلى مثال من الدرس'),const SizedBox(height:6),
          german(session.unit.pairs.first[0]),TextButton.icon(onPressed:()=>speak(context,session.unit.pairs.first[0]),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع بصوت الجهاز')),
          TextButton(onPressed:()=>setState(()=>translated=!translated),child:Text(translated?'إخفاء المعنى':'عرض المعنى')),
          if(translated)Text(session.unit.pairs.first[1]),
        ])),
        const SizedBox(height:8),
        heading('كلمات الجلسة'),
        for(final w in words)Padding(padding:const EdgeInsets.only(bottom:6),child:GlassPanel(child:Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[german(w.de),Text(w.ar)])),IconButton(onPressed:()=>speak(context,w.de),icon:const Icon(Icons.volume_up_outlined))]))),
        if(session.marks.isNotEmpty)caption('حفظنا ${session.marks.length} من ${words.length} إجابات. ستكمل من السؤال التالي.'),
        if(words.isEmpty)const Text('لا توجد مفردات مناسبة لهذا الدرس.'),
        PrismAction(label:session.marks.isEmpty?'ابدأ استرجاع الكلمات':'تابع الاسترجاع',onTap:busy||words.isEmpty?null:start,icon:Icons.arrow_forward_rounded),
      ]else if(stage==1)...[
        Row(children:[Expanded(child:progress(session.marks.length/words.length)),const SizedBox(width:8),PrismRatio(done:session.marks.length,total:words.length)]),
        const SizedBox(height:12),
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          heading('استرجع من ذاكرتك'),Text(current.ar),const SizedBox(height:8),
          if(right==null)TextButton(onPressed:()=>setState(()=>hint=!hint),child:Text(hint?'أخفِ التلميح':'تلميح')),
          if(hint&&right==null)caption('تبدأ بـ ${current.de.characters.first}'),
          TextField(controller:input,enabled:!busy&&right==null,textDirection:TextDirection.ltr,autocorrect:false,enableSuggestions:false,onChanged:(_)=>setState((){}),decoration:const InputDecoration(labelText:'Deutsch',border:OutlineInputBorder())),
          if(right==null)TextButton(onPressed:busy?null:()=>check(skipped:true),child:const Text('لا أتذكر، أرني الإجابة')),
          if(right!=null)...[const Divider(),heading(right!?'أحسنت!':'راجع النموذج'),german(current.de),Text(current.ar),TextButton.icon(onPressed:()=>speak(context,current.de),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع'))],
        ])),
        const SizedBox(height:8),caption('النتيجة مستقلة عن درجة الدرس؛ قد توجد تعبيرات صحيحة أخرى غير النموذج.'),
      ]else...[
        LinaCoach(title:'أكملت جلسة اليوم',message:'استرجعت ${session.correct} من ${words.length} تعبيرات وفق النموذج. انتقل إلى الدرس الكامل أو راجع ما أخطأت فيه.',mood:'cheer'),
        const SizedBox(height:12),
        for(final e in words.indexed)Padding(padding:const EdgeInsets.only(bottom:6),child:GlassPanel(child:Row(children:[
          Icon(session.marks[e.$1]?Icons.check_circle_outline:Icons.refresh, color:auroraAccent(context)),
          const SizedBox(width:8),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[german(e.$2.de),Text(e.$2.ar)])),
        ]))),
        const SizedBox(height:8),
        if(dailyStudyCards(session).any((w)=>!widget.l.cards.containsKey(w.id)))
          OutlinedButton.icon(onPressed:busy?null:enroll,icon:const Icon(Icons.psychology_outlined),
            label:const Text('أضف كلمات الجلسة إلى ذاكرة لينا'))
        else caption('كلمات هذه الجلسة لها مواعيد مراجعة محفوظة.'),
        const SizedBox(height:8),
        if(session.correct<words.length)PrismAction(label:'راجع الكلمات التي أخطأت فيها',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyRecallGame(l:widget.l,initialLevel:session.unit.level,initialWords:words.indexed.where((e)=>!session.marks[e.$1]).map((e)=>e.$2).toList()))),icon:Icons.refresh),
        const SizedBox(height:8),
        PrismAction(label:'تابع الدرس الكامل',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>BriefPage(l:widget.l,unit:session.unit))),icon:Icons.school_outlined),
        const SizedBox(height:8),
        TextButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyReviewPage(l:widget.l))),child:const Text('مراجعة نقاط الضعف')),
        caption('جولة واحدة يوميًا لكل مستوى، محفوظة على الجهاز. هذه ليست شهادة إتقان.'),
      ],
      if(status.isNotEmpty)Text(status),
    ])),
    bottomNavigationBar:stage!=1?null:SafeArea(child:Padding(padding:const EdgeInsets.all(12),child:PrismAction(
      label:right==null?'تحقق من الإجابة':session.complete?'نتيجة الجلسة':'الكلمة التالية',
      onTap:busy?null:right!=null?next:input.text.trim().isNotEmpty?()=>check():null,icon:Icons.arrow_forward_rounded))),
  )));
}
