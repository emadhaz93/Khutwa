part of 'main.dart';

/// Original introductory practice for Arabic-speaking beginners.
/// Sound tasks assess spelling/recognition, not phoneme accuracy.
class FoundationTopic {
  const FoundationTopic(this.id,this.title,this.rule,this.examples,this.tasks);
  final String id,title,rule;
  final List<List<String>> examples;
  final List<AcademyStoryTask> tasks;
}
const foundationTopics=[
  FoundationTopic('alphabet','الأحرف الألمانية','تتكوّن الأبجدية الأساسية من 26 حرفًا، وتستخدم الألمانية أيضًا ä وö وü وß. انتبه إلى الفرق بين اسم الحرف وصوته داخل الكلمة.',[
    ['A B C D E F G H I J K L M N O P Q R S T U V W X Y Z','الأحرف الكبيرة من A إلى Z'],
    ['a b c d e f g h i j k l m n o p q r s t u v w x y z','الأحرف الصغيرة'],
    ['Ä Ö Ü ß','رموز إضافية؛ توجد أيضًا ẞ الكبيرة'],
    ['Name','اسم — يبدأ بحرف N'],
  ],[
    AcademyStoryTask('أي حرف صغير يقابل B؟','b','B هو الشكل الكبير وb هو الشكل الصغير.',options:['d','b','p']),
    AcademyStoryTask('أي كلمة تحتوي على ü؟','Tür','Tür تعني بابًا وتحتوي على ü.',options:['Tour','Tag','Tür']),
    AcademyStoryTask('اكتب الحروف الصغيرة المقابلة لـ A B C متصلة.','abc','a وb وc هي الأشكال الصغيرة.'),
  ]),
  FoundationTopic('ei_ie','الفرق بين ei وie','في الكلمات الشائعة مثل mein تُقرأ ei بصوت مزدوج، بينما ie في wie تدل غالبًا على i طويلة. لا تقلب ترتيب الحرفين.',[
    ['mein','لي / خاصتي'],
    ['drei','ثلاثة'],
    ['wie','كيف'],
    ['sieben','سبعة'],
  ],[
    AcademyStoryTask('اختر الكلمة التي تعني ثلاثة.','drei','drei تحتوي على ei.',options:['die','drei','sie']),
    AcademyStoryTask('أي كلمة تعني كيف؟','wie','wie تكتب ie.',options:['wie','weiß','Wein']),
    AcademyStoryTask('أكمل الكلمة بمعنى سبعة: s__ben (اكتب الحرفين فقط).','ie','sieben تحتوي على ie.'),
  ]),
  FoundationTopic('sch_ch','الأصوات sch وch','sch قريبة من الشين العربية. بعد i في ich يُنطق ch باحتكاك خفيف قرب الحنك الصلب؛ بعد a في Bach يكون الصوت خلفيًا. استمع ولا تعتمد على كتابة النطق بالعربية فقط.',[
    ['Schule','مدرسة'],
    ['ich','أنا'],
    ['Bach','جدول ماء'],
    ['Kirche','كنيسة'],
  ],[
    AcademyStoryTask('اختر الكلمة التي تبدأ بـ sch.','Schule','Schule تبدأ بثلاثة أحرف sch.',options:['ich','Bach','Schule']),
    AcademyStoryTask('أي كلمة تعني أنا؟','ich','الضمير ich يعني أنا.',options:['ich','Schule','Bach']),
    AcademyStoryTask('أكمل الكلمة: Kir__e (كنيسة؛ اكتب الحرفين الناقصين).','ch','Kirche تكتب ch لا sch.'),
  ]),
  FoundationTopic('umlaut','الأصوات ä وö وü','ü: قرّب اللسان من وضع i مع تدوير الشفتين. ö: قرّب اللسان من وضع e مع تدويرهما. ä تختلف عن a؛ طول الحركة والسياق يؤثران في النطق. هذه ملاحظات تقريبية للتدريب.',[
    ['Tür','باب'],
    ['schön','جميل'],
    ['Äpfel','تفاح (جمع)'],
    ['schon','بالفعل'],
  ],[
    AcademyStoryTask('أي كلمة تعني جميلًا؟','schön','schön فيها ö، أما schon فتعني بالفعل.',options:['schon','schön','Schule']),
    AcademyStoryTask('اختر كلمة باب.','Tür','Tür تكتب ü.',options:['Tür','Tour','Tag']),
    AcademyStoryTask('اكتب كلمة جميل بالألمانية.','schön','يمكن كتابة schoen عند عدم توفر ö؛ schon لها معنى مختلف.'),
  ]),
  FoundationTopic('pronouns','الضمائر الشخصية','ich أنا، du أنت بصيغة غير رسمية، er هو، sie هي، es ضمير للمحايد نحويًا، وقد يشير إلى شخص أو شيء، wir نحن، ihr أنتم غير رسمي، sie هم/هن، وSie للمخاطبة الرسمية.',[
    ['Ich bin Lina.','أنا لينا.'],
    ['Du bist hier.','أنت هنا.'],
    ['Wir sind hier.','نحن هنا.'],
    ['Sie sind hier.','حضرتك/حضراتكم هنا، في السياق الرسمي'],
  ],[
    AcademyStoryTask('أي ضمير يعني نحن؟','wir','wir ضمير المتكلمين الجمع.',options:['ich','ihr','wir']),
    AcademyStoryTask('اختر الضمير الرسمي لمخاطبة موظف.','Sie','Sie تُكتب بحرف كبير عند المخاطبة الرسمية.',options:['du','Sie','wir']),
    AcademyStoryTask('اكتب الضمير الألماني الذي يعني أنا.','ich','ich هو ضمير المتكلم المفرد.'),
  ]),
  FoundationTopic('sein','الفعل sein: يكون','تصريف sein غير منتظم: ich bin، du bist، er/sie/es ist، wir sind، ihr seid، sie/Sie sind. لا تستخدم المصدر sein بدل الصيغة المصرفة.',[
    ['Ich bin Lina.','أنا لينا.'],
    ['Du bist hier.','أنت هنا.'],
    ['Er ist hier.','هو هنا.'],
    ['Wir sind in Berlin.','نحن في برلين.'],
  ],[
    AcademyStoryTask('أكمل: Ich ___ Lina.','bin','sein مع ich يصبح bin.',options:['ist','bin','sind']),
    AcademyStoryTask('أكمل: Du ___ hier.','bist','مع du نستخدم bist.',options:['bist','seid','bin']),
    AcademyStoryTask('أكمل: Wir ___ in Berlin.','sind','مع wir نقول sind.'),
  ]),
  FoundationTopic('haben','الفعل haben: يمتلك','تصريف haben: ich habe، du hast، er/sie/es hat، wir haben، ihr habt، sie/Sie haben. نستخدمه أيضًا للتعبير عن وجود شيء أو شعور في تعبيرات محددة.',[
    ['Ich habe Zeit.','لدي وقت.'],
    ['Du hast Zeit.','لديك وقت.'],
    ['Sie hat einen Bruder.','لديها أخ.'],
    ['Wir haben Zeit.','لدينا وقت.'],
  ],[
    AcademyStoryTask('أكمل: Er ___ Zeit.','hat','مع er تأتي hat.',options:['habe','haben','hat']),
    AcademyStoryTask('أكمل: Du ___ Zeit.','hast','du تأخذ hast.',options:['hat','hast','habt']),
    AcademyStoryTask('اكتب: لدي وقت.','Ich habe Zeit.','مع ich نقول habe ثم Zeit.'),
  ]),
  FoundationTopic('present','تصريف الأفعال المنتظمة','مع lernen نحذف en ونضيف النهايات: ich lerne، du lernst، er lernt، wir lernen، ihr lernt، sie/Sie lernen. بعض الأفعال تحتاج تغييرات إضافية.',[
    ['Ich lerne Deutsch.','أتعلم الألمانية.'],
    ['Du lernst Deutsch.','أنت تتعلم الألمانية.'],
    ['Er lernt Deutsch.','هو يتعلم الألمانية.'],
    ['Wir lernen Deutsch.','نتعلم الألمانية.'],
  ],[
    AcademyStoryTask('أكمل: Du ___ Deutsch.','lernst','نهاية du هنا st.',options:['lerne','lernst','lernen']),
    AcademyStoryTask('أكمل: Er ___ Deutsch.','lernt','نهاية er هنا t.',options:['lernt','lernst','lernen']),
    AcademyStoryTask('اكتب: نحن نتعلم الألمانية.','Wir lernen Deutsch.','مع wir نستخدم lernen.'),
  ]),
  FoundationTopic('articles','الأسماء وأدوات التعريف','احفظ الاسم مع أداته: der للمذكر، die للمؤنث، das للمحايد في حالة الرفع. الجمع في الرفع مع die. الجنس النحوي لا يتطابق دائمًا مع العربية.',[
    ['der Kaffee','القهوة'],
    ['die Tasse','الفنجان'],
    ['das Buch','الكتاب'],
    ['die Bücher','الكتب'],
  ],[
    AcademyStoryTask('أداة Kaffee في الرفع؟','der','نحفظ der Kaffee كوحدة واحدة.',options:['das','die','der']),
    AcademyStoryTask('أداة Buch في الرفع؟','das','das Buch اسم محايد.',options:['die','das','der']),
    AcademyStoryTask('اكتب الفنجان مع أداة التعريف في الرفع.','die Tasse','Tasse مؤنث، لذلك die.'),
  ]),
  FoundationTopic('word_order','ترتيب الجملة والسؤال','في الجملة الخبرية الرئيسية يكون الفعل المصرف في الموقع الثاني. في السؤال بنعم أو لا يكون أولًا. مع أداة استفهام يأتي الفعل بعدها.',[
    ['Ich lerne Deutsch.','أتعلم الألمانية.'],
    ['Heute lerne ich Deutsch.','اليوم أتعلم الألمانية.'],
    ['Lernst du Deutsch?','هل تتعلم الألمانية؟'],
    ['Wo wohnst du?','أين تسكن؟'],
  ],[
    AcademyStoryTask('اختر الجملة الصحيحة.','Heute lerne ich Deutsch.','Heute أول عنصر ثم lerne ثم ich.',options:['Heute ich lerne Deutsch.','Heute lerne ich Deutsch.','Heute Deutsch ich lerne.']),
    AcademyStoryTask('أي سؤال صحيح؟','Lernst du Deutsch?','الفعل أولًا في سؤال نعم أو لا.',options:['Du Deutsch lernst?','Deutsch du lernst?','Lernst du Deutsch?']),
    AcademyStoryTask('اكتب السؤال: أين تسكن؟ (غير رسمي)','Wo wohnst du?','Wo ثم wohnst ثم du.'),
  ]),

  FoundationTopic('accusative','المفعول به وأداة النكرة','في جملة الطلب يتغير ein للمذكر إلى einen في حالة النصب. تبقى eine للمؤنث وein للمحايد. احفظ جنس الاسم مع مفرداته.',[
    ['Ich möchte einen Kaffee.','أود قهوة.'],
    ['Ich möchte eine Suppe.','أود حساءً.'],
    ['Ich möchte ein Brot.','أود خبزًا.'],
    ['Ich habe einen Bruder.','لدي أخ.'],
  ],[
    AcademyStoryTask('أكمل: Ich möchte ___ Kaffee.','einen','Kaffee مذكر ومفعول به، لذلك einen.',options:['ein','einen','eine']),
    AcademyStoryTask('أكمل: Ich möchte ___ Suppe.','eine','Suppe مؤنثة، وتبقى eine في النصب.',options:['einen','ein','eine']),
    AcademyStoryTask('صحح: Ich möchte einen Brot.','Ich möchte ein Brot.','Brot محايد، فتكون الأداة ein.'),
  ]),
  FoundationTopic('negation','النفي مع kein وnicht','نستخدم kein غالبًا لنفي اسم غير معرف، ويتغير حسب الجنس والحالة. نستخدم nicht لنفي صفة أو فعل أو عنصر محدد.',[
    ['Ich habe kein Fieber.','ليست لدي حمى.'],
    ['Ich habe keinen Bruder.','ليس لدي أخ.'],
    ['Ich habe keine Schwester.','ليست لدي أخت.'],
    ['Das ist nicht teuer.','هذا ليس غاليًا.'],
  ],[
    AcademyStoryTask('أكمل: Ich habe ___ Bruder.','keinen','Bruder مذكر في النصب، لذلك keinen.',options:['kein','keine','keinen']),
    AcademyStoryTask('أكمل: Das ist ___ teuer.','nicht','نستخدم nicht لنفي الصفة teuer.',options:['nicht','kein','keine']),
    AcademyStoryTask('اكتب: ليست لدي أخت.','Ich habe keine Schwester.','Schwester مؤنثة، لذلك keine.'),
  ]),
  FoundationTopic('modal','الفعل المساعد kann','مع können نصرّف الفعل بحسب الضمير، ونضع المصدر الآخر في نهاية الجملة الرئيسية: ich kann، du kannst، er kann، wir können، ihr könnt، sie/Sie können.',[
    ['Ich kann Deutsch lernen.','أستطيع تعلم الألمانية.'],
    ['Du kannst hier warten.','يمكنك الانتظار هنا.'],
    ['Wir können heute kommen.','يمكننا القدوم اليوم.'],
    ['Kann ich die Jacke anprobieren?','هل يمكنني تجربة السترة؟'],
  ],[
    AcademyStoryTask('أكمل: Du ___ hier warten.','kannst','مع du نستخدم kannst.',options:['kann','kannst','können']),
    AcademyStoryTask('اختر الترتيب الصحيح.','Ich kann heute kommen.','الفعل المصرف kann ثاني عنصر والمصدر kommen في النهاية.',options:['Ich kann heute kommen.','Ich kommen heute kann.','Ich können heute kommen.']),
    AcademyStoryTask('اكتب: نحن نستطيع تعلم الألمانية.','Wir können Deutsch lernen.','مع wir نقول können، والمصدر lernen في النهاية.'),
  ]),
  FoundationTopic('separable','الأفعال المنفصلة','الفعل aufstehen ينفصل في الجملة الرئيسية عند تصريفه: ich stehe … auf. مع فعل مساعد مثل kann يبقى المصدر aufstehen متصلًا في النهاية.',[
    ['Ich stehe um sieben Uhr auf.','أنهض الساعة السابعة.'],
    ['Du stehst früh auf.','تنهض باكرًا.'],
    ['Um acht Uhr stehe ich auf.','في الثامنة أنهض.'],
    ['Ich kann früh aufstehen.','أستطيع النهوض باكرًا.'],
  ],[
    AcademyStoryTask('أكمل: Ich stehe um sieben Uhr ___.','auf','الجزء auf في نهاية الجملة.',options:['aus','an','auf']),
    AcademyStoryTask('اختر الجملة الصحيحة.','Heute stehe ich früh auf.','Heute أول عنصر ثم stehe، والجزء المنفصل في النهاية.',options:['Heute ich stehe früh auf.','Heute stehe ich früh auf.','Heute aufstehe ich früh.']),
    AcademyStoryTask('صحح: Ich kann früh stehe auf.','Ich kann früh aufstehen.','بعد kann نستخدم المصدر الكامل المتصل.'),
  ]),
  FoundationTopic('question_words','أدوات الاستفهام','Wer لمن، Was بمعنى ماذا أو ما عند السؤال عن الشيء، Wo لأين، Woher لمن أين، Wann لمتى، Wie لكيف. يلي أداة الاستفهام الفعل المصرف عادةً.',[
    ['Wo wohnst du?','أين تسكن؟'],
    ['Woher kommst du?','من أين أنت؟'],
    ['Wann kommst du?','متى تأتي؟'],
    ['Wie heißt du?','ما اسمك؟'],
  ],[
    AcademyStoryTask('أي أداة تسأل عن وقت الموعد؟','Wann','Wann تعني متى.',options:['Wo','Wann','Wer']),
    AcademyStoryTask('أي سؤال يطلب بلد المنشأ؟','Woher kommst du?','Woher تسأل عن الأصل.',options:['Wo wohnst du?','Wie heißt du?','Woher kommst du?']),
    AcademyStoryTask('اكتب: متى تأتي؟ (غير رسمي)','Wann kommst du?','Wann ثم الفعل kommst ثم du.'),
  ]),

];

