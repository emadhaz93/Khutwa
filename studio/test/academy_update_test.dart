import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio/main.dart';
Map<String,dynamic> policy({int min=8,int latest=9,bool available=true,String package='app.khutwa.lina'})=>{'schema':1,'package_id':package,'min_supported_version_code':min,'latest_version_code':latest,'available_to_all':available};
void main(){
  test('only valid, matching, generally available releases can require updating',(){
    const id='app.khutwa.lina';
    final p=LinaUpdatePolicy.parse(policy(),id)!;
    expect(p.requires(7),isTrue);expect(p.requires(8),isFalse);expect(p.requires(10),isFalse);
    expect(LinaUpdatePolicy.parse(policy(available:false),id),isNull);
    expect(LinaUpdatePolicy.parse(policy(min:10),id),isNull);
    expect(LinaUpdatePolicy.parse(policy(package:'other.app'),id),isNull);
    expect(LinaUpdatePolicy.parse({...policy(),'min_supported_version_code':'8'},id),isNull);
    expect(validLinaUpdateEndpoint('https://example.com/android.json'),isTrue);
    expect(validLinaUpdateEndpoint('http://example.com/android.json'),isFalse);
    expect(validLinaUpdateEndpoint('https://example.com'),isFalse);
    expect(linaUpdateConfigured,isFalse);
  });
  test('cached enforcement expires, cannot be reused for a different package or host',(){
    const id='app.khutwa.lina',url='https://example.com/android.json';
    final now=DateTime.utc(2026,12,31,12),raw={'endpoint':url,'checked_at':now.subtract(const Duration(hours:2)).toIso8601String(),'policy':policy()};
    expect(linaCachedUpdate(raw,url,id,now)?.requires(7),isTrue);
    expect(linaCachedUpdate(raw,url,id,now.add(const Duration(days:1))),isNull);
    expect(linaCachedUpdate(raw,url,'other.app',now),isNull);
    expect(linaCachedUpdate(raw,'https://other.test/a',id,now),isNull);
  });
  testWidgets('mandatory screen blocks normal content and rechecks after release rollback',(tester)async{
    var minimum=8,opened=0;
    await tester.pumpWidget(MaterialApp(home:LinaUpdateGate(child:const Scaffold(body:Text('Learning home')),
      check:()async=>LinaUpdateStatus(7,LinaUpdatePolicy('app.khutwa.lina',minimum,9)),
      openStore:()async{opened++;return true;})));
    await tester.pumpAndSettle();
    expect(find.text('Learning home'),findsNothing);
    expect(find.text('التحديث مطلوب'),findsOneWidget);
    await tester.tap(find.text('حدّث الآن'));await tester.pumpAndSettle();expect(opened,1);
    minimum=7;await tester.tap(find.text('إعادة التحقق'));await tester.pumpAndSettle();
    expect(find.text('Learning home'),findsOneWidget);
    expect(find.text('التحديث مطلوب'),findsNothing);
  });
  testWidgets('unavailable policy permits offline learning',(tester)async{
    await tester.pumpWidget(MaterialApp(home:LinaUpdateGate(child:const Scaffold(body:Text('Learning home')),check:()async=>null,openStore:()async=>false)));
    await tester.pumpAndSettle();expect(find.text('Learning home'),findsOneWidget);
  });
}
