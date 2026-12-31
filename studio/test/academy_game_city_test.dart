import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('memory rounds draw unique words and meanings across every level; only perfect six-card rounds record a best time',()async{
    final l=await Learning.load();
    for(final level in Learning.levels){
      final pool=memoryWords(l,level),round=memoryRound(pool,0);
      expect(round.length,6);
      expect(round.map((w)=>Exercise.normalize(w.de)).toSet().length,6);
      expect(round.map((w)=>Exercise.normalize(w.ar)).toSet().length,6);
      expect(memoryRound(pool,1).first.de,isNot(round.first.de));
    }
    await saveMemoryBest(l,'A1',5,6,1);expect(memoryBest(l,'A1'),isNull);
    await saveMemoryBest(l,'A1',6,6,20);await saveMemoryBest(l,'A1',6,6,30);
    expect(memoryBest(await Learning.load(),'A1'),20);
    await saveMemoryBest(l,'A1',6,6,15);expect(memoryBest(l,'A1'),15);
  });
  test('written recall prioritizes failed words and then unseen words',()async{
    final l=await Learning.load();
    final pool=memoryWords(l,'A1'),wrong=pool.last,done=pool.first;
    expect(acceptsMemoryWord(wrong,wrong.de),isTrue);
    expect(acceptsMemoryWord(wrong,''),isFalse);
    await saveAcademyAnswer(l,'memory_recall',recallWordId('A1',wrong),false);
    await saveAcademyAnswer(l,'memory_recall',recallWordId('A1',done),true);
    final restored=await Learning.load();
    expect(recallQueue(restored,'A1').first.de,wrong.de);
    expect(recallQueue(restored,'A1').any((w)=>w.de==done.de),isFalse);
    expect(academyWeaknesses(restored).any((v)=>v.id=='memory-recall:A1'),isTrue);
    expect(restored.attempted,0);
  });
  testWidgets('recall game shows study cards, saves wrong and corrected answers',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    const word=MemoryWord('Bahnhof','محطة القطار');
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:AcademyRecallGame(l:l,initialLevel:'A1',initialWords:[word])));
    await tester.pumpAndSettle();
    expect(find.text('Bahnhof'),findsOneWidget);
    await tester.tap(find.text('أخفِ الكلمات وابدأ'));await tester.pumpAndSettle();
    expect(find.text('Bahnhof'),findsNothing);
    await tester.enterText(find.byType(TextField),'Flughafen');await tester.pumpAndSettle();
    await tester.tap(find.text('تحقق من الكتابة'));await tester.pumpAndSettle();
    expect(academyLastAnswer(l,'memory_recall',recallWordId('A1',word)),isFalse);
    expect(find.text('Bahnhof'),findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());await tester.pumpAndSettle();
    await tester.pumpWidget(MaterialApp(home:AcademyRecallGame(l:l,initialLevel:'A1',initialWords:[word])));await tester.pumpAndSettle();
    await tester.tap(find.text('أخفِ الكلمات وابدأ'));await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField),'Bahnhof');await tester.pumpAndSettle();
    await tester.tap(find.text('تحقق من الكتابة'));await tester.pumpAndSettle();
    expect(academyLastAnswer(l,'memory_recall',recallWordId('A1',word)),isTrue);
    expect(l.attempted,0);
    expect(tester.takeException(),isNull);
  });
  testWidgets('focus preview is opt-in and sends a real platform request',(tester)async{
    const channel=MethodChannel('khutwa/focus');
    final calls=<String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel,(call)async{
      calls.add(call.method);return call.method=='enable'||call.method=='preview';
    });
    addTearDown(()=>TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel,null));
    await tester.pumpWidget(const MaterialApp(home:AcademyFocusSettings()));await tester.pumpAndSettle();
    expect(calls,['status']);
    expect(tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,isFalse);
    await tester.tap(find.byType(SwitchListTile));await tester.pumpAndSettle();
    expect(calls,['status','enable']);
    await tester.ensureVisible(find.text('جرّب إشعارًا الآن'));await tester.tap(find.text('جرّب إشعارًا الآن'));await tester.pumpAndSettle();
    expect(calls,['status','enable','preview']);
    expect(find.textContaining('أرسلنا سؤالًا تجريبيًا'),findsOneWidget);
    await tester.ensureVisible(find.byType(SwitchListTile));await tester.tap(find.byType(SwitchListTile));await tester.pumpAndSettle();
    expect(calls.last,'disable');
  });
  testWidgets('memory sprint starts in timed mode', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    await tester.pumpWidget(MaterialApp(home:AcademyMemoryGame(l:l,initialTimed:true)));
    await tester.pumpAndSettle();
    expect(find.text('سباق الذاكرة'),findsOneWidget);
    expect(tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,isTrue);
  });
  testWidgets('static fallback advances automatically', (tester)async{
    await tester.pumpWidget(const MaterialApp(home:LinaLaunchGreeting(playVideo:false,duration:Duration(milliseconds:300),child:Text('Learning ready'))));
    expect(find.text('Khutwa Lina'),findsOneWidget);
    await tester.pump(const Duration(milliseconds:301));
    expect(find.text('Learning ready'),findsOneWidget);
  });
  testWidgets('English greeting uses real logo and dismisses to existing app',(tester)async{
    await tester.pumpWidget(const MaterialApp(home:LinaLaunchGreeting(playVideo:false,child:Text('Existing shell'))));
    expect(find.text('Khutwa Lina'),findsOneWidget);
    expect(find.text('Learn. Play. Connect.'),findsOneWidget);
    expect(find.byType(Image),findsOneWidget);
    expect(find.text('متابعة'),findsNothing);
    expect(find.byType(TextButton),findsNothing);
    await tester.pump(const Duration(milliseconds:2199));
    expect(find.text('Existing shell'),findsNothing);
    await tester.pump(const Duration(milliseconds:2));
    await tester.pumpAndSettle();
    expect(find.text('Existing shell'),findsOneWidget);
  });
  testWidgets('spatial recall requeues mistakes and keeps dark mode on a new route',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!..started=true;
    await tester.pumpWidget(KhutwaApp(learning:l));await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(Shell))).push(MaterialPageRoute<void>(builder:(_)=>SpatialRecall(l:l)));
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(find.byType(SpatialRecall))).brightness,Brightness.dark);
    await tester.ensureVisible(find.text('أخفِ الجملة واختبرني'));
    await tester.tap(find.text('أخفِ الجملة واختبرني'));await tester.pumpAndSettle();
    await tester.tap(find.text('unter'));await tester.pumpAndSettle();
    expect(l.prefs.getStringList('spatial.retry.v1'),contains('0'));
    expect(find.text('Der Ball ist auf dem Tisch.'),findsOneWidget);
  });
}
