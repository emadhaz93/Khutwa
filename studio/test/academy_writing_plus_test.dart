import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/main.dart';
import 'package:studio/learning.dart';
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('grammar doctor spans all levels, with unique independent evidence',()async{
    final l=await Learning.load();
    expect(grammarDoctorItems.length,18);
    expect(grammarDoctorItems.map((e)=>e.id).toSet().length,18);
    for(final level in Learning.levels)expect(grammarDoctorItems.where((x)=>x.level==level).length,3);
    final item=grammarDoctorItems.first;
    expect(typingMatches(item.bad,item.good),isFalse);
    await saveAcademyAnswer(l,'grammar_doctor',item.id,false);
    expect(academyWeaknesses(l).any((x)=>x.id=='grammar-doctor:A1'),isTrue);
    await saveAcademyAnswer(l,'grammar_doctor',item.id,true);
    expect(academyWeaknesses(l).any((x)=>x.id=='grammar-doctor:A1'),isFalse);
  });
  test('diary save edit and delete persist locally',()async{
    final l=await Learning.load(),now=DateTime(2026,12,30);
    await saveLinaDiary(l,[LinaDiaryEntry('a','Heute lerne ich.',now)]);
    expect(loadLinaDiary(await Learning.load()).single.text,'Heute lerne ich.');
    await saveLinaDiary(l,[LinaDiaryEntry('a','Heute lese ich.',now)]);
    expect(loadLinaDiary(await Learning.load()).single.text,'Heute lese ich.');
    await expectLater(saveLinaDiary(l,[LinaDiaryEntry('a','',now)]),throwsStateError);
    await saveLinaDiary(l,[]);
    expect(loadLinaDiary(await Learning.load()),isEmpty);
  });
  testWidgets('listening hides model and disables keyboard before audio', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    const item=TypingItem('listen-test','Ich wohne in Berlin.','أسكن في برلين.');
    await tester.pumpWidget(MaterialApp(home:AcademyTypingPage(l:l,level:'A1',sentences:true,mode:TypingMode.listen,items:[item])));
    await tester.pumpAndSettle();
    expect(find.text(item.de),findsNothing);
    expect(find.text(item.ar),findsNothing);
    expect(tester.widget<TextField>(find.byKey(const ValueKey('typing-input'))).enabled,isFalse);
    expect(find.text('استمع إلى الإملاء'),findsOneWidget);
  });
}
