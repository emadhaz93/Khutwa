import 'dart:async';
import 'dart:convert';
import 'dart:io';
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
class _TestSocket extends Stream<dynamic> implements WebSocket {
  final input=StreamController<dynamic>();
  final sent=<Map<String,dynamic>>[];
  @override StreamSubscription<dynamic> listen(void Function(dynamic)? onData,{Function? onError,void Function()? onDone,bool? cancelOnError})=>input.stream.listen(onData,onError:onError,onDone:onDone,cancelOnError:cancelOnError);
  @override void add(dynamic data){sent.add(Map<String,dynamic>.from(jsonDecode(data as String) as Map));}
  @override Future<dynamic> close([int? code,String? reason])=>input.close();
  void incoming(Map<String,dynamic> frame)=>input.add(jsonEncode(frame));
  @override dynamic noSuchMethod(Invocation invocation)=>super.noSuchMethod(invocation);
}
class _NumberLoginClient extends LinaSocialClient{
  String? path,method;Map<String,String>? query;Map<String,dynamic>? body;bool? auth;
  @override Future<dynamic> call(String method,String path,{Map<String,String>? query,Map<String,dynamic>? body,bool auth=true,bool rows=false})async{
    this.method=method;this.path=path;this.query=query;this.body=body;this.auth=auth;
    return {'access_token':'fixture-token','user':{'id':'00000000-0000-4000-8000-000000000001'}};
  }
}
void main(){
  test('number login uses a private internal alias and password, never OTP',()async{
    final api=_NumberLoginClient();addTearDown(api.dispose);
    expect(normalizeLinaNumber('١٢٣٤ ۵۶۷۸-٩٠١٢'),'123456789012');
    expect(linaNumberAlias('1234 5678 9012'),'123456789012@lina.invalid');
    expect(()=>linaNumberAlias('+962791234567'),throwsFormatException);
    expect(()=>linaNumberAlias('someone@example.com'),throwsFormatException);
    await expectLater(api.signInNumber('123456789012','short'),throwsFormatException);
    await api.signInNumber('1234 5678 9012','fixture-password-long');
    expect(api.path,'/auth/v1/token');expect(api.query,{'grant_type':'password'});
    expect(api.auth,isFalse);expect(api.body?['email'],'123456789012@lina.invalid');
    expect(api.signedIn,isTrue);
  });
  test('private WebSocket joins, filters notifications and closes on server denial',()async{
    final ws=_TestSocket(),states=<bool>[];
    var updates=0;
    const topic='realtime:lina-user:fixture';
    final signal=LinaRealtimeSignal(Uri.parse('wss://example.invalid'),'test-token',topic,()=>updates++,states.add,connect:(_)async=>ws);
    final done=signal.start();
    await Future<void>.delayed(Duration.zero);
    expect(ws.sent.single['event'],'phx_join');
    expect(ws.sent.single['payload']['config']['private'],isTrue);
    expect(ws.sent.single['payload']['access_token'],'test-token');
    ws.incoming({'topic':topic,'event':'broadcast','payload':{'event':'changed'}});
    await Future<void>.delayed(Duration.zero);
    expect(updates,0);
    ws.incoming({'topic':topic,'event':'phx_reply','ref':'1','payload':{'status':'ok'}});
    await Future<void>.delayed(Duration.zero);
    expect(states,[true]);expect(updates,1);
    ws.incoming({'topic':'realtime:lina-user:other','event':'broadcast','payload':{'event':'changed'}});
    ws.incoming({'topic':topic,'event':'broadcast','payload':{'event':'changed'}});
    await Future<void>.delayed(Duration.zero);
    expect(updates,2);
    ws.incoming({'topic':topic,'event':'phx_error','payload':{}});
    await done.timeout(const Duration(seconds:2));
    expect(states,[true,false]);expect(signal.closed,isTrue);
  });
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
  testWidgets('public preview is closed and configured pilot starts with Lina ID',(tester)async{
    await tester.pumpWidget(const MaterialApp(home:AcademySocialPage()));await tester.pumpAndSettle();
    if(linaSocialConfigured){
      expect(find.text('رقم لينا الخاص بك'),findsOneWidget);
      expect(find.text('البريد الإلكتروني'),findsNothing);
      expect(find.byType(TextField),findsNWidgets(2));
      final signIn=find.text('دخول برقم لينا');
      await tester.ensureVisible(signIn);await tester.tap(signIn);await tester.pumpAndSettle();
      final hint=find.text('أدخل رقم لينا من 12 خانة وكلمة مرور من 12 حرفًا على الأقل.');
      if(hint.evaluate().isEmpty)await tester.scrollUntilVisible(hint,100,scrollable:find.byType(Scrollable).first);
      expect(hint,findsOneWidget);
    }else{
      expect(find.text('الخدمة مغلقة مؤقتًا'),findsOneWidget);
      expect(find.byType(TextField),findsNothing);
    }
    expect(tester.takeException(),isNull);
  });
}
