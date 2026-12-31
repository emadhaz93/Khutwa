part of 'main.dart';

/// This notice describes the current local-first preview; it is not a
/// substitute for a public, owner-approved store privacy policy.
class AcademyPrivacyPage extends StatelessWidget{
  const AcademyPrivacyPage({super.key,required this.l});
  final Learning l;
  @override Widget build(BuildContext context)=>Theme(
    data:auroraTheme(Theme.of(context),l.prefs.getBool(nightPreference)??true),
    child:Builder(builder:(context)=>Scaffold(
      appBar:AppBar(title:const Text('الخصوصية وبياناتك')),
      body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
        LinaCoach(title:'تعلّم مع معرفة ما يحدث لبياناتك',message:'هذه معلومات النسخة الحالية من خطوة لينا، بما فيها استخدام الصوت والميكروفون.',mood:'welcome'),
        const SizedBox(height:12),
        for(final section in const [
          ['دفتر اليوميات','تُحفظ نصوص اليوميات محليًا في بيانات التطبيق، وليست مشفرة بشكل مستقل. لا تُرسل إلى خادم ولا تستخدم لتقييمك. يمكنك حذف كل نص على حدة؛ تجنب كتابة أسرار أو بيانات حساسة.'],
          ['الملف والتقدم','يحفظ التطبيق الاسم الاختياري، المستوى، خطة التعلّم، الإجابات ونتائج التدريبات والمسودات الكتابية وإعدادات المراجعة على جهازك. لا يتطلب التعلّم إنشاء حساب لدى خطوة لينا. تجربة المجتمع الاختيارية غير متاحة في النسخة العامة.'],
          ['المجتمع التعليمي','عند تفعيل الاختبار المغلق، يستخدم الحساب البريد للتحقق برمز مؤقت. اسم المستخدم ورقم لينا المخصص يظهران للأصدقاء؛ لا يظهر البريد أو الهاتف في البحث. تُحفظ الرسائل على الخادم، وليست مشفرة من طرف إلى طرف. لا تُحفظ رموز الدخول محليًا. لا يُفعّل المجتمع قبل اكتمال الحماية وسياسة الحذف والإبلاغ.'],
          ['التسجيل المحلي','مختبر تسجيل الصوت اختياري. تُحفظ المحاولة مؤقتًا على الجهاز وتُحذف عادةً عند الخروج من شاشة التسجيل أو الضغط على حذف التسجيل. لا يرسل مختبر التسجيل نفسه الملف إلى خادم خاص بالتطبيق.'],
          ['تحويل الكلام إلى نص','إذا اخترت التحدث، يستخدم التطبيق خدمة التعرّف على الكلام التي يوفرها جهازك. قد تعالج هذه الخدمة الصوت عبر الإنترنت حسب مزود الخدمة وإعداداتها؛ لا يمكن ضمان عملها محليًا. يمكنك استخدام التدريب بالكتابة بدلًا منها. المقارنة هنا للكلمات وليست قياسًا صوتيًا معتمدًا للنطق.'],
          ['قراءة النص بصوت مسموع','تُرسل العبارات التعليمية إلى محرك النطق المثبت في الجهاز عند طلب تشغيل الصوت. قد يحتاج المحرك إلى تنزيل اللغة أو الاتصال بالإنترنت بحسب نوعه وإعداداته. التسجيلات البشرية المضمّنة لا تحتاج إلى ذلك.'],
          ['التحكم في البيانات','يمكنك إيقاف إذن الميكروفون من إعدادات Android. لحذف جميع بيانات النسخة على الجهاز، استخدم إعدادات التطبيقات > خطوة لينا > التخزين > محو البيانات. هذا الإجراء يحذف تقدمك وإعداداتك؛ الاستعادة السحابية الاختيارية مخصصة للحسابات المدعوة عند تفعيل الاختبار، وتشمل نتائج الدروس والمراجعة والتحديات فقط.'],
          ['سؤال التركيز اليومي','إشعار محلي اختياري. تُرسل إجابتك إلى التطبيق على جهازك فقط ولا تُرفع إلى خادم. يمكنك إيقاف الإشعارات من ملفك أو إعدادات Android.'],
          ['حدود التقييم','تدريبات المنهج ونتائجه أدوات للتعلّم، وليست شهادة مستوى معتمدة أو بديلًا عن اختبار لغة رسمي.'],
        ])Padding(padding:const EdgeInsets.only(bottom:10),child:GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          heading(section.first),const SizedBox(height:8),Text(section.last),
        ]))),
      ])))));
}
Future<bool> academyConfirmSpeech(BuildContext context)async{
  return await showDialog<bool>(context:context,builder:(dialogContext)=>AlertDialog(
    title:const Text('قبل استخدام الميكروفون'),
    content:const Text('تستخدم هذه الميزة خدمة تحويل الكلام إلى نص في جهازك. قد تعالج الخدمة تسجيل الصوت عبر الإنترنت حسب إعداداتها. يمكنك اختيار الكتابة بدلًا من استخدام الميكروفون. هل ترغب بمتابعة التدريب الصوتي؟'),
    actions:[
      TextButton(onPressed:()=>Navigator.pop(dialogContext,false),child:const Text('ليس الآن')),
      FilledButton(onPressed:()=>Navigator.pop(dialogContext,true),child:const Text('متابعة إلى إذن الميكروفون')),
    ],
  ))??false;
}
