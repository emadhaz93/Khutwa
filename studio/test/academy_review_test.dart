import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('review includes only recorded errors, groups module errors and refreshes after corrections',()async{
    final l=await Learning.load();
    expect(academyWeaknesses(l),isEmpty);
    await saveAcademyAnswer(l,'teacher','A2',false);
    await saveAcademyAnswer(l,'listen','cafe',false);
    await saveAcademyAnswer(l,'dictation','health',false);
    await saveAcademyAnswer(l,'picture_article','Bett',false);
    final m=academyModulesFor(true).first;
    await saveAcademyModule(l,m,[false,false,...List.filled(m.items.length-2,true)]);
    final rows=academyWeaknesses(await Learning.load());
    expect(rows.length,5);
    expect(rows.firstWhere((v)=>v.id==m.id).errors,2);
    expect(rows.firstWhere((v)=>v.id=='dictation:health').page(),isA<AcademyDictationPage>());
    expect(rows.firstWhere((v)=>v.id=='picture_article:Bett').page(),isA<AcademyPicturePage>());
    await saveAcademyAnswer(l,'listen','cafe',true);
    expect(academyWeaknesses(l).any((v)=>v.id=='listen:cafe'),isFalse);
    expect(l.attempted,0);
  });
  testWidgets('targeted picture retry updates only the failed article',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    await tester.runAsync(()=>saveAcademyAnswer(l,'picture_article','Bett',false));
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:AcademyReviewPage(l:l)));await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('academy-weakness:picture_article:Bett')));await tester.pumpAndSettle();
    expect(find.text('اختر أداة التعريف'),findsOneWidget);
    await tester.ensureVisible(find.widgetWithText(OutlinedButton,'das'));await tester.tap(find.widgetWithText(OutlinedButton,'das'));await tester.pumpAndSettle();
    expect(academyLastAnswer(l,'picture_article','Bett'),isTrue);
    expect(academyLastAnswer(l,'picture','Bett'),isNull);
    expect(academyWeaknesses(l),isEmpty);
    expect(tester.takeException(),isNull);
  });
}
