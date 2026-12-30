part of 'main.dart';

class AcademySentence{
  const AcademySentence(this.id,this.level,this.prompt,this.model,this.parts,this.why);
  final String id,level,prompt,model,why;
  final List<String> parts;
  List<int> get shuffled=>List.generate(parts.length,(i)=>parts.length-1-i);
  bool accepts(List<int> order){
    if(order.length!=parts.length||order.toSet().length!=parts.length||order.any((i)=>i<0||i>=parts.length))return false;
    return order.map((i)=>parts[i]).join(' ')==model;
  }
}
const academySentences=[
  AcademySentence("A1-morning","A1","في الصباح أشرب الشاي.","Am Morgen trinke ich Tee.",["Am Morgen","trinke","ich","Tee."],"عبارة الوقت أولًا، ثم الفعل المصرف trinke."),
  AcademySentence("A1-question","A1","ابدأ السؤال بالفعل: هل لديك وقت؟","Hast du Zeit?",["Hast","du","Zeit?"],"في سؤال نعم/لا يأتي الفعل أولًا."),
  AcademySentence("A1-modal","A1","ابدأ بـ Ich: أستطيع السباحة.","Ich kann schwimmen.",["Ich","kann","schwimmen."],"kann في الموقع الثاني والمصدر في النهاية."),
  AcademySentence("A2-perfect","A2","ابدأ بـ Gestern: أمس اشتريت كتابًا.","Gestern habe ich ein Buch gekauft.",["Gestern","habe","ich","ein Buch","gekauft."],"في Perfekt يأتي اسم المفعول في النهاية."),
  AcademySentence("A2-because","A2","أبقى في المنزل لأنني مريض.","Ich bleibe zu Hause, weil ich krank bin.",["Ich","bleibe","zu Hause,","weil","ich","krank","bin."],"بعد weil يكون الفعل المصرف في نهاية الجملة التابعة."),
  AcademySentence("A2-separable","A2","ابدأ بالوقت: في السابعة أستيقظ.","Um sieben Uhr stehe ich auf.",["Um sieben Uhr","stehe","ich","auf."],"aufstehen فعل منفصل؛ يأتي auf في النهاية."),
  AcademySentence("B1-although","B1","ابدأ بـ Obwohl: رغم أنني متعب، أواصل العمل.","Obwohl ich müde bin, arbeite ich weiter.",["Obwohl","ich","müde","bin,","arbeite","ich","weiter."],"بعد الجملة التابعة يأتي الفعل الرئيسي قبل الفاعل."),
  AcademySentence("B1-relative","B1","هذا هو الرجل الذي يعمل هنا.","Das ist der Mann, der hier arbeitet.",["Das","ist","der Mann,","der","hier","arbeitet."],"الضمير der فاعل في الجملة الموصولة، والفعل في النهاية."),
  AcademySentence("B1-purpose","B1","ابدأ بـ Ich: أدرس لكي أنجح في الامتحان.","Ich lerne, um die Prüfung zu bestehen.",["Ich","lerne,","um","die Prüfung","zu bestehen."],"um ... zu تعبر عن الغرض."),
  AcademySentence("B2-passive","B2","ابدأ بـ Der Antrag: سيُفحص الطلب غدًا. (مضارع)","Der Antrag wird morgen geprüft.",["Der Antrag","wird","morgen","geprüft."],"werden واسم المفعول يبنيان المجهول في المضارع."),
  AcademySentence("B2-hypothesis","B2","لو كان لدي وقت، لسافرت.","Wenn ich Zeit hätte, würde ich reisen.",["Wenn","ich","Zeit","hätte,","würde","ich","reisen."],"hätte وwürde + مصدر للتعبير عن الافتراض."),
  AcademySentence("B2-paired","B2","تتحدث الألمانية والإنجليزية معًا.","Sie spricht sowohl Deutsch als auch Englisch.",["Sie","spricht","sowohl","Deutsch","als auch","Englisch."],"sowohl ... als auch تربط عنصرين مثبتين."),
  AcademySentence("C1-report","C1","يقول إنه قرأ التقرير. (نقل الكلام الرسمي)","Er sagt, er habe den Bericht gelesen.",["Er","sagt,","er","habe","den Bericht","gelesen."],"habe في Konjunktiv I، واسم المفعول في النهاية."),
  AcademySentence("C1-hedge","C1","لا يمكن استبعاد خطأ في القياس. ابدأ بـ Ein Messfehler.","Ein Messfehler lässt sich nicht ausschließen.",["Ein Messfehler","lässt","sich","nicht","ausschließen."],"lässt sich nicht ausschließen تعبير عن احتمال لا يمكن استبعاده."),
  AcademySentence("C1-nominal","C1","بسبب التأخير أُلغي الاجتماع. ابدأ بـ Wegen.","Wegen der Verspätung wurde die Besprechung abgesagt.",["Wegen der Verspätung","wurde","die Besprechung","abgesagt."],"wegen مع Genitiv، وwurde مع اسم المفعول."),
  AcademySentence("C2-scope","C2","ليس كل المشاركين موافقين. ابدأ بـ Nicht alle.","Nicht alle Teilnehmenden stimmen zu.",["Nicht alle Teilnehmenden","stimmen","zu."],"nicht alle ينفي العموم، وليس كل فرد."),
  AcademySentence("C2-qualified","C2","الطريقة مفيدة من حيث إنها توفر الوقت.","Die Methode ist insofern nützlich, als sie Zeit spart.",["Die Methode","ist","insofern","nützlich,","als","sie","Zeit spart."],"insofern ... als يحدد نطاق الحكم."),
  AcademySentence("C2-concession","C2","ابدأ بـ Zwar: صحيح أن الطريقة مكلفة، لكنها موثوقة.","Zwar ist die Methode teuer, aber sie ist zuverlässig.",["Zwar","ist","die Methode","teuer,","aber","sie","ist","zuverlässig."],"zwar ... aber توازن بين الإقرار والاستدراك."),
];
List<AcademySentence> academySentencesFor(String level)=>academySentences.where((s)=>s.level==level).toList();

