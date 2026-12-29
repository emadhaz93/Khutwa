import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('written roleplays contain authored tasks and alternatives',()async{
    final l=await Learning.load();
    expect(academyWrittenScenes.length,5);
    expect(academyWrittenScenes.map((s)=>s.id).toSet().length,5);
    for(final s in academyWrittenScenes){
      expect(s.replies.length,3);
      for(final r in s.replies){
        expect(r.accepts(r.model),isTrue);
        expect(r.accepts('xyz'),isFalse);
        for(final alias in r.aliases){expect(r.accepts(alias),isTrue);}
      }
      await saveAcademyWrittenBest(l,s,2);
      await saveAcademyWrittenBest(l,s,1);
      expect(academyWrittenBest(l,s),2);
    }
    final restored=await Learning.load();
    expect(academyWrittenBest(restored,academyWrittenScenes.first),2);
    expect(restored.conversations,isEmpty);
    expect(restored.attempted,0);
  });
  testWidgets('write three replies, see targeted comparison, and persist score',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    final scene=academyWrittenScenes.first;
    tester.view.physicalSize=const Size(390,844);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:AcademyWrittenPage(l:l,scene:scene)));
    await tester.pumpAndSettle();
    Future<void> tap(Finder f)async{
      if(f.evaluate().isEmpty)await tester.scrollUntilVisible(f,100,scrollable:find.byType(Scrollable).first);
      await tester.ensureVisible(f);await tester.pumpAndSettle();
      await tester.tap(f);await tester.pumpAndSettle();
    }
    expect(find.text(scene.replies.first.translation),findsNothing);
    await tap(find.text('أظهر المعنى'));
    expect(find.text(scene.replies.first.translation),findsOneWidget);
    for(int i=0;i<scene.replies.length;i++){
      await tester.enterText(find.byType(TextField),i==1?'xyz':scene.replies[i].aliases.first);
      FocusManager.instance.primaryFocus?.unfocus();await tester.pumpAndSettle();
      await tap(find.text('تحقق من الرد'));
      final feedback=find.text(i==1?'قارن ردك بالنموذج':'أحسنت! رد مطابق');
      if(feedback.evaluate().isEmpty)await tester.scrollUntilVisible(feedback,100,scrollable:find.byType(Scrollable).first);
      expect(feedback,findsOneWidget);
      await tap(find.text(i==scene.replies.length-1?'عرض النتيجة':'الرد التالي'));
    }
    expect(find.text('أكملت المحادثة الكتابية'),findsOneWidget);
    final restored=(await tester.runAsync(()=>Learning.load()))!;
    expect(academyWrittenBest(restored,scene),2);
    expect(restored.conversations,isEmpty);
    expect(tester.takeException(),isNull);
  });
}
