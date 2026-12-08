import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final font=FontLoader('NotoSansArabic');
    font.addFont(rootBundle.load('assets/fonts/NotoSansArabic-Regular.ttf'));
    font.addFont(rootBundle.load('assets/fonts/NotoSansArabic-Bold.ttf'));
    await font.load();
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

    expect(scenarios.length,8);
    for(final scene in scenarios){expect(scene.turns.length,3);for(final turn in scene.turns){expect(turn.correct,inInclusiveRange(0,turn.options.length-1));}}

  });
  testWidgets('first-run setup, path, a real answer and due review', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    tester.view.physicalSize=const Size(390,844);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(KhutwaApp(learning:l));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(find.byType(WelcomePage),findsOneWidget);
    await tester.scrollUntilVisible(find.text('ابدأ الآن'),140);
    await tester.tap(find.text('ابدأ الآن'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    await tester.enterText(find.byType(TextField),'أحمد');
    tester.testTextInput.hide();await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    await tester.scrollUntilVisible(find.text('ابدأ رحلتي'),180,scrollable:find.descendant(of:find.byType(ListView),matching:find.byType(Scrollable)).first);await tester.tap(find.text('ابدأ رحلتي'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(find.text('أهلًا أحمد'),findsOneWidget);
    await tester.tap(find.text('المسار'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(find.byType(LessonRoad),findsOneWidget);
    await tester.tap(find.text('الرئيسية'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);

    await tester.ensureVisible(find.text('ابدأ التعلم'));await tester.tap(find.text('ابدأ التعلم'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(find.text('مفردات الجلسة'),findsOneWidget);
    await tester.tap(find.text('ابدأ التمارين'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    await tester.tap(find.text('مساء الخير'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    await tester.tap(find.text('تحقق من الإجابة'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(find.text('تعلّم من الخطأ'),findsOneWidget);expect(l.due().length,1);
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
    expect(find.text('خطوة رائعة!'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
}
