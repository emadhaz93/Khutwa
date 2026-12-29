part of 'main.dart';

/// Curated noun reference. Plurals are explicitly authored, not guessed.
class AcademyNoun{
  const AcademyNoun(this.unit,this.article,this.word,this.plural,this.ar,this.example,this.translation);
  final String unit,article,word,plural,ar,example,translation;
  String get singular=>'$article $word';
}
const academyNouns=[
  AcademyNoun('greetings','der','Name','die Namen','الاسم','Wie ist Ihr Name?','ما اسم حضرتك؟'),
  AcademyNoun('greetings','der','Kurs','die Kurse','الدورة','Der Kurs beginnt heute.','تبدأ الدورة اليوم.'),
  AcademyNoun('cafe','der','Kaffee','die Kaffees','القهوة','Ich möchte einen Kaffee.','أود قهوة.'),
  AcademyNoun('cafe','die','Tasse','die Tassen','الفنجان','Eine Tasse Tee, bitte.','فنجان شاي من فضلك.'),
  AcademyNoun('station','der','Bahnhof','die Bahnhöfe','محطة القطار','Wo ist der Bahnhof?','أين محطة القطار؟'),
  AcademyNoun('station','die','Fahrkarte','die Fahrkarten','التذكرة','Eine Fahrkarte nach Berlin, bitte.','تذكرة إلى برلين من فضلك.'),
  AcademyNoun('introduce','das','Land','die Länder','البلد','Aus welchem Land kommen Sie?','من أي بلد حضرتك؟'),
  AcademyNoun('introduce','die','Stadt','die Städte','المدينة','Köln ist eine Stadt.','كولونيا مدينة.'),
  AcademyNoun('family','der','Bruder','die Brüder','الأخ','Ich habe einen Bruder.','لدي أخ.'),
  AcademyNoun('family','die','Schwester','die Schwestern','الأخت','Das ist meine Schwester.','هذه أختي.'),
  AcademyNoun('numbers','das','Heft','die Hefte','الدفتر','Das Heft kostet fünf Euro.','الدفتر يكلف خمسة يورو.'),
  AcademyNoun('numbers','der','Preis','die Preise','السعر','Wie hoch ist der Preis?','كم السعر؟'),
  AcademyNoun('time','die','Uhr','die Uhren','الساعة','Es ist neun Uhr.','الساعة التاسعة.'),
  AcademyNoun('time','der','Termin','die Termine','الموعد','Ich habe morgen einen Termin.','لدي موعد غدًا.'),
  AcademyNoun('food','die','Suppe','die Suppen','الحساء','Ich möchte eine Suppe.','أود حساءً.'),
  AcademyNoun('food','die','Rechnung','die Rechnungen','الحساب أو الفاتورة','Die Rechnung, bitte.','الحساب من فضلك.'),
  AcademyNoun('shopping','die','Jacke','die Jacken','السترة','Die Jacke ist teuer.','السترة غالية.'),
  AcademyNoun('shopping','die','Hose','die Hosen','البنطال','Kann ich die Hose anprobieren?','هل يمكنني تجربة البنطال؟'),
  AcademyNoun('directions','die','Ampel','die Ampeln','إشارة المرور','Gehen Sie bis zur Ampel.','اذهب حتى إشارة المرور.'),
  AcademyNoun('directions','die','Straße','die Straßen','الشارع','Wo ist diese Straße?','أين هذا الشارع؟'),
  AcademyNoun('routine','der','Morgen','die Morgen','الصباح','Am Morgen frühstücke ich.','أتناول الفطور صباحًا.'),
  AcademyNoun('routine','der','Tag','die Tage','اليوم','Der Tag beginnt früh.','يبدأ اليوم مبكرًا.'),
  AcademyNoun('work','der','Beruf','die Berufe','المهنة','Was sind Sie von Beruf?','ما مهنتك؟'),
  AcademyNoun('work','die','Firma','die Firmen','الشركة','Ich arbeite in einer Firma.','أعمل في شركة.'),
  AcademyNoun('health','der','Arzt','die Ärzte','الطبيب','Ich gehe zum Arzt.','أذهب إلى الطبيب.'),
  AcademyNoun('health','die','Apotheke','die Apotheken','الصيدلية','Wo ist die Apotheke?','أين الصيدلية؟'),

  AcademyNoun('greetings','der','Lehrer','die Lehrer','المعلّم','Der Lehrer heißt Paul.','اسم المعلّم باول.'),
  AcademyNoun('greetings','die','Lehrerin','die Lehrerinnen','المعلّمة','Die Lehrerin heißt Anna.','اسم المعلّمة آنا.'),
  AcademyNoun('cafe','der','Tee','die Tees','الشاي','Einen Tee, bitte.','شايًا من فضلك.'),
  AcademyNoun('cafe','das','Glas','die Gläser','الكأس الزجاجية','Ein Glas Wasser, bitte.','كأس ماء من فضلك.'),
  AcademyNoun('station','der','Zug','die Züge','القطار','Der Zug fährt nach Berlin.','ينطلق القطار إلى برلين.'),
  AcademyNoun('station','das','Gleis','die Gleise','المسار في محطة القطار','Der Zug fährt von Gleis drei.','ينطلق القطار من المسار الثالث.'),
  AcademyNoun('introduce','die','Sprache','die Sprachen','اللغة','Welche Sprache sprichst du?','أي لغة تتحدث؟'),
  AcademyNoun('introduce','die','Adresse','die Adressen','العنوان','Wie lautet Ihre Adresse?','ما عنوان حضرتك؟'),
  AcademyNoun('family','der','Vater','die Väter','الأب','Das ist mein Vater.','هذا أبي.'),
  AcademyNoun('family','die','Mutter','die Mütter','الأم','Das ist meine Mutter.','هذه أمي.'),
  AcademyNoun('numbers','das','Buch','die Bücher','الكتاب','Das Buch kostet zwölf Euro.','الكتاب يكلف اثني عشر يورو.'),
  AcademyNoun('numbers','der','Stift','die Stifte','القلم','Der Stift kostet zwei Euro.','القلم يكلف يوروين.'),
  AcademyNoun('time','die','Minute','die Minuten','الدقيقة','Ich komme in fünf Minuten.','سآتي بعد خمس دقائق.'),
  AcademyNoun('time','die','Woche','die Wochen','الأسبوع','Eine Woche hat sieben Tage.','الأسبوع سبعة أيام.'),
  AcademyNoun('food','das','Brot','die Brote','الخبز أو رغيف الخبز','Ich möchte ein Brot.','أود رغيف خبز.'),
  AcademyNoun('food','die','Speisekarte','die Speisekarten','قائمة الطعام','Die Speisekarte, bitte.','قائمة الطعام من فضلك.'),
  AcademyNoun('shopping','der','Schuh','die Schuhe','الحذاء','Der Schuh ist zu klein.','الحذاء صغير جدًا.'),
  AcademyNoun('shopping','das','Kleid','die Kleider','الفستان','Das Kleid ist schön.','الفستان جميل.'),
  AcademyNoun('directions','der','Weg','die Wege','الطريق','Kennen Sie den Weg?','هل تعرف الطريق؟'),
  AcademyNoun('directions','der','Platz','die Plätze','الساحة أو المكان','Wo ist der Platz?','أين الساحة؟'),
  AcademyNoun('routine','das','Bett','die Betten','السرير','Ich gehe ins Bett.','أذهب إلى السرير.'),
  AcademyNoun('routine','der','Wecker','die Wecker','المنبّه','Der Wecker klingelt um sieben Uhr.','يرن المنبّه الساعة السابعة.'),
  AcademyNoun('work','der','Arbeitsplatz','die Arbeitsplätze','مكان العمل','Mein Arbeitsplatz ist in Berlin.','مكان عملي في برلين.'),
  AcademyNoun('work','der','Kollege','die Kollegen','الزميل','Mein Kollege heißt Ali.','اسم زميلي علي.'),
  AcademyNoun('health','die','Ärztin','die Ärztinnen','الطبيبة','Die Ärztin fragt nach den Beschwerden.','تسأل الطبيبة عن الأعراض.'),
  AcademyNoun('health','die','Tablette','die Tabletten','القرص الدوائي','Die Tablette ist klein.','القرص صغير.'),

];
List<AcademyNoun> academyNounSearch(String query,{String? unit}){
  final q=query.trim().toLowerCase();
  return academyNouns.where((n)=>(unit==null||n.unit==unit)&&
    [n.singular,n.plural,n.ar].any((value)=>value.toLowerCase().contains(q))).toList();
}
String academyNounCardId(AcademyNoun n)=>'academy:noun:${n.word}';
Future<void> saveAcademyNoun(Learning l,AcademyNoun n)async{
  final key=academyNounCardId(n);
  if(l.replyCards.containsKey(key))return;
  l.replyCards[key]=[n.singular,n.ar];
  try{await l.save();}
  catch(_){l.replyCards.remove(key);rethrow;}
}

