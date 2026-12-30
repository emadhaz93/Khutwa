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
    expect(academyLifeMissions.length,9);
    expect(academyLifeMissions.where((m)=>m.detective).length,4);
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
    expect(ids.length,27);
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
