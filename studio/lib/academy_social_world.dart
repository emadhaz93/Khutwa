part of 'main.dart';

/// Local achievements, never money, paid rewards, or cloud rankings.
DateTime linaWeekStart(DateTime now){
  final d=DateTime(now.year,now.month,now.day);
  return DateTime(d.year,d.month,d.day-(d.weekday-1));
}
String linaCupKey(String level,DateTime now)=>'studio.lina.cup.v1.$level.${dailyStudyDate(linaWeekStart(now))}';
int linaCupSeed(String level,DateTime now){
  final d=linaWeekStart(now);
  return d.year*100000+d.month*1000+d.day*10+Learning.levels.indexOf(level);
}
List<BattleQuestion> linaCupQuestions(Learning l,String level,DateTime now)=>battleQuestions(memoryWords(l,level),linaCupSeed(level,now));
List<int> linaCupMarks(Learning l,String level,DateTime now,List<BattleQuestion> questions){
  try{
    final raw=jsonDecode(l.prefs.getString(linaCupKey(level,now))??'[]');
    if(raw is List&&raw.length<=questions.length){
      for(int i=0;i<raw.length;i++){if(raw[i] is! int||raw[i]<0||raw[i]>=questions[i].options.length)return [];}
      return List<int>.from(raw);
    }
  }catch(_){}
  return [];
}
int linaCupScore(List<BattleQuestion> questions,List<int> marks)=>marks.indexed.where((e)=>questions[e.$1].correct==e.$2).length;
Future<void> linaSaveCup(Learning l,String level,DateTime now,List<BattleQuestion> questions,List<int> marks)async{
  final old=linaCupMarks(l,level,now,questions);
  if(marks.length!=old.length+1||marks.length>questions.length||!old.indexed.every((e)=>marks[e.$1]==e.$2)||marks.last<0||marks.last>=questions[marks.length-1].options.length)throw StateError('Invalid cup attempt');
  if(!await l.prefs.setString(linaCupKey(level,now),jsonEncode(marks)))throw StateError('Save failed');
}
class AcademyWeeklyCup extends StatefulWidget{
  const AcademyWeeklyCup({super.key,required this.l,this.date});
  final Learning l;
  final DateTime? date;
  @override State<AcademyWeeklyCup> createState()=>_AcademyWeeklyCupState();
}
class _AcademyWeeklyCupState extends State<AcademyWeeklyCup>{
  late final date=widget.date??DateTime.now();
  late final level=widget.l.level;
  late final questions=linaCupQuestions(widget.l,level,date);
  late List<int> marks=linaCupMarks(widget.l,level,date,questions);
  int? shown;
  bool busy=false;
  String error='';
  Future<void> answer(int choice)async{
    if(busy||shown!=null||marks.length>=questions.length)return;
    setState((){busy=true;error='';});
    try{
      final next=[...marks,choice];
      await linaSaveCup(widget.l,level,date,questions,next);
      if(mounted)setState((){shown=marks.length;marks=next;});
    }catch(_){if(mounted)setState(()=>error='تعذّر حفظ الإجابة. أعد المحاولة.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context){
    final at=shown??marks.length,done=at>=questions.length,score=linaCupScore(questions,marks);
    return Scaffold(appBar:AppBar(title:const Text('Lina Championship')),bottomNavigationBar:shown==null?null:SafeArea(child:Padding(padding:const EdgeInsets.all(12),child:PrismAction(label:marks.length==questions.length?'النتيجة':'التالي',icon:Icons.arrow_forward,onTap:()=>setState(()=>shown=null)))),body:GlassBackdrop(child:ListView(key:ValueKey('cup-$at'),padding:const EdgeInsets.all(16),children:[
      LinaCoach(title:'بطولة الأسبوع الشخصية',message:'عشرة أسئلة ثابتة لمستواك هذا الأسبوع. احفظ تقدمك وأكمل متى شئت. لا يوجد ترتيب عام أو منافسون عبر الإنترنت.',mood:'welcome'),
      const SizedBox(height:12),caption('$level · أسبوع ${dailyStudyDate(linaWeekStart(date))}'),
      if(questions.isEmpty)const Text('لا توجد مفردات كافية لهذا المستوى.')
      else if(done)...[
        Icon(score>=8?Icons.emoji_events_rounded:Icons.star_outline,size:80,color:auroraAccent(context)),
        heading(score>=8?'كأس الأسبوع!':'أكملت بطولة الأسبوع'),
        Text('$score / ${questions.length} إجابة صحيحة'),
        caption('الكأس عند ثماني إجابات صحيحة على الأقل. البطولة تدريب شخصي وليست شهادة مستوى.'),
        TextButton(onPressed:()=>Navigator.pop(context),child:const Text('العودة إلى المدينة')),
      ]else...[
        Text('السؤال ${at+1} من ${questions.length}'),progress(marks.length/questions.length),
        const SizedBox(height:12),
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          heading('اختر المعنى'),german(questions[at].word.de,size:24),
          for(final e in questions[at].options.indexed)Padding(padding:const EdgeInsets.only(top:8),child:OutlinedButton(
            key:ValueKey('cup-option:${e.$1}'),onPressed:busy||shown!=null?null:()=>answer(e.$1),child:Text(e.$2))),
          if(shown!=null)...[heading(marks[at]==questions[at].correct?'أحسنت!':'راجع الإجابة'),Text(questions[at].word.ar)],
        ])),
      ],
      if(error.isNotEmpty)Text(error),
    ])));
  }
}