class AcademyGamesHub extends StatelessWidget{
  const AcademyGamesHub({super.key,required this.l});
  final Learning l;
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),l.prefs.getBool(nightPreference)??true),child:Builder(builder:(context)=>Scaffold(
    appBar:AppBar(title:const Text('ألعاب لينا')),
    body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
      LinaCoach(title:'العب وتعلّم',message:'درّب ترتيب الجملة، استرجاع المفردات، والتعرف على الأسماء. لا يوجد وقت إجباري أو خسارة للتقدم.',mood:'cheer'),
      const SizedBox(height:12),
      for(final level in Learning.levels)Padding(padding:const EdgeInsets.only(bottom:8),child:GlassPanel(child:ListTile(
        contentPadding:EdgeInsets.zero,leading:const Icon(Icons.extension_outlined),title:Text('تركيب الجمل · $level'),
        subtitle:caption('${academySentencesFor(level).length} جمل تدريبية'),
        trailing:const Icon(Icons.chevron_left),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademySentenceGame(l:l,level:level)))))),
      const SizedBox(height:8),
      PrismAction(label:'طابق الكلمات',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyMatchHub(l:l))),icon:Icons.swap_horiz),
      const SizedBox(height:8),
      PrismAction(label:'اختبر نفسك بالصور',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyPicturePage(l:l,practice:true))),icon:Icons.image_outlined),
      const SizedBox(height:8),
      PrismAction(label:'تحدي اليوم',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>DailyHub(l:l))),icon:Icons.bolt),
    ])),
  )));
}

