import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/main.dart';
import 'package:studio/learning.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('new tracks are unique and driving stays separate from career',()async{
    final modules=[...academyModules,...linaNewCareerModules,...linaDrivingModules];
    expect(modules.map((m)=>m.id).toSet().length,modules.length);
    expect(academyModulesFor(false).length,10);
    expect(academyModulesFor(false).any((m)=>m.id.startsWith('drive-')),isFalse);
    expect(linaDrivingModules.expand((m)=>m.items).length,9);
    final l=await Learning.load(),m=linaDrivingModules.first;
    await saveAcademyModule(l,m,List.filled(m.items.length,false));
    expect(academyWeaknesses(l).any((w)=>w.id==m.id),isTrue);
  });
  test('radio has one episode for every level with valid options',(){
    expect(linaRadioEpisodes.map((e)=>e.level).toList(),Learning.levels);
    for(final e in linaRadioEpisodes){
      expect(e.options.toSet().length,3);
      expect(e.correct,inInclusiveRange(0,2));
      expect(e.de,isNotEmpty);
    }
  });
  testWidgets('radio unlocks question after playback and saves answer',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!,e=linaRadioEpisodes.first;
    await tester.pumpWidget(MaterialApp(home:AcademyRadioPage(l:l,episode:e,playOverride:(_)async=>true)));
    await tester.pumpAndSettle();
    expect(find.text(e.question),findsNothing);
    final play=find.text('استمع إلى الحلقة');
    await tester.ensureVisible(play);await tester.pumpAndSettle();await tester.tap(play);await tester.pumpAndSettle();
    expect(find.text(e.question),findsOneWidget);
    final option=find.text(e.options[e.correct]);
    await tester.ensureVisible(option);await tester.pumpAndSettle();await tester.tap(option);await tester.pumpAndSettle();
    expect(academyLastAnswer(l,'radio',e.id),isTrue);
    expect(tester.takeException(),isNull);
  });
}
