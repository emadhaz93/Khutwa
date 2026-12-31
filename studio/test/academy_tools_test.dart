import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('guided lessons have authored listening tasks and A1 lessons have four noun entries',()async{
    final l=await Learning.load();
    expect(academyListening.keys.toSet(),linaGuidedLessons.keys.toSet());
    expect(academyListening.length,16);
    expect(academyNouns.length,52);
    expect(academyNouns.map(academyNounCardId).toSet().length,52);
    for(final entry in academyListening.entries){
      final isA2=entry.key.startsWith('academy-');
      expect(l.byId(entry.key)?.level,isA2?'A2':'A1');
      expect(entry.value.choices.toSet().length,3);
      expect(entry.value.choices.where((a)=>a==entry.value.ar).length,1);
      final nouns=academyNounSearch('',unit:entry.key);
      expect(nouns.length,isA2?0:4);
      expect(nouns.every((n)=>['der','die','das'].contains(n.article)&&n.plural.startsWith('die ')),isTrue);
    }
    expect(academyListening.values.map((q)=>q.choices.indexOf(q.ar)).toSet().length,greaterThan(1));
    expect(academyNounSearch('Bahnhöfe').single.singular,'der Bahnhof');
    expect(academyNounSearch('الصيدلية').single.singular,'die Apotheke');
  });
  test('saved dictionary nouns enter the existing review queue without resetting a reviewed card',()async{
    final l=await Learning.load();
    final noun=academyNounSearch('Bahnhöfe').single;
    final now=DateTime(2026,12,29);
    await saveAcademyNoun(l,noun);
    final card=l.wordsDue(now).single;
    expect(card.german,'der Bahnhof');
    expect(card.arabic,'محطة القطار');
    l.rate(card,true,now:now);
    await l.save();
    await saveAcademyNoun(l,noun);
    final restored=await Learning.load();
    expect(restored.allWords.length,1);
    expect(restored.wordsDue(now),isEmpty);
    expect(restored.wordsDue(DateTime(2026,12,30)).single.id,card.id);
    expect(restored.completed,isEmpty);
    expect(restored.attempted,0);
  });
  testWidgets('listening hides text until an answer and permits retry without grading', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    final u=l.byId('cafe')!,item=academyListening['cafe']!;
    String? spoken;
    bool available=false;
    await tester.pumpWidget(MaterialApp(home:AcademyListeningPage(l:l,unit:u,playOverride:(de)async{
      spoken=de;return available;
    })));
    await tester.pumpAndSettle();
    final answer=find.widgetWithText(OutlinedButton,item.ar);
    expect(tester.widget<OutlinedButton>(answer).onPressed,isNull);
    expect(find.text(item.de),findsNothing);
    await tester.tap(find.text('استمع إلى الجملة'));await tester.pumpAndSettle();
    expect(tester.widget<OutlinedButton>(answer).onPressed,isNull);
    expect(find.textContaining('الصوت غير متاح'),findsOneWidget);
    available=true;
    await tester.tap(find.text('استمع إلى الجملة'));await tester.pumpAndSettle();
    expect(spoken,item.de);
    await tester.ensureVisible(answer);await tester.pumpAndSettle();
    await tester.tap(answer);await tester.pumpAndSettle();
    final feedback=find.text(item.de);
    if(feedback.evaluate().isEmpty)await tester.scrollUntilVisible(feedback,100,scrollable:find.byType(Scrollable).first);
    expect(feedback,findsOneWidget);
    expect(l.attempted,0);
    expect(l.due(),isEmpty);
    final retry=find.text('أعد المحاولة');
    if(retry.evaluate().isEmpty)await tester.scrollUntilVisible(retry,100,scrollable:find.byType(Scrollable).first);
    await tester.ensureVisible(retry);await tester.pumpAndSettle();
    await tester.tap(retry);await tester.pumpAndSettle();
    expect(find.text(item.de),findsNothing);
    expect(tester.takeException(),isNull);
  });
  testWidgets('dictionary search shows explicitly authored plural and example', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    await tester.pumpWidget(MaterialApp(home:AcademyDictionaryPage(l:l)));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField),'Bahnhof');await tester.pumpAndSettle();
    expect(find.text('der Bahnhof'),findsOneWidget);
    expect(find.text('die Bahnhöfe'),findsOneWidget);
    expect(find.text('Wo ist der Bahnhof?'),findsOneWidget);
    final save=find.text('احفظ للمراجعة');
    FocusManager.instance.primaryFocus?.unfocus();await tester.pumpAndSettle();
    final list=find.descendant(of:find.byType(ListView),matching:find.byType(Scrollable));
    if(save.evaluate().isEmpty)await tester.scrollUntilVisible(save,100,scrollable:list);
    await tester.ensureVisible(save);await tester.pumpAndSettle();
    await tester.tap(save);await tester.pumpAndSettle();
    expect(find.text('محفوظ للمراجعة'),findsOneWidget);
    expect(l.wordsDue().single.german,'der Bahnhof');
    expect(l.attempted,0);
    expect(tester.takeException(),isNull);
  });
}
