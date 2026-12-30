import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('26 transfer exercises cover all 13 introductory topics',()async{
    final l=await Learning.load();
    expect(academyTransferTasks.length,26);
    expect(academyTransferTasks.map((t)=>t.id).toSet().length,26);
    final units=academyTransferTasks.map((t)=>t.unit).toSet();
    expect(units.length,13);
    for(final id in units)expect(transferFor(l.byId(id)!).length,2);
    for(final t in academyTransferTasks){expect(t.accepts(t.model),isTrue);expect(t.accepts(''),isFalse);}
  });
  testWidgets('study support opens without changing a lesson grade',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    final u=l.byId('cafe')!;
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:ExercisePage(l:l,unit:u,items:List.generate(u.steps.length,(i)=>QuestionRef(u,i)))));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('مساعدة في الدرس'));await tester.pumpAndSettle();
    expect(find.byType(AcademyStudySupport),findsOneWidget);
    expect(l.attempted,0);
    expect(l.draft(u),isNull);
    expect(tester.takeException(),isNull);
  });
  testWidgets('additional written answer saves separate evidence',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    final t=academyTransferTasks.first;
    await tester.pumpWidget(MaterialApp(home:AcademyTransferPage(l:l,tasks:[t])));await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(TextField));await tester.enterText(find.byType(TextField),t.model);await tester.pumpAndSettle();
    await tester.tap(find.text('تحقق من التطبيق'));await tester.pumpAndSettle();
    expect(academyLastAnswer(l,'transfer',t.id),isTrue);
    expect(l.attempted,0);
    expect(tester.takeException(),isNull);
  });
}
