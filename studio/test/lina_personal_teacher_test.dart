import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/main.dart';
import 'package:studio/learning.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));

  test('personal teacher reads real course mistakes and persists them without mixing bands',()async{
    final l=await Learning.load(),now=DateTime(2027,1,2);
    final u=l.next;
    final before=linaTutorPlan(l,now);
    expect(before.errors,isEmpty);
    expect(before.action,LinaTutorAction.grammar);
    l.record(l.forLevel('B2').first,0,false,now:now,answer:'other band');
    l.record(u,0,false,now:now,answer:'my previous answer');
    await l.save();
    final restored=await Learning.load();
    final plan=linaTutorPlan(restored,now);
    expect(plan.action,LinaTutorAction.correct);
    expect(plan.errors.map((r)=>r.unit),[u.id]);
    expect(restored.lastWrong[plan.errors.single.key],'my previous answer');
    expect(plan.topic.level,'A1');
    final attempts=restored.attempted;
    linaTutorPlan(restored,now);
    expect(restored.attempted,attempts);
    restored.record(u,0,true,now:now);
    expect(linaTutorPlan(restored,now).errors,isEmpty);
    expect(linaTutorPlan(restored,DateTime(2027,1,3)).action,LinaTutorAction.review);
  });

  test('saved teacher recall and errors determine the recommendation',()async{
    final l=await Learning.load(),now=DateTime(2027,1,2);
    final t=academyTeacherFor(l.level)[1];
    await saveAcademyAnswer(l,'teacher',academyTeacherId(t),true);
    var p=linaTutorPlan(l,now);
    expect(p.topic,t);
    expect(p.topicReason,AcademyTeacherReason.recall);
    expect(p.action,LinaTutorAction.grammar);
    final wrong=academyTeacherFor(l.level).last;
    await saveAcademyAnswer(l,'teacher',academyTeacherId(wrong),false);
    p=linaTutorPlan(await Learning.load(),now);
    expect(p.topic,wrong);
    expect(p.topicReason,AcademyTeacherReason.correction);
  });

  testWidgets('teacher explains a recorded error and opens the real retry without awarding progress',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    final u=l.next;
    l.record(u,0,false,answer:'my prior answer');
    final before=l.attempted;
    tester.view.physicalSize=const Size(390,844);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:Directionality(textDirection:TextDirection.rtl,
      child:LinaPersonalTeacherPage(l:l))));
    await tester.pumpAndSettle();
    expect(find.text('مدرّستي لينا'),findsOneWidget);
    final error=find.byKey(ValueKey('lina-tutor-error:${u.id}:0'));
    if(error.evaluate().isEmpty)await tester.scrollUntilVisible(error,160,scrollable:find.byType(Scrollable).first);
    await Scrollable.ensureVisible(tester.element(error),alignment:.25);await tester.pumpAndSettle();
    expect(error.hitTestable(),findsOneWidget);
    await tester.tap(error);await tester.pumpAndSettle();
    final explanation=find.text(u.steps.first.why);
    await tester.ensureVisible(explanation);
    expect(explanation,findsOneWidget);
    expect(find.text('my prior answer'),findsOneWidget);
    final retry=find.text('أعد التدريب على هذا السؤال');
    await Scrollable.ensureVisible(tester.element(retry),alignment:.4);await tester.pumpAndSettle();
    expect(retry.hitTestable(),findsOneWidget);await tester.tap(retry);await tester.pumpAndSettle();
    expect(find.byType(ExercisePage),findsOneWidget);
    expect(l.attempted,before);
    expect(tester.takeException(),isNull);
  });
}
