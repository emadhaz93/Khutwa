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
bool socialUsername(String s)=>RegExp(r'^[a-z][a-z0-9_]{3,23}$').hasMatch(s);
bool socialLinaId(String s)=>RegExp(r'^[1-9][0-9]{11}$').hasMatch(s);
bool socialLookup(String s)=>socialUsername(s)||socialLinaId(s);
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
  Future<dynamic> rpc(String name,Map<String,dynamic> args)=>call('POST','/rest/v1/rpc/$name',body:args);
  Future<bool> member()async{
    final rows=socialRows(await call('GET','/rest/v1/chat_pilot_members',query:{'select':'user_id,enabled','user_id':'eq.$userId','limit':'1'}));
    return rows.isNotEmpty&&rows.first['enabled']==true;
  }
  Future<SocialRow?> profile()async{
    final data=socialRows(await call('GET','/rest/v1/learner_profiles',query:{'select':'user_id,username,lina_id,discoverable,partner_opt_in,practice_level','user_id':'eq.$userId','limit':'1'}));
    return data.isEmpty?null:data.first;
  }
  Future<void> createProfile(String name,String level)async{
    if(!socialUsername(name)||!Learning.levels.contains(level)||!await member())throw const SocialFailure(403);
    await call('POST','/rest/v1/learner_profiles',body:{'user_id':userId,'username':name,'discoverable':false,'partner_opt_in':false,'practice_level':level,'practice_language':'de'});
  }
  Future<void> setParticipation(bool enabled)async{
    final rows=socialRows(await call('PATCH','/rest/v1/learner_profiles',query:{'user_id':'eq.$userId'},body:{'discoverable':enabled,'partner_opt_in':enabled},rows:true));
    if(rows.length!=1)throw const SocialFailure(403);
  }
  Future<List<SocialRow>> friends()async=>socialRows(await rpc('my_learner_requests',{}));
  Future<void> requestFriend(String name)async{
    if(!socialLookup(name))throw const FormatException('Invalid username or Lina ID');
    await rpc('request_learner',{'exact_username':name});
  }
  Future<void> reply(int id,bool accept)async{await rpc('answer_learner_request',{'request_id':id,'accept':accept});}
  Future<List<SocialRow>> messages(int thread,{bool room=false})async{
    final rows=socialRows(await rpc(room?'read_learning_room':'read_partner_messages',{(room?'room':'thread_id'):thread,'before_id':null}));
    return rows.reversed.toList();
  }
  Future<void> send(int thread,String body,{bool room=false})async{
    if(body.trim().isEmpty||body.length>(room?500:1000))throw const FormatException('Invalid message');
    await rpc(room?'send_learning_room':'send_partner_message',{(room?'room':'thread_id'):thread,'message_text':body.trim()});
  }
  Future<void> block(int thread,{int? roomMessage})async{
    if(roomMessage==null){await rpc('block_learner_request',{'request_id':thread});}
    else{await rpc('block_learning_room_sender',{'room':thread,'message':roomMessage});}
  }
  Future<void> report(int thread,int message,String reason,{bool room=false})async{
    await rpc(room?'report_learning_room':'report_partner_message',{(room?'room':'thread_id'):thread,(room?'message':'reported_message_id'):message,'reason_code':reason});
  }
  Future<SocialRow?> backup()async{
    final data=socialRows(await call('GET','/rest/v1/learning_backups',query:{'select':'revision,updated_at,snapshot','user_id':'eq.$userId','limit':'1'}));return data.isEmpty?null:data.first;
  }
  Future<void> saveBackup(int revision,Map<String,dynamic> snapshot)async{await rpc('save_learning_backup',{'expected_revision':revision,'new_snapshot':snapshot});}
  Future<void> deleteBackup(int revision)async{await rpc('delete_learning_backup',{'expected_revision':revision});}
  Future<List<SocialRow>> rooms()async=>socialRows(await rpc('my_learning_rooms',{}));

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
  const AcademySocialPage({super.key,this.l});
  final Learning? l;
  @override State<AcademySocialPage> createState()=>_AcademySocialPageState();
}
class _AcademySocialPageState extends State<AcademySocialPage>{
  final api=LinaSocialClient();
  final email=TextEditingController(),otp=TextEditingController(),username=TextEditingController(),search=TextEditingController();
  bool sent=false,busy=false,allowed=false;
  String? verifiedEmail;
  SocialRow? profile;
  List<SocialRow> friends=[],rooms=[];
  String status='',level='A1';
  bool get participating=>profile?['partner_opt_in']==true&&profile?['discoverable']==true;
  @override void dispose(){api.dispose();for(final c in [email,otp,username,search]){c.dispose();}super.dispose();}
  void reset(){allowed=false;profile=null;friends=[];rooms=[];sent=false;verifiedEmail=null;otp.clear();email.clear();username.clear();search.clear();status='';}
  Future<void> run(Future<void> Function() action)async{
    if(busy)return;setState(()=>busy=true);
    try{await action();}catch(e){if(mounted)setState((){if(!api.signedIn&&profile!=null)reset();status=socialError(e);});}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> load()async{
    final member=await api.member();
    final p=member?await api.profile():null;
    final f=p==null?<SocialRow>[]:await api.friends();
    final g=p==null?<SocialRow>[]:await api.rooms();
    if(mounted)setState((){allowed=member;profile=p;friends=f;rooms=g;});
  }
  Future<void> confirm()async{
    final address=verifiedEmail;
    if(address==null||!RegExp(r'^\d{6,10}$').hasMatch(otp.text.trim()))throw const FormatException('Invalid code');
    await api.verify(address,otp.text.trim());if(!mounted)return;
    otp.clear();setState((){profile=null;allowed=false;friends=[];rooms=[];status='تم التحقق من البريد.';});await load();
  }
  Future<void> openChat(int thread,String name,{bool room=false})async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>_LinaChat(api:api,thread:thread,name:name,room:room)));
    if(mounted)await run(load);
  }
  Future<void> block(int id)async{
    final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('حظر المستخدم؟'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('إلغاء')),TextButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('حظر'))]));
    if(yes==true&&mounted)await run(()async{await api.block(id);await load();});
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Lina Social')),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
    LinaCoach(title:'مجتمع لينا',message:linaSocialConfigured?'اختبار مغلق للبالغين المدعوين. تواصل باسم المستخدم أو رقم لينا، وليس رقم الهاتف.':'الحسابات والدردشة غير مفعلة في هذه النسخة. يمكنك الاستمرار بالتعلّم دون حساب.',mood:'welcome'),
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
      if(allowed&&widget.l!=null)GlassPanel(child:ListTile(title:const Text('نسخة التقدم السحابية'),subtitle:caption('حفظ واستعادة نتائج الدروس فقط · اختياري'),leading:const Icon(Icons.cloud_upload_outlined),onTap:busy?null:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyCloudPage(l:widget.l!,api:api))))),
      if(!allowed)...[
        heading('عضوية تجريبية مطلوبة'),caption('الحساب غير مدعو إلى المجتمع المغلق. يمكنك متابعة التعلم دون حساب.'),
        TextButton(onPressed:busy?null:()=>run(load),child:const Text('تحقق من العضوية')),
      ]else if(profile==null)...[
        TextField(controller:username,enabled:!busy,decoration:const InputDecoration(labelText:'اسم مستخدم · 4–24 حرفًا يبدأ بحرف لاتيني'),textDirection:TextDirection.ltr),
        DropdownButton<String>(value:level,items:Learning.levels.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:busy?null:(v){if(v!=null)setState(()=>level=v);}),
        PrismAction(label:'أنشئ ملفي',icon:Icons.person_add,onTap:busy?null:()=>run(()async{await api.createProfile(username.text.trim().toLowerCase(),level);await load();})),
        TextButton(onPressed:busy?null:()=>run(load),child:const Text('حدّث الملف')),
      ]else...[
        GlassPanel(child:Column(children:[heading('@${profile!['username']}'),caption('رقم لينا الخاص بك · Lina ID'),SelectableText('${profile!['lina_id']}',textDirection:TextDirection.ltr,style:const TextStyle(fontSize:25,fontWeight:FontWeight.bold)),TextButton.icon(key:const ValueKey('copy-lina-id'),onPressed:()=>Clipboard.setData(ClipboardData(text:'${profile!['lina_id']}')),icon:const Icon(Icons.copy),label:const Text('انسخ رقم لينا')),caption('رقم داخلي وليس رقم هاتف أو رمز دخول.'),caption('مستوى المحادثة: ${profile!['practice_level']??'غير محدد'}'),
          SwitchListTile(title:const Text('أرغب في التواصل مع شركاء التعلم'),subtitle:caption('يتيح طلبات الصداقة بالاسم أو رقم لينا وغرف مستواك. يمكنك إيقافه.'),value:participating,onChanged:busy?null:(v)=>run(()async{await api.setParticipation(v);await load();})),
          TextButton.icon(onPressed:()=>Clipboard.setData(ClipboardData(text:'${profile!['username']}')),icon:const Icon(Icons.copy),label:const Text('انسخ اسم المستخدم'))])),
        if(participating)...[
          TextField(controller:search,enabled:!busy,decoration:const InputDecoration(labelText:'اسم المستخدم أو رقم لينا (12 خانة)'),textDirection:TextDirection.ltr),
          PrismAction(label:'أرسل طلب صداقة',icon:Icons.person_add,onTap:busy?null:()=>run(()async{await api.requestFriend(search.text.trim().toLowerCase());await load();if(mounted)setState(()=>status='تمت معالجة الطلب. سيظهر في القائمة إن كان متاحًا.');})),
        ],
        Row(children:[Expanded(child:heading('الأصدقاء والطلبات')),IconButton(tooltip:'حدّث القائمة',onPressed:busy?null:()=>run(load),icon:const Icon(Icons.refresh))]),
        for(final f in friends)GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Text('@${f['username']}'),
          caption(f['state']=='accepted'?'صديق':f['state']=='declined'?'مرفوض':f['incoming']==true?'طلب وارد':'بانتظار الموافقة'),
          if(participating&&f['state']=='pending'&&f['incoming']==true)Wrap(children:[TextButton(onPressed:busy?null:()=>run(()async{await api.reply(f['request_id'] as int,true);await load();}),child:const Text('قبول')),TextButton(onPressed:busy?null:()=>run(()async{await api.reply(f['request_id'] as int,false);await load();}),child:const Text('رفض'))]),
          if(participating&&f['state']=='accepted')TextButton.icon(onPressed:busy?null:()=>openChat(f['request_id'] as int,'@${f['username']}'),icon:const Icon(Icons.chat_bubble_outline),label:const Text('افتح المحادثة')),
          TextButton(onPressed:busy?null:()=>block(f['request_id'] as int),child:const Text('حظر')),
        ])),
        if(friends.isEmpty)caption('لا توجد طلبات أو أصدقاء.'),
        if(participating)...[
          heading('غرف مستوى اللغة الألمانية'),
          if(rooms.isEmpty)caption('لا توجد غرف مفعلة لمستواك في الاختبار المغلق.'),
          for(final room in rooms)GlassPanel(child:ListTile(title:Text('${room['title']}'),subtitle:caption('${room['prompt']}'),onTap:busy?null:()=>openChat(room['room_id'] as int,'${room['title']}',room:true))),
        ],
      ],
    ],
    if(busy)const LinearProgressIndicator(),
    if(status.isNotEmpty)Text(status),
    caption('تجربة مغلقة: الرسائل محفوظة على الخادم وليست مشفرة من طرف إلى طرف. لا تكتب معلومات شخصية حساسة. عند إغلاق الشاشة تنتهي جلسة التطبيق المحلية.'),
  ])));
}
class _LinaChat extends StatefulWidget{
  const _LinaChat({required this.api,required this.thread,required this.name,this.room=false});
  final LinaSocialClient api;
  final int thread;
  final String name;
  final bool room;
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
  Future<void> load()async{final data=await widget.api.messages(widget.thread,room:widget.room);if(mounted)setState(()=>rows=data);}
  Future<void> refresh()=>run(load);
  Future<void> report(SocialRow row)async{
    final reason=await showDialog<String>(context:context,builder:(ctx)=>SimpleDialog(title:const Text('سبب الإبلاغ'),children:[
      for(final e in const {'harassment':'إساءة','spam':'رسائل مزعجة','unsafe_contact':'تواصل غير آمن','other':'سبب آخر'}.entries)SimpleDialogOption(onPressed:()=>Navigator.pop(ctx,e.key),child:Text(e.value)),
    ]));
    if(reason!=null&&mounted)await run(()async{await widget.api.report(widget.thread,row['message_id'] as int,reason,room:widget.room);if(mounted)setState(()=>status='تم إرسال البلاغ إلى الخادم.');});
  }
  Future<void> block([SocialRow? row])async{
    final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('حظر المستخدم؟'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('إلغاء')),TextButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('حظر'))]));
    if(yes==true&&mounted)await run(()async{
      if(widget.room){if(row==null)return;await widget.api.block(widget.thread,roomMessage:row['message_id'] as int);await load();}
      else{await widget.api.block(widget.thread);if(mounted)setState((){blocked=true;rows=[];status='تم الحظر.';});}
    });
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(widget.name),actions:[
    IconButton(tooltip:'تحديث الرسائل',onPressed:busy||blocked?null:refresh,icon:const Icon(Icons.refresh)),
    if(!widget.room)IconButton(tooltip:'حظر',onPressed:busy||blocked?null:()=>block(),icon:const Icon(Icons.block)),
  ]),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
    caption('آخر 50 رسالة · حدّث القائمة يدويًا'),
    for(final r in rows)Align(alignment:r['mine']==true?AlignmentDirectional.centerEnd:AlignmentDirectional.centerStart,child:Padding(padding:const EdgeInsets.symmetric(vertical:4),child:GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      if(widget.room&&r['username']!=null)caption('${r['username']}'),
      Text('${r['body']}'),
      if(r['mine']!=true)Wrap(children:[TextButton(onPressed:busy?null:()=>report(r),child:const Text('إبلاغ')),if(widget.room)TextButton(onPressed:busy?null:()=>block(r),child:const Text('حظر'))]),
    ])))),
    if(rows.isEmpty&&!busy&&!blocked)caption('لا توجد رسائل.'),
    if(status.isNotEmpty)Text(status),
    if(busy)const LinearProgressIndicator(),
    if(!blocked)...[
      TextField(controller:message,enabled:!busy,maxLength:widget.room?500:1000,minLines:1,maxLines:4,onChanged:(_)=>setState((){}),decoration:const InputDecoration(labelText:'رسالتك')),
      PrismAction(label:'إرسال',icon:Icons.send,onTap:busy||message.text.trim().isEmpty?null:()=>run(()async{await widget.api.send(widget.thread,message.text,room:widget.room);if(mounted)message.clear();await load();})),
    ],
  ])));
}
).hasMatch(s);
bool socialLookup(String s)=>socialUsername(s)||socialLinaId(s);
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
  Future<dynamic> rpc(String name,Map<String,dynamic> args)=>call('POST','/rest/v1/rpc/$name',body:args);
  Future<bool> member()async{
    final rows=socialRows(await call('GET','/rest/v1/chat_pilot_members',query:{'select':'user_id,enabled','user_id':'eq.$userId','limit':'1'}));
    return rows.isNotEmpty&&rows.first['enabled']==true;
  }
  Future<SocialRow?> profile()async{
    final data=socialRows(await call('GET','/rest/v1/learner_profiles',query:{'select':'user_id,username,discoverable,partner_opt_in,practice_level','user_id':'eq.$userId','limit':'1'}));
    return data.isEmpty?null:data.first;
  }
  Future<void> createProfile(String name,String level)async{
    if(!socialUsername(name)||!Learning.levels.contains(level)||!await member())throw const SocialFailure(403);
    await call('POST','/rest/v1/learner_profiles',body:{'user_id':userId,'username':name,'discoverable':false,'partner_opt_in':false,'practice_level':level,'practice_language':'de'});
  }
  Future<void> setParticipation(bool enabled)async{
    final rows=socialRows(await call('PATCH','/rest/v1/learner_profiles',query:{'user_id':'eq.$userId'},body:{'discoverable':enabled,'partner_opt_in':enabled},rows:true));
    if(rows.length!=1)throw const SocialFailure(403);
  }
  Future<List<SocialRow>> friends()async=>socialRows(await rpc('my_learner_requests',{}));
  Future<void> requestFriend(String name)async{
    if(!socialUsername(name))throw const FormatException('Invalid username');
    await rpc('request_learner',{'exact_username':name});
  }
  Future<void> reply(int id,bool accept)async{await rpc('answer_learner_request',{'request_id':id,'accept':accept});}
  Future<List<SocialRow>> messages(int thread,{bool room=false})async{
    final rows=socialRows(await rpc(room?'read_learning_room':'read_partner_messages',{(room?'room':'thread_id'):thread,'before_id':null}));
    return rows.reversed.toList();
  }
  Future<void> send(int thread,String body,{bool room=false})async{
    if(body.trim().isEmpty||body.length>(room?500:1000))throw const FormatException('Invalid message');
    await rpc(room?'send_learning_room':'send_partner_message',{(room?'room':'thread_id'):thread,'message_text':body.trim()});
  }
  Future<void> block(int thread,{int? roomMessage})async{
    if(roomMessage==null){await rpc('block_learner_request',{'request_id':thread});}
    else{await rpc('block_learning_room_sender',{'room':thread,'message':roomMessage});}
  }
  Future<void> report(int thread,int message,String reason,{bool room=false})async{
    await rpc(room?'report_learning_room':'report_partner_message',{(room?'room':'thread_id'):thread,(room?'message':'reported_message_id'):message,'reason_code':reason});
  }
  Future<List<SocialRow>> rooms()async=>socialRows(await rpc('my_learning_rooms',{}));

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
  bool sent=false,busy=false,allowed=false;
  String? verifiedEmail;
  SocialRow? profile;
  List<SocialRow> friends=[],rooms=[];
  String status='',level='A1';
  bool get participating=>profile?['partner_opt_in']==true&&profile?['discoverable']==true;
  @override void dispose(){api.dispose();for(final c in [email,otp,username,search]){c.dispose();}super.dispose();}
  void reset(){allowed=false;profile=null;friends=[];rooms=[];sent=false;verifiedEmail=null;otp.clear();email.clear();username.clear();search.clear();status='';}
  Future<void> run(Future<void> Function() action)async{
    if(busy)return;setState(()=>busy=true);
    try{await action();}catch(e){if(mounted)setState((){if(!api.signedIn&&profile!=null)reset();status=socialError(e);});}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> load()async{
    final member=await api.member();
    final p=member?await api.profile():null;
    final f=p==null?<SocialRow>[]:await api.friends();
    final g=p==null?<SocialRow>[]:await api.rooms();
    if(mounted)setState((){allowed=member;profile=p;friends=f;rooms=g;});
  }
  Future<void> confirm()async{
    final address=verifiedEmail;
    if(address==null||!RegExp(r'^\d{6,10}$').hasMatch(otp.text.trim()))throw const FormatException('Invalid code');
    await api.verify(address,otp.text.trim());if(!mounted)return;
    otp.clear();setState((){profile=null;allowed=false;friends=[];rooms=[];status='تم التحقق من البريد.';});await load();
  }
  Future<void> openChat(int thread,String name,{bool room=false})async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>_LinaChat(api:api,thread:thread,name:name,room:room)));
    if(mounted)await run(load);
  }
  Future<void> block(int id)async{
    final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('حظر المستخدم؟'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('إلغاء')),TextButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('حظر'))]));
    if(yes==true&&mounted)await run(()async{await api.block(id);await load();});
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Lina Social')),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
    LinaCoach(title:'مجتمع لينا',message:linaSocialConfigured?'اختبار مغلق للبالغين المدعوين. تواصل باسم المستخدم وليس رقم الهاتف.':'الحسابات والدردشة غير مفعلة في هذه النسخة. يمكنك الاستمرار بالتعلّم دون حساب.',mood:'welcome'),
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
      if(!allowed)...[
        heading('عضوية تجريبية مطلوبة'),caption('الحساب غير مدعو إلى المجتمع المغلق. يمكنك متابعة التعلم دون حساب.'),
        TextButton(onPressed:busy?null:()=>run(load),child:const Text('تحقق من العضوية')),
      ]else if(profile==null)...[
        TextField(controller:username,enabled:!busy,decoration:const InputDecoration(labelText:'اسم مستخدم · 4–24 حرفًا يبدأ بحرف لاتيني'),textDirection:TextDirection.ltr),
        DropdownButton<String>(value:level,items:Learning.levels.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:busy?null:(v){if(v!=null)setState(()=>level=v);}),
        PrismAction(label:'أنشئ ملفي',icon:Icons.person_add,onTap:busy?null:()=>run(()async{await api.createProfile(username.text.trim().toLowerCase(),level);await load();})),
        TextButton(onPressed:busy?null:()=>run(load),child:const Text('حدّث الملف')),
      ]else...[
        GlassPanel(child:Column(children:[heading('@${profile!['username']}'),caption('مستوى المحادثة: ${profile!['practice_level']??'غير محدد'}'),
          SwitchListTile(title:const Text('أرغب في التواصل مع شركاء التعلم'),subtitle:caption('يتيح طلبات الصداقة بالاسم وغرف مستواك. يمكنك إيقافه.'),value:participating,onChanged:busy?null:(v)=>run(()async{await api.setParticipation(v);await load();})),
          TextButton.icon(onPressed:()=>Clipboard.setData(ClipboardData(text:'${profile!['username']}')),icon:const Icon(Icons.copy),label:const Text('انسخ اسم المستخدم'))])),
        if(participating)...[
          TextField(controller:search,enabled:!busy,decoration:const InputDecoration(labelText:'اسم المستخدم المطابق'),textDirection:TextDirection.ltr),
          PrismAction(label:'أرسل طلب صداقة',icon:Icons.person_add,onTap:busy?null:()=>run(()async{await api.requestFriend(search.text.trim().toLowerCase());await load();if(mounted)setState(()=>status='تمت معالجة الطلب. سيظهر في القائمة إن كان متاحًا.');})),
        ],
        Row(children:[Expanded(child:heading('الأصدقاء والطلبات')),IconButton(tooltip:'حدّث القائمة',onPressed:busy?null:()=>run(load),icon:const Icon(Icons.refresh))]),
        for(final f in friends)GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Text('@${f['username']}'),
          caption(f['state']=='accepted'?'صديق':f['state']=='declined'?'مرفوض':f['incoming']==true?'طلب وارد':'بانتظار الموافقة'),
          if(participating&&f['state']=='pending'&&f['incoming']==true)Wrap(children:[TextButton(onPressed:busy?null:()=>run(()async{await api.reply(f['request_id'] as int,true);await load();}),child:const Text('قبول')),TextButton(onPressed:busy?null:()=>run(()async{await api.reply(f['request_id'] as int,false);await load();}),child:const Text('رفض'))]),
          if(participating&&f['state']=='accepted')TextButton.icon(onPressed:busy?null:()=>openChat(f['request_id'] as int,'@${f['username']}'),icon:const Icon(Icons.chat_bubble_outline),label:const Text('افتح المحادثة')),
          TextButton(onPressed:busy?null:()=>block(f['request_id'] as int),child:const Text('حظر')),
        ])),
        if(friends.isEmpty)caption('لا توجد طلبات أو أصدقاء.'),
        if(participating)...[
          heading('غرف مستوى اللغة الألمانية'),
          if(rooms.isEmpty)caption('لا توجد غرف مفعلة لمستواك في الاختبار المغلق.'),
          for(final room in rooms)GlassPanel(child:ListTile(title:Text('${room['title']}'),subtitle:caption('${room['prompt']}'),onTap:busy?null:()=>openChat(room['room_id'] as int,'${room['title']}',room:true))),
        ],
      ],
    ],
    if(busy)const LinearProgressIndicator(),
    if(status.isNotEmpty)Text(status),
    caption('تجربة مغلقة: الرسائل محفوظة على الخادم وليست مشفرة من طرف إلى طرف. لا تكتب معلومات شخصية حساسة. عند إغلاق الشاشة تنتهي جلسة التطبيق المحلية.'),
  ])));
}
class _LinaChat extends StatefulWidget{
  const _LinaChat({required this.api,required this.thread,required this.name,this.room=false});
  final LinaSocialClient api;
  final int thread;
  final String name;
  final bool room;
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
  Future<void> load()async{final data=await widget.api.messages(widget.thread,room:widget.room);if(mounted)setState(()=>rows=data);}
  Future<void> refresh()=>run(load);
  Future<void> report(SocialRow row)async{
    final reason=await showDialog<String>(context:context,builder:(ctx)=>SimpleDialog(title:const Text('سبب الإبلاغ'),children:[
      for(final e in const {'harassment':'إساءة','spam':'رسائل مزعجة','unsafe_contact':'تواصل غير آمن','other':'سبب آخر'}.entries)SimpleDialogOption(onPressed:()=>Navigator.pop(ctx,e.key),child:Text(e.value)),
    ]));
    if(reason!=null&&mounted)await run(()async{await widget.api.report(widget.thread,row['message_id'] as int,reason,room:widget.room);if(mounted)setState(()=>status='تم إرسال البلاغ إلى الخادم.');});
  }
  Future<void> block([SocialRow? row])async{
    final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('حظر المستخدم؟'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('إلغاء')),TextButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('حظر'))]));
    if(yes==true&&mounted)await run(()async{
      if(widget.room){if(row==null)return;await widget.api.block(widget.thread,roomMessage:row['message_id'] as int);await load();}
      else{await widget.api.block(widget.thread);if(mounted)setState((){blocked=true;rows=[];status='تم الحظر.';});}
    });
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(widget.name),actions:[
    IconButton(tooltip:'تحديث الرسائل',onPressed:busy||blocked?null:refresh,icon:const Icon(Icons.refresh)),
    if(!widget.room)IconButton(tooltip:'حظر',onPressed:busy||blocked?null:()=>block(),icon:const Icon(Icons.block)),
  ]),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
    caption('آخر 50 رسالة · حدّث القائمة يدويًا'),
    for(final r in rows)Align(alignment:r['mine']==true?AlignmentDirectional.centerEnd:AlignmentDirectional.centerStart,child:Padding(padding:const EdgeInsets.symmetric(vertical:4),child:GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      if(widget.room&&r['username']!=null)caption('${r['username']}'),
      Text('${r['body']}'),
      if(r['mine']!=true)Wrap(children:[TextButton(onPressed:busy?null:()=>report(r),child:const Text('إبلاغ')),if(widget.room)TextButton(onPressed:busy?null:()=>block(r),child:const Text('حظر'))]),
    ])))),
    if(rows.isEmpty&&!busy&&!blocked)caption('لا توجد رسائل.'),
    if(status.isNotEmpty)Text(status),
    if(busy)const LinearProgressIndicator(),
    if(!blocked)...[
      TextField(controller:message,enabled:!busy,maxLength:widget.room?500:1000,minLines:1,maxLines:4,onChanged:(_)=>setState((){}),decoration:const InputDecoration(labelText:'رسالتك')),
      PrismAction(label:'إرسال',icon:Icons.send,onTap:busy||message.text.trim().isEmpty?null:()=>run(()async{await widget.api.send(widget.thread,message.text,room:widget.room);if(mounted)message.clear();await load();})),
    ],
  ])));
}
