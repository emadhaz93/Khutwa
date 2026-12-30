part of 'main.dart';

// Disabled for all ordinary builds. Only an explicitly configured, verified closed pilot may use it.
const _socialPilot=bool.fromEnvironment('LINA_SOCIAL_PILOT');
const _socialUrl=String.fromEnvironment('LINA_SOCIAL_URL');
const _socialKey=String.fromEnvironment('LINA_SOCIAL_KEY');
bool validSocialEndpoint(String value){
  final u=Uri.tryParse(value);
  return u!=null&&u.scheme=='https'&&RegExp(r'^[a-z0-9]+\.supabase\.co$').hasMatch(u.host)&&u.userInfo.isEmpty&&!u.hasPort&&u.path.isEmpty&&!u.hasQuery&&!u.hasFragment;
}
bool get linaSocialConfigured=>_socialPilot&&validSocialEndpoint(_socialUrl)&&_socialKey.startsWith('sb_publishable_');
bool socialUsername(String s)=>RegExp(r'^[a-z0-9_]{3,24}$').hasMatch(s);
bool socialLookup(String s)=>socialUsername(s)||RegExp(r'^\d{12}$').hasMatch(s);
bool socialUuid(String s)=>RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$').hasMatch(s);
class SocialFailure implements Exception{
  const SocialFailure(this.status);
  final int status;
}
typedef SocialRow=Map<String,dynamic>;
List<SocialRow> socialRows(dynamic value){
  if(value is! List)throw const FormatException('Unexpected response');
  return value.map((v)=>Map<String,dynamic>.from(v as Map)).toList();
}
class LinaSocialClient{
  LinaSocialClient():_http=HttpClient()..connectionTimeout=const Duration(seconds:12);
  final HttpClient _http;
  String? _token,userId;
  bool get signedIn=>_token!=null&&userId!=null;
  void clear(){_token=null;userId=null;}
  void dispose(){clear();_http.close(force:true);}
  Future<dynamic> call(String method,String path,{Map<String,String>? query,Map<String,dynamic>? body,bool auth=true,bool rows=false})async{
    if(!linaSocialConfigured||auth&&!signedIn)throw const SocialFailure(401);
    final uri=Uri.parse(_socialUrl).replace(path:path,queryParameters:query);
    final req=await _http.openUrl(method,uri).timeout(const Duration(seconds:15));
    req.followRedirects=false;
    req.headers.set('apikey',_socialKey);
    req.headers.set('accept','application/json');
    if(auth)req.headers.set('authorization','Bearer $_token');
    if(rows)req.headers.set('prefer','return=representation');
    if(body!=null){req.headers.contentType=ContentType.json;req.write(jsonEncode(body));}
    final res=await req.close().timeout(const Duration(seconds:20));
    final text=await res.transform(utf8.decoder).join().timeout(const Duration(seconds:20));
    if(res.statusCode<200||res.statusCode>=300){
      if(auth&&res.statusCode==401)clear();
      throw SocialFailure(res.statusCode);
    }
    return text.isEmpty?null:jsonDecode(text);
  }
  Future<void> sendCode(String email)async{
    await call('POST','/auth/v1/otp',body:{'email':email,'create_user':false},auth:false);
  }
  Future<void> verify(String email,String code)async{
    final r=await call('POST','/auth/v1/verify',body:{'email':email,'token':code,'type':'email'},auth:false);
    if(r is! Map||r['access_token'] is! String||r['user'] is! Map)throw const FormatException('Missing session');
    final id=r['user']['id'];
    if(id is! String||!socialUuid(id))throw const FormatException('Missing user');
    _token=r['access_token'] as String;userId=id;
  }
  Future<void> signOut()async{try{if(signedIn)await call('POST','/auth/v1/logout',query:{'scope':'local'});}finally{clear();}}
  Future<SocialRow?> profile()async{
    final data=socialRows(await call('GET','/rest/v1/lina_profiles',query:{'select':'user_id,username,lina_id','user_id':'eq.$userId','limit':'1'}));
    return data.isEmpty?null:data.first;
  }
  Future<void> createProfile(String name)async{
    if(!socialUsername(name))throw const FormatException('Invalid username');
    await call('POST','/rest/v1/lina_profiles',body:{'username':name});
  }
  Future<List<SocialRow>> find(String term)async{
    if(!socialLookup(term))throw const FormatException('Invalid search');
    return socialRows(await call('POST','/rest/v1/rpc/lina_find_profile',body:{'term':term}));
  }
  Future<List<SocialRow>> friends()async{
    final rows=socialRows(await call('GET','/rest/v1/lina_friends',query:{'select':'id,requester,recipient,status','order':'created_at.desc','limit':'100'}));
    final profiles=socialRows(await call('GET','/rest/v1/lina_profiles',query:{'select':'user_id,username,lina_id','limit':'101'}));
    final blocks=socialRows(await call('GET','/rest/v1/lina_blocks',query:{'select':'blocker,blocked','limit':'1000'}));
    final excluded=blocks.expand((b)=>[b['blocker'],b['blocked']]).where((x)=>x!=userId).toSet();
    return [for(final r in rows)if(!excluded.contains(r['requester'])&&!excluded.contains(r['recipient']))
      {...r,'peer':r['requester']==userId?r['recipient']:r['requester'],'incoming':r['recipient']==userId,
       'username':profiles.where((p)=>p['user_id']==(r['requester']==userId?r['recipient']:r['requester'])).firstOrNull?['username']??'صديق'}];
  }
  Future<void> requestFriend(String id)async{
    if(!socialUuid(id))throw const FormatException('Invalid peer');
    await call('POST','/rest/v1/lina_friends',body:{'recipient':id});
  }
  Future<void> reply(String id,bool accept)async{
    if(!socialUuid(id))throw const FormatException('Invalid request');
    final rows=socialRows(await call('PATCH','/rest/v1/lina_friends',query:{'id':'eq.$id'},body:{'status':accept?'accepted':'declined'},rows:true));
    if(rows.length!=1)throw const SocialFailure(403);
  }
  Future<void> removeFriend(String id)async{
    if(!socialUuid(id))throw const FormatException('Invalid request');
    final rows=socialRows(await call('DELETE','/rest/v1/lina_friends',query:{'id':'eq.$id'},rows:true));
    if(rows.length!=1)throw const SocialFailure(403);
  }
  Future<List<SocialRow>> messages(String peer)async{
    if(!socialUuid(peer)||!socialUuid(userId??''))throw const FormatException('Invalid peer');
    final rows=socialRows(await call('GET','/rest/v1/lina_messages',query:{'select':'id,sender,recipient,body,created_at',
      'or':'(and(sender.eq.$userId,recipient.eq.$peer),and(sender.eq.$peer,recipient.eq.$userId))','order':'created_at.desc,id.desc','limit':'50'}));
    return rows.reversed.toList();
  }
  Future<void> send(String peer,String body)async{
    if(!socialUuid(peer)||body.trim().isEmpty||body.length>2000)throw const FormatException('Invalid message');
    await call('POST','/rest/v1/lina_messages',body:{'recipient':peer,'body':body.trim()});
  }
  Future<void> block(String peer)async{
    if(!socialUuid(peer))throw const FormatException('Invalid peer');
    await call('POST','/rest/v1/lina_blocks',body:{'blocked':peer});
  }
  Future<void> report(String peer,String reason)async{
    if(!socialUuid(peer)||reason.trim().isEmpty||reason.length>500)throw const FormatException('Invalid report');
    await call('POST','/rest/v1/lina_reports',body:{'reported':peer,'reason':reason.trim()});
  }
}
String socialError(Object e){
  if(e is SocialFailure){
    if(e.status==401)return 'انتهت جلسة الدخول أو رمز التحقق. حاول تسجيل الدخول مجددًا.';
    if(e.status==403)return 'ليس لديك إذن لهذه العملية أو لم يتم تفعيل عضويتك التجريبية.';
    if(e.status==409)return 'الاسم أو الطلب موجود مسبقًا. حدّث القائمة.';
    if(e.status==429)return 'بلغت حد المحاولات. حاول لاحقًا.';
  }
  return 'تعذّرت العملية. تأكد من الاتصال وحاول مرة أخرى.';
}
class AcademySocialPage extends StatefulWidget{
  const AcademySocialPage({super.key});
  @override State<AcademySocialPage> createState()=>_AcademySocialPageState();
}
class _AcademySocialPageState extends State<AcademySocialPage>{
  final api=LinaSocialClient();
  final email=TextEditingController(),otp=TextEditingController(),username=TextEditingController(),search=TextEditingController();
  bool sent=false,busy=false;
  String? verifiedEmail;
  SocialRow? profile;
  List<SocialRow> matches=[],friends=[];
  String status='';
  @override void dispose(){api.dispose();for(final c in [email,otp,username,search]){c.dispose();}super.dispose();}
  Future<void> run(Future<void> Function() action)async{
    if(busy)return;setState(()=>busy=true);
    try{await action();}catch(e){if(mounted)setState((){if(!api.signedIn&&profile!=null)reset();status=socialError(e);});}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> load()async{
    final p=await api.profile(),f=p==null?<SocialRow>[]:await api.friends();
    if(mounted)setState((){profile=p;friends=f;});
  }
  Future<void> confirm()async{
    final address=verifiedEmail;
    if(address==null||!RegExp(r'^\d{6,10}$').hasMatch(otp.text.trim()))return;
    await api.verify(address,otp.text.trim());if(!mounted)return;
    otp.clear();setState((){profile=null;matches=[];friends=[];status='تم التحقق من البريد.';});await load();
  }
  void reset(){profile=null;matches=[];friends=[];sent=false;verifiedEmail=null;otp.clear();email.clear();username.clear();search.clear();status='';}
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Lina Social')),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
    LinaCoach(title:'مجتمع لينا',message:linaSocialConfigured?'اختبار مغلق للبالغين المدعوين. أضف أصدقاءك باسم المستخدم أو رقم لينا، وليس رقم الهاتف.':'الحسابات والدردشة غير مفعلة في هذه النسخة. يمكنك الاستمرار بالتعلّم دون حساب.',mood:'welcome'),
    if(!linaSocialConfigured)...[
      const SizedBox(height:12),GlassPanel(child:Column(children:[const Icon(Icons.lock_outline,size:40),heading('الخدمة مغلقة مؤقتًا'),caption('لا نطلب بريدك ولا نرسل أي بيانات حتى يتم التحقق من الخادم.')])),
    ]else if(!api.signedIn)...[
      TextField(controller:email,enabled:!busy&&!sent,keyboardType:TextInputType.emailAddress,textDirection:TextDirection.ltr,decoration:const InputDecoration(labelText:'البريد الإلكتروني')),
      if(sent)TextField(controller:otp,enabled:!busy,keyboardType:TextInputType.number,autocorrect:false,enableSuggestions:false,decoration:const InputDecoration(labelText:'رمز البريد')),
      PrismAction(label:sent?'تحقق من الرمز':'أرسل رمز الدخول',icon:Icons.mail_outline,onTap:busy?null:()=>run(()async{
        if(sent){await confirm();return;}
        final address=email.text.trim();
        if(!address.contains('@')||address.length>254)throw const FormatException('Email');
        await api.sendCode(address);if(mounted)setState((){sent=true;verifiedEmail=address;status='إذا كان بريدك ضمن المدعوين فستصلك رسالة رمز الدخول.';});
      })),
      if(sent)TextButton(onPressed:busy?null:()=>setState(reset),child:const Text('استخدم بريدًا آخر')),
    ]else...[
      TextButton(onPressed:busy?null:()=>run(()async{try{await api.signOut();}finally{if(mounted)setState(reset);}}),child:const Text('تسجيل الخروج')),
      if(profile==null)...[
        TextField(controller:username,enabled:!busy,decoration:const InputDecoration(labelText:'اسم المستخدم · 3–24 حرفًا لاتينيًا أو رقمًا أو _'),textDirection:TextDirection.ltr),
        PrismAction(label:'أنشئ ملفي',icon:Icons.person_add,onTap:busy?null:()=>run(()async{await api.createProfile(username.text.trim().toLowerCase());await load();})),
        TextButton(onPressed:busy?null:()=>run(load),child:const Text('حدّث الملف')),
      ]else...[
        GlassPanel(child:Column(children:[heading('@${profile!['username']}'),Text('Lina ID: ${profile!['lina_id']}',textDirection:TextDirection.ltr),
          TextButton.icon(onPressed:()=>Clipboard.setData(ClipboardData(text:'${profile!['lina_id']}')),icon:const Icon(Icons.copy),label:const Text('انسخ رقم لينا'))])),
        TextField(controller:search,enabled:!busy,decoration:const InputDecoration(labelText:'اسم المستخدم أو رقم لينا'),textDirection:TextDirection.ltr),
        PrismAction(label:'ابحث بالاسم أو الرقم',icon:Icons.search,onTap:busy?null:()=>run(()async{final found=await api.find(search.text.trim().toLowerCase());if(mounted)setState((){matches=found;status=found.isEmpty?'لا توجد نتيجة مطابقة.':'';});})),
        for(final p in matches)ListTile(title:Text('@${p['username']}'),subtitle:Text('Lina ID: ${p['lina_id']}'),trailing:TextButton(onPressed:busy?null:()=>run(()async{await api.requestFriend(p['user_id'] as String);await load();if(mounted)setState((){matches=[];status='تم إرسال الطلب.';});}),child:const Text('أضف'))),
        Row(children:[Expanded(child:heading('الأصدقاء والطلبات')),IconButton(tooltip:'حدّث القائمة',onPressed:busy?null:()=>run(load),icon:const Icon(Icons.refresh))]),
        for(final f in friends)GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Text('@${f['username']}'),
          caption(f['status']=='accepted'?'صديق':f['status']=='declined'?'مرفوض':f['incoming']==true?'طلب وارد':'بانتظار الموافقة'),
          if(f['status']=='pending'&&f['incoming']==true)Wrap(children:[TextButton(onPressed:busy?null:()=>run(()async{await api.reply(f['id'] as String,true);await load();}),child:const Text('قبول')),TextButton(onPressed:busy?null:()=>run(()async{await api.reply(f['id'] as String,false);await load();}),child:const Text('رفض'))]),
          if(f['status']=='accepted')TextButton.icon(onPressed:busy?null:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>_LinaChat(api:api,peer:f['peer'] as String,name:'${f['username']}')));if(mounted)await run(load);},icon:const Icon(Icons.chat_bubble_outline),label:const Text('افتح المحادثة')),
          TextButton(onPressed:busy?null:()=>run(()async{await api.removeFriend(f['id'] as String);await load();}),child:const Text('إزالة الطلب أو الصديق')),
        ])),
        if(friends.isEmpty)caption('لا توجد طلبات أو أصدقاء.'),
      ],
    ],
    if(busy)const LinearProgressIndicator(),
    if(status.isNotEmpty)Text(status),
    caption('تجربة مغلقة: الرسائل محفوظة على الخادم وليست مشفرة من طرف إلى طرف. لا تكتب معلومات شخصية حساسة. عند إغلاق الشاشة تنتهي جلسة التطبيق المحلية.'),
  ])));
}
class _LinaChat extends StatefulWidget{
  const _LinaChat({required this.api,required this.peer,required this.name});
  final LinaSocialClient api;
  final String peer,name;
  @override State<_LinaChat> createState()=>_LinaChatState();
}
class _LinaChatState extends State<_LinaChat>{
  final message=TextEditingController();List<SocialRow> rows=[];bool busy=false,blocked=false;String status='';
  @override void initState(){super.initState();unawaited(refresh());}
  @override void dispose(){message.dispose();super.dispose();}
  Future<void> run(Future<void> Function() action)async{
    if(busy||blocked)return;setState(()=>busy=true);
    try{await action();}catch(e){if(mounted)setState(()=>status=socialError(e));}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> load()async{final data=await widget.api.messages(widget.peer);if(mounted)setState(()=>rows=data);}
  Future<void> refresh()=>run(load);
  Future<void> report()async{
    final reason=await showDialog<String>(context:context,builder:(ctx)=>SimpleDialog(title:const Text('سبب الإبلاغ'),children:[
      for(final value in ['إساءة','رسائل مزعجة','محتوى غير مناسب'])SimpleDialogOption(onPressed:()=>Navigator.pop(ctx,value),child:Text(value)),
    ]));
    if(reason!=null&&mounted)await run(()async{await widget.api.report(widget.peer,reason);if(mounted)setState(()=>status='تم حفظ البلاغ على الخادم.');});
  }
  Future<void> block()async{
    final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('حظر المستخدم؟'),content:const Text('سيمنع الحظر إرسال رسائل جديدة بينكما.'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('إلغاء')),TextButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('حظر'))]));
    if(yes==true&&mounted)await run(()async{await widget.api.block(widget.peer);if(mounted)setState((){blocked=true;rows=[];status='تم الحظر.';});});
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text('@${widget.name}'),actions:[
    IconButton(tooltip:'تحديث الرسائل',onPressed:busy||blocked?null:refresh,icon:const Icon(Icons.refresh)),
    IconButton(tooltip:'إبلاغ',onPressed:busy||blocked?null:report,icon:const Icon(Icons.flag_outlined)),
    IconButton(tooltip:'حظر',onPressed:busy||blocked?null:block,icon:const Icon(Icons.block)),
  ]),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
    caption('آخر 50 رسالة · حدّث القائمة يدويًا'),
    for(final r in rows)Align(alignment:r['sender']==widget.api.userId?AlignmentDirectional.centerEnd:AlignmentDirectional.centerStart,child:Padding(padding:const EdgeInsets.symmetric(vertical:4),child:GlassPanel(child:Text('${r['body']}')))),
    if(rows.isEmpty&&!busy&&!blocked)caption('لا توجد رسائل.'),
    if(status.isNotEmpty)Text(status),
    if(busy)const LinearProgressIndicator(),
    if(!blocked)...[
      TextField(controller:message,enabled:!busy,maxLength:2000,minLines:1,maxLines:4,onChanged:(_)=>setState((){}),decoration:const InputDecoration(labelText:'رسالتك')),
      PrismAction(label:'إرسال',icon:Icons.send,onTap:busy||message.text.trim().isEmpty?null:()=>run(()async{await widget.api.send(widget.peer,message.text);if(mounted)message.clear();await load();})),
    ],
  ])));
}
