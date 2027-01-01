import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/main.dart';
import 'package:studio/learning.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('flow follows real progress and prioritizes unfinished eligible activities',(){
    const empty=LinaDailyRoute(0,1,false,null);
    expect(linaNextFlow(empty),LinaFlowStep.lesson);
    expect(linaNextFlow(empty,recallDraft:true),LinaFlowStep.recall);
    expect(linaNextFlow(empty,challengeDraft:true),LinaFlowStep.challenge);
    expect(linaNextFlow(empty,lessonDraft:true,recallDraft:true),LinaFlowStep.lesson);
    expect(linaNextFlow(const LinaDailyRoute(1,1,false,null),lessonDraft:true),LinaFlowStep.recall);
    expect(linaNextFlow(const LinaDailyRoute(1,1,true,null)),LinaFlowStep.challenge);
    expect(linaNextFlow(const LinaDailyRoute(1,1,true,0),challengeDraft:true),LinaFlowStep.complete);
    expect(linaNextFlow(const LinaDailyRoute(1,2,true,4)),LinaFlowStep.lesson);
  });
  testWidgets('next-step button opens the correct activity without awarding progress',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    var lessons=0,recalls=0,challenges=0;
    await tester.pumpWidget(MaterialApp(home:Scaffold(body:SingleChildScrollView(child:
      LinaDailyJourney(l:l,openLesson:()=>lessons++,openRecall:()=>recalls++,openChallenge:()=>challenges++)))));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ابدأ الخطوة التالية'));await tester.pumpAndSettle();
    expect([lessons,recalls,challenges],[1,0,0]);
    expect(linaDailyRoute(l,DateTime.now()).completed,0);
    expect(tester.takeException(),isNull);
  });
  test('optional conversation matches current level and never changes saved progress',()async{
    final l=await Learning.load();
    final scene=linaFlowConversation(l);
    if(scene!=null)expect(scene.level,l.level);
    expect(l.conversations,isEmpty);
    expect(l.dialogueDrafts,isEmpty);
  });
}
