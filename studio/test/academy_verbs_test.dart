import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('twelve verb paradigms supply six independently authored written prompts each',(){
    expect(academyVerbs.length,12);
    expect(academyVerbs.map((v)=>v.infinitive).toSet().length,12);
    for(final verb in academyVerbs){
      expect(verb.forms.length,6);
      expect(verb.topic.tasks.length,6);
      expect(verb.topic.examples.length,7);
      for(int i=0;i<6;i++){
        final task=verb.topic.tasks[i];
        expect(task.options,isEmpty);
        expect(task.accepts(verb.forms[i]),isTrue);
        expect(task.accepts('xyz'),isFalse);
      }
    }
    expect(academyVerbSearch('sprichst').single.infinitive,'sprechen');
    expect(academyVerbSearch('يقرأ').single.infinitive,'lesen');
    final fahren=academyVerbs.firstWhere((v)=>v.infinitive=='fahren');
    expect(fahren.topic.tasks[1].accepts('faehrst'),isTrue);
    expect(fahren.topic.tasks[1].accepts('fahrst'),isFalse);
  });
  testWidgets('search and complete a verb using typed answers with separate persisted completion',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    final verb=academyVerbs.firstWhere((v)=>v.infinitive=='sein');
    tester.view.physicalSize=const Size(390,844);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:AcademyVerbPage(l:l)));
    await tester.pumpAndSettle();
    Future<void> tap(Finder f)async{
      if(f.evaluate().isEmpty)await tester.scrollUntilVisible(f,100,scrollable:find.byType(Scrollable).first);
      await tester.ensureVisible(f);await tester.pumpAndSettle();
      await tester.tap(f);await tester.pumpAndSettle();
    }
    await tester.enterText(find.byType(TextField),'sein');
    FocusManager.instance.primaryFocus?.unfocus();await tester.pumpAndSettle();
    await tap(find.widgetWithText(ListTile,'sein'));
    await tap(find.text('جرّب بنفسك'));
    for(int i=0;i<verb.forms.length;i++){
      await tester.enterText(find.byType(TextField),verb.forms[i]);
      FocusManager.instance.primaryFocus?.unfocus();await tester.pumpAndSettle();
      await tap(find.text('تحقق من الإجابة'));
      expect(find.text('أحسنت!'),findsOneWidget);
      await tap(find.text(i==verb.forms.length-1?'إنهاء الموضوع':'التالي'));
    }
    expect(find.text('أكملت الموضوع!'),findsOneWidget);
    final restored=(await tester.runAsync(()=>Learning.load()))!;
    expect(foundationDone(restored,verb.topic),isTrue);
    expect(foundationDone(restored,foundationTopics.firstWhere((t)=>t.id=='sein')),isFalse);
    expect(restored.completed,isEmpty);
    expect(restored.attempted,0);
    expect(tester.takeException(),isNull);
  });
}
