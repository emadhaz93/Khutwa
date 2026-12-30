import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('sentence game has unique ids, complete models, and rejects reused tiles',(){
    expect(academySentences.length,18);
    expect(academySentences.map((s)=>s.id).toSet().length,18);
    for(final level in Learning.levels)expect(academySentencesFor(level).length,3);
    for(final s in academySentences){
      expect(s.accepts(List.generate(s.parts.length,(i)=>i)),isTrue);
      expect(s.accepts(s.shuffled),isFalse);
      expect(s.accepts(List.filled(s.parts.length,0)),isFalse);
    }
  });
  testWidgets('sentence selection, removal, checking and saved evidence',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    tester.view.physicalSize=const Size(390,844);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:AcademySentenceGame(l:l,level:'A1')));
    await tester.pumpAndSettle();
    Future<void> tap(Finder f)async{await tester.ensureVisible(f);await tester.pumpAndSettle();await tester.tap(f);await tester.pumpAndSettle();}
    await tap(find.byKey(const ValueKey('sentence-part:0')));
    await tap(find.byKey(const ValueKey('sentence-picked:0')));
    expect(find.byKey(const ValueKey('sentence-picked:0')),findsNothing);
    final s=academySentencesFor('A1').first;
    for(int i=0;i<s.parts.length;i++)await tap(find.byKey(ValueKey('sentence-part:$i')));
    await tap(find.text('تحقق من الترتيب'));
    expect(academyLastAnswer(l,'sentence_game',s.id),isTrue);
    expect(find.text('أحسنت!'),findsOneWidget);
    expect(l.attempted,0);
    await tap(find.text('الجملة التالية'));
    expect(find.text(academySentencesFor('A1')[1].prompt),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
}
