part of 'main.dart';

// One-screen, explicit starter settings; the full setup remains available.
class QuickStartPage extends StatefulWidget{
 const QuickStartPage({super.key,required this.l,required this.lang,required this.onBack,required this.onAdvanced,required this.onDone});
 final Learning l;final String lang;final VoidCallback onBack,onAdvanced,onDone;
 @override State<QuickStartPage> createState()=>_QuickStartPageState();
}
class _QuickStartPageState extends State<QuickStartPage>{
 String level='A1';bool busy=false;
 String t(String ar,String en,String fr)=>tr(widget.lang,ar,en,fr);
 Future<void> start()async{
  if(busy)return;setState(()=>busy=true);
  final l=widget.l,old=(l.level,l.goal,l.started,l.uiLang,l.teachLang,l.targetLang,l.purpose,l.minutes);
  l.level=level;l.goal=1;l.started=true;l.uiLang=widget.lang;l.teachLang=widget.lang;l.targetLang='de';l.purpose='daily';l.minutes=5;
  try{await l.save();}
  catch(_){
   l.level=old.$1;l.goal=old.$2;l.started=old.$3;l.uiLang=old.$4;l.teachLang=old.$5;l.targetLang=old.$6;l.purpose=old.$7;l.minutes=old.$8;
   if(mounted){setState(()=>busy=false);ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(t('تعذر حفظ الإعدادات.','Could not save settings.','Impossible d’enregistrer les paramètres.'))));}return;
  }
  if(mounted)widget.onDone();
 }
 @override Widget build(BuildContext context)=>Directionality(textDirection:widget.lang=='ar'?TextDirection.rtl:TextDirection.ltr,child:Scaffold(
  appBar:AppBar(leading:IconButton(onPressed:busy?null:widget.onBack,icon:const Icon(Icons.arrow_back_rounded),tooltip:t('رجوع','Back','Retour')),title:Text(t('ابدأ التعلم','Start learning','Commencez à apprendre'))),
  body:SafeArea(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:500),child:ListView(padding:const EdgeInsets.all(22),children:[
   const Align(alignment:AlignmentDirectional.centerStart,child:RebornGuide(size:82)),
   const SizedBox(height:14),
   Text(t('خطوتك الأولى','Your first step','Votre premier pas'),style:const TextStyle(fontSize:30,fontWeight:FontWeight.w800,color:ink)),
   const SizedBox(height:8),Text(t('ابدأ بالألمانية، خمس دقائق يوميًا، دون حساب.','Start German, five minutes a day, without an account.','Commencez l’allemand, cinq minutes par jour, sans compte.'),style:const TextStyle(color:muted,fontSize:15,height:1.5)),
   const SizedBox(height:24),
   Text(t('اختر مستواك','Choose your level','Choisissez votre niveau'),style:const TextStyle(color:ink,fontWeight:FontWeight.w800,fontSize:19)),
   const SizedBox(height:10),
   if(widget.lang=='ar')Wrap(spacing:8,runSpacing:8,children:[for(final v in Learning.levels)ChoiceChip(label:Text(v),selected:level==v,onSelected:busy?null:(_)=>setState(()=>level=v))])
   else caption(t('A1','A1 starter course','Parcours initial A1')),
   const SizedBox(height:10),Text(t('إن كنت مبتدئًا، اترك A1. يمكنك تغيير الاختيار لاحقًا.','You can change your settings later.','Vous pourrez modifier vos paramètres plus tard.'),style:const TextStyle(color:muted,fontSize:13)),
   const SizedBox(height:24),
   fullButton(t('ابدأ درسك الأول','Start my first lesson','Commencer ma première leçon'),busy?null:start,icon:Icons.play_arrow_rounded),
   const SizedBox(height:8),
   TextButton(onPressed:busy?null:widget.onAdvanced,child:Text(t('لغة أخرى أو إعدادات متقدمة','Other language or advanced settings','Autre langue ou réglages avancés'))),
  ])))),
 ));
}
