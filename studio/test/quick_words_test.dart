import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('every lesson and reading offers a distinct set of three and due words have priority',()async{
    final l=await Learning.load();
    for(final unit in l.units){
      final cards=quickRound(l,unit);
      expect(cards.map((c)=>c.de).toSet().length,3,reason:unit.id);
      expect(cards.every((c)=>c.unit.id==unit.id&&c.ar.trim().isNotEmpty),isTrue);
    }
    final cafe=l.byId('cafe')!;
    final key=quickRound(l,cafe).first.key;
    await l.prefs.setString(key,'2020-01-01');
    expect(quickRound(l,l.byId('greetings')!).first.key,key);
    expect(quickRound(l,l.byId('greetings')!,includeDue:false).first.key,isNot(key));
  });
  testWidgets('forgotten word is saved for review today',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    final key=quickRound(l,l.next)[1].key;
    await tester.pumpWidget(MaterialApp(home:QuickWords(l:l)));
    for(final label in ['الكلمة التالية','الكلمة التالية','اختبر ذاكرتي','أول حرف','نسيت، أرني الكلمة']){
      await tester.ensureVisible(find.text(label));await tester.pumpAndSettle();
      await tester.tap(find.text(label));await tester.pumpAndSettle();
    }
    expect(l.prefs.getString(key),Learning.date(DateTime.now()));
    expect(tester.takeException(),isNull);
  });
}
