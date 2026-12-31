part of 'main.dart';

class WorldPlace {
  const WorldPlace(this.name,this.ids,this.icon,this.color);
  final String name;
  final List<String> ids;
  final IconData icon;
  final Color color;
  List<Scenario> get scenes=>scenarios.where((s)=>ids.contains(s.id)).toList();
}
const worldPlaces=[
  WorldPlace('ساحة التعارف',['intro'],Icons.groups_rounded,Color(0xffa8c8fb)),
  WorldPlace('المقهى',['order'],Icons.local_cafe_rounded,Color(0xfff3b686)),
  WorldPlace('محطة القطار',['travel'],Icons.train_rounded,Color(0xff8ddbd7)),
  WorldPlace('مركز التسوق',['shop','complaint_b1'],Icons.shopping_bag_rounded,Color(0xffe6b1d8)),
  WorldPlace('العيادة',['doctor'],Icons.local_hospital_rounded,Color(0xffa9d9b4)),
  WorldPlace('حي السكن',['housing','appointment'],Icons.home_rounded,Color(0xffb5b2f4)),
  WorldPlace('مركز الأعمال',['work','meeting_b2'],Icons.business_center_rounded,Color(0xffa6c5e6)),
  WorldPlace('الجامعة والإعلام',['evidence_c1','nuance_c2'],Icons.school_rounded,Color(0xfff5d486)),
];
bool worldMastered(Learning l,Scenario s)=>(l.conversations[s.id]??-1)==s.turns.length;
int worldCompleted(Learning l)=>scenarios.where((s)=>worldMastered(l,s)).length;

