part of 'main.dart';

// Local preparation for future human-led rooms. Never presents fake participants.
class ClubTopic {
  const ClubTopic(this.level,this.title,this.intro,this.prompts,this.model,this.checks);
  final String level,title,intro,model;final List<String> prompts,checks;
}
const clubTopics=[
  ClubTopic('A1','التعارف مع زميل','اسأل وأجب عن الاسم والسكن والبلد.', ['Wie heißt du?','Woher kommst du?','Wo wohnst du?','Was lernst du?'],'Hallo! Ich heiße Lina. Ich komme aus Jordanien und wohne in Amman. Ich lerne Deutsch.',['أجبت عن الاسم والبلد والسكن.','استخدمت ich مع التصريف الصحيح.','طرحت سؤالًا واحدًا على الأقل.']),
  ClubTopic('A2','تنظيم لقاء','اتفق على موعد ومكان، واقترح بديلًا عند التعارض.',['Wann hast du Zeit?','Wo wollen wir uns treffen?','Passt dir Donnerstag?','Können wir den Termin verschieben?'],'Am Mittwoch habe ich keine Zeit. Können wir uns am Donnerstag um zehn Uhr treffen?',['اقترحت وقتًا ومكانًا.','قدمت بديلًا مهذبًا.','أكدت الموعد النهائي.']),
  ClubTopic('B1','تجربة غيّرت حياتي','احكِ عن تجربة سابقة وناقش ما تعلمته.',['Was ist passiert?','Wie hast du darauf reagiert?','Was hast du daraus gelernt?','Was würdest du heute anders machen?'],'Als ich zum ersten Mal allein gereist bin, war ich nervös. Danach wurde ich selbstständiger. Heute würde ich die Reise besser planen.',['رتبت الأحداث زمنيًا.','شرحت شعورًا وسببًا.','ذكرت ما تعلمته أو بديلًا.']),
  ClubTopic('B2','العمل من المنزل','اعرض وجهتي نظر ثم توصل إلى حل وسط.',['Welche Vorteile hat Homeoffice?','Welche Nachteile sehen Sie?','Wie könnte ein Kompromiss aussehen?','Unter welchen Bedingungen wäre er sinnvoll?'],'Einerseits spart Homeoffice Zeit, andererseits kann der persönliche Austausch leiden. Ein hybrides Modell wäre unter klaren Bedingungen sinnvoll.',['قدمت حجة وحجة مضادة.','اعترفت بقيد.','اقترحت حلًا مشروطًا.']),
  ClubTopic('C1','قراءة نتائج دراسة','ميّز بين الملاحظة والاستنتاج، واقترح طريقة للتحقق.',['Was zeigen die Ergebnisse tatsächlich?','Welche Einschränkungen bestehen?','Welche weiteren Daten wären erforderlich?','Wie würden Sie die Befunde zusammenfassen?'],'Die Befunde deuten auf einen Zusammenhang hin. Eine kausale Interpretation wäre jedoch verfrüht, solange relevante Störvariablen nicht kontrolliert wurden.',['ميزت الارتباط عن السببية.','ذكرت قيدًا محددًا.','اقترحت طريقة للتحقق.']),
  ClubTopic('C2','التوسط في خلاف','لخص مصالح الطرفين وقدم صياغة تحافظ على المعنى.',['Worin besteht der eigentliche Dissens?','Welche Interessen sind vereinbar?','Welche Annahmen bleiben ungeprüft?','Wie ließe sich ein tragfähiger Kompromiss formulieren?'],'Während eine Seite auf Flexibilität besteht, legt die andere Wert auf Verlässlichkeit. Ein befristeter, überprüfbarer Versuch könnte beiden Anliegen Rechnung tragen.',['نقلت الموقفين بحياد.','فرقت بين الادعاء والدليل.','قدمت حلًا دون إخفاء القيود.'])
];

