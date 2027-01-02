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
  test('daily journey measures three real activities and resets by date',()async{
    final l=await Learning.load(),now=DateTime(2026,12,31);
    expect(linaDailyRoute(l,now).completed,0);
    l.days['2026-12-31']={'greetings'};
    expect(linaDailyRoute(l,now).completed,1);
    final session=loadDailyStudy(l,now);
    await saveDailyStudy(l,now,DailyStudy(session.unit,session.limit,List<bool>.filled(session.words.length,true)));
    expect(linaDailyRoute(l,now).completed,2);
    l.challenges[l.challengeKey(now)]=3;
    final route=linaDailyRoute(l,now);
    expect(route.completed,3);
    expect(route.challengeScore,3);
    expect(linaDailyRoute(l,DateTime(2027,1,1)).completed,0);
  });
  testWidgets('welcome honors the palette and allows choosing the other one',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    await l.prefs.setBool(nightPreference,true);
    await tester.pumpWidget(KhutwaApp(learning:l));
    await tester.pumpAndSettle();
    expect(find.byType(WelcomePage),findsOneWidget);
    expect(linaWelcomeGreetings.toSet().length,linaWelcomeGreetings.length);
    expect(linaWelcomeGreetings.length,greaterThanOrEqualTo(25));
    expect(find.text('Willkommen · Welcome'),findsOneWidget);
    expect(Theme.of(tester.element(find.byType(WelcomePage))).brightness,Brightness.dark);
    await tester.tap(find.byTooltip('الثيم النهاري'));await tester.pumpAndSettle();
    expect(l.prefs.getBool(nightPreference),isFalse);
    expect(Theme.of(tester.element(find.byType(WelcomePage))).brightness,Brightness.light);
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
    expect(find.byType(NavigationDestination),findsNWidgets(4));
    expect(find.byType(GlassLessonHero),findsOneWidget);
    // A lazy ListView has no matching element until it scrolls into range.
    // Do not use .first on an empty finder during scrollUntilVisible.
    await tester.scrollUntilVisible(find.byType(PrismRatio),120,scrollable:find.byType(Scrollable).first);
    expect(tester.widget<Text>(find.descendant(of:find.byType(PrismRatio).first,matching:find.byType(Text))).textDirection,TextDirection.ltr);
    await tester.scrollUntilVisible(find.byType(WeekPulse),120,scrollable:find.byType(Scrollable).first);
    expect(find.byType(WeekPulse),findsOneWidget);
    expect(tester.widget<Scaffold>(find.byType(Scaffold).first).extendBody,isFalse);
    final smartPlan=find.byType(LinaSmartHomeCard);
    if(smartPlan.evaluate().isEmpty)await tester.scrollUntilVisible(smartPlan,-150,scrollable:find.byType(Scrollable).first);
    await tester.ensureVisible(smartPlan);await tester.pumpAndSettle();
    expect(smartPlan,findsOneWidget);
    expect(find.descendant(of:smartPlan,matching:find.text('خطة اليوم')),findsOneWidget);
    await tester.scrollUntilVisible(find.byType(DailyHumanPhrase),180,scrollable:find.byType(Scrollable).first);
    expect(find.byType(DailyHumanPhrase),findsOneWidget);
    expect(tester.takeException(),isNull);
    await tester.tap(find.text('تدرّب'));
    await tester.pumpAndSettle();
    expect(find.text('مهارات اللغة'),findsOneWidget);
    expect(find.text('مختبر النطق'),findsNothing);
    await tester.tap(find.text('مهارات اللغة'));await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('مختبر النطق'),150,scrollable:find.byType(Scrollable).first);
    expect(find.text('مختبر النطق'),findsOneWidget);
    expect(find.byType(SkillTile),findsWidgets);
    expect(find.byType(PrismSkillArt),findsWidgets);
    await tester.scrollUntilVisible(find.text('الكتابة'),180,scrollable:find.byType(Scrollable).first);
    expect(find.text('الكتابة'),findsOneWidget);
    await tester.binding.handlePopRoute();await tester.pumpAndSettle();
    expect(find.text('مهارات اللغة'),findsOneWidget);
    await tester.scrollUntilVisible(find.text('مكتبة وأدوات'),150,scrollable:find.byType(Scrollable).first);
    await Scrollable.ensureVisible(tester.element(find.text('مكتبة وأدوات')),alignment:.5);
    await tester.pumpAndSettle();
    expect(find.text('مكتبة وأدوات').hitTestable(),findsOneWidget);
    await tester.tap(find.text('مكتبة وأدوات'));await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Lina Camera'),150,scrollable:find.byType(Scrollable).first);
    expect(find.text('Lina Camera'),findsOneWidget);
    await tester.tap(find.text('ملفي'));await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('النشاط والتقدّم'),180);
    await Scrollable.ensureVisible(tester.element(find.text('النشاط والتقدّم')),alignment:.25);
    await tester.pumpAndSettle();
    await tester.tap(find.text('النشاط والتقدّم'));await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('وحدات لينا المجتازة'),120,scrollable:find.byType(Scrollable).first);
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
  testWidgets('error notebook inherits night palette and search uses a dark surface',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!..started=true;
    l.record(l.next,0,false);
    await l.prefs.setBool(nightPreference,true);
    tester.view.physicalSize=const Size(390,844);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(KhutwaApp(learning:l));await tester.pumpAndSettle();
    await tester.tap(find.text('المراجعة'));await tester.pumpAndSettle();
    final notebook=find.text('دفتر أخطائي');
    if(notebook.evaluate().isEmpty)await tester.scrollUntilVisible(notebook,120,scrollable:find.byType(Scrollable).first);
    await tester.ensureVisible(notebook);await tester.pumpAndSettle();
    await tester.tap(notebook);await tester.pumpAndSettle();
    expect(find.byType(ErrorNotebook),findsOneWidget);
    final field=find.byType(TextField);
    final theme=Theme.of(tester.element(field));
    expect(theme.brightness,Brightness.dark);
    expect(tester.widget<TextField>(field).decoration!.fillColor,theme.colorScheme.surfaceContainerHigh);
    await tester.enterText(field,'xyz-no-match');await tester.pumpAndSettle();
    expect(find.text('لا توجد أسئلة مطابقة'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
  testWidgets('Arabic search, pinning and shortcut navigation persist across a remount',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!..started=true;
    tester.view.physicalSize=const Size(360,740);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Future<void> tap(String label)async{
      await tester.tap(find.text(label));await tester.pumpAndSettle();
    }
    Future<void> start()async{
      await tester.pumpWidget(KhutwaApp(learning:l));await tester.pumpAndSettle();
      await tap('تدرّب');
    }
    await start();
    await tap('بحث');
    await tester.enterText(find.byType(TextField),'كاميرا');
    await tester.pumpAndSettle();
    expect(find.text('Lina Camera'),findsOneWidget);
    await tester.enterText(find.byType(TextField),'مُحادثَة');
    tester.testTextInput.hide();await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('تثبيت اختصار').first);await tester.pumpAndSettle();
    expect(l.prefs.getStringList('lina.training.shortcuts.v1'),['talk']);
    await tester.binding.handlePopRoute();await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());await tester.pumpAndSettle();
    await start();
    expect(find.text('اختصاراتي'),findsOneWidget);
    await tap('المحادثات');
    expect(find.text('محادثات بالكتابة'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
}
