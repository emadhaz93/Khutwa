import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/main.dart';
import 'package:studio/learning.dart';
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('crossword boards intersect consistently and require every letter',(){
    for(final p in linaCrosswords){
      final cells=crosswordSolution(p);
      expect(cells.length,p.words.fold<int>(0,(n,w)=>n+w.answer.length)-2);
      expect(crosswordSolved(p,cells),isTrue);
      final wrong=Map.of(cells)..remove(cells.keys.first);
      expect(crosswordSolved(p,wrong),isFalse);
    }
  });
  test('twelve rooms contain unique puzzles and cover every level twice',(){
    expect(linaEscapeRooms.length,12);
    expect(linaEscapeRooms.map((r)=>r.id).toSet().length,12);
    for(final band in Learning.levels)expect(linaEscapeRoomsFor(band).length,2);
    for(final r in linaEscapeRooms){
      expect(r.steps.length,3);
      expect(r.steps.map((s)=>s.id).toSet().length,3);
      for(final s in r.steps){
        expect(s.clue,isNotEmpty);
        expect(s.question,isNotEmpty);
        expect(typingMatches(s.answer,s.answer),isTrue);
        expect(typingMatches(s.answer,'xyz000'),isFalse);
      }
    }
  });
  testWidgets('completed room can be replayed without changing stored achievement',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!,room=linaEscapeRooms.first;
    await l.prefs.setInt(linaEscapeKey(room),room.steps.length);
    await tester.pumpWidget(MaterialApp(home:AcademyEscapePage(l:l,room:room)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('أعد المغامرة'));await tester.pumpAndSettle();
    expect(find.text('إعادة تدريب · لا تغيّر الإنجاز المحفوظ'),findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('escape-input')),room.steps.first.answer);
    FocusManager.instance.primaryFocus?.unfocus();await tester.pumpAndSettle();
    await tester.tap(find.text('افتح الباب'));await tester.pumpAndSettle();
    expect(find.text('فتحت الباب!'),findsOneWidget);
    expect(linaEscapeAt(l,room),room.steps.length);
    expect(tester.takeException(),isNull);
  });
  test('escape unlocks only the current correct answer and restores progress',()async{
    final l=await Learning.load(),room=linaEscapeRooms.first;
    await linaEscapeAnswer(l,room,0,'falsch');
    expect(linaEscapeAt(l,room),0);
    expect(academyWeaknesses(l).any((x)=>x.id=='escape:${room.id}'),isTrue);
    await expectLater(linaEscapeAnswer(l,room,1,room.steps[1].answer),throwsStateError);
    await linaEscapeAnswer(l,room,0,room.steps[0].answer);
    expect(linaEscapeAt(await Learning.load(),room),1);
    expect(academyWeaknesses(l).any((x)=>x.id=='escape:${room.id}'),isFalse);
  });
  test('keyboard backspace respects selection and composed characters',(){
    expect(linaErase(const TextEditingValue(text:'Straße',selection:TextSelection.collapsed(offset:6))).text,'Straß');
    expect(linaErase(const TextEditingValue(text:'Haus',selection:TextSelection(baseOffset:1,extentOffset:3))).text,'Hs');
  });
  testWidgets('writer reveals model only after composing', (tester)async{
    final task=linaWriterTasks.first;
    await tester.pumpWidget(MaterialApp(home:AcademyWriterPage(task:task)));await tester.pumpAndSettle();
    expect(find.text(task.model),findsNothing);
    final input=find.byKey(const ValueKey('writer-input'));
    await tester.enterText(input,'Hallo Alex!');await tester.pumpAndSettle();
    final compare=find.text('قارن بالنموذج');
    await tester.ensureVisible(compare);await tester.pumpAndSettle();await tester.tap(compare);await tester.pumpAndSettle();
    expect(find.text(task.model),findsOneWidget);
  });
}
