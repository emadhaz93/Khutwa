import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/main.dart';
import 'package:studio/learning.dart';
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('all trips have distinct eras and each gate visits a different era',(){
    expect(linaTimeTrips.map((t)=>t.level).toList(),Learning.levels);
    for(final t in linaTimeTrips){
      expect(t.scenes.map((s)=>s.era).toSet(),LinaEra.values.toSet());
      expect(t.gates.map((g)=>g.era).toSet(),LinaEra.values.toSet());
      for(final gate in t.gates)expect(gate.order.toSet(),LinaEra.values.toSet());
      for(final s in t.scenes)expect(timeSceneForText(t,s.de)?.era,s.era);
      expect(timeSceneForText(t,'not a model'),isNull);
    }
  });
  test('incorrect era does not advance, correct era restores and earns stamp',()async{
    final l=await Learning.load(),t=linaTimeTrips.first;
    expect(linaPassportStamps(l).firstWhere((s)=>s.title=='عابر الزمن').done,isFalse);
    expect(await linaTimeChoose(l,t,0,LinaEra.future),isFalse);
    expect(linaTimeAt(l,t),0);
    expect(academyWeaknesses(l).any((w)=>w.id=='time:${t.id}'),isTrue);
    await expectLater(linaTimeChoose(l,t,1,t.gates[1].era),throwsStateError);
    for(final e in t.gates.indexed){expect(await linaTimeChoose(l,t,e.$1,e.$2.era),isTrue);}
    final restored=await Learning.load();
    expect(linaTimeAt(restored,t),3);
    expect(linaPassportStamps(restored).firstWhere((s)=>s.title=='عابر الزمن').done,isTrue);
    expect(academyWeaknesses(restored).any((w)=>w.id=='time:${t.id}'),isFalse);
  });
  testWidgets('wrong time opens different scene and allows correction',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!,t=linaTimeTrips.first;
    await tester.pumpWidget(MaterialApp(home:AcademyTimePage(l:l,trip:t)));await tester.pumpAndSettle();
    final choice=find.byKey(const ValueKey('time-choice:future'));
    await tester.ensureVisible(choice);await tester.pumpAndSettle();await tester.tap(choice);await tester.pumpAndSettle();
    expect(find.text('وصلت إلى زمن مختلف'),findsOneWidget);
    expect(find.text(t.scene(LinaEra.future).story),findsOneWidget);
    await tester.tap(find.text('أصلح خط الزمن'));await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('time-choice:past')),findsOneWidget);
    expect(linaTimeAt(l,t),0);
  });
}
