part of 'main.dart';

class StoryLibrary extends StatefulWidget{
  const StoryLibrary({super.key,required this.l});final Learning l;
  @override State<StoryLibrary> createState()=>_StoryLibraryState();
}
class _StoryLibraryState extends State<StoryLibrary>{
  Future<void> open(StoryEpisode story)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>StoryAdventure(l:widget.l,episode:story)));
    if(mounted)setState((){});
  }
  @override Widget build(BuildContext context){
    final l=widget.l,done=storyEpisodes.where((s)=>(l.storyScores[s.id]??-1)==s.steps.length).length;
    final sorted=[...storyEpisodes.where((s)=>s.level==l.level),...storyEpisodes.where((s)=>s.level!=l.level)];
    return Scaffold(appBar:AppBar(title:const Text('قصص خطوة')),body:ListView(padding:const EdgeInsets.all(18),children:[
      Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(color:navy,borderRadius:BorderRadius.circular(25)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Row(children:[Expanded(child:Text('أنت بطل القصة',style:TextStyle(color:Colors.white,fontSize:26,fontWeight:FontWeight.w800))),LinaPortrait(size:82)]),
        const Text('اختر ردك بالألمانية، وشاهد كيف يتغير الموقف.',style:TextStyle(color:Colors.white70)),
        const SizedBox(height:14),progress(done/storyEpisodes.length),const SizedBox(height:6),Text('$done / ${storyEpisodes.length} قصص متقنة',style:const TextStyle(color:gold,fontWeight:FontWeight.w700))
      ])),
      const SizedBox(height:16),heading('مغامراتك'),const SizedBox(height:10),
      for(final s in sorted)Padding(padding:const EdgeInsets.only(bottom:12),child:Material(color:Colors.white,borderRadius:BorderRadius.circular(23),clipBehavior:Clip.antiAlias,child:InkWell(onTap:()=>open(s),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Stack(children:[Image.asset('assets/art/${s.image}',height:139,width:double.infinity,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const SizedBox(height:139,child:Center(child:Icon(Icons.auto_stories,size:50)))),Positioned(top:10,right:10,child:badge(s.level,color:Colors.white))]),
        Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Expanded(child:heading(s.title)),if(l.storyScores[s.id]==s.steps.length)const Icon(Icons.verified_rounded,color:teal)]),const SizedBox(height:5),caption(s.intro),const SizedBox(height:9),Row(children:[Expanded(child:caption(l.storyScores.containsKey(s.id)?'أفضل نتيجة: ${l.storyScores[s.id]} / ${s.steps.length}':'${s.steps.length} قرارات · قصة جديدة')),const Icon(Icons.chevron_left,color:teal)])]))
      ])))),
      caption('قصص تعليمية مؤلفة مسبقًا، وليس حوارًا حرًا بالذكاء الاصطناعي. مستوى القصة استرشادي.')
    ]));
  }
}

