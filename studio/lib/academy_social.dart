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
/// The same public 12-digit number is used for login and friend lookup.
/// Accept Arabic/Persian digits and visual grouping, never real phone prefixes.
String normalizeLinaNumber(String raw)=>raw.trim().replaceAllMapped(RegExp('[٠-٩۰-۹]'),(m){
  final n=m[0]!.codeUnitAt(0);
  return (n>=0x06f0?n-0x06f0:n-0x0660).toString();
}).replaceAll(RegExp(r'[\s-]'),'');
String linaNumberAlias(String raw){
  final number=normalizeLinaNumber(raw);
  if(!socialLinaId(number))throw const FormatException('Invalid Lina ID');
  // Reserved non-deliverable domain. This is an internal Auth identifier,
  // never a mailbox, never shown to a learner, and not a login secret.
  return '$number@lina.invalid';
}
bool validLinaPassword(String value)=>value.length>=12&&value.length<=128;
bool socialLookup(String s)=>socialUsername(s)||socialLinaId(normalizeLinaNumber(s));
bool socialUuid(String s)=>RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$').hasMatch(s);
class SocialFailure implements Exception{
  const SocialFailure(this.status);
  final int status;
}
typedef SocialRow=Map<String,dynamic>;
List<SocialRow> linaFilterFriends(List<SocialRow> rows,int filter)=>rows.where((r)=>switch(filter){
  1=>r['state']=='accepted',
  2=>r['state']=='pending'&&r['incoming']==true,
  3=>r['state']=='pending'&&r['incoming']==false,
  _=>true,
}).toList(growable:false);
List<SocialRow> socialRows(dynamic value){
  if(value is! List)throw const FormatException('Unexpected response');
  return value.map((v)=>Map<String,dynamic>.from(v as Map)).toList();
}
/// Only the current server-authorized page is retained in memory.
int? linaOlderMessageCursor(List<SocialRow> rows){
  if(rows.length<50)return null;
  final id=rows.first['message_id'];
  return id is int&&id>0?id:null;
}
bool linaIsSignal(Object? frame,String topic)=>frame is Map&&frame['topic']==topic&&frame['event']=='broadcast'&&frame['payload'] is Map&&frame['payload']['event']=='changed';

/// Private user-specific invalidation only. Message content always comes from RPC.
class LinaRealtimeSignal {
  LinaRealtimeSignal(this.uri,this.token,this.topic,this.onSignal,this.onState,{Future<WebSocket> Function(Uri)? connect}) : connect=connect??((uri)=>WebSocket.connect(uri.toString()));
  final Future<WebSocket> Function(Uri) connect;
  final Uri uri;
  final String token,topic;
  final VoidCallback onSignal;
  final ValueChanged<bool> onState;
  WebSocket? socket;
  Timer? heartbeat;
  bool closed=false,joined=false;
  int sequence=1;
  String? heartbeatRef;
  void frame(String event,String channel,Map<String,dynamic> payload,String ref){
    socket?.add(jsonEncode({'event':event,'topic':channel,'payload':payload,'ref':ref,'join_ref':channel==topic?'1':null}));
  }
  Future<void> start()async{
    try{
      final pending=connect(uri);
      // Close a connection that arrives after the deadline or disposal.
      unawaited(pending.then<void>((ws){if(closed)unawaited(ws.close());},onError:(Object _){}));
      final ws=await pending.timeout(const Duration(seconds:12));
      if(closed){await ws.close();return;}
      socket=ws;
      frame('phx_join',topic,{'config':{'private':true,'broadcast':{'ack':false,'self':false},'presence':{'enabled':false},'postgres_changes':[]},'access_token':token},'1');
      heartbeat=Timer.periodic(const Duration(seconds:20),(_){
        if(!joined||heartbeatRef!=null){close();return;}
        heartbeatRef='${++sequence}';
        try{frame('heartbeat','phoenix',{},heartbeatRef!);}catch(_){close();}
      });
      await for(final raw in ws.timeout(const Duration(seconds:45))){
        if(closed)break;
        if(raw is! String)continue;
        final parsed=jsonDecode(raw);
        if(parsed is! Map)continue;
        final event=parsed['event'],payload=parsed['payload'];
        if(parsed['topic']=='phoenix'&&event=='phx_reply'&&heartbeatRef!=null&&parsed['ref']==heartbeatRef){
          if(payload is! Map||payload['status']!='ok')break;
          heartbeatRef=null;continue;
        }
        if(parsed['topic']!=topic)continue;
        if(event=='phx_reply'&&parsed['ref']=='1'){
          if(payload is! Map||payload['status']!='ok')break;
          if(!joined){joined=true;onState(true);onSignal();}
        }else if(event=='phx_error'||event=='phx_close'){break;}
        else if(joined&&linaIsSignal(parsed,topic)){onSignal();}
      }
    }catch(_){/* no tokens or network error text logged */}
    finally{close();}
  }
  void close(){
    if(closed)return;
    closed=true;joined=false;heartbeatRef=null;heartbeat?.cancel();
    final ws=socket;socket=null;
    if(ws!=null)unawaited(ws.close());
    onState(false);
  }
}

