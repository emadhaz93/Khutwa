import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/main.dart';
import 'package:studio/learning.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('weekly mission counts distinct completed lessons in the current week',()async{
    final l=await Learning.load();
    final now=DateTime(2026,12,29);
    l.days['2026-12-28']={'greetings','cafe'};
    l.days['2026-12-29']={'greetings','station'};
    l.days['2026-12-27']={'routine'};
    expect(weeklyLessons(l,now:now),3);
  });
  testWidgets('welcome honors the palette and allows choosing the other one',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    await l.prefs.setBool(nightPreference,true);
    await tester.pumpWidget(KhutwaApp(learning:l));
    await tester.pumpAndSettle();
    expect(find.byType(WelcomePage),findsOneWidget);
    // The opening screen must never show a standalone Continue label.
    expect(find.text('متابعة'),findsNothing);
    expect(find.text('ابدأ الآن'),findsOneWidget);
    expect(Theme.of(tester.element(find.byType(WelcomePage))).brightness,Brightness.dark);
    await tester.tap(find.byTooltip('الثيم النهاري'));await tester.pumpAndSettle();
    expect(l.prefs.getBool(nightPreference),isFalse);
    expect(Theme.of(tester.element(find.byType(WelcomePage))).brightness,Brightness.light);
    expect(find.text('متابعة'),findsNothing);
    final start=find.text('ابدأ الآن');
    await tester.ensureVisible(start);await tester.pumpAndSettle();
    await tester.tap(start);await tester.pumpAndSettle();
    expect(find.byType(PrismOnboarding),findsOneWidget);
    expect(find.text('متابعة'),findsNothing);
    expect(tester.takeException(),isNull);
  });
  testWidgets('glass shell stays readable and navigable at 320px with large text',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!..started=true;
    await l.prefs.setBool(nightPreference,false);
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
    expect(find.byType(WelcomePage),findsNothing);
    expect(find.byType(PrismOnboarding),findsNothing);
    expect(find.byType(NavigationDestination),findsNWidgets(4));
    expect(find.byType(WeekPulse),findsOneWidget);
    expect(tester.widget<Text>(find.descendant(of:find.byType(PrismRatio).first,matching:find.byType(Text))).textDirection,TextDirection.ltr);
    expect(find.byType(GlassLessonHero),findsOneWidget);
    expect(tester.widget<Scaffold>(find.byType(Scaffold).first).extendBody,isFalse);
    await tester.scrollUntilVisible(find.byType(DailyHumanPhrase),180,scrollable:find.byType(Scrollable).first);
    expect(find.byType(DailyHumanPhrase),findsOneWidget);
    expect(tester.takeException(),isNull);
    await tester.tap(find.text('تدرّب'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('مختبر النطق'),150,scrollable:find.byType(Scrollable).first);
    expect(find.text('مختبر النطق'),findsOneWidget);
    expect(find.byType(SkillTile),findsWidgets);
    expect(find.byType(PrismSkillArt),findsWidgets);
    await tester.scrollUntilVisible(find.text('الكتابة'),180,scrollable:find.byType(Scrollable).first);
    expect(find.text('الكتابة'),findsOneWidget);
    await tester.tap(find.text('ملفي'));await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('نشاطك التعليمي'),180);
    expect(find.text('وحدات لينا المجتازة'),findsOneWidget);
    await tester.scrollUntilVisible(find.text('الوضع الليلي للواجهة'),180,scrollable:find.byType(Scrollable).first);
    final themeSwitch=find.widgetWithText(SwitchListTile,'الوضع الليلي للواجهة');
    await tester.ensureVisible(themeSwitch);await tester.pumpAndSettle();
    expect(themeSwitch.hitTestable(),findsOneWidget);
    await tester.tap(themeSwitch);await tester.pumpAndSettle();
    expect(l.prefs.getBool(nightPreference),isTrue);
    final dock=find.byType(GlassDock);
    expect(Theme.of(tester.element(dock)).brightness,Brightness.dark);
    await tester.tap(find.text('الرئيسية'));await tester.pumpAndSettle();
    expect(find.byType(LinaAvatar),findsWidgets);
    expect(tester.takeException(),isNull);
  });
}
