import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('dictation covers all thirteen core topics and uses authored answer matching',(){
    expect(academyDictation.length,13);
    expect(academyDictation.map((i)=>i.unit).toSet(),linaGuidedLessons.keys.where((id)=>!id.startsWith('academy-')).toSet());
    for(final item in academyDictation){
      expect(item.accepts(item.de),isTrue);
      expect(item.accepts('xyz'),isFalse);
    }
  });
  testWidgets('dictation requires audio, reveals transcript after answering and advances',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    bool available=false;
    String? spoken;
    final first=academyDictation.first;
    await tester.pumpWidget(MaterialApp(home:AcademyDictationPage(l:l,playOverride:(de)async{
      spoken=de;return available;
    })));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byType(TextField)).enabled,isFalse);
    expect(find.text(first.de),findsNothing);
    await tester.tap(find.text('استمع إلى الإملاء'));await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byType(TextField)).enabled,isFalse);
    expect(find.textContaining('الصوت غير متاح'),findsOneWidget);
    available=true;
    await tester.tap(find.text('استمع إلى الإملاء'));await tester.pumpAndSettle();
    expect(spoken,first.de);
    expect(tester.widget<TextField>(find.byType(TextField)).enabled,isTrue);
    await tester.enterText(find.byType(TextField),first.de);
    FocusManager.instance.primaryFocus?.unfocus();await tester.pumpAndSettle();
    await tester.tap(find.text('تحقق من الإملاء'));await tester.pumpAndSettle();
    expect(find.text('أحسنت!'),findsOneWidget);
    expect(find.text(first.ar),findsOneWidget);
    await tester.tap(find.text('التالي'));await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byType(TextField)).enabled,isFalse);
    expect(find.text(first.ar),findsNothing);
    expect(l.attempted,0);
    expect(l.completed,isEmpty);
    expect(tester.takeException(),isNull);
  });
}
