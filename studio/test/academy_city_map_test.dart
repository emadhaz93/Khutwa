import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/main.dart';
import 'package:studio/learning.dart';
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('all activities are accessible from six districts',()async{
    final l=await Learning.load(),all=linaCityActivities(l);
    final indexes=linaDistricts.expand((d)=>d.activities).toList()..sort();
    expect(indexes,List.generate(all.length,(i)=>i));
    expect(linaDistricts.length,6);
  });
  test('avatar follows the streets and reaches the destination',(){
    const a=Offset(90,115),b=Offset(270,371);
    expect(linaCityWalk(a,b,0),a);
    expect(linaCityWalk(a,b,1),b);
    expect(linaCityWalk(a,b,.5).dx,180);
  });
  test('delivery route requires the correct district in order and earns the stamp once',()async{
    final l=await Learning.load();
    expect(linaDeliveryAt(l),0);
    expect(await linaDeliver(l,0,'work'),isFalse);
    for(final e in linaCityDeliveries.indexed){
      expect(linaDistricts.any((d)=>d.id==e.$2.district),isTrue);
      expect(await linaDeliver(l,e.$1,e.$2.district),isTrue);
    }
    final restored=await Learning.load();
    expect(linaDeliveryAt(restored),linaCityDeliveries.length);
    expect(await linaDeliver(restored,0,'home'),isFalse);
    expect(linaPassportStamps(restored).firstWhere((s)=>s.title=='مستكشف المدينة').done,isTrue);
  });
  testWidgets('outfit selection persists and map theme can change',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    await tester.pumpWidget(MaterialApp(home:AcademyGameCity(l:l)));await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('شخصيتي'));await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('city-outfit:2')));await tester.pumpAndSettle();
    expect(linaCityOutfit(l),2);
    await tester.tap(find.byTooltip('خريطة ليلية'));await tester.pumpAndSettle();
    expect(l.prefs.getBool(linaCityNightKey),isTrue);
    expect(find.byTooltip('خريطة نهارية'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
  testWidgets('focus shortcut opens settings without scrolling through activities',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    await tester.pumpWidget(MaterialApp(home:AcademyGameCity(l:l)));await tester.pumpAndSettle();
    const channel=MethodChannel('khutwa/focus');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel,(_)async=>false);
    addTearDown(()=>TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel,null));
    final shortcut=find.byKey(const ValueKey('city-focus-shortcut'));
    expect(shortcut,findsOneWidget);
    await tester.tap(shortcut);await tester.pumpAndSettle();
    expect(find.byType(AcademyFocusSettings),findsOneWidget);
  });
  testWidgets('mail clue, translation and delivery are in one reachable card',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:AcademyGameCity(l:l)));await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('city-district:home')));await tester.pumpAndSettle();
    Future<void> showAndTap(String label)async{
      final f=find.text(label);
      if(f.evaluate().isEmpty)await tester.scrollUntilVisible(f,100,scrollable:find.byType(Scrollable).first);
      await tester.ensureVisible(f);await tester.pumpAndSettle();
      await tester.tap(f);await tester.pumpAndSettle();
    }
    await showAndTap('ابدأ جولة البريد');
    final clue=find.text('Hole den Brief zu Hause ab.');
    expect(clue,findsOneWidget);
    await showAndTap('أحتاج ترجمة');
    expect(find.text('استلم الرسالة من المنزل.'),findsOneWidget);
    await showAndTap('نفّذ المهمة هنا');
    expect(linaDeliveryAt(l),1);
    expect(find.text('Bring den Brief zur Akademie.'),findsOneWidget);
    expect(find.text('Hier ist dein Brief!'),findsOneWidget);
    Future<void> choose(String destination)async{
      final menu=find.byKey(const ValueKey('city-mail-destination'));
      await tester.ensureVisible(menu);await tester.pumpAndSettle();
      await tester.tap(menu);await tester.pumpAndSettle();
      expect(find.text('وجهات المدينة'),findsOneWidget);
      final choice=find.descendant(of:find.byType(SimpleDialogOption),matching:find.text(destination));
      expect(choice,findsOneWidget);
      await tester.tap(choice);await tester.pump();
      await tester.pump(const Duration(seconds:1));await tester.pumpAndSettle();
      await showAndTap('نفّذ المهمة هنا');
    }
    await choose('Spielpark');
    expect(linaDeliveryAt(l),1);
    expect(find.textContaining('هذا ليس المكان المطلوب'),findsOneWidget);
    await choose('Akademie');
    expect(linaDeliveryAt(l),2);
    expect(find.text('Danke! Hier ist der nächste Hinweis.'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
  testWidgets('tap building and enter existing home activity',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:AcademyGameCity(l:l)));await tester.pumpAndSettle();
    expect(find.text('Meine Stadt'),findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('city-district:home')));await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('وصلت إلى المنزل'),140,scrollable:find.byType(Scrollable).first);await tester.pumpAndSettle();
    expect(find.text('وصلت إلى المنزل'),findsOneWidget);
    final mission=find.text('ابدأ جولة البريد');
    if(mission.evaluate().isEmpty)await tester.scrollUntilVisible(mission,100,scrollable:find.byType(Scrollable).first);
    await tester.ensureVisible(mission);await tester.pumpAndSettle();
    expect(mission,findsOneWidget);
    final home=find.text('Lina Home');
    await tester.scrollUntilVisible(home,160,scrollable:find.byType(Scrollable).first);await tester.pumpAndSettle();await tester.tap(home);await tester.pumpAndSettle();
    expect(find.text('منزلك في مدينة لينا'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
}
