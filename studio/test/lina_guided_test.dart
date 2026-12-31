import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('guided lessons map to existing A1 and A2 units and practice recognition and production',()async{
    final l=await Learning.load();
    expect(linaGuidedLessons.keys.toSet(),{'greetings','cafe','station','introduce','family','numbers','time','food','shopping','directions','routine','work','health','academy-lesson-3','academy-lesson-4','academy-lesson-14'});
    for(final entry in linaGuidedLessons.entries){
      expect(l.byId(entry.key)?.level,entry.key.startsWith('academy-')?'A2':'A1');
      expect(entry.value.length,5);
      expect(entry.value.where((s)=>s.options.isEmpty&&s.tokens.isEmpty).length,2);
      expect(entry.value.where((s)=>s.tokens.isNotEmpty).length,1);
      for(final s in entry.value){
        expect(s.accepts(s.answer),isTrue);
        expect(s.accepts('xyz'),isFalse);
        if(s.options.isNotEmpty){
          expect(s.options.where(s.accepts).length,1);
        }
        for(final alias in s.aliases){expect(s.accepts(alias),isTrue);}
        if(s.tokens.isNotEmpty){
          final expected=s.answer.split(' ')..sort();
          expect(List<String>.of(s.tokens)..sort(),expected);
          expect(s.tokens.join(' '),isNot(s.answer));
        }
      }
    }
    expect(linaGuidedFocus.keys.toSet(),linaGuidedLessons.keys.toSet());
    for(final focus in linaGuidedFocus.values){expect(focus.length,3);expect(focus.every((s)=>s.trim().isNotEmpty),isTrue);}
    final name=linaGuidedLessons['greetings']![1];
    expect(name.accepts('Ich heisse Samer.'),isTrue);
    expect(name.accepts('Mein Name ist Samer'),isTrue);
    expect(name.needsWritingModel('ich heisse samer'),isTrue);
    expect(name.needsWritingModel('Ich heiße Samer'),isFalse);
    expect(name.needsWritingModel('xyz'),isFalse);
    expect(linaGuidedLessons['cafe']!.first.accepts('Ein Tee, bitte.'),isFalse);
    expect(linaGuidedLessons['cafe']![2].accepts('Mit Milch, bitte.'),isFalse);
  });
  test('out-of-range guided progress is ignored and unrelated progress stays intact',()async{
    final l=await Learning.load();
    final u=l.byId('greetings')!;
    await l.prefs.setInt(linaGuidedProgressKey(u),99);
    expect(linaGuidedStage(l,u),0);
    await l.prefs.setInt(linaGuidedProgressKey(u),2);
    expect(linaGuidedStage(l,u),2);
    expect(linaGuidedStage(l,l.byId('cafe')!),0);
    expect(l.completed,isEmpty);
    expect(l.due(),isEmpty);
  });
  testWidgets('guided lesson teaches then practices, retries errors and hands off to assessment', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    final u=l.byId('greetings')!;
    tester.view.physicalSize=const Size(390,844);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:Directionality(textDirection:TextDirection.rtl,child:LinaGuidedPage(l:l,unit:u))));
    await tester.pumpAndSettle();
    Future<void> tap(Finder finder)async{
      if(finder.evaluate().isEmpty)await tester.scrollUntilVisible(finder,120,scrollable:find.byType(Scrollable).first);
      await tester.ensureVisible(finder);await tester.pumpAndSettle();
      await tester.tap(finder);await tester.pumpAndSettle();
    }
    expect(find.text('لاحظ كيف نقولها'),findsOneWidget);
    await tap(find.text('جرّب بنفسك'));
    expect(tester.widget<PrismAction>(find.byType(PrismAction)).onTap,isNull);
    await tap(find.widgetWithText(OutlinedButton,'Guten Morgen'));
    await tap(find.text('تحقق من الإجابة'));
    expect(find.text('قارن وحاول مرة أخرى'),findsOneWidget);
    await tap(find.text('أعد المحاولة'));
    expect(l.attempted,0);
    final steps=linaGuidedLessons[u.id]!;
    for(int i=0;i<steps.length;i++){
      if(i>0)await tap(find.text('جرّب بنفسك'));
      final step=steps[i];
      if(step.tokens.isNotEmpty){
        for(final word in step.answer.split(' ')){
          await tap(find.widgetWithText(OutlinedButton,word));
        }
      }else if(step.options.isEmpty){
        final field=find.byType(TextField);
        if(field.evaluate().isEmpty)await tester.scrollUntilVisible(field,100,scrollable:find.byType(Scrollable).first);
        await tester.ensureVisible(field);await tester.enterText(field,step.answer);
        FocusManager.instance.primaryFocus?.unfocus();await tester.pumpAndSettle();
      }else{await tap(find.widgetWithText(OutlinedButton,step.answer));}
      await tap(find.text('تحقق من الإجابة'));
      expect(find.text('أحسنت!'),findsOneWidget);
      expect(l.attempted,0);
      expect(l.due(),isEmpty);
      await tap(find.text(i==steps.length-1?'ابدأ التمارين':'الخطوة التالية'));
      if(i<steps.length-1){
        expect(linaGuidedStage(l,u),i+1);
        final restored=(await tester.runAsync(()=>Learning.load()))!;
        expect(linaGuidedStage(restored,restored.byId(u.id)!),i+1);
      }
    }
    expect(find.byType(ExercisePage),findsOneWidget);
    expect(l.completed,isEmpty);
    expect(tester.takeException(),isNull);
  });
}
