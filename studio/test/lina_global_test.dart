import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/main.dart';
import 'package:studio/learning.dart';
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  testWidgets('Arabic home exposes direct global course and camera shortcuts',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    l.started=true;l.nativeLanguage='ar';
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(KhutwaApp(learning:l));await tester.pumpAndSettle();
    Future<void> tapShortcut(String id)async{
      final f=find.byKey(ValueKey('home-action:$id'));
      if(f.evaluate().isEmpty)await tester.scrollUntilVisible(f,120,scrollable:find.byType(Scrollable).first);
      await tester.ensureVisible(f);await tester.pumpAndSettle();
      await tester.tap(f);await tester.pumpAndSettle();
    }
    await tapShortcut('global');
    expect(find.byType(LinaGlobalPage),findsOneWidget);
    // The route is nested in the localized Directionality/Scaffold. Pop the
    // actual enclosing navigator instead of assuming a platform back icon.
    Navigator.of(tester.element(find.byType(LinaGlobalPage))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(LinaGlobalPage),findsNothing);
    await tapShortcut('camera');
    expect(find.byType(AcademyCameraPage),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
  test('eight dialogues contain 24 localized turns and preserve independent scores',()async{
    final l=await Learning.load(),lesson=linaGlobalLessons.first;
    expect(linaGlobalDialogues.keys.toSet(),linaGlobalLessons.map((v)=>v.id).toSet());
    expect(linaGlobalDialogues.values.expand((v)=>v).length,24);
    expect(linaGlobalDialogues.values.every((v)=>v.length==3),isTrue);
    for(final turn in linaGlobalDialogues.values.expand((v)=>v)){
      expect(turn.options.toSet().length,3);
      expect(turn.correct,inInclusiveRange(0,2));
      expect(turn.meanings.keys.toSet(),linaGlobalLanguages.keys.toSet());
      expect(turn.meanings.values.every((v)=>v.trim().isNotEmpty),isTrue);
    }
    await saveLinaGlobalDialogue(l,'en',lesson,3);
    await saveLinaGlobalDialogue(l,'en',lesson,1);
    expect(linaGlobalDialogueBest(await Learning.load(),'en',lesson),3);
    expect(linaGlobalDialogueBest(l,'fr',lesson),isNull);
    expect(linaGlobalBest(l,'en',lesson),isNull);
  });
  testWidgets('dialogue offers correction in selected language and locks first answer',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!,lesson=linaGlobalLessons.first;
    await tester.pumpWidget(MaterialApp(home:LinaGlobalDialogue(l:l,language:'en',lesson:lesson)));
    await tester.pumpAndSettle();
    expect(find.text('Interactive conversation'),findsOneWidget);
    final wrong=find.widgetWithText(OutlinedButton,'Um neun Uhr.');
    await tester.tap(wrong);await tester.pumpAndSettle();
    expect(find.text('My name is Lina.'),findsOneWidget);
    expect(tester.widget<OutlinedButton>(wrong).onPressed,isNull);
    expect(tester.takeException(),isNull);
  });
  test('suggested activity follows saved scores without treating missing as completed',()async{
    final l=await Learning.load(),lesson=linaGlobalLessons.first;
    expect(linaGlobalNextMode(l,'en',lesson),LinaGlobalMode.meaning);
    await saveLinaGlobalBest(l,'en',lesson,6);
    expect(linaGlobalNextMode(l,'en',lesson),LinaGlobalMode.writing);
    await saveLinaGlobalBest(l,'en',lesson,6,writing:true);
    await saveLinaGlobalListening(l,'en',lesson,6);
    expect(linaGlobalNextMode(l,'en',lesson),LinaGlobalMode.grammar);
    await saveLinaGlobalGrammar(l,'en',lesson,0);
    expect(linaGlobalNextMode(l,'en',lesson),LinaGlobalMode.grammar);
    expect(linaGlobalModeBest(l,'en',lesson,LinaGlobalMode.grammar),0);
    await saveLinaGlobalGrammar(l,'en',lesson,3);
    expect(linaGlobalNextMode(l,'en',lesson),LinaGlobalMode.dialogue);
    await saveLinaGlobalDialogue(l,'en',lesson,3);
    expect(linaGlobalNextMode(l,'en',lesson),isNull);
    expect(linaGlobalNextMode(l,'fr',lesson),LinaGlobalMode.meaning);
  });
  test('grammar bank covers all eight lessons, with independent language scores',()async{
    final l=await Learning.load(),lesson=linaGlobalLessons.first;
    expect(linaGlobalGrammarItems.keys.toSet(),linaGlobalLessons.map((l)=>l.id).toSet());
    expect(linaGlobalGrammarItems.values.expand((v)=>v).length,24);
    for(final q in linaGlobalGrammarItems.values.expand((v)=>v)){
      expect(q.prompt.contains('___'),isTrue);
      expect(q.options.toSet().length,3);
      expect(q.correct,inInclusiveRange(0,2));
    }
    await saveLinaGlobalGrammar(l,'en',lesson,2);
    await saveLinaGlobalGrammar(l,'en',lesson,1);
    expect(linaGlobalGrammarBest(await Learning.load(),'en',lesson),2);
    expect(linaGlobalGrammarBest(l,'fr',lesson),isNull);
    expect(linaGlobalBest(l,'en',lesson),isNull);
  });
  testWidgets('grammar practice locks the first answer and reveals the correction',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!,lesson=linaGlobalLessons.first;
    await tester.pumpWidget(MaterialApp(home:LinaGlobalGrammar(l:l,language:'en',lesson:lesson)));
    await tester.pumpAndSettle();
    final wrong=find.widgetWithText(OutlinedButton,'heißt');
    expect(find.text('Ich heiße Paul.'),findsNothing);
    await tester.tap(wrong);await tester.pumpAndSettle();
    expect(find.text('Ich heiße Paul.'),findsOneWidget);
    expect(tester.widget<OutlinedButton>(wrong).onPressed,isNull);
    expect(find.text(linaGlobalGrammarNotes[lesson.id]!['en']!),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
  test('global home recommends a lesson until all five practice modes have full marks',()async{
    final l=await Learning.load(),lesson=linaGlobalLessons.first;
    expect(linaGlobalNextLesson(l,'en'),0);
    await saveLinaGlobalBest(l,'en',lesson,6);
    await saveLinaGlobalBest(l,'en',lesson,6,writing:true);
    expect(linaGlobalNextLesson(l,'en'),0);
    await saveLinaGlobalListening(l,'en',lesson,6);
    expect(linaGlobalNextLesson(l,'en'),0);
    await saveLinaGlobalGrammar(l,'en',lesson,3);
    expect(linaGlobalNextLesson(l,'en'),0);
    expect(linaGlobalMastered(l,'en'),0);
    await saveLinaGlobalDialogue(l,'en',lesson,3);
    expect(linaGlobalNextLesson(l,'en'),1);
    expect(linaGlobalMastered(l,'en'),1);
    expect(linaGlobalMastered(l,'fr'),0);
    expect(l.completed,isEmpty);
  });
  testWidgets('non-Arabic learner lands on a localized dashboard with explicit Arabic course access',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    l.started=true;l.nativeLanguage='en';
    await tester.pumpWidget(KhutwaApp(learning:l));await tester.pumpAndSettle();
    expect(find.byType(LinaGlobalHome),findsOneWidget);
    expect(find.text('Suggested activity: Practice'),findsOneWidget);
    final start=find.text('Start or continue practice');
    if(start.evaluate().isEmpty)await tester.scrollUntilVisible(start,100,scrollable:find.byType(Scrollable).first);
    expect(start,findsOneWidget);
    final arabic=find.text('Full course in Arabic');
    await tester.scrollUntilVisible(arabic,150,scrollable:find.byType(Scrollable).first);await tester.ensureVisible(arabic);
    await tester.tap(arabic);await tester.pumpAndSettle();
    expect(find.text('الرئيسية'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
  test('all starter phrases and copy cover every supported language',(){
    expect(linaGlobalLanguages.keys.toSet(),linaGlobalCopy.keys.toSet());
    for(final w in linaGlobalWords){
      expect(w.meanings.keys.toSet(),linaGlobalLanguages.keys.toSet());
      expect(w.meanings.values.every((s)=>s.isNotEmpty),isTrue);
    }
  });
  test('eight lessons cover all locales with unique choices and independent scores',()async{
    final l=await Learning.load();
    expect(linaGlobalLessons.length,8);
    expect(linaGlobalGrammarNotes.keys.toSet(),linaGlobalLessons.map((v)=>v.id).toSet());
    expect(linaGlobalLessons.map((v)=>v.id).toSet().length,8);
    for(final lesson in linaGlobalLessons){
      expect(lesson.titles.keys.toSet(),linaGlobalLanguages.keys.toSet());
      expect(linaGlobalGrammarNotes[lesson.id]!.keys.toSet(),linaGlobalLanguages.keys.toSet());
      expect(linaGlobalGrammarNotes[lesson.id]!.values.every((v)=>v.isNotEmpty),isTrue);
      expect(lesson.words.length,6);
      for(final lang in linaGlobalLanguages.keys){
        expect(lesson.words.map((w)=>w.meanings[lang]).toSet().length,6);
        expect(lesson.words.every((w)=>w.meanings[lang]?.isNotEmpty==true),isTrue);
      }
    }
    await saveLinaGlobalBest(l,'en',linaGlobalLessons.first,5);
    await saveLinaGlobalBest(l,'en',linaGlobalLessons.first,2);
    expect(linaGlobalBest(await Learning.load(),'en',linaGlobalLessons.first),5);
    expect(linaGlobalBest(l,'fr',linaGlobalLessons.first),isNull);
    expect(linaGlobalBest(l,'en',linaGlobalLessons[1]),isNull);
    expect(l.completed,isEmpty);
  });
  test('writing accepts German keyboard substitutions and stores a separate score',()async{
    final l=await Learning.load(),lesson=linaGlobalLessons.first;
    expect(linaGlobalAcceptsWriting(lesson.words[2],'Wie heissen Sie?'),isTrue);
    expect(linaGlobalAcceptsWriting(lesson.words[2],''),isFalse);
    expect(linaGlobalAcceptsWriting(lesson.words[2],'Wie geht es Ihnen?'),isFalse);
    await saveLinaGlobalBest(l,'en',lesson,4,writing:true);
    expect(linaGlobalBest(l,'en',lesson),isNull);
    expect(linaGlobalBest(await Learning.load(),'en',lesson,writing:true),4);
  });
  testWidgets('international writing hides the answer until recall or skip',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    await l.prefs.setString(linaGlobalLanguageKey,'en');
    await tester.pumpWidget(MaterialApp(home:LinaGlobalPage(l:l)));await tester.pumpAndSettle();
    final begin=find.text('Recall and write in German');
    await tester.scrollUntilVisible(begin,200,scrollable:find.byType(Scrollable).first);await tester.ensureVisible(begin);
    await tester.tap(begin);await tester.pumpAndSettle();
    expect(find.text('Guten Morgen!'),findsNothing);
    final skip=find.text('I don’t remember');
    await tester.scrollUntilVisible(skip,150,scrollable:find.byType(Scrollable).first);await tester.ensureVisible(skip);
    await tester.tap(skip);await tester.pumpAndSettle();
    expect(find.text('Guten Morgen!'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
  testWidgets('language choice changes starter explanations and persists',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    await tester.pumpWidget(MaterialApp(home:LinaGlobalPage(l:l)));await tester.pumpAndSettle();
    await tester.tap(find.text('English'));await tester.pumpAndSettle();
    expect(find.text('Learn German'),findsOneWidget);
    final meaning=find.text('Good morning!');
    if(meaning.evaluate().isEmpty)await tester.scrollUntilVisible(meaning,120,scrollable:find.byType(Scrollable).first);
    await tester.ensureVisible(meaning);await tester.pumpAndSettle();
    expect(meaning,findsOneWidget);
    expect(linaGlobalLanguage(l),'en');
    expect(l.completed,isEmpty);
  });
  test('device language is offered before setup without replacing a saved choice',()async{
    final l=await Learning.load();
    expect(linaGlobalLanguage(l,initialLocale:'fr'),'fr');
    expect(linaGlobalLanguage(l,initialLocale:'xx'),'en');
    await l.prefs.setString(linaGlobalLanguageKey,'tr');
    expect(linaGlobalLanguage(l,initialLocale:'fr'),'tr');
  });
  testWidgets('global entry can open before Arabic onboarding',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    await tester.pumpWidget(KhutwaApp(learning:l));await tester.pumpAndSettle();
    await tester.tap(find.text('Learn German · Sprache wählen'));await tester.pumpAndSettle();
    expect(find.byType(LinaGlobalPage),findsOneWidget);
    expect(l.started,isFalse);
    expect(tester.takeException(),isNull);
  });
  testWidgets('listening hides German phrase and unlocks choices only after playback',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    final lesson=linaGlobalLessons.first;
    final heard=<String>[];
    await tester.pumpWidget(MaterialApp(home:LinaGlobalListening(l:l,language:'en',lesson:lesson,
      playOverride:(s)async{heard.add(s);return true;})));
    await tester.pumpAndSettle();
    expect(find.text('Guten Morgen!'),findsNothing);
    final answer=find.widgetWithText(OutlinedButton,'Good morning!');
    expect(tester.widget<OutlinedButton>(answer).onPressed,isNull);
    await tester.tap(find.text('Listen'));await tester.pumpAndSettle();
    expect(heard,['Guten Morgen!']);
    expect(tester.widget<OutlinedButton>(answer).onPressed,isNotNull);
    await tester.tap(answer);await tester.pumpAndSettle();
    expect(find.text('Guten Morgen!'),findsOneWidget);
    expect(find.text('Correct!'),findsOneWidget);
    await tester.tap(find.text('Next'));await tester.pumpAndSettle();
    expect(find.text('Guten Morgen!'),findsNothing);
    expect(tester.takeException(),isNull);
  });
  test('listening scores are independent of written and choice scores',()async{
    final l=await Learning.load(),lesson=linaGlobalLessons.first;
    await saveLinaGlobalListening(l,'fr',lesson,4);
    expect(linaGlobalListeningBest(await Learning.load(),'fr',lesson),4);
    expect(linaGlobalBest(l,'fr',lesson),isNull);
    expect(linaGlobalBest(l,'fr',lesson,writing:true),isNull);
    expect(linaGlobalListeningBest(l,'en',lesson),isNull);
  });
  test('global recall uses language-specific due dates and prioritizes forgotten cards',()async{
    final l=await Learning.load(),lesson=linaGlobalLessons.first,day=DateTime(2027,1,1);
    expect(linaGlobalDue(l,'en',now:day),isEmpty);
    await saveLinaGlobalBest(l,'en',lesson,3);
    final due=linaGlobalDue(l,'en',now:day);
    expect(due.length,6);
    final known=due.first,forgotten=due[1];
    await linaGlobalRate(l,'en',known,true,now:day);
    await linaGlobalRate(l,'en',forgotten,false,now:day);
    expect(linaGlobalSchedule(l,'en',known),(stage:1,due:'2027-01-02'));
    expect(linaGlobalDue(l,'en',now:day).first.id,forgotten.id);
    expect(linaGlobalDue(l,'en',now:day).any((c)=>c.id==known.id),isFalse);
    await expectLater(linaGlobalRate(l,'en',known,true,now:day),throwsStateError);
    expect(linaGlobalDue(l,'fr',now:day),isEmpty);
    final restored=await Learning.load();
    await linaGlobalRate(restored,'en',known,true,now:DateTime(2027,1,2));
    expect(linaGlobalSchedule(restored,'en',known),(stage:2,due:'2027-01-05'));
    expect(restored.completed,isEmpty);
  });
  test('friend filters keep accepted, incoming and outgoing requests distinct',(){
    final rows=<SocialRow>[{'state':'accepted'},{'state':'pending','incoming':true},{'state':'pending','incoming':false},{'state':'declined'}];
    expect(linaFilterFriends(rows,0).length,4);
    for(final i in [1,2,3])expect(linaFilterFriends(rows,i),[rows[i-1]]);
  });
}
