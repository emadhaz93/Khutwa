import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));

  test('daily plan adapts to every supported duration and never awards progress',()async{
    final l=await Learning.load(),now=DateTime(2027,1,2);
    for(final entry in const [(5,1),(10,2),(15,3),(20,3),(30,3)]){
      l.dailyMinutes=entry.$1;
      final p=linaHomePlan(l,now);
      expect(p.minutes,entry.$1);
      expect(p.steps.length,entry.$2);
      expect(p.next,LinaFlowStep.lesson);
      expect(p.completed,0);
    }
    expect(l.days,isEmpty);
    expect(l.completed,isEmpty);
    expect(l.attempted,0);
  });

  test('due errors prioritize adaptive recall and date-scoped work determines completion',()async{
    final l=await Learning.load(),now=DateTime(2027,1,2);
    l.dailyMinutes=15;
    l.record(l.next,0,false,now:now);
    final weak=linaHomePlan(l,now);
    expect(weak.weakQuestions,1);
    expect(weak.questionDue,1);
    expect(weak.next,LinaFlowStep.recall);
    l.days[Learning.date(now)]={l.next.id};
    final session=loadDailyStudy(l,now);
    await saveDailyStudy(l,now,DailyStudy(session.unit,session.limit,List<bool>.filled(session.words.length,true)));
    l.challenges[l.challengeKey(now)]=0;
    final done=linaHomePlan(l,now);
    expect(done.completed,3);
    expect(done.ratio,1);
    expect(done.next,LinaFlowStep.complete);
    expect(linaHomePlan(l,DateTime(2027,1,3)).completed,0);
  });

  testWidgets('home card routes to actual activities without counting button taps as completion',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    l.dailyMinutes=30;
    l.focusSkills={'listen'};
    final p=linaHomePlan(l,DateTime(2027,1,2));
    LinaFlowStep? opened;
    String? skill;
    var reviews=0,edits=0;
    await tester.pumpWidget(MaterialApp(home:Scaffold(body:SingleChildScrollView(
      child:LinaSmartHomeCard(plan:p,l:l,openStep:(step)=>opened=step,
        openReview:()=>reviews++,editPlan:()=>edits++,openFocus:(plan)=>skill=plan.skill)))));
    await tester.pumpAndSettle();
    expect(find.text('30 دقيقة مستهدفة'),findsOneWidget);
    expect(find.text('أنجزت 0 من 3 مهام'),findsOneWidget);
    Future<void> tap(Finder f)async{
      await tester.ensureVisible(f);await tester.tap(f);await tester.pumpAndSettle();
    }
    await tap(find.byKey(const ValueKey('smart-home:recall')));
    expect(opened,LinaFlowStep.recall);
    await tap(find.byKey(const ValueKey('smart-home:review')));
    expect(reviews,1);
    await tap(find.byKey(const ValueKey('smart-home:focus')));
    expect(skill,'listen');
    await tap(find.byTooltip('تعديل الخطة الشخصية'));
    expect(edits,1);
    expect(p.completed,0);
    expect(l.completed,isEmpty);
    expect(tester.takeException(),isNull);
  });
}
