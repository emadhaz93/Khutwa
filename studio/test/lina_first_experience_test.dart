import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  test('three real-life conversation previews contain unique correct answers',(){
    expect(firstConversationScenes.length,3);
    for(final scene in firstConversationScenes){
      expect(scene.turns.length,3);
      for(final t in scene.turns){
        expect(t.options.toSet().length,3);
        expect(t.options.where((o)=>o==t.answer).length,1);
      }
    }
  });
  testWidgets('first launch offers practice before setup and completes a conversation',(tester)async{
    SharedPreferences.setMockInitialValues({});
    final l=(await tester.runAsync(()=>Learning.load()))!;
    tester.view.physicalSize=const Size(390,844);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(KhutwaApp(learning:l));
    await tester.pumpAndSettle();
    Future<void> tap(Finder f)async{
      if(f.evaluate().isEmpty)await tester.scrollUntilVisible(f,120,scrollable:find.byType(Scrollable).first);
      await tester.ensureVisible(f);await tester.pumpAndSettle();await tester.tap(f);await tester.pumpAndSettle();
    }
    await tap(find.text('جرّب أول محادثة الآن'));
    await tap(find.text('ابدأ الموقف').first);
    final scene=firstConversationScenes.first;
    for(int i=0;i<scene.turns.length;i++){
      final t=scene.turns[i];
      if(i==0){
        await tap(find.text(t.options.firstWhere((o)=>o!=t.answer)));
        expect(find.text('جرّب مرة أخرى'),findsOneWidget);
      }
      await tap(find.text(t.answer));
      expect(find.text('أحسنت!'),findsOneWidget);
      await tap(find.text(i==scene.turns.length-1?'أنهِ المحادثة':'تابع المحادثة'));
    }
    expect(find.text('أنهيت محادثتك الأولى!'),findsOneWidget);
    expect(l.started,isFalse);
    expect(l.attempted,0);
    await tap(find.text('خصص رحلتك التعليمية'));
    expect(find.text('اختر لغتك · Choose your language'),findsOneWidget);
    await tap(find.text('التالي'));
    expect(find.text('من أين نبدأ؟'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
}