// Calendar-week counter derived from genuine stored completed lesson IDs.
// Multiple repetitions of the same lesson count at most once per week.
DateTime clubWeekStart(DateTime now)=>DateTime(now.year,now.month,now.day-(now.weekday-DateTime.monday));
Set<String> weeklyLessonIds(Learning l,{DateTime? now}){
  final today=now??DateTime.now(),start=clubWeekStart(today);
  final end=DateTime(start.year,start.month,start.day+7);
  final ids=<String>{};
  for(final entry in l.days.entries){
    final date=DateTime.tryParse(entry.key);
    if(date==null||date.isBefore(start)||!date.isBefore(end)||entry.key.compareTo(Learning.date(today))>0)continue;
    ids.addAll(entry.value.where((id)=>l.completed.containsKey(id)&&l.byId(id)!=null));
  }
  return ids;
}
class ClubsPage extends StatefulWidget{
  const ClubsPage({super.key,required this.l,required this.session});final Learning l;final CloudBackupApi session;
  @override State<ClubsPage> createState()=>_ClubsPageState();
}
class _ClubsPageState extends State<ClubsPage>{
  late String level=widget.l.level;
  Future<void> open(Widget page)async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>page));if(mounted)setState((){});}
  @override Widget build(BuildContext context){
    final count=weeklyLessonIds(widget.l).length,start=clubWeekStart(DateTime.now());
    final topic=clubTopics.firstWhere((v)=>v.level==level);
    final matches=scenarios.where((v)=>v.level==level).toList();
    return Scaffold(appBar:AppBar(title:const Text('أندية خطوة')),body:ListView(padding:const EdgeInsets.all(16),children:[
      Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(color:navy,borderRadius:BorderRadius.circular(24)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Icon(Icons.groups_rounded,color:gold,size:42),const SizedBox(height:8),const Text('تعلّم مع مجتمعك',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w800,fontSize:25)),const SizedBox(height:8),const Text('تدريب فردي للاستعداد لنادي المحادثة. الغرف البشرية غير متاحة في هذه النسخة.',style:TextStyle(color:Colors.white70))])),
      const SizedBox(height:12),glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('تحديك الأسبوعي الشخصي'),caption('الأسبوع الذي يبدأ ${Learning.date(start)} · أتقن خمسة دروس مختلفة'),const SizedBox(height:9),progress((count/5).clamp(0.0,1.0).toDouble()),const SizedBox(height:7),Text('${count.clamp(0,5)} / 5 دروس مختلفة'),if(count>=5)const Text('🏅 أنجزت تحديك الأسبوعي!'),caption('يُحسب من سجلك الفعلي، ولا توجد فرق أو ترتيب وهمي.')])),
      const SizedBox(height:12),heading('نادي المحادثة حسب المستوى'),Wrap(spacing:6,children:Learning.levels.map((v)=>ChoiceChip(label:Text(v),selected:v==level,onSelected:(_)=>setState(()=>level=v))).toList()),
      const SizedBox(height:10),glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[badge(level),heading(topic.title),caption(topic.intro),const SizedBox(height:10),fullButton('ادخل الصف التدريبي',()=>open(ClubPracticePage(topic:topic)),icon:Icons.school_outlined)])),
      const SizedBox(height:12),heading('مواقف للتدرب قبل المحادثة'),
      for(final scene in matches)Padding(padding:const EdgeInsets.only(top:8),child:glass(Row(children:[Expanded(child:Text(scene.title)),TextButton(onPressed:()=>open(DialoguePage(l:widget.l,scene:scene)),child:const Text('تدرّب'))]))),
      const SizedBox(height:12),glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('شريك التعلم'),caption('لإضافة طالب حقيقي يلزم حساب متصل وخدمة المجتمع المعتمدة. لا تتاح مكالمات أو رسائل أو مطابقة آلية الآن.'),const SizedBox(height:8),fullButton('حساب المشترك',()=>open(CloudAccountPage(l:widget.l,session:widget.session)),icon:Icons.person_add_alt_1_outlined)])),
      const SizedBox(height:10),caption('الصف الحالي تدريب فردي. التحديات الجماعية والغرف المباشرة تحتاج الخادم والمشاركين الحقيقيين.')
    ]));
  }
}
class ClubPracticePage extends StatefulWidget{
  const ClubPracticePage({super.key,required this.topic});final ClubTopic topic;
  @override State<ClubPracticePage> createState()=>_ClubPracticePageState();
}
class _ClubPracticePageState extends State<ClubPracticePage>{
  final response=TextEditingController();final checked=<int>{};
  int at=0;bool reveal=false;
  @override void dispose(){response.dispose();super.dispose();}
  @override Widget build(BuildContext context){
    final topic=widget.topic;
    return Scaffold(appBar:AppBar(title:Text('صف ${topic.level} · تدريب فردي')),body:ListView(padding:const EdgeInsets.all(18),children:[
      Row(children:[LinaPortrait(size:82),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading(topic.title),caption(topic.intro)]))]),
      const SizedBox(height:12),progress((at+1)/topic.prompts.length),caption('سؤال ${at+1} / ${topic.prompts.length}'),
      const SizedBox(height:10),glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[german(topic.prompts[at],size:21),TextButton.icon(onPressed:()=>speak(context,topic.prompts[at]),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع للسؤال'))])),
      const SizedBox(height:10),TextField(controller:response,textDirection:TextDirection.ltr,minLines:4,maxLines:8,maxLength:1000,decoration:const InputDecoration(hintText:'اكتب أفكارك هنا أو أجب بصوتك دون تسجيل',border:OutlineInputBorder())),
      const SizedBox(height:8),Row(children:[if(at>0)Expanded(child:OutlinedButton(onPressed:()=>setState(()=>at--),child:const Text('السابق'))),if(at>0)const SizedBox(width:8),Expanded(child:fullButton(at+1<topic.prompts.length?'السؤال التالي':'قارن بالنموذج',()=>setState((){if(at+1<topic.prompts.length){at++;}else{reveal=true;}})))]),
      if(reveal)...[const SizedBox(height:12),glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('نموذج ممكن للمحادثة'),german(topic.model),TextButton.icon(onPressed:()=>speak(context,topic.model),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع للنموذج'))]),color:mint),const SizedBox(height:12),heading('قيّم مشاركتك بنفسك'),for(int i=0;i<topic.checks.length;i++)CheckboxListTile(value:checked.contains(i),title:Text(topic.checks[i]),onChanged:(v)=>setState((){if(v==true){checked.add(i);}else{checked.remove(i);}})),fullButton('إنهاء التدريب',()=>Navigator.pop(context))],
      const SizedBox(height:10),caption('لا مدرس أو طالب آخر متصل هنا. الإجابات الحرة لا تحصل على درجة آلية، ولا يتم حفظ النص أو تسجيل الصوت.')
    ]));
  }
}
