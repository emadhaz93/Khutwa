part of 'main.dart';

const linaAiNoteKey='studio.lina.ai.note.v1';
(String,String)? linaAiNote(Learning l){
  try{
    final raw=jsonDecode(l.prefs.getString(linaAiNoteKey)??'null');
    if(raw is Map&&raw['question'] is String&&raw['reply'] is String){
      final q=raw['question'] as String,r=raw['reply'] as String;
      if(q.isNotEmpty&&q.length<=1000&&r.isNotEmpty&&r.length<=16000)return(q,r);
    }
  }catch(_){}
  return null;
}
Future<void> saveLinaAiNote(Learning l,String question,String reply)async{
  final q=question.trim(),r=reply.trim();
  if(q.isEmpty||q.length>1000||r.isEmpty||r.length>16000)throw ArgumentError('Invalid note');
  if(!await l.prefs.setString(linaAiNoteKey,jsonEncode({'question':q,'reply':r})))throw StateError('Save failed');
}
class AcademyAiPage extends StatefulWidget{
  const AcademyAiPage({super.key,required this.api,required this.level,this.l});
  final LinaSocialClient api;
  final String level;
  final Learning? l;
  @override State<AcademyAiPage> createState()=>_AcademyAiPageState();
}
class _AcademyAiPageState extends State<AcademyAiPage>{
  final question=TextEditingController();
  bool consent=false,busy=false;
  String response='',status='',answeredQuestion='';
  bool noteBusy=false;
  Future<void> keepNote()async{
    final l=widget.l;if(l==null||noteBusy||busy||response.isEmpty)return;
    setState(()=>noteBusy=true);
    try{await saveLinaAiNote(l,answeredQuestion,response);if(mounted)setState(()=>status='تم حفظ الملاحظة على الجهاز.');}
    catch(_){if(mounted)setState(()=>status='تعذّر حفظ الملاحظة.');}
    finally{if(mounted)setState(()=>noteBusy=false);}
  }
  Future<void> deleteNote()async{
    final l=widget.l;if(l==null||noteBusy||busy)return;
    setState(()=>noteBusy=true);
    try{if(!await l.prefs.remove(linaAiNoteKey))throw StateError('Delete failed');if(mounted)setState(()=>status='تم حذف الملاحظة المحلية.');}
    catch(_){if(mounted)setState(()=>status='تعذّر حذف الملاحظة.');}
    finally{if(mounted)setState(()=>noteBusy=false);}
  }
  @override void dispose(){question.dispose();super.dispose();}
  Future<void> ask()async{
    final text=question.text.trim();
    if(!consent||busy||text.isEmpty||text.length>1000)return;
    setState((){busy=true;response='';status='';});
    try{
      final result=await widget.api.call('POST','/functions/v1/lina-ai',body:{'message':text,'level':widget.level,'consent':true});
      if(result is! Map||result['reply'] is! String||(result['reply'] as String).trim().isEmpty)throw const FormatException('Invalid AI response');
      if(mounted)setState((){response=result['reply'] as String;answeredQuestion=text;});
    }catch(e){
      if(mounted)setState(()=>status=e is SocialFailure&&e.status==503?'لم يفعّل مالك التطبيق خدمة Lina AI بعد. يمكنك استخدام المدرس المحلي.':e is SocialFailure&&e.status==429?'بلغت حدود الاستخدام التجريبي اليوم.':'تعذرت المحادثة. تحقق من الاتصال أو عضويتك التجريبية.');
    }finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Lina AI')),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
    LinaCoach(title:'مدرسك الذكي · ${widget.level}',message:'اكتب سؤالًا عن الألمانية، أو جملة تريد تصحيحها. قد يخطئ الذكاء الاصطناعي؛ راجع الإجابة.',mood:'welcome'),
    if(widget.l!=null)GlassPanel(child:ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.school_outlined),title:const Text('المدرس المحلي المجاني'),subtitle:caption('شرح وتمارين متاحة دون إرسال بيانات أو استخدام AI السحابي'),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyTeacherPage(l:widget.l!))))),
    CheckboxListTile(value:consent,onChanged:busy?null:(v)=>setState(()=>consent=v==true),title:const Text('أوافق على إرسال السؤال ومستواي إلى مزود الذكاء الاصطناعي'),subtitle:caption('لا ترسل اسمك أو رقم هاتفك أو وثائقك أو أي بيانات خاصة.')),
    Wrap(spacing:6,runSpacing:4,children:[
      for(final prompt in ['صحّح جملتي واشرح الخطأ: ','اشرح قاعدة بالأمثلة: ','درّبني على موقف يومي بمستواي: '])
        ActionChip(label:Text(prompt.trim()),onPressed:!consent||busy?null:(){question.text=prompt;question.selection=TextSelection.collapsed(offset:question.text.length);setState((){});}),
    ]),
    TextField(controller:question,enabled:consent&&!busy,minLines:3,maxLines:6,maxLength:1000,decoration:const InputDecoration(labelText:'اكتب سؤالك أو جملتك بالألمانية أو العربية'),onChanged:(_)=>setState((){})),
    PrismAction(label:'اسأل لينا',icon:Icons.auto_awesome_outlined,onTap:consent&&!busy&&question.text.trim().isNotEmpty?ask:null),
    if(busy)const LinearProgressIndicator(),
    if(status.isNotEmpty)Text(status),
    if(response.isNotEmpty)GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[heading('رد المدرس الذكي'),SelectableText(response),TextButton.icon(onPressed:()=>Clipboard.setData(ClipboardData(text:response)),icon:const Icon(Icons.copy),label:const Text('نسخ الرد'))])),
    if(response.isNotEmpty&&widget.l!=null)TextButton.icon(onPressed:busy||noteBusy||response.length>16000?null:keepNote,icon:const Icon(Icons.bookmark_add_outlined),label:const Text('احفظ الرد كملاحظة على هذا الجهاز')),
    if(widget.l!=null&&linaAiNote(widget.l!)!=null)GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      heading('ملاحظتي المحفوظة'),caption('ملاحظة واحدة فقط؛ الحفظ مجددًا يستبدلها. لا تُرسل تلقائيًا إلى الخادم.'),
      SelectableText(linaAiNote(widget.l!)!.$1),const Divider(),SelectableText(linaAiNote(widget.l!)!.$2),
      TextButton.icon(onPressed:busy||noteBusy?null:deleteNote,icon:const Icon(Icons.delete_outline),label:const Text('حذف الملاحظة')),
    ])),
    caption('خمسة طلبات كحد أقصى للحساب يوميًا في الاختبار المغلق. لا توجد محادثة صوتية مباشرة أو ترجمة صور عبر هذه الخدمة بعد.'),
  ])));
}
