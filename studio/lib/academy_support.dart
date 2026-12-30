part of 'main.dart';

/// Independent, authored transfer exercises for the 13 first A1 lessons.
class AcademyTransferTask{
  const AcademyTransferTask(this.id,this.unit,this.situation,this.example,this.exampleAr,this.prompt,this.model,this.meaning,this.note,this.aliases);
  final String id,unit,situation,example,exampleAr,prompt,model,meaning,note;
  final List<String> aliases;
  bool accepts(String value)=>Exercise({'kind':'write','q':prompt,'answer':model,'why':note,'aliases':aliases}).accepts(value);
}
const academyTransferTasks=[
  AcademyTransferTask("greetings-formal","greetings","تلتقي بموظف في الصباح.","Guten Morgen.","صباح الخير.","حيِّ موظفًا في المساء.","Guten Abend.","تحية المساء.","Morgen للصباح وAbend للمساء.",[]),
  AcademyTransferTask("greetings-name","greetings","تتعرف إلى زميل اسمه عمر.","Ich heiße Omar.","اسمي عمر.","عرّف بنفسك في هذا الموقف: اسمك ليلى.","Ich heiße Leila.","اسمي ليلى.","heiße مع ich؛ ويمكن استعمال Mein Name ist.",["Mein Name ist Leila."]),
  AcademyTransferTask("cafe-tea","cafe","تطلب مشروبًا بأدب.","Einen Kaffee, bitte.","قهوة من فضلك.","اطلب شايًا بأدب مستخدمًا bitte.","Einen Tee, bitte.","شايًا من فضلك.","Tee مذكر، ولذلك einen في الطلب.",["Ich möchte einen Tee, bitte.","Ich hätte gern einen Tee, bitte."]),
  AcademyTransferTask("cafe-water","cafe","تطلب مشروبًا دون حليب.","Ohne Milch, bitte.","دون حليب، من فضلك.","اطلب كوب ماء: استخدم ein Glas Wasser وbitte.","Ein Glas Wasser, bitte.","كوب ماء، من فضلك.","Glas محايد؛ لذلك ein.",["Ich möchte ein Glas Wasser, bitte."]),
  AcademyTransferTask("station-destination","station","تحتاج تذكرة إلى برلين.","Eine Fahrkarte nach Berlin, bitte.","تذكرة إلى برلين.","اطلب تذكرة إلى هامبورغ مستخدمًا Fahrkarte وbitte.","Eine Fahrkarte nach Hamburg, bitte.","تذكرة إلى هامبورغ، من فضلك.","nach قبل وجهة المدينة.",["Ich möchte eine Fahrkarte nach Hamburg, bitte."]),
  AcademyTransferTask("station-location","station","تبحث عن محطة القطار.","Wo ist der Bahnhof?","أين محطة القطار؟","اسأل عن المسار رقم ثلاثة مستخدمًا Gleis 3.","Wo ist Gleis 3?","أين المسار 3؟","wo للسؤال عن المكان الثابت.",["Wo ist Gleis drei?"]),
  AcademyTransferTask("introduce-origin","introduce","تعرّف ببلد المنشأ.","Ich komme aus Jordanien.","أنا من الأردن.","قل إنك من مصر (Ägypten).","Ich komme aus Ägypten.","أنا من مصر.","aus للأصل.",["Aus Ägypten komme ich."]),
  AcademyTransferTask("introduce-city","introduce","تعرّف بمدينة الإقامة.","Ich wohne in Köln.","أسكن في كولونيا.","قل إنك تسكن في ميونخ (München).","Ich wohne in München.","أسكن في ميونخ.","in لمكان الإقامة.",["In München wohne ich."]),
  AcademyTransferTask("family-father","family","تقدم صورة عائلية.","Das ist meine Mutter.","هذه أمي.","قل: هذا أبي.","Das ist mein Vater.","هذا أبي.","mein مع الاسم المذكر في هذا التركيب.",[]),
  AcademyTransferTask("family-sibling","family","تذكر إخوتك.","Ich habe einen Bruder.","لدي أخ.","قل: لدي أخت.","Ich habe eine Schwester.","لدي أخت.","eine مع Schwester المؤنثة.",[]),
  AcademyTransferTask("numbers-cost","numbers","تسأل عن ثمن شيء.","Das kostet zehn Euro.","هذا يكلف عشرة يورو.","قل: هذا يكلف اثني عشر يورو. اكتب العدد بالحروف.","Das kostet zwölf Euro.","هذا يكلف اثني عشر يورو.","zwölf تعني 12.",[]),
  AcademyTransferTask("numbers-amount","numbers","تكتب مبلغًا بالحروف.","fünfundzwanzig","خمسة وعشرون","اكتب العدد 36 بالألمانية.","sechsunddreißig","ستة وثلاثون","الآحاد ثم und ثم العشرات.",[]),
  AcademyTransferTask("time-half","time","تحدد موعدًا.","Ich komme um halb neun.","آتي الساعة الثامنة والنصف.","اكتب: آتي الساعة السابعة والنصف، باستخدام halb.","Ich komme um halb acht.","آتي الساعة السابعة والنصف.","halb acht = 7:30.",[]),
  AcademyTransferTask("time-hour","time","تخبر شخصًا بالوقت.","Es ist zehn Uhr.","الساعة العاشرة.","قل: الساعة الثالثة تمامًا.","Es ist drei Uhr.","الساعة الثالثة.","Es ist ... Uhr للساعة الكاملة.",[]),
  AcademyTransferTask("food-bill","food","انتهيت من الأكل.","Die Rechnung, bitte.","الحساب من فضلك.","اطلب قائمة الطعام مستخدمًا Speisekarte وbitte.","Die Speisekarte, bitte.","قائمة الطعام من فضلك.","Speisekarte قائمة الطعام، Rechnung الحساب.",["Ich möchte die Speisekarte, bitte."]),
  AcademyTransferTask("food-soup","food","تطلب وجبة.","Ich möchte eine Suppe.","أود حساءً.","قل: أود سلطة (Salat).","Ich möchte einen Salat.","أود سلطة.","Salat مذكر في الألمانية، لذلك einen.",[]),
  AcademyTransferTask("shopping-try","shopping","تريد تجربة ثياب.","Kann ich die Jacke anprobieren?","هل أستطيع تجربة السترة؟","اسأل إن كنت تستطيع تجربة البنطال (Hose).","Kann ich die Hose anprobieren?","هل أستطيع تجربة البنطال؟","المصدر anprobieren في نهاية السؤال.",["Darf ich die Hose anprobieren?"]),
  AcademyTransferTask("shopping-price","shopping","تسأل عن ثمن منتج.","Wie viel kostet die Jacke?","كم ثمن السترة؟","اسأل عن ثمن الحذاء (Schuh) باستخدام Wie viel.","Wie viel kostet der Schuh?","كم ثمن الحذاء؟","der Schuh فاعل مع kostet.",[]),
  AcademyTransferTask("directions-right","directions","تعطي توجيهًا رسميًا.","Biegen Sie links ab.","انعطف يسارًا.","قل رسميًا: انعطف يمينًا.","Biegen Sie rechts ab.","انعطف يمينًا.","الفعل abbiegen منفصل.",["Biegen Sie nach rechts ab.","Biegen Sie bitte rechts ab."]),
  AcademyTransferTask("directions-straight","directions","توجه شخصًا للطريق.","Gehen Sie geradeaus.","اذهب مستقيمًا.","قل رسميًا: اذهب حتى إشارة المرور.","Gehen Sie bis zur Ampel.","اذهب حتى إشارة المرور.","bis zur = حتى الـ، مع Ampel المؤنثة.",["Gehen Sie bitte bis zur Ampel."]),
  AcademyTransferTask("routine-wake","routine","تصف روتينك.","Ich stehe um sechs Uhr auf.","أنهض في السادسة.","ابدأ بالوقت: في الثامنة أنهض.","Um acht Uhr stehe ich auf.","في الثامنة أنهض.","الوقت أولًا والفعل stehe ثانيًا وauf أخيرًا.",[]),
  AcademyTransferTask("routine-breakfast","routine","تصف روتين الصباح.","Am Morgen trinke ich Kaffee.","أشرب القهوة صباحًا.","ابدأ بـ Am Morgen: صباحًا أتناول الفطور.","Am Morgen frühstücke ich.","صباحًا أتناول الفطور.","الفعل المصرف يأتي ثانيًا.",[]),
  AcademyTransferTask("work-city","work","تتكلم عن عملك.","Ich arbeite in Berlin.","أعمل في برلين.","قل: أعمل في هامبورغ.","Ich arbeite in Hamburg.","أعمل في هامبورغ.","arbeiten in + المدينة.",["In Hamburg arbeite ich."]),
  AcademyTransferTask("work-learning","work","تتكلم عن التعلم.","Ich lerne Deutsch.","أتعلم الألمانية.","قل: أتعلم الألمانية كل يوم.","Ich lerne jeden Tag Deutsch.","أتعلم الألمانية كل يوم.","jeden Tag ظرف زمني.",["Ich lerne Deutsch jeden Tag.","Jeden Tag lerne ich Deutsch."]),
  AcademyTransferTask("health-symptom","health","تصف عرضًا للطبيب.","Ich habe Kopfschmerzen.","لدي صداع.","قل: لدي ألم في البطن (Bauchschmerzen).","Ich habe Bauchschmerzen.","لدي ألم في البطن.","haben للتعبير عن الأعراض.",[]),
  AcademyTransferTask("health-duration","health","تحدد بداية عرض.","Ich habe seit gestern Fieber.","لدي حمى منذ أمس.","قل: لدي حمى منذ اليوم.","Ich habe seit heute Fieber.","لدي حمى منذ اليوم.","seit مع بداية زمنية مستمرة.",["Seit heute habe ich Fieber."]),
];
List<AcademyTransferTask> transferFor(Unit u)=>academyTransferTasks.where((t)=>t.unit==u.id).toList();

