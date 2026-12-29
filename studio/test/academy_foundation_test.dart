import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('fifteen beginner topics contain valid authored recognition and production tasks',(){
    expect(foundationTopics.length,15);
    expect(foundationTopics.map((t)=>t.id).toSet().length,15);
    for(final topic in foundationTopics){
      expect(topic.examples.length,4);
      expect(topic.tasks.length,3);
      expect(topic.tasks.where((t)=>t.options.isEmpty).length,1);
      for(final task in topic.tasks){
        expect(task.accepts(task.answer),isTrue);
        expect(task.accepts('xyz'),isFalse);
        if(task.options.isNotEmpty)expect(task.options.where(task.accepts).length,1);
      }
    }
    final umlaut=foundationTopics.firstWhere((t)=>t.id=='umlaut').tasks.last;
    expect(umlaut.accepts('schoen'),isTrue);
    expect(umlaut.accepts('schon'),isFalse);
  });
  testWidgets('sein lesson supports error correction and stores independent completion',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    final topic=foundationTopics.firstWhere((t)=>t.id=='sein');
    tester.view.physicalSize=const Size(390,844);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:FoundationTopicPage(l:l,topic:topic)));
    await tester.pumpAndSettle();
    Future<void> tap(Finder f)async{
      if(f.evaluate().isEmpty)await tester.scrollUntilVisible(f,100,scrollable:find.byType(Scrollable).first);
      await tester.ensureVisible(f);await tester.pumpAndSettle();
      await tester.tap(f);await tester.pumpAndSettle();
    }
    await tap(find.text('جرّب بنفسك'));
    await tap(find.widgetWithText(OutlinedButton,'ist'));
    await tap(find.text('تحقق من الإجابة'));
    expect(find.text('حاول مرة أخرى'),findsOneWidget);
    await tap(find.text('أعد المحاولة'));
    for(int i=0;i<topic.tasks.length;i++){
      final task=topic.tasks[i];
      if(task.options.isEmpty){
        await tester.enterText(find.byType(TextField),task.answer);
        FocusManager.instance.primaryFocus?.unfocus();await tester.pumpAndSettle();
      }else{await tap(find.widgetWithText(OutlinedButton,task.answer));}
      await tap(find.text('تحقق من الإجابة'));
      expect(find.text('أحسنت!'),findsOneWidget);
      await tap(find.text(i==topic.tasks.length-1?'إنهاء الموضوع':'التالي'));
    }
    expect(find.text('أكملت الموضوع!'),findsOneWidget);
    final restored=(await tester.runAsync(()=>Learning.load()))!;
    expect(foundationDone(restored,topic),isTrue);
    expect(foundationDone(restored,foundationTopics.first),isFalse);
    expect(restored.completed,isEmpty);
    expect(restored.attempted,0);
    expect(restored.due(),isEmpty);
    expect(tester.takeException(),isNull);
  });
}
