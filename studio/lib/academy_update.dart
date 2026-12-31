part of 'main.dart';

const _updateEndpoint=String.fromEnvironment('LINA_UPDATE_POLICY_URL');
const _updateChannel=MethodChannel('khutwa/update');
const linaUpdateCacheKey='studio.lina.update.policy.v1';
const _updateCacheAge=Duration(hours:24);
bool validLinaUpdateEndpoint(String value){
  final uri=Uri.tryParse(value);
  return uri!=null&&uri.scheme=='https'&&uri.host.isNotEmpty&&uri.userInfo.isEmpty&&!uri.hasPort&&uri.path.isNotEmpty&&uri.path!='/'&&!uri.hasQuery&&!uri.hasFragment;
}
bool get linaUpdateConfigured=>validLinaUpdateEndpoint(_updateEndpoint);

class LinaUpdatePolicy{
  const LinaUpdatePolicy(this.packageId,this.minimum,this.latest);
  final String packageId;
  final int minimum,latest;
  bool requires(int installed)=>installed<minimum;
  static LinaUpdatePolicy? parse(dynamic data,String packageId){
    if(data is! Map||data['schema']!=1||data['package_id']!=packageId||data['available_to_all']!=true)return null;
    final min=data['min_supported_version_code'],latest=data['latest_version_code'];
    if(min is! int||latest is! int||min<1||latest<min||latest>2100000000)return null;
    return LinaUpdatePolicy(packageId,min,latest);
  }
}
LinaUpdatePolicy? linaCachedUpdate(dynamic data,String endpoint,String packageId,DateTime now){
  if(data is! Map||data['endpoint']!=endpoint||data['checked_at'] is! String)return null;
  final checked=DateTime.tryParse(data['checked_at'] as String);
  if(checked==null||checked.isAfter(now)||now.difference(checked)>=_updateCacheAge)return null;
  return LinaUpdatePolicy.parse(data['policy'],packageId);
}
class LinaUpdateStatus{
  const LinaUpdateStatus(this.installed,this.policy);
  final int installed;
  final LinaUpdatePolicy policy;
  bool get required=>policy.requires(installed);
}
Future<dynamic> _linaFetchUpdatePolicy(Uri uri)async{
  final http=HttpClient()..connectionTimeout=const Duration(seconds:5);
  try{
    final req=await http.getUrl(uri).timeout(const Duration(seconds:5));
    req.followRedirects=false;
    req.headers.set(HttpHeaders.acceptHeader,'application/json');
    req.headers.set(HttpHeaders.cacheControlHeader,'no-cache');
    final res=await req.close().timeout(const Duration(seconds:5));
    if(res.statusCode!=200||res.contentLength>16384)throw const FormatException('Policy unavailable');
    final bytes=<int>[];
    await for(final chunk in res.timeout(const Duration(seconds:5))){
      if(bytes.length+chunk.length>16384)throw const FormatException('Policy too large');
      bytes.addAll(chunk);
    }
    return jsonDecode(utf8.decode(bytes));
  }finally{http.close(force:true);}
}
Future<LinaUpdateStatus?> linaCheckUpdate(Learning learning)async{
  if(!linaUpdateConfigured)return null;
  try{
    final info=await _updateChannel.invokeMapMethod<String,dynamic>('version').timeout(const Duration(seconds:3));
    final id=info?['package'],version=info?['versionCode'];
    if(id is! String||version is! int||version<1)return null;
    try{
      final raw=await _linaFetchUpdatePolicy(Uri.parse(_updateEndpoint)).timeout(const Duration(seconds:8));
      final policy=LinaUpdatePolicy.parse(raw,id);
      if(policy==null)throw const FormatException('Invalid update policy');
      try{
        await learning.prefs.setString(linaUpdateCacheKey,jsonEncode({'endpoint':_updateEndpoint,'checked_at':DateTime.now().toUtc().toIso8601String(),'policy':raw}));
      }catch(_){/* Valid online decision still applies. */}
      return LinaUpdateStatus(version,policy);
    }catch(_){
      final cache=learning.prefs.getString(linaUpdateCacheKey);
      if(cache==null)return null;
      final policy=linaCachedUpdate(jsonDecode(cache),_updateEndpoint,id,DateTime.now().toUtc());
      return policy==null?null:LinaUpdateStatus(version,policy);
    }
  }catch(_){return null;}
}
Future<bool> linaOpenUpdateStore()async{
  try{return await _updateChannel.invokeMethod<bool>('openStore')==true;}catch(_){return false;}
}

/// Wrap the whole Navigator, not a dismissible dialog. The child remains mounted
/// so navigation state and local study progress are not reset by an update check.
class LinaUpdateGate extends StatefulWidget{
  const LinaUpdateGate({super.key,required this.child,required this.check,required this.openStore});
  final Widget child;
  final Future<LinaUpdateStatus?> Function() check;
  final Future<bool> Function() openStore;
  @override State<LinaUpdateGate> createState()=>_LinaUpdateGateState();
}
class _LinaUpdateGateState extends State<LinaUpdateGate> with WidgetsBindingObserver{
  bool checking=true,busy=false,opening=false;
  LinaUpdateStatus? status;
  String error='';
  @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);unawaited(refresh());}
  @override void dispose(){WidgetsBinding.instance.removeObserver(this);super.dispose();}
  @override void didChangeAppLifecycleState(AppLifecycleState state){if(state==AppLifecycleState.resumed)unawaited(refresh());}
  Future<void> refresh()async{
    if(busy)return;
    setState((){busy=true;error='';});
    LinaUpdateStatus? next;
    try{next=await widget.check();}catch(_){next=null;}
    if(!mounted)return;
    setState((){status=next;checking=false;busy=false;});
  }
  Future<void> open()async{
    if(opening||busy)return;setState(()=>opening=true);
    bool ok=false;try{ok=await widget.openStore();}catch(_){}
    if(mounted)setState((){opening=false;if(!ok)error='تعذّر فتح المتجر. حاول مجددًا أو افتح Google Play من جهازك.';});
  }
  @override Widget build(BuildContext context){
    final required=status?.required==true,locked=checking||required;
    return Stack(fit:StackFit.expand,children:[
      Offstage(offstage:locked,child:TickerMode(enabled:!locked,child:ExcludeFocus(excluding:locked,child:widget.child))),
      if(locked)Material(color:cream,child:SafeArea(child:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[
        brandLogo(size:92),
        const SizedBox(height:18),
        if(checking)...[
          const CircularProgressIndicator(),
          const SizedBox(height:16),
          heading('نتحقق من إصدار التطبيق'),
        ]else...[
          const Icon(Icons.system_update_alt,size:48,color:teal),
          heading('التحديث مطلوب'),
          const SizedBox(height:12),
          const Text('ثبّت أحدث نسخة متاحة من Google Play لمتابعة استخدام خطوة لينا. لا تحذف التطبيق حتى تحتفظ بتقدمك.',textAlign:TextAlign.center),
          const SizedBox(height:16),
          fullButton(opening?'جارٍ فتح المتجر':'حدّث الآن',opening||busy?null:open,icon:Icons.system_update_alt),
          TextButton(onPressed:busy||opening?null:refresh,child:const Text('إعادة التحقق')),
          if(busy)const LinearProgressIndicator(),
          if(error.isNotEmpty)Text(error,textAlign:TextAlign.center),
        ],
      ]))))),
    ]);
  }
}
