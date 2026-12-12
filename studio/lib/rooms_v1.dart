part of 'main.dart';
class LearningRoomsPage extends StatefulWidget{
 const LearningRoomsPage({super.key,required this.api});final CloudBackupApi api;
 @override State<LearningRoomsPage> createState()=>_LearningRoomsPageState();
}
class _LearningRoomsPageState extends State<LearningRoomsPage>{
 bool busy=false,loaded=false;String status='';List<Map<String,dynamic>> rooms=[];
 @override void initState(){super.initState();WidgetsBinding.instance.addPostFrameCallback((_){if(mounted)refresh();});}
 Future<void> refresh()async{
  if(busy)return;
  if(!CloudBackupApi.roomPilot||!widget.api.signedIn){setState(()=>status='غرف المحادثة غير متاحة لحسابك حاليًا.');return;}
  setState(()=>busy=true);
  try{final data=await widget.api.roomList();if(mounted)setState((){rooms=data;loaded=true;status='';});}
  catch(_){if(mounted)setState((){rooms=[];loaded=false;status='تعذر التحقق من عضوية الغرف.';});}
  finally{if(mounted)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('غرف المحادثة')),body:ListView(padding:const EdgeInsets.all(16),children:[
  const SpaceBanner(kicker:'LEARNING ROOMS',title:'تدرّب مع مجتمعك',subtitle:'غرف نصية تعليمية حسب المستوى. الوصول للمشاركين المعتمدين فقط.',symbol:3),
  const SizedBox(height:14),if(busy)const LinearProgressIndicator(),if(status.isNotEmpty)panel(Text(status)),
  if(loaded&&rooms.isEmpty)panel(const Text('لا توجد غرف مفتوحة تناسب مستوى حسابك.')),
  for(final room in rooms)Padding(padding:const EdgeInsets.only(bottom:8),child:DashboardAction(icon:Icons.forum_outlined,title:'${room['level']} · ${room['title']}',subtitle:room['prompt'] as String,onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>LearningRoomPage(api:widget.api,room:room))))),
  const SizedBox(height:10),fullButton('تحديث الغرف',busy?null:refresh,icon:Icons.refresh),
 ]));
}
class LearningRoomPage extends StatefulWidget{
 const LearningRoomPage({super.key,required this.api,required this.room});
 final CloudBackupApi api;final Map<String,dynamic> room;
 @override State<LearningRoomPage> createState()=>_LearningRoomPageState();
}
class _LearningRoomPageState extends State<LearningRoomPage> with WidgetsBindingObserver{
 final input=TextEditingController();bool busy=false,allowed=false;String error='';List<Map<String,dynamic>> messages=[];
 bool foreground=true;int generation=0;
 late final poll=ConversationPoll(refresh:()=>run(()async{}),visible:()=>mounted&&foreground&&allowed&&!busy&&(ModalRoute.of(context)?.isCurrent??false));
 int get id=>widget.room['room_id'] as int;
 @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);WidgetsBinding.instance.addPostFrameCallback((_){if(mounted)run(()async{});});}
 @override void didChangeAppLifecycleState(AppLifecycleState state){
  foreground=state==AppLifecycleState.resumed;
  if(!foreground){generation++;poll.setEnabled(false);if(mounted)setState((){messages=[];allowed=false;error='أعد التحقق من عضوية الغرفة.';});}
  else if(mounted&&!busy&&(ModalRoute.of(context)?.isCurrent??false)){run(()async{});}
 }
 @override void dispose(){generation++;poll.dispose();WidgetsBinding.instance.removeObserver(this);input.dispose();super.dispose();}
 Future<void> run(Future<void> Function() action)async{
  if(busy||!foreground)return;final token=generation;setState(()=>busy=true);
  try{await action();final data=await widget.api.roomMessages(id);if(mounted&&foreground&&token==generation)setState((){messages=data;allowed=true;error='';});}
  catch(_){if(mounted)setState((){messages=[];allowed=false;error='تعذر الوصول للغرفة. تحقق من العضوية والاتصال.';});}
  finally{if(mounted){setState(()=>busy=false);poll.setEnabled(allowed&&foreground);}}
 }
 Future<void> moderate(Map<String,dynamic> m)async{
  final choice=await showDialog<String>(context:context,builder:(c)=>SimpleDialog(title:const Text('خيارات الرسالة'),children:[
   for(final option in [('harassment','إبلاغ: مضايقة'),('spam','إبلاغ: رسائل مزعجة'),('unsafe_contact','إبلاغ: تواصل غير آمن'),('other','إبلاغ: سبب آخر'),('block','حظر المرسل')])SimpleDialogOption(onPressed:()=>Navigator.pop(c,option.$1),child:Text(option.$2))
  ]));
  if(choice==null||!mounted)return;
  await run(()=>widget.api.roomModerate(id,m['message_id'] as int,reason:choice=='block'?null:choice));
 }
 @override Widget build(BuildContext context)=>Scaffold(
  appBar:AppBar(title:Text(widget.room['title'] as String),actions:[IconButton(onPressed:busy?null:()=>run(()async{}),icon:const Icon(Icons.refresh),tooltip:'تحديث الرسائل')]),
  body:Column(children:[
   Padding(padding:const EdgeInsets.all(12),child:panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[german(widget.room['prompt'] as String),caption('لا تشارك معلومات شخصية. الرسائل ليست مشفرة من طرف إلى طرف. تحديث كل 12 ثانية أثناء فتح الغرفة.')]))),
   if(busy)const LinearProgressIndicator(),
   Expanded(child:ListView(reverse:true,padding:const EdgeInsets.symmetric(horizontal:12),children:[
    if(error.isNotEmpty)Text(error),if(allowed&&messages.isEmpty)const Text('لا توجد رسائل بعد.'),
    for(final m in messages)Padding(padding:const EdgeInsets.only(bottom:8),child:Align(alignment:m['mine']==true?AlignmentDirectional.centerStart:AlignmentDirectional.centerEnd,child:panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     Text('@${m['username']}',textDirection:TextDirection.ltr,style:const TextStyle(fontSize:12,fontWeight:FontWeight.w700,color:teal)),
     Text(m['body'] as String),
     if(conversationTime(m).isNotEmpty)caption(conversationTime(m)),
     if(m['mine']!=true)TextButton(onPressed:busy?null:()=>moderate(m),child:const Text('إبلاغ أو حظر')),
    ]),color:m['mine']==true?mint:Colors.white))),
   ])),
   if(allowed)SafeArea(top:false,child:Padding(padding:const EdgeInsets.all(10),child:Row(children:[
    Expanded(child:TextField(controller:input,maxLength:500,minLines:1,maxLines:3,enabled:!busy,onChanged:(_)=>setState((){}),decoration:const InputDecoration(hintText:'اكتب ردًا تعليميًا',counterText:'',border:OutlineInputBorder()))),
    IconButton.filled(tooltip:'إرسال',icon:const Icon(Icons.send_rounded),onPressed:busy||input.text.trim().isEmpty?null:()=>run(()async{await widget.api.roomSend(id,input.text);if(mounted)input.clear();})),
   ]))),
  ]),
 );
}
