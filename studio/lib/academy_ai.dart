part of 'main.dart';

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
  String response='',status='';
  @override void dispose(){question.dispose();super.dispose();}
  Future<void> ask()async{
    final text=question.text.trim();
    if(!consent||busy||text.isEmpty||text.length>1000)return;
    setState((){busy=true;response='';status='';});
    try{
      final result=await widget.api.call('POST','/functions/v1/lina-ai',body:{'message':text,'level':widget.level,'consent':true});
      if(result is! Map||result['reply'] is! String||(result['reply'] as String).trim().isEmpty)throw const FormatException('Invalid AI response');
      if(mounted)setState(()=>response=result['reply'] as String);
    }catch(e){
      if(mounted)setState(()=>status=e is SocialFailure&&e.status==503?'لم يفعّل مالك التطبيق خدمة Lina AI بعد. يمكنك استخدام المدرس المحلي.':e is SocialFailure&&e.status==429?'بلغت حدود الاستخدام التجريبي اليوم.':'تعذرت المحادثة. تحقق من الاتصال أو عضويتك التجريبية.');
    }finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Lina AI')),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
    LinaCoach(title:'مدرسك الذكي · ${widget.level}',message:'اكتب سؤالًا عن الألمانية، أو جملة تريد تصحيحها. قد يخطئ الذكاء الاصطناعي؛ راجع الإجابة.',mood:'welcome'),
    if(widget.l!=null)GlassPanel(child:ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.school_outlined),title:const Text('المدرس المحلي المجاني'),subtitle:caption('شرح وتمارين متاحة دون إرسال بيانات أو استخدام AI السحابي'),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyTeacherPage(l:widget.l!))))),
    CheckboxListTile(value:consent,onChanged:busy?null:(v)=>setState(()=>consent=v==true),title:const Text('أوافق على إرسال السؤال ومستواي إلى مزود الذكاء الاصطناعي'),subtitle:caption('لا ترسل اسمك أو رقم هاتفك أو وثائقك أو أي بيانات خاصة.')),
    TextField(controller:question,enabled:consent&&!busy,minLines:3,maxLines:6,maxLength:1000,decoration:const InputDecoration(labelText:'اكتب سؤالك أو جملتك بالألمانية أو العربية'),onChanged:(_)=>setState((){})),
    PrismAction(label:'اسأل لينا',icon:Icons.auto_awesome_outlined,onTap:consent&&!busy&&question.text.trim().isNotEmpty?ask:null),
    if(busy)const LinearProgressIndicator(),
    if(status.isNotEmpty)Text(status),
    if(response.isNotEmpty)GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[heading('رد المدرس الذكي'),SelectableText(response),TextButton.icon(onPressed:()=>Clipboard.setData(ClipboardData(text:response)),icon:const Icon(Icons.copy),label:const Text('نسخ الرد'))])),
    caption('خمسة طلبات كحد أقصى للحساب يوميًا في الاختبار المغلق. لا توجد محادثة صوتية مباشرة أو ترجمة صور عبر هذه الخدمة بعد.'),
  ])));
}
