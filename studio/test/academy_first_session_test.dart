import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('suggests first unfinished foundation topic and never restarts a completed path',()async{
    final l=await Learning.load();
    expect(nextFoundationTopic(l)?.id,foundationTopics.first.id);
    await l.prefs.setBool(foundationKey(foundationTopics.first),true);
    expect(nextFoundationTopic(l)?.id,foundationTopics[1].id);
    for(final topic in foundationTopics){await l.prefs.setBool(foundationKey(topic),true);}
    expect(nextFoundationTopic(await Learning.load()),isNull);
    expect(l.completed,isEmpty);
  });
  testWidgets('beginner home offers optional foundation and hub suggests next unfinished topic',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    l.started=true;
    tester.view.physicalSize=const Size(390,844);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(KhutwaApp(learning:l));await tester.pumpAndSettle();
    final link=find.text('جديد على الألمانية؟');
    if(link.evaluate().isEmpty)await tester.scrollUntilVisible(link,120,scrollable:find.byType(Scrollable).first);
    await tester.ensureVisible(link);await tester.pumpAndSettle();
    await tester.tap(link);await tester.pumpAndSettle();
    expect(find.text('ابدأ الموضوع التالي'),findsOneWidget);
    await tester.tap(find.text('ابدأ الموضوع التالي'));await tester.pumpAndSettle();
    expect(find.byType(FoundationTopicPage),findsOneWidget);
    expect(tester.widget<FoundationTopicPage>(find.byType(FoundationTopicPage)).topic.id,foundationTopics.first.id);
    expect(tester.takeException(),isNull);
  });
}
