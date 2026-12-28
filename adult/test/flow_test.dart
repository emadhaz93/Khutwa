import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'dart:io';
import 'dart:ui' as ui;
import 'package:adult/main.dart';
import 'package:adult/cases.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
Future<void> capture(WidgetTester t,GlobalKey key,String name)async{
 await t.pumpAndSettle();
 final b=key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
 await t.runAsync(()async{final img=await b.toImage(pixelRatio:2);final data=await img.toByteData(format:ui.ImageByteFormat.png);await Directory('evidence').create(recursive:true);await File('evidence/$name.png').writeAsBytes(data!.buffer.asUint8List());img.dispose();});
}
class FakeVoice implements VoiceInput{
 bool on=false;void Function(String,bool)? callback;
 @override bool get listening=>on;
 @override Future<bool> prepare(void Function(String) status,void Function(String) error)async=>true;
 @override Future<void> start(void Function(String,bool) result)async{on=true;callback=result;}
 @override Future<void> stop()async{on=false;}
 @override Future<void> cancel()async{on=false;}
}
Future<void> openDirectory(WidgetTester t,int i)async{
  if(find.byType(DirectoryPage).evaluate().isNotEmpty){
    await t.tap(find.byType(BackButton));await t.pumpAndSettle();
  }
  await tapControl(t,'contents');
  await tapControl(t,'dock-$i');
}
Future<void> tapControl(WidgetTester t,String name)async{
  final f=find.byKey(ValueKey(name));
  await t.ensureVisible(f);await t.pumpAndSettle();expect(f.hitTestable(),findsOneWidget);
  await t.tap(f);await t.pumpAndSettle();
}
void main(){
 TestWidgetsFlutterBinding.ensureInitialized();
 setUpAll(()async{for(final family in ['NotoSansArabic','NotoSans','NotoSerif']){final loader=FontLoader(family);for(final weight in ['Regular','Bold']){loader.addFont(rootBundle.load('assets/fonts/$family-$weight.ttf'));}await loader.load();}final icons=FontLoader('MaterialIcons');icons.addFont(File('assets/fonts/MaterialIcons-Regular.otf').readAsBytes().then(ByteData.sublistView));await icons.load();
});
 setUp(()async{
 final bytes=await rootBundle.load('assets/berlin.webp');
 final codec=await ui.instantiateImageCodec(bytes.buffer.asUint8List(bytes.offsetInBytes,bytes.lengthInBytes));
 final frame=await codec.getNextFrame();final cache=PaintingBinding.instance.imageCache;
 cache.putIfAbsent(AssetBundleImageKey(bundle:rootBundle,name:'assets/berlin.webp',scale:1),()=>OneFrameImageStreamCompleter(SynchronousFuture(ImageInfo(image:frame.image))));
 codec.dispose();});
 setUp(()=>SharedPreferences.setMockInitialValues({}));
 test('voice transcript alignment identifies missing, changed and additional words',(){
  expect(voiceLessons.keys.toSet(),academyLevels.toSet());
  final changes=compareVoice('Ich habe einen Termin.','Ich habe Termin');
  expect(changes.where((w)=>w.kind=='match').length,3);
  expect(changes.any((w)=>w.kind=='missing'&&w.expected=='einen'),isTrue);
  expect(compareVoice('Ich habe einen Termin.','Ich habe einen Termin heute').any((w)=>w.kind=='extra'&&w.heard=='heute'),isTrue);
  expect(compareVoice('Ich habe einen Termin.','Ich habe einen Tisch').any((w)=>w.kind=='different'&&w.expected=='termin'&&w.heard=='tisch'),isTrue);
  expect(compareVoice('Guten Morgen!','guten morgen').every((w)=>w.kind=='match'),isTrue);
 });
 testWidgets('voice studio consent, captured words and next phrase',(t)async{
  const channel=MethodChannel('flutter_tts');TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel,(_)async=>1);addTearDown(()=>TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel,null));
  t.view.physicalSize=const Size(390,844);t.view.devicePixelRatio=1;addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
  final fake=FakeVoice(),key=GlobalKey();
  await t.pumpWidget(RepaintBoundary(key:key,child:MaterialApp(theme:readingTheme(),home:VoiceStudio(level:'A1',voice:fake))));await t.pumpAndSettle();
  await capture(t,key,'12-voice-studio');
  final mic=find.byIcon(Icons.mic_none_rounded);await t.ensureVisible(mic);await t.tap(mic);await t.pumpAndSettle();expect(find.text('إذن الميكروفون'),findsOneWidget);
  await t.tap(find.text('أوافق'));await t.pumpAndSettle();expect(fake.listening,isTrue);
  fake.on=false;fake.callback!('Guten Morgen. Ich heiße Samir.',true);await t.pumpAndSettle();expect(find.text('الكلمات المطابقة: 5 / 5'),findsOneWidget);
  await t.ensureVisible(find.text('الكلمات المطابقة: 5 / 5'));await t.pumpAndSettle();await capture(t,key,'13-voice-feedback');
  await t.tap(find.text('العبارة التالية'));await t.pumpAndSettle();expect(find.text('Wo wohnen Sie?'),findsOneWidget);
 });
 test('mistake book persists and clears only corrected tasks without rewriting best scores',()async{
  final prefs=await SharedPreferences.getInstance(),p=Progress(prefs),u=academyExam;
  await p.saveAcademy(u.id,4,u.tasks.length);
  await p.updateMistakes(u,[0,1,2],['wrong','',u.tasks[2].answer]);
  final reload=Progress(prefs);expect(reload.mistakes(u),[0,1]);
  await reload.updateMistakes(u,[0],[u.tasks[0].answer]);expect(Progress(prefs).mistakes(u),[1]);expect(reload.academyBest(u.id),4);
 });
 testWidgets('review book retries an exam error without changing original exam score',(t)async{
  const channel=MethodChannel('flutter_tts');TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel,(_)async=>1);addTearDown(()=>TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel,null));
  t.view.physicalSize=const Size(390,844);t.view.devicePixelRatio=1;addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
  final p=Progress(await SharedPreferences.getInstance()),key=GlobalKey(),u=academyExam;
  await p.saveAcademy(u.id,4,u.tasks.length);await p.updateMistakes(u,[0],['wrong']);
  await t.pumpWidget(RepaintBoundary(key:key,child:MaterialApp(theme:readingTheme(),home:ReviewBook(store:p))));await t.pumpAndSettle();await capture(t,key,'14-review-book');
  final button=find.text('راجع الأخطاء');await t.ensureVisible(button);await t.pumpAndSettle();await t.tap(button);await t.pumpAndSettle();
  final answer=find.text(u.tasks[0].answer);await t.ensureVisible(answer);await t.pumpAndSettle();await t.tap(answer);await t.pumpAndSettle();await t.tap(find.text('تحقق من الإجابة'));await t.pumpAndSettle();await t.tap(find.text('احفظ النتيجة'));await t.pumpAndSettle();
  expect(p.mistakes(u),isEmpty);expect(p.academyBest(u.id),4);expect(find.text('تقرير المهارات'),findsOneWidget);
  await t.tap(find.text('العودة لدفتر الأخطاء'));await t.pumpAndSettle();expect(find.text('لا توجد مهام معلقة'),findsOneWidget);
 });
 testWidgets('personal study level survives restart and home opens real study and life pages',(t)async{
  t.view.physicalSize=const Size(390,844);t.view.devicePixelRatio=1;addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
  final prefs=await SharedPreferences.getInstance(),p=Progress(prefs),key=GlobalKey();
  await p.selectLevel('B2');expect(Progress(prefs).studyLevel,'B2');
  await t.pumpWidget(RepaintBoundary(key:key,child:AdultApp(store:p)));await t.pumpAndSettle();await tapControl(t,'desk-practice');await capture(t,key,'15-study-space');
  final button=find.byKey(const ValueKey('continue-study'));await t.ensureVisible(button);await t.pumpAndSettle();await t.tap(button);await t.pumpAndSettle();
  expect(t.widget<AcademyBrief>(find.byType(AcademyBrief)).unit.level,'B2');await t.tap(find.byType(BackButton));await t.pumpAndSettle();
  await openDirectory(t,2);expect(find.byType(LifeSpace),findsOneWidget);await capture(t,key,'16-life-space');
  await openDirectory(t,1);expect(t.widget<ChoiceChip>(find.byKey(const ValueKey('level-B2'))).selected,isTrue);
 });
 test('spoken dialogue tolerates punctuation but never silently accepts unrelated replies',(){
  final step=cases.first.steps.first;expect(matchesSpoken(step,step.answer.replaceAll(',','').replaceAll('.','')),isTrue);expect(matchesSpoken(step,'Nein'),isFalse);expect(matchesSpoken(step,''),isFalse);
 });
 testWidgets('spoken dialogue uses transcript, reveals adaptive next prompt and keeps separate score',(t)async{
  const channel=MethodChannel('flutter_tts');TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel,(_)async=>1);addTearDown(()=>TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel,null));
  t.view.physicalSize=const Size(390,844);t.view.devicePixelRatio=1;addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
  final p=Progress(await SharedPreferences.getInstance()),fake=FakeVoice(),key=GlobalKey(),c=cases.first;
  await p.record(c,2);
  await t.pumpWidget(RepaintBoundary(key:key,child:MaterialApp(theme:readingTheme(),home:SpokenDialogue(c:c,store:p,voice:fake))));await t.pumpAndSettle();await capture(t,key,'17-spoken-dialogue');
  final mic=find.text('تحدث بالألمانية');await t.ensureVisible(mic);await t.pumpAndSettle();await t.tap(mic);await t.pumpAndSettle();await t.tap(find.text('أوافق'));await t.pumpAndSettle();
  expect(fake.listening,isTrue);fake.on=false;fake.callback!('Nein.',true);await t.pumpAndSettle();
  expect(t.widget<TextField>(find.byKey(const ValueKey('spoken-reply'))).controller!.text,'Nein.');
  await t.tap(find.text('تحقق من ردك'));await t.pumpAndSettle();expect(find.text('رد غير مطابق للصيغ المدرجة'),findsOneWidget);await capture(t,key,'18-spoken-correction');
  await t.tap(find.text('تابع الحوار'));await t.pumpAndSettle();expect(find.text(c.steps[1].repairLine!),findsOneWidget);
  for(int i=1;i<c.steps.length;i++){final field=find.byKey(const ValueKey('spoken-reply'));await t.ensureVisible(field);await t.pumpAndSettle();await t.enterText(field,c.steps[i].answer);t.testTextInput.hide();await t.pumpAndSettle();await t.tap(find.text('تحقق من ردك'));await t.pumpAndSettle();await t.tap(find.text(i+1==c.steps.length?'احفظ نتيجة الحوار':'تابع الحوار'));await t.pumpAndSettle();}
  expect(p.spokenBest(c),4);expect(p.best[c.id],2);expect(find.text('تقرير الحوار'),findsOneWidget);
 });
 test('restored text courses preserve stable IDs and three skills',(){
  expect(restoredCourseUnits.length,38);
  expect(restoredCourseUnits.map((u)=>u.id).toSet().length,38);
  expect(restoredCourseUnits.map((u)=>u.level).toSet(),academyLevels.toSet());
  for(final u in restoredCourseUnits){expect(u.notes.length,greaterThan(4));expect(u.tasks.map((q)=>q.kind).toSet().length,3);for(final q in u.tasks){expect(q.matches(q.answer),isTrue);expect(q.matches(''),isFalse);if(q.options.isNotEmpty)expect(q.options.where(q.matches).length,1);}}
 });
 testWidgets('course library switches levels and opens a real grammar lesson',(t)async{
  t.view.physicalSize=const Size(390,844);t.view.devicePixelRatio=1;addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
  final p=Progress(await SharedPreferences.getInstance()),key=GlobalKey();
  await t.pumpWidget(RepaintBoundary(key:key,child:MaterialApp(theme:readingTheme(),home:CourseLibrary(store:p,initialLevel:'A1'))));await t.pumpAndSettle();await capture(t,key,'19-course-library');
  await t.tap(find.byKey(const ValueKey('library-C2')));await t.pumpAndSettle();
  final u=restoredCourseUnits.firstWhere((u)=>u.level=='C2');final target=find.byKey(ValueKey('library-unit-${u.id}'));await t.ensureVisible(target);await t.pumpAndSettle();await t.tap(target);await t.pumpAndSettle();
  expect(t.widget<AcademyBrief>(find.byType(AcademyBrief)).unit.id,u.id);expect(find.text('شرح الدرس'),findsOneWidget);await capture(t,key,'20-course-lesson');
 });
 test('original chapter sequencing and independent transfer use valid unique tasks',()async{
  final p=Progress(await SharedPreferences.getInstance()),c=khutwaChapter01;
  expect(c.lessons.length,5);expect(c.transfer.tasks.length,6);expect(c.phrases.length,4);
  expect(suggestedUnit(p,'A1').id,c.lessons.first.id);
  for(final u in [...c.lessons,c.transfer]){expect(u.tasks.map((q)=>q.kind).toSet().length,3);for(final q in u.tasks){expect(q.matches(q.answer),isTrue);if(q.options.isNotEmpty)expect(q.options.where(q.matches).length,1);}}
  for(final u in c.lessons){await p.saveAcademy(u.id,u.tasks.length,u.tasks.length);}
  expect(suggestedUnit(p,'A1').id,c.transfer.id);await p.saveAcademy(c.transfer.id,c.transfer.tasks.length,c.transfer.tasks.length);expect(suggestedUnit(p,'A1').id,khutwaChapter02.lessons.first.id);expect(originalCourseUnits.map((u)=>u.id).toSet().length,originalCourseUnits.length);
 });
 test('second original chapter contains independent lessons, tasks and transfer',(){
  final c=khutwaChapter02;expect(c.lessons.length,5);expect(c.phrases.length,4);expect(c.transfer.tasks.length,6);
  expect(khutwaChapters.map((x)=>x.id).toSet().length,khutwaChapters.length);
  for(final u in [...c.lessons,c.transfer]){expect(u.level,'A1');expect(u.tasks.map((q)=>q.kind).toSet().length,3);for(final q in u.tasks){expect(q.matches(q.answer),isTrue);expect(q.matches(''),isFalse);if(q.options.isNotEmpty)expect(q.options.where(q.matches).length,1);}}
  final ids=[...originalCourseUnits,...originalCourseExams].map((u)=>u.id).toList();expect(ids.toSet().length,ids.length);
 });
 testWidgets('second chapter shows its own number and opens its transfer',(t)async{
  t.view.physicalSize=const Size(390,844);t.view.devicePixelRatio=1;addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
  final p=Progress(await SharedPreferences.getInstance()),key=GlobalKey(),c=khutwaChapter02;
  await t.pumpWidget(RepaintBoundary(key:key,child:MaterialApp(theme:readingTheme(),home:ChapterPage(chapter:c,store:p))));await t.pumpAndSettle();expect(find.text('CHAPTER 02 / A1'),findsOneWidget);await capture(t,key,'23-second-chapter');
  final first=find.byKey(const ValueKey('chapter-lesson-0'));await t.ensureVisible(first);await t.pumpAndSettle();await t.tap(first);await t.pumpAndSettle();expect(t.widget<AcademyBrief>(find.byType(AcademyBrief)).unit.id,c.lessons.first.id);await capture(t,key,'24-time-lesson');
 });
 testWidgets('original chapter opens authored lesson and independent transfer',(t)async{
  t.view.physicalSize=const Size(390,844);t.view.devicePixelRatio=1;addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
  final p=Progress(await SharedPreferences.getInstance()),key=GlobalKey(),c=khutwaChapter01;
  await t.pumpWidget(RepaintBoundary(key:key,child:MaterialApp(theme:readingTheme(),home:ChapterPage(chapter:c,store:p))));await t.pumpAndSettle();await capture(t,key,'21-original-chapter');
  final first=find.byKey(const ValueKey('chapter-lesson-0'));await t.ensureVisible(first);await t.pumpAndSettle();await t.tap(first);await t.pumpAndSettle();expect(t.widget<AcademyBrief>(find.byType(AcademyBrief)).unit.id,c.lessons.first.id);await capture(t,key,'22-original-lesson');
  await t.tap(find.byType(BackButton));await t.pumpAndSettle();
  final transfer=find.text('اختبار الفصل');await t.scrollUntilVisible(transfer,120);await t.ensureVisible(transfer);await t.pumpAndSettle();await t.tap(transfer);await t.pumpAndSettle();expect(t.widget<AcademyBrief>(find.byType(AcademyBrief)).unit.id,c.transfer.id);
 });
 test('arrival stages are independent and validate original tasks',(){
  expect(arrivalStages.length,6);expect(arrivalStages.map((s)=>s.mode).toSet().length,6);
  for(final s in arrivalStages){expect(s.matches(s.answer),isTrue);expect(s.matches(''),isFalse);}
 });
 testWidgets('arrival world completes all six interaction types and persists independent score',(t)async{
  const channel=MethodChannel('flutter_tts');TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel,(_)async=>1);addTearDown(()=>TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel,null));
  t.view.physicalSize=const Size(390,844);t.view.devicePixelRatio=1;addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
  final p=Progress(await SharedPreferences.getInstance()),key=GlobalKey();
  await t.pumpWidget(RepaintBoundary(key:key,child:AdultApp(store:p)));await t.pumpAndSettle();await tapControl(t,'desk-practice');await capture(t,key,'25-arrival-portal');
  await openDirectory(t,2);final portal=find.byKey(const ValueKey('arrival-portal'));await t.ensureVisible(portal);await t.pumpAndSettle();await t.tap(portal);await t.pumpAndSettle();await capture(t,key,'29-arrival-map');final start=find.byKey(const ValueKey('arrival-start'));await t.scrollUntilVisible(start,100);await t.ensureVisible(start);await t.pumpAndSettle();await t.tap(start);await t.pumpAndSettle();await capture(t,key,'26-arrival-world');
  Future<void> tapVisible(Finder f)async{await t.ensureVisible(f);await t.pumpAndSettle();await t.tap(f);await t.pumpAndSettle();}
  for(int i=0;i<arrivalStages.length;i++){
   if(i==2){for(final index in [2,1,0]){await tapVisible(find.byKey(ValueKey('arrival-tile-$index')));}await capture(t,key,'27-arrival-word-order');}
   else if(i==5){final f=find.byKey(const ValueKey('arrival-writing'));await t.ensureVisible(f);await t.pumpAndSettle();await t.enterText(f,'Ich wohne in Bonn.');t.testTextInput.hide();await t.pumpAndSettle();}
   else{if(i==3){await tapVisible(find.text('استمع إلى الموظفة'));}await tapVisible(find.byKey(const ValueKey('arrival-option-1')));}
   await tapVisible(find.text('تحقق من الرد'));expect(find.text('أحسنت!'),findsOneWidget);
   await tapVisible(find.text(i==5?'أنهِ المهمة':'تابع الرحلة'));
  }
  expect(p.arrivalBest,6);expect(p.arrivalMastered,{0,1,2,3,4,5});expect(p.academyBest(khutwaChapter01.lessons.first.id),isNull);expect(find.text('وصلت إلى قاعة الدرس!'),findsOneWidget);await capture(t,key,'28-arrival-report');
 });
 test('station passport saves only independent answers and does not change exam or full mission scores',()async{
  final prefs=await SharedPreferences.getInstance(),p=Progress(prefs);
  await p.saveArrivalStations(1,[true,false,true]);expect(Progress(prefs).arrivalMastered,{1,3});
  await p.saveArrivalStations(1,[false]);expect(p.arrivalMastered,{1,3});expect(p.arrivalBest,isNull);
 });
 testWidgets('map station can be practiced individually and stamped without a full mission score',(t)async{
  const channel=MethodChannel('flutter_tts');TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel,(_)async=>1);addTearDown(()=>TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel,null));
  t.view.physicalSize=const Size(390,844);t.view.devicePixelRatio=1;addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
  final p=Progress(await SharedPreferences.getInstance()),key=GlobalKey();
  await t.pumpWidget(RepaintBoundary(key:key,child:MaterialApp(theme:readingTheme(),home:ArrivalMap(store:p))));await t.pumpAndSettle();
  Future<void> tapVisible(Finder f)async{await t.ensureVisible(f);await t.pumpAndSettle();await t.tap(f);await t.pumpAndSettle();}
  await tapVisible(find.byKey(const ValueKey('arrival-map-stop-4')));
  await tapVisible(find.byKey(const ValueKey('arrival-option-1')));
  await tapVisible(find.text('تحقق من الرد'));await tapVisible(find.text('أنهِ المهمة'));
  expect(p.arrivalMastered,{4});expect(p.arrivalBest,isNull);expect(find.text('أكملت تدريب المحطة'),findsOneWidget);
  await tapVisible(find.text('العودة للخريطة'));expect(find.byType(ArrivalMap),findsOneWidget);await capture(t,key,'30-station-passport');
 });
 test('appointment timetable has exactly one viable slot and accepts time variants',(){
  expect(meetingSlots.where((s)=>s.valid).length,1);expect(slotLabel(meetingSlots.singleWhere((s)=>s.valid)),'am Dienstag um 15 Uhr');expect(validClock(15,30),isTrue);expect(validClock(16,30),isFalse);expect(validMessage('Wir treffen uns um halb vier.'),isTrue);expect(validMessage('Wir treffen uns um halb fünf.'),isFalse);
 });
 testWidgets('appointment world checks schedule and clock and saves independently',(t)async{
  const channel=MethodChannel('flutter_tts');TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel,(_)async=>1);addTearDown(()=>TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel,null));
  t.view.physicalSize=const Size(390,844);t.view.devicePixelRatio=1;addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
  final p=Progress(await SharedPreferences.getInstance()),key=GlobalKey();
  await t.pumpWidget(RepaintBoundary(key:key,child:MaterialApp(theme:readingTheme(),home:AppointmentWorld(store:p))));await t.pumpAndSettle();await capture(t,key,'31-appointment-calendar');
  Future<void> tapVisible(Finder f)async{await t.ensureVisible(f);await t.pumpAndSettle();await t.tap(f);await t.pumpAndSettle();}
  await tapVisible(find.byKey(const ValueKey('meeting-slot-1-15')));await tapVisible(find.text('تحقق من الإجابة'));expect(find.text('أحسنت!'),findsOneWidget);await tapVisible(find.text('تابع الموعد'));await capture(t,key,'32-appointment-clock');
  final sliders=find.byType(Slider);expect(sliders,findsNWidgets(2));t.widget<Slider>(sliders.at(0)).onChanged!(15);t.widget<Slider>(sliders.at(1)).onChanged!(30);await t.pumpAndSettle();await tapVisible(find.text('تحقق من الإجابة'));expect(find.text('أحسنت!'),findsOneWidget);await tapVisible(find.text('تابع الموعد'));
  final field=find.byKey(const ValueKey('meeting-message'));await t.ensureVisible(field);await t.pumpAndSettle();await t.enterText(field,'Wir treffen uns um halb vier.');t.testTextInput.hide();await t.pumpAndSettle();await tapVisible(find.text('تحقق من الإجابة'));await tapVisible(find.text('احفظ نتيجة الموعد'));expect(p.appointmentBest,3);expect(p.arrivalBest,isNull);expect(p.academyBest(khutwaChapter02.transfer.id),isNull);
 });
 test('shopping chapter has unique scoring and linked vocabulary',(){
 final c=khutwaChapter03;
 expect(c.lessons.length,5);expect(c.transfer.tasks.length,6);
 for(final u in [...c.lessons,c.transfer]){
  expect(u.tasks.map((q)=>q.kind).toSet().length,3);
  for(final q in u.tasks){expect(q.matches(q.answer),isTrue);if(q.options.isNotEmpty)expect(q.options.where(q.matches).length,1);}
 }
 for(final u in c.lessons){expect(lessonWords(u).length,3);}
 });
 test('language atlas reflects actual unit state and authored connections',()async{
  final prefs=await SharedPreferences.getInstance(),p=Progress(prefs),nodes=atlasFor('A1'),n=nodes.first;
  expect(nodes.length,15);expect(atlasEdges('A1').every((e)=>e.$1>=0&&e.$2<nodes.length&&e.$1!=e.$2),isTrue);
  expect(n.state(p),AtlasState.newUnit);
  await p.saveAcademy(n.unit.id,n.unit.tasks.length,n.unit.tasks.length);expect(n.state(p),AtlasState.mastered);
  await p.updateMistakes(n.unit,[0],['wrong']);expect(n.state(p),AtlasState.review);
  await p.updateMistakes(n.unit,[0],[n.unit.tasks.first.answer]);expect(n.state(p),AtlasState.mastered);
  for(final level in academyLevels)expect(atlasFor(level),isNotEmpty);
 });
 testWidgets('atlas opens a real lesson and exposes its saved mistake review',(t)async{
  t.view.physicalSize=const Size(390,844);t.view.devicePixelRatio=1;addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
  final p=Progress(await SharedPreferences.getInstance()),key=GlobalKey(),n=atlasFor('A1')[1];
  await p.updateMistakes(n.unit,[0],['wrong']);
  await t.pumpWidget(RepaintBoundary(key:key,child:MaterialApp(theme:readingTheme(),home:LanguageAtlas(store:p,level:'A1'))));await t.pumpAndSettle();await capture(t,key,'33-language-atlas');
  final node=find.byKey(const ValueKey('atlas-node-1'));await t.ensureVisible(node);await t.pumpAndSettle();await t.tap(node);await t.pumpAndSettle();
  final review=find.byKey(const ValueKey('atlas-review'));await t.scrollUntilVisible(review,100);await t.ensureVisible(review);await t.pumpAndSettle();expect(review,findsOneWidget);
  final open=find.byKey(const ValueKey('atlas-open-lesson'));await t.ensureVisible(open);await t.pumpAndSettle();await t.tap(open);await t.pumpAndSettle();expect(t.widget<AcademyBrief>(find.byType(AcademyBrief)).unit.id,n.unit.id);
 });
 testWidgets('desk exposes real lesson, practice, review and six level choices on compact screens',(t)async{
  t.view.physicalSize=const Size(320,630);t.view.devicePixelRatio=1;addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
  final p=Progress(await SharedPreferences.getInstance()),key=GlobalKey();
  await t.pumpWidget(RepaintBoundary(key:key,child:AdultApp(store:p)));await t.pumpAndSettle();
  expect(find.byType(StudyDesk),findsOneWidget);expect(find.byType(FocusSpace),findsNothing);
  await tapControl(t,'desk-level-menu');
  for(final l in academyLevels){expect(find.byKey(ValueKey('desk-level-$l')),findsOneWidget);}
  Navigator.of(t.element(find.byKey(const ValueKey('desk-level-A1')))).pop();await t.pumpAndSettle();
  await capture(t,key,'45-study-desk-compact');
  expect(find.byKey(const ValueKey('desk-lesson')),findsOneWidget);
  expect(find.byKey(const ValueKey('desk-practice')),findsOneWidget);
  expect(find.byKey(const ValueKey('trail-a1-kh01-01')),findsOneWidget);
  expect(find.text('Guten Tag!'),findsOneWidget);
  await tapControl(t,'desk-lesson');expect(find.byType(LearningJourney),findsOneWidget);
  await tapControl(t,'journey-lesson');expect(find.byType(AcademyBrief),findsOneWidget);
  await t.tap(find.byType(BackButton));await t.pumpAndSettle();
  await t.tap(find.byType(BackButton));await t.pumpAndSettle();
  await tapControl(t,'desk-level-menu');await tapControl(t,'desk-level-A2');expect(p.studyLevel,'A2');
  await tapControl(t,'desk-practice');expect(find.text(season('A2').first.title),findsOneWidget);
  await t.tap(find.byTooltip('العودة إلى مساحة الدراسة'));await t.pumpAndSettle();
  expect(find.byType(StudyDesk),findsOneWidget);
  expect(t.takeException(),isNull);
 });
 testWidgets('persistent learning tabs open real course training and review screens',(t)async{
  t.view.physicalSize=const Size(390,844);t.view.devicePixelRatio=1;addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
  final p=Progress(await SharedPreferences.getInstance()),key=GlobalKey();
  await t.pumpWidget(RepaintBoundary(key:key,child:AdultApp(store:p)));await t.pumpAndSettle();
  await t.tap(find.byKey(const ValueKey('main-tab-1')));await t.pumpAndSettle();
  expect(find.byType(AcademyPanel),findsOneWidget);await capture(t,key,'46-course-tab');
  await t.tap(find.byKey(const ValueKey('main-tab-2')));await t.pumpAndSettle();
  expect(find.byType(CoachSpace),findsOneWidget);await capture(t,key,'47-training-tab');
  await t.tap(find.byKey(const ValueKey('main-tab-3')));await t.pumpAndSettle();
  expect(find.byKey(const ValueKey('tab-errors')),findsOneWidget);await capture(t,key,'48-review-tab');
  await t.tap(find.byKey(const ValueKey('main-tab-0')));await t.pumpAndSettle();
  expect(find.byKey(const ValueKey('study-desk')),findsOneWidget);expect(t.takeException(),isNull);
 });
 test('word scheduling resets mistakes and never advances early',(){
  final first=WordMemory.record(null,100,true);
  expect(first.due,101);expect(WordMemory.record(first,100,true).due,101);
  final next=WordMemory.record(first,101,true);expect(next.due,104);
  final wrong=WordMemory.record(next,102,false);expect(wrong.due,102);expect(wrong.box,0);expect(WordMemory.record(wrong,102,true).due,103);
  for(final unit in originalCourseUnits){expect(lessonWords(unit),isNotEmpty);}
 });
 test('journey keeps the lesson until initial vocabulary recall succeeds',()async{
  final p=Progress(await SharedPreferences.getInstance());
  final first=khutwaChapter01.lessons.first;
  expect(journeySuggestedUnit(p,'A1').id,first.id);
  await p.saveAcademy(first.id,first.tasks.length,first.tasks.length);
  expect(journeySuggestedUnit(p,'A1').id,first.id);
  for(final item in lessonWords(first)){await p.saveWord(item,true);}
  expect(journeySuggestedUnit(p,'A1').id,khutwaChapter01.lessons[1].id);
  await p.saveWord(lessonWords(first).first,false);
  expect(journeySuggestedUnit(p,'A1').id,first.id);
 });
 testWidgets('word study teaches terms before recall without claiming credit',(t)async{
  final p=Progress(await SharedPreferences.getInstance()),items=lessonWords(khutwaChapter01.lessons.first);
  await t.pumpWidget(MaterialApp(home:WordStudy(store:p,items:items)));await t.pumpAndSettle();
  expect(find.text(items.first.term.german),findsOneWidget);
  expect(p.wordMemory(items.first),isNull);
  for(final item in items){expect(p.wordMemory(item),isNull);await tapControl(t,'word-study-next');}
  expect(find.byType(WordPractice),findsOneWidget);
  expect(find.byKey(const ValueKey('word-input')),findsOneWidget);
  await t.pumpWidget(const SizedBox());await t.pumpAndSettle();
 });
 testWidgets('vocabulary recall records real answers',(t)async{
  final p=Progress(await SharedPreferences.getInstance()),items=lessonWords(khutwaChapter01.lessons.first);
  await t.pumpWidget(MaterialApp(home:WordPractice(store:p,items:items)));await t.pumpAndSettle();
  await t.enterText(find.byKey(const ValueKey('word-input')),items.first.term.german);
  await tapControl(t,'word-action');
  expect(p.wordMemory(items.first)?.due,p.currentDay+1);
  await tapControl(t,'word-action');
  await t.enterText(find.byKey(const ValueKey('word-input')),'wrong');
  await tapControl(t,'word-action');expect(p.wordDue(items[1]),isTrue);
  expect(p.dueWords('A1').map((w)=>w.id),contains(items[1].id));
 });
 testWidgets('reader opens on a real exercise and routes the index to voice and world',(t)async{
  t.view.physicalSize=const Size(390,844);t.view.devicePixelRatio=1;addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
  final p=Progress(await SharedPreferences.getInstance()),key=GlobalKey();
  await t.pumpWidget(RepaintBoundary(key:key,child:AdultApp(store:p)));await t.pumpAndSettle();await tapControl(t,'desk-practice');
  expect(find.byType(FocusSpace),findsOneWidget);expect(find.byKey(const ValueKey('answer-1')).hitTestable(),findsOneWidget);expect(find.byKey(const ValueKey('continue-study')),findsOneWidget);expect(find.byKey(const ValueKey('arrival-portal')),findsNothing);await capture(t,key,'34-new-identity-home');
  await openDirectory(t,4);expect(find.byType(CoachSpace),findsOneWidget);await capture(t,key,'35-new-identity-coach');
  await openDirectory(t,2);expect(find.byKey(const ValueKey('arrival-portal')),findsOneWidget);await capture(t,key,'36-new-identity-world');
 });
 test('repair prompts exist on subsequent turns and are distinct',(){for(final c in cases){expect(c.steps.skip(1).any((s)=>s.repairLine!=null),isTrue);for(final s in c.steps){if(s.repairLine!=null)expect(s.repairLine,isNot(s.line));}}});
 test('authored cases have valid choices, writing and explanation',(){expect(cases.length,3);for(final c in cases){expect(c.steps.length,5);expect(c.steps.any((s)=>s.writing),isTrue);for(final s in c.steps){expect(s.matches(s.answer),isTrue);expect(s.matches('xyz'),isFalse);if(!s.writing)expect(s.options.where(s.matches).length,1);expect(s.feedback,isNotEmpty);}}});
 test('best result persists and does not decrease',()async{final prefs=await SharedPreferences.getInstance();final p=Progress(prefs);await p.record(cases.first,4);await p.record(cases.first,2);expect(Progress(prefs).best[cases.first.id],4);});
 test('academy tasks contain original valid scoring variants',(){expect(academyUnits.length,7);expect(academyUnits.map((u)=>u.level).toSet(),academyLevels.toSet());expect(academyUnits.map((u)=>u.id).toSet().length,7);expect(academyExam.tasks.length,6);expect(academyExams.map((u)=>u.level).toSet(),academyLevels.toSet());expect(academyExams.every((u)=>u.exam),isTrue);for(final u in [...academyUnits,...academyExams]){expect(u.tasks.map((t)=>t.kind).toSet().length,3);for(final q in u.tasks){expect(q.matches(q.answer),isTrue);expect(q.matches(''),isFalse);if(q.options.isNotEmpty)expect(q.options.where(q.matches).length,1);}}});
 testWidgets('six academy levels open distinct lessons without losing progress',(t)async{
  t.view.physicalSize=const Size(390,844);t.view.devicePixelRatio=1;addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
  final p=Progress(await SharedPreferences.getInstance()),key=GlobalKey();
  await p.saveAcademy(academyUnits.first.id,4,5);
  await t.pumpWidget(RepaintBoundary(key:key,child:AdultApp(store:p)));await t.pumpAndSettle();await tapControl(t,'desk-practice');
  await openDirectory(t,1);await capture(t,key,'09-six-levels');
  for(final level in academyLevels){
   final chip=find.byKey(ValueKey('level-$level'));await t.ensureVisible(chip);await t.pumpAndSettle();expect(chip.hitTestable(),findsOneWidget);await t.tap(chip);await t.pumpAndSettle();
   final u=academyUnits.firstWhere((u)=>u.level==level);final f=find.byKey(ValueKey('unit-${u.id}'));expect(f,findsOneWidget);await t.ensureVisible(f);await t.pumpAndSettle();await t.tap(f);await t.pumpAndSettle();expect(find.byType(AcademyBrief),findsOneWidget);expect(t.widget<AcademyBrief>(find.byType(AcademyBrief)).unit.id,u.id);
   if(level=='C2')await capture(t,key,'10-c2-lesson');
   await t.tap(find.byType(BackButton));await t.pumpAndSettle();
   final examButton=find.text('افتح الاختبار');await t.scrollUntilVisible(examButton,100);await t.ensureVisible(examButton);await t.pumpAndSettle();await t.tap(examButton);await t.pumpAndSettle();
   final exam=t.widget<AcademyBrief>(find.byType(AcademyBrief)).unit;expect(exam.level,level);expect(exam.exam,isTrue);
   if(level=='C2')await capture(t,key,'11-c2-exam');
   await t.tap(find.byType(BackButton));await t.pumpAndSettle();
  }
  expect(p.academyBest(academyUnits.first.id),4);expect(t.takeException(),isNull);
 });
 testWidgets('expired exam automatically submits without requiring a button',(t)async{
  const channel=MethodChannel('flutter_tts');TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel,(_)async=>1);addTearDown(()=>TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel,null));
  final p=Progress(await SharedPreferences.getInstance());var now=DateTime(2026,12,12,9);
  await t.pumpWidget(MaterialApp(home:AcademyRun(unit:academyExam,store:p,now:()=>now)));await t.pump();
  now=now.add(const Duration(minutes:7));await t.pump(const Duration(seconds:1));await t.pumpAndSettle();
  expect(p.academyBest(academyExam.id),0);expect(find.text('تقرير المهارات'),findsOneWidget);expect(find.text('انتهى الوقت · تم التسليم'),findsOneWidget);
 });
 testWidgets('academy exam does not reveal answers before submitting',(t)async{
  t.view.physicalSize=const Size(390,844);t.view.devicePixelRatio=1;addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
  const channel=MethodChannel('flutter_tts');TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel,(_)async=>1);addTearDown(()=>TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel,null));
  final p=Progress(await SharedPreferences.getInstance()),key=GlobalKey();
  await t.pumpWidget(RepaintBoundary(key:key,child:AdultApp(store:p)));await t.pumpAndSettle();await tapControl(t,'desk-practice');
  await openDirectory(t,1);await capture(t,key,'06-academy');
  final examButton=find.text('افتح الاختبار');await t.scrollUntilVisible(examButton,120);await t.ensureVisible(examButton);await t.pumpAndSettle();expect(examButton.hitTestable(),findsOneWidget);await t.tap(examButton);await t.pumpAndSettle();
  await t.tap(find.text('ابدأ الوقت'));await t.pumpAndSettle();await capture(t,key,'07-exam');
  for(int i=0;i<academyExam.tasks.length;i++){final q=academyExam.tasks[i];if(q.options.isEmpty){await t.ensureVisible(find.byType(TextField));await t.enterText(find.byType(TextField),q.answer);t.testTextInput.hide();}else{await t.ensureVisible(find.text(q.answer));await t.pumpAndSettle();await t.tap(find.text(q.answer));}await t.pumpAndSettle();expect(find.text(q.explanation),findsNothing);await t.tap(find.text(i==academyExam.tasks.length-1?'سلّم الاختبار':'التالي'));await t.pumpAndSettle();}
  expect(p.academyBest(academyExam.id),6);expect(find.text('تقرير المهارات'),findsOneWidget);await capture(t,key,'08-exam-report');expect(t.takeException(),isNull);
 });
 testWidgets('complete real scenario, correction and save',(t)async{
  t.view.physicalSize=const Size(390,844);t.view.devicePixelRatio=1;addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
  const channel=MethodChannel('flutter_tts');
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel,(_)async=>1);
  addTearDown(()=>TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel,null));
  final p=Progress(await SharedPreferences.getInstance()),key=GlobalKey();
  await t.pumpWidget(RepaintBoundary(key:key,child:AdultApp(store:p)));await t.pumpAndSettle();await tapControl(t,'desk-practice');await capture(t,key,'01-home');
  await openDirectory(t,2);final caseLink=find.byKey(ValueKey('world-case-${cases.first.id}'));await t.scrollUntilVisible(caseLink,130);await t.ensureVisible(caseLink);await t.pumpAndSettle();await t.tap(caseLink);await t.pumpAndSettle();await capture(t,key,'02-brief');
  await t.tap(find.text('ادخل الحوار'));await t.pumpAndSettle();await capture(t,key,'03-session');
  final c=cases.first;
  for(int i=0;i<c.steps.length;i++){final s=c.steps[i];if(i==1){expect(find.text(s.repairLine!),findsOneWidget);expect(find.text(s.line),findsNothing);}if(s.writing){await t.ensureVisible(find.byType(TextField));await t.pumpAndSettle();await t.enterText(find.byType(TextField),s.answer);t.testTextInput.hide();}else{final chosen=i==0?s.options.firstWhere((o)=>!s.matches(o)):s.answer;expect(find.text(chosen),findsOneWidget,reason:'question ${i+1}');await t.ensureVisible(find.text(chosen));await t.pumpAndSettle();await t.tap(find.text(chosen));}
   await t.pumpAndSettle();expect(t.widget<FilledButton>(find.widgetWithText(FilledButton,'تحقق من ردك')).onPressed,isNotNull);await t.tap(find.text('تحقق من ردك'));await t.pumpAndSettle();if(i==0){expect(find.text('صياغة مقترحة'),findsOneWidget);await capture(t,key,'04-feedback');}
   await t.tap(find.text(i==c.steps.length-1?'احفظ النتيجة':'تابع الحوار'));await t.pumpAndSettle();}
  expect(p.best[c.id],4);expect(Progress(await SharedPreferences.getInstance()).best[c.id],4);await capture(t,key,'05-result');expect(t.takeException(),isNull);
 });
 test('all Berlin pages have unique ids, complete replies and a source',(){
   expect(berlin.length,18);
   expect(berlin.map((s)=>s.id).toSet().length,berlin.length);
   for(final l in academyLevels){
     expect(season(l).map((s)=>s.panel).toList(),[0,1,2]);
     for(final s in season(l)){
       expect(s.answers.toSet().length,3);expect(s.correct,inInclusiveRange(0,2));
       expect(s.blocks.length,4);expect(s.gapText.split('…').length,2);
       expect(s.accepts(s.keys.first.toUpperCase()),isTrue);expect(s.accepts(''),isFalse);
       expect(Uri.parse(s.source.url).scheme,'https');expect(s.phrases.length,3);
     }
   }
 });
 test('spaced recall persists, ignores early repeats and restarts after help',()async{
   final prefs=await SharedPreferences.getInstance(),p=Progress(prefs),s=berlin.first;
   await p.finishScene(s,true,day:100);
   expect(Progress(prefs).recall(s)!.due,101);
   await p.finishScene(s,true,day:100);expect(p.recall(s)!.due,101);
   await p.finishScene(s,true,day:101);expect(p.recall(s)!.due,104);
   await p.finishScene(s,true,day:104);expect(p.recall(s)!.due,111);
   await p.finishScene(s,false,day:111);expect(p.recall(s)!.due,112);expect(p.recall(s)!.strength,0);
   expect(p.recall(berlin[1]),isNull);expect(p.academyBest(academyUnits.first.id),isNull);
 });
 testWidgets('read, correct, construct, restart, recall, then open a second scene',(t)async{
   t.view.physicalSize=const Size(390,844);t.view.devicePixelRatio=1;addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
   final prefs=await SharedPreferences.getInstance(),p=Progress(prefs),key=GlobalKey();
   await t.pumpWidget(RepaintBoundary(key:key,child:AdultApp(store:p)));await t.pumpAndSettle();await tapControl(t,'desk-practice');
   await capture(t,key,'37-berlin');
   await tapControl(t,'answer-2');expect(find.text('جرّب مرة أخرى'),findsOneWidget);
   await tapControl(t,'answer-1');expect(find.text('فهمت الرسالة'),findsOneWidget);
   await capture(t,key,'38-meaning');
   await tapControl(t,'to-reply');expect(p.phaseOf(berlin.first),1);
   await tapControl(t,'piece-1');expect(find.text('جرّب ترتيبًا آخر'),findsOneWidget);
   for(final i in [0,1,2,3]){
     await tapControl(t,'piece-$i');if(i==1)await capture(t,key,'39-reply');
   }
   await tapControl(t,'to-recall');expect(p.phaseOf(berlin.first),2);
   await t.pumpWidget(const SizedBox());await t.pumpAndSettle();
   final p2=Progress(prefs);
   await t.pumpWidget(RepaintBoundary(key:key,child:AdultApp(store:p2)));await t.pumpAndSettle();await tapControl(t,'desk-practice');
   final field=find.byKey(const ValueKey('recall-input'));
   expect(field,findsOneWidget);
   await t.enterText(field,'vier');t.testTextInput.hide();await t.pumpAndSettle();
   await tapControl(t,'check-recall');expect(p2.recall(berlin.first),isNull);
   await t.enterText(field,'fünf');t.testTextInput.hide();await t.pumpAndSettle();await capture(t,key,'40-recall');
   await tapControl(t,'check-recall');expect(p2.recall(berlin.first)?.solo,isFalse);
   expect(p2.recall(berlin.first)?.due,p2.currentDay+1);await capture(t,key,'41-success');
   await tapControl(t,'later');expect(find.text('17:30'),findsOneWidget);expect(find.text('halb sechs'),findsOneWidget);
   await tapControl(t,'earlier');expect(find.text('16:30'),findsOneWidget);await capture(t,key,'43-clock-lab');
   expect(Progress(prefs).initialScene('A1'),berlin[1]);
   await tapControl(t,'next-scene');expect(find.text(berlin[1].title),findsOneWidget);
   await capture(t,key,'42-cafe');
   await tapControl(t,'contents');await tapControl(t,'story-A1-3');await capture(t,key,'44-station');expect(t.takeException(),isNull);
 });
 testWidgets('small reader, settings, references, all German levels and due review',(t)async{
   t.view.physicalSize=const Size(320,630);t.view.devicePixelRatio=1;addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
   final prefs=await SharedPreferences.getInstance(),p=Progress(prefs);
   await p.finishScene(berlin.first,true,day:p.currentDay-1);
   await t.pumpWidget(AdultApp(store:p));await t.pumpAndSettle();await tapControl(t,'desk-practice');
   expect(find.byKey(const ValueKey('recall-input')),findsOneWidget);
   await tapControl(t,'reader-options');await t.tap(find.text('تكبير النص'));await t.pumpAndSettle();
   await t.tap(find.text('القراءة بلا رسومات'));await t.pumpAndSettle();
   await t.tap(find.text('تم'));await t.pumpAndSettle();expect(Progress(prefs).large,isTrue);expect(p.simple,isTrue);
   await tapControl(t,'scene-source');expect(find.text('مرجع المشهد'),findsOneWidget);
   Navigator.of(t.element(find.text('مرجع المشهد'))).pop();await t.pumpAndSettle();
   for(final l in academyLevels.skip(1)){
     await tapControl(t,'contents');await tapControl(t,'story-level-$l');
     expect(find.text(season(l).first.title),findsOneWidget);expect(find.byType(SceneArt),findsNothing);
     expect(t.takeException(),isNull);
   }
 });
 testWidgets('every Berlin conversation can be completed without revealing the solution',(t)async{
   t.view.physicalSize=const Size(360,760);t.view.devicePixelRatio=1;addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
   final p=Progress(await SharedPreferences.getInstance());
   await t.pumpWidget(AdultApp(store:p));await t.pumpAndSettle();await tapControl(t,'desk-practice');
   for(final l in academyLevels){
     if(l!=p.studyLevel){await tapControl(t,'contents');await tapControl(t,'story-level-$l');}
     for(final s in season(l)){
       expect(find.text(s.title),findsOneWidget);
       await tapControl(t,'answer-${s.correct}');await tapControl(t,'to-reply');
       for(int i=0;i<s.blocks.length;i++){await tapControl(t,'piece-$i');}
       await tapControl(t,'to-recall');
       final field=find.byKey(const ValueKey('recall-input'));
       await t.ensureVisible(field);await t.enterText(field,s.keys.first);t.testTextInput.hide();await t.pumpAndSettle();
       await tapControl(t,'check-recall');expect(p.recall(s)?.solo,isTrue);
       if(s.panel<2)await tapControl(t,'next-scene');
       expect(t.takeException(),isNull);
     }
   }
   expect(berlin.where((s)=>p.recall(s)!=null),hasLength(18));
 });
 test('balanced choices keep every option and cover each position in full groups',(){
   for(final u in reviewSources){
     final counts=<int,List<int>>{};
     final choices=arrangeChoices(u.tasks);
     for(var i=0;i<u.tasks.length;i++){
       final q=u.tasks[i],ordered=choices[i];
       expect(ordered,unorderedEquals(q.options));
       if(ordered.isEmpty)continue;
       expect(ordered.where(q.matches).length,1);
       final positions=counts.putIfAbsent(ordered.length,()=>[]);
       positions.add(ordered.indexWhere(q.matches));
       if(positions.length==ordered.length){
         expect(positions.toSet().length,ordered.length);
         positions.clear();
       }
     }
   }
 });
 testWidgets('going back in an exam keeps answer positions and selection',(t)async{
   const channel=MethodChannel('flutter_tts');TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel,(_)async=>1);
   addTearDown(()=>TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel,null));
   t.view.physicalSize=const Size(390,844);t.view.devicePixelRatio=1;addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
   final p=Progress(await SharedPreferences.getInstance());
   await t.pumpWidget(MaterialApp(theme:readingTheme(),home:AcademyRun(unit:academyExam,store:p)));await t.pumpAndSettle();
   final q=academyExam.tasks.first;
   List<double> positions()=>q.options.map((v)=>t.getTopLeft(find.text(v)).dy).toList();
   final previous=positions();
   await t.tap(find.text(q.answer));await t.pumpAndSettle();
   await t.tap(find.text('التالي'));await t.pumpAndSettle();
   final first=find.widgetWithText(ChoiceChip,'1');
   await t.ensureVisible(first);await t.pumpAndSettle();await t.tap(first);await t.pumpAndSettle();
   expect(positions(),previous);expect(find.text('1 مجاب من 6'),findsOneWidget);
   await t.pumpWidget(const SizedBox());await t.pumpAndSettle();
 });
 testWidgets('the listening control sends full German to the device using the saved rate',(t)async{
   const channel=MethodChannel('flutter_tts');final calls=<MethodCall>[];
   TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel,(call)async{calls.add(call);return 1;});
   addTearDown(()=>TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel,null));
   final p=Progress(await SharedPreferences.getInstance());await p.setReading('slow',true);
   await t.pumpWidget(AdultApp(store:p));await t.pumpAndSettle();await tapControl(t,'desk-practice');
   await tapControl(t,'hear');
   expect(calls.any((c)=>c.method=='setLanguage'&&c.arguments=='de-DE'),isTrue);
   expect(calls.any((c)=>c.method=='setSpeechRate'&&c.arguments==.32),isTrue);
   expect(calls.any((c)=>c.method=='speak'&&c.arguments.toString().contains('Wir treffen uns um halb vier.')),isTrue);
   await t.pumpWidget(const SizedBox());await t.pumpAndSettle();
 });
}
