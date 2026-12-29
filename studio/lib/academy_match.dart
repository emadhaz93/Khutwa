part of 'main.dart';

/// Four unique nouns per topic, with deterministic non-identical column orders.
/// Matching trains recall of meanings; it is not a proficiency score.
List<AcademyNoun> academyMatchNouns(String unit)=>academyNouns.where((n)=>n.unit==unit).toList();
List<int> academyMatchOrder(int size,int round)=>List.generate(size,(i)=>(size-1-i+round)%size);

class AcademyMatchPage extends StatefulWidget{
  const AcademyMatchPage({super.key,required this.l,required this.unit});
  final Learning l;
  final String unit;
  @override State<AcademyMatchPage> createState()=>_AcademyMatchPageState();
}
class _AcademyMatchPageState extends State<AcademyMatchPage>{
  late final nouns=academyMatchNouns(widget.unit);
  final matched=<int>{};
  int? selected;
  int attempts=0,round=0;
  String feedback='';
  bool wrong=false,busy=false;
  void choose(int i){
    if(matched.contains(i)||busy)return;
    setState((){selected=i;feedback='';wrong=false;});
  }
  void match(int i){
    if(selected==null||matched.contains(i)||busy)return;
    final target=selected!;
    setState((){
      attempts++;
      wrong=target!=i;
      if(wrong){
        feedback='حاول مرة أخرى. اختر المعنى المناسب للكلمة.';
      }else{
        matched.add(i);selected=null;
        feedback='${nouns[i].singular} = ${nouns[i].ar}';
      }
    });
  }
  Future<void> review()async{
    if(busy)return;
    setState(()=>busy=true);
    try{
      for(final noun in nouns){await saveAcademyNoun(widget.l,noun);}
      if(mounted)setState((){feedback='حُفظت كلمات المجموعة للمراجعة المتباعدة.';wrong=false;});
    }catch(_){if(mounted)setState(()=>feedback='تعذّر حفظ بعض الكلمات. يمكنك المحاولة مجددًا.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),child:Builder(builder:(context){
    final done=nouns.isNotEmpty&&matched.length==nouns.length;
    return Scaffold(appBar:AppBar(title:const Text('طابق الكلمات')),
      body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
        LinaCoach(title:widget.l.byId(widget.unit)?.title??'المفردات',message:'اختر الكلمة الألمانية ثم معناها بالعربية.',mood:done?'cheer':'welcome'),
        const SizedBox(height:12),
        if(nouns.isEmpty)const Text('لا توجد مفردات لهذا الموضوع.')else...[
          Row(children:[Expanded(child:progress(matched.length/nouns.length)),const SizedBox(width:10),PrismRatio(done:matched.length,total:nouns.length)]),
          const SizedBox(height:12),
          Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Expanded(child:Column(children:[
              for(int i=0;i<nouns.length;i++)Padding(padding:const EdgeInsets.only(bottom:8),child:SizedBox(width:double.infinity,child:OutlinedButton(
                onPressed:matched.contains(i)||busy?null:()=>choose(i),
                style:OutlinedButton.styleFrom(minimumSize:const Size(0,62),backgroundColor:selected==i?const Color(0xff7250b3):Colors.transparent,foregroundColor:selected==i?Colors.white:auroraInk(context)),
                child:Text(matched.contains(i)?'✓ ${nouns[i].singular}':nouns[i].singular,textDirection:TextDirection.ltr,textAlign:TextAlign.center))),
              ),
            ])),
            const SizedBox(width:8),
            Expanded(child:Column(children:[
              for(final i in academyMatchOrder(nouns.length,round))Padding(padding:const EdgeInsets.only(bottom:8),child:SizedBox(width:double.infinity,child:OutlinedButton(
                onPressed:selected==null||matched.contains(i)||busy?null:()=>match(i),
                style:OutlinedButton.styleFrom(minimumSize:const Size(0,62)),
                child:Text(matched.contains(i)?'✓ ${nouns[i].ar}':nouns[i].ar,textAlign:TextAlign.center))),
              ),
            ])),
          ]),
          if(feedback.isNotEmpty)GlassPanel(child:Text(feedback,style:TextStyle(color:wrong?auroraInk(context):auroraAccent(context)))),
          if(done)...[
            const SizedBox(height:12),heading('أكملت المطابقة!'),
            caption('${matched.length} أزواج · $attempts محاولات'),
            const SizedBox(height:8),
            PrismAction(label:'احفظ المجموعة للمراجعة',onTap:busy?null:review,icon:Icons.bookmark_add_outlined),
            TextButton(onPressed:busy?null:()=>setState((){matched.clear();selected=null;attempts=0;round++;feedback='';wrong=false;}),child:const Text('أعد التدريب')),
          ],
          const SizedBox(height:8),caption('تدريب استرجاع اختياري، لا يغير درجة الدرس.'),
        ],
      ])));
  }));
}

class AcademyMatchHub extends StatelessWidget{
  const AcademyMatchHub({super.key,required this.l});
  final Learning l;
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),l.prefs.getBool(nightPreference)??true),child:Builder(builder:(context)=>Scaffold(
    appBar:AppBar(title:const Text('مطابقة المفردات')),
    body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
      LinaCoach(title:'اختبر ذاكرتك',message:'اختر موضوعًا وطابق الكلمات الألمانية مع معانيها.',mood:'welcome'),
      const SizedBox(height:12),
      for(final u in l.forLevel('A1').where((u)=>academyMatchNouns(u.id).isNotEmpty))
        Padding(padding:const EdgeInsets.only(bottom:8),child:GlassPanel(child:ListTile(
          contentPadding:EdgeInsets.zero,title:Text(u.title),subtitle:caption('${academyMatchNouns(u.id).length} أزواج'),
          leading:const Icon(Icons.extension_outlined),trailing:const Icon(Icons.chevron_left),
          onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyMatchPage(l:l,unit:u.id))),
        ))),
    ])))));
}
