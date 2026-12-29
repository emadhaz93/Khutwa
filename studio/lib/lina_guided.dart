part of 'main.dart';

/// Pilot of the core teaching method. Each stage models one pattern, then
/// asks the learner to transfer it to a new context before moving forward.
/// The existing assessed exercises and their IDs remain unchanged.
class LinaMicroStep {
  const LinaMicroStep(this.title,this.rule,this.example,this.translation,this.prompt,this.answer,this.why,{this.options=const [],this.aliases=const []});
  final String title,rule,example,translation,prompt,answer,why;
  final List<String> options,aliases;
  bool accepts(String value)=>[answer,...aliases].any((a){
    final target=Exercise.normalize(a);
    final pattern=RegExp.escape(target).replaceAll('ä','(?:ä|ae)').replaceAll('ö','(?:ö|oe)').replaceAll('ü','(?:ü|ue)').replaceAll('ß','(?:ß|ss)');
    return RegExp('^'+pattern+String.fromCharCode(36)).hasMatch(Exercise.normalize(value));
  });
}

const linaGuidedLessons=<String,List<LinaMicroStep>>{
  'greetings':[
    LinaMicroStep('١ · حيِّ الشخص','اختر التحية حسب الوقت: Guten Morgen صباحًا، Guten Tag نهارًا، Guten Abend مساءً.','Guten Morgen, Lina!','صباح الخير يا لينا!','وصلت إلى دورة اللغة مساءً. ماذا تقول؟','Guten Abend','Abend يعني المساء، أما Morgen فالصباح.',options:['Guten Morgen','Guten Abend','Gute Nacht']),
    LinaMicroStep('٢ · عرّف بنفسك','مع ich نستخدم heiße ثم الاسم، أو bin ثم الاسم. لا نجمع الفعلين.','Ich heiße Lina.','اسمي لينا.','اكتب بالألمانية: اسمي سامر (Samer).','Ich heiße Samer','heiße تأتي مع ich، واسم الشخص بعدها مباشرة.',aliases:['Ich bin Samer']),
    LinaMicroStep('٣ · اسأل بطريقة مناسبة','مع صديق: Wie heißt du? ومع شخص تخاطبه رسميًا: Wie heißen Sie?','Wie heißt du?','ما اسمك؟ (غير رسمي)','أنت أمام موظفة استقبال لا تعرفها. اختر السؤال الرسمي.','Wie heißen Sie?','Sie الرسمية تأخذ heißen، وdu تأخذ heißt.',options:['Wie heißt du?','Wie heißen Sie?','Wer bin ich?']),
    LinaMicroStep('٤ · استخدم ما تعلّمته','ابدأ بتحية ثم عرّف بنفسك. جملة قصيرة صحيحة أفضل من ترجمة حرفية طويلة.','Hallo! Ich bin Sara.','مرحبًا! أنا سارة.','اكتب: مساء الخير! اسمي ليلى (Leila).','Guten Abend! Ich heiße Leila.','التحية للمساء هي Guten Abend، ثم Ich heiße أو Ich bin مع الاسم.',aliases:['Guten Abend! Ich bin Leila.']),
  ],
  'cafe':[
    LinaMicroStep('١ · اطلب بأدب','Ich möchte تعني أودّ. ويمكن اختصار الطلب إلى اسم المشروب مع bitte.','Ein Wasser, bitte.','ماء من فضلك.','تريد شايًا. اختر الطلب المناسب.','Einen Tee, bitte.','Tee مذكّر. في الطلب نقول einen Tee.',options:['Einen Tee, bitte.','Ich bin Tee.','Der Kaffee, bitte.']),
    LinaMicroStep('٢ · لاحظ أداة الاسم','der Kaffee وder Tee مذكران، فتأتي einen بعد möchte. das Wasser محايد فتأتي ein.','Ich möchte einen Kaffee.','أودّ قهوة.','أكمل بالكلمة الناقصة: Ich möchte ___ Wasser.','ein','Wasser محايد؛ أداة النكرة في المفعول به هنا ein.'),
    LinaMicroStep('٣ · حدّد رغبتك','mit = مع، ohne = من دون. لا تغيّر اسم المشروب إذا سُئلت عن الحليب.','Mit Milch, bitte.','مع الحليب من فضلك.','أجب عن سؤال Mit Milch oder ohne Milch? أنت لا تريد الحليب.','Ohne Milch, bitte.','ohne تستبعد الحليب، وbitte تلطف الرد.',options:['Mit Milch, bitte.','Ohne Milch, bitte.','Zwei Milch, bitte.']),
    LinaMicroStep('٤ · اطلب مشروبًا جديدًا','اجمع المشروب والإضافة في طلب واحد.','Einen Kaffee ohne Milch, bitte.','قهوة من دون حليب، من فضلك.','اكتب: شايًا مع الحليب، من فضلك.','Einen Tee mit Milch, bitte.','Tee مذكّر في الطلب، لذا einen. استخدم mit لأنك تريد الحليب.',aliases:['Ich möchte einen Tee mit Milch, bitte.','Ich möchte einen Tee mit Milch.']),
  ],
  'station':[
    LinaMicroStep('١ · اسأل عن المكان','Wo ist …? تسأل عن مكان ثابت. Bahnhof تعني محطة القطار، Zug تعني القطار.','Wo ist die Apotheke?','أين الصيدلية؟','اختر السؤال عن مكان محطة القطار.','Wo ist der Bahnhof?','Wo ist يطلب مكانًا، وBahnhof هو اسم المحطة. احفظه مع der.',options:['Wo ist der Bahnhof?','Wann fährt der Zug?','Wie viel kostet das?']),
    LinaMicroStep('٢ · اختر وجهتك','مع أسماء المدن نستخدم nach عند الذهاب إليها، وin عندما نصف مكان وجودنا.','Eine Fahrkarte nach Berlin, bitte.','تذكرة إلى برلين، من فضلك.','أكمل: Eine Fahrkarte ___ Hamburg, bitte.','nach','nach تعني إلى هنا، لأن هامبورغ وجهة السفر.'),
    LinaMicroStep('٣ · ذهاب أم عودة؟','einfach تعني ذهابًا فقط في سياق التذاكر، hin und zurück تعني ذهابًا وإيابًا.','Hin und zurück, bitte.','ذهابًا وإيابًا، من فضلك.','ستذهب اليوم وتعود غدًا. اختر نوع التذكرة.','Hin und zurück, bitte.','تحتاج رحلة عودة، لذلك اختر hin und zurück.',options:['Einfach, bitte.','Hin und zurück, bitte.','Hier, danke.']),
    LinaMicroStep('٤ · اطلب تذكرة بنفسك','اجمع التذكرة ووجهة السفر، وأضف bitte.','Eine Fahrkarte nach Hamburg, bitte.','تذكرة إلى هامبورغ، من فضلك.','اكتب: تذكرة إلى كولونيا (Köln)، من فضلك.','Eine Fahrkarte nach Köln, bitte.','Fahrkarte مؤنثة: eine. وتسبق nach اسم المدينة الوجهة.',aliases:['Ich möchte eine Fahrkarte nach Köln, bitte.','Ich möchte eine Fahrkarte nach Köln.']),
  ],

  'introduce':[
    LinaMicroStep('١ · من أين أنت؟','Woher تسأل عن الأصل. نستخدم aus مع بلد المنشأ؛ مع ich نقول komme.','Ich komme aus Jordanien.','أنا من الأردن.','يسألك شخص Woher kommst du? وأنت من مصر (Ägypten). اختر الرد.','Ich komme aus Ägypten.','aus تحدد بلد المنشأ، بينما in تحدد مكان الإقامة.',options:['Ich wohne in Berlin.','Ich komme aus Ägypten.','Ich heiße Lina.']),
    LinaMicroStep('٢ · أين تسكن؟','Wo تسأل عن المكان. مع المدينة نستخدم wohnen in.','Ich wohne in Berlin.','أسكن في برلين.','أكمل: Ich ___ in Köln.','wohne','مع ich تنتهي صيغة wohnen بـ e.'),
    LinaMicroStep('٣ · افهم السؤال','Woher kommst du? يختلف عن Wo wohnst du? حتى إن كانت الإجابتان باسم مكان.','Wo wohnst du jetzt?','أين تسكن الآن؟','ما السؤال المناسب لمعرفة بلد المنشأ؟','Woher kommst du?','Woher تعني من أين.',options:['Wie heißt du?','Wo wohnst du?','Woher kommst du?']),
    LinaMicroStep('٤ · عرّف بنفسك','يمكن ربط جملتين بـ und دون تغيير ترتيب الفعل بعد الفاعل.','Ich komme aus Jordanien und wohne in Berlin.','أنا من الأردن وأسكن في برلين.','اكتب: أنا من سوريا (Syrien) وأسكن في هامبورغ (Hamburg).','Ich komme aus Syrien und wohne in Hamburg.','aus للأصل وin للسكن، ويمكن تكرار ich بعد und.',aliases:['Ich komme aus Syrien und ich wohne in Hamburg.','Ich komme aus Syrien. Ich wohne in Hamburg.']),
  ],
  'family':[
    LinaMicroStep('١ · قدّم شخصًا','مع الاسم المذكر في جملة Das ist نستخدم mein: mein Vater وmein Bruder.','Das ist mein Vater.','هذا أبي.','اختر عبارة: هذا أخي.','Das ist mein Bruder.','Bruder اسم مذكر ومعه mein هنا.',options:['Das ist meine Mutter.','Das ist mein Bruder.','Das ist meine Schwester.']),
    LinaMicroStep('٢ · المؤنث','مع الاسم المؤنث في جملة التعريف نستخدم meine، مثل meine Mutter.','Das ist meine Schwester.','هذه أختي.','أكمل: Das ist ___ Mutter.','meine','Mutter مؤنثة، لذلك meine.'),
    LinaMicroStep('٣ · اسأل عن الإخوة','Hast du Geschwister? تعني هل لديك إخوة أو أخوات؟','Ja, ich habe eine Schwester.','نعم، لدي أخت.','ليس لديك إخوة أو أخوات. اختر الرد.','Nein, ich habe keine Geschwister.','keine تنفي وجود الإخوة في هذا السياق.',options:['Ja, ich habe eine Schwester.','Nein, ich habe keine Geschwister.','Ich wohne in Berlin.']),
    LinaMicroStep('٤ · قدّم عائلتك','مع haben نقول einen Bruder للمذكر وeine Schwester للمؤنث.','Ich habe einen Bruder.','لدي أخ.','اكتب: لدي أخ وأخت.','Ich habe einen Bruder und eine Schwester.','Bruder مذكر في المفعول به: einen. Schwester مؤنثة: eine.',aliases:['Ich habe eine Schwester und einen Bruder.']),
  ],
  'numbers':[
    LinaMicroStep('١ · اسأل عن السعر','Wie viel kostet das? تعني كم يكلف هذا؟','Das kostet fünf Euro.','هذا يكلف خمسة يورو.','سعر الدفتر عشرة يورو. اختر الرد.','Das kostet zehn Euro.','zehn عشرة وzwei اثنان وzwanzig عشرون.',options:['Das kostet zwei Euro.','Das kostet zehn Euro.','Das kostet zwanzig Euro.']),
    LinaMicroStep('٢ · اكتب العدد','احفظ zehn = عشرة وelf = أحد عشر وzwölf = اثنا عشر.','Das kostet zwölf Euro.','هذا يكلف اثني عشر يورو.','اكتب العدد أحد عشر بالألمانية.','elf','elf هو العدد 11.'),
    LinaMicroStep('٣ · العشرات والآحاد','في 24 نقول vier-und-zwanzig: الآحاد ثم und ثم العشرات. وتكتب كلمة واحدة.','vierundzwanzig','أربعة وعشرون','اختر العدد 42.','zweiundvierzig','zwei = اثنان، vierzig = أربعون.',options:['vierundzwanzig','zweiundvierzig','vierzehn']),
    LinaMicroStep('٤ · استخدم السعر','مع Das يأتي kostet ثم المبلغ ثم Euro.','Das kostet fünfzehn Euro.','هذا يكلف خمسة عشر يورو.','اكتب: هذا يكلف أربعة وعشرين يورو.','Das kostet vierundzwanzig Euro.','24 = vierundzwanzig. Euro اسم يُكتب بحرف كبير.',aliases:['Das kostet 24 Euro.']),
  ],

};

