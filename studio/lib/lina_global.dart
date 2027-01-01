part of 'main.dart';

/// Localized starter content. The rest of the existing course is still Arabic.
const linaGlobalLanguageKey='studio.lina.global.language.v1';
const linaGlobalLanguages={'ar':'العربية','en':'English','fr':'Français','tr':'Türkçe','es':'Español','de':'Deutsch'};
class LinaGlobalCopy{
  const LinaGlobalCopy(this.title,this.lesson,this.choose,this.practice,this.next,this.correct,this.retry,this.done,this.notice,this.listen);
  final String title,lesson,choose,practice,next,correct,retry,done,notice,listen;
}
const linaGlobalCopy={
'ar':LinaGlobalCopy('تعلّم الألمانية','التحية والتعارف','اختر لغة الشرح','اختبر نفسك','التالي','صحيح!','حاول مرة أخرى','أكملت التدريب','هذا درس دولي تجريبي. بقية المنهج متاحة حاليًا بالعربية.','استمع'),
'en':LinaGlobalCopy('Learn German','Greetings and introductions','Choose your learning language','Practice','Next','Correct!','Try again','Practice complete','This is a multilingual starter lesson. The rest of the course is currently in Arabic.','Listen'),
'fr':LinaGlobalCopy('Apprendre l’allemand','Salutations et présentations','Choisissez votre langue','Exercez-vous','Suivant','Correct !','Réessayez','Exercice terminé','Cette leçon est multilingue. Le reste du cours est actuellement en arabe.','Écouter'),
'tr':LinaGlobalCopy('Almanca öğren','Selamlaşma ve tanışma','Öğrenme dilini seç','Alıştırma yap','Sonraki','Doğru!','Tekrar dene','Alıştırma tamamlandı','Bu ders çok dillidir. Kursun geri kalanı şu anda Arapçadır.','Dinle'),
'es':LinaGlobalCopy('Aprende alemán','Saludos y presentaciones','Elige tu idioma de aprendizaje','Practica','Siguiente','¡Correcto!','Inténtalo de nuevo','Práctica terminada','Esta lección es multilingüe. El resto del curso está disponible actualmente en árabe.','Escuchar'),
'de':LinaGlobalCopy('Deutsch lernen','Begrüßung und Vorstellung','Wähle deine Lernsprache','Üben','Weiter','Richtig!','Versuche es noch einmal','Übung abgeschlossen','Diese Einstiegslektion ist mehrsprachig. Der übrige Kurs ist derzeit auf Arabisch verfügbar.','Anhören'),
};
class LinaGlobalWord{
  const LinaGlobalWord(this.de,this.meanings);
  final String de;
  final Map<String,String> meanings;
}
const linaGlobalWords=[
  LinaGlobalWord('Guten Morgen!',{'ar':'صباح الخير!','en':'Good morning!','fr':'Bonjour ! (le matin)','tr':'Günaydın!','es':'¡Buenos días!','de':'Begrüßung am Morgen'}),
  LinaGlobalWord('Guten Abend!',{'ar':'مساء الخير!','en':'Good evening!','fr':'Bonsoir !','tr':'İyi akşamlar!','es':'¡Buenas tardes/noches!','de':'Begrüßung am Abend'}),
  LinaGlobalWord('Wie heißen Sie?',{'ar':'ما اسمك؟ (رسمي)','en':'What is your name? (formal)','fr':'Comment vous appelez-vous ?','tr':'Adınız nedir?','es':'¿Cómo se llama usted?','de':'Höfliche Frage nach dem Namen'}),
  LinaGlobalWord('Ich heiße Lina.',{'ar':'اسمي لينا.','en':'My name is Lina.','fr':'Je m’appelle Lina.','tr':'Benim adım Lina.','es':'Me llamo Lina.','de':'Lina stellt sich vor.'}),
  LinaGlobalWord('Vielen Dank!',{'ar':'شكرًا جزيلًا!','en':'Thank you very much!','fr':'Merci beaucoup !','tr':'Çok teşekkür ederim!','es':'¡Muchas gracias!','de':'Ein herzlicher Dank'}),
  LinaGlobalWord('Auf Wiedersehen!',{'ar':'إلى اللقاء!','en':'Goodbye!','fr':'Au revoir !','tr':'Hoşça kalın!','es':'¡Hasta luego!','de':'Höfliche Verabschiedung'}),
];
String linaGlobalLanguage(Learning l){
  final saved=l.prefs.getString(linaGlobalLanguageKey);
  if(linaGlobalLanguages.containsKey(saved))return saved!;
  return linaGlobalLanguages.containsKey(l.nativeLanguage)?l.nativeLanguage:'en';
}
class LinaGlobalPage extends StatefulWidget{
  const LinaGlobalPage({super.key,required this.l});
  final Learning l;
  @override State<LinaGlobalPage> createState()=>_LinaGlobalPageState();
}
class _LinaGlobalPageState extends State<LinaGlobalPage>{
  late String language=linaGlobalLanguage(widget.l);
  int index=0,score=0;
  bool practice=false,correct=false,busy=false;
  String? chosen;
  Future<void> select(String value)async{
    if(busy||!linaGlobalLanguages.containsKey(value))return;
    setState(()=>busy=true);
    try{
      if(!await widget.l.prefs.setString(linaGlobalLanguageKey,value))throw StateError('Save failed');
      if(mounted)setState((){language=value;index=0;score=0;practice=false;correct=false;chosen=null;});
    }catch(_){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Could not save language.')));
    }finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context){
    final copy=linaGlobalCopy[language]!,done=index>=linaGlobalWords.length;
    final word=done?null:linaGlobalWords[index];
    final options=done?<String>[]:[for(final offset in [1,0,2])linaGlobalWords[(index+offset)%linaGlobalWords.length].meanings[language]!];
    if(!done){final rotation=index%options.length;for(var i=0;i<rotation;i++){options.add(options.removeAt(0));}}
    return Directionality(textDirection:language=='ar'?TextDirection.rtl:TextDirection.ltr,child:Scaffold(
      appBar:AppBar(title:Text(copy.title)),
      body:GlassBackdrop(child:SafeArea(child:ListView(padding:const EdgeInsets.all(16),children:[
        heading(copy.choose),
        const SizedBox(height:8),
        Wrap(spacing:8,runSpacing:6,children:[for(final e in linaGlobalLanguages.entries)
          ChoiceChip(label:Text(e.value),selected:e.key==language,onSelected:busy?null:(_)=>select(e.key))]),
        const SizedBox(height:12),
        Text(copy.notice,style:TextStyle(color:auroraMuted(context))),
        const SizedBox(height:12),
        heading(copy.lesson),
        if(!practice)...[
          for(final w in linaGlobalWords)Padding(padding:const EdgeInsets.only(top:8),child:GlassPanel(child:Row(children:[
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[german(w.de),Text(w.meanings[language]!) ])),
            IconButton(tooltip:copy.listen,onPressed:()=>speak(context,w.de),icon:const Icon(Icons.volume_up_outlined)),
          ]))),
          const SizedBox(height:12),
          PrismAction(label:copy.practice,icon:Icons.play_arrow_rounded,onTap:()=>setState(()=>practice=true)),
        ]else if(done)...[
          GlassPanel(child:Column(children:[Icon(Icons.check_circle_outline,size:48,color:auroraAccent(context)),heading(copy.done),Text('$score / ${linaGlobalWords.length}')])),
          const SizedBox(height:12),OutlinedButton(onPressed:()=>setState((){practice=false;index=0;score=0;correct=false;chosen=null;}),child:Text(copy.lesson)),
        ]else...[
          progress(index/linaGlobalWords.length),
          const SizedBox(height:10),
          GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            german(word!.de,size:25),
            const SizedBox(height:8),
            for(final option in options)OutlinedButton(onPressed:correct?null:()=>setState((){
              if(chosen==null&&option==word.meanings[language])score++;
              chosen=option;correct=option==word.meanings[language];
            }),child:Text(option)),
            if(chosen!=null)Text(correct?copy.correct:copy.retry),
            if(correct)PrismAction(label:copy.next,icon:Icons.arrow_forward,onTap:()=>setState((){index++;correct=false;chosen=null;})),
          ])),
        ],
      ]))),
    ));
  }
}
