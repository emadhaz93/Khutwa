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
