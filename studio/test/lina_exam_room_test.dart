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
