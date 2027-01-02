import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';

Future<void> capture(WidgetTester tester,GlobalKey key,String name)async{
  await tester.runAsync(()async{
    final context=tester.element(find.byType(Scaffold).first);
    await precacheImage(MemoryImage(logoBytes),context);
    await precacheImage(const AssetImage(berlinArt),context);
    await precacheImage(const AssetImage(cafeArt),context);
    for(final widget in tester.widgetList<Image>(find.byType(Image))){
      await precacheImage(widget.image,context);
    }
  });
  await tester.pumpAndSettle();
  final boundary=key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(()async{
    final image=await boundary.toImage(pixelRatio:2);
    final png=await image.toByteData(format:ui.ImageByteFormat.png);
    final dir=Directory('evidence');await dir.create(recursive:true);
    await File('evidence/$name.png').writeAsBytes(png!.buffer.asUint8List());
    image.dispose();
  });
}
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final font=FontLoader('NotoSansArabic');
    font.addFont(rootBundle.load('assets/fonts/NotoSansArabic-Regular.ttf'));
    font.addFont(rootBundle.load('assets/fonts/NotoSansArabic-Bold.ttf'));
    await font.load();
    final latin=FontLoader('NotoSans');
    latin.addFont(rootBundle.load('assets/fonts/NotoSans-Regular.ttf'));
    latin.addFont(rootBundle.load('assets/fonts/NotoSans-Bold.ttf'));
    await latin.load();
    final material=FontLoader('MaterialIcons');
    material.addFont(File('assets/fonts/MaterialIcons-Regular.otf').readAsBytes().then(ByteData.sublistView));
    await material.load();
  });
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('all source-backed units, all levels, mastery and review scheduling',()async{
    final l=await Learning.load();
    expect(l.units.length,107);
    expect(l.units.fold<int>(0,(n,u)=>n+u.steps.length),693);
    for(final level in Learning.levels){expect(l.forLevel(level),isNotEmpty);}
    for(final u in l.units){
      expect(u.steps,isNotEmpty);
      for(final q in u.steps){expect(q.accepts(q.answer),isTrue);expect(q.accepts('not an answer'),isFalse);}
    }
    final u=l.next,d=DateTime(2026,12,9);
    expect(l.finish(u,3,now:d),isFalse);
    l.record(u,0,false,now:d);expect(l.due(d).length,1);
    l.record(u,0,true,now:d);expect(l.due(d),isEmpty);expect(l.due(DateTime(2026,12,10)).length,1);
    expect(l.finish(u,u.threshold,now:d),isTrue);
    l.name='Test';l.started=true;await l.save();
    final restored=await Learning.load();
    expect(restored.name,'Test');expect(restored.completed[u.id],u.threshold);expect(restored.attempted,2);expect(restored.correct,1);expect(restored.next.id,isNot(u.id));
    expect(restored.wordsDue(d).length,u.words.length);
    final word=restored.wordsDue(d).first;
    restored.rate(word,true,now:d);
    expect(restored.wordsDue(d).any((w)=>w.id==word.id),isFalse);
    expect(restored.wordsDue(DateTime(2026,12,10)).any((w)=>w.id==word.id),isTrue);
    restored.finishConversation('intro',2);restored.finishConversation('intro',1);
    await restored.save();
    final again=await Learning.load();
    expect(again.conversations['intro'],2);
    expect(again.cards[word.id]?['stage'],1);
    expect(again.completed.length,1);
    again.drafts[u.id]={'at':0,'score':0,'checked':true,'order':[],'journal':[{'answer':'wrong','expected':u.steps[0].answer,'why':u.steps[0].why,'right':'no'}]};
    await again.save();
    final resumed=await Learning.load();
    expect(resumed.draft(u)?['checked'],true);
    expect(resumed.draft(u)?['at'],0);
    expect(resumed.draft(u)?['score'],0);
    resumed.drafts[u.id]!['score']=1;
    expect(resumed.draft(u),isNull);
    final listening=await const ListeningLibrary().load();
    expect(listening.length,6);
    for(final s in listening){
      expect((await rootBundle.load('assets/'+s.audio)).lengthInBytes,greaterThan(1000));
      for(final p in s.pairs){if(p['audio'] is String){expect((await rootBundle.load('assets/'+(p['audio'] as String))).lengthInBytes,greaterThan(1000));}}
    }

    final items=resumed.dailyChallenge(d);
    expect(items.length,5);expect(items.map((r)=>r.key).toSet().length,5);
    expect(items.every((r)=>resumed.byId(r.unit)!.level==resumed.level),isTrue);
    expect(resumed.finishChallenge(resumed.challengeKey(d),3),isTrue);
    expect(resumed.finishChallenge(resumed.challengeKey(d),5),isFalse);
    resumed.favorites.add('first:0');await resumed.save();
    final latest=await Learning.load();
    expect(latest.challenges[resumed.challengeKey(d)],3);
    expect(latest.favorites,contains('first:0'));
    expect(latest.completed.length,1);
    expect(phraseGroups.fold<int>(0,(n,g)=>n+g.phrases.length),48);
    expect(scenarios.length,12);
    expect(scenarios.map((s)=>s.id).toSet().length,scenarios.length);
    expect(scenarios.map((s)=>s.level).toSet(),Learning.levels.toSet());
    for(final scene in scenarios.where((s)=>['B1','B2','C1','C2'].contains(s.level))){
      expect(scene.turns.map((t)=>t.correct).toSet(),{0,1,2});
      expect(replyMeanings[scene.id]?.length,scene.turns.length);
      for(final turn in scene.turns){
        expect(turn.task?.trim(),isNotEmpty);
        expect(turn.options.toSet().length,3);
        expect(turn.explanation.trim(),isNotEmpty);
      }
    }
    for(final scene in scenarios){expect(scene.turns.length,3);for(final turn in scene.turns){expect(turn.correct,inInclusiveRange(0,turn.options.length-1));}}

  });
  testWidgets('first-run setup, path, a real answer and due review', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    tester.view.physicalSize=const Size(390,844);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    final shot=GlobalKey();await tester.pumpWidget(RepaintBoundary(key:shot,child:KhutwaApp(learning:l)));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(find.byType(WelcomePage),findsOneWidget);await capture(tester,shot,'01-welcome');
    await tester.ensureVisible(find.text('ابدأ الآن'));
    await tester.tap(find.text('ابدأ الآن'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    await capture(tester,shot,'20-setup');
    await tester.tap(find.text('التالي'));await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byType(TextField),140,scrollable:find.byType(Scrollable).first);
    await tester.ensureVisible(find.byType(TextField));await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField),'أحمد');
    tester.testTextInput.hide();await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    for(int i=0;i<3;i++){
      await tester.tap(find.text('التالي'));await tester.pumpAndSettle();
      await capture(tester,shot,'50-onboarding-preference-$i');
    }