class StoryAdventure extends StatefulWidget{
  const StoryAdventure({super.key,required this.l,required this.episode});final Learning l;final StoryEpisode episode;
  @override State<StoryAdventure> createState()=>_StoryAdventureState();
}
class _StoryAdventureState extends State<StoryAdventure>{
  late StoryRun run=StoryRun(widget.episode);
  int at=0;bool feedback=false,showArabic=false,finished=false,busy=false;
  StoryStep get step=>widget.episode.steps[at];
  void choose(int i){if(feedback||busy)return;setState((){run.choose(i);feedback=true;});if(i==step.correct)HapticFeedback.lightImpact();}
  Future<void> advance()async{
    if(!feedback||busy)return;
    if(!run.complete){setState((){at++;feedback=false;showArabic=false;});return;}
    setState(()=>busy=true);
    try{await widget.l.saveStory(widget.episode.id,run.score);if(mounted)setState(()=>finished=true);}
    catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذر حفظ النتيجة. حاول مجددًا.')));}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Widget result()=>Scaffold(appBar:AppBar(title:const Text('نهاية المغامرة')),body:ListView(padding:const EdgeInsets.all(18),children:[
    Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(color:navy,borderRadius:BorderRadius.circular(25)),child:Column(children:[
      LinaPortrait(size:140,mood:run.score==run.episode.steps.length?'success':'thinking'),
      Text(run.score==run.episode.steps.length?'أتقنت القصة!':'أكملت القصة',style:const TextStyle(color:Colors.white,fontSize:25,fontWeight:FontWeight.w800)),
      const SizedBox(height:9),Text('${run.score} / ${run.episode.steps.length}',textDirection:TextDirection.ltr,style:const TextStyle(color:gold,fontSize:40,fontWeight:FontWeight.w800)),
      Text(run.ending,textAlign:TextAlign.center,style:const TextStyle(color:Colors.white70))
    ])),const SizedBox(height:14),
    for(int i=0;i<run.choices.length;i++)Padding(padding:const EdgeInsets.only(bottom:9),child:glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Icon(run.choices[i]==run.episode.steps[i].correct?Icons.check_circle:Icons.info_outline,color:teal),const SizedBox(width:8),Expanded(child:german(run.episode.steps[i].options[run.episode.steps[i].correct],size:16))]),caption(run.episode.steps[i].explanation)]))),
    const SizedBox(height:8),fullButton('قصة أخرى',()=>Navigator.pop(context,true)),const SizedBox(height:8),OutlinedButton(onPressed:()=>setState((){run=StoryRun(widget.episode);at=0;feedback=false;showArabic=false;finished=false;}),child:const Text('أعد القصة'))
  ]));
  @override Widget build(BuildContext context){
    if(finished)return result();
    final selected=feedback?run.choices.last:null;
    final contextText=at==0?run.episode.intro:run.episode.steps[at-1].consequences[run.choices[at-1]];
    return Scaffold(appBar:AppBar(title:Text(widget.episode.title)),body:ListView(padding:const EdgeInsets.all(16),children:[
      Row(children:[badge(run.episode.level),const SizedBox(width:10),Expanded(child:progress(run.choices.length/run.episode.steps.length)),const SizedBox(width:8),caption('${at+1} / ${run.episode.steps.length}')]),
      const SizedBox(height:12),
      ClipRRect(borderRadius:BorderRadius.circular(23),child:Stack(children:[
        Image.asset('assets/art/${run.episode.image}',height:180,width:double.infinity,fit:BoxFit.cover,errorBuilder:(_,__,___)=>Container(height:180,color:navy)),
        Positioned(bottom:0,left:0,right:0,child:Container(padding:const EdgeInsets.all(12),color:const Color(0xdd141f35),child:Text(contextText,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w600,height:1.5))))
      ])),const SizedBox(height:13),
      glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[caption('الموقف'),Row(children:[Expanded(child:german(step.german,size:20,weight:FontWeight.w800)),IconButton(onPressed:()=>speak(context,step.german),icon:const Icon(Icons.volume_up_rounded,color:teal),tooltip:'استمع')]),TextButton(onPressed:()=>setState(()=>showArabic=!showArabic),child:Text(showArabic?'إخفاء المعنى':'أظهر المعنى')),if(showArabic)Text(step.arabic)])),
      const SizedBox(height:13),heading('كيف سترد؟'),const SizedBox(height:9),
      for(int i=0;i<step.options.length;i++)Padding(padding:const EdgeInsets.only(bottom:8),child:InkWell(onTap:feedback?null:()=>choose(i),borderRadius:BorderRadius.circular(18),child:glass(Row(children:[Icon(feedback&&i==step.correct?Icons.check_circle_rounded:selected==i?Icons.cancel_outlined:Icons.radio_button_unchecked,color:teal),const SizedBox(width:10),Expanded(child:german(step.options[i],size:16))]),color:feedback&&i==step.correct?mint:selected==i?const Color(0xffffe8dc):Colors.white))),
      if(feedback)...[const SizedBox(height:10),glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[LinaPortrait(size:54,mood:selected==step.correct?'success':'thinking'),const SizedBox(width:8),Expanded(child:heading('ماذا حدث؟'))]),const SizedBox(height:7),Text(run.lastConsequence,style:const TextStyle(fontWeight:FontWeight.w700)),const SizedBox(height:8),caption(step.explanation)]),color:selected==step.correct?mint:const Color(0xfff6e8de))]
    ]),bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(16),child:fullButton(run.complete?'شاهد النهاية':'تابع القصة',feedback&&!busy?advance:null))));
  }
}
