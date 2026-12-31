part of 'main.dart';

enum LinaEra { past, present, future }
String eraLabel(LinaEra era)=>switch(era){
  LinaEra.past=>'الماضي',LinaEra.present=>'الحاضر',LinaEra.future=>'المستقبل',
};
class TimeScene{
  const TimeScene(this.era,this.de,this.ar,this.story,this.rule);
  final LinaEra era;
  final String de,ar,story,rule;
}
class TimeGate{
  const TimeGate(this.goal,this.era,this.order);
  final String goal;
  final LinaEra era;
  final List<LinaEra> order;
}
class TimeTrip{
  const TimeTrip(this.id,this.level,this.title,this.icon,this.scenes,this.gates);
  final String id,level,title;
  final IconData icon;
  final List<TimeScene> scenes;
  final List<TimeGate> gates;
  TimeScene scene(LinaEra era)=>scenes.firstWhere((s)=>s.era==era);
}
const linaTimeTrips=[
  TimeTrip('station','A1','قطار لينا',Icons.train_outlined,[
    TimeScene(LinaEra.past,'Gestern war ich am Bahnhof.','كنت أمس في المحطة.','وصلت إلى محطة الأمس؛ الرحلة التي تبحث عنها انتهت.','war هو ماضي sein؛ gestern = أمس.'),
    TimeScene(LinaEra.present,'Heute bin ich am Bahnhof.','أنا اليوم في المحطة.','أنت الآن أمام لوحة المغادرة في محطة اليوم.','bin هو المضارع مع ich؛ heute = اليوم.'),
    TimeScene(LinaEra.future,'Morgen bin ich am Bahnhof.','سأكون غدًا في المحطة.','انتقلت إلى الغد؛ الرحلة لم تبدأ في زمن اليوم.','morgen يجعل الجملة المضارعة تشير إلى المستقبل.'),
  ],[
    TimeGate('ابحث عن رحلة الأمس.',LinaEra.past,[LinaEra.present,LinaEra.future,LinaEra.past]),
    TimeGate('ارجع إلى محطة اليوم.',LinaEra.present,[LinaEra.past,LinaEra.present,LinaEra.future]),
    TimeGate('انتقل إلى موعد الغد.',LinaEra.future,[LinaEra.future,LinaEra.past,LinaEra.present]),
  ]),
  TimeTrip('cafe','A2','المقهى عبر الزمن',Icons.local_cafe_outlined,[
    TimeScene(LinaEra.past,'Ich habe gestern Kaffee bestellt.','طلبت قهوة أمس.','تجد فاتورة طلب الأمس على الطاولة.','Perfekt: habe + bestellt.'),
    TimeScene(LinaEra.present,'Ich bestelle gerade Kaffee.','أطلب القهوة الآن.','النادل ينتظر تسجيل طلبك الحالي.','bestelle مضارع؛ gerade = الآن.'),
    TimeScene(LinaEra.future,'Ich werde morgen Kaffee bestellen.','سأطلب القهوة غدًا.','المقهى ينتظر زيارتك القادمة؛ لا يوجد طلب حالي.','Futur I: werde + Infinitiv.'),
  ],[
    TimeGate('اطلب القهوة الآن.',LinaEra.present,[LinaEra.future,LinaEra.present,LinaEra.past]),
    TimeGate('اعثر على طلب الأمس.',LinaEra.past,[LinaEra.past,LinaEra.future,LinaEra.present]),
    TimeGate('خطّط لطلب الغد.',LinaEra.future,[LinaEra.present,LinaEra.past,LinaEra.future]),
  ]),
  TimeTrip('office','B1','الملف المفقود',Icons.work_outline,[
    TimeScene(LinaEra.past,'Ich hatte die Datei gespeichert, bevor der Computer abstürzte.','كنت قد حفظت الملف قبل تعطل الحاسوب.','في سجل الأمس تظهر نسخة محفوظة قبل التعطل.','Plusquamperfekt: hatte + gespeichert؛ حدث سبق حدثًا ماضيًا.'),
    TimeScene(LinaEra.present,'Ich speichere die Datei gerade.','أحفظ الملف الآن.','يظهر شريط حفظ الملف الحالي.','Präsens يصف العملية الحالية مع gerade.'),
    TimeScene(LinaEra.future,'Ich werde die Datei morgen speichern.','سأحفظ الملف غدًا.','الملف على قائمة مهام الغد ولم يُحفظ بعد في هذا المشهد.','werde + speichern للتعبير عن الخطة المستقبلية.'),
  ],[
    TimeGate('ارجع إلى النسخة المحفوظة قبل التعطل.',LinaEra.past,[LinaEra.future,LinaEra.past,LinaEra.present]),
    TimeGate('شاهد الحفظ الذي يتم الآن.',LinaEra.present,[LinaEra.present,LinaEra.future,LinaEra.past]),
    TimeGate('انقل عملية الحفظ إلى الغد.',LinaEra.future,[LinaEra.past,LinaEra.present,LinaEra.future]),
  ]),
  TimeTrip('report','B2','التقرير عبر الزمن',Icons.description_outlined,[
    TimeScene(LinaEra.past,'Der Bericht wurde gestern geprüft.','فُحص التقرير أمس.','تظهر نتيجة فحص الأمس في الأرشيف.','Passiv Präteritum: wurde + geprüft.'),
    TimeScene(LinaEra.present,'Der Bericht wird gerade geprüft.','يُفحص التقرير الآن.','المراجع يعمل على التقرير حاليًا.','Passiv Präsens: wird + geprüft.'),
    TimeScene(LinaEra.future,'Der Bericht wird morgen geprüft werden.','سيُفحص التقرير غدًا.','المراجعة مجدولة للغد ولم تبدأ بعد.','Passiv Futur I: wird + geprüft + werden.'),
  ],[
    TimeGate('انتقل إلى المراجعة المجدولة للغد.',LinaEra.future,[LinaEra.present,LinaEra.future,LinaEra.past]),
    TimeGate('افتح نتيجة فحص الأمس.',LinaEra.past,[LinaEra.future,LinaEra.present,LinaEra.past]),
    TimeGate('شاهد الفحص أثناء حدوثه.',LinaEra.present,[LinaEra.past,LinaEra.present,LinaEra.future]),
  ]),
  TimeTrip('news','C1','غرفة الأخبار',Icons.newspaper_outlined,[
    TimeScene(LinaEra.past,'Sie berichtet, die Sitzung habe gestern stattgefunden.','تنقل أن الاجتماع انعقد أمس.','في أرشيف الأخبار يوجد خبر عن اجتماع الأمس.','Konjunktiv I Perfekt: habe stattgefunden؛ نقل كلام عن الماضي.'),
    TimeScene(LinaEra.present,'Sie berichtet, die Sitzung finde gerade statt.','تنقل أن الاجتماع يجري الآن.','شاشة الأخبار تعرض اجتماعًا جارياً بحسب قول المراسلة.','Konjunktiv I Präsens: finde statt؛ نقل حدث حالي.'),
    TimeScene(LinaEra.future,'Sie berichtet, die Sitzung werde morgen stattfinden.','تنقل أن الاجتماع سيعقد غدًا.','شاشة المواعيد تعرض خبر الاجتماع المرتقب.','Konjunktiv I Futur: werde stattfinden؛ نقل توقع مستقبلي.'),
  ],[
    TimeGate('انقل الخبر الذي يصف اجتماعًا جاريًا.',LinaEra.present,[LinaEra.future,LinaEra.past,LinaEra.present]),
    TimeGate('ابحث عن الخبر المنقول عن الأمس.',LinaEra.past,[LinaEra.past,LinaEra.present,LinaEra.future]),
    TimeGate('انقل موعد الاجتماع المرتقب.',LinaEra.future,[LinaEra.present,LinaEra.future,LinaEra.past]),
  ]),
  TimeTrip('research','C2','مختبر المستقبل',Icons.science_outlined,[
    TimeScene(LinaEra.past,'Die Auswertung war bereits abgeschlossen, als die neuen Daten eintrafen.','كان التحليل قد اكتمل حين وصلت البيانات الجديدة.','تعرض المحطة تحليلًا مكتملًا قبل وصول البيانات الجديدة.','war abgeschlossen تصف حالة ماضية سابقة لوصول البيانات.'),
    TimeScene(LinaEra.present,'Die Auswertung ist derzeit noch nicht abgeschlossen.','التحليل حاليًا لم يكتمل بعد.','المختبر يعمل، والنتيجة غير نهائية.','ist ... nicht abgeschlossen تصف حالة حاضرة غير مكتملة.'),
    TimeScene(LinaEra.future,'Bis morgen wird die Auswertung abgeschlossen sein.','بحلول الغد سيكون التحليل قد اكتمل.','ترى الحالة المتوقعة للغد، لا نتيجة مثبتة الآن.','wird ... abgeschlossen sein تعبر عن توقع حالة مكتملة في المستقبل.'),
  ],[
    TimeGate('انتقل إلى الحالة المتوقعة بحلول الغد.',LinaEra.future,[LinaEra.future,LinaEra.present,LinaEra.past]),
    TimeGate('ارجع إلى التحليل السابق لوصول البيانات.',LinaEra.past,[LinaEra.present,LinaEra.past,LinaEra.future]),
    TimeGate('افحص الحالة الحالية غير النهائية.',LinaEra.present,[LinaEra.past,LinaEra.future,LinaEra.present]),
  ]),
];
String timeGateId(TimeTrip trip,int index)=>'${trip.id}:$index';
String linaTimeKey(TimeTrip trip)=>'studio.lina.time.v1.${trip.id}';
int linaTimeAt(Learning l,TimeTrip trip)=>(l.prefs.getInt(linaTimeKey(trip))??0).clamp(0,trip.gates.length).toInt();
TimeScene? timeSceneForText(TimeTrip trip,String value){
  for(final s in trip.scenes){if(typingMatches(s.de,value))return s;}
  return null;
}
Future<bool> linaTimeChoose(Learning l,TimeTrip trip,int index,LinaEra era)async{
  if(index<0||index>=trip.gates.length||index!=linaTimeAt(l,trip))throw StateError('Invalid gate');
  final ok=trip.gates[index].era==era;
  await saveAcademyAnswer(l,'time_machine',timeGateId(trip,index),ok);
  if(ok&&!await l.prefs.setInt(linaTimeKey(trip),index+1))throw StateError('Save failed');
  return ok;
}
class AcademyTimeHub extends StatefulWidget{
  const AcademyTimeHub({super.key,required this.l});
  final Learning l;
  @override State<AcademyTimeHub> createState()=>_AcademyTimeHubState();
}
class _AcademyTimeHubState extends State<AcademyTimeHub>{
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Lina Time Machine')),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
    LinaCoach(title:'سافر عبر الزمن باللغة',message:'كل جملة تفتح مشهدًا زمنيًا مختلفًا. اختر الجملة أو اكتبها من النموذج. انتقل إلى الزمن المطلوب، وإذا أخطأت يمكنك إصلاح المسار.',mood:'welcome'),
    const SizedBox(height:12),
    for(final trip in linaTimeTrips)Padding(padding:const EdgeInsets.only(bottom:8),child:GlassPanel(child:ListTile(
      leading:Icon(trip.icon),title:Text(trip.title),subtitle:caption('${trip.level} · ${linaTimeAt(widget.l,trip)}/${trip.gates.length} بوابات'),
      trailing:const Icon(Icons.chevron_left),onTap:()async{
        await Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyTimePage(l:widget.l,trip:trip)));if(mounted)setState((){});
      }))),
  ])));
}
class AcademyTimePage extends StatefulWidget{
  const AcademyTimePage({super.key,required this.l,required this.trip});
  final Learning l;
  final TimeTrip trip;
  @override State<AcademyTimePage> createState()=>_AcademyTimePageState();
}
class _AcademyTimePageState extends State<AcademyTimePage>{
  late int at=linaTimeAt(widget.l,widget.trip);
  int? shownGate;
  TimeScene? arrived;
  final input=TextEditingController();
  bool busy=false,writing=false;
  String error='';
  @override void dispose(){input.dispose();super.dispose();}
  Future<void> choose(LinaEra era)async{
    if(busy||shownGate!=null||at>=widget.trip.gates.length)return;
    final index=at;
    setState(()=>busy=true);
    try{
      final ok=await linaTimeChoose(widget.l,widget.trip,index,era);
      if(mounted)setState((){shownGate=index;arrived=widget.trip.scene(era);if(ok)at=index+1;error='';});
    }catch(_){if(mounted)setState(()=>error='تعذّر حفظ البوابة. حاول مجددًا.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  void submit(){
    final scene=timeSceneForText(widget.trip,input.text);
    if(scene==null){setState(()=>error='لم نتعرف على جملة من النماذج الثلاثة. راجع الحروف وعلامات الترقيم.');return;}
    unawaited(choose(scene.era));
  }
  void continueTrip(){
    if(busy)return;
    setState((){shownGate=null;arrived=null;input.clear();error='';});
  }
  Color eraColor(LinaEra era)=>switch(era){
    LinaEra.past=>const Color(0xffd59a58),LinaEra.present=>const Color(0xff4cae9e),LinaEra.future=>const Color(0xff9479dc),
  };
  IconData eraIcon(LinaEra era)=>switch(era){
    LinaEra.past=>Icons.history,LinaEra.present=>Icons.access_time,LinaEra.future=>Icons.auto_awesome,
  };
  Widget timeline()=>Row(children:[for(final era in LinaEra.values)Expanded(child:Padding(
    padding:const EdgeInsets.all(3),child:AnimatedContainer(duration:const Duration(milliseconds:250),padding:const EdgeInsets.symmetric(vertical:12),
      decoration:BoxDecoration(color:eraColor(era).withValues(alpha:arrived?.era==era ? .32 : .08),border:Border.all(color:eraColor(era),width:arrived?.era==era?2:1),borderRadius:BorderRadius.circular(12)),
      child:Column(children:[Icon(eraIcon(era),color:eraColor(era)),Text(eraLabel(era),textAlign:TextAlign.center)])),
  ))]);
  @override Widget build(BuildContext context){
    final trip=widget.trip,done=at>=trip.gates.length&&shownGate==null,gate=done?null:trip.gates[shownGate??at];
    final scene=arrived,correct=scene!=null&&gate!=null&&scene.era==gate.era;
    return Scaffold(appBar:AppBar(title:Text(trip.title)),
      bottomNavigationBar:scene!=null?SafeArea(child:Padding(padding:const EdgeInsets.all(12),child:PrismAction(label:correct?'تابع الرحلة':'أصلح خط الزمن',icon:Icons.arrow_forward,onTap:busy?null:continueTrip))):
        writing&&!done?SafeArea(child:Padding(padding:const EdgeInsets.all(12),child:PrismAction(label:'شغّل بوابة الزمن',icon:Icons.play_arrow,onTap:busy||input.text.trim().isEmpty?null:submit))):null,
      body:GlassBackdrop(child:ListView(key:ValueKey('time-$at-$shownGate'),padding:const EdgeInsets.all(16),children:[
        caption('${trip.level} · $at/${trip.gates.length} بوابات'),progress(at/trip.gates.length),
        const SizedBox(height:10),timeline(),const SizedBox(height:10),
        if(done)...[
          LinaCoach(title:'أصلحت خط الزمن!',message:'أكملت جميع بوابات ${trip.title}. أضيف الإنجاز إلى جواز لينا.',mood:'cheer'),
          TextButton(onPressed:()=>Navigator.pop(context),child:const Text('العودة إلى الرحلات')),
        ]else if(scene!=null)...[
          GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            Icon(trip.icon,size:76,color:eraColor(scene.era)),
            heading(correct?'وصلت إلى الزمن المطلوب':'وصلت إلى زمن مختلف'),
            Text(scene.story),german(scene.de,size:21),Text(scene.ar),caption(scene.rule),
            if(!correct)Text('المطلوب: ${eraLabel(gate!.era)}. أعد المحاولة بجملة تشير إلى هذا الزمن.'),
            TextButton.icon(onPressed:()=>speak(context,scene.de),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع للجملة')),
          ])),
        ]else...[
          GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            heading('مهمتك'),Text(gate!.goal),
            SwitchListTile(value:writing,title:const Text('أكتب الجملة بنفسي'),onChanged:busy?null:(v)=>setState(()=>writing=v)),
            for(final era in gate.order)Padding(padding:const EdgeInsets.only(top:8),child:writing?
              german(trip.scene(era).de,size:18):
              OutlinedButton(key:ValueKey('time-choice:${era.name}'),onPressed:busy?null:()=>choose(era),child:german(trip.scene(era).de,size:18))),
          ])),
          if(writing)TextField(key:const ValueKey('time-input'),controller:input,enabled:!busy,textDirection:TextDirection.ltr,maxLines:3,autocorrect:false,enableSuggestions:false,onChanged:(_)=>setState(()=>error=''),decoration:const InputDecoration(labelText:'Deutsch',border:OutlineInputBorder())),
        ],
        if(error.isNotEmpty)Text(error),
        caption('مشاهد تعليمية مكتوبة وليست محاكاة حقيقية للزمن. نتحقق من الجمل المحددة فقط.'),
      ])));
  }
}

