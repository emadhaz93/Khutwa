import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('city route covers every level and ranks saved unfinished work, then corrections',()async{
    final l=await Learning.load(),now=DateTime(2027,1,2);
    for(final level in Learning.levels){
      l.level=level;
      final route=linaCityJourney(l,now);
      expect(route,isNotEmpty);
      expect(route.map((m)=>m.id).toSet().length,route.length);
      expect(route.every((m)=>(m.scene?.level??m.life?.level)==level),isTrue);
    }
    l.level='A1';l.learningPurpose='travel';
    final airport=academyLifeMissions.firstWhere((m)=>m.id=='city-airport');
    expect(linaCityJourney(l,now).any((m)=>m.life==airport),isTrue);
    await saveLifeRound(l,airport,[airport.steps.first.correct]);
    expect(linaCityJourney(l,now).first.id,'life:city-airport');
    expect(linaCityJourney(l,now).first.state,LinaCityMissionState.resume);
    await saveLifeRound(l,airport,[for(final s in airport.steps)(s.correct+1)%3]);
    expect(linaCityJourney(l,now).first.state,LinaCityMissionState.correction);
    await saveLifeRound(l,airport,[for(final s in airport.steps)s.correct]);
    final restored=(await Learning.load())..level='A1';
    final complete=linaCityJourney(restored,now).firstWhere((m)=>m.id=='life:city-airport');
    expect(complete.state,LinaCityMissionState.mastered);
    expect(complete.correct,3);
    expect(restored.attempted,0);
    expect(restored.completed,isEmpty);
  });
  test('weak lesson links the city dialogue without inventing a completed mission',()async{
    final l=await Learning.load(),now=DateTime(2027,1,2);
    final unit=l.byId('greetings')!;
    l.record(unit,0,false,now:now);
    final route=linaCityJourney(l,now);
    expect(route.first.id,'dialogue:intro');
    expect(route.first.weakLesson,isTrue);
    expect(route.first.state,LinaCityMissionState.newMission);
    expect(l.conversations,isEmpty);
  });
  testWidgets('city itinerary opens a real resumed mission', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    final airport=academyLifeMissions.firstWhere((m)=>m.id=='city-airport');
    await tester.runAsync(()=>saveLifeRound(l,airport,[airport.steps.first.correct]));
    await tester.pumpWidget(MaterialApp(home:LinaCityJourneyPage(l:l)));
    await tester.pumpAndSettle();
    final start=find.text('ابدأ وجهتك');
    if(start.evaluate().isEmpty)await tester.scrollUntilVisible(start,120,scrollable:find.byType(Scrollable).first);
    await Scrollable.ensureVisible(tester.element(start),alignment:.4);await tester.pumpAndSettle();
    expect(start.hitTestable(),findsOneWidget);
    await tester.tap(start);await tester.pumpAndSettle();
    expect(find.byType(AcademyLifePage),findsOneWidget);
    expect(find.textContaining('الخطوة 2 من 3'),findsOneWidget);
    expect(loadLifeRound(l,airport).length,1);
    expect(tester.takeException(),isNull);
  });
}
