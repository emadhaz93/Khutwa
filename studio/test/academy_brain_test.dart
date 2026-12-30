import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('brain cards match German and Arabic only; duplicate taps do not count',()async{
    final l=await Learning.load(),words=memoryWords(await Learning.load(),'A1').take(4).toList();
    final tiles=brainBoard(words,42),round=BrainRound(tiles);
    expect(tiles.length,8);
    expect(round.flip(0),isTrue);
    expect(round.flip(0),isFalse);
    final wrong=tiles.indexWhere((t)=>t.pair!=tiles[0].pair);
    expect(round.flip(wrong),isTrue);
    expect(round.waiting,isTrue);
    expect(round.matched,isEmpty);
    expect(round.turns,1);
    round.closeWrong();
    for(int pair=0;pair<4;pair++){
      final indices=[for(int i=0;i<tiles.length;i++)if(tiles[i].pair==pair)i];
      expect(round.flip(indices.first),isTrue);
      expect(round.flip(indices.last),isTrue);
    }
    expect(round.done,isTrue);
    expect(round.turns,5);
    await saveBrainBest(l,'A1',4,round);
    expect((await Learning.load()).prefs.getInt(brainBestKey('A1',4)),5);
    final perfect=BrainRound(tiles);
    for(int pair=0;pair<4;pair++){
      for(int i=0;i<tiles.length;i++){if(tiles[i].pair==pair)perfect.flip(i);}
    }
    await saveBrainBest(l,'A1',4,perfect);
    expect(l.prefs.getInt(brainBestKey('A1',4)),4);
  });
  test('battle gives each player five unique questions and counts answers once',()async{
    final l=await Learning.load();
    for(final level in Learning.levels){
      final questions=battleQuestions(memoryWords(l,level),42);
      expect(questions.length,10);
      expect(questions.map((q)=>q.word.de).toSet().length,10);
      final round=LocalBattleRound(questions);
      for(final q in questions){
        expect(round.next(),isFalse);
        expect(round.answer(q.correct),isTrue);
        expect(round.answer(q.correct),isFalse);
        expect(round.next(),isTrue);
      }
      expect(round.done,isTrue);
      expect(round.score,[5,5]);
      expect(round.answer(0),isFalse);
    }
  });
  testWidgets('local battle hides the next question until handover',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    await tester.pumpWidget(MaterialApp(home:AcademyLocalBattle(l:l)));
    await tester.pumpAndSettle();
    expect(find.text('دور اللاعب 1'),findsOneWidget);
    final ready=find.text('أنا جاهز');
    await tester.ensureVisible(ready);await tester.pumpAndSettle();await tester.tap(ready);await tester.pumpAndSettle();
    final option=find.byKey(const ValueKey('battle-option:0'));
    await tester.ensureVisible(option);await tester.pumpAndSettle();await tester.tap(option);await tester.pumpAndSettle();
    final hand=find.text('سلّم الهاتف للاعب الآخر');
    await tester.ensureVisible(hand);await tester.pumpAndSettle();await tester.tap(hand);await tester.pumpAndSettle();
    expect(find.text('دور اللاعب 2'),findsOneWidget);
    expect(find.byKey(const ValueKey('battle-option:0')),findsNothing);
    expect(tester.takeException(),isNull);
  });
}