class WorldPage extends StatefulWidget{
  const WorldPage({super.key,required this.l});
  final Learning l;
  @override State<WorldPage> createState()=>_WorldPageState();
}
class _WorldPageState extends State<WorldPage>{
  Learning get l=>widget.l;
  Future<void> visit(WorldPlace place)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>WorldPlacePage(l:l,place:place)));
    if(mounted)setState((){});
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('مدينة لينا')),
    body:GlassBackdrop(child:SafeArea(child:ListView(padding:const EdgeInsets.all(16),children:[
      LinaCoach(title:'أهلًا بك في مدينتنا!',message:'اختر مكانًا وعِش الموقف بالألمانية. كل مهمة متقنة تمنحك ختمًا.',mood:'cheer'),
      const SizedBox(height:12),
      GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        Row(children:[Expanded(child:heading('جواز مدينة لينا')),badge('${worldCompleted(l)} / ${scenarios.length}')]),
        const SizedBox(height:8),progress(worldCompleted(l)/scenarios.length),
        const SizedBox(height:6),caption('الختم عند إكمال جميع ردود الموقف بشكل صحيح في أفضل محاولة. جميع الأماكن مفتوحة.'),
      ])),
      const SizedBox(height:14),
      for(int i=0;i<worldPlaces.length;i+=2)...[
        skillPair(
          WorldBuilding(place:worldPlaces[i],l:l,onTap:()=>visit(worldPlaces[i])),
          WorldBuilding(place:worldPlaces[i+1],l:l,onTap:()=>visit(worldPlaces[i+1])),
        ),
        const SizedBox(height:9),
      ],
      if(worldCompleted(l)==scenarios.length)const LinaCoach(title:'جواز مكتمل!',message:'أتقنت جميع مهام الاختيار في المدينة. جرّب الآن الردود الحرة.',mood:'cheer'),
    ]))));
}
class WorldBuilding extends StatelessWidget{
  const WorldBuilding({super.key,required this.place,required this.l,required this.onTap});
  final WorldPlace place;
  final Learning l;
  final VoidCallback onTap;
  @override Widget build(BuildContext context){
    final count=place.scenes.where((s)=>worldMastered(l,s)).length;
    return Material(color:Colors.transparent,child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(24),child:GlassPanel(
      padding:const EdgeInsets.all(10),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        AspectRatio(aspectRatio:1.45,child:CustomPaint(painter:_BuildingPainter(place.color),child:Align(alignment:const Alignment(0,-.2),child:Icon(place.icon,color:ink,size:30)))),
        const SizedBox(height:5),Text(place.name,style:TextStyle(fontSize:15,fontWeight:FontWeight.w800,color:auroraInk(context))),
        Row(children:[Expanded(child:caption('$count / ${place.scenes.length} ختم')),Icon(count==place.scenes.length?Icons.verified_rounded:Icons.chevron_left,color:auroraAccent(context),size:19)]),
      ]),
    )));
  }
}
class _BuildingPainter extends CustomPainter{
  const _BuildingPainter(this.color);
  final Color color;
  @override void paint(Canvas c,Size size){
    c.save();c.scale(size.width/160,size.height/110);
    void shape(List<Offset> points,Color fill){
      final p=Path()..addPolygon(points,true);
      c.drawPath(p,Paint()..color=fill);
    }
    shape(const [Offset(8,76),Offset(80,36),Offset(152,76),Offset(80,107)],const Color(0xffb6dacf));
    shape(const [Offset(8,76),Offset(80,107),Offset(80,110),Offset(8,79)],const Color(0xff7faeac));
    shape(const [Offset(80,107),Offset(152,76),Offset(152,79),Offset(80,110)],const Color(0xff6e9a9b));
    shape(const [Offset(38,38),Offset(84,16),Offset(126,38),Offset(80,62)],Color.alphaBlend(Colors.white.withValues(alpha:.4),color));
    shape(const [Offset(38,38),Offset(80,62),Offset(80,94),Offset(38,71)],color);
    shape(const [Offset(80,62),Offset(126,38),Offset(126,70),Offset(80,94)],Color.alphaBlend(ink.withValues(alpha:.25),color));
    shape(const [Offset(87,69),Offset(102,61),Offset(102,81),Offset(87,89)],const Color(0xff43617d));
    shape(const [Offset(45,49),Offset(58,56),Offset(58,67),Offset(45,60)],const Color(0xffeaf7fc));
    shape(const [Offset(63,59),Offset(75,66),Offset(75,77),Offset(63,70)],const Color(0xffeaf7fc));
    for(final x in [20.0,138.0]){
      c.drawRect(Rect.fromLTWH(x-2,63,4,15),Paint()..color=const Color(0xff886b56));
      c.drawOval(Rect.fromLTWH(x-8,46,16,22),Paint()..color=const Color(0xff5ba98b));
    }
    c.restore();
  }
  @override bool shouldRepaint(covariant _BuildingPainter old)=>old.color!=color;
}
class WorldPlacePage extends StatefulWidget{
  const WorldPlacePage({super.key,required this.l,required this.place});
  final Learning l;
  final WorldPlace place;
  @override State<WorldPlacePage> createState()=>_WorldPlacePageState();
}
class _WorldPlacePageState extends State<WorldPlacePage>{
  Future<void> open(Widget page)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>page));
    if(mounted)setState((){});
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(widget.place.name)),
    body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
      for(final s in widget.place.scenes)...[
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Row(children:[Expanded(child:heading(s.title)),badge(s.level)]),
          const SizedBox(height:8),caption(worldMastered(widget.l,s)?'حصلت على ختم هذا الموقف':'أكمل ردود الموقف الصحيحة للحصول على ختم.'),
          const SizedBox(height:10),fullButton('ابدأ الموقف',()=>open(DialoguePage(l:widget.l,scene:s))),
          OutlinedButton.icon(onPressed:()=>open(FreeReplyPage(scene:s)),icon:const Icon(Icons.edit_note),label:const Text('ردّ بأسلوبك')),
        ])),const SizedBox(height:10),
      ],
    ])));
}

