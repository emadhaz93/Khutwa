import 'dart:async';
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
 testWidgets('slow native OCR releases the input and ignores a late result',(tester)async{
   final l=(await tester.runAsync(()=>Learning.load()))!;
   final pending=Completer<String>();
   final messenger=TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
   messenger.setMockMethodCallHandler(linaOcrChannel,(_)=>pending.future);
   addTearDown(()=>messenger.setMockMethodCallHandler(linaOcrChannel,null));
   await tester.pumpWidget(MaterialApp(home:AcademyCameraPage(l:l)));await tester.pumpAndSettle();
   final button=find.text('جرّب صورة تعليمية جاهزة');
   await tester.ensureVisible(button);await tester.tap(button);await tester.pump();
   expect(tester.widget<TextField>(find.byType(TextField)).enabled,isFalse);
   await tester.pump(linaOcrTimeout+const Duration(seconds:1));await tester.pump();
   expect(find.textContaining('استغرقت قراءة الصورة وقتًا طويلًا'),findsOneWidget);
   expect(tester.widget<TextField>(find.byType(TextField)).enabled,isTrue);
   await tester.enterText(find.byType(TextField),'Danke');await tester.pump();
   pending.complete('Guten Morgen');await tester.pumpAndSettle();
   expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,'Danke');
   expect(tester.takeException(),isNull);
 });
 testWidgets('sample uses native OCR channel and displays recognized words',(tester)async{
   final l=(await tester.runAsync(()=>Learning.load()))!;
   final messenger=TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
   messenger.setMockMethodCallHandler(linaOcrChannel,(call)async{expect(call.method,'sample');return 'Guten Morgen';});
   addTearDown(()=>messenger.setMockMethodCallHandler(linaOcrChannel,null));
   await tester.pumpWidget(MaterialApp(home:AcademyCameraPage(l:l)));await tester.pumpAndSettle();
   final button=find.text('جرّب صورة تعليمية جاهزة');await tester.ensureVisible(button);await tester.tap(button);await tester.pumpAndSettle();
   expect(find.textContaining('تم استخراج النص'),findsOneWidget);
   expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,'Guten Morgen');
 });
}
