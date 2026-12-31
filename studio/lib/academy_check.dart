part of 'main.dart';

/// Original transfer items. These are a written foundation checkpoint,
/// not a CEFR exam or a measurement of speaking/listening proficiency.
class AcademyCheckItem{
  const AcademyCheckItem(this.unit,this.prompt,this.model,this.why,{this.options=const [],this.aliases=const []});
  final String unit,prompt,model,why;
  final List<String> options,aliases;
  bool get written=>options.isEmpty;
  bool accepts(String value)=>Exercise({
    'kind':written?'write':'choose','q':prompt,'answer':model,'why':why,
    'opts':options,'aliases':aliases,
  }).accepts(value);
}
const academyCheckItems=[
  AcademyCheckItem('greetings','تلتقي بشخص لا تعرفه في المساء. اكتب تحية المساء.','Guten Abend','Abend تعني المساء، أما Morgen فتعني الصباح.'),
  AcademyCheckItem('introduce','أنا من المغرب (Marokko). اختر الجملة الصحيحة.','Ich komme aus Marokko.','aus تحدد بلد المنشأ، أما in فتدل على مكان الإقامة.',options:['Ich wohne in Marokko.','Ich komme aus Marokko.','Ich fahre nach Marokko.']),
  AcademyCheckItem('family','اكتب: هذه أختي.','Das ist meine Schwester.','Schwester مؤنثة؛ في جملة التعريف نستخدم meine.'),
  AcademyCheckItem('work','يسألك زميل Wo arbeitest du? وأنت تعمل في ميونخ (München).','Ich arbeite in München.','السؤال عن مكان العمل، فتستخدم arbeiten in مع المدينة.',aliases:['Ich arbeite in München','In München.']),
  AcademyCheckItem('cafe','تريد قهوة دون حليب. اختر الطلب.','Einen Kaffee ohne Milch, bitte.','Kaffee مذكر في المفعول به: einen. وohne تعني دون.',options:['Einen Kaffee mit Milch, bitte.','Ein Wasser ohne Milch, bitte.','Einen Kaffee ohne Milch, bitte.']),
  AcademyCheckItem('food','انتهيت من الأكل. كيف تطلب الحساب؟','Die Rechnung, bitte.','Rechnung الحساب، وSpeisekarte قائمة الطعام.',options:['Die Rechnung, bitte.','Die Speisekarte, bitte.','Eine Suppe, bitte.']),
  AcademyCheckItem('shopping','أكمل: Kann ich die Jacke ___? (أجرّبها)','anprobieren','بعد kann يأتي المصدر anprobieren في نهاية السؤال.'),
  AcademyCheckItem('numbers','السعر 45 يورو. اختر العدد بالحروف.','fünfundvierzig','الآحاد fünf ثم und ثم العشرات vierzig.',options:['vierundfünfzig','fünfundvierzig','vierzehn']),
  AcademyCheckItem('station','أكمل: Eine Fahrkarte ___ München, bitte.','nach','مع وجهة السفر المعبّر عنها باسم مدينة نستخدم nach.'),
  AcademyCheckItem('time','موعدك الساعة العاشرة والنصف. أي تعبير مناسب؟','um halb elf','halb elf تعني نصف الطريق إلى الحادية عشرة: 10:30.',options:['um halb zehn','um elf Uhr','um halb elf']),
  AcademyCheckItem('directions','اكتب أمرًا رسميًا: انعطف يسارًا.','Biegen Sie links ab.','الفعل abbiegen منفصل؛ Biegen ثم Sie ثم links ثم ab.',aliases:['Biegen Sie nach links ab.','Biegen Sie bitte links ab.']),
  AcademyCheckItem('routine','ابدأ بالوقت: في التاسعة أنهض.','Um neun Uhr stehe ich auf.','عبارة الوقت في الموقع الأول ثم الفعل stehe ثم ich، وauf في النهاية.'),
  AcademyCheckItem('health','أكمل: Ich habe ___ gestern Fieber. (منذ)','seit','seit تربط بداية العرض بالحاضر.'),
];
const academyCheckKey='studio.academy.foundation.check.v1';
class AcademyCheckResult{
  AcademyCheckResult(List<bool> marks):marks=List<bool>.unmodifiable(marks);
  final List<bool> marks;
  int get score=>marks.where((v)=>v).length;
  bool get meetsTarget=>marks.length==academyCheckItems.length&&score*5>=marks.length*4;
  List<String> get reviewUnits=>[for(int i=0;i<marks.length&&i<academyCheckItems.length;i++)if(!marks[i])academyCheckItems[i].unit];
  static AcademyCheckResult? load(Learning l){
    try{
      final raw=jsonDecode(l.prefs.getString(academyCheckKey)??'null');
      if(raw is! List||raw.length!=academyCheckItems.length||raw.any((v)=>v is! bool))return null;
      return AcademyCheckResult(raw.cast<bool>());
    }catch(_){return null;}
  }
  Future<void> save(Learning l)async{
    if(marks.length!=academyCheckItems.length)throw StateError('Incomplete assessment');
    if(!await l.prefs.setString(academyCheckKey,jsonEncode(marks)))throw StateError('Save failed');
  }
}
class AcademyCheckPage extends StatefulWidget{
  const AcademyCheckPage({super.key,required this.l});
  final Learning l;
  @override State<AcademyCheckPage> createState()=>_AcademyCheckPageState();
}
class _AcademyCheckPageState extends State<AcademyCheckPage>{
  final controller=TextEditingController();
  final marks=<bool>[];
  int at=0;
  String chosen='';
  bool started=false,busy=false;
  String error='';
  AcademyCheckResult? result;
  AcademyCheckItem get item=>academyCheckItems[at];
  String get answer=>item.written?controller.text:chosen;
  @override void dispose(){controller.dispose();super.dispose();}
  Future<void> next()async{
    if(busy||answer.trim().isEmpty)return;
    FocusScope.of(context).unfocus();
    final right=item.accepts(answer);
    if(at+1<academyCheckItems.length){
      setState((){marks.add(right);at++;chosen='';controller.clear();});
      return;
    }
    final completed=AcademyCheckResult([...marks,right]);
    setState((){busy=true;error='';});
    try{await completed.save(widget.l);}
    catch(_){if(mounted)setState((){busy=false;error='تعذّر حفظ النتيجة. أعد المحاولة.';});return;}
    if(mounted)setState((){busy=false;result=completed;});
  }
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),
    child:Builder(builder:(context)=>Scaffold(appBar:AppBar(title:const Text('اختبار الأساسيات A1')),
      body:GlassBackdrop(child:ListView(key:ValueKey('$started-$at-${result!=null}'),padding:const EdgeInsets.all(16),children:[
        if(!started)...[
          LinaCoach(title:'ماذا تستطيع أن تستخدم الآن؟',message:'اختبر فهمك لما تعلّمته في الموضوعات الثلاثة عشر.',mood:'welcome'),
          const SizedBox(height:12),
          GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            heading('13 سؤالًا جديدًا'),const SizedBox(height:6),
            const Text('أسئلة فهم وكتابة من دون تلميحات. لا تظهر الإجابات إلا بعد الانتهاء. هدف التدريب 11 إجابة صحيحة على الأقل.'),
            const SizedBox(height:8),
            caption('هذا اختبار تأسيسي مكتوب، وليس شهادة A1 أو اختبارًا للاستماع والمحادثة. لا يغيّر درجات الدروس.'),
            if(AcademyCheckResult.load(widget.l) case final previous?)
              Text('آخر نتيجة: ${previous.score} / ${academyCheckItems.length}'),
          ])),
          const SizedBox(height:12),
          PrismAction(label:'ابدأ اختبار الأساسيات',onTap:()=>setState(()=>started=true),icon:Icons.play_arrow_rounded),
        ]else if(result==null)...[
          Row(children:[Expanded(child:progress(at/academyCheckItems.length)),const SizedBox(width:10),PrismRatio(done:at+1,total:academyCheckItems.length)]),
          const SizedBox(height:14),
          GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            heading(item.prompt),const SizedBox(height:14),
            if(item.written)TextField(controller:controller,textDirection:TextDirection.ltr,enabled:!busy,autocorrect:false,enableSuggestions:false,onChanged:(_)=>setState((){}),
              decoration:const InputDecoration(hintText:'Deutsch …',border:OutlineInputBorder()))
            else for(final option in item.options)Padding(padding:const EdgeInsets.only(bottom:8),child:OutlinedButton(
              onPressed:busy?null:()=>setState(()=>chosen=option),
              style:OutlinedButton.styleFrom(backgroundColor:chosen==option?const Color(0xff7250b3):Colors.transparent,foregroundColor:chosen==option?Colors.white:auroraInk(context)),
              child:Text(option,textDirection:TextDirection.ltr))),
          ])),
          if(error.isNotEmpty)Text(error),
        ]else...[
          LinaCoach(title:result!.meetsTarget?'حققت هدف التدريب':'نعرف الآن ما تحتاج إلى مراجعته',message:result!.reviewUnits.isEmpty?'أجبت عن جميع الأسئلة. واصل التدريب على الاستماع والمحادثة.':'راجع المواضيع التالية قبل إعادة الاختبار.',mood:result!.meetsTarget?'cheer':'welcome'),
          const SizedBox(height:12),
          GlassPanel(child:Column(children:[
            Text('${result!.score} / ${academyCheckItems.length}',textDirection:TextDirection.ltr,style:TextStyle(fontSize:36,fontWeight:FontWeight.w800,color:auroraAccent(context))),
            progress(result!.score/academyCheckItems.length),
            const SizedBox(height:8),caption('نتيجة الأساسيات المكتوبة فقط، وليست تقديرًا لمستوى CEFR.'),
          ])),
          for(int i=0;i<academyCheckItems.length;i++)if(!result!.marks[i])...[
            const SizedBox(height:10),
            GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
              heading(widget.l.byId(academyCheckItems[i].unit)?.title??academyCheckItems[i].unit),
              Text(academyCheckItems[i].prompt),german(academyCheckItems[i].model),Text(academyCheckItems[i].why),
              if(widget.l.byId(academyCheckItems[i].unit) case final u?)
                TextButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>BriefPage(l:widget.l,unit:u))),child:const Text('راجع الدرس')),
            ])),
          ],
          const SizedBox(height:12),
          PrismAction(label:'العودة إلى المسار',onTap:()=>Navigator.pop(context),icon:Icons.arrow_back_rounded),
        ],
      ])),
      bottomNavigationBar:started&&result==null?SafeArea(child:Padding(padding:const EdgeInsets.all(16),child:PrismAction(
        label:at+1==academyCheckItems.length?'عرض النتيجة':'التالي',onTap:busy||answer.trim().isEmpty?null:next,icon:Icons.arrow_forward_rounded))):null,
    )));
}
