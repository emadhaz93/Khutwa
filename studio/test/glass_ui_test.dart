import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/main.dart';
import 'package:studio/learning.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  testWidgets('glass shell stays readable and navigable at 320px with large text',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!..started=true;
    tester.view.physicalSize=const Size(320,640);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:MediaQuery(
      data:const MediaQueryData(size:Size(320,640),textScaler:TextScaler.linear(1.3),
        highContrast:true,disableAnimations:true),
      child:Directionality(textDirection:TextDirection.rtl,child:Shell(learning:l)),
    )));
    await tester.pumpAndSettle();
    expect(find.byType(GlassBackdrop),findsOneWidget);
    expect(find.byType(GlassDock),findsOneWidget);
    expect(find.byType(NavigationDestination),findsNWidgets(4));
    expect(find.byType(GlassLessonHero),findsOneWidget);
    expect(tester.widget<Scaffold>(find.byType(Scaffold).first).extendBody,isFalse);
    expect(find.byType(DailyHumanPhrase),findsOneWidget);
    expect(tester.takeException(),isNull);
    await tester.tap(find.text('تدرّب'));
    await tester.pumpAndSettle();
    expect(find.text('مختبر النطق'),findsOneWidget);
    expect(find.text('المحادثات'),findsOneWidget);
    expect(find.byType(SkillTile),findsNWidgets(6));
    await tester.tap(find.text('ملفي'));await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('نشاطك التعليمي'),180);
    expect(find.text('وحدات لينا المجتازة'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
}
