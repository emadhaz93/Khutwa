import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('original module ids, examples, checks and solutions',(){
    final modules=[linaMission,...linaSoundModules];
    expect(modules.length,5);
    expect(modules.map((m)=>m.id).toSet().length,5);
    for(final m in modules){
      expect(m.examples.length,4);
      expect(m.goal,isNotEmpty);
      expect(m.notice,isNotEmpty);
      expect(m.task,isNotEmpty);
      expect(m.translation,isNotEmpty);
      expect(m.model,isNotEmpty);
      for(final q in m.checks){
        expect(q.options.length,2);
        expect(q.correct,inInclusiveRange(0,q.options.length-1));
        expect(q.options.toSet().length,2);
        expect(q.why,isNotEmpty);
      }
    }
  });
  testWidgets('original appointment checks save separately and preserve old progress',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    final previous=l.next;
    l.completed[previous.id]=previous.threshold;
    await tester.runAsync(()=>l.save());
    await tester.pumpWidget(MaterialApp(home:LinaMethodPage(l:l,module:linaMission)));
    await tester.pumpAndSettle();
    Future<void> tap(Finder f)async{
      await tester.scrollUntilVisible(f,180,scrollable:find.byType(Scrollable).first);
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }
    for(int i=0;i<linaMission.checks.length;i++){
      final answer=linaMission.checks[i].correct;
      await tap(find.byKey(ValueKey('lina-$i-$answer')));
    }
    await tap(find.text('اعرض نموذج لينا'));
    expect(find.text(linaMission.model),findsOneWidget);
    await tap(find.text('احفظ نتيجة الفهم'));
    expect(find.text('تم حفظ اجتياز اختبار الفهم.'),findsOneWidget);
    expect(l.prefs.getBool(linaPassedKey(linaMission)),isTrue);
    expect(l.completed[previous.id],previous.threshold);
    expect(l.attempted,0);
    final restored=(await tester.runAsync(()=>Learning.load()))!;
    expect(restored.prefs.getBool(linaPassedKey(linaMission)),isTrue);
    expect(restored.completed[previous.id],previous.threshold);
    expect(tester.takeException(),isNull);
  });
}
