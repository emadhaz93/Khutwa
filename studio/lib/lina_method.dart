part of 'main.dart';

class LinaCheck {
  const LinaCheck(this.question,this.options,this.correct,this.why);
  final String question,why;
  final List<String> options;
  final int correct;
}
class LinaModule {
  const LinaModule(this.id,this.title,this.goal,this.notice,this.examples,this.checks,this.task,this.model,this.translation);
  final String id,title,goal,notice,task,model,translation;
  final List<List<String>> examples;
  final List<LinaCheck> checks;
}

const linaMission=LinaModule(
  'appointment_a1','أؤكّد موعدي · A1',
  'تستطيع التأكد من يوم الموعد وساعته والرد بجملة كاملة.',
  'نستخدم am مع أيام الأسبوع: am Montag. ونستخدم um مع الساعة: um neun Uhr. في الجملة الخبرية يأتي الفعل المصرف في الموقع الثاني: Am Montag habe ich einen Termin.',
  [
    ['Haben Sie am Montag Zeit?','هل لديك وقت يوم الاثنين؟'],
    ['Ja. Um wie viel Uhr?','نعم. في أي ساعة؟'],
    ['Um neun Uhr.','في الساعة التاسعة.'],
    ['Gut, ich komme am Montag um neun Uhr.','حسنًا، سأحضر يوم الاثنين الساعة التاسعة.'],
  ],
  [
    LinaCheck('كيف تقول: يوم الثلاثاء؟',['am Dienstag','um Dienstag'],0,'am تُستخدم مع أيام الأسبوع.'),
    LinaCheck('كيف تقول: في الساعة العاشرة؟',['am zehn Uhr','um zehn Uhr'],1,'um تسبق التوقيت المحدد.'),
    LinaCheck('أي جملة ترتيبها صحيح؟',['Am Dienstag ich komme um zehn Uhr.','Am Dienstag komme ich um zehn Uhr.'],1,'عندما يبدأ الكلام بظرف الزمن، يأتي الفعل المصرف بعده.'),
  ],
  'موعدك الجديد يوم الجمعة الساعة الحادية عشرة. قل إنك ستأتي، ثم قارن إجابتك بالنموذج.',
  'Am Freitag komme ich um elf Uhr.','سآتي يوم الجمعة الساعة الحادية عشرة.'
);