await tester.tap(find.text('ابدأ رحلتي'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(find.text('أهلًا أحمد'),findsOneWidget);await capture(tester,shot,'02-home');
    await tester.scrollUntilVisible(find.text('المسار'),160,scrollable:find.byType(Scrollable).first);await tester.tap(find.text('المسار'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(find.byType(LessonRoad),findsOneWidget);await capture(tester,shot,'03-path');
    await tester.tap(find.text('الرئيسية'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);

    await tester.scrollUntilVisible(find.text('ابدأ التعلم'),160,scrollable:find.byType(Scrollable).first);await tester.tap(find.text('ابدأ التعلم'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(find.byType(LinaGuidedPage),findsOneWidget);
    await capture(tester,shot,'60-guided-first-example');
    await tester.tap(find.text('الشرح والأمثلة'));await tester.pumpAndSettle();
    expect(find.text('Guten Morgen! Ich heiße Lina.'),findsOneWidget);await capture(tester,shot,'04-brief');
    await tester.tap(find.text('ابدأ التمارين'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    await tester.tap(find.text('مساء الخير'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    await tester.tap(find.text('تحقق من الإجابة'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(find.text('تعلّم من الخطأ'),findsOneWidget);expect(l.due().length,1);await capture(tester,shot,'05-exercise');
    await tester.tap(find.byIcon(Icons.close_rounded));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(l.draft(l.next)?['checked'],true);
    await tester.scrollUntilVisible(find.text('تابع من حيث توقفت'),160,scrollable:find.byType(Scrollable).first);
    await tester.tap(find.text('تابع من حيث توقفت'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(find.byType(ExercisePage),findsOneWidget);
    expect(find.text('تعلّم من الخطأ'),findsOneWidget);
    expect(l.attempted,1);
    await tester.tap(find.byIcon(Icons.close_rounded));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    await tester.tap(find.text('المراجعة'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(find.text('ابدأ المراجعة'),findsOneWidget);
    await tester.tap(find.text('ابدأ المراجعة'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    await tester.tap(find.text('صباح الخير'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    await tester.tap(find.text('تحقق من الإجابة'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    await tester.tap(find.text('متابعة'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(l.due(),isEmpty);
    expect(find.text('خطوة رائعة!'),findsOneWidget);await capture(tester,shot,'06-result');
    expect(tester.takeException(),isNull);
  });

  testWidgets('practical tools, real phrase filtering and profile at 360px', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;l.started=true;l.name='أحمد';
    tester.view.physicalSize=const Size(360,740);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    final shot=GlobalKey();await tester.pumpWidget(RepaintBoundary(key:shot,child:KhutwaApp(learning:l)));await tester.pumpAndSettle();
    expect(tester.takeException(),isNull);
    expect(find.byType(NavigationDestination),findsNWidgets(4));
    expect(find.text('دليل الحياة'),findsNothing);
    await tester.tap(find.text('تدرّب'));await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('العالم والألعاب'),140,scrollable:find.byType(Scrollable).first);
    await tester.ensureVisible(find.text('العالم والألعاب'));await tester.pumpAndSettle();
    await tester.tap(find.text('العالم والألعاب'));await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('دليل الحياة'),160,scrollable:find.byType(Scrollable).first);await tester.ensureVisible(find.text('دليل الحياة'));await tester.pumpAndSettle();expect(find.text('دليل الحياة').hitTestable(),findsOneWidget);await tester.tap(find.text('دليل الحياة'));await tester.pumpAndSettle();
    expect(find.byType(LifeGuide),findsOneWidget);
    await tester.enterText(find.byType(TextField),'Kaution');tester.testTextInput.hide();await tester.pumpAndSettle();
    expect(find.text('Wie hoch ist die Kaution?'),findsOneWidget);
    await tester.scrollUntilVisible(find.byTooltip('حفظ العبارة'),130,scrollable:find.byType(Scrollable).first);
    await tester.tap(find.byTooltip('حفظ العبارة'));await tester.pumpAndSettle();expect(l.favorites.length,1);
    await capture(tester,shot,'07-life-guide');expect(tester.takeException(),isNull);
    await tester.tap(find.byType(BackButton));await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('تحدي اليوم'),160,scrollable:find.byType(Scrollable).first);await tester.ensureVisible(find.text('تحدي اليوم'));await tester.pumpAndSettle();expect(find.text('تحدي اليوم').hitTestable(),findsOneWidget);await tester.tap(find.text('تحدي اليوم'));await tester.pumpAndSettle();expect(find.byType(DailyHub),findsOneWidget);
    await capture(tester,shot,'08-daily');expect(tester.takeException(),isNull);
    await tester.tap(find.byType(BackButton));await tester.pumpAndSettle();
    await tester.tap(find.text('تدرّب'));await tester.pumpAndSettle();
    await tester.tap(find.text('مهارات اللغة'));await tester.pumpAndSettle();
    final conversations=find.text('المحادثات');
    if(conversations.evaluate().isEmpty)await tester.scrollUntilVisible(conversations,-160,scrollable:find.byType(Scrollable).first);
    await tester.ensureVisible(conversations);await tester.pumpAndSettle();
    await tester.tap(conversations);await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    await capture(tester,shot,'09-conversations');
    await tester.tap(find.text('ملفي').last);await tester.pumpAndSettle();await tester.scrollUntilVisible(find.text('إنجازاتي'),160,scrollable:find.byType(Scrollable).first);expect(find.text('إنجازاتي'),findsOneWidget);
    await capture(tester,shot,'10-profile');expect(tester.takeException(),isNull);
  });

  test('resume a later lesson without moving the whole course or the goal', () async {
    final l = await Learning.load();
    final cafe = l.byId('cafe')!;
    l.drafts[cafe.id] = {'at':0,'score':0,'checked':false,'order':[],'journal':[]};
    await l.save();
    final reloaded = await Learning.load();
    expect(reloaded.next.id, 'cafe');
    expect(reloaded.nextIn('B1').level,'B1');
    reloaded.drafts.clear();
    expect(reloaded.next.id,'greetings');
    final day = DateTime(2026,12,9);
    reloaded.finish(cafe, cafe.steps.length, now:day);
    reloaded.finish(cafe, cafe.steps.length, now:day);
    final reading = reloaded.forLevel('A1',reading:true).first;
    reloaded.finish(reading,reading.steps.length,now:day);
    expect(reloaded.lessonsOn(day),1);
    expect(reloaded.lessonCount,1);
    final tomorrow=DateTime(2026,12,10);
    reloaded.finish(cafe, cafe.steps.length, now:tomorrow);
    expect(reloaded.lessonsOn(tomorrow),1);
    for(final s in scenarios) {
      expect(replyMeanings[s.id]?.length,s.turns.length);
    }
    for (final unit in l.units) {
      expect((await rootBundle.load(unit.image)).lengthInBytes, greaterThan(1000));
    }
  });

  testWidgets('cafe feedback, speech screen, saved reply, restart and actual score', (tester) async {
    final l = (await tester.runAsync(()=>Learning.load()))!;
    l.started = true;
    l.name = 'أحمد';
    final cafe = scenarios.firstWhere((s)=>s.id=='order');
    tester.view.physicalSize = const Size(360,740);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize); addTearDown(tester.view.resetDevicePixelRatio);
    final shot = GlobalKey();
    Future<void> tap(String text) async {
      final candidates = find.text(text);
      if (candidates.evaluate().isEmpty) {
        await tester.scrollUntilVisible(candidates, 180,
          scrollable: find.byType(Scrollable).first, maxScrolls: 10);
      }
      final item=candidates.first;
      await tester.ensureVisible(item);
      await tester.pumpAndSettle();
      await tester.tap(item);
      await tester.pumpAndSettle();
      expect(tester.takeException(),isNull);
    }
    Future<void> back() async {
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }
    await tester.pumpWidget(RepaintBoundary(key:shot,child:KhutwaApp(learning:l)));
    await tester.pumpAndSettle();
    await tap('تدرّب');
    await tap('مكتبة وأدوات');
    await tap('مكتبة لينا الإعلامية');
    expect(find.byType(LinaMediaCenter), findsOneWidget);
    await capture(tester,shot,'11-library');
    await back();
    await tap('الرئيسية');
    await tap('المسار');
    await tap('في المقهى');
    await tap('الشرح والأمثلة');
    await tap('تدرّب على المحادثة · طلب مشروب في المقهى');
    await tap('أظهر المعنى');
    expect(find.text('ماذا تود أن تشرب؟'), findsOneWidget);
    await capture(tester,shot,'12-cafe');
    await tap('Ein Wasser, bitte.');
    expect(find.text('طلبت ماءً. المطلوب هنا قهوة.'),findsOneWidget);
    await tap('احفظ للمراجعة');
    expect(l.wordsDue().single.german, 'Einen Kaffee, bitte.');
    await capture(tester,shot,'13-correction');
    await tap('تدرّب على الرد');
    expect(find.byType(SpeakingPage),findsOneWidget);
    await capture(tester,shot,'14-speak');
    await tap('تدرّب بالكتابة');
    await tester.enterText(find.byType(TextField),'Ein Kaffee, bitte.');
    tester.testTextInput.hide(); await tester.pumpAndSettle();
    await tap('قارن إجابتي');
    expect(find.textContaining('نقول einen Kaffee'),findsOneWidget);
    await back();
    await tap('متابعة');
    await back();
    final restored = (await tester.runAsync(()=>Learning.load()))!;
    expect(restored.dialogueDrafts['order'],[1,1]);
    expect(restored.wordsDue().single.arabic,'قهوة من فضلك.');
    await tester.pumpWidget(MaterialApp(home:DialoguePage(l:restored,scene:cafe)));
    await tester.pumpAndSettle();
    expect(find.text('Mit Milch oder ohne Milch?'),findsOneWidget);
    await tap('Mit Milch, bitte.');
    await tap('متابعة');
    await tap('Hier, bitte. Danke!');
    await tap('متابعة');
    expect(find.text('أكملت المحادثة!'),findsOneWidget);
    final done=(await tester.runAsync(()=>Learning.load()))!;
    expect(done.conversations['order'],2);
    expect(done.dialogueDrafts, isEmpty);
    expect(done.today,0);
    done.rate(done.wordsDue().single,true);
    await done.save();
    expect((await tester.runAsync(()=>Learning.load()))!.wordsDue(),isEmpty);
  });
  testWidgets('advanced C2 dialogue shows the task before answering and saves the result', (tester) async {
    final l=(await tester.runAsync(()=>Learning.load()))!;
    final scene=scenarios.firstWhere((s)=>s.id=='nuance_c2');
    tester.view.physicalSize=const Size(390,844);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:DialoguePage(l:l,scene:scene)));
    await tester.pumpAndSettle();
    for(final turn in scene.turns){
      final task=find.text(turn.task!);
      if(task.evaluate().isEmpty) {
        await tester.scrollUntilVisible(task,120,scrollable:find.byType(Scrollable).first);
      }
      expect(task,findsOneWidget);
      final answer=find.text(turn.options[turn.correct]);
      if(answer.evaluate().isEmpty) {
        await tester.scrollUntilVisible(answer,120,scrollable:find.byType(Scrollable).first);
      }
      await tester.ensureVisible(answer);
      await tester.tap(answer);
      await tester.pumpAndSettle();
      final feedback=find.text('رد مناسب!');
      if(feedback.evaluate().isEmpty) {
        await tester.scrollUntilVisible(feedback,120,scrollable:find.byType(Scrollable).first);
      }
      expect(feedback,findsOneWidget);
      await tester.tap(find.text('متابعة'));
      await tester.pumpAndSettle();
      expect(tester.takeException(),isNull);
    }
    expect(find.text('أكملت المحادثة!'),findsOneWidget);
    final restored=(await tester.runAsync(()=>Learning.load()))!;
    expect(restored.conversations[scene.id],3);
    expect(restored.dialogueDrafts.containsKey(scene.id),isFalse);
  });
  testWidgets('typed vocabulary recall schedules a match but keeps a missed card due', (tester) async {
    final l=(await tester.runAsync(()=>Learning.load()))!;
    l.replyCards['recall:1']=['schön','جميل'];
    l.replyCards['recall:2']=['Guten Morgen!','صباح الخير'];
    final words=l.wordsDue();
    tester.view.physicalSize=const Size(390,844);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:VocabularyPage(l:l,words:words)));
    await tester.pumpAndSettle();
    Future<void> tap(String label) async {
      final item=find.text(label);
      if(item.evaluate().isEmpty) {
        await tester.scrollUntilVisible(item,120,scrollable:find.byType(Scrollable).first);
      }
      await tester.ensureVisible(item);
      await tester.tap(item);
      await tester.pumpAndSettle();
      expect(tester.takeException(),isNull);
    }
    await tap('اختبر نفسك بالكتابة');
    expect(find.text('جميل'),findsOneWidget);
    expect(find.text('schön'),findsNothing);
    await tester.enterText(find.byType(TextField),'schoen');
    await tap('تحقق من الكتابة');
    expect(find.text('طابقت النموذج!'),findsOneWidget);
    await tap('متابعة');
    await tester.enterText(find.byType(TextField),'Guten Abend');
    await tap('تحقق من الكتابة');
    expect(find.text('راجع الإجابة النموذجية'),findsOneWidget);
    await tap('متابعة');
    expect(find.text('أكملت مراجعة المفردات'),findsOneWidget);
    final restored=(await tester.runAsync(()=>Learning.load()))!;
    expect(restored.cards['recall:1']?['stage'],1);
    expect(restored.cards['recall:2']?['stage'],0);
    expect(restored.wordsDue().map((w)=>w.id),['recall:2']);
  });

  testWidgets('grammar reference opens and searches original lesson explanations without changing progress', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    final unit=l.forLevel('A1').firstWhere((u)=>u.kind=='lesson'&&u.grammar.trim().isNotEmpty);
    tester.view.physicalSize=const Size(390,844);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:GrammarLibrary(l:l,initialLevel:'A1')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField),unit.title);
    tester.testTextInput.hide();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final tile=find.byKey(ValueKey(unit.id));
    final title=find.descendant(of:tile,matching:find.text(unit.title));
    await tester.ensureVisible(title);
    await tester.tap(title);
    await tester.pumpAndSettle();
    expect(find.text(unit.grammar),findsOneWidget);
    expect(l.completed,isEmpty);
    expect(l.attempted,0);
    expect(tester.takeException(),isNull);
    await tester.enterText(find.byType(TextField),'xyz-no-rule-match-123');
    await tester.pumpAndSettle();
    expect(find.text('لا يوجد شرح مطابق في هذا المستوى.'),findsOneWidget);
  });

  testWidgets('voice replay is opt-in, can record, replay and delete a local take', (tester)async{
    final audio=FakePracticeAudio();
    tester.view.physicalSize=const Size(390,844);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:VoiceReplayPage(model:'Guten Morgen!',translation:'صباح الخير',audio:audio)));
    await tester.pumpAndSettle();
    expect(audio.starts,0);
    await tester.tap(find.text('ابدأ التسجيل'));
    await tester.pumpAndSettle();
    expect(audio.starts,1);
    expect(find.text('جارٍ تسجيل المحاولة'),findsOneWidget);
    await tester.tap(find.text('أوقف التسجيل'));
    await tester.pumpAndSettle();
    expect(audio.finishes,1);
    await tester.tap(find.text('استمع إلى تسجيلك'));
    await tester.pumpAndSettle();
    expect(audio.plays,1);
    await tester.tap(find.text('احذف التسجيل'));
    await tester.pumpAndSettle();
    expect(audio.erases,1);
    expect(find.text('استمع إلى تسجيلك'),findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    expect(audio.closed,isTrue);
  });

  test('illustrated videos are bundled and match the original listening sessions',()async{
    final videos=await IllustratedVideoLesson.load();
    final sessions=await const ListeningLibrary().load();
    expect(videos.length,sessions.length);
    expect(videos.map((v)=>v.asset).toSet().length,videos.length);
    for(final v in videos){
      expect(v.title,sessions[v.sourceIndex].title);
      expect((await rootBundle.load('assets/${v.asset}')).lengthInBytes,greaterThan(1000));
    }
  });

  test('ordered speech transcript comparison handles replacements, repeated words and punctuation',(){
    final replacement=SpokenWordComparison.compare('Einen Kaffee, bitte!','Ein Kaffee bitte');
    expect(replacement.expected,['einen']);
    expect(replacement.extra,['ein']);
    final repeated=SpokenWordComparison.compare('sehr sehr gut','sehr gut');
    expect(repeated.expected,['sehr']);
    expect(repeated.extra,isEmpty);
    final exact=SpokenWordComparison.compare('Guten Morgen!','guten morgen');
    expect(exact.expected,isEmpty);
    expect(exact.extra,isEmpty);
    final umlaut=SpokenWordComparison.compare('schön','schon');
    expect(umlaut.expected,['schön']);
    expect(umlaut.extra,['schon']);
    final inserted=SpokenWordComparison.compare('Ich lerne Deutsch','Ich lerne heute Deutsch');
    expect(inserted.expected,isEmpty);
    expect(inserted.extra,['heute']);
  });

  test('saved guide phrases become scheduled cards and do not duplicate or leak after removal', () async {
    final l = await Learning.load();
    l.favorites.add('housing:3');
    l.favorites.add('housing:3');
    final day = DateTime(2026,12,9);
    final card = l.wordsDue(day).single;
    expect(card.german,'Wie hoch ist die Kaution?');
    expect(card.arabic,'كم مبلغ التأمين؟');
    l.rate(card,true,now:day);
    await l.save();
    final restored=await Learning.load();
    expect(restored.wordsDue(day),isEmpty);
    expect(restored.wordsDue(DateTime(2026,12,10)).single.id,card.id);
    restored.favorites.remove('housing:3');
    expect(restored.allWords,isEmpty);
  });

  test('daily questions stay pinned per level and expire on a new day; reject a damaged list', () async {
    final l=await Learning.load();
    final day=DateTime(2026,12,9);
    final key=l.challengeKey(day);
    final a=l.startChallenge(day);
    expect(a.length,5);
    final aIds=a.map((e)=>e.key).toList();
    l.level='B1';
    expect(l.startChallenge(day).every((r)=>l.byId(r.unit)!.level=='B1'),isTrue);
    expect(l.challengeDrafts.length,2);
    l.level='A1';
    expect(l.dailyChallenge(day).map((e)=>e.key),aIds);
    await l.save();
    final reload=await Learning.load();
    expect(reload.startChallenge(day).map((e)=>e.key),aIds);
    final refs=reload.challengeDrafts[key]!['refs'] as List;
    refs[1]=refs.first;
    expect(reload.activeChallenge(key),isNull);
    expect(reload.startChallenge(day).map((e)=>e.key).toSet().length,5);
    final tomorrow=DateTime(2026,12,10);
    reload.startChallenge(tomorrow);
    expect(reload.challengeDrafts.keys, [reload.challengeKey(tomorrow)]);
    expect(reload.activeChallenge(key),isNull);
  });

  testWidgets('daily challenge survives a restart after checking, scores only once and closes', (tester) async {
    final l=(await tester.runAsync(()=>Learning.load()))!..started=true;
    final key=l.challengeKey();
    for(final id in ['greetings','cafe','station']){
      final u=l.byId(id)!;
      for(final index in [0,1]) {
        if (l.reviews.length<5) l.record(u,index,false);
      }
    }
    final pinned=l.dailyChallenge();
    final shot=GlobalKey();
    tester.view.physicalSize=const Size(360,740);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Future<void> tap(String value) async {
      final candidates=find.text(value);
      if(candidates.evaluate().isEmpty)await tester.scrollUntilVisible(candidates,160,scrollable:find.byType(Scrollable).first,maxScrolls:20);
      final item=candidates.first;
      await tester.ensureVisible(item);
      await tester.pumpAndSettle();
      await tester.tap(item);
      await tester.pumpAndSettle();
      expect(tester.takeException(),isNull);
    }
    Future<void> mount(Learning data) async {
      await tester.pumpWidget(RepaintBoundary(key:shot,child:KhutwaApp(learning:data)));
      await tester.pumpAndSettle();
    }
    await mount(l);
    await tap('تدرّب');
    await tap('العالم والألعاب');
    await tap('تحدي اليوم');
    await tap('ابدأ التحدي');
    final r=pinned.first;
    await tap(l.byId(r.unit)!.steps[r.index].answer);
    await tap('تحقق من الإجابة');
    expect(l.attempted,6);
    expect(l.due().length,4);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    final restored = (await tester.runAsync(()=>Learning.load()))!;
    expect(restored.dailyChallenge().map((r)=>r.key),pinned.map((r)=>r.key));
    await mount(restored);
    await tap('تدرّب');
    await tap('العالم والألعاب');
    await tap('تابع التحدّي');
    await capture(tester,shot,'15-daily-resume');
    await tap('استكمل التحدي');
    expect(find.text('أحسنت!'),findsOneWidget);
    expect(restored.attempted,6);
    await tap('متابعة');
    for (final q in pinned.skip(1)) {
      await tap(restored.byId(q.unit)!.steps[q.index].answer);
      await tap('تحقق من الإجابة');
      await tap('متابعة');
    }
    expect(find.text('نتيجة التحدّي'),findsOneWidget);
    expect(restored.attempted,10);
    expect(restored.today,0);
    expect(restored.challengeDrafts,isEmpty);
    expect(restored.challenges[key],5);
    expect(restored.startChallenge(),isEmpty);
    expect(restored.finishChallenge(key,0),isFalse);
    expect((await tester.runAsync(()=>Learning.load()))!.challenges[key],5);
  });

  testWidgets('review notebook shows last wrong answer and moves a corrected question to tomorrow', (tester) async {
    final l=(await tester.runAsync(()=>Learning.load()))!..started=true;
    final unit=l.byId('greetings')!;
    l.record(unit,0,false,answer:'مساء الخير');
    l.favorites.add('housing:3');
    await l.save();
    final restored=(await tester.runAsync(()=>Learning.load()))!;
    tester.view.physicalSize=const Size(360,740);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final shot=GlobalKey();
    Future<void> tap(String value) async {
      final item=find.text(value).first;
      await tester.ensureVisible(item);
      await tester.pumpAndSettle();
      await tester.tap(item);
      await tester.pumpAndSettle();
      expect(tester.takeException(),isNull);
    }
    await tester.pumpWidget(RepaintBoundary(key:shot,child:KhutwaApp(learning:restored)));
    await tester.pumpAndSettle();
    await tap('المراجعة');
    await capture(tester,shot,'16-reviews');
    await tap('دفتر أخطائي');
    expect(find.text('مساء الخير'),findsOneWidget);
    expect(find.text('صباح الخير'),findsOneWidget);
    await capture(tester,shot,'17-notebook');
    await tester.enterText(find.byType(TextField),'morgen');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    expect(find.text('Guten Morgen!'),findsOneWidget);
    await tap('أعد المحاولة');
    await tap('صباح الخير');
    await tap('تحقق من الإجابة');
    await tap('متابعة');
    await tap('العودة للمراجعة');
    expect(find.text('أعد المحاولة'),findsNothing);
    expect(find.text('المراجعة التالية غدًا'),findsOneWidget);
    await tap('لاحقًا');
    expect(find.text('صباح الخير'),findsOneWidget);
    await capture(tester,shot,'18-next-review');
    expect(restored.due(),isEmpty);
    await tester.tap(find.byType(BackButton));await tester.pumpAndSettle();
    await tap('راجع البطاقات');
    expect(find.text('Wie hoch ist die Kaution?'),findsOneWidget);
    await tap('اكشف المعنى');
    expect(find.text('كم مبلغ التأمين؟'),findsOneWidget);
    await capture(tester,shot,'19-phrase-card');
    await tap('تذكرتها');
    final end=(await tester.runAsync(()=>Learning.load()))!;
    expect(end.wordsDue(),isEmpty);
    expect(end.reviews.values.single.stage,1);
    expect(end.lastWrong['greetings:0'],'مساء الخير');
  });

  testWidgets('balanced level grid on a narrow Arabic phone, readable goals and persistent settings', (tester) async {
    final l=(await tester.runAsync(()=>Learning.load()))!;
    tester.view.physicalSize=const Size(360,768);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final shot=GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key:shot,child:KhutwaApp(learning:l)));
    await tester.pumpAndSettle();
    Future<void> tap(String value) async {
      final candidates=find.text(value);
      if(candidates.evaluate().isEmpty)await tester.scrollUntilVisible(candidates,120,scrollable:find.byType(Scrollable).first);
      final item=candidates.first;
      await tester.ensureVisible(item);
      await tester.pumpAndSettle();
      await tester.tap(item);
      await tester.pumpAndSettle();
      expect(tester.takeException(),isNull);
    }
    await tap('ابدأ الآن');
    await tap('التالي');
    for(int i=0;i<5;i++){await tester.tap(find.byTooltip('الخيار التالي'));await tester.pumpAndSettle();}
    await tap('التالي');
    expect(find.text('1 / 3'),findsOneWidget);
    await tap('العمل');
    await tap('التالي');
    expect(find.text('2 / 3'),findsOneWidget);
    await tap('30 دقيقة');
    await tester.tap(find.byTooltip('رجوع'));await tester.pumpAndSettle();
    expect(find.text('1 / 3'),findsOneWidget);
    await tap('التالي');
    expect(find.text('2 / 3'),findsOneWidget);
    await tap('التالي');
    expect(find.text('3 / 3'),findsOneWidget);
    await tap('الاستماع');
    await capture(tester,shot,'21-setup-compact');
    await tap('ابدأ رحلتي');
    final saved=(await tester.runAsync(()=>Learning.load()))!;
    expect(saved.level,'C2');
    expect(saved.goal,3);
    expect(saved.dailyMinutes,30);
    expect(saved.learningPurpose,'work');
    expect(saved.focusSkills,{'listen'});
    expect(saved.started,isTrue);
    await tap('المراجعة');
    await capture(tester,shot,'22-first-review');
    await tap('ملفي');
    await tester.tap(find.byTooltip('الإعدادات'));
    await tester.pumpAndSettle();
    await tap('B1');
    await tap('درسان');
    await tap('حفظ التغييرات');
    expect(l.level,'B1');
    expect(l.goal,2);
  });

  testWidgets('setup stays usable at 320 logical pixels and a larger font', (tester) async {
    final l=(await tester.runAsync(()=>Learning.load()))!;
    tester.view.physicalSize=const Size(320,640);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(theme:ThemeData(fontFamily:'NotoSansArabic',
      fontFamilyFallback:const ['NotoSans']),
      home:MediaQuery(data:const MediaQueryData(size:Size(320,640),textScaler:TextScaler.linear(1.3)),
        child:Directionality(textDirection:TextDirection.rtl,child:SetupPage(l:l,onDone:(){})))));
    await tester.pumpAndSettle();
    expect(tester.takeException(),isNull);
    await tester.ensureVisible(find.text('C2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('C2'));await tester.pumpAndSettle();
    expect(find.text(bandHints.last),findsOneWidget);
    expect(find.text('ابدأ رحلتي'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });

  test('unique learning goals, complete tasks and evidence anchored in each reading',()async{
    final l=await Learning.load();
    expect(l.units.expand((u)=>u.steps).where((s)=>s.usage!=null).length,94);
    expect(l.units.expand((u)=>u.steps).every((s)=>RegExp('[ء-ي]').hasMatch(s.why)),isTrue);
    expect(l.units.map((u)=>u.goal).toSet().length,107);
    expect(l.units.where((u)=>u.context.isNotEmpty).length,13);
    for(final u in l.units) {
      expect(u.pairs,isNotEmpty);
      if(u.kind=='lesson') {
        final gap=u.steps.last;
        expect(gap.kind,'write');
        expect(gap.solution,u.mission.model);
        expect(gap.german!.replaceFirst('___',gap.answer),u.mission.model);
        expect(u.steps[u.steps.length-2].accepts(u.mission.other),isFalse);
        expect(u.mission.translation,isNotEmpty);
        expect(u.steps.first.why, isNot(contains(' = ')));
        if(u.context.isNotEmpty){
          expect(u.pairs.length,greaterThanOrEqualTo(5));
          expect(u.words.length,greaterThanOrEqualTo(7));
          expect(u.soundTip,isNotEmpty);
        }
      }else{
        for(final quote in u.steps.last.options) {
          expect(u.pairs.first.first,contains(quote));
        }
        expect(u.readingLines.join(' '),u.pairs.first.first.replaceAll(RegExp(r'\s+'),' '));
        expect(u.steps.last.answer,u.mission.model);
      }
    }
    expect(l.byId('routine')!.steps[2].accepts('Heute arbeite ich.'),isTrue);
    expect(l.byId('routine')!.steps[2].accepts('Heute ich arbeite.'),isFalse);
    final q=l.byId('greetings')!.steps.last;
    expect(q.accepts('HEISSEN'),isTrue);
    expect(q.accepts('heißt'),isFalse);
    final word=Exercise({'kind':'write','q':'','answer':'schön','why':''});
    expect(word.accepts('schoen'),isTrue);
    expect(word.accepts('schon'),isFalse);
  });

  testWidgets('dialogue, grammar, retrieval, reading evidence and a C2 qualification on a phone', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    tester.view.physicalSize=const Size(360,760);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final shot=GlobalKey();
    Future<void> mount(Widget page)async{
      await tester.pumpWidget(RepaintBoundary(key:shot,child:MaterialApp(key:UniqueKey(),debugShowCheckedModeBanner:false,
        theme:ThemeData(useMaterial3:true,fontFamily:'NotoSansArabic',fontFamilyFallback:const ['NotoSans'],
          colorScheme:ColorScheme.fromSeed(seedColor:teal,surface:cream),scaffoldBackgroundColor:cream,
          textTheme:const TextTheme(bodyMedium:TextStyle(fontSize:15,color:ink,height:1.5))),
        builder:(_,child)=>Directionality(textDirection:TextDirection.rtl,child:child!),home:page)));
      await tester.pumpAndSettle();
      expect(tester.takeException(),isNull);
    }
    Future<void> tap(String label)async{
      final item=find.text(label).first;
      await tester.ensureVisible(item);
      await tester.pumpAndSettle();
      await tester.tap(item);
      await tester.pumpAndSettle();
      expect(tester.takeException(),isNull);
    }
    final u=l.byId('time')!;
    await mount(BriefPage(l:l,unit:u));
    await tap('نطق بطيء');
    await tap('إخفاء الترجمة');
    expect(find.text(u.pairs.first[1]),findsNothing);
    await tap('عرض الترجمة');
    expect(find.text(u.pairs.first[1]),findsOneWidget);
    await capture(tester,shot,'23-dialogue');
    await tap('الشرح');
    expect(find.text(u.grammar),findsOneWidget);
    await capture(tester,shot,'24-explain');
    await tap('دورك');
    expect(find.text(u.mission.model),findsNothing);
    await tap('اعرض نموذج الإجابة');
    expect(find.text(u.mission.model),findsOneWidget);
    await capture(tester,shot,'25-task');
    expect(l.attempted,0);
    await mount(ExercisePage(l:l,items:[QuestionRef(u,u.steps.length-1)]));
    expect(find.text(u.mission.model),findsNothing);
    await tap('أحتاج تلميحًا');
    expect(find.textContaining('الحرف الأول'),findsOneWidget);
    await tester.enterText(find.byType(TextField),'acht');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tap('تحقق من الإجابة');
    expect(find.text(u.mission.model),findsOneWidget);
    expect(find.text('تعلّم من الخطأ'),findsOneWidget);
    await capture(tester,shot,'26-gap');
    expect(l.due().single.unit,u.id);
    final story=l.byId('academy-story-9')!;
    await mount(BriefPage(l:l,unit:story));
    await tap('دليل الفهم');
    await tap('اعرض الدليل');
    expect(find.text(story.mission.model),findsOneWidget);
    await capture(tester,shot,'27-reading');
    await mount(ExercisePage(l:l,items:[QuestionRef(story,story.steps.length-1)]));
    await tap('ارجع إلى النص');
    expect(find.text(story.readingLines.first),findsOneWidget);
    await tester.tap(find.byTooltip('إغلاق النص'));
    await tester.pumpAndSettle();
    await tap(story.mission.model);
    await tap('تحقق من الإجابة');
    expect(find.text('أحسنت!'),findsOneWidget);
    final words=l.byId('academy-story-14')!;
    await mount(ExercisePage(l:l,items:[QuestionRef(words,words.steps.length-2)]));
    final word=words.steps[words.steps.length-2];
    expect(find.text(word.usage!),findsNothing);
    await tap(word.answer);
    await tap('تحقق من الإجابة');
    expect(find.text(word.usage!),findsOneWidget);
    await capture(tester,shot,'29-usage');
    final c2=l.byId('academy-lesson-60')!;
    await mount(BriefPage(l:l,unit:c2));
    await tap('دورك');
    await tap('اعرض نموذج الإجابة');
    expect(find.text(c2.mission.model),findsOneWidget);
    await capture(tester,shot,'28-c2');
    expect(tester.takeException(),isNull);
  });
  testWidgets('listening library retries failed local load and does not reload on rebuild',(tester)async{
    int calls=0;
    final item=ListeningSession({'title':'Test recording','subtitle':'Guten Morgen','level':'A1','audio':'test.mp3','art':'test.png','pairs':[]});
    Future<List<ListeningSession>> load()async{
      calls++;
      if(calls==1)throw StateError('test failure');
      return [item];
    }
    final library=ListeningLibrary(loader:load);
    await tester.pumpWidget(MaterialApp(home:library));await tester.pumpAndSettle();
    expect(find.text('تعذر فتح التسجيلات.'),findsOneWidget);
    await tester.tap(find.text('إعادة المحاولة'));await tester.pumpAndSettle();
    expect(find.text('Test recording'),findsOneWidget);
    expect(calls,2);
    await tester.pumpWidget(MaterialApp(theme:ThemeData.dark(),home:ListeningLibrary(loader:load)));await tester.pumpAndSettle();
    expect(find.text('Test recording'),findsOneWidget);
    expect(calls,2);
    expect(tester.takeException(),isNull);
  });
  testWidgets('actual compact dashboard in both palettes',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!..started=true;
    final shot=GlobalKey();
    await l.prefs.setBool(nightPreference,true);
    final codec=await tester.runAsync(()=>ui.instantiateImageCodec(linaConceptPortrait));
    expect(codec,isNotNull);
    codec!.dispose();
    tester.view.physicalSize=const Size(360,780);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(RepaintBoundary(key:shot,child:KhutwaApp(learning:l)));
    await tester.pumpAndSettle();
    expect(find.byType(GlassLessonHero),findsOneWidget);
    final cta=find.text('ابدأ التعلم');
    expect(cta.hitTestable(),findsOneWidget);
    expect(tester.getSize(find.byType(GlassLessonHero)).height,lessThan(250));
    expect(Theme.of(tester.element(find.byType(GlassDock))).brightness,Brightness.dark);
    await capture(tester,shot,'40-prism-home-night');
    // The new quick-access grid places weekly progress below the fold.
    final week=find.byType(WeekPulse);
    if(week.evaluate().isEmpty)await tester.scrollUntilVisible(week,160,scrollable:find.byType(Scrollable).first);
    await tester.ensureVisible(week);await tester.pumpAndSettle();
    expect(week,findsOneWidget);
    final dashboardAction=find.byKey(const ValueKey('home-action:global'));
    await tester.scrollUntilVisible(dashboardAction,-160,scrollable:find.byType(Scrollable).first);
    await tester.ensureVisible(dashboardAction);await tester.pumpAndSettle();
    await capture(tester,shot,'45-prism-home-shortcuts');
    for(final entry in const [('المراجعة','41-prism-review-night'),('تدرّب','42-prism-practice-night'),('ملفي','43-prism-profile-night')]){
      await tester.tap(find.text(entry.$1).last);await tester.pumpAndSettle();
      await capture(tester,shot,entry.$2);
      expect(tester.takeException(),isNull);
    }
    await tester.tap(find.text('الرئيسية').last);await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('الوضع الليلي للواجهة'));
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(find.byType(GlassDock))).brightness,Brightness.light);
    await capture(tester,shot,'44-prism-home-day');
    expect(tester.takeException(),isNull);
  });
}

class FakePracticeAudio implements PracticeAudio {
  int starts=0,finishes=0,plays=0,erases=0;
  bool closed=false;
  @override Future<bool> start()async{starts++;return true;}
  @override Future<bool> finish()async{finishes++;return true;}
  @override Future<void> play()async{plays++;}
  @override Future<void> erase()async{erases++;}
  @override Future<void> close()async{closed=true;}


}
