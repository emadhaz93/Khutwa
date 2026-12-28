import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('original module ids, examples, checks and solutions',(){
    final modules=linaAllModules;
    expect(modules.length,10);
    expect(modules.map((m)=>m.id).toSet().length,10);
    expect(linaMissions.map((m)=>m.level).toSet(),Learning.levels.toSet());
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
  test('Lina reviews schedule without changing legacy scores',()async{
    final l=await Learning.load();
    final day=DateTime(2026,12,1);
    expect(linaDueModules(l,now:day),isEmpty);
    await LinaReviewPlan.record(l,linaMission,true,now:day);
    expect(LinaReviewPlan.read(l,linaMission)?.due,'2026-12-02');
    expect(linaDueModules(l,now:day),isEmpty);
    await LinaReviewPlan.record(l,linaMission,true,now:day);
    expect(LinaReviewPlan.read(l,linaMission)?.stage,0);
    final tomorrow=DateTime(2026,12,2);
    expect(linaDueModules(l,now:tomorrow),contains(linaMission));
    await LinaReviewPlan.record(l,linaMission,true,now:tomorrow);
    expect(LinaReviewPlan.read(l,linaMission)?.due,'2026-12-05');
    await LinaReviewPlan.record(l,linaMission,false,now:tomorrow);
    expect(linaDueModules(l,now:tomorrow),contains(linaMission));
    expect(LinaReviewPlan.read(l,linaMission)?.stage,-1);
    await LinaReviewPlan.record(l,linaMission,true,now:tomorrow);
    final restored=await Learning.load();
    expect(LinaReviewPlan.read(restored,linaMission)?.due,'2026-12-03');
    expect(restored.prefs.getBool(linaPassedKey(linaMission)),isTrue);
    expect(restored.attempted,0);
    expect(restored.completed,isEmpty);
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