const linaSoundModules=<LinaModule>[
  LinaModule('ich_ach','صوتا ich و ach',
    'تلاحظ اختلاف موضع اللسان في الصوتين [ç] و[x].',
    'في ich يقترب وسط اللسان من الحنك الصلب دون إغلاق. وفي ach يقترب مؤخر اللسان من الحنك الرخو. بعد i وe تظهر غالبًا [ç]، وبعد a وo وu تظهر غالبًا [x]؛ توجد استثناءات وسياقات أخرى. لا تحوّل الصوت الأول إلى شين. هذه أمثلة تباين وليست أزواجًا دنيا.',
    [['ich','أنا'],['Licht','ضوء'],['Bach','جدول ماء'],['Buch','كتاب']],
    [LinaCheck('أي كلمة فيها صوت ich؟',['Buch','Licht'],1,'في Licht نسمع [ç] بعد i.'),
     LinaCheck('أي كلمة فيها صوت ach؟',['Bach','ich'],0,'في Bach نسمع [x] بعد a.')],
    'قل: أنا أقرأ كتابًا. لاحظ اختلاف الصوتين.',
    'Ich lese ein Buch.','أنا أقرأ كتابًا.'),
  LinaModule('ue_u','الفرق بين ü و u',
    'تفرّق بين حركة أمامية مدوّرة وأخرى خلفية مدوّرة.',
    'لصوت ü الطويل [yː] اجعل اللسان كما في i ثم دوّر الشفتين دون إرجاع اللسان. أما u الطويل [uː] فاللسان أكثر رجوعًا. للصوتين صور قصيرة أيضًا. لا تستبدل ü بحركة u أو i.',
    [['Tür','باب'],['Tour','جولة'],['Brüder','إخوة'],['Bruder','أخ']],
    [LinaCheck('أي كلمة تعني بابًا؟',['Tour','Tür'],1,'Tür تعني بابًا؛ Tour تعني جولة.'),
     LinaCheck('أي كلمة تعني إخوة؟',['Brüder','Bruder'],0,'Brüder جمع Bruder وتختلف حركة الكلمة.')],
    'قل: الباب مفتوح. ركّز على ü في Tür.',
    'Die Tür ist offen.','الباب مفتوح.'),
  LinaModule('oe_o','الفرق بين ö و o',
    'تلاحظ أثر تقديم اللسان مع تدوير الشفتين.',
    'لصوت ö الطويل [øː] قرّب اللسان من وضع e الطويل ثم دوّر الشفتين. أما o الطويل [oː] فاللسان أكثر رجوعًا. لا تجعل ö مجرد o؛ قد يتغير معنى الكلمة.',
    [['schön','جميل'],['schon','بالفعل / مسبقًا'],['Höhle','كهف'],['hole','أحضرْ (أمر)']],
    [LinaCheck('أي كلمة تعني جميلًا؟',['schön','schon'],0,'schön = جميل؛ schon = بالفعل.'),
     LinaCheck('أي كلمة تعني كهفًا؟',['hole','Höhle'],1,'Höhle فيها ö وتدل على الكهف.')],
    'قل: هذا جميل. قارن حركة ö بالصوت المرجعي.',
    'Das ist schön.','هذا جميل.'),
  LinaModule('sch_ch','الفرق بين sch و ch',
    'تفرّق بين [ʃ] في sch و[ç] في Kirche.',
    'sch مثل الشين تقريبًا، مع احتكاك خلف اللثة. أما ch في Kirche فينشأ من قرب وسط اللسان من الحنك الصلب. لا تجعل الكلمتين Kirsche وKirche متطابقتين.',
    [['Kirsche','حبة كرز'],['Kirche','كنيسة'],['Schiff','سفينة'],['Licht','ضوء']],
    [LinaCheck('أي كلمة تعني كنيسة؟',['Kirsche','Kirche'],1,'Kirche تحتوي على [ç]؛ Kirsche على [ʃ].'),
     LinaCheck('أي كلمة تبدأ بصوت sch؟',['Schiff','Licht'],0,'Schiff تبدأ بـ [ʃ].')],
    'قل: الكنيسة قديمة. انتبه إلى ch.',
    'Die Kirche ist alt.','الكنيسة قديمة.'),
];

String linaPassedKey(LinaModule m)=>'studio.lina.method.v1.${m.id}';

