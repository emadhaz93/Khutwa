part of 'main.dart';

// The endpoint and publishable key are public configuration, never admin secrets.
class CloudBackupApi{
  static const url=String.fromEnvironment('KHUTWA_CLOUD_URL');
  static const key=String.fromEnvironment('KHUTWA_CLOUD_PUBLIC_KEY');
  static bool get configured{
    final u=Uri.tryParse(url);
    return u!=null&&u.scheme=='https'&&RegExp(r'^[a-z0-9]+\.supabase\.co$').hasMatch(u.host)&&!u.hasPort&&u.path.isEmpty&&u.userInfo.isEmpty&&!u.hasQuery&&!u.hasFragment&&RegExp(r'^sb_publishable_[A-Za-z0-9_-]+$').hasMatch(key);
  }
  static const communityPilot=bool.fromEnvironment('KHUTWA_COMMUNITY_PILOT');
  String? _access;
  bool get signedIn=>_access!=null;
  Future<dynamic> request(String method,String path,{Map<String,dynamic>? body,bool auth=true})async{
    if(!configured||(auth&&!signedIn))throw StateError('Unavailable');
    final client=HttpClient()..connectionTimeout=const Duration(seconds:12);
    try{
      final req=await client.openUrl(method,Uri.parse('$url$path')).timeout(const Duration(seconds:15));
      req.followRedirects=false;
      req.headers.set('apikey',key);
      if(auth)req.headers.set('Authorization','Bearer $_access');
      if(body!=null){req.headers.contentType=ContentType.json;req.write(jsonEncode(body));}
      final res=await req.close().timeout(const Duration(seconds:15));
      final bytes=<int>[];
      await for(final chunk in res.timeout(const Duration(seconds:15))){bytes.addAll(chunk);if(bytes.length>2500000)throw StateError('Response too large');}
      if(res.statusCode<200||res.statusCode>=300)throw StateError('Request failed');
      return bytes.isEmpty?null:jsonDecode(utf8.decode(bytes));
    }finally{client.close(force:true);}
  }
  Future<void> sendCode(String email)async{await request('POST','/auth/v1/otp',auth:false,body:{'email':email,'create_user':true});}
  Future<void> verify(String email,String code)async{
    final res=await request('POST','/auth/v1/verify',auth:false,body:{'email':email,'token':code,'type':'email'});
    if(res is! Map||res['access_token'] is! String)throw StateError('Invalid session');
    _access=res['access_token'];
  }
  Future<Map<String,dynamic>?> read()async{
    final rows=await request('GET','/rest/v1/learning_backups?select=revision,updated_at,snapshot&limit=1');
    if(rows is! List)throw StateError('Invalid backup');
    return rows.isEmpty?null:Map<String,dynamic>.from(rows.first as Map);
  }
  Future<void> save(int revision,String snapshot)async{
    await request('POST','/rest/v1/rpc/save_learning_backup',body:{'expected_revision':revision,'new_snapshot':jsonDecode(snapshot)});
  }
  Future<void> deleteBackup(int revision)async{if(revision<=0)throw ArgumentError('Revision');await request('POST','/rest/v1/rpc/delete_learning_backup',body:{'expected_revision':revision});}
  static const roomPilot=bool.fromEnvironment('KHUTWA_ROOMS_PILOT');
  Future<List<Map<String,dynamic>>> roomList()async{
    if(!roomPilot||!await communityAccess())throw StateError('Unavailable');
    final data=await request('POST','/rest/v1/rpc/my_learning_rooms',body:{});
    if(data is! List)throw StateError('Invalid rooms');
    return data.map((r)=>Map<String,dynamic>.from(r as Map)).toList();
  }
  Future<List<Map<String,dynamic>>> roomMessages(int room)async{
    if(!roomPilot||!await communityAccess())throw StateError('Unavailable');
    final data=await request('POST','/rest/v1/rpc/read_learning_room',body:{'room':room});
    if(data is! List)throw StateError('Invalid messages');
    return data.map((r)=>Map<String,dynamic>.from(r as Map)).toList();
  }
  Future<void> roomSend(int room,String message)async{
    if(!roomPilot||!await communityAccess()||message.trim().isEmpty||message.trim().runes.length>500)throw StateError('Unavailable');
    await request('POST','/rest/v1/rpc/send_learning_room',body:{'room':room,'message_text':message.trim()});
  }
  Future<void> roomModerate(int room,int message,{String? reason})async{
    if(!roomPilot||!await communityAccess())throw StateError('Unavailable');
    await request('POST',reason==null?'/rest/v1/rpc/block_learning_room_sender':'/rest/v1/rpc/report_learning_room',body:{'room':room,'message':message,if(reason!=null)'reason_code':reason});
  }
  Future<bool> communityAccess()async{
    if(!communityPilot||!signedIn)return false;
    final rows=await request('GET','/rest/v1/chat_pilot_members?select=enabled&limit=1');
    return rows is List&&rows.length==1&&rows.first is Map&&rows.first['enabled']==true;
  }
  Future<Map<String,dynamic>?> profile()async{final rows=await request('GET','/rest/v1/learner_profiles?select=username,discoverable,practice_level,practice_language,partner_opt_in&limit=1');if(rows is! List)throw StateError('Invalid profile');return rows.isEmpty?null:Map<String,dynamic>.from(rows.first as Map);}
  Future<void> saveProfile(String username,bool discoverable,{String? level,String? language,bool partner=false})async{if(!communityPilot||!RegExp(r'^[a-z][a-z0-9_]{3,23}$').hasMatch(username))throw ArgumentError('Username');final user=await request('GET','/auth/v1/user');if(user is! Map||user['id'] is! String)throw StateError('Invalid user');final existing=await profile();final data={'username':username,'discoverable':discoverable,'practice_level':level,'practice_language':language,'partner_opt_in':partner};if(existing==null){await request('POST','/rest/v1/learner_profiles',body:{'user_id':user['id'],...data});}else{await request('PATCH','/rest/v1/learner_profiles?user_id=eq.${user['id']}',body:data);}}
  Future<void> sendRequest(String username)async{if(!communityPilot||!RegExp(r'^[a-z][a-z0-9_]{3,23}$').hasMatch(username))throw ArgumentError('Username');await request('POST','/rest/v1/rpc/request_learner',body:{'exact_username':username});}
  Future<List<Map<String,dynamic>>> requests()async{final rows=await request('POST','/rest/v1/rpc/my_learner_requests',body:{});if(rows is! List)throw StateError('Invalid requests');return rows.map((r)=>Map<String,dynamic>.from(r as Map)).toList();}
  Future<void> answerRequest(int id,bool accept)async{if(!communityPilot)throw StateError('Unavailable');await request('POST','/rest/v1/rpc/answer_learner_request',body:{'request_id':id,'accept':accept});}
  Future<List<Map<String,dynamic>>> partners()async{if(!communityPilot)throw StateError('Unavailable');final rows=await request('POST','/rest/v1/rpc/my_compatible_partners',body:{});if(rows is! List)throw StateError('Invalid partners');return rows.map((r)=>Map<String,dynamic>.from(r as Map)).toList();}
  Future<void> block(int id)async{if(!communityPilot)throw StateError('Unavailable');await request('POST','/rest/v1/rpc/block_learner_request',body:{'request_id':id});}
  Future<void> report(int id,String reason)async{if(!communityPilot)throw StateError('Unavailable');await request('POST','/rest/v1/rpc/report_learner_request',body:{'request_id':id,'reason':reason});}
  static const chatPilot=bool.fromEnvironment('KHUTWA_CHAT_PILOT');
  Future<bool> canChat(int id)async{if(!communityPilot||!chatPilot||!signedIn)return false;return await request('POST','/rest/v1/rpc/can_use_partner_chat',body:{'thread_id':id})==true;}
  Future<List<Map<String,dynamic>>> messages(int id,{int? before})async{if(!communityPilot||!chatPilot)throw StateError('Unavailable');final rows=await request('POST','/rest/v1/rpc/read_partner_messages',body:{'thread_id':id,'before_id':before});if(rows is! List)throw StateError('Invalid messages');return rows.map((r)=>Map<String,dynamic>.from(r as Map)).toList();}
  Future<void> sendMessage(int id,String text)async{if(!communityPilot||!chatPilot||text.trim().isEmpty||text.trim().runes.length>1000)throw ArgumentError('Message');await request('POST','/rest/v1/rpc/send_partner_message',body:{'thread_id':id,'message_text':text.trim()});}
  Future<void> reportMessage(int id,int messageId,String reason)async{if(!communityPilot||!chatPilot)throw StateError('Unavailable');await request('POST','/rest/v1/rpc/report_partner_message',body:{'thread_id':id,'reported_message_id':messageId,'reason_code':reason});}
  Future<void> signOut()async{try{if(signedIn)await request('POST','/auth/v1/logout?scope=local');}finally{_access=null;}}
  void clear(){_access=null;}
}
class CloudAccountPage extends StatefulWidget{
  const CloudAccountPage({super.key,required this.l,this.session});final Learning l;final CloudBackupApi? session;
  @override State<CloudAccountPage> createState()=>_CloudAccountPageState();
}
class _CloudAccountPageState extends State<CloudAccountPage>{
  late final api=widget.session??CloudBackupApi();final email=TextEditingController(),code=TextEditingController();
  bool busy=false,sent=false;String? pendingEmail;Map<String,dynamic>? remote;
  @override void initState(){super.initState();if(api.signedIn){WidgetsBinding.instance.addPostFrameCallback((_){if(mounted)run(()async{remote=await api.read();});});}}
  @override void dispose(){if(widget.session==null)api.clear();email.dispose();code.dispose();super.dispose();}
  void notice(String s){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(s)));}
  Future<void> run(Future<void> Function() f)async{
    if(busy)return;setState(()=>busy=true);
    try{await f();}catch(_){notice('تعذر تنفيذ العملية. تحقق من الاتصال والرمز، أو أعد تسجيل الدخول. لم نؤكد حفظًا جديدًا.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> send()async{
    final value=email.text.trim();if(!value.contains('@')||value.length>254){notice('أدخل بريدًا صالحًا.');return;}
    await run(()async{await api.sendCode(value);if(mounted){pendingEmail=value;sent=true;code.clear();}});
  }
  Future<void> verify()async{
    if(pendingEmail==null||!RegExp(r'^\d{6,8}$').hasMatch(code.text.trim())){notice('أدخل رمز التحقق المرسل.');return;}
    await run(()async{await api.verify(pendingEmail!,code.text.trim());code.clear();remote=await api.read();});
  }
  Future<bool> confirm(String title,String body)async=>await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:Text(title),content:Text(body),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('إلغاء')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('تأكيد'))]))==true;
  Future<void> upload()async{
    await run(()async{
      final latest=await api.read();
      if(!mounted)return;
      if(!await confirm('حفظ تقدّم هذا الهاتف؟','سيُرفع ملف التقدم بما فيه الاسم ونتائج الدروس والمراجعات ومسودات الكتابة إلى حسابك. ${latest==null?'لا توجد نسخة سابقة.':'سيتم استبدال النسخة السحابية الحالية.'}'))return;
      await api.save(latest==null?0:latest['revision'] as int,widget.l.exportProgress());remote=await api.read();notice('تم حفظ نسخة تقدمك في الحساب.');
    });
  }
  Future<void> deleteCloud()async{
    await run(()async{
      final latest=await api.read();if(latest==null){if(mounted)setState(()=>remote=null);notice('لا توجد نسخة سحابية لحذفها.');return;}
      if(!mounted)return;
      if(!await confirm('حذف نسخة التقدم السحابية؟','سيتم حذف النسخة المحفوظة في حسابك فقط. لن يُحذف حسابك أو تقدمك المحلي.'))return;
      await api.deleteBackup(latest['revision'] as int);if(mounted)setState(()=>remote=null);notice('تم حذف النسخة السحابية.');
    });
  }
  Future<void> restore()async{
    await run(()async{
      final latest=await api.read();if(latest==null){notice('لا توجد نسخة سحابية بعد.');return;}
      final raw=jsonEncode(latest['snapshot']),candidate=widget.l.inspectProgress(raw);
      if(!mounted)return;
      if(!await confirm('استعادة تقدم الحساب؟','المستوى: ${candidate.level}، الدروس المكتملة: ${candidate.completed.length}. سيُستبدل تقدم الهاتف. احتفظ بنسخة محلية أولًا إذا أردت.'))return;
      await widget.l.restoreProgress(raw);remote=latest;notice('تم استعادة تقدمك.');
      if(mounted)Navigator.pop(context,true);
    });
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('حسابي وتقدمي')),body:ListView(padding:const EdgeInsets.all(18),children:[
    glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Icon(Icons.cloud_done_outlined,size:40,color:teal),const SizedBox(height:8),heading('تعلّمك معك'),caption('حساب اختياري يحفظ نسخة من تقدمك لاستعادتها على هاتف آخر. الحفظ المحلي يستمر دون حساب.')]),color:mint),
    const SizedBox(height:12),glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading(widget.l.name.isEmpty?'متعلم خطوة':widget.l.name),caption('المستوى الحالي: '+widget.l.targetLevel),caption('الدروس المتقنة: '+widget.l.completed.length.toString()),caption('نتائج الامتحانات المحفوظة: '+widget.l.examScores.length.toString()),caption('نقاط الخبرة: '+learningXp(widget.l).toString())])),const SizedBox(height:14),
    if(!CloudBackupApi.configured)...[heading('المزامنة غير مفعلة في هذه النسخة'),caption('تحتاج خدمة الحسابات إلى إعداد الخادم. لا يتم إرسال بريد أو بيانات الآن.'),const SizedBox(height:12),fullButton('حماية تقدمي محليًا',()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ProgressVault(l:widget.l))))]else if(!api.signedIn)...[
      TextField(controller:email,enabled:!busy&&!sent,keyboardType:TextInputType.emailAddress,textDirection:TextDirection.ltr,decoration:const InputDecoration(labelText:'البريد الإلكتروني',border:OutlineInputBorder())),
      const SizedBox(height:10),
      if(!sent)fullButton('إرسال رمز الدخول',busy?null:send)else...[
        TextField(controller:code,enabled:!busy,keyboardType:TextInputType.number,maxLength:8,textDirection:TextDirection.ltr,decoration:const InputDecoration(labelText:'رمز التحقق',border:OutlineInputBorder())),
        fullButton('دخول / إنشاء حساب',busy?null:verify),TextButton(onPressed:busy?null:send,child:const Text('أعد إرسال الرمز')),TextButton(onPressed:busy?null:()=>setState(()=>sent=false),child:const Text('تغيير البريد'))
      ]
    ]else...[
      heading('حسابك متصل'),caption(remote==null?'لا توجد نسخة سحابية معروفة.':'آخر نسخة: ${remote!['updated_at']}'),const SizedBox(height:10),
      fullButton('حفظ نسخة الآن',busy?null:upload,icon:Icons.cloud_upload_outlined),const SizedBox(height:10),OutlinedButton.icon(onPressed:busy?null:restore,icon:const Icon(Icons.cloud_download_outlined),label:const Text('استعادة نسخة الحساب')),
      if(remote!=null)TextButton.icon(onPressed:busy?null:deleteCloud,icon:const Icon(Icons.delete_outline),label:const Text('حذف نسخة التقدم السحابية')),
      if(CloudBackupApi.communityPilot)OutlinedButton.icon(onPressed:busy?null:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ConnectPilotPage(api:api))),icon:const Icon(Icons.people_outline),label:const Text('اسم المستخدم وطلبات الإضافة')),
      TextButton(onPressed:busy?null:()=>run(()async{await api.signOut();sent=false;remote=null;code.clear();}),child:const Text('تسجيل الخروج'))
    ],
    const SizedBox(height:15),caption('الحفظ السحابي يدوي في هذه المرحلة. لا تُحفظ رموز الدخول على القرص. تبقى جلسة الدخول في الذاكرة أثناء تشغيل التطبيق، وقد تنتهي صلاحيتها وتتطلب دخولًا جديدًا. لا يتغير تقدم الجهاز بمجرد تسجيل الدخول.')
  ]));
}


