part of 'main.dart';

// The endpoint and publishable key are public configuration, never admin secrets.
class CloudBackupApi{
  static const url=String.fromEnvironment('KHUTWA_CLOUD_URL');
  static const key=String.fromEnvironment('KHUTWA_CLOUD_PUBLIC_KEY');
  static bool get configured{
    final u=Uri.tryParse(url);
    return u!=null&&u.scheme=='https'&&u.host.endsWith('.supabase.co')&&u.path.isEmpty&&u.userInfo.isEmpty&&!u.hasQuery&&!u.hasFragment&&key.startsWith('sb_publishable_');
  }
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
  Future<void> signOut()async{try{if(signedIn)await request('POST','/auth/v1/logout?scope=local');}finally{_access=null;}}
  void clear(){_access=null;}
}
class CloudAccountPage extends StatefulWidget{
  const CloudAccountPage({super.key,required this.l});final Learning l;
  @override State<CloudAccountPage> createState()=>_CloudAccountPageState();
}
class _CloudAccountPageState extends State<CloudAccountPage>{
  final api=CloudBackupApi(),email=TextEditingController(),code=TextEditingController();
  bool busy=false,sent=false;String? pendingEmail;Map<String,dynamic>? remote;
  @override void dispose(){api.clear();email.dispose();code.dispose();super.dispose();}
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
      TextButton(onPressed:busy?null:()=>run(()async{await api.signOut();sent=false;remote=null;code.clear();}),child:const Text('تسجيل الخروج'))
    ],
    const SizedBox(height:15),caption('الحفظ السحابي يدوي في هذه المرحلة. لا تُحفظ رموز الدخول على الهاتف، وينتهي اتصال صفحة الحساب عند إغلاقها. لا يتغير تقدم الجهاز بمجرد تسجيل الدخول.')
  ]));
}
