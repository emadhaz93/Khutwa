import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio/main.dart';
void main(){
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
    expect(linaSocialConfigured,isFalse);
  });
  testWidgets('public preview never requests account credentials',(tester)async{
    await tester.pumpWidget(const MaterialApp(home:AcademySocialPage()));await tester.pumpAndSettle();
    expect(find.text('الخدمة مغلقة مؤقتًا'),findsOneWidget);
    expect(find.byType(TextField),findsNothing);
    expect(tester.takeException(),isNull);
  });
}
