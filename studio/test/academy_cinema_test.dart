import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('cinema training is grounded in the matching recorded session',()async{
    final videos=await IllustratedVideoLesson.load();
    final sessions=await const ListeningLibrary().load();
    final scenes=buildCinemaScenes(videos,sessions);
    expect(scenes,isNotEmpty);
    final ids=<String>{};
    for(final s in scenes){
      expect(s.questions.length,isPositive);
      final source=HumanVoiceBank([sessions[s.video.sourceIndex]]);
      for(final q in s.questions){
        expect(ids.add(q.id),isTrue);
        expect(source.questions.any((r)=>r.clip.file==q.clip.file&&r.clip.de==q.clip.de&&r.clip.ar==q.clip.ar),isTrue);
        expect(q.accepts(q.model),isTrue);
        expect(q.accepts(''),isFalse);
        if(!q.written)expect(q.options.where(q.accepts).length,1);
      }
    }
    final l=await Learning.load(),s=scenes.first;
    await saveAcademyAnswer(l,'cinema',s.questions.first.id,true);
    expect(cinemaCorrect(await Learning.load(),s),1);
    expect(l.attempted,0);
  });
  testWidgets('cinema answers are gated by playback and persist',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    final scenes=(await tester.runAsync(loadCinemaScenes))!;
    final s=scenes.first,q=s.questions.first;
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:AcademyCinemaPractice(l:l,scene:s,playOverride:(_)async=>true)));
    await tester.pumpAndSettle();
    expect(tester.widget<OutlinedButton>(find.widgetWithText(OutlinedButton,q.model)).onPressed,isNull);
    await tester.tap(find.text('استمع إلى العبارة'));await tester.pumpAndSettle();
    await tester.ensureVisible(find.widgetWithText(OutlinedButton,q.model));await tester.tap(find.widgetWithText(OutlinedButton,q.model));await tester.pumpAndSettle();
    await tester.tap(find.text('تحقق من الإجابة'));await tester.pumpAndSettle();
    expect(academyLastAnswer(l,'cinema',q.id),isTrue);
    expect(find.text('أحسنت!'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
}