Future<void> openStudySupport(BuildContext context,Learning l,Unit unit)async{
  await Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyStudySupport(l:l,unit:unit)));
}
class AcademyStudySupport extends StatelessWidget{
  const AcademyStudySupport({super.key,required this.l,required this.unit});
  final Learning l;
  final Unit unit;
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),l.prefs.getBool(nightPreference)??true),child:Builder(builder:(context)=>Scaffold(
    appBar:AppBar(title:const Text('مساعدة في الدرس')),
    body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
      LinaCoach(title:unit.title,message:unit.goal,mood:'welcome'),
      const SizedBox(height:12),
      if(unit.grammar.isNotEmpty)GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[heading('القاعدة ببساطة'),const SizedBox(height:8),Text(unit.grammar)])),
      if(unit.soundTip.isNotEmpty)...[const SizedBox(height:8),GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[heading('نصيحة النطق'),Text(unit.soundTip)]))],
      const SizedBox(height:8),
      if(unit.kind=='lesson'&&unit.pairs.isNotEmpty)GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        heading('أمثلة من الدرس'),const SizedBox(height:8),
        for(final pair in unit.pairs)Padding(padding:const EdgeInsets.only(bottom:8),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Row(children:[Expanded(child:german(pair[0],size:17)),IconButton(onPressed:()=>speak(context,pair[0]),icon:const Icon(Icons.volume_up_outlined))]),
          Text(pair[1]),
        ])),
      ])),
      const SizedBox(height:8),
      if(unit.words.isNotEmpty)GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        heading('مفردات تساعدك'),const SizedBox(height:8),
        for(final pair in unit.words)Padding(padding:const EdgeInsets.only(bottom:6),child:Row(children:[
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[german(pair[0],size:16),Text(pair[1])])),
          IconButton(onPressed:()=>speak(context,pair[0]),icon:const Icon(Icons.volume_up_outlined)),
        ])),
      ])),
      const SizedBox(height:12),
      if(transferFor(unit).isNotEmpty)PrismAction(label:'تطبيق إضافي لهذا الدرس',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyTransferPage(l:l,tasks:transferFor(unit)))),icon:Icons.edit_note_rounded),
      if(advancedFor(unit.level).isNotEmpty)PrismAction(label:'تطبيق متقدم لهذا المستوى',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyAdvancedHub(l:l,level:unit.level))),icon:Icons.edit_note_rounded),
      if(unit.kind!='lesson')TextButton(onPressed:()=>showReading(context,unit),child:const Text('ارجع إلى النص')),
      const SizedBox(height:8),
      caption('المساعدة متاحة أثناء التعلّم والمراجعة. لا تضيف درجات أو تغيّر نتيجة السؤال السابق.'),
      TextButton(onPressed:()=>Navigator.pop(context),child:const Text('العودة إلى الدرس')),
    ])),
  )));
}

