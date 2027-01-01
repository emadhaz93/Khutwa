import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/main.dart';
import 'package:studio/learning.dart';
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('all starter phrases and copy cover every supported language',(){
    expect(linaGlobalLanguages.keys.toSet(),linaGlobalCopy.keys.toSet());
    for(final w in linaGlobalWords){
      expect(w.meanings.keys.toSet(),linaGlobalLanguages.keys.toSet());
      expect(w.meanings.values.every((s)=>s.isNotEmpty),isTrue);
    }
  });
  test('five lessons cover all locales with unique choices and independent scores',()async{
    final l=await Learning.load();
    expect(linaGlobalLessons.length,5);
    expect(linaGlobalLessons.map((v)=>v.id).toSet().length,5);
    for(final lesson in linaGlobalLessons){
      expect(lesson.titles.keys.toSet(),linaGlobalLanguages.keys.toSet());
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
  testWidgets('language choice changes starter explanations and persists',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    await tester.pumpWidget(MaterialApp(home:LinaGlobalPage(l:l)));await tester.pumpAndSettle();
    await tester.tap(find.text('English'));await tester.pumpAndSettle();
    expect(find.text('Learn German'),findsOneWidget);
    expect(find.text('Good morning!'),findsOneWidget);
    expect(linaGlobalLanguage(l),'en');
    expect(l.completed,isEmpty);
  });
  test('friend filters keep accepted, incoming and outgoing requests distinct',(){
    final rows=<SocialRow>[{'state':'accepted'},{'state':'pending','incoming':true},{'state':'pending','incoming':false},{'state':'declined'}];
    expect(linaFilterFriends(rows,0).length,4);
    for(final i in [1,2,3])expect(linaFilterFriends(rows,i),[rows[i-1]]);
  });
}
