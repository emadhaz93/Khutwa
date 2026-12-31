part of 'main.dart';

class LinaOnlineRound{
  const LinaOnlineRound(this.week,this.level,this.score,this.questions);
  final String week,level;
  final int? score;
  final List<SocialRow> questions;
  factory LinaOnlineRound.parse(dynamic value){
    if(value is! Map||value['week'] is! String||!Learning.levels.contains(value['level'])||value['questions'] is! List)throw const FormatException('Invalid cup');
    final score=value['score'];
    if(score!=null&&(score is! int||score<0||score>3))throw const FormatException('Invalid score');
    final qs=socialRows(value['questions']);
    if(qs.length!=(score==null?3:0))throw const FormatException('Invalid questions');
    for(final e in qs.indexed){
      final q=e.$2,opts=q['options'];
      if(q['position']!=e.$1+1||q['prompt'] is! String||opts is! List||opts.length!=3||opts.any((v)=>v is! String)||q.containsKey('answer'))throw const FormatException('Invalid question');
    }
    return LinaOnlineRound(value['week'] as String,value['level'] as String,score as int?,qs);
  }
}
class AcademyOnlineCup extends StatefulWidget{
  const AcademyOnlineCup({super.key,required this.api});
  final LinaSocialClient api;
  @override State<AcademyOnlineCup> createState()=>_AcademyOnlineCupState();
}
class _AcademyOnlineCupState extends State<AcademyOnlineCup>{
  LinaOnlineRound? round;
  List<SocialRow> board=[];
  final picks=<int,int>{};
  bool busy=false,loaded=false,confirming=false;
  String status='';
  @override void initState(){super.initState();unawaited(run(load));}
  Future<void> run(Future<void> Function() action)async{
    if(busy)return;setState((){busy=true;status='';});
    try{await action();}catch(e){if(mounted)setState((){loaded=false;status='تعذّرت العملية. تحقق من الاتصال وحدّث البطولة.';});}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> load()async{
    final next=LinaOnlineRound.parse(await widget.api.rpc('lina_cup_round',{}));
    final rows=socialRows(await widget.api.rpc('lina_cup_board',{}));
    if(mounted)setState((){if(round?.week!=next.week||round?.level!=next.level||next.score!=null)picks.clear();round=next;board=rows;loaded=true;});
  }
  Future<void> submit()async{
    final r=round;if(r==null||picks.length!=3||r.score!=null||busy||!loaded||confirming)return;
    final choices=[for(int i=0;i<3;i++)picks[i]!];
    setState(()=>confirming=true);
    final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('أرسل إجاباتك النهائية؟'),content:const Text('المحاولة واحدة في الأسبوع. يحسب الخادم النتيجة وتظهر باسم المستخدم للمشاركين المسموح لهم.'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('إلغاء')),TextButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('إرسال'))]))??false;
    if(!mounted)return;
    setState(()=>confirming=false);
    if(yes&&loaded&&round==r)await run(()async{
      await widget.api.rpc('lina_cup_submit',{'expected_week':r.week,'expected_level':r.level,'choices':choices});
      await load();
      if(mounted)setState(()=>status='تم تسجيل النتيجة على الخادم.');
    });
  }
  @override Widget build(BuildContext context){
    final r=round;
    return Scaffold(appBar:AppBar(title:const Text('Lina Online Cup'),actions:[IconButton(tooltip:'تحديث البطولة',onPressed:busy||confirming?null:()=>run(load),icon:const Icon(Icons.refresh))]),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
      LinaCoach(title:'البطولة الأسبوعية التجريبية',message:'ثلاثة أسئلة لمستواك. محاولة واحدة لكل أسبوع بتوقيت UTC. لا توجد جوائز مالية، والأسئلة الحالية ثابتة خلال الاختبار المغلق.',mood:'welcome'),
      if(r!=null)...[
        heading('${r.level} · ${r.week}'),
        if(r.score!=null)GlassPanel(child:Column(children:[const Icon(Icons.emoji_events_outlined,size:42),heading('${r.score}/3'),caption('نتيجة محفوظة من الخادم')])),
        if(r.score==null&&loaded)...[
          for(final e in r.questions.indexed)GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            german('${e.$2['prompt']}',size:20),
            for(final o in (e.$2['options'] as List).indexed)RadioListTile<int>(value:o.$1,groupValue:picks[e.$1],onChanged:busy?null:(v){if(v!=null)setState(()=>picks[e.$1]=v);},title:german('${o.$2}',size:18)),
          ])),
          PrismAction(label:'إرسال الإجابات',icon:Icons.send,onTap:busy||confirming||picks.length!=3?null:submit),
        ],
        heading('نتائج المشاركين في مستواك'),
        if(!loaded)caption('الترتيب غير محدّث. أعد الاتصال لعرض النتائج.')
        else if(board.isEmpty)caption('لا توجد نتائج حتى الآن.'),
        if(loaded)for(final e in board.indexed)ListTile(leading:CircleAvatar(child:Text('${e.$1+1}')),title:Text('@${e.$2['username']}'),subtitle:e.$2['mine']==true?const Text('نتيجتك'):null,trailing:Text('${e.$2['score']}/3')),
      ],
      if(busy)const LinearProgressIndicator(),
      if(status.isNotEmpty)Text(status),
      if(!loaded)TextButton(onPressed:busy||confirming?null:()=>run(load),child:const Text('أعد المحاولة')),
      caption('النتيجة يحسبها الخادم، لكن هذه مسابقة قصيرة غير مراقبة، وليست اختبارًا معتمدًا أو بطولة مباشرة بين لاعبين.'),
    ])));
  }
}
