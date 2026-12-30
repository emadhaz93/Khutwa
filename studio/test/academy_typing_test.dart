import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/main.dart';
import 'package:studio/learning.dart';
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('typing compares German spelling, capitals and punctuation',(){
    expect(typingMatches('Guten Morgen!', ' Guten   Morgen! '),isTrue);
    expect(typingMatches('Straße','Strasse'),isFalse);
    expect(typingMatches('Äpfel','Apfel'),isFalse);
    expect(typingMatches('Ich lerne.','ich lerne'),isFalse);
    expect(typingMask('Haus'), 'H□us');
    expect(typingDifference('Haus','Haus'),'');
    expect(typingDifference('Haus','Hous'),contains('الموضع 2'));
  });
  test('all levels have sentence and word items and errors are mode-specific',()async{
    final l=await Learning.load();
    for(final level in Learning.levels){
      for(final sentences in [false,true]){
        final pool=typingItems(l,level,sentences);
        expect(pool,isNotEmpty);
        expect(pool.map((e)=>e.id).toSet().length,pool.length);
      }
    }
    final item=typingItems(l,'A1',true).last;
    await saveAcademyAnswer(l,typingKind(TypingMode.recall),item.id,false);
    expect(typingQueue(l,'A1',true,TypingMode.recall).first.id,item.id);
    expect(academyLastAnswer(l,typingKind(TypingMode.copy),item.id),isNull);
    expect(academyWeaknesses(await Learning.load()).any((x)=>x.id=='typing:A1:true:recall'),isTrue);
    await saveAcademyAnswer(l,typingKind(TypingMode.recall),item.id,true);
    expect(academyWeaknesses(l).any((x)=>x.id=='typing:A1:true:recall'),isFalse);
  });
  testWidgets('copy uses keyboard and reports spelling mistake', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    const item=TypingItem('test','Straße','شارع');
    await tester.pumpWidget(MaterialApp(home:AcademyTypingPage(l:l,level:'A1',sentences:false,mode:TypingMode.copy,items:[item])));
    await tester.pumpAndSettle();
    final input=find.byKey(const ValueKey('typing-input'));
    await tester.ensureVisible(input);await tester.pumpAndSettle();
    await tester.enterText(input,'Strasse');await tester.pumpAndSettle();
    await tester.tap(find.text('تحقق من الكتابة'));await tester.pumpAndSettle();
    expect(find.text('لنصحح الكتابة'),findsOneWidget);
    expect(academyLastAnswer(l,typingKind(TypingMode.copy),item.id),isFalse);
    expect(tester.takeException(),isNull);
  });
  testWidgets('recall hides complete sentence before keyboard entry', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    const item=TypingItem('test2','Ich lerne Deutsch.','أتعلم الألمانية');
    await tester.pumpWidget(MaterialApp(home:AcademyTypingPage(l:l,level:'A1',sentences:true,mode:TypingMode.recall,items:[item])));
    await tester.pumpAndSettle();
    expect(find.text(item.de),findsOneWidget);
    await tester.tap(find.text('أخفِ النموذج وابدأ'));await tester.pumpAndSettle();
    expect(find.text(item.de),findsNothing);
    expect(find.byKey(const ValueKey('typing-input')),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
}
