import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('four original chapters have coherent task data and valid authored answers',()async{
    final l=await Learning.load();
    expect(academyStories.length,4);
    expect(academyStories.map((s)=>s.id).toSet().length,4);
    for(final story in academyStories){
      expect(l.byId(story.unit)?.level,'A1');
      expect(story.lines.length,greaterThanOrEqualTo(4));
      expect(story.lines.every((line)=>line.length==2&&line.every((v)=>v.isNotEmpty)),isTrue);
      expect(story.tasks.length,3);
      expect(story.tasks.where((t)=>t.options.isEmpty).length,1);
      for(final task in story.tasks){
        expect(task.accepts(task.answer),isTrue);
        expect(task.accepts('xyz'),isFalse);
        if(task.options.isNotEmpty)expect(task.options.where(task.accepts).length,1);
        for(final alias in task.aliases){expect(task.accepts(alias),isTrue);}
      }
    }
  });
  testWidgets('chapter reveals translation on request, retries and persists completion separately',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    final story=academyStories.first;
    tester.view.physicalSize=const Size(390,844);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:AcademyStoryPage(l:l,story:story)));
    await tester.pumpAndSettle();
    Future<void> tap(Finder f)async{
      if(f.evaluate().isEmpty)await tester.scrollUntilVisible(f,100,scrollable:find.byType(Scrollable).first);
      await tester.ensureVisible(f);await tester.pumpAndSettle();
      await tester.tap(f);await tester.pumpAndSettle();
    }
    expect(find.text(story.lines.first.last),findsNothing);
    await tap(find.widgetWithText(SwitchListTile,'إظهار الترجمة العربية'));
    expect(find.text(story.lines.first.last),findsOneWidget);
    await tap(find.text('اختبر فهمك'));
    await tap(find.widgetWithText(OutlinedButton,'ألمانيا'));
    await tap(find.text('تحقق من الإجابة'));
    expect(find.text('قارن وحاول مرة أخرى'),findsOneWidget);
    expect(academyStoryDone(l,story),isFalse);
    await tap(find.text('أعد المحاولة'));
    for(int i=0;i<story.tasks.length;i++){
      final task=story.tasks[i];
      if(task.options.isEmpty){
        await tester.enterText(find.byType(TextField),task.answer);
        FocusManager.instance.primaryFocus?.unfocus();await tester.pumpAndSettle();
      }else{await tap(find.widgetWithText(OutlinedButton,task.answer));}
      await tap(find.text('تحقق من الإجابة'));
      expect(find.text('أحسنت!'),findsOneWidget);
      await tap(find.text(i==story.tasks.length-1?'إنهاء الفصل':'التالي'));
    }
    expect(find.text('أكملت الفصل!'),findsOneWidget);
    final restored=(await tester.runAsync(()=>Learning.load()))!;
    expect(academyStoryDone(restored,story),isTrue);
    expect(academyStoryDone(restored,academyStories.last),isFalse);
    expect(restored.attempted,0);
    expect(restored.completed,isEmpty);
    expect(restored.due(),isEmpty);
    expect(tester.takeException(),isNull);
  });
}