class LinaFurniture{
  const LinaFurniture(this.id,this.title,this.cost,this.icon);
  final String id,title;
  final int cost;
  final IconData icon;
}
const linaFurniture=[
  LinaFurniture('plant','نبتة خضراء',10,Icons.local_florist_outlined),
  LinaFurniture('lamp','مصباح القراءة',15,Icons.lightbulb_outline),
  LinaFurniture('books','مكتبة صغيرة',25,Icons.menu_book_outlined),
  LinaFurniture('sofa','أريكة مريحة',30,Icons.chair_outlined),
  LinaFurniture('desk','مكتب الدراسة',40,Icons.desk_outlined),
  LinaFurniture('globe','مجسم العالم',50,Icons.public),
];
const linaHomeKey='studio.lina.home.v1';
Set<String> linaHomeItems(Learning l)=>(l.prefs.getStringList(linaHomeKey)??[]).where((id)=>linaFurniture.any((f)=>f.id==id)).toSet();
int linaCoinsEarned(Learning l)=>l.lessonCount*10+academyInteractiveTales.where((t)=>linaTaleComplete(l,t)).length*10;
int linaCoinsBalance(Learning l)=>math.max(0,linaCoinsEarned(l)-linaFurniture.where((f)=>linaHomeItems(l).contains(f.id)).fold<int>(0,(n,f)=>n+f.cost));
Future<bool> linaBuyFurniture(Learning l,LinaFurniture item)async{
  final official=linaFurniture.where((f)=>f.id==item.id).firstOrNull;
  if(official==null||official.cost!=item.cost)return false;
  final owned=linaHomeItems(l);
  if(owned.contains(item.id)||linaCoinsBalance(l)<official.cost)return false;
  if(!await l.prefs.setStringList(linaHomeKey,[...owned,item.id]))throw StateError('Save failed');
  return true;
}
class AcademyLinaHome extends StatefulWidget{
  const AcademyLinaHome({super.key,required this.l});
  final Learning l;
  @override State<AcademyLinaHome> createState()=>_AcademyLinaHomeState();
}
class _AcademyLinaHomeState extends State<AcademyLinaHome>{
  bool busy=false;
  String status='';
  Future<void> buy(LinaFurniture item)async{
    if(busy)return;
    setState(()=>busy=true);
    try{
      final ok=await linaBuyFurniture(widget.l,item);
      if(mounted)setState(()=>status=ok?'أضفنا ${item.title} إلى منزلك.':'لا يمكن شراء هذه القطعة.');
    }catch(_){if(mounted)setState(()=>status='تعذّر حفظ المنزل.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context){
    final l=widget.l,owned=linaHomeItems(l),balance=linaCoinsBalance(l);
    return Scaffold(appBar:AppBar(title:const Text('Lina Home')),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
      LinaCoach(title:'منزلك في مدينة لينا',message:'احصل على 10 عملات افتراضية لكل درس مكتمل للمرة الأولى ولكل قصة تفاعلية مكتملة. لا شراء بأموال حقيقية.',mood:'welcome'),
      const SizedBox(height:12),GlassPanel(child:Column(children:[
        heading('عملاتك: $balance'),caption('إجمالي المكتسب: ${linaCoinsEarned(l)}'),
        const SizedBox(height:12),
        Container(width:double.infinity,padding:const EdgeInsets.all(18),decoration:BoxDecoration(color:const Color(0xffe7dccb),borderRadius:BorderRadius.circular(18)),child:Column(children:[
          const Icon(Icons.home_rounded,size:56,color:Color(0xff5c426f)),
          const SizedBox(height:10),
          if(owned.isEmpty)const Text('غرفتك بانتظار اللمسة الأولى',style:TextStyle(color:Color(0xff40334b))),
          Wrap(spacing:16,runSpacing:12,children:[for(final f in linaFurniture)if(owned.contains(f.id))Column(mainAxisSize:MainAxisSize.min,children:[Icon(f.icon,size:38,color:const Color(0xff5c426f)),Text(f.title,style:const TextStyle(color:Color(0xff40334b)))])]),
        ])),
      ])),
      const SizedBox(height:12),heading('متجر الأثاث'),
      for(final f in linaFurniture)Padding(padding:const EdgeInsets.only(top:8),child:GlassPanel(child:ListTile(
        leading:Icon(f.icon),title:Text(f.title),subtitle:Text(owned.contains(f.id)?'موجود في منزلك':'${f.cost} عملة افتراضية'),
        trailing:owned.contains(f.id)?const Icon(Icons.check_circle_outline):TextButton(onPressed:busy||balance<f.cost?null:()=>buy(f),child:const Text('شراء')),
      ))),
      if(status.isNotEmpty)Text(status),
      const SizedBox(height:8),caption('الأثاث للزينة فقط؛ لا يفتح دروسًا مقفلة ولا توجد مكافآت عشوائية أو عقوبات على الغياب.'),
    ])));
  }
}