class LinaSocialClient{
  LinaSocialClient():_http=HttpClient()..connectionTimeout=const Duration(seconds:12);
  final HttpClient _http;
  String? _token,userId;
  bool get signedIn=>_token!=null&&userId!=null;
  LinaRealtimeSignal? privateSignal(VoidCallback onSignal,ValueChanged<bool> onState){
    if(!linaSocialConfigured||!signedIn||_token==null||userId==null||!socialUuid(userId!))return null;
    final uri=Uri.parse(_socialUrl).replace(scheme:'wss',path:'/realtime/v1/websocket',queryParameters:{'apikey':_socialKey,'vsn':'1.0.0'});
    return LinaRealtimeSignal(uri,_token!,'realtime:lina-user:$userId',onSignal,onState);
  }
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
    acceptSession(r);
  }
  Future<void> signInNumber(String number,String password)async{
    final alias=linaNumberAlias(number);
    if(!validLinaPassword(password))throw const FormatException('Invalid password');
    clear();
    final r=await call('POST','/auth/v1/token',query:{'grant_type':'password'},body:{'email':alias,'password':password},auth:false);
    acceptSession(r);
  }
  void acceptSession(dynamic r){
    if(r is! Map||r['access_token'] is! String||(r['access_token'] as String).isEmpty||r['user'] is! Map)throw const FormatException('Missing session');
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
    await rpc('request_learner',{'exact_username':socialUsername(name)?name:normalizeLinaNumber(name)});
  }
  Future<void> reply(int id,bool accept)async{await rpc('answer_learner_request',{'request_id':id,'accept':accept});}
  Future<List<SocialRow>> messages(int thread,{bool room=false,int? beforeId})async{
    if(beforeId!=null&&beforeId<=0)throw const FormatException('Invalid message cursor');
    try{
      final rows=socialRows(await rpc(room?'read_learning_room':'read_partner_messages',{(room?'room':'thread_id'):thread,'before_id':beforeId}));
      return rows.reversed.toList();
    }on SocialFailure catch(e){
      // The existing access-check RPCs raise "unavailable" (PostgREST 400).
      // Treat a rejected read as unavailable; never keep stale chat content.
      if(e.status==400)throw const SocialFailure(403);
      rethrow;
    }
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
  if(e is FormatException)return 'تحقق من صيغة البيانات المدخلة وحاول مرة أخرى.';
  if(e is TimeoutException||e is SocketException)return 'تعذر الوصول إلى الخادم. تحقق من اتصال الإنترنت وحاول مرة أخرى.';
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
  final email=TextEditingController(),otp=TextEditingController(),username=TextEditingController(),search=TextEditingController(),number=TextEditingController(),password=TextEditingController();
  bool sent=false,busy=false,allowed=false,legacyEmail=false,hidePassword=true;
  DateTime? resendAfter;
  Timer? resendTimer;
  bool get canResend=>resendAfter==null||!DateTime.now().isBefore(resendAfter!);
  int get resendSeconds=>resendAfter==null?0:math.max(0,resendAfter!.difference(DateTime.now()).inSeconds+1);
  String? verifiedEmail;
  SocialRow? profile;
  List<SocialRow> friends=[],rooms=[];
  int friendFilter=0;
  String status='',level='A1';
  bool get participating=>profile?['partner_opt_in']==true&&profile?['discoverable']==true;
  @override void dispose(){resendTimer?.cancel();api.dispose();for(final c in [email,otp,username,search,number,password]){c.dispose();}super.dispose();}
  void reset(){friendFilter=0;resendTimer?.cancel();resendAfter=null;allowed=false;profile=null;friends=[];rooms=[];sent=false;verifiedEmail=null;otp.clear();email.clear();username.clear();search.clear();number.clear();password.clear();legacyEmail=false;hidePassword=true;status='';}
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
  Future<void> loginByNumber()async{
    final id=normalizeLinaNumber(number.text);
    if(!socialLinaId(id)||!validLinaPassword(password.text)){
      if(mounted)setState(()=>status='أدخل رقم لينا من 12 خانة وكلمة مرور من 12 حرفًا على الأقل.');
      return;
    }
    bool authenticated=false;
    try{
      await api.signInNumber(id,password.text);
      authenticated=true;
      password.clear();
      if(!mounted)return;
      await load();
      if(!mounted)return;
      if(!allowed||profile==null||'${profile!['lina_id']}'!=id){
        api.clear();
        setState((){allowed=false;profile=null;friends=[];rooms=[];status='هذا الحساب غير مفعّل ضمن تجربة لينا. تواصل مع المشرف.';});
        return;
      }
      setState(()=>status='أهلًا بك في مجتمع لينا.');
    }catch(e){
      // A profile lookup failure must not leave a partially signed-in user.
      api.clear();
      if(mounted)setState((){
        allowed=false;profile=null;friends=[];rooms=[];
        status=!authenticated&&e is SocialFailure&&[400,401,422].contains(e.status)
          ?'رقم لينا أو كلمة المرور غير صحيحين، أو لم يتم تفعيل الحساب.'
          :socialError(e);
      });
    }finally{password.clear();}
  }
  Future<void> requestCode(String address)async{
    if(!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(address)||address.length>254)throw const FormatException('Email');
    if(!canResend)return;
    if(address.toLowerCase().endsWith('@lina.invalid'))throw const FormatException('Internal ID');
    try{await api.sendCode(address);}on SocialFailure catch(e){
      if(e.status==400||e.status==422){if(mounted)setState(()=>status='لم يتوفر تسجيل الدخول بالبريد. استخدم رقم لينا المخصص لك أو تواصل مع المشرف.');return;}
      rethrow;
    }
    if(!mounted)return;
    setState((){sent=true;verifiedEmail=address;resendAfter=DateTime.now().add(const Duration(seconds:60));status='إذا كان بريدك ضمن المدعوين فستصلك رسالة رمز الدخول.';});
    resendTimer?.cancel();
    resendTimer=Timer.periodic(const Duration(seconds:1),(timer){if(!mounted||canResend){timer.cancel();}if(mounted)setState((){});});
  }
  Future<void> confirm()async{
    final address=verifiedEmail;
    if(address==null||!RegExp(r'^\d{6,10}$').hasMatch(otp.text.trim()))throw const FormatException('Invalid code');
    await api.verify(address,otp.text.trim());if(!mounted)return;
    resendTimer?.cancel();otp.clear();setState((){profile=null;allowed=false;friends=[];rooms=[];status='تم التحقق من البريد.';});await load();
  }
  Future<void> openChat(int thread,String name,{bool room=false})async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>LinaChatPage(api:api,thread:thread,name:name,room:room)));
    if(mounted)await run(load);
  }
  Future<void> block(int id)async{
    final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('حظر المستخدم؟'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('إلغاء')),TextButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('حظر'))]));
    if(yes==true&&mounted)await run(()async{await api.block(id);await load();});
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Lina Social')),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
    LinaCoach(title:'مجتمع لينا',message:linaSocialConfigured?'اختبار مغلق للبالغين المدعوين. رقم لينا هو هويتك داخل المجتمع، وليس رقم هاتفك.':'الحسابات والدردشة غير مفعلة في هذه النسخة. يمكنك الاستمرار بالتعلّم دون حساب.',mood:'welcome'),
    if(!linaSocialConfigured)...[
      const SizedBox(height:12),GlassPanel(child:Column(children:[const Icon(Icons.lock_outline,size:40),heading('الخدمة مغلقة مؤقتًا'),caption('لا نطلب بريدك ولا نرسل أي بيانات حتى يتم التحقق من الخادم.')])),
    ]else if(!api.signedIn)...[
      const SizedBox(height:12),
      if(!legacyEmail)...[
        heading('رقم لينا الخاص بك'),
        caption('رقم فريد من 12 خانة، تحصل عليه عند تفعيل حسابك.'),
        TextField(key:const ValueKey('lina-login-number'),controller:number,enabled:!busy,keyboardType:TextInputType.number,autocorrect:false,enableSuggestions:false,textDirection:TextDirection.ltr,decoration:const InputDecoration(hintText:'1234 5678 9012',labelText:'Lina ID',border:OutlineInputBorder(),prefixIcon:Icon(Icons.dialpad))),
        const SizedBox(height:12),
        TextField(key:const ValueKey('lina-login-password'),controller:password,enabled:!busy,obscureText:hidePassword,autocorrect:false,enableSuggestions:false,textDirection:TextDirection.ltr,decoration:InputDecoration(labelText:'كلمة المرور',border:const OutlineInputBorder(),prefixIcon:const Icon(Icons.lock_outline),suffixIcon:IconButton(tooltip:hidePassword?'إظهار كلمة المرور':'إخفاء كلمة المرور',onPressed:busy?null:()=>setState(()=>hidePassword=!hidePassword),icon:Icon(hidePassword?Icons.visibility_outlined:Icons.visibility_off_outlined)))),
        const SizedBox(height:12),
        PrismAction(label:'دخول برقم لينا',icon:Icons.login,onTap:busy?null:()=>run(loginByNumber)),
        caption('ليس لديك رقم؟ اطلب تفعيل حسابك التجريبي من المشرف. التعلم لا يتطلب حسابًا.'),
        TextButton(onPressed:busy?null:()=>setState((){legacyEmail=true;status='';password.clear();}),child:const Text('لدي دعوة بريد قديمة')),
      ]else...[
      heading('البريد الإلكتروني'),
      Semantics(label:'حقل البريد الإلكتروني',child:TextField(controller:email,enabled:!busy&&!sent,keyboardType:TextInputType.emailAddress,autocorrect:false,enableSuggestions:false,textDirection:TextDirection.ltr,decoration:const InputDecoration(hintText:'name@example.com',border:OutlineInputBorder()))),
      caption('استخدم البريد الذي دُعيت به. لا تحتاج إلى كلمة مرور.'),
      if(sent)TextField(controller:otp,enabled:!busy,keyboardType:TextInputType.number,autocorrect:false,enableSuggestions:false,decoration:const InputDecoration(labelText:'رمز البريد')),
      PrismAction(label:sent?'تحقق من الرمز':'أرسل رمز الدخول',icon:Icons.mail_outline,onTap:busy?null:()=>run(()async{
        if(sent){await confirm();return;}
        final address=email.text.trim();
        await requestCode(address);
      })),
      if(sent)TextButton(onPressed:busy||!canResend?null:()=>run(()=>requestCode(verifiedEmail!)),child:Text(canResend?'إعادة إرسال الرمز':'إعادة الإرسال بعد $resendSeconds ثانية')),
      if(sent)TextButton(onPressed:busy?null:()=>setState((){reset();legacyEmail=true;}),child:const Text('استخدم بريدًا آخر')),
      TextButton(onPressed:busy?null:()=>setState(reset),child:const Text('العودة إلى رقم لينا')),
      ],
    ]else...[
      TextButton(onPressed:busy?null:()=>run(()async{try{await api.signOut();}finally{if(mounted)setState(reset);}}),child:const Text('تسجيل الخروج')),
      if(allowed)GlassPanel(child:ListTile(title:const Text('Lina AI'),subtitle:caption('مدرس ذكي · خدمة تجريبية تحتاج تفعيل المالك'),leading:const Icon(Icons.auto_awesome_outlined),onTap:busy?null:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyAiPage(api:api,level:widget.l?.level??'A1',l:widget.l))))),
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
        GlassPanel(child:Column(children:[heading('@${profile!['username']}'),caption('رقم لينا الخاص بك · Lina ID'),SelectableText('${profile!['lina_id']}',textDirection:TextDirection.ltr,style:const TextStyle(fontSize:25,fontWeight:FontWeight.bold)),TextButton.icon(key:const ValueKey('copy-lina-id'),onPressed:()=>Clipboard.setData(ClipboardData(text:'${profile!['lina_id']}')),icon:const Icon(Icons.copy),label:const Text('انسخ رقم لينا')),caption('رقم داخلي للمشاركة وإضافة الأصدقاء. كلمة المرور وحدها سرية.'),caption('مستوى المحادثة: ${profile!['practice_level']??'غير محدد'}'),
          SwitchListTile(title:const Text('أرغب في التواصل مع شركاء التعلم'),subtitle:caption('يتيح طلبات الصداقة بالاسم أو رقم لينا وغرف مستواك. يمكنك إيقافه.'),value:participating,onChanged:busy?null:(v)=>run(()async{await api.setParticipation(v);await load();})),
          TextButton.icon(onPressed:()=>Clipboard.setData(ClipboardData(text:'${profile!['username']}')),icon:const Icon(Icons.copy),label:const Text('انسخ اسم المستخدم'))])),
        if(participating)...[
          TextField(controller:search,enabled:!busy,decoration:const InputDecoration(labelText:'رقم لينا (12 خانة) أو اسم المستخدم'),textDirection:TextDirection.ltr),
          PrismAction(label:'أرسل طلب صداقة',icon:Icons.person_add,onTap:busy?null:()=>run(()async{await api.requestFriend(search.text.trim().toLowerCase());await load();if(mounted)setState(()=>status='تمت معالجة الطلب. سيظهر في القائمة إن كان متاحًا.');})),
        ],
        Row(children:[Expanded(child:heading('الأصدقاء والطلبات')),IconButton(tooltip:'حدّث القائمة',onPressed:busy?null:()=>run(load),icon:const Icon(Icons.refresh))]),
        Wrap(spacing:6,runSpacing:4,children:[
          for(final entry in ['الكل','الأصدقاء','طلبات واردة','طلبات صادرة'].indexed)
            ChoiceChip(label:Text(entry.$2),selected:friendFilter==entry.$1,onSelected:busy?null:(_)=>setState(()=>friendFilter=entry.$1)),
        ]),
        const SizedBox(height:8),
        for(final f in linaFilterFriends(friends,friendFilter))GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Text('@${f['username']}'),
          caption(f['state']=='accepted'?'صديق':f['state']=='declined'?'مرفوض':f['incoming']==true?'طلب وارد':'بانتظار الموافقة'),
          if(participating&&f['state']=='pending'&&f['incoming']==true)Wrap(children:[TextButton(onPressed:busy?null:()=>run(()async{await api.reply(f['request_id'] as int,true);await load();}),child:const Text('قبول')),TextButton(onPressed:busy?null:()=>run(()async{await api.reply(f['request_id'] as int,false);await load();}),child:const Text('رفض'))]),
          if(participating&&f['state']=='accepted')TextButton.icon(onPressed:busy?null:()=>openChat(f['request_id'] as int,'@${f['username']}'),icon:const Icon(Icons.chat_bubble_outline),label:const Text('افتح المحادثة')),
          TextButton(onPressed:busy?null:()=>block(f['request_id'] as int),child:const Text('حظر')),
        ])),
        if(linaFilterFriends(friends,friendFilter).isEmpty)caption('لا توجد عناصر في هذه القائمة.'),
        if(participating)...[
          GlassPanel(child:ListTile(title:const Text('Lina Online Cup'),subtitle:caption('بطولة أسبوعية تجريبية حسب المستوى'),leading:const Icon(Icons.emoji_events_outlined),onTap:busy?null:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyOnlineCup(api:api))))),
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
class LinaChatPage extends StatefulWidget{
  const LinaChatPage({super.key,required this.api,required this.thread,required this.name,this.room=false});
  final LinaSocialClient api;
  final int thread;
  final String name;
  final bool room;
  @override State<LinaChatPage> createState()=>_LinaChatState();
}
class _LinaChatState extends State<LinaChatPage> with WidgetsBindingObserver{
  final message=TextEditingController();List<SocialRow> rows=[];bool busy=false,blocked=false;String status='';
  Timer? polling;
  LinaRealtimeSignal? signal;
  bool live=false,disposed=false;
  int revision=0;
  bool fetching=false,disconnected=false,signalPending=false;
  int? beforeId;
  bool get canSend=>beforeId==null&&!busy&&!blocked&&widget.api.signedIn&&message.text.trim().isNotEmpty;
  int? get olderCursor=>linaOlderMessageCursor(rows);
  @override void initState(){
    super.initState();WidgetsBinding.instance.addObserver(this);unawaited(refresh());
    WidgetsBinding.instance.addPostFrameCallback((_){if(mounted&&WidgetsBinding.instance.lifecycleState==AppLifecycleState.resumed&&ModalRoute.of(context)?.isCurrent==true)connectSignal();});
    polling=Timer.periodic(const Duration(seconds:5),(_)async{
      if(!mounted)return;
      if(blocked||!widget.api.signedIn||WidgetsBinding.instance.lifecycleState!=AppLifecycleState.resumed||ModalRoute.of(context)?.isCurrent!=true){stopSignal();return;}
      if(signal==null||signal!.closed)connectSignal();
      await poll();
    });
  }
  void connectSignal(){
    if(disposed||blocked||!widget.api.signedIn||signal!=null&&!signal!.closed)return;
    signal=widget.api.privateSignal(()=>unawaited(poll(fromSignal:true)),(value){if(mounted&&!disposed)setState(()=>live=value);});
    final connection=signal;
    if(connection!=null)unawaited(connection.start());
  }
  void stopSignal(){final old=signal;signal=null;old?.close();}
  Future<void> poll({bool fromSignal=false})async{
      if(!mounted||disposed||blocked||WidgetsBinding.instance.lifecycleState!=AppLifecycleState.resumed||ModalRoute.of(context)?.isCurrent!=true)return;
      if(busy||fetching){if(fromSignal)signalPending=true;return;}
      signalPending=false;
      final ticket=revision;
      fetching=true;
      try{
        final data=await widget.api.messages(widget.thread,room:widget.room,beforeId:beforeId);
        if(mounted&&!blocked&&ticket==revision)setState((){rows=data;disconnected=false;});
      }catch(e){if(mounted&&ticket==revision)handleChatError(e);}
      finally{fetching=false;if(signalPending&&!busy&&!blocked&&mounted)unawaited(poll());}
  }
  @override void didChangeAppLifecycleState(AppLifecycleState state){
    if(state!=AppLifecycleState.resumed){stopSignal();return;}
    if(mounted&&!blocked&&ModalRoute.of(context)?.isCurrent==true){connectSignal();unawaited(poll());}
  }
  @override void dispose(){disposed=true;WidgetsBinding.instance.removeObserver(this);polling?.cancel();stopSignal();message.dispose();super.dispose();}
  void handleChatError(Object e){
    if(!mounted)return;
    setState((){
      disconnected=true;
      if(e is SocialFailure&&(e.status==401||e.status==403)){
        rows=[];message.clear();blocked=true;status=socialError(e);polling?.cancel();
      }else{status=socialError(e);}
    });
    if(blocked)stopSignal();
  }
  Future<void> run(Future<void> Function() action)async{
    if(busy||blocked)return;revision++;setState((){busy=true;status='';});
    try{await action();}catch(e){handleChatError(e);}
    finally{if(mounted){setState(()=>busy=false);if(signalPending&&!fetching&&!blocked)unawaited(poll());}}
  }
  Future<void> loadPage(int? cursor)async{
    final data=await widget.api.messages(widget.thread,room:widget.room,beforeId:cursor);
    if(mounted&&!blocked)setState((){rows=data;beforeId=cursor;disconnected=false;});
  }
  Future<void> load()=>loadPage(beforeId);
  Future<void> latest()=>run(()=>loadPage(null));
  Future<void> older()async{
    final cursor=olderCursor;
    if(cursor!=null)await run(()=>loadPage(cursor));
  }
  Future<void> sendMessage()async{
    if(!canSend)return;
    final body=message.text.trim();
    await run(()async{
      await widget.api.send(widget.thread,body,room:widget.room);
      if(!mounted)return;
      message.clear();
      try{await load();}
      catch(e){
        handleChatError(e);
        if(mounted&&!blocked)setState(()=>status='أُرسلت الرسالة، لكن تعذّر تحديث القائمة.');
      }
    });
  }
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
      else{await widget.api.block(widget.thread);if(mounted){setState((){blocked=true;rows=[];message.clear();status='تم الحظر.';});polling?.cancel();stopSignal();}}
    });
  }
  @override Widget build(BuildContext context){
    final scheme=Theme.of(context).colorScheme;
    return Scaffold(appBar:AppBar(title:Text(widget.name),actions:[
      IconButton(tooltip:'تحديث الرسائل',onPressed:busy||blocked?null:refresh,icon:const Icon(Icons.refresh)),
      if(!widget.room)IconButton(tooltip:'حظر',onPressed:busy||blocked?null:()=>block(),icon:const Icon(Icons.block)),
    ]),body:GlassBackdrop(child:SafeArea(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Padding(padding:const EdgeInsets.fromLTRB(16,8,16,4),child:caption(blocked?'المحادثة غير متاحة':disconnected?'تعذّر التحديث، نحاول مجددًا':beforeId!=null?'رسائل سابقة · عد إلى الأحدث للإرسال':live?'آخر 50 رسالة · اتصال لحظي مع مزامنة احتياطية':'آخر 50 رسالة · تحديث تلقائي كل 5 ثوانٍ')),
      if(!blocked)Padding(padding:const EdgeInsets.symmetric(horizontal:12),child:Wrap(spacing:6,children:[
        if(olderCursor!=null)TextButton.icon(onPressed:busy?null:older,icon:const Icon(Icons.history),label:const Text('رسائل أقدم')),
        if(beforeId!=null)TextButton.icon(onPressed:busy?null:latest,icon:const Icon(Icons.arrow_downward),label:const Text('أحدث الرسائل')),
      ])),
      if(busy)const LinearProgressIndicator(),
      Expanded(child:rows.isEmpty?Center(child:Padding(padding:const EdgeInsets.all(16),child:Text(blocked?'لا يمكن عرض المحادثة.':busy?'جاري تحميل الرسائل…':beforeId!=null?'لا توجد رسائل أقدم.':'لا توجد رسائل بعد. ابدأ بتحية تعليمية.'))):
        ListView.builder(reverse:true,padding:const EdgeInsets.fromLTRB(12,8,12,8),itemCount:rows.length,itemBuilder:(context,i){
          final r=rows[rows.length-1-i],mine=r['mine']==true;
          return Align(alignment:mine?AlignmentDirectional.centerEnd:AlignmentDirectional.centerStart,child:Padding(
            padding:const EdgeInsets.symmetric(vertical:4),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:440),
              child:Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(
                color:mine?scheme.primaryContainer:scheme.surfaceContainerHigh,borderRadius:BorderRadius.circular(18)),
                child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
                  if(widget.room&&r['username']!=null)caption('${r['username']}'),
                  Text('${r['body']}',style:TextStyle(color:mine?scheme.onPrimaryContainer:scheme.onSurface)),
                  if(!mine)Wrap(children:[TextButton(onPressed:busy?null:()=>report(r),child:const Text('إبلاغ')),if(widget.room)TextButton(onPressed:busy?null:()=>block(r),child:const Text('حظر'))]),
                ])))));
        })),
      if(status.isNotEmpty)Padding(padding:const EdgeInsets.symmetric(horizontal:16,vertical:6),child:Text(status,style:TextStyle(color:scheme.onSurfaceVariant))),
      if(!blocked&&beforeId==null)Material(color:scheme.surface,child:Padding(padding:const EdgeInsets.fromLTRB(8,8,8,4),child:Row(crossAxisAlignment:CrossAxisAlignment.center,children:[
        PopupMenuButton<String>(tooltip:'عبارات ألمانية جاهزة',enabled:!busy,icon:const Icon(Icons.auto_awesome_outlined),
          onSelected:(phrase)=>setState(()=>message.value=TextEditingValue(text:phrase,selection:TextSelection.collapsed(offset:phrase.length))),
          itemBuilder:(_)=>[for(final phrase in ['Hallo! Wie geht’s?','Wollen wir zusammen üben?','Kannst du mir ein Beispiel geben?'])PopupMenuItem(value:phrase,child:Text(phrase,textDirection:TextDirection.ltr))]),
        Expanded(child:TextField(controller:message,enabled:!busy,maxLength:widget.room?500:1000,minLines:1,maxLines:3,onChanged:(_)=>setState((){}),
          decoration:const InputDecoration(labelText:'رسالتك',border:OutlineInputBorder(),isDense:true))),
        const SizedBox(width:6),
        IconButton.filled(tooltip:'إرسال',onPressed:canSend?sendMessage:null,icon:const Icon(Icons.send)),
      ]))),
    ]))));
  }
}
