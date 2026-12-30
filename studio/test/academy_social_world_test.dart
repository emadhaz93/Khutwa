import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/main.dart';
import 'package:studio/learning.dart';
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('weekly cup has stable questions and cannot overwrite saved answers',()async{
    final l=await Learning.load(),date=DateTime(2026,12,30);
    final q=linaCupQuestions(l,'A1',date);
    expect(q.length,10);
    expect(linaCupQuestions(l,'A1',DateTime(2027,1,1)).map((x)=>x.word.de),q.map((x)=>x.word.de));
    expect(linaWeekStart(date),DateTime(2026,12,28));
    await linaSaveCup(l,'A1',date,q,[q[0].correct]);
    expect(linaCupScore(q,linaCupMarks(await Learning.load(),'A1',date,q)),1);
    await expectLater(linaSaveCup(l,'A1',date,q,[q[0].correct]),throwsStateError);
    expect(linaCupMarks(l,'A1',DateTime(2027,1,4),q),isEmpty);
  });
  test('home rewards each story once and purchase survives reload',()async{
    final l=await Learning.load(),t=academyInteractiveTales.first;
    expect(linaCoinsBalance(l),0);
    expect(await linaBuyFurniture(l,linaFurniture.first),isFalse);
    await linaFinishTale(l,t);await linaFinishTale(l,t);
    expect(linaCoinsBalance(l),10);
    expect(await linaBuyFurniture(l,linaFurniture.first),isTrue);
    expect(await linaBuyFurniture(l,linaFurniture.first),isFalse);
    final restored=await Learning.load();
    expect(linaHomeItems(restored),{'plant'});
    expect(linaCoinsBalance(restored),0);
  });
  test('each branching tale is finite and has alternative paths',(){
    for(final t in academyInteractiveTales){
      for(final e in t.scenes.indexed){
        for(final c in e.$2.choices){expect(c.next,greaterThan(e.$1));expect(c.next,lessThan(t.scenes.length));}
      }
      expect(t.scenes.first.choices.map((c)=>c.next).toSet().length,2);
    }
  });
  testWidgets('story choice changes scene and completion saves reward',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!,t=academyInteractiveTales.first;
    await tester.pumpWidget(MaterialApp(home:AcademyTalePage(l:l,tale:t)));await tester.pumpAndSettle();
    final choice=find.text(t.scenes[0].choices[1].text);
    await tester.ensureVisible(choice);await tester.pumpAndSettle();await tester.tap(choice);await tester.pumpAndSettle();
    expect(find.text(t.scenes[2].de),findsOneWidget);
    final ending=find.text(t.scenes[2].choices[0].text);
    await tester.ensureVisible(ending);await tester.pumpAndSettle();await tester.tap(ending);await tester.pumpAndSettle();
    final finish=find.text('أكمل القصة واحفظ الإنجاز');
    await tester.ensureVisible(finish);await tester.pumpAndSettle();await tester.tap(finish);await tester.pumpAndSettle();
    expect(linaTaleComplete(l,t),isTrue);
    expect(linaCoinsBalance(l),10);
    expect(tester.takeException(),isNull);
  });
}