class LinaMethodHub extends StatefulWidget {
  const LinaMethodHub({super.key,required this.l, this.soundsOnly=false});
  final Learning l;
  final bool soundsOnly;
  @override State<LinaMethodHub> createState()=>_LinaMethodHubState();
}
class _LinaMethodHubState extends State<LinaMethodHub>{
  Future<void> visit(LinaModule m)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>LinaMethodPage(l:widget.l,module:m)));
    if(mounted)setState((){});
  }
  @override Widget build(BuildContext context){
    final modules=[if(!widget.soundsOnly)linaMission,...linaSoundModules];
    return Scaffold(appBar:AppBar(title:Text(widget.soundsOnly?'مختبر النطق':'منهج لينا الخاص')),
      body:ListView(padding:const EdgeInsets.all(16),children:[
        panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          heading('خطوات لينا الخمس'),
          const SizedBox(height:8),
          const Text('افهم · لاحظ · جرّب · تصرّف · ثبّت'),
          caption('دروس أصلية للناطقين بالعربية. هذه البداية التجريبية للمنهج، لا اعتماد رسمي للمستويات.'),
          caption('النتيجة هنا تعكس فهم الأمثلة، وليست قياسًا آليًا لجودة النطق.'),
        ]),color:mint),
        const SizedBox(height:12),
        for(final m in modules)
          Padding(padding:const EdgeInsets.only(bottom:10),child:panel(ListTile(
            contentPadding:EdgeInsets.zero,title:Text(m.title),subtitle:Text(m.goal),
            leading:Icon(widget.l.prefs.getBool(linaPassedKey(m))==true?Icons.check_circle:Icons.school_outlined,color:teal),
            trailing:const Icon(Icons.chevron_left),onTap:()=>visit(m),
          ))),
        if(!widget.soundsOnly)caption('مسار A1–C2 الحالي باقٍ كما هو. تأليف بقية المنهج الجديد ومراجعته قيد التطوير.'),
      ]));
  }
}
class LinaMethodPage extends StatefulWidget{
  const LinaMethodPage({super.key,required this.l,required this.module});
  final Learning l;
  final LinaModule module;
  @override State<LinaMethodPage> createState()=>_LinaMethodPageState();
}
class _LinaMethodPageState extends State<LinaMethodPage>{
  final selected=<int,int>{};
  bool reveal=false,saving=false;
  String result='';
  LinaModule get m=>widget.module;
  Future<void> check()async{
    if(saving||selected.length!=m.checks.length)return;
    final score=List.generate(m.checks.length,(i)=>selected[i]==m.checks[i].correct).where((v)=>v).length;
    setState(()=>saving=true);
    try{
      if(score==m.checks.length){
        final ok=await widget.l.prefs.setBool(linaPassedKey(m),true);
        if(!ok)throw StateError('Progress not saved');
      }
      if(mounted)setState(()=>result=score==m.checks.length?'تم حفظ اجتياز اختبار الفهم.':'النتيجة: ${score} من ${m.checks.length}. راجع الشرح وأعد المحاولة.');
    }catch(_){if(mounted)setState(()=>result='تعذّر حفظ النتيجة. حاول مجددًا.');}
    finally{if(mounted)setState(()=>saving=false);}
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(m.title)),
    body:ListView(padding:const EdgeInsets.all(16),children:[
      panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        heading('1 · افهم'),Text(m.goal),
        for(final pair in m.examples)
          Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[german(pair[0]),Text(pair[1])])),IconButton(tooltip:'استمع إلى ${pair[0]}',onPressed:()=>speak(context,pair[0],slow:true),icon:const Icon(Icons.volume_up_outlined))]),
        caption('الصوت من محرك النطق الألماني في جهازك، وقد يحتاج إلى تثبيت اللغة.'),
      ]),color:mint),
      const SizedBox(height:12),panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[heading('2 · لاحظ'),Text(m.notice)])),
      const SizedBox(height:12),heading('3 · جرّب'),
      for(int i=0;i<m.checks.length;i++)
        Padding(padding:const EdgeInsets.only(top:8),child:panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Text(m.checks[i].question),
          for(int j=0;j<m.checks[i].options.length;j++)
            Padding(padding:const EdgeInsets.only(top:5),child:OutlinedButton(
              key:ValueKey('lina-$i-$j'),
              onPressed:saving?null:()=>setState((){selected[i]=j;result='';}),
              style:OutlinedButton.styleFrom(backgroundColor:selected[i]==j?mint:Colors.white),
              child:german(m.checks[i].options[j]),
            )),
          if(selected.containsKey(i))Text('${selected[i]==m.checks[i].correct?'صحيح.':'حاول مرة أخرى. '}${m.checks[i].why}'),
        ]))),
      const SizedBox(height:12),panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        heading('4 · تصرّف'),Text(m.task),
        OutlinedButton(onPressed:()=>setState(()=>reveal=!reveal),child:Text(reveal?'أخفِ النموذج':'اعرض نموذج لينا')),
        if(reveal)...[
          german(m.model),Text(m.translation),
          OutlinedButton.icon(onPressed:()=>speak(context,m.model,slow:true),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع إلى النموذج')),
          OutlinedButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>VoiceReplayPage(model:m.model,translation:m.translation))),icon:const Icon(Icons.mic_none),label:const Text('سجّل وقارن بنفسك')),
        ],
      ])),
      const SizedBox(height:12),panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        heading('5 · ثبّت'),caption('أعد الاختبار لاحقًا دون النظر إلى الشرح. هذه النسخة تحفظ اجتياز أسئلة الفهم فقط.'),
        fullButton('احفظ نتيجة الفهم',selected.length==m.checks.length&&!saving?check:null),
        if(result.isNotEmpty)Text(result),
      ])),
    ]));
}