class AcademySentenceGame extends StatefulWidget{
  const AcademySentenceGame({super.key,required this.l,required this.level});
  final Learning l;
  final String level;
  @override State<AcademySentenceGame> createState()=>_AcademySentenceGameState();
}
class _AcademySentenceGameState extends State<AcademySentenceGame>{
  late final items=academySentencesFor(widget.level);
  final order=<int>[];
  int at=0,score=0;
  bool? right;
  bool busy=false,finished=false;
  String error='';
  AcademySentence get item=>items[at];
  Future<void> check()async{
    if(busy||right!=null||order.length!=item.parts.length)return;
    final ok=item.accepts(order);
    setState((){busy=true;error='';});
    try{
      await saveAcademyAnswer(widget.l,'sentence_game',item.id,ok);
      if(mounted)setState((){right=ok;if(ok)score++;});
    }catch(_){if(mounted)setState(()=>error='تعذّر حفظ الإجابة. أعد المحاولة.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  void advance(){
    if(right==null||busy)return;
    setState((){if(at+1==items.length){finished=true;return;}at++;order.clear();right=null;error='';});
  }
  void reset()=>setState((){at=0;score=0;order.clear();right=null;finished=false;error='';});
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),child:Builder(builder:(context)=>Scaffold(
    appBar:AppBar(title:Text('تركيب الجمل · ${widget.level}')),
    body:GlassBackdrop(child:ListView(key:ValueKey('$at-$finished'),padding:const EdgeInsets.all(16),children:[
      if(items.isEmpty)const Text('لا يوجد تدريب لهذا المستوى.')else if(finished)...[
        LinaCoach(title:'أكملت جولة التركيب',message:'رتّبت $score من ${items.length} جمل بصورة مطابقة للنموذج. يمكنك مراجعتها أو إعادة الجولة.',mood:'cheer'),
        const SizedBox(height:12),
        for(final s in items)Padding(padding:const EdgeInsets.only(bottom:8),child:GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[german(s.model),Text(s.why)]))),
        PrismAction(label:'أعد الجولة',onTap:reset,icon:Icons.refresh),
      ]else...[
        Row(children:[Expanded(child:progress(at/items.length)),const SizedBox(width:8),PrismRatio(done:at+1,total:items.length)]),
        const SizedBox(height:12),
        LinaCoach(title:'ابنِ الجملة',message:item.prompt,mood:'welcome'),
        const SizedBox(height:12),
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          heading('جملتك'),const SizedBox(height:8),
          Directionality(textDirection:TextDirection.ltr,child:Wrap(spacing:6,runSpacing:6,children:[
            if(order.isEmpty)caption('اختر المقاطع أدناه بالترتيب.'),
            for(final i in order)ActionChip(key:ValueKey('sentence-picked:$i'),label:Text(item.parts[i]),onPressed:right!=null||busy?null:()=>setState(()=>order.remove(i))),
          ])),
          const Divider(),
          Directionality(textDirection:TextDirection.ltr,child:Wrap(spacing:6,runSpacing:6,children:[
            for(final i in item.shuffled)ActionChip(key:ValueKey('sentence-part:$i'),label:Text(item.parts[i]),onPressed:order.contains(i)||right!=null||busy?null:()=>setState(()=>order.add(i))),
          ])),
          TextButton(onPressed:right!=null||busy||order.isEmpty?null:()=>setState(()=>order.clear()),child:const Text('امسح الجملة')),
          if(right!=null)...[
            heading(right!?'أحسنت!':'قارن بالنموذج'),
            german(item.model),Text(item.why),
            TextButton.icon(onPressed:()=>speak(context,item.model),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع إلى النموذج')),
          ],
          if(error.isNotEmpty)Text(error),
        ])),
        const SizedBox(height:8),caption('رتّب المقاطع لتكوين الجملة المطلوبة. قد توجد صياغات ألمانية صحيحة أخرى خارج النموذج.'),
      ],
    ])),
    bottomNavigationBar:finished||items.isEmpty?null:SafeArea(child:Padding(padding:const EdgeInsets.all(12),child:PrismAction(
      label:right==null?'تحقق من الترتيب':at+1==items.length?'النتيجة':'الجملة التالية',onTap:busy?null:right!=null?advance:order.length==item.parts.length?check:null,icon:Icons.arrow_forward_rounded))),
  )));
}
