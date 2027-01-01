import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio/main.dart';
class _HistoryClient extends LinaSocialClient{
  final calls=<int?>[];
  bool deny=false;
  @override bool get signedIn=>true;
  @override Future<List<SocialRow>> messages(int thread,{bool room=false,int? beforeId})async{
    calls.add(beforeId);
    if(deny)throw const SocialFailure(403);
    final start=beforeId==null?51:1;
    final end=beforeId==null?100:50;
    return [for(var i=start;i<=end;i++){'message_id':i,'mine':true,'body':'Message $i'}];
  }
}
void main(){
  test('realtime invalidation only accepts the matching private topic and event',(){
    const topic='realtime:lina-user:test';
    expect(linaIsSignal({'topic':topic,'event':'broadcast','payload':{'event':'changed'}},topic),isTrue);
    expect(linaIsSignal({'topic':'realtime:lina-user:other','event':'broadcast','payload':{'event':'changed'}},topic),isFalse);
    expect(linaIsSignal({'topic':topic,'event':'broadcast','payload':{'event':'message'}},topic),isFalse);
    expect(linaIsSignal({'topic':topic,'event':'phx_reply','payload':{'event':'changed'}},topic),isFalse);
    expect(linaIsSignal('invalid',topic),isFalse);
  });
  test('history cursor uses oldest authorized message and stops on short pages',(){
    expect(linaOlderMessageCursor([]),isNull);
    expect(linaOlderMessageCursor([for(var i=1;i<=49;i++){'message_id':i}]),isNull);
    expect(linaOlderMessageCursor([for(var i=51;i<=100;i++){'message_id':i}]),51);
  });
  testWidgets('older chat page disables sending and access denial clears messages',(tester)async{
    final api=_HistoryClient();
    addTearDown(api.dispose);
    await tester.pumpWidget(MaterialApp(home:LinaChatPage(api:api,thread:1,name:'Test')));
    await tester.pumpAndSettle();
    expect(api.calls,[null]);
    expect(find.byType(TextField),findsOneWidget);
    expect(find.text('Message 100'),findsOneWidget);
    await tester.tap(find.text('رسائل أقدم'));await tester.pumpAndSettle();
    expect(api.calls,[null,51]);
    expect(find.byType(TextField),findsNothing);
    expect(find.text('Message 100'),findsNothing);
    expect(find.text('Message 50'),findsOneWidget);
    await tester.tap(find.text('أحدث الرسائل'));await tester.pumpAndSettle();
    expect(api.calls,[null,51,null]);
    expect(find.byType(TextField),findsOneWidget);
    api.deny=true;
    await tester.tap(find.byTooltip('تحديث الرسائل'));await tester.pumpAndSettle();
    expect(find.text('Message 100'),findsNothing);
    expect(find.byType(TextField),findsNothing);
    expect(find.text('المحادثة غير متاحة'),findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(),isNull);
  });
  test('social configuration rejects HTTP, redirects and unsafe hosts',(){
    expect(validSocialEndpoint('https://abc123.supabase.co'),isTrue);
    expect(validSocialEndpoint('http://abc123.supabase.co'),isFalse);
    expect(validSocialEndpoint('https://abc123.supabase.co.evil.test'),isFalse);
    expect(validSocialEndpoint('https://abc123.supabase.co/path'),isFalse);
    expect(socialUsername('lina_123'),isTrue);
    expect(socialLookup('123456789012'),isTrue);
    expect(socialLinaId('100000000001'),isTrue);
    expect(socialLinaId('012345678901'),isFalse);
    expect(socialLookup('12345678901'),isFalse);
    expect(socialLookup('1234567890123'),isFalse);
    expect(socialLookup('+962791234567'),isFalse);
    expect(socialUsername('1lina'),isFalse);
    expect(socialUsername('abc'),isFalse);
    expect(socialLookup('a.b@example.com'),isFalse);
    expect(linaSocialConfigured,const bool.fromEnvironment('LINA_SOCIAL_PILOT'));
  });
  testWidgets('public preview is closed and configured pilot offers email login',(tester)async{
    await tester.pumpWidget(const MaterialApp(home:AcademySocialPage()));await tester.pumpAndSettle();
    if(linaSocialConfigured){
      expect(find.text('البريد الإلكتروني'),findsOneWidget);
      expect(find.text('أرسل رمز الدخول'),findsOneWidget);
      expect(find.byType(TextField),findsOneWidget);
      await tester.ensureVisible(find.text('أرسل رمز الدخول'));
      await tester.tap(find.text('أرسل رمز الدخول'));
      await tester.pumpAndSettle();
      expect(find.text('تحقق من صيغة البيانات المدخلة وحاول مرة أخرى.'),findsOneWidget);
    }else{
      expect(find.text('الخدمة مغلقة مؤقتًا'),findsOneWidget);
      expect(find.byType(TextField),findsNothing);
    }
    expect(tester.takeException(),isNull);
  });
}
