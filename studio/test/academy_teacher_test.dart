import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/main.dart';
import 'package:studio/learning.dart';
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('36 teacher topics cover six bands with unique stable ids and correct options',()async{
    expect(academyTeacherTasks.length,36);
    expect(academyTeacherTasks.map(academyTeacherId).toSet().length,36);
    for(final level in Learning.levels)expect(academyTeacherFor(level).length,6);
    for(final task in academyTeacherTasks){
      expect(task.options.toSet().length,3);
      expect(task.options.where((o)=>o==task.answer).length,1);
      if(task.recallPrompt.isNotEmpty){
        expect(task.recallAnswer,isNotEmpty);
        expect(task.acceptsRecall(task.recallAnswer),isTrue);
        expect(task.acceptsRecall(''),isFalse);
      }
    }
  });
  test('personal teacher prioritizes actual mistakes then unfinished recall and never mixes levels',()async{
    final l=await Learning.load();
    final topics=academyTeacherFor('A1');
    final first=topics.first,wrong=topics.last,recall=topics[1];
    expect(academyTeacherReason(l,wrong),AcademyTeacherReason.newTopic);
    await saveAcademyAnswer(l,'teacher',academyTeacherId(recall),true);
    expect(academyTeacherNext(l,'A1'),recall);
    expect(academyTeacherReason(l,recall),AcademyTeacherReason.recall);
    await saveAcademyAnswer(l,'teacher',academyTeacherId(wrong),false);
    expect(academyTeacherNext(l,'A1'),wrong);
    expect(academyTeacherReason(l,wrong),AcademyTeacherReason.correction);
    expect(academyTeacherNext(l,'C2').level,'C2');
    await saveAcademyAnswer(l,'teacher',academyTeacherId(wrong),true);
    await saveAcademyAnswer(l,'teacher_recall',academyTeacherId(wrong),true);
    await saveAcademyAnswer(l,'teacher_recall',academyTeacherId(recall),true);
    expect(academyTeacherNext(await Learning.load(),'A1'),first);
    expect(academyTeacherReason(l,wrong),AcademyTeacherReason.review);
  });
  testWidgets('teacher resumes saved choice directly in writing without showing answer options',(tester)async{
    final task=academyTeacherFor('A1')[1];
    final restored=(await tester.runAsync(()async{
      final l=await Learning.load();
      expect(academyTeacherResumeRecall(l,task),isFalse);
      await saveAcademyAnswer(l,'teacher',academyTeacherId(task),true);
      return Learning.load();
    }))!;
    expect(academyTeacherResumeRecall(restored,task),isTrue);
    await tester.pumpWidget(MaterialApp(home:AcademyTeacherPage(l:restored,initialTask:task)));
    await tester.pumpAndSettle();
    final recall=find.text('استرجع بنفسك');
    if(recall.evaluate().isEmpty)await tester.scrollUntilVisible(recall,150,scrollable:find.byType(Scrollable).first);
    expect(recall,findsOneWidget);
    expect(find.text(task.prompt),findsNothing);
    expect(find.text('أعد شرح الموضوع من البداية'),findsOneWidget);
    await tester.runAsync(()=>saveAcademyAnswer(restored,'teacher_recall',academyTeacherId(task),true));
    expect(academyTeacherResumeRecall(restored,task),isFalse);
  });
  test('next topic requires successful recall when present and survives restart',()async{
    final l=await Learning.load();
    final topics=academyTeacherFor('A2');
    expect(academyTeacherNext(l,'A2'),topics.first);
    await saveAcademyAnswer(l,'teacher',academyTeacherId(topics.first),true);
    expect(academyTeacherNext(l,'A2'),topics[1]);
    final t=topics[1],id=academyTeacherId(topics[1]);
    await saveAcademyAnswer(l,'teacher',id,true);
    expect(academyTeacherMastered(l,t),isFalse);
    await saveAcademyAnswer(l,'teacher_recall',id,true);
    final restored=await Learning.load();
    expect(academyTeacherMastered(restored,t),isTrue);
    expect(academyTeacherNext(restored,'A2'),topics[2]);
    expect(restored.attempted,0);
  });
}
