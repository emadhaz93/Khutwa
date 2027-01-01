import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/main.dart';
import 'package:studio/learning.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  for(final dark in [false,true]){
    testWidgets('library, life guide and profile settings inherit palette: $dark',(tester)async{
      final l=(await tester.runAsync(()=>Learning.load()))!..started=true;
      await l.prefs.setBool(nightPreference,dark);
      tester.view.physicalSize=const Size(360,740);
      tester.view.devicePixelRatio=1;
      addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
      for(final page in <Widget>[StudioLibrary(l:l,initialLevel:l.level),LifeGuide(l:l),SetupPage(l:l)]){
        await tester.pumpWidget(MaterialApp(
          theme:auroraTheme(ThemeData(useMaterial3:true),dark),
          home:Directionality(textDirection:TextDirection.rtl,child:page),
        ));
        await tester.pumpAndSettle();
        final field=find.byType(TextField);
        expect(field,findsOneWidget);
        final theme=Theme.of(tester.element(field));
        expect(theme.brightness,dark?Brightness.dark:Brightness.light);
        expect(tester.widget<TextField>(field).decoration!.fillColor,theme.colorScheme.surfaceContainerHigh);
        expect(tester.takeException(),isNull);
        await tester.pumpWidget(const SizedBox.shrink());await tester.pumpAndSettle();
      }
    });
  }
}
