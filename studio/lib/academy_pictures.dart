part of 'main.dart';

/// Original vector pictograms and bundled Flutter icons, with no network access.
const academyPictureWords=['Tasse','Glas','Zug','Buch','Stift','Uhr','Brot','Jacke','Hose','Schuh','Ampel','Bett'];
AcademyNoun academyPictureNoun(String word)=>academyNouns.firstWhere((n)=>n.word==word);
List<String> academyPictureChoices(int index){
  final n=academyPictureWords.length;
  final options=[academyPictureWords[index],academyPictureWords[(index+4)%n],academyPictureWords[(index+7)%n]];
  return List.generate(3,(i)=>options[(i+index)%3]);
}
class AcademyPictureArt extends StatelessWidget{
  const AcademyPictureArt({super.key,required this.word});
  final String word;
  static const icons=<String,IconData>{
    'Tasse':Icons.coffee_rounded,'Zug':Icons.train_rounded,'Buch':Icons.menu_book_rounded,
    'Stift':Icons.edit_rounded,'Uhr':Icons.schedule_rounded,'Brot':Icons.bakery_dining_rounded,
    'Ampel':Icons.traffic_rounded,'Bett':Icons.bed_rounded,
  };
  @override Widget build(BuildContext context)=>ExcludeSemantics(child:Container(
    height:136,width:double.infinity,decoration:BoxDecoration(color:const Color(0xfff0e9ff),
      borderRadius:BorderRadius.circular(18)),child:Center(child:icons.containsKey(word)?
        Icon(icons[word],size:86,color:const Color(0xff62439d)):
        SizedBox(width:106,height:106,child:CustomPaint(painter:_AcademyObjectPainter(word))))));
}
class _AcademyObjectPainter extends CustomPainter{
  const _AcademyObjectPainter(this.word);
  final String word;
  @override void paint(Canvas canvas,Size size){
    canvas.save();canvas.scale(size.width/100,size.height/100);
    final fill=Paint()..color=const Color(0xff9279cb);
    final line=Paint()..color=const Color(0xff483273)..style=PaintingStyle.stroke..strokeWidth=3..strokeJoin=StrokeJoin.round..strokeCap=StrokeCap.round;
    Path shape;
    switch(word){
      case 'Glas':
        shape=Path()..moveTo(22,14)..lineTo(78,14)..lineTo(70,85)..quadraticBezierTo(50,91,30,85)..close();
        fill.color=const Color(0xffc0e2f0);
        canvas.drawPath(shape,fill);canvas.drawPath(shape,line);
        canvas.drawLine(const Offset(28,42),const Offset(72,42),line);
        canvas.drawLine(const Offset(35,25),const Offset(38,69),Paint()..color=Colors.white..strokeWidth=4..strokeCap=StrokeCap.round);
        break;
      case 'Jacke':
        shape=Path()..moveTo(34,14)..lineTo(18,23)..lineTo(6,70)..lineTo(22,76)..lineTo(31,48)..lineTo(31,88)..lineTo(69,88)..lineTo(69,48)..lineTo(78,76)..lineTo(94,70)..lineTo(82,23)..lineTo(66,14)..lineTo(50,29)..close();
        canvas.drawPath(shape,fill);canvas.drawPath(shape,line);
        canvas.drawLine(const Offset(50,29),const Offset(50,88),line);
        canvas.drawLine(const Offset(36,62),const Offset(45,62),line);
        canvas.drawLine(const Offset(55,62),const Offset(64,62),line);
        break;
      case 'Hose':
        shape=Path()..moveTo(25,12)..lineTo(75,12)..lineTo(83,88)..lineTo(59,88)..lineTo(50,48)..lineTo(41,88)..lineTo(17,88)..close();
        fill.color=const Color(0xff6593c8);
        canvas.drawPath(shape,fill);canvas.drawPath(shape,line);
        canvas.drawLine(const Offset(24,23),const Offset(76,23),line);
        canvas.drawLine(const Offset(50,23),const Offset(50,42),line);
        break;
      case 'Schuh':
        shape=Path()..moveTo(12,37)..lineTo(37,37)..quadraticBezierTo(45,58,67,61)..quadraticBezierTo(93,60,93,78)..lineTo(8,78)..lineTo(8,60)..close();
        fill.color=const Color(0xffde9c71);
        canvas.drawPath(shape,fill);canvas.drawPath(shape,line);
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(8,78,94,88),const Radius.circular(4)),Paint()..color=const Color(0xff483273));
        for(int i=0;i<3;i++)canvas.drawLine(Offset(39.0+i*7.0,49.0+i*3.0),Offset(50.0+i*7.0,46.0+i*3.0),line);
        break;
      default: break;
    }
    canvas.restore();
  }
  @override bool shouldRepaint(covariant _AcademyObjectPainter oldDelegate)=>oldDelegate.word!=word;
}

