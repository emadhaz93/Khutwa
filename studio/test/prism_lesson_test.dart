import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  testWidgets('lesson active recall hides and reveals meanings without grading', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    await l.prefs.setBool(nightPreference,true);
    final u=l.next;
    expect(u.words,isNotEmpty);
    tester.view.physicalSize=const Size(390,844);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:Directionality(textDirection:TextDirection.rtl,child:BriefPage(l:l,unit:u))));
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(find.byType(Scaffold))).brightness,Brightness.dark);
    await tester.tap(find.text('الشرح'));await tester.pumpAndSettle();
    final toggle=find.widgetWithText(SwitchListTile,'اختبر ذاكرتك');
    await tester.scrollUntilVisible(toggle,120,scrollable:find.byType(Scrollable).last);
    await tester.ensureVisible(toggle);await tester.pumpAndSettle();
    await tester.tap(toggle);await tester.pumpAndSettle();
    final reveal=find.text('اكشف المعنى').first;
    await tester.ensureVisible(reveal);await tester.pumpAndSettle();
    await tester.tap(reveal);await tester.pumpAndSettle();
    expect(find.text('1 من ${u.words.length} معاني مكشوفة'),findsOneWidget);
    expect(l.attempted,0);
    expect(l.completed,isEmpty);
    expect(l.due(),isEmpty);
    expect(tester.takeException(),isNull);
  });
  testWidgets('exercise uses chosen palette and explicit answer feedback', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    await l.prefs.setBool(nightPreference,true);
    final u=l.next;
    final index=u.steps.indexWhere((e)=>e.kind=='choose');
    expect(index,greaterThanOrEqualTo(0));
    final e=u.steps[index];
    await tester.pumpWidget(MaterialApp(home:ExercisePage(l:l,items:[QuestionRef(u,index)])));
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(find.byType(Scaffold))).brightness,Brightness.dark);
    final answer=find.text(e.options.firstWhere((o)=>o!=e.answer)).first;
    await tester.ensureVisible(answer);await tester.pumpAndSettle();
    await tester.tap(answer);await tester.pumpAndSettle();
    await tester.tap(find.text('تحقق من الإجابة'));await tester.pumpAndSettle();
    expect(find.byIcon(Icons.cancel_outlined),findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded),findsOneWidget);
    expect(l.attempted,1);
    expect(l.correct,0);
    expect(l.due().single.index,index);
    expect(tester.takeException(),isNull);
  });
}
