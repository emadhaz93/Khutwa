import 'dart:io';
import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/story_content.dart';
import 'package:studio/main.dart';

Future<void> capture(WidgetTester tester,GlobalKey key,String name)async{
  await tester.runAsync(()async{
    final context=tester.element(find.byType(Scaffold).first);
    await precacheImage(MemoryImage(logoBytes),context);
    await precacheImage(MemoryImage(berlinBytes),context);
    await precacheImage(MemoryImage(cafeBytes),context);
    for(final widget in tester.widgetList<Image>(find.byType(Image))){
      await precacheImage(widget.image,context);
    }
  });
  await tester.pumpAndSettle();
  final boundary=key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(()async{
    final image=await boundary.toImage(pixelRatio:2);
    final png=await image.toByteData(format:ui.ImageByteFormat.png);
    final dir=Directory('evidence');await dir.create(recursive:true);
    await File('evidence/$name.png').writeAsBytes(png!.buffer.asUint8List());
    image.dispose();
  });
}
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final font=FontLoader('NotoSansArabic');
    font.addFont(rootBundle.load('assets/fonts/NotoSansArabic-Regular.ttf'));
    font.addFont(rootBundle.load('assets/fonts/NotoSansArabic-Bold.ttf'));
    await font.load();
    final latin=FontLoader('NotoSans');
    latin.addFont(rootBundle.load('assets/fonts/NotoSans-Regular.ttf'));
    latin.addFont(rootBundle.load('assets/fonts/NotoSans-Bold.ttf'));
    await latin.load();
    final material=FontLoader('MaterialIcons');
    material.addFont(File('assets/fonts/MaterialIcons-Regular.otf').readAsBytes().then(ByteData.sublistView));
    await material.load();
  });
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('all source-backed units, all levels, mastery and review scheduling',()async{
    final l=await Learning.load();
    expect(l.units.length,181);
    final grammar=l.units.where((u)=>u.id.startsWith('studio-grammar-')).toList();
    expect(grammar.length,42);expect(grammar.fold<int>(0,(n,u)=>n+u.steps.length),252);
    expect(grammar.fold<int>(0,(n,u)=>n+u.pairs.length),168);
    expect(grammar.fold<int>(0,(n,u)=>n+u.words.length),168);
    expect(l.units.map((u)=>u.id).toSet().length,181);
    for(final level in Learning.levels){expect(grammar.where((u)=>u.level==level).length,7);}
    for(final u in grammar){expect(u.grammar.length,greaterThan(100));for(final q in u.steps){if(q.kind!='write'){expect(q.options.where((o)=>o==q.answer).length,1);}}}
    expect(l.units.fold<int>(0,(n,u)=>n+u.steps.length),957);
    for(final level in Learning.levels){expect(l.forLevel(level),isNotEmpty);}
    for(final u in l.units){
      expect(u.steps,isNotEmpty);
      for(final q in u.steps){expect(q.accepts(q.answer),isTrue);expect(q.accepts('not an answer'),isFalse);}
    }
    final u=l.next,d=DateTime(2026,12,9);
    expect(l.finish(u,3,now:d),isFalse);
    l.record(u,0,false,now:d);expect(l.due(d).length,1);
    l.record(u,0,true,now:d);expect(l.due(d),isEmpty);expect(l.due(DateTime(2026,12,10)).length,1);
    expect(l.finish(u,4,now:d),isTrue);
    l.name='Test';l.started=true;await l.save();
    final restored=await Learning.load();
    expect(restored.name,'Test');expect(restored.completed[u.id],4);expect(restored.attempted,2);expect(restored.correct,1);expect(restored.next.id,isNot(u.id));
    expect(restored.wordsDue(d).length,u.words.length);
    final word=restored.wordsDue(d).first;
    restored.rate(word,true,now:d);
    expect(restored.wordsDue(d).any((w)=>w.id==word.id),isFalse);
    expect(restored.wordsDue(DateTime(2026,12,10)).any((w)=>w.id==word.id),isTrue);
    restored.finishConversation('intro',2);restored.finishConversation('intro',1);
    await restored.save();
    final again=await Learning.load();
    expect(again.conversations['intro'],2);
    expect(again.cards[word.id]?['stage'],1);
    expect(again.completed.length,1);
    again.drafts[u.id]={'at':0,'score':0,'checked':true,'order':[],'journal':[{'answer':'wrong','expected':u.steps[0].answer,'why':u.steps[0].why,'right':'no'}]};
    await again.save();
    final resumed=await Learning.load();
    expect(resumed.draft(u)?['checked'],true);
    expect(resumed.draft(u)?['at'],0);
    expect(resumed.draft(u)?['score'],0);
    resumed.drafts[u.id]!['score']=1;
    expect(resumed.draft(u),isNull);
    final listening=await const ListeningLibrary().load();
    expect(listening.length,6);
    for(final s in listening){
      expect((await rootBundle.load('assets/'+s.audio)).lengthInBytes,greaterThan(1000));
      for(final p in s.pairs){if(p['audio'] is String){expect((await rootBundle.load('assets/'+(p['audio'] as String))).lengthInBytes,greaterThan(1000));}}
    }

    final items=resumed.dailyChallenge(d);
    expect(items.length,5);expect(items.map((r)=>r.key).toSet().length,5);
    expect(items.every((r)=>resumed.byId(r.unit)!.level==resumed.level),isTrue);
    expect(resumed.finishChallenge(resumed.challengeKey(d),3),isTrue);
    expect(resumed.finishChallenge(resumed.challengeKey(d),5),isFalse);
    resumed.favorites.add('first:0');await resumed.save();
    final latest=await Learning.load();
    expect(latest.challenges[resumed.challengeKey(d)],3);
    expect(latest.favorites,contains('first:0'));
    expect(latest.completed.length,1);
    expect(phraseGroups.fold<int>(0,(n,g)=>n+g.phrases.length),48);
    expect(scenarios.length,18);
    expect(scenarios.map((v)=>v.id).toSet().length,18);
    expect(extraScenarios.fold<int>(0,(n,v)=>n+v.turns.length),40);
    for(final level in Learning.levels){expect(scenarios.any((v)=>v.level==level),isTrue);}
    for(final scene in scenarios){for(final turn in scene.turns){expect(turn.correct,inInclusiveRange(0,turn.options.length-1));expect(turn.options.toSet().length,turn.options.length);}}
    for(final scene in scenarios){expect(scene.turns.length,extraScenarios.any((s)=>s.id==scene.id)?4:3);for(final turn in scene.turns){expect(turn.correct,inInclusiveRange(0,turn.options.length-1));}}

  });
  testWidgets('quick start uses a single setup screen and persists chosen level',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    final shot=GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key:shot,child:KhutwaApp(learning:l)));await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('ابدأ الآن'),140);await tester.tap(find.text('ابدأ الآن'));await tester.pumpAndSettle();
    expect(find.byType(QuickStartPage),findsOneWidget);await capture(tester,shot,'39-quick-start');
    await tester.tap(find.widgetWithText(ChoiceChip,'A2'));await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ابدأ درسك الأول'));await tester.tap(find.text('ابدأ درسك الأول'));await tester.pumpAndSettle();
    expect(l.started,isTrue);expect(l.level,'A2');expect(l.minutes,5);expect(find.byType(BriefPage),findsOneWidget);
    await tester.tap(find.byType(BackButton));await tester.pumpAndSettle();expect(find.byKey(const ValueKey('v1-start-lesson')),findsOneWidget);
    expect(tester.takeException(),isNull);
  });

  testWidgets('first-run setup, path, a real answer and due review', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    tester.view.physicalSize=const Size(390,844);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    final shot=GlobalKey();await tester.pumpWidget(RepaintBoundary(key:shot,child:KhutwaApp(learning:l)));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(find.byType(WelcomePage),findsOneWidget);await capture(tester,shot,'01-welcome');
    await tester.scrollUntilVisible(find.text('تخصيص رحلتي'),140);
    await tester.tap(find.text('تخصيص رحلتي'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(find.text('لغة التطبيق'),findsOneWidget);
    await capture(tester,shot,'01a-interface-language');
    await tester.tap(find.byKey(const ValueKey('interface')));await tester.pumpAndSettle();
    await tester.tap(find.text('العربية').last);await tester.pumpAndSettle();
    expect(find.text('بأي لغة نعلّمك؟'),findsOneWidget);
    await capture(tester,shot,'01b-teaching-language');
    await tester.tap(find.byKey(const ValueKey('teaching')));await tester.pumpAndSettle();
    await tester.tap(find.text('العربية').last);await tester.pumpAndSettle();
    expect(find.text('أي لغة تريد تعلمها؟'),findsOneWidget);
    await capture(tester,shot,'01c-target-language');
    await tester.tap(find.byKey(const ValueKey('target')));await tester.pumpAndSettle();await tester.tap(find.text('الألمانية').last);await tester.pumpAndSettle();
    expect(find.text('ما هدفك؟'),findsOneWidget);
    await capture(tester,shot,'01d-goal');
    await tester.tap(find.text('الحياة اليومية'));await tester.pumpAndSettle();
    expect(find.text('اختر مستواك'),findsOneWidget);
    await capture(tester,shot,'01e-level');
    await tester.tap(find.text('A1'));await tester.pumpAndSettle();
    expect(find.text('كم دقيقة يوميًا؟'),findsOneWidget);
    await capture(tester,shot,'01f-minutes');
    await tester.tap(find.text('5 دقائق'));await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField),'أحمد');
    tester.testTextInput.hide();await tester.pumpAndSettle();
    await tester.tap(find.text('متابعة'));await tester.pumpAndSettle();
    expect(find.text('رحلتك جاهزة'),findsOneWidget);
    await capture(tester,shot,'01g-confirmation');
    await tester.tap(find.text('ابدأ رحلتي'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(find.text('أهلًا أحمد'),findsOneWidget);expect(find.byType(LinaCoachCard),findsOneWidget);await capture(tester,shot,'02-home');
    await tester.tap(find.byKey(const ValueKey('nav-academy')));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(find.byType(LevelWorld),findsOneWidget);await capture(tester,shot,'03-path');
    await tester.tap(find.descendant(of:find.byType(LevelWorld),matching:find.text('B1')));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(find.byType(LevelAcademy),findsOneWidget);
    expect(tester.widget<LevelAcademy>(find.byType(LevelAcademy)).level,'B1');
    expect(l.level,'A1');
    await capture(tester,shot,'03a-level-academy');
    await tester.tap(find.byType(BackButton));await tester.pumpAndSettle();
    await tester.tap(find.descendant(of:find.byType(LevelWorld),matching:find.text('A1')));await tester.pumpAndSettle();
    expect(tester.widget<LevelAcademy>(find.byType(LevelAcademy)).level,'A1');
    await tester.tap(find.byType(BackButton));await tester.pumpAndSettle();
    expect(tester.widget<LevelWorld>(find.byType(LevelWorld)).selected,'A1');
    await tester.scrollUntilVisible(find.byType(LessonRoad),250,scrollable:find.descendant(of:find.byType(ListView),matching:find.byType(Scrollable)).first);expect(find.byType(LessonRoad),findsOneWidget);await capture(tester,shot,'03b-level-lessons');
    await tester.tap(find.byKey(const ValueKey('nav-home')));await tester.pumpAndSettle();expect(tester.takeException(),isNull);

    await tester.ensureVisible(find.text('ابدأ التعلم'));await tester.tap(find.text('ابدأ التعلم'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    await tester.ensureVisible(find.text('المفردات'));await tester.tap(find.text('المفردات'));await tester.pumpAndSettle();await tester.scrollUntilVisible(find.text('مفردات الجلسة'),150,scrollable:find.descendant(of:find.byType(ListView),matching:find.byType(Scrollable)).first);expect(find.text('مفردات الجلسة'),findsOneWidget);await capture(tester,shot,'04-brief');
    await tester.tap(find.text('ابدأ التمارين'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    await tester.tap(find.text('مساء الخير'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    await tester.tap(find.text('تحقق من الإجابة'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(find.text('تعلّم من الخطأ'),findsOneWidget);expect(l.due().length,1);await capture(tester,shot,'05-exercise');
    await tester.tap(find.byIcon(Icons.close_rounded));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(l.draft(l.next)?['checked'],true);
    await tester.tap(find.text('تابع من حيث توقفت'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    await tester.tap(find.text('استكمل التمارين'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(find.text('تعلّم من الخطأ'),findsOneWidget);
    expect(l.attempted,1);
    await tester.tap(find.byIcon(Icons.close_rounded));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    await tester.tap(find.byKey(const ValueKey('nav-training')));await tester.pumpAndSettle();await tester.tap(find.text('راجع'));await tester.pumpAndSettle();await tester.scrollUntilVisible(find.text('المراجعة'),180);await tester.tap(find.text('المراجعة'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(find.text('ابدأ المراجعة'),findsOneWidget);
    await tester.tap(find.text('ابدأ المراجعة'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    await tester.tap(find.text('صباح الخير'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    await tester.tap(find.text('تحقق من الإجابة'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    await tester.tap(find.text('متابعة'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    expect(l.due(),isEmpty);
    expect(find.text('خطوة رائعة!'),findsOneWidget);await capture(tester,shot,'06-result');
    expect(tester.takeException(),isNull);
  });

  testWidgets('v1 dashboard puts the current lesson first and preserves navigation at 360px', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    l.started=true;l.name='أحمد';
    tester.view.physicalSize=const Size(360,740);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(KhutwaApp(learning:l));await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('v1-next-lesson')),findsOneWidget);
    final start=find.byKey(const ValueKey('v1-start-lesson'));
    expect(start.hitTestable(),findsOneWidget);
    expect(l.completed,isEmpty);
    await tester.tap(start);await tester.pumpAndSettle();
    expect(find.byType(BriefPage),findsOneWidget);
    expect(l.completed,isEmpty);
    expect(tester.takeException(),isNull);
  });

  testWidgets('v1 lesson overview preserves content and launches practice without marking mastery', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    tester.view.physicalSize=const Size(360,740);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    final unit=l.next;
    await tester.pumpWidget(MaterialApp(theme:ThemeData(fontFamily:'NotoSansArabic',fontFamilyFallback:const ['NotoSans']),home:Directionality(textDirection:TextDirection.rtl,child:BriefPage(l:l,unit:unit))));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('v1-lesson-overview')),findsOneWidget);expect(find.text('مفردات الجلسة'),findsNothing);
    expect(find.text(unit.goal),findsOneWidget);
    await tester.tap(find.text('ابدأ التمارين'));await tester.pumpAndSettle();
    expect(find.byType(ExercisePage),findsOneWidget);
    expect(find.byType(LessonQuestionHeader),findsOneWidget);
    expect(l.completed,isEmpty);expect(l.attempted,0);
    expect(tester.takeException(),isNull);
  });

  testWidgets('closed room list has no invented rooms or messages',(tester)async{
    await tester.pumpWidget(MaterialApp(home:LearningRoomsPage(api:CloudBackupApi())));await tester.pumpAndSettle();
    expect(find.text('غرف المحادثة غير متاحة لحسابك حاليًا.'),findsOneWidget);
    expect(find.byType(LearningRoomPage),findsNothing);
    expect(tester.takeException(),isNull);
  });

  testWidgets('Reborn dock preserves all five destinations and selection',(tester)async{
    int chosen=0;
    await tester.pumpWidget(MaterialApp(home:Scaffold(bottomNavigationBar:StatefulBuilder(builder:(context,set)=>RebornDock(selected:chosen,onSelect:(v)=>set(()=>chosen=v))))));
    await tester.tap(find.byKey(const ValueKey('nav-community')));await tester.pumpAndSettle();
    expect(chosen,3);expect(tester.widget<RebornDock>(find.byType(RebornDock)).selected,3);
    expect(find.byKey(const ValueKey('nav-account')),findsOneWidget);
    expect(tester.takeException(),isNull);
  });

  testWidgets('Reborn academy stations preserve selected level and accessibility',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    String? picked;
    await tester.pumpWidget(MaterialApp(home:Scaffold(body:SingleChildScrollView(child:LevelWorld(learning:l,selected:'A1',onSelect:(v)=>picked=v)))));
    await tester.pumpAndSettle();
    expect(find.text('A1'),findsOneWidget);
    await tester.ensureVisible(find.text('C2'));await tester.tap(find.text('C2'));await tester.pumpAndSettle();
    expect(picked,'C2');expect(l.level,'A1');expect(tester.takeException(),isNull);
  });

  testWidgets('Reborn welcome uses procedural artwork and preserves entry action',(tester)async{
    bool started=false;
    await tester.pumpWidget(MaterialApp(home:WelcomePage(onStart:()=>started=true)));
    await tester.pumpAndSettle();
    expect(find.byType(RebornWelcomeArtwork),findsOneWidget);
    expect(find.byType(WelcomeFilm),findsNothing);
    await tester.scrollUntilVisible(find.text('ابدأ الآن'),150);
    await tester.tap(find.text('ابدأ الآن'));await tester.pumpAndSettle();
    expect(started,isTrue);expect(tester.takeException(),isNull);
  });

  testWidgets('new navigation separates training and community without enabling live services',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;l.started=true;
    tester.view.physicalSize=const Size(360,740);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(KhutwaApp(learning:l));await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nav-training')));await tester.pumpAndSettle();
    expect(find.text('Shadowing'),findsOneWidget);expect(find.byType(PracticeConversationStage),findsOneWidget);expect(find.byType(PracticeLedger),findsNothing);
    await tester.tap(find.text('راجع'));await tester.pumpAndSettle();expect(find.byType(PracticeLedger),findsOneWidget);expect(find.byType(PracticeConversationStage),findsNothing);
    await tester.tap(find.byKey(const ValueKey('nav-community')));await tester.pumpAndSettle();
    expect(find.text('اتصال صوتي حقيقي'),findsNothing);
    await tester.ensureVisible(find.byKey(const ValueKey('community-roadmap')));await tester.tap(find.byKey(const ValueKey('community-roadmap')));await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('اتصال صوتي حقيقي'),150);
    expect(find.text('اتصال صوتي حقيقي'),findsOneWidget);
    expect(find.byType(PendingCommunityRow),findsWidgets);expect(tester.takeException(),isNull);
  });

  testWidgets('practice studio renders and keeps entry points usable',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;l.started=true;
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    final shot=GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key:shot,child:KhutwaApp(learning:l)));await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nav-training')));await tester.pumpAndSettle();
    await capture(tester,shot,'37-practice-studio');
    expect(find.text('عالم خطوة'),findsNothing);
    await tester.tap(find.text('العب'));await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('عالم خطوة'),180);await tester.pumpAndSettle();
    await capture(tester,shot,'38-practice-explore');
    await tester.tap(find.text('عالم خطوة'));await tester.pumpAndSettle();
    expect(find.byType(CityWorld),findsOneWidget);expect(tester.takeException(),isNull);
  });

  testWidgets('appointment game validates real time constraints',(tester)async{
    await tester.pumpWidget(const MaterialApp(home:AppointmentGame()));await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Montag · 15:00'),150);await tester.tap(find.text('Montag · 15:00'));await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('تحقق من الموعد'),150);await tester.tap(find.text('تحقق من الموعد'));await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text(appointmentMissions.first.why),150);
    expect(find.text(appointmentMissions.first.why),findsOneWidget);
    expect(tester.takeException(),isNull);
  });

  testWidgets('practical tools, real phrase filtering and profile at 360px', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;l.started=true;l.name='أحمد';
    tester.view.physicalSize=const Size(360,740);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    final shot=GlobalKey();await tester.pumpWidget(RepaintBoundary(key:shot,child:KhutwaApp(learning:l)));await tester.pumpAndSettle();
    expect(tester.takeException(),isNull);
    await tester.tap(find.byKey(const ValueKey('nav-academy')));await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('مكتبة الأكاديمية'),180);await tester.tap(find.text('مكتبة الأكاديمية'));await tester.pumpAndSettle();expect(find.byType(AcademyLibraryPage),findsOneWidget);
    await tester.scrollUntilVisible(find.text('دليل الحياة'),180,scrollable:find.descendant(of:find.byType(ListView),matching:find.byType(Scrollable)).first);await tester.ensureVisible(find.text('دليل الحياة'));await tester.pumpAndSettle();await tester.tap(find.text('دليل الحياة'));await tester.pumpAndSettle();
    expect(find.byType(LifeGuide),findsOneWidget);
    await tester.enterText(find.byType(TextField),'Kaution');tester.testTextInput.hide();await tester.pumpAndSettle();
    expect(find.text('Wie hoch ist die Kaution?'),findsOneWidget);
    await tester.scrollUntilVisible(find.byTooltip('حفظ العبارة'),130,scrollable:find.byType(Scrollable).first);
    await tester.tap(find.byTooltip('حفظ العبارة'));await tester.pumpAndSettle();expect(l.favorites.length,1);
    await capture(tester,shot,'07-life-guide');expect(tester.takeException(),isNull);
    await tester.tap(find.byType(BackButton));await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nav-home')));await tester.pumpAndSettle();
    tester.state<ScrollableState>(find.descendant(of:find.byType(ListView),matching:find.byType(Scrollable)).first).position.jumpTo(0);await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('تحدي اليوم'),180,scrollable:find.descendant(of:find.byType(ListView),matching:find.byType(Scrollable)).first);await tester.ensureVisible(find.text('تحدي اليوم'));await tester.pumpAndSettle();await tester.tap(find.text('تحدي اليوم'));await tester.pumpAndSettle();expect(find.byType(DailyHub),findsOneWidget);
    await capture(tester,shot,'08-daily');expect(tester.takeException(),isNull);
    await tester.tap(find.byType(BackButton));await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nav-training')));await tester.pumpAndSettle();await tester.tap(find.text('المحادثات'));await tester.pumpAndSettle();expect(tester.takeException(),isNull);
    await capture(tester,shot,'09-conversations');
    await tester.scrollUntilVisible(find.text('طلب مشروب في المقهى'),180);
    await tester.tap(find.text('طلب مشروب في المقهى'));await tester.pumpAndSettle();
    expect(find.byType(DialoguePage),findsOneWidget);expect(tester.takeException(),isNull);
    await capture(tester,shot,'09b-practical-dialogue');
    await tester.scrollUntilVisible(find.text('Einen Kaffee, bitte.'),160);
    await tester.tap(find.text('Einen Kaffee, bitte.'));await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byTooltip('تدرّب على نطق الرد'),180);
    await tester.tap(find.byTooltip('تدرّب على نطق الرد'));await tester.pumpAndSettle();
    expect(find.byType(SpeakingPage),findsOneWidget);expect(tester.takeException(),isNull);
    await capture(tester,shot,'09c-speaking');
    await tester.tap(find.byType(BackButton));await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav-account')));await tester.pumpAndSettle();expect(find.text('إنجازاتي'),findsOneWidget);
    await capture(tester,shot,'10-profile');expect(tester.takeException(),isNull);
  });

  testWidgets('free practice preserves mastery and future review dates', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    final u=l.next;
    l.finish(u,u.steps.length);
    final d=DateTime(2026,12,11);
    l.record(u,0,false,now:d);
    l.record(u,0,true,now:d);
    expect(l.scheduledReviews(d).single.due,'2026-12-12');
    expect(l.practiceQuestions(now:d).length,5);
    expect(l.practiceQuestions(now:d).every((r)=>r.unit==u.id),isTrue);
    final attempts=l.attempted,correct=l.correct,mastery=l.completed[u.id],due=l.reviews.values.single.due;
    tester.view.physicalSize=const Size(360,740);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(theme:ThemeData(fontFamily:'NotoSansArabic',fontFamilyFallback:const ['NotoSans']),home:Directionality(textDirection:TextDirection.rtl,child:ExercisePage(l:l,items:[QuestionRef(u,0)],practiceOnly:true))));
    await tester.pumpAndSettle();
    await tester.tap(find.text(u.steps[0].answer));await tester.pumpAndSettle();
    await tester.tap(find.text('تحقق من الإجابة'));await tester.pumpAndSettle();
    await tester.tap(find.text('متابعة'));await tester.pumpAndSettle();
    expect(l.attempted,attempts);expect(l.correct,correct);
    expect(l.completed[u.id],mastery);expect(l.reviews.values.single.due,due);
    expect(find.text('تدريب إضافي دون تغيير التقدم أو مواعيد المراجعة.'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });

  testWidgets('grammar academy filters levels and opens original explanation', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    final shot=GlobalKey();await tester.pumpWidget(RepaintBoundary(key:shot,child:MaterialApp(theme:ThemeData(fontFamily:'NotoSansArabic',fontFamilyFallback:const ['NotoSans']),home:Directionality(textDirection:TextDirection.rtl,child:GrammarLibrary(l:l)))));
    await tester.pumpAndSettle();await capture(tester,shot,'11-grammar-library');
    await tester.tap(find.widgetWithText(ChoiceChip,'A2'));await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField),'Perfekt');await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('الماضي القريب Perfekt'),120,scrollable:find.descendant(of:find.byType(ListView),matching:find.byType(Scrollable)).first);
    await tester.ensureVisible(find.text('الماضي القريب Perfekt'));await tester.pumpAndSettle();await tester.tap(find.text('الماضي القريب Perfekt'));await tester.pumpAndSettle();
    expect(find.byType(BriefPage),findsOneWidget);expect(find.text('شرح القاعدة'),findsOneWidget);
    await capture(tester,shot,'12-grammar-lesson');
    expect(tester.takeException(),isNull);
  });

  test('dictionary entries and game pool integrity',()async{
    final l=await Learning.load(),entries=lexicon(l);
    expect(nounLexicon.length,60);
    expect(entries.length,greaterThan(400));
    expect(entries.map((e)=>e.key).toSet().length,entries.length);
    final noun=entries.firstWhere((e)=>e.de=='der Bahnhof'&&e.plural.isNotEmpty);
    expect(noun.plural,'Bahnhöfe');expect(noun.example,isNotEmpty);
    for(final level in Learning.levels){
      final words=gameWords(l,level,count:6);
      expect(words.length,6);
      expect(words.map((w)=>w.ar).toSet().length,6);
      expect(words.map((w)=>w.de.toLowerCase()).toSet().length,6);
    }
    l.favorites.add(noun.key);await l.save();
    expect((await Learning.load()).favorites,contains(noun.key));
  });
  testWidgets('match four actual word pairs and finish game', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    final words=gameWords(l,'A1');
    tester.view.physicalSize=const Size(360,740);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    final shot=GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key:shot,child:MaterialApp(theme:ThemeData(fontFamily:'NotoSansArabic',fontFamilyFallback:const ['NotoSans']),home:WordMatchGame(words:words))));
    await tester.pumpAndSettle();await capture(tester,shot,'13-matching-game');
    for(final w in words){await tester.tap(find.text(w.de));await tester.pumpAndSettle();await tester.tap(find.text(w.ar));await tester.pumpAndSettle();}
    expect(find.text('أكملت الجولة!'),findsOneWidget);
    expect(l.completed,isEmpty);expect(l.reviews,isEmpty);
    expect(tester.takeException(),isNull);
  });
  testWidgets('dictionary search and bookmark', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    final shot=GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key:shot,child:MaterialApp(theme:ThemeData(fontFamily:'NotoSansArabic',fontFamilyFallback:const ['NotoSans']),home:LexiconPage(l:l))));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField),'Bahnhöfe');await tester.pumpAndSettle();
    expect(find.text('der Bahnhof'),findsOneWidget);
    await tester.tap(find.byTooltip('حفظ الكلمة'));await tester.pumpAndSettle();
    expect(l.favorites.any((v)=>v.startsWith('lex:der bahnhof')),isTrue);
    await tester.tap(find.text('der Bahnhof'));await tester.pumpAndSettle();
    expect(find.text('Plural: Bahnhöfe'),findsOneWidget);
    await capture(tester,shot,'14-dictionary');
    expect(tester.takeException(),isNull);
  });

  testWidgets('level academy filters grammar and activates a level explicitly', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    l.started=true;final previous=l.level;
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(theme:ThemeData(fontFamily:'NotoSansArabic',fontFamilyFallback:const ['NotoSans']),home:LevelAcademy(l:l,level:'A2')));
    await tester.pumpAndSettle();
    expect(l.level,previous);
    await tester.tap(find.text('اجعل هذا مستواي'));await tester.pumpAndSettle();
    expect(l.level,'A2');
    expect((await tester.runAsync(()=>Learning.load()))!.level,'A2');
    await tester.scrollUntilVisible(find.text('القواعد (7)'),150,scrollable:find.descendant(of:find.byType(ListView),matching:find.byType(Scrollable)).first);
    await tester.ensureVisible(find.text('القواعد (7)'));await tester.pumpAndSettle();await tester.tap(find.text('القواعد (7)'));await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('الماضي القريب Perfekt'),140,scrollable:find.descendant(of:find.byType(ListView),matching:find.byType(Scrollable)).first);
    await tester.ensureVisible(find.text('الماضي القريب Perfekt'));await tester.pumpAndSettle();await tester.tap(find.text('الماضي القريب Perfekt'));await tester.pumpAndSettle();
    expect(find.byType(BriefPage),findsOneWidget);
    expect(tester.widget<BriefPage>(find.byType(BriefPage)).unit.id,'studio-grammar-perfect');
    expect(tester.takeException(),isNull);
  });

  test('training pack integrity',()async{
    expect(trainingPacks.length,12);
    expect(trainingPacks.map((p)=>p.id).toSet().length,12);
    for(final level in Learning.levels){expect(trainingPacks.where((p)=>p.level==level).length,2);}
    for(final p in trainingPacks){expect(p.questions.length,3);expect(p.checks.length,4);expect(p.model,isNotEmpty);for(final q in p.questions){expect(q.correct,inInclusiveRange(0,2));expect(q.options.toSet().length,3);}}
  });
  testWidgets('reading scores persist and writing can save a draft', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!,p=trainingPacks.first;
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    final shot=GlobalKey();
    final theme=ThemeData(fontFamily:'NotoSansArabic',fontFamilyFallback:const ['NotoSans']);
    await tester.pumpWidget(RepaintBoundary(key:shot,child:MaterialApp(theme:theme,home:ReadingLab(l:l,pack:p))));
    await tester.pumpAndSettle();await capture(tester,shot,'15-reading');
    for(final q in p.questions){final target=find.text(q.options[q.correct]);await tester.scrollUntilVisible(target,140,scrollable:find.descendant(of:find.byType(ListView),matching:find.byType(Scrollable)).first);await tester.tap(target);await tester.pumpAndSettle();}
    await tester.scrollUntilVisible(find.text('اعرض نتيجتي'),140,scrollable:find.descendant(of:find.byType(ListView),matching:find.byType(Scrollable)).first);
    await tester.tap(find.text('اعرض نتيجتي'));await tester.pumpAndSettle();
    expect(l.readingScores[p.id],3);expect(l.completed,isEmpty);expect(tester.takeException(),isNull);
    await tester.pumpWidget(const SizedBox.shrink());await tester.pumpAndSettle();
    await tester.pumpWidget(MaterialApp(theme:theme,home:WritingLab(l:l,pack:p)));await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField),'Hallo Ali!');await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('احفظ مسودتي'));await tester.tap(find.text('احفظ مسودتي'));await tester.pumpAndSettle();
    expect(l.writingDrafts[p.id],'Hallo Ali!');
    expect(tester.takeException(),isNull);
  });

  test('progress backup roundtrip and malformed backup rejection',()async{
    final l=await Learning.load(),u=l.next;
    l.name='أحمد';l.started=true;l.finish(u,u.steps.length);l.record(u,0,false);
    l.favorites.add('lex:example');await l.saveReading('cafe',3);await l.saveWriting('cafe','Hallo!');final code=l.exportProgress();
    final preview=l.inspectProgress(code);
    expect(preview.name,'أحمد');expect(preview.completed[u.id],u.steps.length);
    expect(()=>l.inspectProgress('{}'),throwsFormatException);
    expect(()=>l.inspectProgress('{"format":"khutwa-progress","version":1,"data":{}}'),throwsFormatException);
    l.completed.clear();l.days.clear();l.name='اسم آخر';await l.save();
    await l.restoreProgress(code);
    final restored=await Learning.load();
    expect(restored.name,'أحمد');expect(restored.completed[u.id],u.steps.length);
    expect(restored.reviews.length,1);expect(restored.favorites,contains('lex:example'));expect(restored.readingScores['cafe'],3);expect(restored.writingDrafts['cafe'],'Hallo!');
    await expectLater(l.restoreProgress('invalid'),throwsFormatException);
    expect((await Learning.load()).completed[u.id],u.steps.length);
  });
  test('placement recommendation is cautious and never claims a certified level',(){
    expect(placementItems.length,12);
    expect(placementRecommendation(List.filled(12,-1)),'A1');
    final correct=placementItems.map((q)=>q.correct).toList();
    expect(placementRecommendation(correct),'C2');
    correct[4]=-1;expect(placementRecommendation(correct),'B1');
  });
  testWidgets('advisory quiz leaves active level untouched until explicitly accepted', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(theme:ThemeData(fontFamily:'NotoSansArabic',fontFamilyFallback:const ['NotoSans']),home:PlacementPage(l:l)));
    await tester.pumpAndSettle();
    for(final q in placementItems){
      await tester.tap(find.text(q.options[q.correct]));await tester.pumpAndSettle();
      await tester.tap(find.text('التالي'));await tester.pumpAndSettle();
    }
    expect(find.text('محطة البداية المقترحة'),findsOneWidget);
    expect(find.text('12 / 12 إجابة صحيحة'),findsOneWidget);
    expect(l.level,'A1');expect(l.completed,isEmpty);
    expect(tester.takeException(),isNull);
  });

  testWidgets('recall mode reveals choices after a written reply without grading free text', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!,scene=extraScenarios.first;
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(theme:ThemeData(fontFamily:'NotoSansArabic',fontFamilyFallback:const ['NotoSans']),home:DialoguePage(l:l,scene:scene)));
    await tester.pumpAndSettle();
    final scrollable=find.descendant(of:find.byType(ListView),matching:find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(find.byType(SwitchListTile),140,scrollable:scrollable);
    await tester.tap(find.byType(SwitchListTile));await tester.pumpAndSettle();
    expect(find.text(scene.turns.first.options.first),findsNothing);
    await tester.scrollUntilVisible(find.byType(TextField),130,scrollable:scrollable);
    await tester.enterText(find.byType(TextField),'Guten Morgen!');await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('قارن بالردود'),130,scrollable:scrollable);
    await tester.tap(find.text('قارن بالردود'));await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text(scene.turns.first.options.first),130,scrollable:scrollable);
    expect(find.text(scene.turns.first.options.first),findsOneWidget);
    expect(l.conversations,isEmpty);expect(tester.takeException(),isNull);
  });

  testWidgets('wrong answer opens contextual lesson help and allows independent retry', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;final u=l.next;
    final q=u.steps.first;
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(theme:ThemeData(fontFamily:'NotoSansArabic',fontFamilyFallback:const ['NotoSans']),home:ExercisePage(l:l,items:[QuestionRef(u,0)])));
    await tester.pumpAndSettle();
    final wrong=q.options.firstWhere((v)=>!q.accepts(v));
    await tester.tap(find.text(wrong));await tester.pumpAndSettle();
    await tester.tap(find.text('تحقق من الإجابة'));await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('افهم الخطأ مع لينا'),130,scrollable:find.descendant(of:find.byType(ListView),matching:find.byType(Scrollable)).first);
    await tester.ensureVisible(find.text('افهم الخطأ مع لينا'));await tester.pumpAndSettle();await tester.tap(find.text('افهم الخطأ مع لينا'));await tester.pumpAndSettle();
    expect(find.byType(LessonHelp),findsOneWidget);expect(find.text('لماذا هذه الإجابة؟'),findsOneWidget);
    Navigator.of(tester.element(find.byType(LessonHelp))).pop();await tester.pumpAndSettle();
    await tester.tap(find.text('متابعة'));await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('تدرّب على أخطائك الآن'),130,scrollable:find.descendant(of:find.byType(ListView),matching:find.byType(Scrollable)).first);
    await tester.ensureVisible(find.text('تدرّب على أخطائك الآن'));await tester.pumpAndSettle();await tester.tap(find.text('تدرّب على أخطائك الآن'));await tester.pumpAndSettle();
    expect(tester.widget<ExercisePage>(find.byType(ExercisePage).last).practiceOnly,isTrue);
    expect(l.attempted,1);expect(l.reviews.length,1);
    expect(tester.takeException(),isNull);
  });

  test('city districts cover every real conversation exactly once and mastery is earned',()async{
    final l=await Learning.load();
    final ids=cityDistricts.expand((d)=>d.ids).toList();
    expect(cityDistricts.length,6);expect(ids.length,scenarios.length);
    expect(ids.toSet(),scenarios.map((s)=>s.id).toSet());
    final d=cityDistricts.first,s=d.missions.first;
    expect(d.mastered(l),0);
    l.finishConversation(s.id,s.turns.length-1);expect(d.mastered(l),0);
    l.finishConversation(s.id,s.turns.length);expect(d.mastered(l),1);
    await l.save();expect(d.mastered(await Learning.load()),1);
  });
  testWidgets('interactive city building opens its actual district and conversation', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    final shot=GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key:shot,child:MaterialApp(theme:ThemeData(fontFamily:'NotoSansArabic',fontFamilyFallback:const ['NotoSans']),home:CityWorld(l:l))));
    await tester.pumpAndSettle();expect(find.byType(DistrictBuilding),findsNWidgets(6));expect(tester.takeException(),isNull);
    await capture(tester,shot,'16-city');
    await tester.tap(find.text(cityDistricts.first.name));await tester.pumpAndSettle();
    expect(find.byType(DistrictPage),findsOneWidget);
    await capture(tester,shot,'17-city-district');
    final s=cityDistricts.first.missions.first;
    await tester.scrollUntilVisible(find.text(s.title),130,scrollable:find.descendant(of:find.byType(ListView),matching:find.byType(Scrollable)).first);
    await tester.tap(find.text(s.title));await tester.pumpAndSettle();
    expect(tester.widget<DialoguePage>(find.byType(DialoguePage)).scene.id,s.id);
    expect(l.conversations,isEmpty);expect(tester.takeException(),isNull);
  });

  test('multilingual starter content and language preferences survive reload and export',()async{
    final l=await Learning.load();
    expect(internationalUnits.length,6);
    expect(internationalUnits.map((u)=>u.level).toSet(),Learning.levels.toSet());
    for(final u in internationalUnits){expect(u.titles.length,3);expect(u.explanations.length,3);expect(u.examples.every((e)=>e.length==4),isTrue);expect(u.questions.length,3);for(final q in u.questions){expect(q.correct,inInclusiveRange(0,2));expect(q.options.toSet().length,3);}}
    l.uiLang='en';l.teachLang='fr';l.purpose='work';l.minutes=15;l.level='B2';l.started=true;
    await l.saveInternational('intl-passive',3);
    final restored=await Learning.load();
    expect(restored.uiLang,'en');expect(restored.teachLang,'fr');expect(restored.level,'B2');expect(restored.internationalScores['intl-passive'],3);
    expect(l.inspectProgress(l.exportProgress()).internationalScores['intl-passive'],3);
    expect((await rootBundle.load('assets/welcome.mp4')).lengthInBytes,greaterThan(10000));
  });
  testWidgets('independent teaching language works in the international workspace', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;l.started=true;l.uiLang='en';l.teachLang='fr';l.level='B2';
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    final shot=GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key:shot,child:KhutwaApp(learning:l)));await tester.pumpAndSettle();
    expect(find.text('Your German journey'),findsOneWidget);
    await capture(tester,shot,'18-international-home');
    await tester.tap(find.text('Start your lesson'));await tester.pumpAndSettle();
    expect(find.text('La voix passive'),findsOneWidget);expect(find.text('Understand the rule'),findsOneWidget);
    await capture(tester,shot,'19-french-lesson');
    expect(tester.takeException(),isNull);
  });

  test('target languages preserve German level and independent scores across backup and reload',()async{
    final l=await Learning.load();
    l.level='B2';l.started=true;
    final ids=Learning.targets.expand((target)=>courseFor(target).map((u)=>u.id)).toList();
    expect(ids.length,12);expect(ids.toSet().length,12);
    for(final target in ['en','fr']){
      await l.selectTarget(target);expect(l.targetLevel,'A1');expect(l.level,'B2');
      expect(courseFor(target).length,3);
      for(final u in courseFor(target)){expect(u.explanations.length,3);expect(u.examples.every((e)=>e.length==4),isTrue);expect(u.questions.length,3);for(final q in u.questions){expect(q.correct,inInclusiveRange(0,2));expect(q.options.toSet().length,3);}}
      await l.saveInternational(courseFor(target).first.id,3);
    }
    final restored=await Learning.load();
    expect(restored.targetLang,'fr');expect(restored.level,'B2');
    expect(restored.internationalScores['intl-en-hello'],3);expect(restored.internationalScores['intl-fr-hello'],3);
    expect(restored.inspectProgress(restored.exportProgress()).targetLang,'fr');
    await restored.selectTarget('de');expect(restored.targetLevel,'B2');
    expect(restored.internationalScores.length,2);
  });
  testWidgets('language library switches actual learning content and retains previous German level', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    l.started=true;l.level='B1';l.uiLang='en';l.teachLang='ar';
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    final shot=GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key:shot,child:KhutwaApp(learning:l)));await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Languages'));await tester.pumpAndSettle();
    expect(find.byType(LanguageLibrary),findsOneWidget);await capture(tester,shot,'20-language-library');
    await tester.tap(find.text('French'));await tester.pumpAndSettle();
    expect(l.targetLang,'fr');expect(l.level,'B1');
    expect(find.text('Learn French'),findsOneWidget);await capture(tester,shot,'21-french-academy');
    await tester.tap(find.text('Start your lesson'));await tester.pumpAndSettle();
    expect(find.text('Je m’appelle Lina.'),findsOneWidget);expect(tester.takeException(),isNull);
  });

  testWidgets('onboarding auto advances in chosen interface and keeps teaching language separate', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    l.level='B2';
    tester.view.physicalSize=const Size(360,780);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(KhutwaApp(learning:l));await tester.pumpAndSettle();
    expect(find.byIcon(Icons.play_arrow_rounded),findsNothing);
    await tester.scrollUntilVisible(find.text('تخصيص رحلتي'),140);await tester.tap(find.text('تخصيص رحلتي'));await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('interface')));await tester.pumpAndSettle();
    await tester.tap(find.text('English').last);await tester.pumpAndSettle();
    expect(find.text('Teaching language'),findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('teaching')));await tester.pumpAndSettle();
    await tester.tap(find.text('Français').last);await tester.pumpAndSettle();
    expect(find.text('Which language do you want to learn?'),findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('target')));await tester.pumpAndSettle();await tester.tap(find.text('French').last);await tester.pumpAndSettle();
    await tester.tap(find.text('Daily life'));await tester.pumpAndSettle();
    expect(find.text('Minutes per day?'),findsOneWidget);
    await tester.tap(find.byTooltip('Back'));await tester.pumpAndSettle();
    expect(find.text('What is your goal?'),findsOneWidget);
    await tester.tap(find.text('Travel'));await tester.pumpAndSettle();
    await tester.tap(find.text('10 minutes'));await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));await tester.pumpAndSettle();
    expect(find.text('Your journey is ready'),findsOneWidget);
    await tester.tap(find.text('Start my journey'));await tester.pumpAndSettle();
    expect(l.uiLang,'en');expect(l.teachLang,'fr');expect(l.targetLang,'fr');expect(l.level,'B2');
    expect(find.text('Learn French'),findsOneWidget);expect(tester.takeException(),isNull);
  });

  test('coach recommends a goal-specific dialogue at the actual level and XP is mastery-based',()async{
    final l=await Learning.load();l.level='B2';l.purpose='work';
    expect(recommendedScenario(l).id,'meeting');expect(learningXp(l),0);
    l.finishConversation('meeting',3);expect(learningXp(l),0);
    l.finishConversation('meeting',4);expect(learningXp(l),20);
    l.finishConversation('meeting',4);expect(learningXp(l),20);
    final u=l.next;l.finish(u,u.threshold);expect(learningXp(l),50);
    await l.save();expect(learningXp(await Learning.load()),50);
  });
  testWidgets('Lina opens a real personalized session and abandoned activity is not counted', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;l.started=true;l.level='B2';l.purpose='work';
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    final shot=GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key:shot,child:KhutwaApp(learning:l)));await tester.pumpAndSettle();
    expect(find.byType(LinaCoachCard),findsOneWidget);
    await tester.tap(find.byType(LinaCoachCard));await tester.pumpAndSettle();
    expect(find.byType(FirstSessionPage),findsOneWidget);
    expect(find.text('اقتراح في اجتماع عمل'),findsOneWidget);
    expect(find.text('0 / 3 مهام متقنة في هذه الجلسة'),findsOneWidget);
    await capture(tester,shot,'22-lina-session');
    await tester.tap(find.text('تعلّم'));await tester.pumpAndSettle();
    expect(find.byType(BriefPage),findsOneWidget);
    await tester.tap(find.byType(BackButton));await tester.pumpAndSettle();
    expect(find.text('0 / 3 مهام متقنة في هذه الجلسة'),findsOneWidget);
    await tester.ensureVisible(find.text('تحدّي الكلمات'));await tester.tap(find.text('تحدّي الكلمات'));await tester.pumpAndSettle();
    expect(find.byType(WordMatchGame),findsOneWidget);
    final words=tester.widget<WordMatchGame>(find.byType(WordMatchGame)).words;
    for(final w in words){await tester.ensureVisible(find.text(w.de));await tester.tap(find.text(w.de));await tester.pumpAndSettle();await tester.ensureVisible(find.text(w.ar));await tester.tap(find.text(w.ar));await tester.pumpAndSettle();}
    await tester.ensureVisible(find.text('أكمل المغامرة'));await tester.tap(find.text('أكمل المغامرة'));await tester.pumpAndSettle();
    expect(find.text('1 / 3 مهام متقنة في هذه الجلسة'),findsOneWidget);expect(tester.takeException(),isNull);
  });

  test('stories have real distinct consequences and validated mastery saved in backups',()async{
    final l=await Learning.load();
    expect(storyEpisodes.map((s)=>s.level).toSet(),Learning.levels.toSet());
    expect(storyEpisodes.map((s)=>s.id).toSet().length,6);
    for(final episode in storyEpisodes){
      final good=StoryRun(episode),bad=StoryRun(episode);
      for(final step in episode.steps){
        expect(step.options.length,2);expect(step.consequences.toSet().length,2);
        expect(step.correct,inInclusiveRange(0,1));
        good.choose(step.correct);bad.choose(1-step.correct);
        expect(good.lastConsequence,isNot(bad.lastConsequence));
      }
      expect(good.complete,isTrue);expect(good.score,3);expect(bad.score,0);
      expect(good.ending,isNot(bad.ending));
      await l.saveStory(episode.id,good.score);await l.saveStory(episode.id,0);
      expect(l.storyScores[episode.id],3);
    }
    expect(learningXp(l),120);expect(learningXp(await Learning.load()),120);
    final restored=l.inspectProgress(l.exportProgress());expect(restored.storyScores,l.storyScores);
    await expectLater(l.saveStory('not-a-story',3),throwsArgumentError);
    await expectLater(l.saveStory(storyEpisodes.first.id,4),throwsArgumentError);
  });
  testWidgets('story choice changes the narrative and persists a completed result', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    final shot=GlobalKey(),episode=storyEpisodes.first;
    await tester.pumpWidget(RepaintBoundary(key:shot,child:MaterialApp(theme:ThemeData(fontFamily:'NotoSansArabic',fontFamilyFallback:const ['NotoSans']),home:StoryLibrary(l:l))));
    await tester.pumpAndSettle();await capture(tester,shot,'23-story-library');
    await tester.ensureVisible(find.text(episode.title));await tester.tap(find.text(episode.title));await tester.pumpAndSettle();
    for(int i=0;i<episode.steps.length;i++){
      final step=episode.steps[i],pick=i==0?1-step.correct:step.correct;
      await tester.ensureVisible(find.text(step.options[pick]));await tester.tap(find.text(step.options[pick]));await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text(step.consequences[pick]),120,scrollable:find.descendant(of:find.byType(ListView),matching:find.byType(Scrollable)).first);
      expect(find.text(step.consequences[pick]),findsOneWidget);
      if(i==0)await capture(tester,shot,'24-story-consequence');
      await tester.tap(find.text(i==2?'شاهد النهاية':'تابع القصة'));await tester.pumpAndSettle();
    }
    expect(l.storyScores[episode.id],2);expect(find.text('أكملت القصة'),findsOneWidget);
    await capture(tester,shot,'25-story-ending');expect(tester.takeException(),isNull);
  });

  test('memory deck contains all pairs and mismatch requires closing before next choice',()async{
    final l=await Learning.load(),words=gameWords(await Learning.load(),'A1',count:4);
    expect(words.length,4);
    final board=MemoryBoard(words,seed:41);
    expect(board.deck.toSet().length,8);
    board.reveal(0);
    final mismatch=List.generate(8,(i)=>i).firstWhere((i)=>board.deck[i]~/2!=board.deck[0]~/2);
    board.reveal(mismatch);expect(board.awaiting,isTrue);expect(board.matched,isEmpty);
    board.closePair();expect(board.awaiting,isFalse);
    for(int i=0;i<4;i++){board.reveal(board.deck.indexOf(2*i));board.reveal(board.deck.indexOf(2*i+1));}
    expect(board.complete,isTrue);expect(board.attempts,5);expect(l.completed,isEmpty);
    final puzzles=Learning.levels.expand((level)=>sentencePuzzles(l,level)).toList();
    expect(puzzles,isNotEmpty);
    for(final p in puzzles){expect(p.question.kind,'order');expect(p.question.options.length,inInclusiveRange(3,10));}
  });
  testWidgets('memory game reveals real terms and completes all pairs', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    final words=gameWords(l,'A1',count:4),board=MemoryBoard(words,seed:41);
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    final shot=GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key:shot,child:MaterialApp(theme:ThemeData(fontFamily:'NotoSansArabic',fontFamilyFallback:const ['NotoSans']),home:MemoryGame(words:words,seed:41))));
    await tester.pumpAndSettle();await capture(tester,shot,'26-memory-board');
    for(int i=0;i<4;i++){
      for(final index in [board.deck.indexOf(i*2),board.deck.indexOf(i*2+1)]){
        final card=find.byKey(ValueKey('hidden-$index'));
        await tester.ensureVisible(card);await tester.tap(card);await tester.pumpAndSettle();
      }
    }
    expect(find.text('رائع! وجدت كل الأزواج.'),findsOneWidget);expect(l.completed,isEmpty);
    await capture(tester,shot,'27-memory-complete');expect(tester.takeException(),isNull);
  });
  testWidgets('sentence game opens a curriculum puzzle and checks selected words', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    final puzzle=Learning.levels.expand((v)=>sentencePuzzles(l,v,count:1)).first;
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    final shot=GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key:shot,child:MaterialApp(theme:ThemeData(fontFamily:'NotoSansArabic',fontFamilyFallback:const ['NotoSans']),home:SentenceGame(puzzles:[puzzle]))));
    await tester.pumpAndSettle();
    expect(find.text('ابنِ الجملة الألمانية'),findsOneWidget);
    await capture(tester,shot,'28-sentence-puzzle');
    for(final option in puzzle.question.options){
      final enabled=find.byWidgetPredicate((w)=>w is ActionChip&&w.onPressed!=null&&w.label is Text&&(w.label as Text).data==option);
      await tester.ensureVisible(enabled.first);await tester.tap(enabled.first);await tester.pumpAndSettle();
    }
    await tester.tap(find.text('تحقق من الجملة'));await tester.pumpAndSettle();
    expect(find.text(puzzle.question.why),findsOneWidget);
    await tester.tap(find.text('متابعة'));await tester.pumpAndSettle();
    expect(find.text('أكملت بناء الجمل!'),findsOneWidget);expect(l.attempted,0);expect(l.completed,isEmpty);expect(tester.takeException(),isNull);
  });

  test('two independent balanced practice exams per level preserve grades separately',()async{
    final l=await Learning.load();
    for(final level in Learning.levels){
      final a=examItems(l,level,1),b=examItems(l,level,2);
      expect(a.length,18,reason:'First form $level');expect(b.length,18,reason:'Second form $level');
      final keys=a.map((v)=>'${v.unit.id}:${v.index}').toSet();
      expect(keys.length,18);expect(b.every((v)=>!keys.contains('${v.unit.id}:${v.index}')),isTrue);
      for(final form in [a,b]){
        expect(form.where((v)=>v.question.kind=='listen').length,6);
        expect(form.every((v)=>v.unit.level==level&&v.question.options.where((o)=>o==v.question.answer).length==1),isTrue);
      }
      await l.saveExam('$level-1',14);await l.saveExam('$level-1',5);
      expect(l.examScores['$level-1'],14);
    }
    expect(l.completed,isEmpty);expect(l.attempted,0);
    expect((await Learning.load()).examScores,l.examScores);
    expect(l.inspectProgress(l.exportProgress()).examScores,l.examScores);
    await expectLater(l.saveExam('C3-1',14),throwsArgumentError);
    await expectLater(l.saveExam('A1-1',19),throwsArgumentError);
  });
  testWidgets('practice exam withholds correction until all questions submitted', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    final items=examItems(l,'A1',1).take(2).toList();
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    final shot=GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key:shot,child:MaterialApp(home:ExamPage(l:l,level:'A1',form:1,items:items))));
    await tester.pumpAndSettle();await capture(tester,shot,'29-exam-question');
    for(int i=0;i<items.length;i++){
      final answer=find.text(items[i].question.answer).first;
      await tester.ensureVisible(answer);await tester.tap(answer);await tester.pumpAndSettle();
      expect(find.text('التصحيح والتفسيرات'),findsNothing);
      await tester.tap(find.text(i==0?'التالي':'سلّم الامتحان'));await tester.pumpAndSettle();
    }
    expect(l.examScores['A1-1'],2);expect(find.text('نتيجتك التدريبية'),findsOneWidget);expect(l.completed,isEmpty);
    await capture(tester,shot,'30-exam-result');expect(tester.takeException(),isNull);
  });
  testWidgets('unconfigured subscriber account shows local progress without requesting credentials', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;l.name='أحمد';l.level='B1';
    final shot=GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key:shot,child:MaterialApp(home:CloudAccountPage(l:l))));
    await tester.pumpAndSettle();
    expect(find.text('المستوى الحالي: B1'),findsOneWidget);
    expect(find.text('المزامنة غير مفعلة في هذه النسخة'),findsOneWidget);
    expect(find.byType(TextField),findsNothing);
    await capture(tester,shot,'31-learner-account');
  });

  testWidgets('German learner retains full home with independent translation preferences', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    l.started=true;l.targetLang='de';l.uiLang='ar';l.teachLang='en';l.level='B1';
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(KhutwaApp(learning:l));await tester.pumpAndSettle();
    expect(find.byType(LinaCoachCard),findsOneWidget);expect(find.byType(RebornDock),findsOneWidget);
    await tester.tap(find.text('العودة للدروس المترجمة'));await tester.pumpAndSettle();
    expect(find.byType(InternationalHome),findsOneWidget);
    await tester.ensureVisible(find.text('افتح الرئيسية الكاملة'));await tester.tap(find.text('افتح الرئيسية الكاملة'));await tester.pumpAndSettle();
    expect(find.byType(LinaCoachCard),findsOneWidget);expect(l.teachLang,'en');expect(l.level,'B1');
    expect(l.prefs.getBool('studio.fullGerman'),isTrue);
    await tester.pumpWidget(const SizedBox.shrink());await tester.pumpAndSettle();
    await tester.pumpWidget(KhutwaApp(learning:l));await tester.pumpAndSettle();
    expect(find.byType(LinaCoachCard),findsOneWidget);expect(tester.takeException(),isNull);
  });

  test('adaptive gap rounds put due errors first and spelling uses unique options at every level',()async{
    final l=await Learning.load();
    final u=l.forLevel('A1').firstWhere((u)=>u.steps.any((q)=>q.kind=='choose'&&q.question.contains('___')&&q.options.toSet().length==q.options.length&&q.options.where((v)=>v==q.answer).length==1));
    final i=u.steps.indexWhere((q)=>q.kind=='choose'&&q.question.contains('___')&&q.options.toSet().length==q.options.length&&q.options.where((v)=>v==q.answer).length==1);
    l.record(u,i,false);
    final gap=gapRound(l,'A1',seed:12);
    expect(gap.first.source,'مراجعة مستحقة');expect(gap.first.prompt,u.steps[i].question);
    for(final level in Learning.levels){
      final questions=spellingRound(l,level,seed:44);
      expect(questions.length,6);
      for(final q in [...questions,...gapRound(l,level,seed:44)]){
        expect(q.options.toSet().length,q.options.length);
        expect(q.options.where((v)=>v==q.answer).length,1);
        expect(q.explanation,isNotEmpty);
      }
    }
    expect(l.attempted,1);expect(l.completed,isEmpty);
  });
  testWidgets('brain round corrects wrong choice and offers isolated retry', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    final q=spellingRound(l,'A1',seed:12).first;
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    final shot=GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key:shot,child:MaterialApp(home:BrainRound(title:'الكلمة الناقصة',questions:[q]))));
    await tester.pumpAndSettle();await capture(tester,shot,'32-spelling-game');
    final wrong=q.options.firstWhere((v)=>v!=q.answer);
    await tester.ensureVisible(find.text(wrong));await tester.tap(find.text(wrong));await tester.pumpAndSettle();
    expect(find.text('تعلّم من الخطأ'),findsOneWidget);
    await tester.tap(find.text('النتيجة'));await tester.pumpAndSettle();
    expect(find.text('0 / 1'),findsOneWidget);expect(l.attempted,0);
    await tester.ensureVisible(find.text('تدرّب على أخطائك في الجولة'));await tester.tap(find.text('تدرّب على أخطائك في الجولة'));await tester.pumpAndSettle();
    expect(find.byType(BrainRound),findsOneWidget);expect(find.text(q.prompt),findsOneWidget);expect(tester.takeException(),isNull);
  });

  test('original chapter has seven stable lessons and eight independent assessment questions',()async{
    final l=await Learning.load(),units=methodChapterUnits(await Learning.load());
    expect(units.length,7);expect(units.map((u)=>u.id).toSet().length,7);
    expect(units.fold<int>(0,(n,u)=>n+u.steps.length),42);
    final exam=methodExamItems();
    expect(exam.length,8);expect(exam.where((i)=>i.question.kind=='listen').length,2);
    final prompts=units.expand((u)=>u.steps.map((q)=>q.question)).toSet();
    for(final i in exam){expect(prompts.contains(i.question.question),isFalse);expect(i.question.options.where((o)=>o==i.question.answer).length,1);}
    await l.saveMethod('de-a1-01',7);await l.saveMethod('de-a1-01',3);
    expect(l.methodScores['de-a1-01'],7);expect(l.completed,isEmpty);expect(l.examScores,isEmpty);
    expect((await Learning.load()).methodScores,l.methodScores);
    expect(l.inspectProgress(l.exportProgress()).methodScores,l.methodScores);
    await expectLater(l.saveMethod('de-a1-03',7),throwsArgumentError);
  });
  testWidgets('method chapter opens actual lesson and separate assessment', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    final shot=GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key:shot,child:MaterialApp(home:MethodChapterPage(l:l))));
    await tester.pumpAndSettle();expect(find.text('محادثتي الأولى'),findsOneWidget);
    await capture(tester,shot,'33-method-chapter');
    await tester.ensureVisible(find.text('1. التحية والوداع'));await tester.tap(find.text('1. التحية والوداع'));await tester.pumpAndSettle();
    expect(find.byType(BriefPage),findsOneWidget);
    await tester.pageBack();await tester.pumpAndSettle();
    final target=find.text('امتحان الفصل الأول');
    await tester.scrollUntilVisible(target,200,scrollable:find.descendant(of:find.byType(ListView),matching:find.byType(Scrollable)).first);
    await tester.ensureVisible(target);await tester.pumpAndSettle();
    await tester.scrollUntilVisible(target.hitTestable(),160,scrollable:find.descendant(of:find.byType(ListView),matching:find.byType(Scrollable)).first);await tester.pumpAndSettle();
    await tester.tap(target.hitTestable());await tester.pumpAndSettle();
    expect(find.byType(ExamPage),findsOneWidget);expect(tester.widget<ExamPage>(find.byType(ExamPage)).methodChapter,'de-a1-01');
    expect(tester.takeException(),isNull);
  });

  test('second method chapter has independent lessons, exam and durable score',()async{
    final l=await Learning.load();
    final units=methodChapterUnits(l,chapter:2),exam=methodExamItems(chapter:2);
    expect(units.length,7);expect(exam.length,8);
    expect(units.fold<int>(0,(n,u)=>n+u.steps.length),42);
    expect(exam.where((i)=>i.question.kind=='listen').length,2);
    final prompts=units.expand((u)=>u.steps.map((q)=>q.question)).toSet();
    for(final i in exam){expect(prompts.contains(i.question.question),isFalse);expect(i.question.options.where((o)=>o==i.question.answer).length,1);}
    await l.saveMethod('de-a1-01',5);await l.saveMethod('de-a1-02',8);
    expect(l.inspectProgress(l.exportProgress()).methodScores,{'de-a1-01':5,'de-a1-02':8});
  });
  testWidgets('method library opens second chapter', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:MethodLibraryPage(l:l)));await tester.pumpAndSettle();
    final target=find.text('افتح الفصل 2');
    await tester.scrollUntilVisible(target.hitTestable(),140,scrollable:find.byType(Scrollable).first);await tester.pumpAndSettle();
    await tester.tap(target.hitTestable());await tester.pumpAndSettle();
    expect(find.text('حروفي وأرقامي'),findsOneWidget);expect(find.text('1. الحروف وأسماء الحروف'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });

  test('media scripts and thinking missions have valid answer keys', () async {
    expect(mediaEpisodes.length,2);
    for(final episode in mediaEpisodes){
      expect(episode.lines.length,5);
      expect(episode.questions.length,3);
      for(final q in episode.questions)expect(q.options.where((o)=>o==q.answer).length,1);
    }
    expect(logicQuests.map((q)=>q.level).toSet(),Learning.levels.toSet());
    for(final q in logicQuests){expect(q.correct,inInclusiveRange(0,q.choices.length-1));expect(q.choices.toSet().length,3);expect(q.reason,isNotEmpty);}
    for(final i in [1,2])expect((await rootBundle.load('assets/media/lesson-$i.mp4')).lengthInBytes,greaterThan(10000));
  });
  testWidgets('media studio filter shows only chosen format',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    await tester.pumpWidget(MaterialApp(home:MediaStudioPage(l:l)));await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip,'فيديو'));await tester.pumpAndSettle();
    expect(find.text('شاهد الدرس'),findsWidgets);expect(find.text('استمع للحلقة'),findsNothing);
    expect(tester.takeException(),isNull);
  });

  testWidgets('media studio opens podcast with independently toggled transcript', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:MediaStudioPage(l:l)));await tester.pumpAndSettle();
    await tester.tap(find.text('استمع للحلقة').first);await tester.pumpAndSettle();
    expect(find.byType(PodcastPage),findsOneWidget);
    expect(find.text(mediaEpisodes.first.lines.first[0]),findsNothing);
    await tester.scrollUntilVisible(find.text('إظهار النص الألماني'),120);await tester.tap(find.text('إظهار النص الألماني'));await tester.pumpAndSettle();
    expect(find.text(mediaEpisodes.first.lines.first[0]),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
  testWidgets('logic mission opens original reasoning challenge', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:QuestLibrary(l:l)));await tester.pumpAndSettle();
    await tester.tap(find.text('حلّ المهمة').first);await tester.pumpAndSettle();
    expect(find.byType(BrainRound),findsOneWidget);expect(find.text(logicQuests.first.story),findsOneWidget);
    expect(tester.takeException(),isNull);
  });

  test('weekly challenge counts distinct mastered lesson IDs and ignores future or prior weeks',()async{
    final l=await Learning.load(),a=l.units.first,b=l.units.firstWhere((u)=>u.id!=l.units.first.id);
    final now=DateTime(2026,12,12);
    expect(clubWeekStart(now),DateTime(2026,12,7));
    l.finish(a,a.steps.length,now:DateTime(2026,12,7));
    l.finish(a,a.steps.length,now:DateTime(2026,12,8));
    l.finish(b,b.steps.length,now:DateTime(2026,12,13));
    expect(weeklyLessonIds(l,now:now),{a.id});
    expect(weeklyLessonIds(l,now:DateTime(2026,12,14)),isEmpty);
    expect(clubTopics.map((t)=>t.level).toSet(),Learning.levels.toSet());
    for(final t in clubTopics){expect(t.prompts.length,4);expect(t.checks.length,3);}
  });
  testWidgets('level club opens local interactive classroom and self assessment', (tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:ClubsPage(l:l,session:CloudBackupApi())));await tester.pumpAndSettle();
    final chip=find.widgetWithText(ChoiceChip,'B2');
    await tester.scrollUntilVisible(chip.hitTestable(),160,scrollable:find.byType(Scrollable).first);await tester.pumpAndSettle();await tester.tap(chip.hitTestable());await tester.pumpAndSettle();
    final button=find.text('ادخل الصف التدريبي');
    await tester.scrollUntilVisible(button.hitTestable(),160,scrollable:find.byType(Scrollable).first);await tester.pumpAndSettle();await tester.tap(button.hitTestable());await tester.pumpAndSettle();
    expect(find.byType(ClubPracticePage),findsOneWidget);
    expect(find.text('العمل من المنزل'),findsOneWidget);
    expect(find.text(clubTopics[3].prompts.first),findsOneWidget);
    for(int i=0;i<3;i++){final next=find.text('السؤال التالي');await tester.ensureVisible(next);await tester.pumpAndSettle();await tester.tap(next.hitTestable());await tester.pumpAndSettle();}
    final model=find.text('قارن بالنموذج');await tester.ensureVisible(model);await tester.pumpAndSettle();await tester.tap(model.hitTestable());await tester.pumpAndSettle();
    expect(find.text('نموذج ممكن للمحادثة'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });

  test('partner chat is unavailable without explicit pilot flags and authentication',()async{
    final api=CloudBackupApi();
    expect(CloudBackupApi.communityPilot,isFalse);
    expect(CloudBackupApi.chatPilot,isFalse);
    expect(await api.canChat(1),isFalse);
    await expectLater(api.sendMessage(1,'Hallo!'),throwsArgumentError);
    await expectLater(api.messages(1),throwsStateError);
  });
  testWidgets('conversation poll only refreshes visible enabled screens and disposes',(tester)async{
    bool visible=false;int count=0;
    final poll=ConversationPoll(refresh:()async{count++;},visible:()=>visible,interval:const Duration(seconds:2));
    poll.setEnabled(true);
    await tester.pump(const Duration(seconds:2));expect(count,0);
    visible=true;await tester.pump(const Duration(seconds:2));expect(count,1);
    poll.setEnabled(false);await tester.pump(const Duration(seconds:4));expect(count,1);
    poll.setEnabled(true);await tester.pump(const Duration(seconds:2));expect(count,2);
    poll.dispose();await tester.pump(const Duration(seconds:4));expect(count,2);
  });

  testWidgets('closed chat never displays fake messages or an enabled composer',(tester)async{
    await tester.pumpWidget(MaterialApp(home:PartnerChatPage(api:CloudBackupApi(),threadId:1,username:'test_partner')));
    await tester.pumpAndSettle();
    expect(find.text('المحادثة غير متاحة لهذا الحساب في التجربة المغلقة.'),findsOneWidget);
    expect(find.byType(TextField),findsNothing);
    expect(find.byTooltip('إرسال'),findsNothing);
    expect(tester.takeException(),isNull);
  });

  test('achievement rewards derive from genuine distinct mastery and assessment scores',()async{
    final l=await Learning.load(),now=DateTime(2026,12,12);
    expect(achievements(l,now:now).where((a)=>a.earned),isEmpty);
    final u=l.units.first;
    expect(l.finish(u,u.steps.length,now:now),isTrue);
    expect(l.finish(u,u.steps.length,now:now),isTrue);
    expect(achievements(l,now:now).first.earned,isTrue);
    expect(achievements(l,now:now)[1].current,1);
    await l.saveExam('A1-1',15);await l.saveExam('A1-1',18);
    expect(achievements(l,now:now)[5].current,1);
    await l.saveExam('A1-2',15);
    expect(achievements(l,now:now)[5].earned,isTrue);
    await l.saveMethod('de-a1-01',7);await l.saveMethod('de-a1-02',7);
    expect(achievements(l,now:now)[6].earned,isTrue);
    expect(achievements(l,now:now).firstWhere((a)=>a.title=='تحدي الأسبوع').current,1);
    expect(achievements(l,now:DateTime(2026,12,14)).firstWhere((a)=>a.title=='تحدي الأسبوع').current,0);
  });
  testWidgets('closed community profile shows explicit access state without exposing data',(tester)async{
    await tester.pumpWidget(MaterialApp(home:ConnectPilotPage(api:CloudBackupApi())));await tester.pumpAndSettle();
    expect(find.text('المجتمع غير متاح لهذا الحساب في التجربة المغلقة.'),findsOneWidget);
    expect(find.byType(TextField),findsNothing);
    expect(find.text('إرسال طلب إضافة'),findsNothing);
    expect(tester.takeException(),isNull);
  });

  testWidgets('rewards shows only earned achievement from learner progress',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    final u=l.units.first;l.finish(u,u.steps.length);
    await tester.pumpWidget(MaterialApp(home:RewardsPage(l:l)));await tester.pumpAndSettle();
    expect(find.text('كل خطوة إنجاز'),findsOneWidget);
    expect(find.text('الخطوة الأولى'),findsOneWidget);
    expect(find.text('تم الإنجاز'),findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip,'المكتسبة'));await tester.pumpAndSettle();
    expect(find.text('الخطوة الأولى'),findsOneWidget);expect(find.text('رحلة المعرفة'),findsNothing);
    await tester.tap(find.text('الخطوة الأولى'));await tester.pumpAndSettle();
    expect(find.text('أتقن درسًا واحدًا'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });

  test('interactive city paths and shopping missions are solvable at every level',(){
    expect(routeMissions.map((m)=>m.level).toSet(),Learning.levels.toSet());
    expect(shopMissions.map((m)=>m.level).toSet(),Learning.levels.toSet());
    for(final m in routeMissions){
      final board=RouteBoard(m);
      expect(m.path.length,m.instructions.length+1);
      expect(board.move(board.position),isFalse);
      for(final p in m.path.skip(1)){expect(board.adjacent(p),isTrue);expect(board.move(p),isTrue);}
      expect(board.complete,isTrue);
      expect(board.position,m.path.last);
      expect(board.errors,0);
    }
    for(final m in shopMissions){
      final basket=ShopBasket(m);
      expect(basket.correct,isFalse);
      for(final e in m.required.entries){basket.change(e.key,e.value);}
      expect(basket.remaining,greaterThanOrEqualTo(0));
      expect(basket.correct,isTrue);
      basket.change(m.required.keys.first,1);
      expect(basket.correct,isFalse);
    }
  });
  test('delivery puzzles are solvable within budget and enforce pickup and obstacles',(){
    for(final m in deliveryMissions){
      final seen=<String>{};final queue=<(int,bool,int)>[(m.start,false,0)];bool solved=false;
      while(queue.isNotEmpty){
        final (p,loaded,steps)=queue.removeAt(0);
        if(loaded&&p==m.destination){solved=true;break;}
        if(steps>=m.budget||!seen.add('$p/$loaded'))continue;
        for(int n=0;n<16;n++){
          if(!m.blocked.contains(n)&&((p~/4-n~/4).abs()+(p%4-n%4).abs()==1))queue.add((n,loaded||n==m.pickup,steps+1));
        }
      }
      expect(solved,isTrue,reason:m.title);
    }
    final b=DeliveryBoard(deliveryMissions.first);
    expect(b.move(15),isFalse);expect(b.moves,0);expect(b.visited,isEmpty);
    for(final n in [13,14,15])expect(b.move(n),isTrue);
    expect(b.delivered,isFalse);expect(b.loaded,isFalse);expect(b.visited.contains(12),isTrue);
    expect(b.move(11),isTrue);expect(b.move(7),isTrue);expect(b.move(6),isTrue);expect(b.move(2),isTrue);
    expect(b.loaded,isTrue);expect(b.move(6),isTrue);expect(b.move(7),isTrue);expect(b.move(11),isTrue);
    expect(b.exhausted,isTrue);expect(b.move(15),isFalse);
  });

  test('delivery results retain best valid route and survive backup',()async{
    final l=await Learning.load();
    await l.saveDelivery('bread',10);await l.saveDelivery('bread',9);await l.saveDelivery('bread',10);
    expect(l.deliveryBest['bread'],9);
    await expectLater(l.saveDelivery('bread',8),throwsArgumentError);
    await expectLater(l.saveDelivery('unknown',10),throwsArgumentError);
    await l.saveDelivery('books',11);await l.saveDelivery('station',11);
    expect(achievements(l).firstWhere((a)=>a.title=='ساعي المدينة').earned,isTrue);
    final restored=await Learning.load();expect(restored.deliveryBest,l.deliveryBest);
    final candidate=l.inspectProgress(l.exportProgress());expect(candidate.deliveryBest,l.deliveryBest);
    final raw=jsonDecode(l.exportProgress()) as Map<String,dynamic>;
    (raw['data'] as Map)['deliveryBest']={'bread':1};
    expect(()=>l.inspectProgress(jsonEncode(raw)),throwsFormatException);
  });

  testWidgets('delivery game moves and completes an actual route',(tester)async{
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    final shot=GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key:shot,child:MaterialApp(theme:ThemeData(fontFamily:'NotoSansArabic',fontFamilyFallback:const ['NotoSans']),home:const DeliveryGamePage())));await tester.pumpAndSettle();
    await capture(tester,shot,'35-delivery-quest');
    expect(find.text('Bäckerei'),findsOneWidget);expect(find.text('Haus'),findsOneWidget);
    expect(find.byKey(const ValueKey('delivery-vehicle')),findsOneWidget);
    final initialVehicle=tester.widget<AnimatedPositioned>(find.byKey(const ValueKey('delivery-vehicle')));
    expect(initialVehicle.left,0);expect(initialVehicle.top,greaterThan(0));
    for(final n in [8,4,0,1,2,3,7,11,15]){
      final tile=find.byKey(ValueKey('delivery-cell-$n'));
      await tester.ensureVisible(tile);await tester.tap(tile);await tester.pumpAndSettle();
    }
    final endVehicle=tester.widget<AnimatedPositioned>(find.byKey(const ValueKey('delivery-vehicle')));
    expect(endVehicle.left,greaterThan(0));expect(endVehicle.top,initialVehicle.top);
    await tester.ensureVisible(find.text('أحسنت! أوصلت الطرد بنجاح.'));await tester.pumpAndSettle();
    await capture(tester,shot,'36-delivery-completed');
    expect(find.text('أحسنت! أوصلت الطرد بنجاح.'),findsOneWidget);expect(tester.takeException(),isNull);
  });

  testWidgets('city game moves player across actual tiles and gives feedback',(tester)async{
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    final shot=GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key:shot,child:const MaterialApp(home:CityRouteGame(level:'A1'))));await tester.pumpAndSettle();
    await tester.tap(find.text('إظهار التعليمات الألمانية'));await tester.pumpAndSettle();
    expect(find.text('Geh nach rechts.'),findsOneWidget);
    await capture(tester,shot,'34-city-route-game');
    for(final cell in [3,7,4,5]){
      final tile=find.byKey(ValueKey('route-cell-$cell'));
      await tester.ensureVisible(tile);await tester.pumpAndSettle();await tester.tap(tile.hitTestable());await tester.pumpAndSettle();
    }
    expect(find.text('وصلت! أحسنت تنفيذ التعليمات.'),findsOneWidget);
    expect(find.text('3 / 3 خطوات صحيحة · 1 محاولات غير صحيحة'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
  testWidgets('market game adds quantities and validates basket',(tester)async{
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home:MarketGame(level:'A1')));await tester.pumpAndSettle();
    for(final i in [0,2,2]){
      final key=find.byKey(ValueKey('shop-plus-$i'));
      await tester.ensureVisible(key);await tester.pumpAndSettle();await tester.tap(key.hitTestable());await tester.pumpAndSettle();
    }
    expect(find.text('المتبقي: 1 €'),findsOneWidget);
    final button=find.text('تحقق من الطلب');
    await tester.scrollUntilVisible(button.hitTestable(),150,scrollable:find.byType(Scrollable).first);await tester.pumpAndSettle();await tester.tap(button.hitTestable());await tester.pumpAndSettle();
    expect(find.text('أحسنت! نفذت قائمة التسوق دون تجاوز الميزانية.'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
}
