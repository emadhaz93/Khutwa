import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/main.dart';
import 'package:studio/learning.dart';
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('six original mini forms have separate valid objective and productive tasks',(){
    expect(linaExamForms.map((f)=>f.band),Learning.levels);
    for(final f in linaExamForms){
      expect(f.reading.length,3);expect(f.listening.length,2);
      expect(f.audio,isNotEmpty);expect(f.writing,isNotEmpty);expect(f.speaking,isNotEmpty);
      for(final item in f.objective)expect(item.options.where(item.accepts).length,1);
      expect(linaExamScore(f,[...f.objective.map((i)=>i.model),'','']),(reading:3,listening:2));
      expect(linaExamScore(f,List.filled(f.count,'')),(reading:0,listening:0));
    }
    final t=DateTime(2027,1,1);
    expect(linaExamSeconds(t.add(const Duration(seconds:5)),t),5);
    expect(linaExamSeconds(t,t.add(const Duration(seconds:1))),0);
  });
  test('result stores scores and submission flags, not written answer text',()async{
    final l=await Learning.load(),f=linaExamForms.first;
    await saveLinaExamResult(l,f,[...f.objective.map((i)=>i.model),'private practice text',''],spoke:true,expired:false);
    final saved=l.prefs.getString(linaExamResultKey(f))!;
    expect(saved,contains('"reading":3'));
    expect(saved,contains('"speakingSelfReported":true'));
    expect(saved,isNot(contains('private practice text')));
    expect(l.completed,isEmpty);
  });
  test('each band has two independent mini forms with valid answers',(){
    for(final band in Learning.levels){
      final forms=linaExamFormsFor(band);
      expect(forms.map((f)=>f.variant),['a','b']);
      expect(forms.map(linaExamResultKey).toSet().length,2);
      expect(forms[0].audio,isNot(forms[1].audio));
      for(final f in forms){
        expect(f.reading.length,3);expect(f.listening.length,2);
        for(final item in f.objective)expect(item.options.where(item.accepts).length,1);
        expect(linaExamScore(f,[...f.objective.map((i)=>i.model),'','']),(reading:3,listening:2));
      }
    }
  });
  test('history remains bounded and private, preserves legacy and isolates variants',()async{
    final l=await Learning.load(),forms=linaExamFormsFor('A1'),a=forms.first,b=forms.last;
    await l.prefs.setString(linaExamResultKey(a),'{"reading":2,"listening":1,"writingSubmitted":true,"speakingSelfReported":false,"expired":false,"date":"2027-01-02"}');
    expect(linaExamHistory(l,a).single.reading,2);
    expect(linaExamHistory(l,b),isEmpty);
    final responses=[...b.objective.map((i)=>i.model),'private practice text',''];
    responses[0]='';responses[1]='wrong answer';
    await saveLinaExamResult(l,b,responses,spoke:false,expired:true);
    final entry=linaExamHistory(l,b).single;
    expect(entry.reading,1);expect(entry.listening,2);
    expect(entry.missed,[0,1]);expect(entry.unanswered,[0]);expect(entry.expired,isTrue);
    for(int i=0;i<11;i++){
      await saveLinaExamResult(l,b,responses,spoke:true,expired:false);
    }
    final restored=await Learning.load();
    expect(linaExamHistory(restored,b).length,10);
    expect(linaExamHistory(restored,b).first.spoken,isTrue);
    expect(linaExamHistory(restored,a).length,1);
    final raw=restored.prefs.getString(linaExamResultKey(b))!;
    expect(raw,isNot(contains('private practice text')));
    expect(raw,isNot(contains('wrong answer')));
    expect(restored.completed,isEmpty);
  });
  testWidgets('exam hub selects alternate form and opens saved history',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    final b=linaExamFormsFor(l.level).last;
    await tester.runAsync(()=>saveLinaExamResult(l,b,List.filled(b.count,''),spoke:false,expired:false));
    await tester.pumpWidget(MaterialApp(home:LinaExamHub(l:l)));
    await tester.pumpAndSettle();
    final variant=find.byKey(const ValueKey('exam-variant:b'));
    await Scrollable.ensureVisible(tester.element(variant),alignment:.4);await tester.pumpAndSettle();
    await tester.tap(variant);await tester.pumpAndSettle();
    final history=find.byKey(const ValueKey('exam-history'));
    if(history.evaluate().isEmpty)await tester.scrollUntilVisible(history,100,scrollable:find.byType(Scrollable).first);
    await Scrollable.ensureVisible(tester.element(history),alignment:.4);await tester.pumpAndSettle();
    await tester.tap(history);await tester.pumpAndSettle();
    expect(find.byType(LinaExamHistoryPage),findsOneWidget);
    expect(find.text('Lesen: 0 / 3'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
  testWidgets('exam allows skipping and hides corrections until submission',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    await tester.pumpWidget(MaterialApp(home:LinaExamRoom(l:l,form:linaExamForms.first)));
    await tester.pump();
    expect(find.text('تم تسليم الامتحان'),findsNothing);
    final submit=find.text('تسليم الامتحان');
    await tester.ensureVisible(submit);await tester.tap(submit);await tester.pumpAndSettle();
    await tester.tap(find.text('سلّم الآن'));await tester.pumpAndSettle();
    expect(find.text('تم تسليم الامتحان'),findsOneWidget);
    expect(find.text('Lesen: 0 / 3'),findsOneWidget);
    expect(l.prefs.getString(linaExamResultKey(linaExamForms.first)),contains('"reading":0'));
    expect(tester.takeException(),isNull);
  });
}