class AcademyDictionaryPage extends StatefulWidget{
  const AcademyDictionaryPage({super.key,required this.l,this.unit});
  final Learning l;
  final Unit? unit;
  @override State<AcademyDictionaryPage> createState()=>_AcademyDictionaryPageState();
}
class _AcademyDictionaryPageState extends State<AcademyDictionaryPage>{
  String query='';
  bool saving=false;
  Future<void> saveWord(AcademyNoun noun)async{
    if(saving)return;
    setState(()=>saving=true);
    try{await saveAcademyNoun(widget.l,noun);}
    catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذّر حفظ الكلمة. حاول مرة أخرى.')));}
    finally{if(mounted)setState(()=>saving=false);}
  }
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),
    child:Builder(builder:(context){
      final entries=academyNounSearch(query,unit:widget.unit?.id);
      return Scaffold(appBar:AppBar(title:const Text('قاموس لينا')),body:GlassBackdrop(child:Column(children:[
        Padding(padding:const EdgeInsets.fromLTRB(16,12,16,4),child:TextField(onChanged:(value)=>setState(()=>query=value),
          decoration:const InputDecoration(prefixIcon:Icon(Icons.search),labelText:'ابحث بالألمانية أو العربية',border:OutlineInputBorder()))),
        Padding(padding:const EdgeInsets.all(8),child:caption(widget.unit==null?'أسماء المنهج التأسيسي · ${entries.length} نتيجة':widget.unit!.title)),
        if(query.trim().isEmpty)Padding(padding:const EdgeInsets.symmetric(horizontal:16),child:OutlinedButton.icon(
          onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>widget.unit==null?AcademyMatchHub(l:widget.l):AcademyMatchPage(l:widget.l,unit:widget.unit!.id))),
          icon:const Icon(Icons.extension_outlined),label:const Text('طابق الكلمات ومعانيها'))),
        if(query.trim().isEmpty&&widget.unit==null)Padding(padding:const EdgeInsets.symmetric(horizontal:16),child:OutlinedButton.icon(
          onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyPicturePage(l:widget.l))),
          icon:const Icon(Icons.image_outlined),label:const Text('القاموس المصوّر'))),
        Expanded(child:ListView(padding:const EdgeInsets.fromLTRB(16,4,16,16),children:[
          if(entries.isEmpty)caption('لا توجد نتيجة مطابقة.'),
          for(final noun in entries)Padding(padding:const EdgeInsets.only(bottom:10),child:GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            Row(children:[Expanded(child:german(noun.singular,size:21)),IconButton(tooltip:'استمع بصوت الجهاز',onPressed:()=>speak(context,noun.singular),icon:const Icon(Icons.volume_up_outlined))]),
            Text(noun.ar),
            const SizedBox(height:6),caption('الجمع'),german(noun.plural,size:16),
            const Divider(),german(noun.example,size:16),Text(noun.translation),
            TextButton.icon(onPressed:saving||widget.l.replyCards.containsKey(academyNounCardId(noun))?null:()=>saveWord(noun),
              icon:Icon(widget.l.replyCards.containsKey(academyNounCardId(noun))?Icons.bookmark:Icons.bookmark_outline),
              label:Text(widget.l.replyCards.containsKey(academyNounCardId(noun))?'محفوظ للمراجعة':'احفظ للمراجعة')),
          ]))),
        ])),
      ])));
    }));
}
