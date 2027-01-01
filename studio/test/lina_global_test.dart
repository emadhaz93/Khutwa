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
