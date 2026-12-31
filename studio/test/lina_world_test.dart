import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('city maps each existing scenario exactly once and earns only perfect scores',()async{
    final l=await Learning.load();
    final ids=worldPlaces.expand((p)=>p.ids).toList();
    expect(worldPlaces.length,8);
    expect(ids.length,scenarios.length);
    expect(ids.toSet(),scenarios.map((s)=>s.id).toSet());
    expect(worldCompleted(l),0);
    final s=scenarios.first;
    l.finishConversation(s.id,s.turns.length-1);
    expect(worldCompleted(l),0);
    l.finishConversation(s.id,s.turns.length);
    await l.save();
    expect(worldCompleted(await Learning.load()),1);
  });
  test('coach uses actual due errors, not fabricated scores',()async{
    final l=await Learning.load();
    l.level='A1';
    final now=DateTime(2026,12,29);
    expect(makeCoachPlan(l,now:now).kind,'lesson');
    final u=l.next;
    l.record(u,0,false,now:now,answer:'wrong');
    final p=makeCoachPlan(l,now:now);
    expect(p.kind,'errors');
    expect(p.refs.single.unit.id,u.id);
    expect(p.refs.single.index,0);
    l.record(u,0,true,now:now);
    expect(makeCoachPlan(l,now:now).kind,'lesson');
  });
  test('personal practice respects level, goal, and selected skills',()async{
    final l=await Learning.load();
    l.level='A1';
    l.learningPurpose='travel';
    l.focusSkills={'talk'};
    final plan=prismFocusPlans(l).single;
    expect(plan.scene?.id,'order');
    expect(plan.scene?.level,l.level);
    l.finishConversation(plan.scene!.id,plan.scene!.turns.length);
    expect(prismFocusPlans(l).single.scene?.id,'travel');
    l.level='B2';
    l.learningPurpose='work';
    expect(prismFocusPlans(l).single.scene?.id,'meeting_b2');
    l.focusSkills={'write','listen'};
    final plans=prismFocusPlans(l);
    expect(plans.map((p)=>p.skill),contains('listen'));
    for(final p in plans.where((p)=>p.skill=='write')){
      expect(p.refs,isNotEmpty);
      expect(p.refs.length,lessThanOrEqualTo(5));
      expect(p.refs.every((r)=>r.unit.level=='B2'&&r.unit.steps[r.index].kind=='write'),isTrue);
    }
    final next=l.next.id;
    final due=l.due().length;
    await l.save();
    final restored=await Learning.load();
    expect(restored.next.id,next);
    expect(restored.due().length,due);
    expect(restored.learningPurpose,'work');
    expect(restored.focusSkills,{'write','listen'});
  });
  testWidgets('city destinations open genuine existing scenarios', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    await tester.pumpWidget(MaterialApp(home:WorldPage(l:l)));
    await tester.pumpAndSettle();
    expect(find.text('جواز مدينة لينا'),findsOneWidget);
    await tester.scrollUntilVisible(find.text('المقهى'),150,scrollable:find.byType(Scrollable).first);
    await tester.tap(find.text('المقهى'));await tester.pumpAndSettle();
    expect(find.text('طلب مشروب في المقهى'),findsOneWidget);
    await tester.tap(find.text('ردّ بأسلوبك'));await tester.pumpAndSettle();
    expect(find.text('نموذج ممكن'),findsNothing);
    await tester.enterText(find.byType(TextField),'Einen Kaffee, bitte.');
    FocusManager.instance.primaryFocus?.unfocus();
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('قارن بالنموذج'),100,scrollable:find.byType(Scrollable).first);
    await tester.ensureVisible(find.text('قارن بالنموذج'));
    await tester.pumpAndSettle();
    expect(find.text('قارن بالنموذج').hitTestable(),findsOneWidget);
    await tester.tap(find.text('قارن بالنموذج'));await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('نموذج ممكن'),150,scrollable:find.byType(Scrollable).first);
    expect(find.text('نموذج ممكن'),findsOneWidget);
    expect(worldCompleted(l),0);
    expect(l.attempted,0);
    expect(tester.takeException(),isNull);
  });
}
