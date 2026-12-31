import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/main.dart';
import 'package:studio/learning.dart';
void main(){
 TestWidgetsFlutterBinding.ensureInitialized();
 setUp(()=>SharedPreferences.setMockInitialValues({}));
 test('matches known German terms without matching substrings',()async{
   final l=await Learning.load();
   expect(linaCameraNormalize('GUTEN! Morgen.'),'guten morgen');
   final word=l.units.expand((u)=>u.words).firstWhere((r)=>r.length>=2&&linaCameraNormalize(r.first).length>3);
   expect(linaCameraMatches(l,word.first).any((w)=>w.german==word.first),isTrue);
   expect(linaCameraMatches(l,'zzzzqwxzzzz'),isEmpty);
 });
 testWidgets('camera page offers local typed fallback',(tester)async{
   final l=(await tester.runAsync(()=>Learning.load()))!;
   await tester.pumpWidget(MaterialApp(home:AcademyCameraPage(l:l)));await tester.pumpAndSettle();
   expect(find.text('التقط صورة'),findsOneWidget);
   await tester.enterText(find.byType(TextField),'Guten Morgen');await tester.pumpAndSettle();
   expect(tester.takeException(),isNull);
 });
}
