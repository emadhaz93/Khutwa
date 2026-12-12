part of 'main.dart';

// Closed pilot, text only. No attachments, links preview, presence, or recording.
class PartnerChatPage extends StatefulWidget{
 const PartnerChatPage({super.key,required this.api,required this.threadId,required this.username});
 final CloudBackupApi api;final int threadId;final String username;
 @override State<PartnerChatPage> createState()=>_PartnerChatPageState();
}
class _PartnerChatPageState extends State<PartnerChatPage> with WidgetsBindingObserver{
 final controller=TextEditingController();
 List<Map<String,dynamic>> rows=[];
 bool busy=false,ready=false,allowed=false,older=true,foreground=true;
 int generation=0;
 late final poll=ConversationPoll(refresh:refresh,visible:()=>mounted&&foreground&&allowed&&!busy&&(ModalRoute.of(context)?.isCurrent??false));
 String status='لم يتم تحميل المحادثة بعد.';
 @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);WidgetsBinding.instance.addPostFrameCallback((_){if(mounted)refresh();});}
 @override void didChangeAppLifecycleState(AppLifecycleState state){
  foreground=state==AppLifecycleState.resumed;
  if(!foreground){generation++;poll.setEnabled(false);if(mounted)setState((){rows=[];allowed=false;ready=false;status='أعد التحقق من المحادثة.';});}
  else if(mounted&&!busy&&(ModalRoute.of(context)?.isCurrent??false)){refresh();}
 }
 @override void dispose(){generation++;poll.dispose();WidgetsBinding.instance.removeObserver(this);controller.dispose();super.dispose();}
 Future<void> operation(Future<void> Function() task)async{
  if(busy||!foreground)return;
  setState(()=>busy=true);
  try{await task();}
  catch(_){if(mounted)setState((){rows=[];allowed=false;ready=true;status='تعذر الوصول إلى المحادثة. تحقق من الاتصال والإذن، ثم أعد التحميل.';});}
  finally{if(mounted){setState(()=>busy=false);poll.setEnabled(allowed&&foreground);}}
 }
 Future<void> refresh()=>operation(()async{
  final token=generation;
  final access=await widget.api.canChat(widget.threadId);
  final items=access?await widget.api.messages(widget.threadId):<Map<String,dynamic>>[];
  if(!mounted||!foreground||token!=generation)return;
  setState((){allowed=access;ready=true;rows=items;older=items.length==50;status=access?'':'المحادثة غير متاحة لهذا الحساب في التجربة المغلقة.';});
 });
 Future<void> loadOlder()=>operation(()async{
  if(!allowed||rows.isEmpty)return;
  final token=generation;
  final page=await widget.api.messages(widget.threadId,before:rows.last['message_id'] as int);
  if(mounted&&foreground&&token==generation)setState((){final existing=rows.map((r)=>r['message_id']).toSet();rows.addAll(page.where((r)=>existing.add(r['message_id'])));older=page.length==50;});
 });
 Future<void> send()=>operation(()async{
  if(!allowed)return;
  final value=controller.text.trim();
  if(value.isEmpty||value.runes.length>1000)return;
  final token=generation;
  await widget.api.sendMessage(widget.threadId,value);
  if(!mounted)return;
  controller.clear();
  final data=await widget.api.messages(widget.threadId);
  if(mounted&&foreground&&token==generation)setState((){rows=data;older=data.length==50;status='';});
 });
 Future<void> block()async{
  final yes=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('حظر الشريك؟'),content:const Text('سيُمنع الوصول للمحادثة والرسائل بين الحسابين.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('إلغاء')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('حظر'))]));
  if(yes!=true||!mounted)return;
  await operation(()async{await widget.api.block(widget.threadId);if(mounted){controller.clear();setState((){rows=[];allowed=false;status='تم الحظر.';});Navigator.pop(context);}});
 }
 Future<void> report(int id)async{
  final reason=await showDialog<String>(context:context,builder:(c)=>SimpleDialog(title:const Text('إبلاغ عن الرسالة'),children:[for(final item in [('harassment','مضايقة'),('spam','رسائل مزعجة'),('unsafe_contact','تواصل غير آمن'),('other','سبب آخر')])SimpleDialogOption(onPressed:()=>Navigator.pop(c,item.$1),child:Text(item.$2))]));
  if(reason==null||!mounted)return;
  await operation(()async{await widget.api.reportMessage(widget.threadId,id,reason);if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تم حفظ البلاغ للمراجعة.')));});
 }
 @override Widget build(BuildContext context)=>Scaffold(
  appBar:AppBar(title:Text('@${widget.username}',textDirection:TextDirection.ltr),actions:[IconButton(tooltip:'تحديث الرسائل',onPressed:busy?null:refresh,icon:const Icon(Icons.refresh)),if(allowed)IconButton(tooltip:'حظر الشريك',onPressed:busy?null:block,icon:const Icon(Icons.block))]),
  body:Column(children:[
   Padding(padding:const EdgeInsets.fromLTRB(12,10,12,4),child:glass(caption('تجربة مغلقة · لا تشارك معلوماتك الشخصية. الرسائل ليست مشفّرة من طرف إلى طرف، ويمكن حفظ الرسالة المبلّغ عنها للمراجعة.'),color:mint)),
   if(busy)const LinearProgressIndicator(),
   if(allowed)Padding(padding:const EdgeInsets.symmetric(horizontal:12,vertical:4),child:caption('تحديث تلقائي كل 12 ثانية أثناء فتح المحادثة · أحدث 50 رسالة.')),
   if(!ready||!allowed)Expanded(child:Center(child:Padding(padding:const EdgeInsets.all(20),child:Column(mainAxisSize:MainAxisSize.min,children:[Text(status,textAlign:TextAlign.center),const SizedBox(height:10),fullButton('أعد التحميل',busy?null:refresh)]))))
   else Expanded(child:ListView(padding:const EdgeInsets.all(12),reverse:true,children:[
    if(rows.isEmpty)const Center(child:Text('لا توجد رسائل. ابدأ بتحية مناسبة.')),
    for(final r in rows)Align(alignment:r['mine']==true?Alignment.centerRight:Alignment.centerLeft,child:Container(margin:const EdgeInsets.only(bottom:8),constraints:const BoxConstraints(maxWidth:310),child:glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(r['body'] as String),if(conversationTime(r).isNotEmpty)caption(conversationTime(r)),if(r['mine']!=true)TextButton(onPressed:busy?null:()=>report(r['message_id'] as int),child:const Text('إبلاغ عن الرسالة'))]),color:r['mine']==true?mint:Colors.white))),
    if(older&&rows.isNotEmpty)TextButton(onPressed:busy?null:loadOlder,child:const Text('تحميل رسائل أقدم'))
   ])),
   if(allowed)SafeArea(top:false,child:Padding(padding:const EdgeInsets.all(10),child:Row(crossAxisAlignment:CrossAxisAlignment.end,children:[Expanded(child:TextField(controller:controller,enabled:!busy,minLines:1,maxLines:4,maxLength:1000,onChanged:(_)=>setState((){}),decoration:const InputDecoration(hintText:'رسالة تعليمية',border:OutlineInputBorder(),counterText:''))),const SizedBox(width:8),IconButton.filled(tooltip:'إرسال',onPressed:busy||controller.text.trim().isEmpty?null:send,icon:const Icon(Icons.send_rounded))]))),
  ])
 );
}

class ConversationPoll{
 ConversationPoll({required this.refresh,required this.visible,this.interval=const Duration(seconds:12)});
 final Future<void> Function() refresh;final bool Function() visible;final Duration interval;
 Timer? _timer;bool _enabled=false,_running=false,_disposed=false;
 void setEnabled(bool value){
  if(_disposed)return;_enabled=value;
  if(!value){_timer?.cancel();_timer=null;}else{_schedule();}
 }
 void _schedule(){
  if(!_enabled||_disposed||_running||_timer!=null)return;
  _timer=Timer(interval,()async{
   _timer=null;if(!_enabled||_disposed)return;
   if(!visible()){_schedule();return;}
   _running=true;try{await refresh();}finally{_running=false;_schedule();}
  });
 }
 void dispose(){_disposed=true;_enabled=false;_timer?.cancel();_timer=null;}
}
String conversationTime(Map<String,dynamic> row){
 final t=DateTime.tryParse(row['created_at']?.toString()??'')?.toLocal();
 if(t==null)return '';
 return '${t.day.toString().padLeft(2,'0')}/${t.month.toString().padLeft(2,'0')}  ${t.hour.toString().padLeft(2,'0')}:${t.minute.toString().padLeft(2,'0')}';
}
