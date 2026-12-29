import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  testWidgets('speech disclosure requires a positive choice and supports cancellation',(tester)async{
    bool? agreed;
    await tester.pumpWidget(MaterialApp(home:Scaffold(body:Builder(builder:(context)=>TextButton(
      onPressed:()async{agreed=await academyConfirmSpeech(context);},child:const Text('open'))))));
    await tester.tap(find.text('open'));await tester.pumpAndSettle();
    expect(find.text('قبل استخدام الميكروفون'),findsOneWidget);
    expect(find.textContaining('عبر الإنترنت'),findsOneWidget);
    await tester.tap(find.text('ليس الآن'));await tester.pumpAndSettle();
    expect(agreed,isFalse);
    await tester.tap(find.text('open'));await tester.pumpAndSettle();
    await tester.tap(find.text('متابعة إلى إذن الميكروفون'));await tester.pumpAndSettle();
    expect(agreed,isTrue);
    expect(tester.takeException(),isNull);
  });
  testWidgets('privacy notice explains speech service and local data deletion',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    await tester.pumpWidget(MaterialApp(home:AcademyPrivacyPage(l:l)));
    await tester.pumpAndSettle();
    expect(find.text('الخصوصية وبياناتك'),findsOneWidget);
    final service=find.text('تحويل الكلام إلى نص');
    if(service.evaluate().isEmpty)await tester.scrollUntilVisible(service,160,scrollable:find.byType(Scrollable).first);
    expect(service,findsOneWidget);
    final deletion=find.text('التحكم في البيانات');
    if(deletion.evaluate().isEmpty)await tester.scrollUntilVisible(deletion,160,scrollable:find.byType(Scrollable).first);
    expect(deletion,findsOneWidget);
    expect(l.completed,isEmpty);
    expect(tester.takeException(),isNull);
  });
}
