import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/main.dart';
import 'package:studio/learning.dart';

ListeningSession sample()=>ListeningSession({
  'title':'في المحطة','subtitle':'Am Bahnhof','level':'A1','audio':'sound/fsi-1.mp3',
  'art':'art/A1-01.webp','pairs':[
    {'de':'Guten Morgen!','ar':'صباح الخير'},
    {'de':'Wo ist der Bahnhof?','ar':'أين المحطة؟'},
  ],
});
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('media phrase is a single persistent review card across sources',()async{
    final l=await Learning.load();
    const de='Guten Morgen!',ar='صباح الخير';
    final id=linaMediaPhraseId(de,ar);
    expect(linaMediaPhraseId(' $de ',ar),id);
    await toggleLinaMediaPhrase(l,de,ar);
    final restored=await Learning.load();
    final card=restored.allWords.singleWhere((w)=>w.id==id);
    expect(card.german,de);expect(card.arabic,ar);
    expect(restored.wordsDue(DateTime(2027,1,2)).any((w)=>w.id==id),isTrue);
    restored.rate(card,true,now:DateTime(2027,1,2));
    await restored.save();
    await toggleLinaMediaPhrase(restored,de,ar);
    final again=await Learning.load();
    expect(again.replyCards.containsKey(id),isFalse);
    expect(again.cards.containsKey(id),isFalse);
    expect(again.completed,isEmpty);
    expect(again.attempted,0);
  });
  test('catalog filters by level, format and bilingual transcript and retains linked sources',()async{
    final l=await Learning.load();
    final catalog=LinaMediaCatalog([sample()],[
      const IllustratedVideoLesson('المحطة','Bahnhof','A1','art/A1-01.webp','video/test.mp4',0),
      const IllustratedVideoLesson('غير مطابق','Invalid','A1','art/A1-01.webp','video/bad.mp4',9),
    ]);
    final entries=linaMediaEntries(l,catalog);
    final audio=entries.singleWhere((e)=>e.kind==LinaMediaKind.audio);
    expect(linaMediaMatches(audio,'A1',LinaMediaKind.audio,'bahnhof'),isTrue);
    expect(linaMediaMatches(audio,'all',null,'أين المحطة'),isTrue);
    expect(linaMediaMatches(audio,'B1',null,''),isFalse);
    expect(linaMediaMatches(audio,'A1',LinaMediaKind.video,''),isFalse);
    expect(entries.where((e)=>e.kind==LinaMediaKind.video).length,1);
    expect(audio.open(),isA<ListeningPage>());
    expect(entries.any((e)=>e.kind==LinaMediaKind.story),isTrue);
    expect(entries.any((e)=>e.kind==LinaMediaKind.radio),isTrue);
  });
  testWidgets('listening transcript can hide translation and save a phrase without audio playback',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    tester.view.physicalSize=const Size(390,844);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:ListeningPage(session:sample(),l:l)));
    await tester.pumpAndSettle();
    Future<void> tap(Finder f)async{
      if(f.evaluate().isEmpty)await tester.scrollUntilVisible(f,120,scrollable:find.byType(Scrollable).first);
      final one=f.first;
      await Scrollable.ensureVisible(tester.element(one),alignment:.35);await tester.pumpAndSettle();
      expect(one.hitTestable(),findsOneWidget);
      await tester.tap(one);await tester.pumpAndSettle();
    }
    await tap(find.text('إظهار الترجمة العربية'));
    expect(find.text('صباح الخير'),findsNothing);
    await tap(find.text('احفظ العبارة للمراجعة'));
    expect(l.replyCards.containsKey(linaMediaPhraseId('Guten Morgen!','صباح الخير')),isTrue);
    expect(l.attempted,0);
    expect(tester.takeException(),isNull);
  });
}
