part of 'main.dart';

class LinaCameraWord{
  const LinaCameraWord(this.german,this.arabic);
  final String german,arabic;
}
const linaOcrChannel=MethodChannel('khutwa/ocr');
const linaOcrTimeout=Duration(seconds:30);
Future<String> linaReadImage(String path)async=>(await linaOcrChannel.invokeMethod<String>('recognize',{'path':path}).timeout(linaOcrTimeout))??'';
Future<String> linaReadSample()async=>(await linaOcrChannel.invokeMethod<String>('sample').timeout(linaOcrTimeout))??'';
String linaCameraNormalize(String text)=>text.toLowerCase().replaceAll(RegExp(r'[^a-zäöüß0-9]+'),' ').trim();
List<LinaCameraWord> linaCameraMatches(Learning l,String text){
  final normalized=' ${linaCameraNormalize(text)} ';
  final found=<LinaCameraWord>[],seen=<String>{};
  for(final unit in l.units){
    for(final row in unit.words){
      if(row.length<2)continue;
      final term=linaCameraNormalize(row[0]),bare=term.replaceFirst(RegExp(r'^(der|die|das|ein|eine) '),'');
      if(term.isEmpty||bare.length<2||!seen.add(term))continue;
      if(normalized.contains(' $term ')||normalized.contains(' $bare '))found.add(LinaCameraWord(row[0],row[1]));
      if(found.length>=40)return found;
    }
  }
  return found;
}
String linaCameraCardId(LinaCameraWord w)=>'academy:camera:${base64Url.encode(utf8.encode(linaCameraNormalize(w.german)))}';
bool linaCameraSaved(Learning l,LinaCameraWord w)=>l.allWords.any((c)=>linaCameraNormalize(c.german)==linaCameraNormalize(w.german)&&c.arabic.trim()==w.arabic.trim());
Future<bool> saveLinaCameraWord(Learning l,LinaCameraWord w)async{
  if(w.german.trim().isEmpty||w.arabic.trim().isEmpty||linaCameraSaved(l,w))return false;
  final key=linaCameraCardId(w);
  if(l.replyCards.containsKey(key))return false;
  l.replyCards[key]=[w.german,w.arabic];
  try{await l.save();return true;}catch(_){l.replyCards.remove(key);rethrow;}
}
class AcademyCameraPage extends StatefulWidget{
  const AcademyCameraPage({super.key,required this.l});
  final Learning l;
  @override State<AcademyCameraPage> createState()=>_AcademyCameraPageState();
}
class _AcademyCameraPageState extends State<AcademyCameraPage>{
  final picker=ImagePicker(),controller=TextEditingController();
  bool busy=false;String status='';
  List<LinaCameraWord> matches=[];
  @override void dispose(){controller.dispose();super.dispose();}
  bool savingWord=false;
  Future<void> saveWord(LinaCameraWord word)async{
    if(savingWord||busy)return;
    setState(()=>savingWord=true);
    try{
      final added=await saveLinaCameraWord(widget.l,word);
      if(mounted)setState(()=>status=added?'تم حفظ الكلمة في بطاقات المراجعة.':'الكلمة موجودة في بطاقاتك بالفعل.');
    }catch(_){if(mounted)setState(()=>status='تعذّر حفظ الكلمة. حاول مرة أخرى.');}
    finally{if(mounted)setState(()=>savingWord=false);}
  }
  void findWords(){setState((){matches=linaCameraMatches(widget.l,controller.text);status='';});}
  void showResult(String text){
    if(!mounted)return;
    final value=String.fromCharCodes(text.runes.take(5000));
    controller.text=value;
    setState((){matches=linaCameraMatches(widget.l,value);status=value.trim().isEmpty?'لم يتم العثور على نص واضح. جرّب صورة أقرب وإضاءة أفضل.':'تم استخراج النص. راجعه وعدّل أي خطأ قبل التدريب.';});
  }
  Future<void> sample()async{
    if(busy)return;
    setState((){busy=true;status='';});
    try{showResult(await linaReadSample());}
    on TimeoutException{if(mounted)setState(()=>status='استغرقت قراءة الصورة وقتًا طويلًا. يمكنك كتابة النص يدويًا.');}
    catch(_){if(mounted)setState(()=>status='تعذر قراءة المثال. حاول مجددًا.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> scan(ImageSource source)async{
    if(busy)return;
    setState((){busy=true;status='';});
    XFile? photo;
    try{
      photo=await picker.pickImage(source:source,maxWidth:2200,maxHeight:2200,imageQuality:95,requestFullMetadata:false);
      if(photo==null)return;
      showResult(await linaReadImage(photo.path));
    }on TimeoutException{if(mounted)setState(()=>status='استغرقت قراءة الصورة وقتًا طويلًا. يمكنك كتابة النص يدويًا.');}
    catch(_){if(mounted)setState(()=>status='تعذر قراءة الصورة. يمكنك اختيار صورة أخرى أو كتابة النص بنفسك.');}
    finally{
      // A camera capture is an app-cache file. Never remove a gallery original.
      if(source==ImageSource.camera&&photo!=null){try{await File(photo.path).delete();}catch(_){}}
      if(mounted)setState(()=>busy=false);
    }
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Lina Camera')),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
    LinaCoach(title:'اكتشف الألمانية حولك',message:'التقط صورة للافتة أو قائمة أو نص ألماني. نستخرج الحروف اللاتينية على الهاتف، ونبحث عن كلمات موجودة في منهج لينا.',mood:'welcome'),
    const SizedBox(height:12),
    PrismAction(label:'التقط صورة',icon:Icons.camera_alt_outlined,onTap:busy?null:()=>scan(ImageSource.camera)),
    PrismAction(label:'اختر صورة من الهاتف',icon:Icons.photo_library_outlined,onTap:busy?null:()=>scan(ImageSource.gallery)),
    PrismAction(label:'جرّب صورة تعليمية جاهزة',icon:Icons.image_outlined,onTap:busy?null:sample),
    if(busy)const LinearProgressIndicator(),
    if(status.isNotEmpty)Text(status),
    const SizedBox(height:10),
    TextField(controller:controller,enabled:!busy,maxLength:5000,minLines:3,maxLines:7,textDirection:TextDirection.ltr,decoration:const InputDecoration(labelText:'النص المستخرج أو المكتوب'),onChanged:(_)=>findWords()),
    TextButton(onPressed:busy?null:()=>setState((){controller.clear();matches=[];status='';}),child:const Text('امحُ النص')),
    heading('كلمات من المنهج · ${matches.length}'),
    if(matches.isEmpty)caption('ستظهر الكلمات التي تعرف عليها قاموس المنهج هنا.'),
    if(matches.isNotEmpty)caption('احفظ الكلمات التي تحتاجها فقط؛ لا يتغير موعد مراجعة البطاقات الموجودة.'),
    for(final w in matches)Padding(padding:const EdgeInsets.only(bottom:8),child:GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      ListTile(contentPadding:EdgeInsets.zero,title:german(w.german,size:20),subtitle:Text(w.arabic),trailing:IconButton(tooltip:'اسمع الكلمة',onPressed:()=>speak(context,w.german),icon:const Icon(Icons.volume_up_outlined))),
      TextButton.icon(onPressed:busy||savingWord||linaCameraSaved(widget.l,w)?null:()=>saveWord(w),icon:Icon(linaCameraSaved(widget.l,w)?Icons.bookmark:Icons.bookmark_outline),label:Text(linaCameraSaved(widget.l,w)?'محفوظ للمراجعة':'احفظ للمراجعة')),
    ]))),
    caption('قراءة النص ليست ترجمة كاملة للصورة ولا تعرّفًا على الأشياء. الصور لا تُرفع إلى الخادم؛ قد تبقى نسخة مؤقتة في ذاكرة الجهاز. لا تستخدم صور وثائق حساسة.'),
  ])));
}
