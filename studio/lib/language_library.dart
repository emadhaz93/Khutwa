part of 'main.dart';

const targetNames={
  'de':['الألمانية','German','Allemand'],
  'en':['الإنجليزية','English','Anglais'],
  'fr':['الفرنسية','French','Français']
};
String targetName(String target,String lang)=>localText(targetNames[target]!,lang);
const starterEnglish=<InternationalUnit>[
  InternationalUnit('A1','intl-en-hello',['التعارف','Introductions','Se présenter'],['استخدم I am أو I’m للتعريف بنفسك وMy name is لذكر اسمك. مع you نستخدم are.','Use I am or I’m to introduce yourself and My name is to give your name. Use are with you.','Utilisez I am ou I’m pour vous présenter et My name is pour donner votre nom. Avec you, utilisez are.'],[['I am Lina.','أنا لينا.','I am Lina.','Je suis Lina.'],['Where are you from?','من أين أنت؟','Where are you from?','D’où venez-vous ?']],[InternationalQuestion('I ___ from Jordan.',['am','are','is'],0),InternationalQuestion('What is your name?',['I am fine.','My name is Sam.','It is Monday.'],1),InternationalQuestion('You ___ my friend.',['is','am','are'],2)]),
  InternationalUnit('A1','intl-en-cafe',['في المقهى','At the café','Au café'],['استخدم I’d like لطلب شيء بأدب، وplease للتلطف. استخدم a قبل اسم مفرد معدود يبدأ بصوت ساكن.','Use I’d like to make a polite request and please to soften it. Use a before a singular countable noun beginning with a consonant sound.','Utilisez I’d like pour demander poliment et please pour adoucir la demande. A précède un nom dénombrable singulier commençant par un son consonne.'],[['I’d like a coffee, please.','أود قهوة من فضلك.','I’d like a coffee, please.','Je voudrais un café, s’il vous plaît.'],['How much is it?','كم سعره؟','How much is it?','Combien ça coûte ?']],[InternationalQuestion('I’d like ___ tea, please.',['an','a','two'],1),InternationalQuestion('How much is it?',['At eight.','In London.','Three pounds.'],2),InternationalQuestion('___ I have a glass of water, please?',['Can','Am','Has'],0)]),
  InternationalUnit('A1','intl-en-time',['الوقت والمواعيد','Time and appointments','L’heure et les rendez-vous'],['استخدم at مع الساعة، وon مع أيام الأسبوع، وin مع الأشهر.','Use at with clock times, on with days of the week, and in with months.','Utilisez at avec les heures, on avec les jours de la semaine et in avec les mois.'],[['Let’s meet at nine.','لنتقابل الساعة التاسعة.','Let’s meet at nine.','Retrouvons-nous à neuf heures.'],['I work on Monday.','أعمل يوم الاثنين.','I work on Monday.','Je travaille lundi.']],[InternationalQuestion('See you ___ Friday.',['in','at','on'],2),InternationalQuestion('The meeting is ___ ten.',['at','on','in'],0),InternationalQuestion('My birthday is ___ July.',['on','in','at'],1)])
];
const starterFrench=<InternationalUnit>[
  InternationalUnit('A1','intl-fr-hello',['التعارف','Introductions','Se présenter'],['استخدم Je m’appelle للاسم، وJe suis للتعريف بنفسك. Bonjour تحية نهارية مهذبة.','Use Je m’appelle to give your name and Je suis to introduce yourself. Bonjour is a polite daytime greeting.','Utilisez Je m’appelle pour donner votre nom et Je suis pour vous présenter. Bonjour est une salutation polie en journée.'],[['Je m’appelle Lina.','اسمي لينا.','My name is Lina.','Je m’appelle Lina.'],['Je viens de Jordanie.','أنا من الأردن.','I come from Jordan.','Je viens de Jordanie.']],[InternationalQuestion('Je ___ Lina.',['m’appelle','t’appelles','s’appelle'],0),InternationalQuestion('Comment vous appelez-vous ?',['Il est midi.','Je m’appelle Sam.','Merci beaucoup.'],1),InternationalQuestion('Je ___ de Jordanie.',['vient','venez','viens'],2)]),
  InternationalUnit('A1','intl-fr-cafe',['في المقهى','At the café','Au café'],['Je voudrais صيغة مهذبة للطلب. un مع الاسم المذكر وune مع المؤنث.','Je voudrais is a polite request. Use un with masculine nouns and une with feminine nouns.','Je voudrais est une formule de demande polie. Utilisez un avec les noms masculins et une avec les noms féminins.'],[['Je voudrais un café, s’il vous plaît.','أود قهوة من فضلك.','I’d like a coffee, please.','Je voudrais un café, s’il vous plaît.'],['L’addition, s’il vous plaît.','الحساب من فضلك.','The bill, please.','L’addition, s’il vous plaît.']],[InternationalQuestion('Je voudrais ___ café.',['une','un','des'],1),InternationalQuestion('Je voudrais ___ bouteille d’eau.',['un','des','une'],2),InternationalQuestion('___ coûte le café ?',['Combien','Quand','Qui'],0)]),
  InternationalUnit('A1','intl-fr-time',['الوقت والمواعيد','Time and appointments','L’heure et les rendez-vous'],['استعمل à قبل الساعة، مثل à neuf heures. Quelle heure est-il؟ للسؤال عن الوقت.','Use à before a clock time, as in à neuf heures. Quelle heure est-il? asks the time.','Utilisez à devant une heure, comme à neuf heures. Quelle heure est-il ? permet de demander l’heure.'],[['Le rendez-vous est à neuf heures.','الموعد في التاسعة.','The appointment is at nine.','Le rendez-vous est à neuf heures.'],['À demain !','إلى الغد!','See you tomorrow!','À demain !']],[InternationalQuestion('Le cours commence ___ huit heures.',['en','de','à'],2),InternationalQuestion('Quelle heure est-il ?',['Il est midi.','Je suis Lina.','Très bien.'],0),InternationalQuestion('À ___ ! (See you tomorrow!)',['hier','demain','jamais'],1)])
];
List<InternationalUnit> courseFor(String target)=>target=='en'?starterEnglish:target=='fr'?starterFrench:internationalUnits;
class LanguageLibrary extends StatefulWidget{
  const LanguageLibrary({super.key,required this.l});final Learning l;
  @override State<LanguageLibrary> createState()=>_LanguageLibraryState();
}
class _LanguageLibraryState extends State<LanguageLibrary>{
  bool busy=false;
  String t(String a,String e,String f)=>tr(widget.l.uiLang,a,e,f);
  Future<void> choose(String target)async{
    if(busy)return;setState(()=>busy=true);
    try{await widget.l.selectTarget(target);if(mounted)Navigator.pop(context,true);}
    catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(t('تعذر الحفظ','Save failed','Échec de l’enregistrement'))));}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>Directionality(textDirection:widget.l.uiLang=='ar'?TextDirection.rtl:TextDirection.ltr,child:Scaffold(appBar:AppBar(title:Text(t('أكاديميات خطوة','Khutwa academies','Académies Khutwa'))),body:ListView(padding:const EdgeInsets.all(18),children:[
    Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(color:navy,borderRadius:BorderRadius.circular(24)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(t('العالم يبدأ بكلمة','A world starts with a word','Un monde commence par un mot'),style:const TextStyle(color:Colors.white,fontSize:26,fontWeight:FontWeight.w800)),const SizedBox(height:7),Text(t('اختر لغة جديدة دون فقدان تقدمك السابق.','Switch languages without losing your progress.','Changez de langue sans perdre votre progression.'),style:const TextStyle(color:Colors.white70))])),
    const SizedBox(height:14),
    for(final target in Learning.targets)Padding(padding:const EdgeInsets.only(bottom:12),child:InkWell(onTap:busy?null:()=>choose(target),borderRadius:BorderRadius.circular(21),child:glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[CircleAvatar(radius:24,backgroundColor:mint,child:Text(target.toUpperCase(),style:const TextStyle(fontWeight:FontWeight.bold,color:navy))),const SizedBox(width:11),Expanded(child:heading(targetName(target,widget.l.uiLang))),Icon(widget.l.targetLang==target?Icons.check_circle:Icons.chevron_right,color:teal)]),
      const SizedBox(height:8),caption(target=='de'?t('المسار الرئيسي · A1–C2 (المحتوى الموسع بالعربية)','Main academy · A1–C2 (extended course in Arabic)','Académie principale · A1–C2 (parcours étendu en arabe)'):t('مسار تجريبي · 3 وحدات A1','Starter preview · 3 A1 units','Aperçu initial · 3 unités A1')),
      if(target!='de')... [const SizedBox(height:8),progress(courseFor(target).where((u)=>(widget.l.internationalScores[u.id]??0)==3).length/3)]
    ])))),
    caption(t('الإنجليزية والفرنسية مساران أوليان فقط. لا توجد مستويات متقدمة فيهما بعد.','English and French are starter previews only; advanced levels are not available yet.','L’anglais et le français sont des aperçus initiaux ; les niveaux avancés ne sont pas encore disponibles.'))
  ])));
}
