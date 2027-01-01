import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('daily study respects plan length, persists progress, and separates dates and levels',()async{
    final l=await Learning.load(),d=DateTime(2026,12,30);
    for(final level in Learning.levels){
      l.level=level;
      final s=loadDailyStudy(l,d);
      expect(s.unit.level,level);
      expect(s.words,isNotEmpty);
      expect(s.words.length,lessThanOrEqualTo(3));
    }
    l.level='A1';l.dailyMinutes=10;
    final s=loadDailyStudy(l,d);
    expect(s.limit,4);
    await saveDailyStudy(l,d,DailyStudy(s.unit,s.limit,[false,true]));
    final restored=await Learning.load();
    final same=loadDailyStudy(restored,d);
    expect(same.unit.id,s.unit.id);
    expect(same.limit,4);
    expect(same.marks,[false,true]);
    expect(loadDailyStudy(restored,d.add(const Duration(days:1))).marks,isEmpty);
    restored.level='B1';expect(loadDailyStudy(restored,d).marks,isEmpty);
    expect(restored.attempted,0);
  });
  test('daily recall enrollment preserves schedule and avoids duplicate cards after lesson completion',()async{
    final l=await Learning.load(),d=DateTime(2027,1,1);
    final initial=loadDailyStudy(l,d);
    final session=DailyStudy(initial.unit,initial.limit,List.generate(initial.words.length,(i)=>i!=0));
    final words=dailyStudyCards(session);
    expect(words.length,session.words.length);
    expect(await enrollDailyStudyCards(l,session,now:d),words.length);
    expect(l.completed,isEmpty);
    expect(l.cardDate(words.first),Learning.date(d));
    expect(l.cardDate(words[1]),Learning.date(d.add(const Duration(days:1))));
    final before=l.cards.toString();
    expect(await enrollDailyStudyCards(l,session,now:d.add(const Duration(days:3))),0);
    expect(l.cards.toString(),before);
    final restored=await Learning.load();
    expect(restored.allWords.where((w)=>w.id==words.first.id).length,1);
    restored.completed[session.unit.id]=session.unit.steps.length;
    expect(restored.allWords.where((w)=>w.id==words.first.id).length,1);
    expect(restored.cardDate(words.first),Learning.date(d));
  });
  testWidgets('daily session resumes at next question after an answer',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!,d=DateTime(2026,12,30);
    final s=loadDailyStudy(l,d);
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:AcademyDailyStudyPage(l:l,date:d)));await tester.pumpAndSettle();
    final start=find.text('ابدأ استرجاع الكلمات');
    await tester.scrollUntilVisible(start,200,scrollable:find.byType(Scrollable).first);await tester.ensureVisible(start);await tester.pumpAndSettle();await tester.tap(start);await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField),s.words.first.de);await tester.pumpAndSettle();
    await tester.tap(find.text('تحقق من الإجابة'));await tester.pumpAndSettle();
    expect(loadDailyStudy(l,d).marks,[true]);
    await tester.pumpWidget(const SizedBox.shrink());await tester.pumpAndSettle();
    await tester.pumpWidget(MaterialApp(home:AcademyDailyStudyPage(l:l,date:d)));await tester.pumpAndSettle();
    expect(find.text('تابع الاسترجاع'),findsNothing);
    expect(find.text('استرجع من ذاكرتك'),findsOneWidget);
    expect(find.text(s.words[1].ar),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
}
