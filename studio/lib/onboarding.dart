part of 'main.dart';

String tr(String lang,String ar,String en,String fr)=>lang=='fr'?fr:lang=='en'?en:ar;
const languageNames={'ar':'العربية','en':'English','fr':'Français'};
const purposeLabels={
  'daily':['الحياة اليومية','Daily life','Vie quotidienne'],
  'work':['العمل','Work','Travail'],
  'study':['الدراسة','Study','Études'],
  'exam':['الامتحان','Exams','Examens'],
  'travel':['السفر','Travel','Voyage']
};
String purposeText(String lang,String purpose){final v=purposeLabels[purpose]??purposeLabels['daily']!;return tr(lang,v[0],v[1],v[2]);}
class WelcomeFilm extends StatefulWidget {
  const WelcomeFilm({super.key,required this.lang});final String lang;
  @override State<WelcomeFilm> createState()=>_WelcomeFilmState();
}
class _WelcomeFilmState extends State<WelcomeFilm> with WidgetsBindingObserver{
  VideoPlayerController? controller;
  @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);WidgetsBinding.instance.addPostFrameCallback((_){if(mounted&&!MediaQuery.of(context).disableAnimations)start();});}
  Future<void> start()async{
    final c=VideoPlayerController.asset('assets/welcome.mp4');controller=c;
    try{await c.initialize();if(!mounted)return;await c.setVolume(0);await c.setLooping(false);await c.play();if(mounted)setState((){});}
    catch(_){if(mounted)setState((){});}
  }
  @override void didChangeAppLifecycleState(AppLifecycleState state){if(state!=AppLifecycleState.resumed)controller?.pause();}
  @override void dispose(){WidgetsBinding.instance.removeObserver(this);controller?.dispose();super.dispose();}
  @override Widget build(BuildContext context){
    final c=controller;
    return Semantics(image:true,label:tr(widget.lang,'فيلم خطوة الترحيبي','Khutwa welcome film','Film de bienvenue Khutwa'),child:ClipRRect(borderRadius:BorderRadius.circular(24),child:AspectRatio(aspectRatio:4/3,child:c?.value.isInitialized==true?VideoPlayer(c!):const ColoredBox(color:navy,child:CustomPaint(painter:WelcomePoster())))));
  }
}
class WelcomePoster extends CustomPainter{
  const WelcomePoster();
  @override void paint(Canvas c,Size s){
    final w=s.width,h=s.height;
    final border=Paint()..color=const Color(0xff394a65)..style=PaintingStyle.stroke..strokeWidth=1.5;
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*.055,h*.065,w*.89,h*.87),const Radius.circular(20)),border);
    for(int i=0;i<6;i++){c.drawCircle(Offset(w*(.12+i*.15),h*(.18+(i%3)*.09)),w*.07,border);}
    for(int i=0;i<3;i++){c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*(.27+i*.16),h*(.62-i*.14),w*.145,h*.14),const Radius.circular(11)),Paint()..color=[const Color(0xff6881a5),const Color(0xffb2aaff),const Color(0xffd6f969)][i]);}
  }
  @override bool shouldRepaint(covariant WelcomePoster oldDelegate)=>false;
}

class LanguageQuiz extends StatefulWidget{
  const LanguageQuiz({super.key,required this.lang});final String lang;
  @override State<LanguageQuiz> createState()=>_LanguageQuizState();
}
class _LanguageQuizState extends State<LanguageQuiz>{
  final answers=<int>[];int? selected;
  String t(String a,String e,String f)=>tr(widget.lang,a,e,f);
  String prompt(int i){
    if(i==1)return t('ما السؤال عن السعر؟','Which question asks for the price?','Quelle question demande le prix ?');
    if(i==9)return t('ما الصياغة الأكثر تحفظًا؟','Which wording expresses uncertainty?','Quelle formulation exprime une réserve ?');
    if(i==11)return t('اختر التعبير الطبيعي.','Choose the natural expression.','Choisissez l’expression naturelle.');
    return placementItems[i].prompt;
  }
  @override Widget build(BuildContext context){
    final complete=answers.length==placementItems.length;
    final suggested=placementRecommendation(answers);
    return Directionality(textDirection:widget.lang=='ar'?TextDirection.rtl:TextDirection.ltr,child:Scaffold(appBar:AppBar(title:Text(t('استكشف مستواك','Find your starting point','Trouvez votre niveau'))),body:ListView(padding:const EdgeInsets.all(20),children:[
      progress(answers.length/placementItems.length),const SizedBox(height:18),
      if(complete)...[
        glass(Column(children:[caption(t('نقطة البداية المقترحة','Suggested starting point','Point de départ conseillé')),Text(suggested,style:const TextStyle(fontFamily:'NotoSans',fontSize:56,fontWeight:FontWeight.w800,color:teal)),Text(t('هذا مؤشر قصير وليس شهادة مستوى.','This is a short advisory quiz, not a certified level.','Ce test indicatif ne constitue pas une certification.'))])),
        const SizedBox(height:16),fullButton(t('اعتمد المستوى المقترح','Use suggested level','Choisir ce niveau'),()=>Navigator.pop(context,suggested)),
        TextButton(onPressed:()=>Navigator.pop(context),child:Text(t('اختر المستوى بنفسك','Choose manually','Choisir manuellement')))
      ]else...[
        caption('${answers.length+1} / ${placementItems.length}'),const SizedBox(height:10),heading(prompt(answers.length)),const SizedBox(height:18),
        for(int i=0;i<placementItems[answers.length].options.length;i++)Padding(padding:const EdgeInsets.only(bottom:8),child:InkWell(onTap:()=>setState(()=>selected=i),child:glass(Row(children:[Icon(selected==i?Icons.radio_button_checked:Icons.radio_button_unchecked,color:teal),const SizedBox(width:10),Expanded(child:german(placementItems[answers.length].options[i],size:16))]),color:selected==i?mint:Colors.white))),
        const SizedBox(height:12),fullButton(t('التالي','Next','Suivant'),selected==null?null:()=>setState((){answers.add(selected!);selected=null;}))
      ]
    ])));
  }
}
