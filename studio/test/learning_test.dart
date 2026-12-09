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
    expect(l.units.fold<int>(0,(n,u)=>n+u.steps.length),513);
    for(final level in Learning.levels){expect(l.forLevel(level),isNotEmpty);}
    for(final u in l.units){
      expect(u.steps,isNotEmpty);
      for(final q in u.steps){expect(q.accepts(q.answer),isTrue);expect(q.accepts('not an answer'),isFalse);}
    }
    final u=l.next,d=DateTime(2026,12,9);
    expect(l.finish(u,3,now:d),isFalse);
    l.record(u,0,false,now:d);expect(l.due(d).length,1);
    l.record(u,0,true,now:d);expect(l.due(d),isEmpty);expect(l.due(DateTime(2026,12,10)).length,1);
    expect(l.finish(u,4,now:d),isTrue);
    l.name='Test';l.started=true;await l.save();
    final restored=await Learning.load();
    expect(restored.name,'Test');expect(restored.completed[u.id],4);expect(restored.attempted,2);expect(restored.correct,1);expect(restored.next.id,isNot(u.id));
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
    expect(scenarios.length,8);
    for(final scene in scenarios){expect(scene.turns.length,3);for(final turn in scene.turns){expect(turn.correct,inInclusiveRange(0,turn.options.length-1));}}

  });
  testWidgets('first-run setup, path, a real answer and due review', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    tester.view.physicalSize=const Size(390,844);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    final shot=GlobalKey();await tester.pumpWidget(RepaintBoundary(key:shot,child:KhutwaApp(learning:l)));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(find.byType(WelcomePage),findsOneWidget);await capture(tester,shot,'01-welcome');
    await tester.scrollUntilVisible(find.text('ابدأ الآن'),140);
    await tester.tap(find.text('ابدأ الآن'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    await tester.enterText(find.byType(TextField),'أحمد');
    tester.testTextInput.hide();await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    await tester.scrollUntilVisible(find.text('ابدأ رحلتي'),180,scrollable:find.descendant(of:find.byType(ListView),matching:find.byType(Scrollable)).first);await tester.tap(find.text('ابدأ رحلتي'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(find.text('أهلًا أحمد'),findsOneWidget);await capture(tester,shot,'02-home');
    await tester.tap(find.text('المسار'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(find.byType(LessonRoad),findsOneWidget);await capture(tester,shot,'03-path');
    await tester.tap(find.text('الرئيسية'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);

    await tester.ensureVisible(find.text('ابدأ التعلم'));await tester.tap(find.text('ابدأ التعلم'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(find.text('مفردات الجلسة'),findsOneWidget);await capture(tester,shot,'04-brief');
    await tester.tap(find.text('ابدأ التمارين'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    await tester.tap(find.text('مساء الخير'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    await tester.tap(find.text('تحقق من الإجابة'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(find.text('تعلّم من الخطأ'),findsOneWidget);expect(l.due().length,1);await capture(tester,shot,'05-exercise');
    await tester.tap(find.byIcon(Icons.close_rounded));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(l.draft(l.next)?['checked'],true);
    await tester.tap(find.text('تابع من حيث توقفت'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    await tester.tap(find.text('استكمل التمارين'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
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
    await tester.ensureVisible(find.text('دليل الحياة'));await tester.tap(find.text('دليل الحياة'));await tester.pumpAndSettle();
    expect(find.byType(LifeGuide),findsOneWidget);
    await tester.enterText(find.byType(TextField),'Kaution');tester.testTextInput.hide();await tester.pumpAndSettle();
    expect(find.text('Wie hoch ist die Kaution?'),findsOneWidget);
    await tester.scrollUntilVisible(find.byTooltip('حفظ العبارة'),130,scrollable:find.byType(Scrollable).first);
    await tester.tap(find.byTooltip('حفظ العبارة'));await tester.pumpAndSettle();expect(l.favorites.length,1);
    await capture(tester,shot,'07-life-guide');expect(tester.takeException(),isNull);
    await tester.tap(find.byType(BackButton));await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('تحدي اليوم'));await tester.tap(find.text('تحدي اليوم'));await tester.pumpAndSettle();expect(find.byType(DailyHub),findsOneWidget);
    await capture(tester,shot,'08-daily');expect(tester.takeException(),isNull);
    await tester.tap(find.byType(BackButton));await tester.pumpAndSettle();
    await tester.tap(find.text('المحادثة'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    await capture(tester,shot,'09-conversations');
    await tester.tap(find.text('ملفي').last);await tester.pumpAndSettle();expect(find.text('إنجازاتي'),findsOneWidget);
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
      final item = find.text(text).first;
      if (item.evaluate().isEmpty) {
        await tester.scrollUntilVisible(item, 180,
          scrollable: find.byType(Scrollable).first, maxScrolls: 10);
      }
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
    await tap('المكتبة');
    expect(find.byType(StudioLibrary), findsOneWidget);
    await capture(tester,shot,'11-library');
    await back();
    await tap('المسار');
    await tap('في المقهى');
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
}