// Disabled by default; staging adult pilot only after backend and safety checks.
class ConnectPilotPage extends StatefulWidget{
 const ConnectPilotPage({super.key,required this.api});final CloudBackupApi api;
 @override State<ConnectPilotPage> createState()=>_ConnectPilotPageState();
}
class _ConnectPilotPageState extends State<ConnectPilotPage>{
 final username=TextEditingController(),target=TextEditingController();
 bool visible=false,busy=false,loaded=false,partner=false;int section=0;String accessNotice='لم يتم التحقق من عضوية المجتمع بعد.';String level='A1',language='de';List<Map<String,dynamic>> rows=[],compatible=[];
 @override void initState(){super.initState();WidgetsBinding.instance.addPostFrameCallback((_){if(mounted)refresh();});}
 @override void dispose(){username.dispose();target.dispose();super.dispose();}
 void notice(String value){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(value)));}
 Future<void> run(Future<void> Function() fn)async{
  if(busy)return;
  if(!CloudBackupApi.communityPilot||!widget.api.signedIn){
    setState((){loaded=false;rows=[];compatible=[];username.clear();target.clear();accessNotice='المجتمع غير متاح لهذا الحساب في التجربة المغلقة.';});return;
  }
  setState(()=>busy=true);
  try{
    if(!await widget.api.communityAccess()){
      if(mounted)setState((){loaded=false;rows=[];compatible=[];username.clear();target.clear();accessNotice='حسابك غير مصرح له بدخول تجربة المجتمع.';});
      return;
    }
    await fn();
  }catch(_){if(mounted)setState((){loaded=false;rows=[];compatible=[];username.clear();target.clear();accessNotice='تعذر التحقق أو تحميل البيانات. حاول مجددًا.';});}
  finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> refresh()=>run(()async{final p=await widget.api.profile(),r=await widget.api.requests(),matches=await widget.api.partners();if(!mounted)return;username.text=p?['username']?.toString()??'';visible=p?['discoverable']==true;partner=p?['partner_opt_in']==true;level=Learning.levels.contains(p?['practice_level'])?p!['practice_level'] as String:'A1';language=Learning.targets.contains(p?['practice_language'])?p!['practice_language'] as String:'de';setState((){rows=r;compatible=matches;loaded=true;accessNotice='تم التحقق من عضويتك في التجربة المغلقة.';});});
 Future<void> save()=>run(()async{await widget.api.saveProfile(username.text.trim(),visible,level:level,language:language,partner:partner);final matches=await widget.api.partners();if(mounted){compatible=matches;notice('تم حفظ اسم المستخدم وتفضيلات التدريب.');}});
 Future<void> request()=>run(()async{await widget.api.sendRequest(target.text.trim());final r=await widget.api.requests();if(mounted){target.clear();rows=r;notice('تمت معالجة طلب الإضافة؛ لا نؤكد وجود حساب بهذا الاسم.');}});
 Future<void> answer(int id,bool accept)=>run(()async{await widget.api.answerRequest(id,accept);final r=await widget.api.requests(),m=await widget.api.partners();if(mounted){rows=r;compatible=m;}});
 Future<void> blockUser(int id)async{final yes=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('حظر هذا المستخدم؟'),content:const Text('لن تظهر طلباته أو مطابقاته بعد الحظر.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('إلغاء')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('حظر'))]));if(yes!=true||!mounted)return;await run(()async{await widget.api.block(id);final r=await widget.api.requests(),m=await widget.api.partners();if(mounted){rows=r;compatible=m;}});}
 Future<void> reportUser(int id)async{final reason=await showDialog<String>(context:context,builder:(c)=>SimpleDialog(title:const Text('سبب الإبلاغ'),children:[for(final item in [('harassment','مضايقة'),('spam','رسائل مزعجة'),('unsafe_contact','تواصل غير آمن'),('other','سبب آخر')])SimpleDialogOption(onPressed:()=>Navigator.pop(c,item.$1),child:Text(item.$2))]));if(reason!=null&&mounted)await run(()async{await widget.api.report(id,reason);notice('تم إرسال البلاغ للمراجعة.');});}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('دائرة التعلّم'),actions:[IconButton(tooltip:'تحديث المجتمع',onPressed:busy?null:refresh,icon:const Icon(Icons.refresh))]),body:ListView(padding:const EdgeInsets.all(16),children:[
  const RebornSectionTitle(index:'07',label:'CONNECT',title:'دائرة التعلّم',subtitle:'تواصل اختياري مع شركاء التدريب المقبولين فقط.'),
  const SizedBox(height:12),
  panel(Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Icon(loaded?Icons.verified_user_outlined:Icons.lock_outline,color:teal),const SizedBox(width:10),Expanded(child:Text(accessNotice)),
  ]),color:mint),
  if(busy)const LinearProgressIndicator(),
  const SizedBox(height:12),
  if(!loaded)...[fullButton('تحميل الملف',busy?null:refresh),const SizedBox(height:8),caption('الدخول يتطلب حسابًا معتمدًا من الخادم. لا توجد اتصالات أو رسائل وهمية.')]
  else...[
   Wrap(spacing:8,runSpacing:6,children:[for(final e in ['ملفي','الطلبات','الشركاء'].asMap().entries)ChoiceChip(label:Text(e.value),selected:section==e.key,onSelected:busy?null:(_)=>setState(()=>section=e.key))]),
   const SizedBox(height:12),
   if(section==0)...[
   caption('اختر اسمًا مستعارًا. لا تعرض بريدك أو تقدمك الدراسي ولا تشارك رقم هاتفك.'),
   const SizedBox(height:10),
   TextField(controller:username,enabled:!busy,textDirection:TextDirection.ltr,maxLength:24,decoration:const InputDecoration(labelText:'اسم المستخدم (حروف لاتينية وأرقام و_)',border:OutlineInputBorder())),
   SwitchListTile(value:visible,onChanged:busy?null:(v)=>setState(()=>visible=v),title:const Text('السماح بطلب إضافتي باسمي الدقيق')),
   SwitchListTile(value:partner,onChanged:busy?null:(v)=>setState(()=>partner=v),title:const Text('مطابقة شركاء التدريب من اتصالاتي المقبولة فقط')),
   if(partner)...[DropdownButtonFormField<String>(value:level,items:Learning.levels.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:busy?null:(v)=>setState(()=>level=v??level),decoration:const InputDecoration(labelText:'مستوى التدريب')),DropdownButtonFormField<String>(value:language,items:Learning.targets.map((v)=>DropdownMenuItem(value:v,child:Text(v.toUpperCase()))).toList(),onChanged:busy?null:(v)=>setState(()=>language=v??language),decoration:const InputDecoration(labelText:'لغة التدريب'))],
   fullButton('حفظ الملف',busy?null:save),
   ],
   if(section==1)...[
   heading('إضافة شريك تعلّم'),caption('أرسل طلبًا باستخدام الاسم الدقيق فقط.'),const SizedBox(height:8),
   TextField(controller:target,enabled:!busy,textDirection:TextDirection.ltr,maxLength:24,decoration:const InputDecoration(labelText:'اسم المستخدم الدقيق',border:OutlineInputBorder())),
   fullButton('إرسال طلب إضافة',busy?null:request),const SizedBox(height:12),heading('طلباتي واتصالاتي'),
   if(rows.isEmpty)caption('لا توجد طلبات أو اتصالات حاليًا.'),
   ],
   if(section==2)...[
   heading('شركاء متوافقون'),if(compatible.isEmpty)caption('لا توجد اتصالات مقبولة متوافقة ومشاركة حاليًا.'),for(final p in compatible)ListTile(title:Text('@${p['username']}'),subtitle:Text('${p['practice_level']} · ${p['practice_language']}'),trailing:CloudBackupApi.chatPilot?IconButton(tooltip:'افتح المحادثة',icon:const Icon(Icons.chat_bubble_outline),onPressed:busy?null:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>PartnerChatPage(api:widget.api,threadId:p['request_id'] as int,username:p['username'] as String)));if(mounted)await refresh();}):null),
   if(!CloudBackupApi.chatPilot)caption('المحادثة النصية غير مفعلة في هذه النسخة.'),
   ],
   if(section==1)...[
   const SizedBox(height:10),for(final r in rows)Padding(padding:const EdgeInsets.only(bottom:8),child:glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('@${r['username']}'),caption(r['state']=='accepted'?'مقبول':r['state']=='declined'?'مرفوض':r['incoming']==true?'طلب وارد':'طلب مرسل'),if(r['incoming']==true&&r['state']=='pending')Row(children:[Expanded(child:OutlinedButton(onPressed:busy?null:()=>answer(r['request_id'] as int,false),child:const Text('رفض'))),const SizedBox(width:8),Expanded(child:fullButton('قبول',busy?null:()=>answer(r['request_id'] as int,true)))]),Wrap(children:[TextButton(onPressed:busy?null:()=>blockUser(r['request_id'] as int),child:const Text('حظر')),TextButton(onPressed:busy?null:()=>reportUser(r['request_id'] as int),child:const Text('إبلاغ'))])]))),
   ],
  ],
  const SizedBox(height:12),caption('المجتمع في مرحلة اختبار مغلقة. الدردشة تتطلب إذن الخادم؛ المكالمات والبث غير متاحين.')
 ]));
}
