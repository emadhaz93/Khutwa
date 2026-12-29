/// A small course-language contract independent of Flutter's interface locale.
/// German is the only available course in this release. Additional languages
/// must provide their own curriculum, answer validation and progress namespace.
class CourseLanguage {
  const CourseLanguage({required this.id,required this.voiceLocale,required this.arabicName});
  final String id,voiceLocale,arabicName;
  static String normalizeLocale(String locale)=>locale.trim().replaceAll('_','-').toLowerCase();
  bool matchesLocale(String locale){
    final normalized=normalizeLocale(locale);
    return normalized==id||normalized.startsWith('$id-');
  }
  String? preferredLocale(Iterable<String> locales){
    final matching=locales.where(matchesLocale).toList();
    if(matching.isEmpty)return null;
    for(final locale in matching){
      if(normalizeLocale(locale)==normalizeLocale(voiceLocale))return locale;
    }
    return matching.first;
  }
}
const germanCourseLanguage=CourseLanguage(id:'de',voiceLocale:'de-DE',arabicName:'الألمانية');
