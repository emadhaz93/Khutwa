import 'package:flutter_test/flutter_test.dart';
import 'package:studio/course_language.dart';

void main(){
  test('speech locales accept regional German and prefer the configured dialect',(){
    final language=germanCourseLanguage;
    expect(language.matchesLocale('de'),isTrue);
    expect(language.matchesLocale('DE_at'),isTrue);
    expect(language.matchesLocale('en-US'),isFalse);
    expect(language.matchesLocale('deceptive'),isFalse);
    expect(language.preferredLocale(['en-US','de-AT','de_DE']),'de_DE');
    expect(language.preferredLocale(['fr-FR','de-CH']),'de-CH');
    expect(language.preferredLocale(['en-US','fr-FR']),isNull);
  });
  test('a future course descriptor can resolve its own speech language independently',(){
    const french=CourseLanguage(id:'fr',voiceLocale:'fr-FR',arabicName:'الفرنسية');
    expect(french.preferredLocale(['de-DE','fr_CA','fr_FR']),'fr_FR');
    expect(french.matchesLocale('de-DE'),isFalse);
    expect(germanCourseLanguage.matchesLocale('fr-FR'),isFalse);
  });
}
