part of 'main.dart';

class AcademyTeacherTask{
  const AcademyTeacherTask(this.level,this.title,this.rule,this.example,this.translation,this.prompt,this.options,this.answer,this.explanation);
  final String level,title,rule,example,translation,prompt,answer,explanation;
  final List<String> options;
}
const academyTeacherTasks=[
  AcademyTeacherTask('A1','الفعل في الجملة','في الجملة الخبرية يأتي الفعل المصرف في الموقع الثاني.','Heute lerne ich Deutsch.','اليوم أتعلم الألمانية.','اختر الجملة الصحيحة.',['Heute ich lerne Deutsch.','Heute lerne ich Deutsch.','Heute Deutsch ich lerne.'],'Heute lerne ich Deutsch.','Heute في الموقع الأول، ثم lerne ثم الفاعل ich.'),
  AcademyTeacherTask('A2','السبب مع weil','في الجملة التابعة مع weil يأتي الفعل المصرف في النهاية.','Ich bleibe zu Hause, weil ich krank bin.','أبقى في المنزل لأنني مريض.','أكمل: Ich lerne Deutsch, weil ...',['ich in Berlin wohne.','ich wohne in Berlin.','wohne ich in Berlin.'],'ich in Berlin wohne.','الفعل wohne في نهاية الجملة التابعة.'),
  AcademyTeacherTask('B1','التعبير عن التناقض','تربط obwohl بين أمرين متناقضين، ويأتي الفعل المصرف في نهاية الجملة التابعة.','Obwohl es regnet, gehe ich spazieren.','رغم هطول المطر، أخرج للمشي.','اختر الجملة الصحيحة.',['Obwohl ich müde bin, arbeite ich weiter.','Obwohl ich bin müde, ich arbeite weiter.','Obwohl bin ich müde, arbeite ich weiter.'],'Obwohl ich müde bin, arbeite ich weiter.','بعد الجملة التابعة يأتي الفعل arbeite قبل الفاعل ich.'),
  AcademyTeacherTask('B2','المبني للمجهول','يُبنى المجهول في المضارع باستخدام werden مع اسم المفعول.','Der Antrag wird geprüft.','يُفحص الطلب.','حوّل إلى المجهول: Man repariert das Auto.',['Das Auto wird repariert.','Das Auto hat repariert.','Das Auto repariert man wird.'],'Das Auto wird repariert.','Das Auto يصبح الفاعل النحوي، وwird مع repariert يصنعان المجهول.'),
  AcademyTeacherTask('C1','نقل الكلام','يُستخدم Konjunktiv I كثيرًا في نقل الكلام بصورة غير مباشرة.','Sie sagt, sie sei zufrieden.','تقول إنها راضية.','اختر صيغة نقل الكلام الرسمية.',['Er erklärt, er habe keine Zeit.','Er erklärt, er haben keine Zeit.','Er erklärt, er hättet keine Zeit.'],'Er erklärt, er habe keine Zeit.','habe هي صيغة Konjunktiv I مع er.'),
  AcademyTeacherTask('C2','الدقة في الاستدلال','تعبير nicht zwangsläufig ينفي ضرورة النتيجة، ولا ينفي إمكانها.','Ein Zusammenhang bedeutet nicht zwangsläufig Kausalität.','وجود ارتباط لا يعني بالضرورة وجود علاقة سببية.','ما المعنى الأدق؟',['الارتباط يستبعد السببية تمامًا.','الارتباط لا يكفي وحده لإثبات السببية.','كل ارتباط يثبت السببية.'],'الارتباط لا يكفي وحده لإثبات السببية.','nicht zwangsläufig تعني أن النتيجة ليست لازمة، لا أنها مستحيلة.'),
];
String academyTeacherId(AcademyTeacherTask task)=>task.level;
AcademyTeacherTask academyTeacherNext(Learning l,String level){
  final candidates=academyTeacherTasks.where((t)=>t.level==level);
  return candidates.firstOrNull??academyTeacherTasks.first;
}
class AcademyTeacherPage extends StatefulWidget{
  const AcademyTeacherPage({super.key,required this.l});
  final Learning l;
  @override State<AcademyTeacherPage> createState()=>_AcademyTeacherPageState();
}
class _AcademyTeacherPageState extends State<AcademyTeacherPage>{
  late AcademyTeacherTask task=academyTeacherNext(widget.l,widget.l.level);
  String? chosen;
  bool busy=false;
  String error='';
  Future<void> answer(String value)async{
    if(busy||chosen!=null)return;
    setState((){busy=true;error='';});
    try{await saveAcademyAnswer(widget.l,'teacher',academyTeacherId(task),value==task.answer);
      if(mounted)setState(()=>chosen=value);
    }catch(_){if(mounted)setState(()=>error='تعذّر حفظ الإجابة. حاول مرة أخرى.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),child:Builder(builder:(context)=>Scaffold(
    appBar:AppBar(title:const Text('معلم لينا الشخصي')),
    body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
      LinaCoach(title:'شرح وتدريب',message:'اختر مستواك. أشرح لك قاعدة مع مثال، ثم أراجع إجابتك. هذه دروس محددة مسبقًا وليست محادثة ذكاء اصطناعي.',mood:'welcome'),
      const SizedBox(height:12),
      Wrap(spacing:6,children:[for(final item in academyTeacherTasks)ChoiceChip(label:Text(item.level),selected:task==item,onSelected:busy?null:(_)=>setState((){task=item;chosen=null;error='';}))]),
      const SizedBox(height:12),
      GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        heading(task.title),Text(task.rule),const SizedBox(height:8),
        Row(children:[Expanded(child:german(task.example,size:18)),IconButton(onPressed:()=>speak(context,task.example),icon:const Icon(Icons.volume_up_outlined))]),
        Text(task.translation),const Divider(),heading(task.prompt),
        for(final option in task.options)Padding(padding:const EdgeInsets.only(top:6),child:OutlinedButton(onPressed:busy||chosen!=null?null:()=>answer(option),child:Text(option))),
        if(chosen!=null)...[const SizedBox(height:8),heading(chosen==task.answer?'أحسنت!':'راجع القاعدة'),Text(task.explanation),Text(task.answer),
          TextButton(onPressed:()=>setState(()=>chosen=null),child:const Text('أعد المحاولة'))],
        if(error.isNotEmpty)Text(error),
      ])),
      const SizedBox(height:8),caption('تدريب تمهيدي واحد لكل مستوى؛ لا يقيس إتقان المستوى.'),
    ])),
  )));
}
