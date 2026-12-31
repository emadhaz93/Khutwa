part of 'main.dart';

// Deliberately exclude names, diaries, free-form answers, drafts, chat, audio,
// session credentials, device preferences and any unknown data.
Map<String,dynamic> linaCloudSnapshot(Learning l)=>{
  'format':'khutwa-progress','version':2,'data':{
    'completed':{for(final e in l.completed.entries)if(l.byId(e.key)!=null)e.key:e.value},
    'days':{for(final e in l.days.entries)e.key:e.value.where((id)=>l.byId(id)!=null).toList()},
    'reviews':{for(final e in l.scheduled)e.key:e.toJson()},
    'challenges':l.challenges,
    'attempted':l.attempted,'correct':l.correct,
  }
};
class LinaCloudMerge{
  const LinaCloudMerge(this.completed,this.days,this.reviews,this.challenges,this.attempted,this.correct);
  final Map<String,int> completed,challenges;
  final Map<String,Set<String>> days;
  final Map<String,DueItem> reviews;
  final int attempted,correct;
  static LinaCloudMerge parse(Learning l,dynamic raw){
    if(raw is! Map||raw['format']!='khutwa-progress'||raw['version']!=2||raw['data'] is! Map)throw const FormatException('Unsupported backup');
    final d=raw['data'] as Map;
    Map map(String k){final v=d[k];if(v is! Map)throw const FormatException('Invalid backup field');return v;}
    final c=Map<String,int>.of(l.completed),ds=l.days.map((k,v)=>MapEntry(k,Set<String>.of(v))),rs=Map<String,DueItem>.of(l.reviews),cs=Map<String,int>.of(l.challenges);
    for(final e in map('completed').entries){
      final u=l.byId(e.key.toString()),v=e.value;
      if(u!=null&&v is int&&v>=u.threshold&&v<=u.steps.length)c[u.id]=math.max(c[u.id]??0,v);
    }
    for(final e in map('days').entries){
      final date=e.key.toString(),v=e.value;
      if(!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(date)||DateTime.tryParse(date)==null||v is! List)continue;
      (ds[date]??=<String>{}).addAll(v.whereType<String>().where(c.containsKey));
    }
    for(final e in map('reviews').entries){
      final v=e.value;if(v is! Map)continue;
      final unit=v['unit'],index=v['index'],stage=v['stage'],due=v['due'];
      if(unit is! String||index is! int||stage is! int||due is! String||stage<0||stage>4||index<0||index>=(l.byId(unit)?.steps.length??0)||DateTime.tryParse(due)==null||!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(due))continue;
      final item=DueItem(unit,index,stage,due);
      final old=rs[item.key];
      if(old==null||item.due.compareTo(old.due)<0)rs[item.key]=item;
    }
    for(final e in map('challenges').entries){
      final k=e.key.toString(),v=e.value;
      if(RegExp(r'^\d{4}-\d{2}-\d{2}:([ABC][12])$').hasMatch(k)&&v is int&&v>=0&&v<=5)cs[k]=math.max(cs[k]??0,v);
    }
    final a=d['attempted'],r=d['correct'];
    if(a is! int||r is! int||a<0||r<0||r>a||a>1000000000)throw const FormatException('Invalid totals');
    final attempts=math.max(l.attempted,a),correct=math.min(attempts,math.max(l.correct,r));
    return LinaCloudMerge(c,ds,rs,cs,attempts,correct);
  }
  Future<void> apply(Learning l)async{
    final oldCompleted=Map<String,int>.of(l.completed),oldDays=l.days.map((k,v)=>MapEntry(k,Set<String>.of(v))),oldReviews=Map<String,DueItem>.of(l.reviews),oldChallenges=Map<String,int>.of(l.challenges),oldAttempted=l.attempted,oldCorrect=l.correct;
    void put(Map<String,int> c,Map<String,Set<String>> d,Map<String,DueItem> r,Map<String,int> ch,int a,int b){
      l.completed..clear()..addAll(c);l.days..clear()..addAll(d);l.reviews..clear()..addAll(r);l.challenges..clear()..addAll(ch);l.attempted=a;l.correct=b;
    }
    put(completed,days,reviews,challenges,attempted,correct);
    try{await l.save();}catch(_){put(oldCompleted,oldDays,oldReviews,oldChallenges,oldAttempted,oldCorrect);rethrow;}
  }
}
class AcademyCloudPage extends StatefulWidget{
  const AcademyCloudPage({super.key,required this.l,required this.api});
  final Learning l;final LinaSocialClient api;
  @override State<AcademyCloudPage> createState()=>_AcademyCloudPageState();
}
class _AcademyCloudPageState extends State<AcademyCloudPage>{
  SocialRow? remote;bool busy=false,loaded=false;String message='';
  @override void initState(){super.initState();unawaited(run(refresh));}
  Future<void> run(Future<void> Function() action)async{
    if(busy)return;setState(()=>busy=true);
    try{await action();}catch(_){if(mounted)setState((){loaded=false;message='تعذرت العملية أو تغيرت النسخة على جهاز آخر. حدّث النسخة ثم حاول مجددًا.';});}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> refresh()async{final data=await widget.api.backup();if(mounted)setState((){remote=data;loaded=true;});}
  Future<bool> confirm(String title,String body)async=>await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:Text(title),content:Text(body),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('إلغاء')),TextButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('متابعة'))]))??false;
  Future<void> upload()async{
    if(!await confirm('حفظ نسخة تقدم؟','سيتم رفع نتائج الدروس والمراجعة والتحديات فقط. إذا وُجدت نسخة سابقة سنحافظ على نتائجها بدمجها مع نتائج هذا الجهاز.'))return;
    if(!mounted)return;
    await run(()async{
      final existing=remote;
      if(existing!=null)await LinaCloudMerge.parse(widget.l,existing['snapshot']).apply(widget.l);
      await widget.api.saveBackup((existing?['revision'] as int?)??0,linaCloudSnapshot(widget.l));
      await refresh();if(mounted)setState(()=>message='تم حفظ النسخة على الخادم.');
    });
  }
  Future<void> restore()async{
    final existing=remote;if(existing==null)return;
    if(!await confirm('استعادة التقدم؟','ستُدمج نتائج النسخة السحابية مع نتائج الجهاز، دون حذف تقدمك الحالي.'))return;
    if(mounted)await run(()async{await LinaCloudMerge.parse(widget.l,existing['snapshot']).apply(widget.l);if(mounted)setState(()=>message='تم دمج نتائج التعلم وحفظها على الجهاز.');});
  }
  Future<void> delete()async{
    final existing=remote;if(existing==null)return;
    if(!await confirm('حذف النسخة السحابية؟','لن تُحذف نتائج جهازك. ستُحذف النسخة الموجودة على الخادم.'))return;
    if(mounted)await run(()async{await widget.api.deleteBackup(existing['revision'] as int);await refresh();if(mounted)setState(()=>message='تم حذف النسخة السحابية.');});
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Lina Cloud')),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
    LinaCoach(title:'حفظ التقدم',message:'نسخ احتياطي يدوي للدروس والمراجعة والتحديات. لا تُرفع اليوميات أو التسجيلات أو المحادثات أو نصوص الإجابات.',mood:'welcome'),
    GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      heading('على هذا الجهاز'),Text('${widget.l.lessonCount} درسًا مكتملًا'),
      const SizedBox(height:8),heading('على الخادم'),
      Text(!loaded?'غير متحقق':remote==null?'لا توجد نسخة':'نسخة رقم ${remote!['revision']} · ${remote!['updated_at']}'),
      PrismAction(label:'احفظ التقدم',icon:Icons.cloud_upload_outlined,onTap:busy||!loaded?null:upload),
      PrismAction(label:'استعد التقدم',icon:Icons.cloud_download_outlined,onTap:busy||!loaded||remote==null?null:restore),
      TextButton(onPressed:busy||!loaded||remote==null?null:delete,child:const Text('حذف النسخة السحابية')),
      TextButton(onPressed:busy?null:()=>run(refresh),child:const Text('تحقق من النسخة')),
      if(busy)const LinearProgressIndicator(),if(message.isNotEmpty)Text(message),
    ])),
    caption('ليس مزامنة تلقائية لكل بيانات التطبيق. لا تتشارك الحسابات أو ترفع تقدم جهاز شخص آخر.'),
  ])));
}
