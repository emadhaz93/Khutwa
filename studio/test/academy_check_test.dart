import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('foundation assessment covers all thirteen topics and has valid distinct options',()async{
    final l=await Learning.load();
    expect(academyCheckItems.length,13);
    expect(academyCheckItems.map((q)=>q.unit).toSet(),linaGuidedLessons.keys.where((id)=>!id.startsWith('academy-')).toSet());
    expect(academyCheckItems.where((q)=>q.written).length,8);
    for(final q in academyCheckItems){
      expect(l.byId(q.unit)?.level,'A1');
      expect(q.accepts(q.model),isTrue);
      expect(q.accepts('xyz'),isFalse);
      if(!q.written){
        expect(q.options.toSet().length,q.options.length);
        expect(q.options.where(q.accepts).length,1);
      }
      for(final alias in q.aliases){expect(q.accepts(alias),isTrue);}
    }
  });
  test('threshold, targeted review, corrupt data and persistent independent results',()async{
    final l=await Learning.load();
    final marks=List<bool>.filled(13,true);
    marks[0]=false;marks[8]=false;
    final r=AcademyCheckResult(marks);
    expect(r.score,11);
    expect(r.meetsTarget,isTrue);
    expect(r.reviewUnits,['greetings','station']);
    await r.save(l);
    marks[1]=false;
    expect(r.score,11);
    expect(AcademyCheckResult(marks).meetsTarget,isFalse);
    final restored=await Learning.load();
    expect(AcademyCheckResult.load(restored)?.score,11);
    expect(restored.attempted,0);
    expect(restored.completed,isEmpty);
    expect(restored.due(),isEmpty);
    await l.prefs.setString(academyCheckKey,'[true]');
    expect(AcademyCheckResult.load(l),isNull);
  });
  testWidgets('complete written checkpoint and show targeted revision only after the final answer',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    tester.view.physicalSize=const Size(390,844);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:AcademyCheckPage(l:l)));
    await tester.pumpAndSettle();
    Future<void> tap(Finder f)async{
      if(f.evaluate().isEmpty)await tester.scrollUntilVisible(f,100,scrollable:find.byType(Scrollable).first);
      await tester.ensureVisible(f);await tester.pumpAndSettle();
      await tester.tap(f);await tester.pumpAndSettle();
    }
    await tap(find.text('ابدأ اختبار الأساسيات'));
    for(int i=0;i<academyCheckItems.length;i++){
      final q=academyCheckItems[i];
      if(q.written){
        await tester.enterText(find.byType(TextField),i==0?'Guten Morgen':q.model);
        FocusManager.instance.primaryFocus?.unfocus();await tester.pumpAndSettle();
      }else{await tap(find.widgetWithText(OutlinedButton,q.model));}
      expect(find.text('راجع الدرس'),findsNothing);
      await tap(find.text(i==academyCheckItems.length-1?'عرض النتيجة':'التالي'));
    }
    expect(find.text('12 / 13'),findsOneWidget);
    expect(find.text('راجع الدرس'),findsOneWidget);
    expect(AcademyCheckResult.load(l)?.reviewUnits,['greetings']);
    expect(l.attempted,0);
    expect(l.completed,isEmpty);
    expect(tester.takeException(),isNull);
  });
}