/// Open-ended production with reference comparison, not automated grading.
/// The learner may produce many valid answers; the app never labels them wrong.
class FreeReplyPage extends StatefulWidget{
  const FreeReplyPage({super.key,required this.scene});
  final Scenario scene;
  @override State<FreeReplyPage> createState()=>_FreeReplyPageState();
}
class _FreeReplyPageState extends State<FreeReplyPage>{
  final input=TextEditingController();
  int at=0;
  bool reveal=false;
  Turn get turn=>widget.scene.turns[at];
  @override void dispose(){input.dispose();super.dispose();}
  @override Widget build(BuildContext context){
    final scene=widget.scene,model=turn.options[turn.correct],meaning=replyMeanings[scene.id]![at];
    return Scaffold(appBar:AppBar(title:const Text('ردّ بأسلوبك')),body:ListView(padding:const EdgeInsets.all(16),children:[
      badge(scene.level),const SizedBox(height:12),progress((at+(reveal?1:0))/scene.turns.length),
      const SizedBox(height:12),caption('${at+1} من ${scene.turns.length}'),
      panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        heading(scene.role),german(turn.question),Text(turn.translation),
        TextButton.icon(onPressed:()=>speak(context,turn.question),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع بصوت الجهاز')),
        Text(turn.task??'اكتب ردًا ألمانيًا مناسبًا دون عرض الخيارات.'),
      ])),
      const SizedBox(height:12),
      TextField(controller:input,textDirection:TextDirection.ltr,maxLines:3,maxLength:500,enabled:!reveal,
        onChanged:(_)=>setState((){}),decoration:const InputDecoration(hintText:'Deine Antwort …',filled:true,fillColor:Colors.white,border:OutlineInputBorder())),
      fullButton('قارن بالنموذج',!reveal&&input.text.trim().isNotEmpty?()=>setState(()=>reveal=true):null),
      if(reveal)...[
        const SizedBox(height:12),panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          heading('نموذج ممكن'),german(model),Text(meaning),Text(turn.explanation),
          caption('قد تكون إجابتك صحيحة بصياغة أخرى. لا يوجد تصحيح آلي أو درجة لهذا التدريب.'),
          OutlinedButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>VoiceReplayPage(model:model,translation:meaning))),icon:const Icon(Icons.mic_none),label:const Text('سجّل النموذج وقارن')),
        ])),
        const SizedBox(height:12),fullButton(at+1==scene.turns.length?'إنهاء التدريب':'الموقف التالي',(){
          if(at+1==scene.turns.length){Navigator.pop(context);return;}
          setState((){at++;input.clear();reveal=false;});
        }),
      ],
    ]));
  }
}

class CoachPlan{
  const CoachPlan(this.kind,this.title,this.reason,this.refs);
  final String kind,title,reason;
  final List<QuestionRef> refs;
}
CoachPlan makeCoachPlan(Learning l,{DateTime? now}){
  final due=l.due(now);
  final local=due.where((r)=>l.byId(r.unit)?.level==l.level).toList();
  if(local.isNotEmpty){
    final refs=local.take(5).map((r)=>QuestionRef(l.byId(r.unit)!,r.index)).toList();
    return CoachPlan('errors','ثبّت ما صعب عليك','لديك ${local.length} أسئلة مستحقة في مستواك. اخترنا أول ${refs.length} للمراجعة.',refs);
  }
  if(l.wordsDue(now).isNotEmpty)return const CoachPlan('words','استرجع كلماتك','بطاقات مفرداتك المستحقة جاهزة للمراجعة.',[]);
  if(linaDueModules(l,now:now).isNotEmpty)return const CoachPlan('lina','راجع منهج لينا','حان موعد تثبيت وحدات الفهم الأصلية.',[]);
  return const CoachPlan('lesson','خطوتك التالية','لا توجد أسئلة مستحقة في مستواك الآن. أكمل مسارك التعليمي.',[]);
}
