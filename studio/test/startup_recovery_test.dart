import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/main.dart';
import 'package:studio/learning.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  testWidgets('startup recovery retries a failed read without deleting saved progress',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!..started=true;
    l.name='Test learner';
    await l.save();
    final before=l.prefs.getString('studio.learning.v1');
    expect(before,isNotNull);
    var calls=0;
    await tester.pumpWidget(LinaStartupRecovery(loadLearning:()async{
      calls++;
      if(calls==1)throw StateError('temporary load failure');
      return l;
    }));
    await tester.pumpAndSettle();
    expect(find.text('تعذّر تحميل التطبيق'),findsOneWidget);
    await tester.tap(find.text('أعد المحاولة'));await tester.pumpAndSettle();
    expect(calls,1);
    expect(find.text('أعد المحاولة'),findsOneWidget);
    expect(l.prefs.getString('studio.learning.v1'),before);
    await tester.tap(find.text('أعد المحاولة'));await tester.pump();
    await tester.pump(const Duration(milliseconds:50));
    expect(calls,2);
    expect(find.byType(KhutwaApp),findsOneWidget);
    expect(l.prefs.getString('studio.learning.v1'),before);
    await tester.pumpWidget(const SizedBox.shrink());await tester.pumpAndSettle();
    expect(tester.takeException(),isNull);
  });
}
