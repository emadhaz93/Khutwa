import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  LinaSkillEvidence skill(LinaAnalyticsSnapshot snapshot,LinaAnalyticsSkill type)=>
    snapshot.skills.firstWhere((s)=>s.skill==type);

  test('empty profile shows unknown skill results, never zero proficiency',()async{
    final l=await Learning.load(),now=DateTime(2027,1,2);
    final data=linaAnalytics(l,now);
    expect(data.skills.length,6);
    expect(data.skills.every((s)=>s.observed==0&&s.percent==null),isTrue);
    expect(data.week.length,7);
    expect(data.activeDays,0);
    expect(data.weeklyCompletions,0);
    expect(data.action,LinaAnalyticsAction.talk);
    expect(l.attempted,0);
    expect(l.completed,isEmpty);
  });
  test('analytics reads actual evidence and isolates the selected level',()async{
    final l=await Learning.load(),now=DateTime(2027,1,2);
    final a1=scenarios.firstWhere((s)=>s.level=='A1');
    final a2=scenarios.firstWhere((s)=>s.level=='A2');
    l.finishConversation(a1.id,2);
    l.finishConversation(a2.id,a2.turns.length);
    final listening=academyListening.keys.firstWhere((id)=>l.byId(id)?.level=='A1');
    await saveAcademyAnswer(l,'listen',listening,false);
    final mission=academyLifeMissions.firstWhere((m)=>m.level=='A1');
    await saveAcademyAnswer(l,'life_mission',lifeStepId(mission,mission.steps.first),true);
    final target=linaVoiceTargets('A1').first;
    await saveLinaVoiceReview(l,target,true);
    final u=l.next;
    expect(l.finish(u,u.steps.length,now:now),isTrue);
    await l.save();
    final restored=await Learning.load();
    final data=linaAnalytics(restored,now);
    expect(skill(data,LinaAnalyticsSkill.talk).correct,2);
    expect(skill(data,LinaAnalyticsSkill.talk).observed,a1.turns.length);
    expect(skill(data,LinaAnalyticsSkill.listen).observed,1);
    expect(skill(data,LinaAnalyticsSkill.listen).percent,0);
    expect(skill(data,LinaAnalyticsSkill.read).correct,1);
    expect(skill(data,LinaAnalyticsSkill.pronounce).needsPractice,1);
    expect(skill(data,LinaAnalyticsSkill.pronounce).percent,isNull);
    expect(data.lessonsDone,1);
    expect(data.activeDays,1);
    expect(data.week.last.lessons,1);
    expect(linaAnalytics(restored,DateTime(2027,1,9)).weeklyCompletions,0);
    restored.level='A2';
    final other=linaAnalytics(restored,now);
    expect(skill(other,LinaAnalyticsSkill.talk).correct,a2.turns.length);
    expect(skill(other,LinaAnalyticsSkill.listen).observed,0);
    expect(other.lessonsDone,0);
  });
  test('due reviews and saved grammar errors precede skill recommendations',()async{
    final l=await Learning.load(),now=DateTime(2027,1,2);
    l.focusSkills={'pronounce'};
    final t=linaVoiceTargets('A1').first;
    await saveLinaVoiceReview(l,t,true);
    expect(linaAnalytics(l,now).action,LinaAnalyticsAction.pronounce);
    final topic=academyTeacherFor(l.level).first;
    await saveAcademyAnswer(l,'teacher',academyTeacherId(topic),false);
    expect(linaAnalytics(l,now).action,LinaAnalyticsAction.grammar);
    l.record(l.next,0,false,now:now);
    final data=linaAnalytics(l,now);
    expect(data.action,LinaAnalyticsAction.review);
    expect(data.due.length,1);
  });
  testWidgets('recommendation opens real review without awarding credit',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    l.record(l.next,0,false);
    final before=l.attempted;
    tester.view.physicalSize=const Size(390,844);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:LinaAnalyticsPage(l:l)));
    await tester.pumpAndSettle();
    final start=find.byKey(const ValueKey('analytics:recommendation'));
    if(start.evaluate().isEmpty)await tester.scrollUntilVisible(start,100,scrollable:find.byType(Scrollable).first);
    await Scrollable.ensureVisible(tester.element(start),alignment:.4);await tester.pumpAndSettle();
    expect(start.hitTestable(),findsOneWidget);
    await tester.tap(start);await tester.pumpAndSettle();
    expect(find.byType(ExercisePage),findsOneWidget);
    expect(l.attempted,before);
    expect(tester.takeException(),isNull);
  });
}
