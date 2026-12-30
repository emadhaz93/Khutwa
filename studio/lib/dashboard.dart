part of 'main.dart';

/// A different real recorded expression each calendar day. The text and
/// translation are tied to the same bundled recording, never synthesized.
class DailyHumanPhrase extends StatefulWidget {
  const DailyHumanPhrase({super.key,required this.bank});
  final Future<HumanVoiceBank> bank;
  @override State<DailyHumanPhrase> createState()=>_DailyHumanPhraseState();
}
class _DailyHumanPhraseState extends State<DailyHumanPhrase> with WidgetsBindingObserver {
  final player=HumanReferencePlayer();
  bool busy=false;
  String error='';
  @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);}
  @override void didChangeAppLifecycleState(AppLifecycleState state){
    if(state==AppLifecycleState.paused||state==AppLifecycleState.detached){
      unawaited(player.stop().catchError((Object _){}));
    }
  }
  @override void dispose(){WidgetsBinding.instance.removeObserver(this);unawaited(player.close().catchError((Object _){}));super.dispose();}
  Future<void> play(HumanClip clip)async{
    if(busy)return;
    setState((){busy=true;error='';});
    try{await player.play(clip.file);}
    catch(_){if(mounted)setState(()=>error='تعذّر تشغيل التسجيل. حاول مرة أخرى.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>FutureBuilder<HumanVoiceBank>(
    future:widget.bank,builder:(context,snap){
      final clips=snap.data?.questions;
      if(clips==null||clips.isEmpty)return const SizedBox.shrink();
      final now=DateTime.now();
      final day=DateTime.utc(now.year,now.month,now.day).difference(DateTime.utc(2026,1,1)).inDays;
      final clip=clips[day%clips.length].clip;
      return Padding(padding:const EdgeInsets.only(top:12),child:GlassPanel(
        color:const Color(0xffe9e6fc),padding:const EdgeInsets.all(14),
        child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Row(children:[
            const Icon(Icons.graphic_eq_rounded,color:Color(0xff5947a0),size:22),
            const SizedBox(width:8),Expanded(child:heading('عبارة اليوم')),
            caption('صوت بشري'),
          ]),
          const SizedBox(height:8),
          Row(children:[
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
              german(clip.de,size:17),Text(clip.ar),
            ])),
            const SizedBox(width:8),
            IconButton.filled(tooltip:'استمع إلى عبارة اليوم',onPressed:busy?null:()=>play(clip),
              style:IconButton.styleFrom(backgroundColor:const Color(0xff5947a0),foregroundColor:Colors.white),
              icon:const Icon(Icons.play_arrow_rounded)),
          ]),
          if(error.isNotEmpty)Text(error),
        ]),
      ));
    });
}

/// Visual skill tiles grow with text; no fixed-height label clipping.
class SkillTile extends StatelessWidget {
  const SkillTile({super.key,required this.icon,required this.title,required this.detail,required this.color,required this.onTap});
  final IconData icon;
  final String title,detail;
  final Color color;
  final VoidCallback onTap;
  @override Widget build(BuildContext context)=>Material(
    color:Colors.transparent,borderRadius:BorderRadius.circular(23),child:InkWell(
      onTap:onTap,borderRadius:BorderRadius.circular(23),
      child:Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(
        gradient:LinearGradient(begin:Alignment.topRight,end:Alignment.bottomLeft,colors:auroraNight(context)?[Color.alphaBlend(color.withValues(alpha:.16),const Color(0xff263451)),const Color(0xff1c2942)]:[color,Colors.white.withValues(alpha:.92)]),
        border:Border.all(color:auroraNight(context)?const Color(0xff536583):Colors.white),borderRadius:BorderRadius.circular(23)),
        child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Row(children:[
            LinaGlyph(icon:icon,accent:color),
            const Spacer(),const Icon(Icons.chevron_left,color:muted,size:18),
          ]),
          const SizedBox(height:10),
          Text(title,style:TextStyle(fontSize:16,fontWeight:FontWeight.w800,color:auroraInk(context))),
          caption(detail),
        ]),
      ),
    ));
}
Widget skillPair(Widget a,Widget b)=>IntrinsicHeight(child:Row(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
  Expanded(child:a),const SizedBox(width:10),Expanded(child:b),
]));

/// Keep the daily overview useful even before the first completed lesson.
/// Counts describe actual completed work, not inferred language proficiency.
class LearningActivity extends StatelessWidget {
  const LearningActivity({super.key,required this.l});
  final Learning l;
  @override Widget build(BuildContext context){
    final mastered=linaAllModules.where((m)=>l.prefs.getBool(linaPassedKey(m))==true).length;
    final answered=l.attempted;
    return GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      heading('نشاطك التعليمي'),
      const SizedBox(height:10),
      _activity('التمارين الصحيحة',l.correct,answered),
      const SizedBox(height:12),
      _activity('مواقف المحادثة المكتملة',l.conversations.keys.where((id)=>scenarios.any((s)=>s.id==id)).length,scenarios.length),
      const SizedBox(height:12),
      _activity('وحدات لينا المجتازة',mastered,linaAllModules.length),
      const SizedBox(height:8),caption('هذه نتائج نشاطك داخل التطبيق، وليست تقييمًا معتمدًا لمستواك.'),
    ]));
  }
  Widget _activity(String label,int count,int total)=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    Row(children:[Expanded(child:Text(label)),caption('$count / $total')]),
    const SizedBox(height:6),progress(total==0?0:count/total),
  ]);
}