String linaGuidedProgressKey(Unit u)=>'studio.lina.guided.v1.${u.id}';
int linaGuidedStage(Learning l,Unit u){
  final length=linaGuidedLessons[u.id]?.length??0;
  final saved=l.prefs.getInt(linaGuidedProgressKey(u))??0;
  return saved>=0&&saved<length?saved:0;
}

class LinaGuidedPage extends StatefulWidget {
  const LinaGuidedPage({super.key,required this.l,required this.unit});
  final Learning l;
  final Unit unit;
  @override State<LinaGuidedPage> createState()=>_LinaGuidedPageState();
}
class _LinaGuidedPageState extends State<LinaGuidedPage>{
  final input=TextEditingController();
  late int at=linaGuidedStage(widget.l,widget.unit);
  bool practice=false,checked=false,right=false,showModel=false,saving=false;
  String saveError='';
  String selected='';
  List<LinaMicroStep> get steps=>linaGuidedLessons[widget.unit.id]!;
  LinaMicroStep get step=>steps[at];
  String get answer=>step.options.isEmpty?input.text:selected;
  @override void dispose(){input.dispose();super.dispose();}
  void retry()=>setState((){checked=false;right=false;showModel=false;input.clear();selected='';});
  Future<void> openReference(BuildContext context)async{
    final before=widget.l.attempted;
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>BriefPage(l:widget.l,unit:widget.unit)));
    if(mounted&&(widget.l.attempted!=before||widget.l.draft(widget.unit)!=null))Navigator.pop(context);
  }
  Future<void> finish()async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>ExercisePage(l:widget.l,unit:widget.unit,
      items:List.generate(widget.unit.steps.length,(i)=>QuestionRef(widget.unit,i)))));
    if(mounted)Navigator.pop(context);
  }
  Future<void> next()async{
    if(saving)return;
    if(!practice){setState(()=>practice=true);return;}
    if(!checked){
      FocusScope.of(context).unfocus();
      setState((){checked=true;right=step.accepts(answer);});return;
    }
    if(!right){retry();return;}
    if(at+1==steps.length){await finish();return;}
    setState((){saving=true;saveError='';});
    try{
      if(!await widget.l.prefs.setInt(linaGuidedProgressKey(widget.unit),at+1))throw StateError('save failed');
    }catch(_){
      if(mounted)setState((){saving=false;saveError='تعذّر حفظ المرحلة. حاول مجددًا.';});return;
    }
    if(mounted)setState((){at++;saving=false;practice=false;checked=false;right=false;showModel=false;input.clear();selected='';});
  }
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),
    child:Builder(builder:(context)=>Scaffold(
      appBar:AppBar(title:Text(widget.unit.title),actions:[TextButton(onPressed:saving?null:()=>openReference(context),child:const Text('الشرح والأمثلة'))]),
      body:GlassBackdrop(child:ListView(key:ValueKey('$at-$practice'),padding:const EdgeInsets.all(16),children:[
        Row(children:[Expanded(child:progress((at+(checked&&right?1:0))/steps.length)),const SizedBox(width:10),PrismRatio(done:at+1,total:steps.length)]),
        const SizedBox(height:12),
        LinaCoach(title:step.title,message:practice?'جرّب تطبيق القاعدة في موقف مختلف.':'لاحظ النمط قبل أن تجرّب بنفسك.',mood:checked?(right?'cheer':'retry'):'welcome'),
        const SizedBox(height:12),
        if(!practice)GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          heading('لاحظ كيف نقولها'),const SizedBox(height:8),Text(step.rule),
          const SizedBox(height:16),german(step.example,size:21),Text(step.translation),
          TextButton.icon(onPressed:()=>speak(context,step.example),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع بصوت الجهاز')),
        ]))else...[
          GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            heading(step.prompt),const SizedBox(height:12),
            if(step.options.isEmpty)TextField(controller:input,enabled:!checked,textDirection:TextDirection.ltr,
              autocorrect:false,enableSuggestions:false,onChanged:(_)=>setState((){}),decoration:const InputDecoration(hintText:'Deutsch …',border:OutlineInputBorder()))
            else for(final option in step.options)Padding(padding:const EdgeInsets.only(bottom:8),child:OutlinedButton(
              onPressed:checked?null:()=>setState(()=>selected=option),
              style:OutlinedButton.styleFrom(backgroundColor:selected==option?const Color(0xff7250b3):Colors.transparent,
                foregroundColor:selected==option?Colors.white:auroraInk(context)),child:Text(option,textDirection:TextDirection.ltr))),
            if(checked)...[
              const SizedBox(height:8),
              Text(right?'أحسنت!':'قارن وحاول مرة أخرى',style:TextStyle(color:auroraAccent(context),fontWeight:FontWeight.w800)),
              Text(step.why),
              if(!right)german(step.answer),
            ],
            if(!checked)TextButton(onPressed:()=>setState(()=>showModel=!showModel),child:Text(showModel?'أخفِ المثال':'أحتاج مساعدة')),
            if(showModel)...[german(step.example),Text(step.translation)],
          ])),
        ],
        if(saveError.isNotEmpty)Text(saveError),
        const SizedBox(height:12),caption('تُحفظ المرحلة المكتملة على جهازك. اختبار الدرس بعدها هو الذي يحتسب نتيجتك.'),
      ])),
      bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(16),child:PrismAction(
        label:!practice?'جرّب بنفسك':!checked?'تحقق من الإجابة':!right?'أعد المحاولة':at+1==steps.length?'ابدأ التمارين':'الخطوة التالية',
        onTap:saving||practice&&!checked&&answer.trim().isEmpty?null:next,icon:Icons.arrow_forward_rounded))),
    )));
}