class AcademyPicturePage extends StatefulWidget{
  const AcademyPicturePage({super.key,required this.l,this.practice=false,this.onlyWord,this.onlyArticle=false});
  final Learning l;
  final bool practice,onlyArticle;
  final String? onlyWord;
  @override State<AcademyPicturePage> createState()=>_AcademyPicturePageState();
}
class _AcademyPicturePageState extends State<AcademyPicturePage>{
  late bool practice=widget.practice||widget.onlyWord!=null;
  late bool article=widget.onlyWord!=null&&widget.onlyArticle;
  bool finished=false,busy=false;
  late int at=widget.onlyWord==null?0:academyPictureWords.indexOf(widget.onlyWord!);
  int score=0;
  int get total=>widget.onlyWord==null?academyPictureWords.length*2:1;
  int get position=>widget.onlyWord==null?at*2+(article?1:0):0;
  void restart(){setState((){at=widget.onlyWord==null?0:academyPictureWords.indexOf(widget.onlyWord!);score=0;article=widget.onlyWord!=null&&widget.onlyArticle;finished=false;chosen=null;error='';});}
  String? chosen;
  String error='';
  AcademyNoun get noun=>academyPictureNoun(academyPictureWords[at]);
  String get target=>article?noun.article:noun.word;
  Future<void> choose(String value)async{
    if(chosen!=null||busy)return;
    setState((){busy=true;error='';});
    try{
      await saveAcademyAnswer(widget.l,article?'picture_article':'picture',noun.word,value==target);
      if(mounted)setState((){chosen=value;if(value==target)score++;});
    }catch(_){if(mounted)setState(()=>error='تعذّر حفظ الإجابة. حاول مرة أخرى.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  void next(){
    if(chosen==null||busy)return;
    setState((){
      chosen=null;error='';
      if(widget.onlyWord!=null){finished=true;return;}
      if(!article){article=true;return;}
      if(at+1==academyPictureWords.length){finished=true;return;}
      at++;article=false;
    });
  }
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),child:Builder(builder:(context)=>Scaffold(
    appBar:AppBar(title:const Text('القاموس المصوّر')),
    body:GlassBackdrop(child:ListView(key:ValueKey('$practice-$at-$article-$finished'),padding:const EdgeInsets.all(16),children:[
      if(!practice)...[
        LinaCoach(title:'شاهد وتعلّم',message:'12 اسمًا مع رسوم مبسطة، استمع للاسم واحفظ أداة التعريف معه.',mood:'welcome'),
        const SizedBox(height:10),
        PrismAction(label:'اختبر نفسك بالصور',onTap:()=>setState(()=>practice=true),icon:Icons.extension_outlined),
        const SizedBox(height:12),
        for(final word in academyPictureWords)Padding(padding:const EdgeInsets.only(bottom:10),child:GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          AcademyPictureArt(word:word),const SizedBox(height:8),
          Row(children:[Expanded(child:german(academyPictureNoun(word).singular)),IconButton(tooltip:'استمع بصوت الجهاز',onPressed:()=>speak(context,academyPictureNoun(word).singular),icon:const Icon(Icons.volume_up_outlined))]),
          Text(academyPictureNoun(word).ar),caption('الجمع'),german(academyPictureNoun(word).plural,size:16),
          german(academyPictureNoun(word).example,size:16),Text(academyPictureNoun(word).translation),
        ]))),
      ]else if(finished)...[
        LinaCoach(title:'أكملت تدريب الصور',message:'أجبت عن $score من $total سؤالًا بشكل صحيح. يمكنك إعادة التدريب.',mood:'cheer'),
        const SizedBox(height:12),
        PrismAction(label:'أعد التدريب',onTap:restart,icon:Icons.refresh),
        if(widget.onlyWord==null)TextButton(onPressed:()=>setState((){practice=false;at=0;score=0;article=false;finished=false;chosen=null;}),child:const Text('راجع الصور')),
      ]else...[
        Row(children:[Expanded(child:progress(position/total)),const SizedBox(width:10),PrismRatio(done:position+1,total:total)]),
        const SizedBox(height:12),
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          heading(article?'اختر أداة التعريف':'ما اسم الشيء في الصورة؟'),
          const SizedBox(height:10),AcademyPictureArt(word:noun.word),
          if(article)german(noun.word,size:25),
          const SizedBox(height:12),
          for(final option in (article?const ['der','die','das']:academyPictureChoices(at)))Padding(padding:const EdgeInsets.only(bottom:6),child:OutlinedButton(
            onPressed:chosen!=null||busy?null:()=>choose(option),child:Text(option))),
          if(chosen!=null)...[
            heading(chosen==target?'أحسنت!':'راجع الإجابة'),german(article?noun.singular:noun.word),Text(noun.ar),
            if(article)...[german(noun.plural,size:16),Text(noun.translation)],
          ],
          if(error.isNotEmpty)Text(error),
        ])),
        const SizedBox(height:8),caption('صور تعليمية مبسطة. تُحفظ آخر إجابة لكل سؤال دون تغيير درجة الدرس.'),
      ],
    ])),
    bottomNavigationBar:!practice||finished?null:SafeArea(child:Padding(padding:const EdgeInsets.all(16),child:PrismAction(
      label:widget.onlyWord!=null?'النتيجة':article?'التالي':'تدرّب على أداة التعريف',onTap:chosen==null||busy?null:next,icon:Icons.arrow_forward_rounded))),
  )));
}