String foundationKey(FoundationTopic topic)=>'studio.academy.start.v1.'+topic.id;
bool foundationDone(Learning l,FoundationTopic topic)=>l.prefs.getBool(foundationKey(topic))==true;
FoundationTopic? nextFoundationTopic(Learning l)=>foundationTopics.where((topic)=>!foundationDone(l,topic)).firstOrNull;
class AcademyFoundationPage extends StatefulWidget {
  const AcademyFoundationPage({super.key,required this.l});
  final Learning l;
  @override State<AcademyFoundationPage> createState()=>_AcademyFoundationPageState();
}
class _AcademyFoundationPageState extends State<AcademyFoundationPage>{
  Future<void> openTopic(FoundationTopic topic)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>FoundationTopicPage(l:widget.l,topic:topic)));
    if(mounted)setState((){});
  }
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),child:Builder(builder:(context)=>Scaffold(
    appBar:AppBar(title:const Text('ابدأ من الصفر')),
    body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
      LinaCoach(title:'أساسيات الألمانية',message:'تعلّم الأصوات وبنية الجملة خطوة بخطوة، ثم طبّقها في مسارك.',mood:'welcome'),
      const SizedBox(height:12),
      if(nextFoundationTopic(widget.l) case final next?)...[
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          caption('خطوتك التالية'),const SizedBox(height:4),heading(next.title),
          const SizedBox(height:6),caption('شرح قصير ثم 3 تمارين. يمكنك اختيار أي موضوع آخر من القائمة.'),
          const SizedBox(height:8),PrismAction(label:'ابدأ الموضوع التالي',onTap:()=>openTopic(next),icon:Icons.arrow_forward_rounded),
        ])),
        const SizedBox(height:12),
      ]else...[
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          heading('أكملت موضوعات التأسيس!'),const SizedBox(height:6),caption('تابع المسار التعليمي وطبّق ما تعلّمته. ويمكنك إعادة أي موضوع.'),
        ])),
        const SizedBox(height:12),
      ],
      GlassPanel(child:ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.edit_note_rounded),
        title:const Text('مختبر تصريف الأفعال'),subtitle:caption('12 فعلًا · المضارع · كتابة من الذاكرة'),
        trailing:const Icon(Icons.chevron_left),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyVerbPage(l:widget.l))))),
      const SizedBox(height:12),
      caption('أنجزت ${foundationTopics.where((t)=>foundationDone(widget.l,t)).length} من ${foundationTopics.length} موضوعات'),
      const SizedBox(height:8),
      for(final topic in foundationTopics)Padding(padding:const EdgeInsets.only(bottom:8),child:GlassPanel(child:ListTile(
        contentPadding:EdgeInsets.zero,leading:Icon(foundationDone(widget.l,topic)?Icons.check_circle_outline:Icons.school_outlined),
        title:Text(topic.title),subtitle:caption('أمثلة · 3 تدريبات'),trailing:const Icon(Icons.chevron_left),
        onTap:()=>openTopic(topic)))),
    ])))));
}
class FoundationTopicPage extends StatefulWidget {
  const FoundationTopicPage({super.key,required this.l,required this.topic});
  final Learning l;
  final FoundationTopic topic;
  @override State<FoundationTopicPage> createState()=>_FoundationTopicPageState();
}
class _FoundationTopicPageState extends State<FoundationTopicPage>{
  final input=TextEditingController();
  int at=0;
  bool teaching=true,checked=false,right=false,finished=false,busy=false;
  String selected='',error='';
  AcademyStoryTask get task=>widget.topic.tasks[at];
  String get answer=>task.options.isEmpty?input.text:selected;
  @override void dispose(){input.dispose();super.dispose();}
  Future<void> next()async{
    if(busy)return;
    if(teaching){setState(()=>teaching=false);return;}
    if(!checked){
      if(answer.trim().isEmpty)return;
      FocusScope.of(context).unfocus();
      setState((){checked=true;right=task.accepts(answer);});return;
    }
    if(!right){setState((){checked=false;input.clear();selected='';});return;}
    if(at+1<widget.topic.tasks.length){setState((){at++;checked=false;right=false;input.clear();selected='';});return;}
    setState((){busy=true;error='';});
    try{
      if(!await widget.l.prefs.setBool(foundationKey(widget.topic),true))throw StateError('save failed');
      if(mounted)setState(()=>finished=true);
    }catch(_){if(mounted)setState(()=>error='تعذّر حفظ النتيجة. حاول مرة أخرى.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),child:Builder(builder:(context)=>Scaffold(
    appBar:AppBar(title:Text(widget.topic.title)),
    body:GlassBackdrop(child:ListView(key:ValueKey('$teaching-$at-$finished'),padding:const EdgeInsets.all(16),children:[
      if(finished)...[
        LinaCoach(title:'أكملت الموضوع!',message:'استخدم ما تعلمته في الدرس التالي.',mood:'cheer'),
        const SizedBox(height:12),PrismAction(label:'العودة إلى الأساسيات',onTap:()=>Navigator.pop(context),icon:Icons.arrow_back_rounded),
      ]else if(teaching)...[
        GlassPanel(child:Text(widget.topic.rule)),
        const SizedBox(height:10),
        for(final example in widget.topic.examples)Padding(padding:const EdgeInsets.only(bottom:8),child:GlassPanel(child:Row(children:[
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[german(example.first),Text(example.last)])),
          IconButton(tooltip:'استمع بصوت الجهاز',onPressed:()=>speak(context,example.first),icon:const Icon(Icons.volume_up_outlined)),
        ]))),
      ]else...[
        Row(children:[Expanded(child:progress(at/widget.topic.tasks.length)),const SizedBox(width:10),PrismRatio(done:at+1,total:widget.topic.tasks.length)]),
        const SizedBox(height:12),
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          heading(task.prompt),const SizedBox(height:12),
          if(task.options.isEmpty)TextField(controller:input,enabled:!checked,textDirection:TextDirection.ltr,autocorrect:false,enableSuggestions:false,onChanged:(_)=>setState((){}),decoration:const InputDecoration(hintText:'Deutsch …',border:OutlineInputBorder()))
          else for(final option in task.options)Padding(padding:const EdgeInsets.only(bottom:8),child:OutlinedButton(
            onPressed:checked?null:()=>setState(()=>selected=option),style:OutlinedButton.styleFrom(backgroundColor:selected==option?const Color(0xff7250b3):Colors.transparent,foregroundColor:selected==option?Colors.white:auroraInk(context)),child:Text(option))),
          if(checked)...[heading(right?'أحسنت!':'حاول مرة أخرى'),Text(task.why),if(!right)german(task.answer)],
          if(!checked)TextButton(onPressed:()=>setState(()=>teaching=true),child:const Text('راجع الشرح')),
        ])),
        if(error.isNotEmpty)Text(error),
      ],
      const SizedBox(height:8),caption('الصوت من الجهاز عند توفره. التمارين هنا للفهم والكتابة، وليست تقييمًا للنطق.'),
    ])),
    bottomNavigationBar:finished?null:SafeArea(child:Padding(padding:const EdgeInsets.all(16),child:PrismAction(
      label:teaching?'جرّب بنفسك':!checked?'تحقق من الإجابة':!right?'أعد المحاولة':at+1==widget.topic.tasks.length?'إنهاء الموضوع':'التالي',
      onTap:busy||!teaching&&!checked&&answer.trim().isEmpty?null:next,icon:Icons.arrow_forward_rounded))),
  )));
}
