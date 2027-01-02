import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('missions have unique stable steps and valid answer choices',(){
    final ids=<String>{};
    expect(academyLifeMissions.length,15);
    expect(academyLifeMissions.where((m)=>m.detective).length,6);
    for(final m in academyLifeMissions){
      expect(Learning.levels,contains(m.level));
      expect(m.steps.length,3);
      for(final s in m.steps){
        expect(ids.add(lifeStepId(m,s)),isTrue);
        expect(s.options.toSet().length,3);
        expect(s.correct,inInclusiveRange(0,s.options.length-1));
        expect(s.explanation,isNotEmpty);
      }
    }
    expect(ids.length,45);
    expect(lifeMissionsFor('A2',true).first.id,'lost-bag');
  });
  test('life evidence persists and corrections remove review entries',()async{
    final l=await Learning.load();
    final m=academyLifeMissions.first,s=m.steps.first;
    final id=lifeStepId(m,s);
    expect(lifeMissionEvidence(l,m).attempted,0);
    await saveAcademyAnswer(l,'life_mission',id,false);
    final restored=await Learning.load();
    expect(lifeMissionEvidence(restored,m).attempted,1);
    expect(lifeCoachRecommendations(restored).any((v)=>v.id=='life:${m.id}'),isTrue);
    await saveAcademyAnswer(restored,'life_mission',id,true);
    expect(lifeMissionEvidence(restored,m).correct,1);
    expect(academyWeaknesses(restored).any((v)=>v.id=='life:${m.id}'),isFalse);
    expect(restored.attempted,0);
  });
  test('round persists across reload and rejects invalid choices',()async{
    final l=await Learning.load();
    final m=academyLifeMissions.first;
    await saveLifeRound(l,m,[1,2]);
    final restored=await Learning.load();
    expect(loadLifeRound(restored,m),[1,2]);
    expect(lifeRoundScore(m,[1,2]),1);
    expect(lifeRoundStatus(restored,m),'تابع من الخطوة 3');
    await expectLater(saveLifeRound(restored,m,[99]),throwsStateError);
    expect(loadLifeRound(restored,m),[1,2]);
    await saveLifeRound(restored,m,[]);
    expect(loadLifeRound(await Learning.load(),m),isEmpty);
    await restored.prefs.setString(lifeRoundKey(m),'[99]');
    expect(loadLifeRound(restored,m),isEmpty);
  });
  testWidgets('reopened mission resumes at the next unanswered step',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    final m=academyLifeMissions.first;
    await tester.runAsync(()=>saveLifeRound(l,m,[1]));
    await tester.pumpWidget(MaterialApp(home:AcademyLifePage(l:l,mission:m)));
    await tester.pumpAndSettle();
    expect(find.textContaining('الخطوة 2 من 3'),findsOneWidget);
    final previous=find.text('الوثائق السابقة');
    await tester.ensureVisible(previous);
    await tester.tap(previous);await tester.pumpAndSettle();
    expect(find.text(m.steps.first.evidence),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
  testWidgets('mission gives immediate correction and advances after an answer',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    final m=academyLifeMissions.first;
    await tester.pumpWidget(MaterialApp(home:AcademyLifePage(l:l,mission:m)));
    await tester.pumpAndSettle();
    final option=find.byKey(const ValueKey('life-option:0'));
    await tester.ensureVisible(option);
    await tester.tap(option);await tester.pumpAndSettle();
    expect(academyLastAnswer(l,'life_mission',lifeStepId(m,m.steps.first)),isFalse);
    expect(find.text('لنتعلم من الخطأ'),findsOneWidget);
    final next=find.text('الخطوة التالية');
    await tester.ensureVisible(next);await tester.tap(next);await tester.pumpAndSettle();
    expect(find.textContaining('الخطوة 2 من 3'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
}