class LinaTaleChoice{
  const LinaTaleChoice(this.text,this.feedback,this.next);
  final String text,feedback;
  final int next;
}
class LinaTaleScene{
  const LinaTaleScene(this.de,this.ar,this.choices);
  final String de,ar;
  final List<LinaTaleChoice> choices;
}
class LinaTale{
  const LinaTale(this.id,this.level,this.title,this.icon,this.scenes);
  final String id,level,title;
  final IconData icon;
  final List<LinaTaleScene> scenes;
}
const academyInteractiveTales=[
  LinaTale('cafe','A1','مقهى لينا',Icons.local_cafe_outlined,[
    LinaTaleScene('Guten Tag! Möchten Sie Tee oder Kaffee?','مرحبًا! هل تريد شايًا أم قهوة؟',[
      LinaTaleChoice('Einen Tee, bitte.','Tee = شاي.',1),LinaTaleChoice('Einen Kaffee, bitte.','Kaffee = قهوة.',2)]),
    LinaTaleScene('Möchten Sie Zucker zum Tee?','هل تريد سكرًا مع الشاي؟',[
      LinaTaleChoice('Ja, bitte.','وافقت بأدب.',3),LinaTaleChoice('Nein, danke.','رفضت بأدب.',4)]),
    LinaTaleScene('Mit Milch oder ohne Milch?','مع الحليب أم دونه؟',[
      LinaTaleChoice('Mit Milch, bitte.','mit = مع.',3),LinaTaleChoice('Ohne Milch, bitte.','ohne = دون.',4)]),
    LinaTaleScene('Sehr gern. Hier ist Ihr Getränk.','بكل سرور. ها هو مشروبك.',[]),
    LinaTaleScene('Alles klar. Ich bringe Ihnen das Getränk gleich.','حسنًا. سأحضر لك المشروب حالًا.',[]),
  ]),
  LinaTale('trip','A2','رحلة نهاية الأسبوع',Icons.train_outlined,[
    LinaTaleScene('Wohin möchtest du am Wochenende fahren?','إلى أين تريد الذهاب في نهاية الأسبوع؟',[
      LinaTaleChoice('Ich möchte nach Hamburg fahren.','nach + مدينة.',1),LinaTaleChoice('Ich möchte nach Köln fahren.','اخترت مدينة كولونيا.',2)]),
    LinaTaleScene('Möchtest du das Miniaturmuseum besuchen oder am Hafen spazieren gehen?','هل تزور متحف المجسمات أم تتمشى في الميناء؟',[
      LinaTaleChoice('Ich möchte das Museum besuchen.','besuchen = يزور.',3),LinaTaleChoice('Ich möchte am Hafen spazieren gehen.','am Hafen = عند الميناء.',4)]),
    LinaTaleScene('Möchtest du den Dom sehen oder am Rhein spazieren gehen?','هل تريد رؤية الكاتدرائية أم المشي عند نهر الراين؟',[
      LinaTaleChoice('Ich möchte den Dom sehen.','den Dom = الكاتدرائية في حالة المفعول به.',3),LinaTaleChoice('Ich möchte am Rhein spazieren gehen.','am Rhein = عند الراين.',4)]),
    LinaTaleScene('Wir kaufen die Eintrittskarten vor Ort.','سنشتري تذاكر الدخول في المكان.',[]),
    LinaTaleScene('Wir nehmen einen Stadtplan mit und gehen zu Fuß.','سنأخذ خريطة المدينة ونذهب سيرًا.',[]),
  ]),
  LinaTale('work','B1','يوم عمل جديد',Icons.work_outline,[
    LinaTaleScene('Wie möchtest du dich auf das Gespräch vorbereiten?','كيف تريد الاستعداد للمقابلة؟',[
      LinaTaleChoice('Ich informiere mich über die Firma.','sich informieren über = يستعلم عن.',1),LinaTaleChoice('Ich übe meine Selbstvorstellung.','Selbstvorstellung = التعريف بالنفس.',2)]),
    LinaTaleScene('Was interessiert dich an unserem Unternehmen?','ما الذي يثير اهتمامك بشركتنا؟',[
      LinaTaleChoice('Mich interessieren Ihre Projekte.','Mich interessieren = تثير اهتمامي.',3),LinaTaleChoice('Ich möchte mehr über Ihr Team erfahren.','erfahren = يعرف.',4)]),
    LinaTaleScene('Welche Erfahrungen bringst du mit?','ما الخبرات التي لديك؟',[
      LinaTaleChoice('Ich habe bereits im Team gearbeitet.','bereits = مسبقًا.',3),LinaTaleChoice('Ich bin bereit, Neues zu lernen.','bereit sein = يكون مستعدًا.',4)]),
    LinaTaleScene('Vielen Dank für das Gespräch. Wir melden uns nächste Woche.','شكرًا للمقابلة. سنتواصل الأسبوع المقبل.',[]),
    LinaTaleScene('Gerne erzählen wir dir mehr über die Aufgaben.','يسرنا إخبارك بالمزيد عن المهام.',[]),
  ]),
];
String linaTaleKey(LinaTale t)=>'studio.lina.tale.complete.v1.${t.id}';
bool linaTaleComplete(Learning l,LinaTale t)=>l.prefs.getBool(linaTaleKey(t))==true;
Future<void> linaFinishTale(Learning l,LinaTale t)async{
  if(!linaTaleComplete(l,t)&&!await l.prefs.setBool(linaTaleKey(t),true))throw StateError('Save failed');
}
class AcademyInteractiveStories extends StatefulWidget{
  const AcademyInteractiveStories({super.key,required this.l});
  final Learning l;
  @override State<AcademyInteractiveStories> createState()=>_AcademyInteractiveStoriesState();
}
class _AcademyInteractiveStoriesState extends State<AcademyInteractiveStories>{
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Lina TV')),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
    LinaCoach(title:'اختر أحداث القصة',message:'قصص نصية مصوّرة بالأيقونات مع نطق الجهاز عند الطلب. اختياراتك تغيّر المشهد التالي. ليست فيديوهات متحركة.',mood:'welcome'),
    for(final t in academyInteractiveTales)Padding(padding:const EdgeInsets.only(top:10),child:GlassPanel(child:ListTile(leading:Icon(t.icon),title:Text(t.title),subtitle:caption('${t.level} · ${linaTaleComplete(widget.l,t)?'مكتملة':'قصة تفاعلية'}'),trailing:const Icon(Icons.chevron_left),onTap:()async{
      await Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyTalePage(l:widget.l,tale:t)));if(mounted)setState((){});
    }))),
  ])));
}
class AcademyTalePage extends StatefulWidget{
  const AcademyTalePage({super.key,required this.l,required this.tale});
  final Learning l;
  final LinaTale tale;
  @override State<AcademyTalePage> createState()=>_AcademyTalePageState();
}
class _AcademyTalePageState extends State<AcademyTalePage>{
  int at=0;bool translation=false,busy=false,saved=false;String feedback='',error='';
  Future<void> finish()async{
    if(busy||widget.tale.scenes[at].choices.isNotEmpty)return;
    setState(()=>busy=true);
    try{await linaFinishTale(widget.l,widget.tale);if(mounted)setState(()=>saved=true);}
    catch(_){if(mounted)setState(()=>error='تعذّر حفظ القصة.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context){
    final scene=widget.tale.scenes[at];
    return Scaffold(appBar:AppBar(title:Text(widget.tale.title)),body:GlassBackdrop(child:ListView(key:ValueKey('tale-$at'),padding:const EdgeInsets.all(16),children:[
      Icon(widget.tale.icon,size:90,color:auroraAccent(context)),
      if(feedback.isNotEmpty)caption(feedback),
      GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        german(scene.de,size:24),
        TextButton.icon(onPressed:()=>speak(context,scene.de),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع')),
        TextButton(onPressed:()=>setState(()=>translation=!translation),child:Text(translation?'أخفِ الترجمة':'اعرض الترجمة')),
        if(translation)Text(scene.ar),
      ])),
      for(final c in scene.choices)Padding(padding:const EdgeInsets.only(top:8),child:OutlinedButton(onPressed:()=>setState((){at=c.next;translation=false;feedback=c.feedback;}),child:german(c.text))),
      if(scene.choices.isEmpty)...[
        if(saved)heading('حُفظ إنجاز القصة')
        else PrismAction(label:'أكمل القصة واحفظ الإنجاز',icon:Icons.check_circle_outline,onTap:busy?null:finish),
        if(saved)TextButton(onPressed:()=>setState((){at=0;saved=false;translation=false;feedback='';error='';}),child:const Text('جرّب مسارًا مختلفًا')),
      ],
      if(error.isNotEmpty)Text(error),
      caption('الاختيارات هنا للتعبير عن تفضيلاتك وليست اختبارًا بدرجات.'),
    ])));
  }
}
