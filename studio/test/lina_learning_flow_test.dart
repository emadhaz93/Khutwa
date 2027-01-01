import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/main.dart';
import 'package:studio/learning.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  testWidgets('smart review saves a missed card and offers an optional bounded retry',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    l.replyCards['memory:a']=['Haus','منزل'];
    await tester.pumpWidget(MaterialApp(home:VocabularyPage(l:l,words:l.memoryBatch(limit:5),smart:true)));
    await tester.pumpAndSettle();
    Future<void> tap(String text)async{
      final target=find.text(text);
      await tester.ensureVisible(target);
      await tester.tap(target);await tester.pumpAndSettle();
    }
    await tap('لا أتذكر الكلمة');
    expect(find.text('Haus'),findsOneWidget);
    await tap('متابعة');
    expect(l.cards['memory:a']?['stage'],0);
    expect(find.text('العودة للمراجعة'),findsOneWidget);
    await tap('جرّب الكلمات الصعبة مرة أخرى');
    expect(find.byType(TextField),findsOneWidget);
    await tap('لا أتذكر الكلمة');await tap('متابعة');
    expect(find.text('جرّب الكلمات الصعبة مرة أخرى'),findsNothing);
    expect(tester.takeException(),isNull);
  });
  testWidgets('daily recall resumes at next word without repeating the introduction',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    final date=DateTime(2027,1,1),session=loadDailyStudy(l,date);
    expect(session.words.length,greaterThan(1));
    await saveDailyStudy(l,date,DailyStudy(session.unit,session.limit,[false]));
    await tester.pumpWidget(MaterialApp(home:AcademyDailyStudyPage(l:l,date:date)));
    await tester.pumpAndSettle();
    expect(find.text('استرجع من ذاكرتك'),findsOneWidget);
    expect(find.text(session.words[1].ar),findsOneWidget);
    expect(find.text('كلمات الجلسة'),findsNothing);
    final skip=find.text('لا أتذكر، أرني الإجابة');
    await tester.ensureVisible(skip);await tester.tap(skip);await tester.pumpAndSettle();
    expect(loadDailyStudy(l,date).marks,[false,false]);
    expect(tester.takeException(),isNull);
  });
}
