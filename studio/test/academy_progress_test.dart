import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('unattempted items are distinct from errors and repeated attempts do not inflate totals',()async{
    final l=await Learning.load();
    final ids=academyListening.keys;
    expect(academyEvidence(l,'listen',ids).attempted,0);
    expect(academyEvidence(l,'listen',ids).notAttempted,16);
    await saveAcademyAnswer(l,'listen','cafe',false);
    await saveAcademyAnswer(l,'listen','station',true);
    await saveAcademyAnswer(l,'listen','cafe',true);
    await saveAcademyAnswer(l,'dictation','cafe',false);
    final restored=await Learning.load();
    final listening=academyEvidence(restored,'listen',ids);
    expect(listening.attempted,2);
    expect(listening.correct,2);
    expect(listening.notAttempted,14);
    final dictation=academyEvidence(restored,'dictation',academyDictation.map((i)=>i.unit));
    expect(dictation.attempted,1);
    expect(dictation.correct,0);
    expect(restored.attempted,0);
    expect(restored.completed,isEmpty);
  });
  testWidgets('progress distinguishes no evidence from measured answers',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    await tester.runAsync(()=>saveAcademyAnswer(l,'listen','cafe',true));
    tester.view.physicalSize=const Size(390,844);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:AcademyProgressPage(l:l)));
    await tester.pumpAndSettle();
    expect(find.text('تقدّمي في الأكاديمية'),findsOneWidget);
    final recorded=find.text('1 من 1 إجابة صحيحة في آخر محاولاتك لكل سؤال');
    await tester.scrollUntilVisible(recorded,180,scrollable:find.byType(Scrollable).first);
    expect(recorded,findsOneWidget);
    final noEvidence=find.byKey(const ValueKey('academy-evidence:الإملاء'));
    if(noEvidence.evaluate().isEmpty)await tester.scrollUntilVisible(noEvidence,140,scrollable:find.byType(Scrollable).first);
    expect(noEvidence,findsOneWidget);
    expect(tester.widget<Text>(noEvidence).data,'لم تبدأ هذا التدريب بعد');
    expect(tester.takeException(),isNull);
  });
}
