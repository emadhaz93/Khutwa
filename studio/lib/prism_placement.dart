part of 'main.dart';

class PlacementItem {
  const PlacementItem(this.band,this.prompt,this.options,this.correct);
  final String band,prompt;
  final List<String> options;
  final int correct;
}
/// Original written screening items; this is not a calibrated CEFR exam.
const prismPlacementItems=[
  PlacementItem('A1','Ich ___ Lina.',['heiße','heißt','heißen'],0),
  PlacementItem('A1','Im Café: Sie möchten Wasser bestellen. Was sagen Sie?',['Ich bin Wasser.','Ein Glas Wasser, bitte.','Das Wasser kommt gestern.'],1),
  PlacementItem('A1','Wann beginnt der Kurs? — ___ acht Uhr.',['Am','Im','Um'],2),
  PlacementItem('A1','Wir ___ in Amman.',['wohnt','wohnen','wohne'],1),
  PlacementItem('A2','Gestern ___ ich meine Freundin besucht.',['bin','werde','habe'],2),
  PlacementItem('A2','Ich bleibe zu Hause, weil ___.',['ich krank bin','bin ich krank','ich bin krank'],0),
  PlacementItem('A2','Seit zwei Monaten lerne ich Deutsch.',['Ich fange in zwei Monaten an.','Ich habe vor zwei Monaten angefangen und lerne noch.','Ich lerne nicht mehr.'],1),
  PlacementItem('A2','Könnten Sie mir bitte ___?',['helfe','geholfen','helfen'],2),
  PlacementItem('B1','Obwohl es geregnet hat, ___.',['sind wir spazieren gegangen','wir sind spazieren gegangen','wir spazieren sind gegangen'],0),
  PlacementItem('B1','Ich interessiere mich ___ diesen Kurs.',['mit','für','an'],1),
  PlacementItem('B1','Wenn ich mehr Zeit hätte, ___.',['ich würde öfter lesen','ich öfter lesen würde','würde ich öfter lesen'],2),
  PlacementItem('B1','Der Termin wurde verschoben.',['Der Termin findet zu einer anderen Zeit statt.','Der Termin ist vorbei.','Der Termin fällt endgültig aus.'],0),
];
/// Conservative, sequential recommendation. No high-level proficiency claim.
String? prismPlacementBand(List<int> answers){
  if(answers.length!=prismPlacementItems.length ||
     answers.asMap().entries.any((e)=>e.value<0||e.value>=prismPlacementItems[e.key].options.length))return null;
  for(int block=0;block<3;block++){
    int correct=0;
    for(int i=block*4;i<block*4+4;i++){if(answers[i]==prismPlacementItems[i].correct)correct++;}
    if(correct<3)return ['A1','A2','B1'][block];
  }
  return 'B2';
}

/// Stop after a completed four-question block with fewer than three correct.
String? prismPlacementAdaptiveBand(List<int> answers){
  if(answers.length>prismPlacementItems.length||answers.asMap().entries.any((e)=>e.value< -1||e.value>=prismPlacementItems[e.key].options.length))return null;
  for(int block=0;block<answers.length~/4;block++){
    var score=0;
    for(int i=block*4;i<block*4+4;i++){if(answers[i]==prismPlacementItems[i].correct)score++;}
    if(score<3)return ['A1','A2','B1'][block];
  }
  return answers.length==prismPlacementItems.length?'B2':null;
}
class PrismPlacementPage extends StatefulWidget{
  const PrismPlacementPage({super.key,this.language='ar'});
  final String language;
  @override State<PrismPlacementPage> createState()=>_PrismPlacementPageState();
}
class _PrismPlacementPageState extends State<PrismPlacementPage>{
  String tr(String value)=>prismSetupText(widget.language,value);
  final answers=<int>[];
  int? selected;
  @override Widget build(BuildContext context){
    final result=prismPlacementAdaptiveBand(answers),finished=result!=null;
    final item=finished?null:prismPlacementItems[answers.length];
    return Directionality(textDirection:widget.language=='ar'?TextDirection.rtl:TextDirection.ltr,child:Scaffold(appBar:AppBar(title:Text(tr('اختبار البداية'))),
      body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
        LinaCoach(title:tr(finished?'نقطة بدايتك المقترحة':'خلينا نعرف من وين تبدأ'),message:tr(finished?'يمكنك قبول الاقتراح أو الرجوع واختيار مستواك.':'من 4 إلى 12 سؤالًا مكتوبًا، دون وقت محدد. ينتقل الاختبار إلى مستوى أصعب حسب إجاباتك.'),mood:finished?'cheer':'welcome'),
        const SizedBox(height:12),
        progress(finished?1:answers.length/prismPlacementItems.length),
        const SizedBox(height:8),
        if(item!=null)...[
          PrismRatio(done:answers.length+1,total:prismPlacementItems.length),
          const SizedBox(height:10),
          GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            Directionality(textDirection:TextDirection.ltr,child:heading(item.prompt)),
            const SizedBox(height:14),
            for(int i=0;i<item.options.length;i++)Padding(padding:const EdgeInsets.only(bottom:9),child:OutlinedButton(
              onPressed:()=>setState(()=>selected=i),
              style:OutlinedButton.styleFrom(backgroundColor:selected==i?const Color(0xff7250b3):Colors.transparent,
                foregroundColor:selected==i?Colors.white:auroraInk(context),
                padding:const EdgeInsets.all(12)),
              child:Text(item.options[i],textAlign:TextAlign.center,textDirection:TextDirection.ltr),
            )),
          ])),
          const SizedBox(height:14),
          PrismAction(label:tr('التالي'),onTap:selected==null?null:()=>setState((){answers.add(selected!);selected=null;}),icon:Icons.arrow_forward_rounded),
          TextButton(onPressed:()=>setState((){answers.add(-1);selected=null;}),child:Text(tr('لا أعرف الإجابة'))),
        ]else...[
          GlassPanel(child:Column(children:[
            Text(result!,style:TextStyle(fontSize:42,fontWeight:FontWeight.w800,color:auroraAccent(context))),
            const SizedBox(height:8),
            caption('${answers.asMap().entries.where((e)=>e.value==prismPlacementItems[e.key].correct).length} / ${answers.length} ${tr('إجابات صحيحة')}'),
            caption('${answers.where((a)=>a==-1).length} ${tr('أسئلة تم تجاوزها')}'),
            Text(tr('اقتراح بداية مبني على أسئلة قواعد وفهم مكتوبة فقط. لا يقيس الاستماع أو المحادثة أو الكتابة الحرة، ولا يثبت مستوى CEFR. أقصى اقتراح هنا B2.')),
          ])),
          const SizedBox(height:12),
          PrismAction(label:tr('اعتمد المستوى المقترح'),onTap:()=>Navigator.pop(context,result),icon:Icons.check_rounded),
          TextButton(onPressed:()=>Navigator.pop(context),child:Text(tr('اختيار المستوى بنفسي'))),
        ],
        const SizedBox(height:8),
        caption(tr('الاختبار اختياري؛ لا تُحفظ إجاباتك ولا تتغير درجات الدروس.')),
      ]))));
  }
}
