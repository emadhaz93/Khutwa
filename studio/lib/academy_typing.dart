part of 'main.dart';

enum TypingMode { copy, missing, recall, listen, race }
String typingModeLabel(TypingMode mode)=>switch(mode){
  TypingMode.copy=>'نسخ النموذج',
  TypingMode.missing=>'الأحرف الناقصة',
  TypingMode.recall=>'استرجاع من الذاكرة',
  TypingMode.listen=>'الإملاء السمعي',
  TypingMode.race=>'سباق الكتابة',
};
String typingKind(TypingMode mode)=>'typing_${mode.name}';
/// Orthography exercise: preserve German letters, case and punctuation.
String typingClean(String s)=>s.trim().replaceAll(RegExp(r'\s+'),' ');
bool typingMatches(String expected,String actual)=>typingClean(expected)==typingClean(actual);
class TypingItem{
  const TypingItem(this.id,this.de,this.ar);
  final String id,de,ar;
}
List<TypingItem> typingItems(Learning l,String level,bool sentences){
  final seen=<String>{},out=<TypingItem>[];
  for(final u in l.forLevel(level)){
    for(final pair in sentences?u.pairs:u.words){
      if(pair.length<2)continue;
      final de=typingClean(pair[0]),ar=pair[1].trim();
      if(de.isEmpty||ar.isEmpty||de.length>180||!seen.add(de))continue;
      final id='$level:${sentences?'sentence':'word'}:${base64Url.encode(utf8.encode(de))}';
      out.add(TypingItem(id,de,ar));
    }
  }
  return out;
}
List<TypingItem> typingQueue(Learning l,String level,bool sentences,TypingMode mode){
  final pool=typingItems(l,level,sentences);
  return [
    ...pool.where((x)=>academyLastAnswer(l,typingKind(mode),x.id)==false),
    ...pool.where((x)=>academyLastAnswer(l,typingKind(mode),x.id)==null),
    ...pool.where((x)=>academyLastAnswer(l,typingKind(mode),x.id)==true),
  ].take(5).toList();
}
String typingMask(String source){
  int letters=0;
  final chars=source.characters.toList();
  final masked=chars.map((c){
    if(!RegExp(r'[A-Za-zÄÖÜäöüßẞ]').hasMatch(c))return c;
    letters++;
    return letters%3==2?'□':c;
  }).toList();
  if(!masked.contains('□')){
    final i=chars.indexWhere((c)=>RegExp(r'[A-Za-zÄÖÜäöüßẞ]').hasMatch(c));
    if(i>=0)masked[i]='□';
  }
  return masked.join();
}
/// First differing grapheme, not an automatic grammar or meaning judgment.
String typingDifference(String expected,String actual){
  final a=typingClean(expected).characters.toList(),b=typingClean(actual).characters.toList();
  int i=0;
  while(i<a.length&&i<b.length&&a[i]==b[i])i++;
  if(i==a.length&&i==b.length)return '';
  if(i==a.length)return 'يوجد نص زائد بعد الموضع $i.';
  final wanted=a[i]==' '?'مسافة':a[i];
  if(i==b.length)return 'الكتابة ناقصة عند الموضع ${i+1}؛ الحرف المتوقع: $wanted.';
  final got=b[i]==' '?'مسافة':b[i];
  return 'أول اختلاف في الموضع ${i+1}: كتبت «$got» والمطلوب «$wanted».';
}
class AcademyTypingHub extends StatefulWidget{
  const AcademyTypingHub({super.key,required this.l});
  final Learning l;
  @override State<AcademyTypingHub> createState()=>_AcademyTypingHubState();
}
class _AcademyTypingHubState extends State<AcademyTypingHub>{
  late String level=widget.l.level;
  bool sentences=false;
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Lina Typing')),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
    LinaCoach(title:'تعلّم الألمانية بالكتابة',message:'ابدأ بالنظر إلى النموذج، ثم أكمل حروفه واكتبه من ذاكرتك. تدرب بلوحة مفاتيح هاتفك أو الحروف الألمانية المساعدة.',mood:'welcome'),
    const SizedBox(height:12),
    Wrap(spacing:6,children:[for(final v in Learning.levels)ChoiceChip(label:Text(v),selected:v==level,onSelected:(_)=>setState(()=>level=v))]),
    Wrap(spacing:8,children:[ChoiceChip(label:const Text('كلمات'),selected:!sentences,onSelected:(_)=>setState(()=>sentences=false)),ChoiceChip(label:const Text('جمل'),selected:sentences,onSelected:(_)=>setState(()=>sentences=true))]),
    for(final mode in TypingMode.values)Padding(padding:const EdgeInsets.only(top:8),child:GlassPanel(child:ListTile(
      leading:Icon(mode==TypingMode.copy?Icons.copy:mode==TypingMode.missing?Icons.extension_outlined:Icons.psychology_outlined),
      title:Text(typingModeLabel(mode)),
      subtitle:caption(switch(mode){TypingMode.copy=>'النموذج ظاهر طوال التدريب',TypingMode.missing=>'أكمل الحروف الناقصة واكتب النص بالكامل',TypingMode.recall=>'اقرأ ثم أخفِ النموذج واكتبه دون النظر',TypingMode.listen=>'استمع إلى صوت الجهاز ثم اكتب النص دون رؤيته',TypingMode.race=>'انسخ النص وقِس زمن الكتابة الفعلي ودقتها'}),
      trailing:const Icon(Icons.chevron_left),
      onTap:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyTypingPage(l:widget.l,level:level,sentences:sentences,mode:mode)));if(mounted)setState((){});},
    ))),
    const SizedBox(height:12),caption('التصحيح مطابق للنموذج: الحروف الكبيرة والصغيرة، علامات الترقيم، وä ö ü ß. قد تكون هناك صياغات أخرى صحيحة في التعبير الحر.'),
  ])));
}
class AcademyTypingPage extends StatefulWidget{
  const AcademyTypingPage({super.key,required this.l,required this.level,required this.sentences,required this.mode,this.items});
  final Learning l;
  final String level;
  final bool sentences;
  final TypingMode mode;
  final List<TypingItem>? items;
  @override State<AcademyTypingPage> createState()=>_AcademyTypingPageState();
}
class _AcademyTypingPageState extends State<AcademyTypingPage> with WidgetsBindingObserver{
  late List<TypingItem> items=widget.items??typingQueue(widget.l,widget.level,widget.sentences,widget.mode);
  final input=TextEditingController();
  int at=0,score=0;
  bool hidden=false,busy=false,done=false,heard=false,playing=false,internalKeyboard=false,upper=false;
  final watch=Stopwatch();
  final tts=FlutterTts();
  bool get race=>widget.mode==TypingMode.race;
  bool get listening=>widget.mode==TypingMode.listen;
  bool get canType=>!listening||heard;
  bool get canShow=>widget.mode==TypingMode.copy||race;
  bool? right;
  String error='';
  TypingItem get current=>items[at];
  @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);}
  @override void didChangeAppLifecycleState(AppLifecycleState state){
    if(state!=AppLifecycleState.resumed){watch.stop();if(listening)unawaited(tts.stop().then<void>((_){}).catchError((Object _){}));}
  }
  @override void dispose(){
    WidgetsBinding.instance.removeObserver(this);watch.stop();input.dispose();
    if(listening)unawaited(tts.stop().then<void>((_){}).catchError((Object _){}));
    super.dispose();
  }
  void changed(){if(race&&right==null&&!busy&&!done&&input.text.isNotEmpty)watch.start();setState((){});}
  Future<void> listen()async{
    if(playing||busy||right!=null||done)return;
    setState((){playing=true;error='';});
    try{
      final available=await tts.isLanguageAvailable(germanCourseLanguage.voiceLocale);
      if(available!=true&&available!=1)throw StateError('Unavailable');
      await tts.setLanguage(germanCourseLanguage.voiceLocale);
      await tts.setSpeechRate(.36);
      if(!mounted)return;
      final result=await tts.speak(current.de);
      if(result!=1&&result!=true)throw StateError('Unavailable');
      if(mounted)setState(()=>heard=true);
    }catch(_){if(mounted)setState(()=>error='الصوت الألماني غير متاح على جهازك. فعّله ثم حاول مجددًا.');}
    finally{if(mounted)setState(()=>playing=false);}
  }
  void insert(String c){
    if(busy||right!=null||!canType||playing)return;
    final value=input.value,sel=value.selection;
    final start=sel.isValid?sel.start:value.text.length,end=sel.isValid?sel.end:value.text.length;
    input.value=TextEditingValue(text:value.text.replaceRange(start,end,c),selection:TextSelection.collapsed(offset:start+c.length));
    changed();
  }
  void erase(){
    if(busy||right!=null||!canType||playing)return;
    input.value=linaErase(input.value);changed();
  }
  Future<void> check()async{
    if(busy||playing||!canType||right!=null||input.text.trim().isEmpty||items.isEmpty||done)return;
    watch.stop();
    final ok=typingMatches(current.de,input.text);
    FocusScope.of(context).unfocus();
    setState((){busy=true;error='';});
    try{
      await saveAcademyAnswer(widget.l,typingKind(widget.mode),current.id,ok);
      if(mounted)setState((){right=ok;if(ok)score++;});
    }catch(_){if(mounted)setState(()=>error='تعذّر حفظ الإجابة. حاول مرة أخرى.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  void next(){
    if(busy||right==null)return;
    if(listening)unawaited(tts.stop().then<void>((_){}).catchError((Object _){}));
    setState((){if(at+1==items.length){done=true;return;}at++;right=null;hidden=false;heard=false;input.clear();error='';});
  }
  void restart(){
    if(busy)return;
    setState((){items=widget.items??typingQueue(widget.l,widget.level,widget.sentences,widget.mode);at=0;score=0;right=null;hidden=false;heard=false;done=false;error='';input.clear();watch.reset();});
  }
  Widget model(String text)=>Directionality(textDirection:TextDirection.ltr,child:widget.sentences?german(text,size:24):Wrap(
    spacing:4,runSpacing:4,children:[for(final c in text.characters)if(c==' ')const SizedBox(width:8)else Container(
      padding:const EdgeInsets.symmetric(horizontal:7,vertical:5),decoration:BoxDecoration(border:Border.all(color:auroraAccent(context)),borderRadius:BorderRadius.circular(7)),
      child:Text(c,style:TextStyle(fontSize:21,fontWeight:FontWeight.w700,color:auroraInk(context))),
    )]));
  @override Widget build(BuildContext context){
    final study=widget.mode==TypingMode.recall&&!hidden&&right==null;
    return Scaffold(appBar:AppBar(title:Text(typingModeLabel(widget.mode))),
      bottomNavigationBar:items.isEmpty||done?null:SafeArea(child:Padding(padding:const EdgeInsets.all(12),child:PrismAction(
        label:study?'أخفِ النموذج وابدأ':right==null?'تحقق من الكتابة':at+1==items.length?'النتيجة':'التالي',
        icon:Icons.arrow_forward,onTap:busy||playing?null:study?()=>setState(()=>hidden=true):right!=null?next:!canType||input.text.trim().isEmpty?null:check))),
      body:GlassBackdrop(child:ListView(key:ValueKey('typing-$at-$done'),padding:const EdgeInsets.all(16),children:[
        if(items.isEmpty)const Text('لا توجد نماذج كتابة مناسبة لهذا المستوى.')
        else if(done)...[
          LinaCoach(title:'أكملت جولة الكتابة!',message:'طابقت $score من ${items.length} نماذج. الأخطاء محفوظة في مراجعة الأكاديمية.',mood:'cheer'),
          if(race)GlassPanel(child:Column(children:[heading('زمن الكتابة: ${(watch.elapsedMilliseconds/1000).toStringAsFixed(1)} ثانية'),Text('الدقة: ${(100*score/items.length).round()}%'),caption('الوقت من أول إدخال إلى التحقق، ولا يشمل قراءة التصحيح أو وقت الخلفية. ليس مقياسًا للطلاقة.')])),
          PrismAction(label:'جولة أخرى',icon:Icons.refresh,onTap:restart),
          TextButton(onPressed:()=>Navigator.pop(context),child:const Text('العودة')),
        ]else...[
          Row(children:[Expanded(child:progress(at/items.length)),PrismRatio(done:at+1,total:items.length)]),
          const SizedBox(height:12),
          GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            heading(widget.sentences?'اكتب الجملة':'اكتب الكلمة'),
            if(!listening||right!=null)Text(current.ar),
            const SizedBox(height:10),
            if(canShow||study||right!=null)model(current.de)
            else if(widget.mode==TypingMode.missing)model(typingMask(current.de))
            else if(listening)TextButton.icon(onPressed:playing||busy?null:listen,icon:const Icon(Icons.headphones),label:Text(playing?'جارٍ تشغيل الصوت':'استمع إلى الإملاء'))
            else caption('النموذج مخفي الآن. استرجعه من ذاكرتك.'),
            if(study||right!=null||canShow)
              TextButton.icon(onPressed:()=>speak(context,current.de),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع إلى النموذج')),
          ])),
          if(!study)...[
            const SizedBox(height:12),
            TextField(key:const ValueKey('typing-input'),controller:input,enabled:!busy&&!playing&&canType&&right==null,textDirection:TextDirection.ltr,
              keyboardType:TextInputType.text,readOnly:internalKeyboard,showCursor:true,autocorrect:false,enableSuggestions:false,textCapitalization:TextCapitalization.none,
              maxLines:widget.sentences?3:1,onChanged:(_)=>changed(),
              decoration:const InputDecoration(labelText:'Deutsch',hintText:'اكتب النص كاملاً',border:OutlineInputBorder())),
            if(right==null)...[
              SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('Lina Keyboard · لوحة ألمانية'),value:internalKeyboard,onChanged:busy||playing||!canType?null:(v){FocusScope.of(context).unfocus();setState(()=>internalKeyboard=v);}),
              if(internalKeyboard)LinaGermanKeyboard(upper:upper,enabled:!busy&&!playing&&canType,onKey:insert,onErase:erase,onShift:()=>setState(()=>upper=!upper))
              else Wrap(spacing:4,children:[for(final c in ['ä','ö','ü','ß','Ä','Ö','Ü','ẞ'])TextButton(onPressed:busy||playing||!canType?null:()=>insert(c),child:Text(c))]),
            ],
            if(right!=null)GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
              heading(right!?'أحسنت!':'لنصحح الكتابة'),
              if(!right!)Text(typingDifference(current.de,input.text)),
              caption('النموذج الصحيح:'),german(current.de),
            ])),
          ],
          if(error.isNotEmpty)Text(error),
          caption('المطلوب نسخ النموذج الإملائي بدقة، وليس ترجمة حرة. المسافات المتكررة في النص تُوحّد عند المقارنة.'),
        ],
      ])));
  }
}
