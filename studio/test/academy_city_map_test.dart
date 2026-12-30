import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/main.dart';
import 'package:studio/learning.dart';
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('all activities are accessible from six districts',()async{
    final l=await Learning.load(),all=linaCityActivities(l);
    final indexes=linaDistricts.expand((d)=>d.activities).toList()..sort();
    expect(indexes,List.generate(all.length,(i)=>i));
    expect(linaDistricts.length,6);
  });
  test('avatar follows the streets and reaches the destination',(){
    const a=Offset(90,115),b=Offset(270,371);
    expect(linaCityWalk(a,b,0),a);
    expect(linaCityWalk(a,b,1),b);
    expect(linaCityWalk(a,b,.5).dx,180);
  });
  testWidgets('tap building and enter existing home activity',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:AcademyGameCity(l:l)));await tester.pumpAndSettle();
    expect(find.text('Meine Stadt'),findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('city-district:home')));await tester.pumpAndSettle();
    expect(find.text('وصلت إلى المنزل'),findsOneWidget);
    final home=find.text('Lina Home');
    await tester.ensureVisible(home);await tester.pumpAndSettle();await tester.tap(home);await tester.pumpAndSettle();
    expect(find.text('منزلك في مدينة لينا'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
}
