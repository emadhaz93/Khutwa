import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';

class _FakeAudio implements PracticeAudio {
  int starts=0,plays=0;
  @override Future<bool> start()async{starts++;return true;}
  @override Future<bool> finish()async=>true;
  @override Future<void> play()async{plays++;}
  @override Future<void> erase()async{}
  @override Future<void> close()async{}
}
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('voice targets cover every band and keep stable sound IDs',(){
    for(final band in Learning.levels){
      final targets=linaVoiceTargets(band);
      expect(targets.length,18);
      expect(targets.map((t)=>t.id).toSet().length,18);
      expect(targets.where((t)=>!t.id.startsWith('sound:')).every((t)=>t.level==band),isTrue);
    }
  });
  test('self review persists and prioritizes difficult targets without changing course scores',()async{
    final l=await Learning.load();
    final t=linaVoiceTargets('A1').first;
    expect(linaVoiceReview(l,t),isNull);
    await saveLinaVoiceReview(l,t,true);
    final restored=await Learning.load();
    expect(linaVoiceQueue(restored,'B2').first.id,t.id);
    expect(linaVoiceReview(restored,t),isTrue);
    await saveLinaVoiceReview(restored,t,false);
    expect(linaVoiceQueue(restored,'A1').last.id,t.id);
    expect(restored.completed,isEmpty);
    expect(restored.attempted,0);
  });
  testWidgets('self review becomes available only after recording and replay',(tester)async{
    final audio=_FakeAudio();
    final values=<bool>[];
    await tester.pumpWidget(MaterialApp(home:VoiceReplayPage(
      model:'Tür',translation:'باب',audio:audio,onSelfReview:(value)async{values.add(value);})));
    await tester.pumpAndSettle();
    final rating=find.text('أحتاج إلى مزيد من التدريب');
    expect(rating,findsNothing);
    Future<void> tap(Finder f)async{
      if(f.evaluate().isEmpty)await tester.scrollUntilVisible(f,100,scrollable:find.byType(Scrollable).first);
      await Scrollable.ensureVisible(tester.element(f),alignment:.4);await tester.pumpAndSettle();
      expect(f.hitTestable(),findsOneWidget);
      await tester.tap(f);await tester.pumpAndSettle();
    }
    await tap(find.text('ابدأ التسجيل'));
    await tap(find.text('أوقف التسجيل'));
    expect(rating,findsNothing);
    await tap(find.text('استمع إلى تسجيلك'));
    expect(audio.plays,1);
    await tap(rating);
    expect(values,[true]);
    expect(find.text('حُفظ تقييمك الذاتي دون حفظ التسجيل.'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
  testWidgets('voice lab can show saved difficult targets even without human reference assets',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    final t=linaVoiceTargets('A1').first;
    await tester.runAsync(()=>saveLinaVoiceReview(l,t,true));
    await tester.pumpWidget(MaterialApp(home:LinaVoiceLab(l:l,loadBank:()async=>HumanVoiceBank([]))));
    await tester.pumpAndSettle();
    final filter=find.text('كلماتي وجملي الصعبة فقط');
    await Scrollable.ensureVisible(tester.element(filter),alignment:.4);await tester.pumpAndSettle();
    await tester.tap(filter);await tester.pumpAndSettle();
    final record=find.byKey(ValueKey('voice-lab:record:${t.id}'));
    if(record.evaluate().isEmpty)await tester.scrollUntilVisible(record,120,scrollable:find.byType(Scrollable).first);
    expect(record,findsOneWidget);
    expect(find.text('مرجع بصوت الجهاز'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
}
