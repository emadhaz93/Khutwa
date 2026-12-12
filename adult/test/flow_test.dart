import 'dart:io';
import 'dart:ui' as ui;
import 'package:adult/main.dart';
import 'package:adult/cases.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
Future<void> capture(WidgetTester t,GlobalKey key,String name)async{
 await t.pumpAndSettle();
 final b=key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
 await t.runAsync(()async{final img=await b.toImage(pixelRatio:2);final data=await img.toByteData(format:ui.ImageByteFormat.png);await Directory('evidence').create(recursive:true);await File('evidence/$name.png').writeAsBytes(data!.buffer.asUint8List());img.dispose();});
}
void main(){
 TestWidgetsFlutterBinding.ensureInitialized();
 setUpAll(()async{for(final family in ['NotoSansArabic','NotoSans']){final loader=FontLoader(family);for(final weight in ['Regular','Bold']){loader.addFont(rootBundle.load('assets/fonts/$family-$weight.ttf'));}await loader.load();}final icons=FontLoader('MaterialIcons');icons.addFont(File('assets/fonts/MaterialIcons-Regular.otf').readAsBytes().then(ByteData.sublistView));await icons.load();});
 setUp(()=>SharedPreferences.setMockInitialValues({}));
 test('repair prompts exist on subsequent turns and are distinct',(){for(final c in cases){expect(c.steps.skip(1).any((s)=>s.repairLine!=null),isTrue);for(final s in c.steps){if(s.repairLine!=null)expect(s.repairLine,isNot(s.line));}}});
 test('authored cases have valid choices, writing and explanation',(){expect(cases.length,3);for(final c in cases){expect(c.steps.length,5);expect(c.steps.any((s)=>s.writing),isTrue);for(final s in c.steps){expect(s.matches(s.answer),isTrue);expect(s.matches('xyz'),isFalse);if(!s.writing)expect(s.options.where(s.matches).length,1);expect(s.feedback,isNotEmpty);}}});
 test('best result persists and does not decrease',()async{final prefs=await SharedPreferences.getInstance();final p=Progress(prefs);await p.record(cases.first,4);await p.record(cases.first,2);expect(Progress(prefs).best[cases.first.id],4);});
 testWidgets('complete real scenario, correction and save',(t)async{
  t.view.physicalSize=const Size(390,844);t.view.devicePixelRatio=1;addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
  const channel=MethodChannel('flutter_tts');
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel,(_)async=>1);
  addTearDown(()=>TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel,null));
  final p=Progress(await SharedPreferences.getInstance()),key=GlobalKey();
  await t.pumpWidget(RepaintBoundary(key:key,child:AdultApp(store:p)));await t.pumpAndSettle();await capture(t,key,'01-home');
  await t.tap(find.text('ابدأ المحاكاة'));await t.pumpAndSettle();await capture(t,key,'02-brief');
  await t.tap(find.text('ادخل الحوار'));await t.pumpAndSettle();await capture(t,key,'03-session');
  final c=cases.first;
  for(int i=0;i<c.steps.length;i++){final s=c.steps[i];if(i==1){expect(find.text(s.repairLine!),findsOneWidget);expect(find.text(s.line),findsNothing);}if(s.writing){await t.ensureVisible(find.byType(TextField));await t.pumpAndSettle();await t.enterText(find.byType(TextField),s.answer);t.testTextInput.hide();}else{final chosen=i==0?s.options.firstWhere((o)=>!s.matches(o)):s.answer;expect(find.text(chosen),findsOneWidget,reason:'question ${i+1}');await t.ensureVisible(find.text(chosen));await t.pumpAndSettle();await t.tap(find.text(chosen));}
   await t.pumpAndSettle();expect(t.widget<FilledButton>(find.widgetWithText(FilledButton,'تحقق من ردك')).onPressed,isNotNull);await t.tap(find.text('تحقق من ردك'));await t.pumpAndSettle();if(i==0){expect(find.text('صياغة مقترحة'),findsOneWidget);await capture(t,key,'04-feedback');}
   await t.tap(find.text(i==c.steps.length-1?'احفظ النتيجة':'تابع الحوار'));await t.pumpAndSettle();}
  expect(p.best[c.id],4);expect(Progress(await SharedPreferences.getInstance()).best[c.id],4);await capture(t,key,'05-result');expect(t.takeException(),isNull);
 });
}
