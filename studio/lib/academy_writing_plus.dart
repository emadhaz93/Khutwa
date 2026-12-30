part of 'main.dart';

class GrammarDoctorItem{
  const GrammarDoctorItem(this.id,this.level,this.bad,this.good,this.hint,this.why);
  final String id,level,bad,good,hint,why;
}
const grammarDoctorItems=[
  GrammarDoctorItem('a1-verb','A1','Ich lernen Deutsch.','Ich lerne Deutsch.','صحّح تصريف الفعل مع ich.','مع ich نقول lerne.'),
  GrammarDoctorItem('a1-noun','A1','Das ist ein buch.','Das ist ein Buch.','صحّح الحرف الأول من الاسم.','الأسماء الألمانية تبدأ بحرف كبير.'),
  GrammarDoctorItem('a1-article','A1','Ich trinke ein Kaffee.','Ich trinke einen Kaffee.','صحّح أداة الاسم المذكر في حالة النصب.','der Kaffee مذكر؛ في النصب einen Kaffee.'),
  GrammarDoctorItem('a2-order','A2','Heute ich gehe zur Schule.','Heute gehe ich zur Schule.','ضع الفعل المصرف في الموقع الثاني.','عند تقديم Heute يبقى الفعل في الموقع الثاني.'),
  GrammarDoctorItem('a2-dativ','A2','Wir fahren mit den Bus.','Wir fahren mit dem Bus.','صحّح أداة التعريف بعد mit.','mit يتطلب Dativ: dem Bus.'),
  GrammarDoctorItem('a2-separable','A2','Ich aufstehe um sieben Uhr.','Ich stehe um sieben Uhr auf.','افصل aufstehen في الجملة الرئيسية.','الفعل المصرف في الموقع الثاني والبادئة في النهاية.'),
  GrammarDoctorItem('b1-weil','B1','Ich bleibe zu Hause, weil ich bin krank.','Ich bleibe zu Hause, weil ich krank bin.','انقل الفعل إلى آخر الجملة التابعة.','weil يجعل الفعل المصرف في النهاية.'),
  GrammarDoctorItem('b1-relative','B1','Das ist der Mann, die hier arbeitet.','Das ist der Mann, der hier arbeitet.','صحّح ضمير الوصل في حالة الرفع.','der يعود على Mann المذكر وهو فاعل arbeitet.'),
  GrammarDoctorItem('b1-zu','B1','Ich habe vor, morgen arbeiten.','Ich habe vor, morgen zu arbeiten.','أضف الأداة اللازمة قبل المصدر.','vorhaben يتبعه مصدر مع zu.'),
  GrammarDoctorItem('b2-passive','B2','Der Bericht wird morgen schreiben.','Der Bericht wird morgen geschrieben.','حوّل المصدر إلى اسم المفعول المناسب.','المبني للمجهول: werden + Partizip II.'),
  GrammarDoctorItem('b2-adjective','B2','Mit einem gute Plan gelingt es.','Mit einem guten Plan gelingt es.','صحّح نهاية الصفة بعد einem.','في Dativ المذكر بعد einem تنتهي الصفة بـ -en.'),
  GrammarDoctorItem('b2-konjunktiv','B2','Wenn ich mehr Zeit hätte, werde ich mehr lesen.','Wenn ich mehr Zeit hätte, würde ich mehr lesen.','استخدم صيغة الشرط الافتراضي würde.','hätte وwürde يعبّران عن وضع افتراضي.'),
  GrammarDoctorItem('c1-report','C1','Er sagte, er habe keine Zeit gehabt hat.','Er sagte, er habe keine Zeit gehabt.','احذف الفعل المصرف الزائد.','الماضي المنقول هنا habe gehabt.'),
  GrammarDoctorItem('c1-genitive','C1','Trotz dem starken Regens gingen wir hinaus.','Trotz des starken Regens gingen wir hinaus.','وحّد العبارة على حالة Genitiv.','في الصياغة المعيارية: trotz des starken Regens.'),
  GrammarDoctorItem('c1-participle','C1','Die gestern veröffentlicht Bericht enthält Fehler.','Der gestern veröffentlichte Bericht enthält Fehler.','صحّح أداة Bericht ونهاية الصفة.','Bericht مذكر في الرفع: der veröffentlichte Bericht.'),
  GrammarDoctorItem('c2-correlative','C2','Je länger wir warten, desto die Lage schwieriger wird.','Je länger wir warten, desto schwieriger wird die Lage.','ابدأ الجزء الثاني بـ desto ثم الصفة المقارنة والفعل.','desto schwieriger يشغل الموقع الأول ثم يأتي الفعل wird.'),
  GrammarDoctorItem('c2-subordinate','C2','Obgleich die Daten unvollständig sind, die Analyse liefert Hinweise.','Obgleich die Daten unvollständig sind, liefert die Analyse Hinweise.','صحّح ترتيب الجملة الرئيسية بعد الجملة التابعة.','الجملة التابعة تشغل الموقع الأول؛ liefert يأتي بعدها مباشرة.'),
  GrammarDoctorItem('c2-infinitive','C2','Die Ergebnisse sind nicht ohne Weiteres übertragen.','Die Ergebnisse sind nicht ohne Weiteres zu übertragen.','استخدم صيغة sein + zu + Infinitiv.','تعبر الصيغة عن إمكان النقل أو ضرورته حسب السياق.'),
];
class AcademyGrammarDoctor extends StatefulWidget{
  const AcademyGrammarDoctor({super.key,required this.l,this.initialLevel,this.items});
  final Learning l;
  final String? initialLevel;
  final List<GrammarDoctorItem>? items;
  @override State<AcademyGrammarDoctor> createState()=>_AcademyGrammarDoctorState();
}
class _AcademyGrammarDoctorState extends State<AcademyGrammarDoctor>{
  late String level=widget.initialLevel??widget.l.level;
  late List<GrammarDoctorItem> items=widget.items??grammarDoctorItems.where((x)=>x.level==level).toList();
  final input=TextEditingController();
  int at=0,score=0;bool busy=false,done=false;bool? right;String error='';
  @override void dispose(){input.dispose();super.dispose();}
  Future<void> check()async{
    if(busy||right!=null||input.text.trim().isEmpty)return;
    final item=items[at],ok=typingMatches(items[at].good,input.text);
    FocusScope.of(context).unfocus();
    setState(()=>busy=true);
    try{await saveAcademyAnswer(widget.l,'grammar_doctor',item.id,ok);if(mounted)setState((){right=ok;if(ok)score++;error='';});}
    catch(_){if(mounted)setState(()=>error='تعذّر حفظ الإجابة.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  void reset(String band)=>setState((){level=band;items=grammarDoctorItems.where((x)=>x.level==band).toList();at=0;score=0;done=false;right=null;error='';input.clear();});
  void next()=>setState((){if(at+1==items.length){done=true;}else{at++;right=null;input.clear();error='';}});
  @override Widget build(BuildContext context){
    final item=items.isEmpty?null:items[at];
    return Scaffold(appBar:AppBar(title:const Text('Lina Grammar Doctor')),
      bottomNavigationBar:done||item==null?null:SafeArea(child:Padding(padding:const EdgeInsets.all(12),child:PrismAction(
        label:right==null?'صحّح الجملة':at+1==items.length?'النتيجة':'التالي',icon:Icons.arrow_forward,onTap:busy?null:right!=null?next:input.text.trim().isEmpty?null:check))),
      body:GlassBackdrop(child:ListView(key:ValueKey('doctor-$level-$at-$done'),padding:const EdgeInsets.all(16),children:[
        LinaCoach(title:'طبيب القواعد',message:'اكتشف الخطأ واكتب الجملة كاملة بعد تصحيحها حسب التلميح. نحفظ آخر نتيجة لكل تدريب.',mood:'welcome'),
        if(widget.items==null&&at==0&&right==null&&!busy&&!done)Wrap(spacing:6,children:[for(final band in Learning.levels)ChoiceChip(label:Text(band),selected:level==band,onSelected:(_)=>reset(band))]),
        if(item==null)const Text('لا توجد تمارين.')
        else if(done)...[
          heading('أكملت التدريب: $score / ${items.length}'),
          PrismAction(label:'أعد التدريب',icon:Icons.refresh,onTap:()=>reset(level)),
        ]else...[
          caption('$level · ${at+1}/${items.length}'),
          GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            heading('الجملة التي تحتاج تصحيحًا'),german(item.bad,size:24),caption(item.hint),
          ])),
          const SizedBox(height:12),
          TextField(key:const ValueKey('grammar-doctor-input'),controller:input,enabled:!busy&&right==null,maxLines:3,textDirection:TextDirection.ltr,autocorrect:false,enableSuggestions:false,onChanged:(_)=>setState((){}),decoration:const InputDecoration(labelText:'Deutsch',border:OutlineInputBorder())),
          if(right!=null)GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            heading(right!?'أحسنت!':'قارن مع النموذج'),german(item.good),Text(item.why),
          ])),
        ],
        if(error.isNotEmpty)Text(error),
        caption('نقبل النموذج المطلوب لهذا التمرين؛ لا يعني اختلاف الصياغة أنها خاطئة دائمًا.'),
      ])));
  }
}