class LinaStamp{
  const LinaStamp(this.title,this.description,this.icon,this.done);
  final String title,description;
  final IconData icon;
  final bool done;
}
List<LinaStamp> linaPassportStamps(Learning l)=>[
  LinaStamp('أول خطوة','أكمل درسًا واحدًا',Icons.school_outlined,l.lessonCount>=1),
  LinaStamp('رحلة ألمانيا','أكمل مهمة حياة واحدة',Icons.map_outlined,academyLifeMissions.where((m)=>!m.detective).any((m)=>loadLifeRound(l,m).length==m.steps.length&&lifeRoundScore(m,loadLifeRound(l,m))==m.steps.length)),
  LinaStamp('المحقق','أكمل قضية بجميع الإجابات الصحيحة',Icons.search,academyLifeMissions.where((m)=>m.detective).any((m)=>lifeMissionEvidence(l,m).correct==m.steps.length)),
  LinaStamp('عابر الزمن','أصلح خط زمن رحلة واحدة',Icons.history_rounded,linaTimeTrips.any((t)=>linaTimeAt(l,t)==t.gates.length)),
  LinaStamp('خبير الزمن','أكمل الرحلات الست',Icons.auto_awesome,linaTimeTrips.every((t)=>linaTimeAt(l,t)==t.gates.length)),
  LinaStamp('مستكشف الكلمات','أكمل شبكة كلمات متقاطعة',Icons.grid_on,linaCrosswords.any((p)=>linaCrosswordDone(l,p))),
  LinaStamp('فاتح الأبواب','أكمل غرفة هروب',Icons.lock_open,linaEscapeRooms.any((r)=>linaEscapeAt(l,r)==r.steps.length)),
  LinaStamp('مستمع لينا','أجب بشكل صحيح عن إحدى حلقات الراديو',Icons.headphones,linaRadioEpisodes.any((e)=>academyLastAnswer(l,'radio',e.id)==true)),
  LinaStamp('راوي القصص','أكمل قصة تفاعلية',Icons.menu_book_outlined,academyInteractiveTales.any((t)=>linaTaleComplete(l,t))),
  LinaStamp('مستكشف المباني','أكمل تحدّي الأشياء في كل المباني الستة',Icons.door_front_door_outlined,cityRooms.every((r)=>cityRoomDone(l,r))),
  LinaStamp('مستكشف المدينة','أكمل جولة البريد في الأحياء الستة',Icons.local_post_office_outlined,linaDeliveryAt(l)==linaCityDeliveries.length),
  LinaStamp('منزلي الأول','اشتر قطعة أثاث بعملات التعلم',Icons.home_outlined,linaHomeItems(l).isNotEmpty),
];
class AcademyPassport extends StatelessWidget{
  const AcademyPassport({super.key,required this.l});
  final Learning l;
  @override Widget build(BuildContext context){
    final stamps=linaPassportStamps(l),count=stamps.where((s)=>s.done).length;
    return Scaffold(appBar:AppBar(title:const Text('Lina Passport')),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
      GlassPanel(child:Column(children:[
        brandLogo(size:80),heading('Khutwa Lina · جواز الإنجازات'),Text('$count/${stamps.length} أختام'),progress(count/stamps.length),
        caption('الأختام مبنية على إنجازاتك المسجلة محليًا. لا انتهاء صلاحية ولا عقوبة على الغياب.'),
      ])),
      for(final s in stamps)Padding(padding:const EdgeInsets.only(top:8),child:GlassPanel(child:ListTile(
        leading:Icon(s.icon,color:s.done?auroraAccent(context):null),title:Text(s.title),subtitle:Text(s.description),
        trailing:Icon(s.done?Icons.check_circle_outline:Icons.lock_outline),
      ))),
      caption('جواز رمزي للتعلم داخل التطبيق، وليس وثيقة سفر أو شهادة رسمية. بعض الأختام تعكس أحدث نتائجك.'),
    ])));
  }
}
