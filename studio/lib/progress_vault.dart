part of 'main.dart';

class ProgressVault extends StatefulWidget{
  const ProgressVault({super.key,required this.l});final Learning l;
  @override State<ProgressVault> createState()=>_ProgressVaultState();
}
class _ProgressVaultState extends State<ProgressVault>{
  final code=TextEditingController();bool busy=false;
  @override void dispose(){code.dispose();super.dispose();}
  void notice(String message){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(message)));}
  Future<void> copy()async{
    try{await Clipboard.setData(ClipboardData(text:widget.l.exportProgress()));notice('تم نسخ رمز تقدمك. احفظه في مكان خاص.');}catch(_){notice('تعذر النسخ.');}
  }
  Future<void> paste()async{
    final data=await Clipboard.getData(Clipboard.kTextPlain);
    if(mounted&&data?.text!=null)code.text=data!.text!;
  }
  Future<void> restore()async{
    if(busy)return;
    final raw=code.text.trim();
    late final Learning candidate;
    try{candidate=widget.l.inspectProgress(raw);}catch(_){notice('رمز غير صالح أو من إصدار غير متوافق. لم تتغير بياناتك.');return;}
    final confirmed=await showDialog<bool>(context:context,builder:(context)=>AlertDialog(title:const Text('استعادة نسخة التقدم؟'),content:Text('الملف: ${candidate.name.isEmpty?'متعلم خطوة':candidate.name}\nالمستوى: ${candidate.level}\nالدروس المكتملة: ${candidate.completed.length}\n\nسيتم استبدال تقدم هذا الجهاز ومفضلته وبيانات المهارات إذا كانت موجودة في الرمز. انسخ تقدّمك الحالي أولًا إذا أردت الاحتفاظ به.'),actions:[TextButton(onPressed:()=>Navigator.pop(context,false),child:const Text('إلغاء')),FilledButton(onPressed:()=>Navigator.pop(context,true),child:const Text('استعادة'))]));
    if(confirmed!=true||!mounted)return;
    setState(()=>busy=true);
    try{await widget.l.restoreProgress(raw);if(mounted){code.clear();notice('تمت استعادة التقدم.');Navigator.pop(context,true);}}
    catch(_){notice('تعذرت الاستعادة. لم يتم اعتماد التقدم الجديد.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('حماية تقدمي')),body:ListView(padding:const EdgeInsets.all(16),children:[
    Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(borderRadius:BorderRadius.circular(24),gradient:const LinearGradient(colors:[navy,deepTeal])),child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(Icons.shield_outlined,color:gold,size:36),SizedBox(height:8),Text('تعلّمك معك',style:TextStyle(fontSize:25,fontWeight:FontWeight.w800,color:Colors.white)),Text('احتفظ بنسخة خاصة من تقدمك قبل تحديث التطبيق أو تغيير الهاتف.',style:TextStyle(color:Colors.white70))])),
    const SizedBox(height:12),glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('نسخة احتياطية'),caption('تشمل ملفك والدروس والمراجعات والمفضلة ونتائج القراءة والقصص والامتحانات ومسودات الكتابة والدروس.'),const SizedBox(height:10),fullButton('نسخ رمز التقدم',busy?null:copy,icon:Icons.copy_rounded)])),
    const SizedBox(height:12),glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('استعادة التقدم'),caption('ألصق رمزًا سبق تصديره من إصدار متوافق من خطوة.'),const SizedBox(height:10),TextField(controller:code,enabled:!busy,textDirection:TextDirection.ltr,minLines:3,maxLines:5,decoration:InputDecoration(hintText:'Khutwa progress code',border:OutlineInputBorder(borderRadius:BorderRadius.circular(12)))),TextButton.icon(onPressed:busy?null:paste,icon:const Icon(Icons.content_paste_rounded),label:const Text('لصق الرمز')),fullButton('فحص واستعادة',busy?null:restore,icon:Icons.restore_rounded)])),
    const SizedBox(height:12),caption('الرمز غير مشفر ويتضمن اسمك ونشاطك. احتفظ به في مكان خاص، ولا تشاركه مع الآخرين. لا توجد مزامنة سحابية أو نقل تلقائي من الإصدارات القديمة.')
  ]));
}