class LinaDiaryEntry{
  const LinaDiaryEntry(this.id,this.text,this.updated);
  final String id,text;
  final DateTime updated;
}
const linaDiaryKey='studio.lina.diary.v1';
List<LinaDiaryEntry> loadLinaDiary(Learning l){
  try{
    final raw=jsonDecode(l.prefs.getString(linaDiaryKey)??'[]');
    if(raw is! List)return [];
    return [for(final row in raw)if(row is Map&&row['id'] is String&&row['text'] is String&&row['updated'] is String&&DateTime.tryParse(row['updated'] as String)!=null)
      LinaDiaryEntry(row['id'] as String,row['text'] as String,DateTime.parse(row['updated'] as String))];
  }catch(_){return [];}
}
Future<void> saveLinaDiary(Learning l,List<LinaDiaryEntry> entries)async{
  if(entries.length>100||entries.any((e)=>e.text.trim().isEmpty||e.text.length>4000)||entries.map((e)=>e.id).toSet().length!=entries.length)throw StateError('Invalid diary');
  if(!await l.prefs.setString(linaDiaryKey,jsonEncode(entries.map((e)=>{'id':e.id,'text':e.text,'updated':e.updated.toIso8601String()}).toList())))throw StateError('Save failed');
}
class AcademyDiary extends StatefulWidget{
  const AcademyDiary({super.key,required this.l});
  final Learning l;
  @override State<AcademyDiary> createState()=>_AcademyDiaryState();
}
class _AcademyDiaryState extends State<AcademyDiary>{
  late List<LinaDiaryEntry> entries=loadLinaDiary(widget.l);
  final input=TextEditingController();
  String? editing;bool busy=false;String status='';
  @override void dispose(){input.dispose();super.dispose();}
  Future<void> save()async{
    if(busy||input.text.trim().isEmpty)return;
    final now=DateTime.now(),id=editing??now.microsecondsSinceEpoch.toString();
    final next=[LinaDiaryEntry(id,input.text.trim(),now),...entries.where((e)=>e.id!=id)];
    setState(()=>busy=true);
    try{await saveLinaDiary(widget.l,next);if(mounted)setState((){entries=next;editing=null;input.clear();status='تم حفظ اليوميات على جهازك.';});}
    catch(_){if(mounted)setState(()=>status='تعذّر الحفظ. الحد الأقصى 100 نص.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> remove(LinaDiaryEntry entry)async{
    if(busy)return;
    final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('حذف هذا النص؟'),content:const Text('لا يمكن التراجع عن الحذف.'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('إلغاء')),TextButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('حذف'))]));
    if(yes!=true||!mounted)return;
    setState(()=>busy=true);
    try{final next=entries.where((e)=>e.id!=entry.id).toList();await saveLinaDiary(widget.l,next);if(mounted)setState((){entries=next;if(editing==entry.id){editing=null;input.clear();}status='تم حذف النص.';});}
    catch(_){if(mounted)setState(()=>status='تعذّر حذف النص.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Lina Diary')),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
    LinaCoach(title:'اكتب يومياتك بالألمانية',message:'جرّب وصف يومك أو خطط الغد. استخدم الجمل المساعدة إذا احتجت. لا يوجد تقييم آلي للتعبير الحر.',mood:'welcome'),
    const SizedBox(height:8),
    GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      heading('أفكار للكتابة'),german('Heute habe ich …'),german('Morgen möchte ich …'),german('Ich habe gelernt, dass …'),
      TextField(key:const ValueKey('lina-diary-input'),controller:input,enabled:!busy,maxLength:4000,minLines:4,maxLines:8,textDirection:TextDirection.ltr,onChanged:(_)=>setState((){}),decoration:const InputDecoration(labelText:'Meine Notizen',border:OutlineInputBorder())),
      PrismAction(label:editing==null?'احفظ النص':'احفظ التعديل',icon:Icons.save_outlined,onTap:busy||input.text.trim().isEmpty?null:save),
      if(editing!=null)TextButton(onPressed:busy?null:()=>setState((){editing=null;input.clear();}),child:const Text('إلغاء التعديل')),
    ])),
    if(status.isNotEmpty)Text(status),
    const SizedBox(height:12),heading('نصوصي · ${entries.length}'),
    for(final e in entries)Padding(padding:const EdgeInsets.only(top:8),child:GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      caption(dailyStudyDate(e.updated)),german(e.text),Row(children:[TextButton(onPressed:busy?null:()=>setState((){editing=e.id;input.text=e.text;}),child:const Text('تعديل')),TextButton(onPressed:busy?null:()=>remove(e),child:const Text('حذف'))]),
    ]))),
    caption('تخزين محلي غير مشفّر بشكل مستقل، دون مزامنة. لا تكتب معلومات حساسة.'),
  ])));
}
