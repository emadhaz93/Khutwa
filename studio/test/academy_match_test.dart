import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('matching covers every foundation topic with unique terms and meanings',(){
    for(final unit in linaGuidedLessons.keys.where((id)=>!id.startsWith('academy-'))){
      final nouns=academyMatchNouns(unit);
      expect(nouns.length,4);
      expect(nouns.map((n)=>n.singular).toSet().length,4);
      expect(nouns.map((n)=>n.ar).toSet().length,4);
      for(int round=0;round<4;round++){
        final order=academyMatchOrder(nouns.length,round);
        expect(order.toSet(),{0,1,2,3});
        expect(order,[...order.toSet()]);
        expect(order,isNot([0,1,2,3]));
      }
    }
  });
  testWidgets('matching retries incorrect pairs, completes and saves without lesson scoring',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    final nouns=academyMatchNouns('cafe');
    tester.view.physicalSize=const Size(360,740);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:AcademyMatchPage(l:l,unit:'cafe')));
    await tester.pumpAndSettle();
    Future<void> tap(Finder f)async{
      if(f.evaluate().isEmpty)await tester.scrollUntilVisible(f,100,scrollable:find.byType(Scrollable).first);
      await tester.ensureVisible(f);await tester.pumpAndSettle();
      await tester.tap(f);await tester.pumpAndSettle();
    }
    final firstMeaning=find.widgetWithText(OutlinedButton,nouns.first.ar);
    expect(tester.widget<OutlinedButton>(firstMeaning).onPressed,isNull);
    await tap(find.widgetWithText(OutlinedButton,nouns.first.singular));
    await tap(find.widgetWithText(OutlinedButton,nouns[1].ar));
    expect(find.textContaining('حاول مرة أخرى'),findsOneWidget);
    await tap(firstMeaning);
    for(final n in nouns.skip(1)){
      await tap(find.widgetWithText(OutlinedButton,n.singular));
      await tap(find.widgetWithText(OutlinedButton,n.ar));
    }
    final done=find.text('أكملت المطابقة!');
    if(done.evaluate().isEmpty)await tester.scrollUntilVisible(done,100,scrollable:find.byType(Scrollable).first);
    expect(done,findsOneWidget);
    await tap(find.text('احفظ المجموعة للمراجعة'));
    final restored=(await tester.runAsync(()=>Learning.load()))!;
    expect(restored.wordsDue().length,4);
    expect(restored.attempted,0);
    expect(restored.completed,isEmpty);
    await tap(find.text('أعد التدريب'));
    expect(find.widgetWithText(OutlinedButton,nouns.first.singular),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
}