class AcademyTransferHub extends StatelessWidget{
  const AcademyTransferHub({super.key,required this.l});
  final Learning l;
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('التطبيق الإضافي A1')),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
    LinaCoach(title:'من المعرفة إلى الاستخدام',message:'تدرّب على مواقف جديدة لكل موضوع، دون تغيير درجات المنهج.',mood:'welcome'),
    const SizedBox(height:12),
    for(final u in l.forLevel('A1').where((u)=>transferFor(u).isNotEmpty))Padding(padding:const EdgeInsets.only(bottom:8),child:GlassPanel(child:ListTile(
      contentPadding:EdgeInsets.zero,title:Text(u.title),subtitle:caption('${transferFor(u).where((t)=>academyLastAnswer(l,'transfer',t.id)==true).length} / ${transferFor(u).length}'),
      trailing:const Icon(Icons.chevron_left),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyTransferPage(l:l,tasks:transferFor(u)))),
    ))),
  ])));
}
class AcademyTransferPage extends StatefulWidget{
  const AcademyTransferPage({super.key,required this.l,required this.tasks});
  final Learning l;
  final List<AcademyTransferTask> tasks;
  @override State<AcademyTransferPage> createState()=>_AcademyTransferPageState();
}
class _AcademyTransferPageState extends State<AcademyTransferPage>{
  final input=TextEditingController();
  int at=0,correct=0;
  bool hint=false,busy=false,finished=false;
  bool? right;
  String error='';
  AcademyTransferTask get task=>widget.tasks[at];
  @override void dispose(){input.dispose();super.dispose();}
  Future<void> check()async{
    if(busy||right!=null||input.text.trim().isEmpty)return;
    FocusScope.of(context).unfocus();
    final ok=task.accepts(input.text);
    setState((){busy=true;error='';});
    try{await saveAcademyAnswer(widget.l,'transfer',task.id,ok);if(mounted)setState((){right=ok;if(ok)correct++;});}
    catch(_){if(mounted)setState(()=>error='تعذّر حفظ المحاولة.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  void next(){
    if(right==null||busy)return;
    setState((){if(at+1==widget.tasks.length){finished=true;return;}at++;right=null;hint=false;input.clear();error='';});
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('طبّق ما تعلّمته')),
    body:GlassBackdrop(child:ListView(key:ValueKey('$at-$finished'),padding:const EdgeInsets.all(16),children:[
      if(widget.tasks.isEmpty)const Text('لا توجد تطبيقات إضافية.')else if(finished)...[
        LinaCoach(title:'أكملت التدريب الإضافي',message:'أجبت عن $correct من ${widget.tasks.length} تطبيقات. النتائج مستقلة عن درجة المنهج.',mood:'cheer'),
        const SizedBox(height:12),PrismAction(label:'العودة إلى الدرس',onTap:()=>Navigator.pop(context),icon:Icons.arrow_back_rounded),
      ]else...[
        Row(children:[Expanded(child:progress(at/widget.tasks.length)),const SizedBox(width:8),PrismRatio(done:at+1,total:widget.tasks.length)]),
        const SizedBox(height:12),
        LinaCoach(title:'موقف جديد',message:task.situation,mood:'welcome'),
        const SizedBox(height:12),
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          heading(task.prompt),
          TextButton.icon(onPressed:()=>setState(()=>hint=!hint),icon:const Icon(Icons.lightbulb_outline),label:Text(hint?'أخفِ المثال':'ساعدني بمثال مشابه')),
          if(hint)...[german(task.example,size:18),Text(task.exampleAr),Text(task.note)],
          const SizedBox(height:8),
          TextField(controller:input,enabled:!busy&&right==null,textDirection:TextDirection.ltr,autocorrect:false,enableSuggestions:false,onChanged:(_)=>setState((){}),decoration:const InputDecoration(labelText:'اكتب بالألمانية',border:OutlineInputBorder())),
          if(right!=null)...[
            const Divider(),heading(right!?'أحسنت!':'قارن بالصياغة النموذجية'),german(task.model,size:19),Text(task.meaning),Text(task.note),
            TextButton.icon(onPressed:()=>speak(context,task.model),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع إلى النموذج')),
          ],
          if(error.isNotEmpty)Text(error),
        ])),
        const SizedBox(height:8),caption('التصحيح يطابق النموذج والبدائل المحددة. قد تكون هناك صياغات صحيحة أخرى.'),
      ],
    ])),
    bottomNavigationBar:finished||widget.tasks.isEmpty?null:SafeArea(child:Padding(padding:const EdgeInsets.all(12),child:PrismAction(
      label:right==null?'تحقق من التطبيق':at+1==widget.tasks.length?'النتيجة':'التطبيق التالي',
      onTap:busy?null:right!=null?next:input.text.trim().isNotEmpty?check:null,icon:Icons.arrow_forward_rounded))),
  );
}
