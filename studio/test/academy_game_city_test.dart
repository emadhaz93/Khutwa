import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('memory rounds draw unique words and meanings across every level; only perfect six-card rounds record a best time',()async{
    final l=await Learning.load();
    for(final level in Learning.levels){
      final pool=memoryWords(l,level),round=memoryRound(pool,0);
      expect(round.length,6);
      expect(round.map((w)=>Exercise.normalize(w.de)).toSet().length,6);
      expect(round.map((w)=>Exercise.normalize(w.ar)).toSet().length,6);
      expect(memoryRound(pool,1).first.de,isNot(round.first.de));
    }
    await saveMemoryBest(l,'A1',5,6,1);expect(memoryBest(l,'A1'),isNull);
    await saveMemoryBest(l,'A1',6,6,20);await saveMemoryBest(l,'A1',6,6,30);
    expect(memoryBest(await Learning.load(),'A1'),20);
    await saveMemoryBest(l,'A1',6,6,15);expect(memoryBest(l,'A1'),15);
  });
  testWidgets('English greeting uses real logo and dismisses to existing app',(tester)async{
    await tester.pumpWidget(const MaterialApp(home:LinaLaunchGreeting(child:Text('Existing shell'))));
    expect(find.text('Khutwa Lina'),findsOneWidget);
    expect(find.byType(Image),findsOneWidget);
    await tester.tap(find.text('متابعة'));await tester.pumpAndSettle();
    expect(find.text('Existing shell'),findsOneWidget);
  });
}
