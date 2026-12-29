part of 'main.dart';

/// Authored present-tense forms. No generated inflection guesses.
const academyVerbPronouns=['ich','du','er / sie / es','wir','ihr','sie / Sie'];
const academyVerbPronounMeanings=['أنا','أنت (غير رسمي)','هو / هي / المحايد','نحن','أنتم (غير رسمي)','هم / هن / المخاطبة الرسمية'];
class AcademyVerb{
  const AcademyVerb(this.infinitive,this.ar,this.forms,this.example,this.translation,this.note);
  final String infinitive,ar,example,translation,note;
  final List<String> forms;
  FoundationTopic get topic=>FoundationTopic('verb_'+infinitive,'تصريف '+infinitive,
    ar+' · المضارع (Präsens). '+note,[
      for(int i=0;i<academyVerbPronouns.length;i++)
        [academyVerbPronouns[i]+' '+forms[i],academyVerbPronounMeanings[i]],
      [example,translation],
    ],[
      for(int i=0;i<academyVerbPronouns.length;i++)
        AcademyStoryTask('صرّف '+infinitive+' مع '+academyVerbPronouns[i]+':',forms[i],
          academyVerbPronouns[i]+' '+forms[i]+'. '+note),
    ]);
}
const academyVerbs=[
  AcademyVerb('sein','يكون',['bin','bist','ist','sind','seid','sind'],'Ich bin zu Hause.','أنا في المنزل.','فعل غير منتظم؛ احفظ كل صيغة.'),
  AcademyVerb('haben','يمتلك / لديه',['habe','hast','hat','haben','habt','haben'],'Wir haben Zeit.','لدينا وقت.','تتغير صيغة du إلى hast وصيغة المفرد الغائب إلى hat.'),
  AcademyVerb('lernen','يتعلّم',['lerne','lernst','lernt','lernen','lernt','lernen'],'Du lernst Deutsch.','أنت تتعلم الألمانية.','فعل منتظم؛ أضف النهايات إلى الجذر lern.'),
  AcademyVerb('wohnen','يسكن',['wohne','wohnst','wohnt','wohnen','wohnt','wohnen'],'Ich wohne in Berlin.','أسكن في برلين.','فعل منتظم؛ الجذر wohn.'),
  AcademyVerb('kommen','يأتي',['komme','kommst','kommt','kommen','kommt','kommen'],'Wir kommen morgen.','سنأتي غدًا.','فعل منتظم؛ الجذر komm.'),
  AcademyVerb('arbeiten','يعمل',['arbeite','arbeitest','arbeitet','arbeiten','arbeitet','arbeiten'],'Er arbeitet heute.','هو يعمل اليوم.','بعد الجذر arbeit تأتي e إضافية لتسهيل النطق مع du وer وihr.'),
  AcademyVerb('sprechen','يتحدث',['spreche','sprichst','spricht','sprechen','sprecht','sprechen'],'Sie spricht Deutsch.','هي تتحدث الألمانية.','يتغير e إلى i مع du والمفرد الغائب فقط في المضارع.'),
  AcademyVerb('fahren','يذهب بمركبة / يقود',['fahre','fährst','fährt','fahren','fahrt','fahren'],'Er fährt nach Köln.','هو يذهب إلى كولونيا بمركبة.','يتغير a إلى ä مع du والمفرد الغائب.'),
  AcademyVerb('lesen','يقرأ',['lese','liest','liest','lesen','lest','lesen'],'Du liest ein Buch.','أنت تقرأ كتابًا.','صيغة du والمفرد الغائب هي liest.'),
  AcademyVerb('essen','يأكل',['esse','isst','isst','essen','esst','essen'],'Sie isst Brot.','هي تأكل الخبز.','صيغة du والمفرد الغائب هي isst.'),
  AcademyVerb('nehmen','يأخذ',['nehme','nimmst','nimmt','nehmen','nehmt','nehmen'],'Ich nehme den Bus.','أستقل الحافلة.','يتغير الجذر إلى nimm مع du والمفرد الغائب.'),
  AcademyVerb('können','يستطيع',['kann','kannst','kann','können','könnt','können'],'Ich kann heute kommen.','أستطيع القدوم اليوم.','في المفرد kann/kannst/kann؛ ومع فعل آخر يأتي مصدره في نهاية الجملة الرئيسية.'),
];
List<AcademyVerb> academyVerbSearch(String query){
  final q=query.trim().toLowerCase();
  return academyVerbs.where((v)=>[v.infinitive,v.ar,...v.forms].any((s)=>s.toLowerCase().contains(q))).toList();
}

class AcademyVerbPage extends StatefulWidget{
  const AcademyVerbPage({super.key,required this.l});
  final Learning l;
  @override State<AcademyVerbPage> createState()=>_AcademyVerbPageState();
}
class _AcademyVerbPageState extends State<AcademyVerbPage>{
  String query='';
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),child:Builder(builder:(context){
    final verbs=academyVerbSearch(query);
    return Scaffold(appBar:AppBar(title:const Text('مختبر تصريف الأفعال')),
      body:GlassBackdrop(child:Column(children:[
        Padding(padding:const EdgeInsets.fromLTRB(16,12,16,4),child:TextField(
          onChanged:(value)=>setState(()=>query=value),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),
            labelText:'ابحث عن فعل أو تصريفه',border:OutlineInputBorder()))),
        Expanded(child:ListView(padding:const EdgeInsets.all(16),children:[
          LinaCoach(title:'الأفعال في المضارع',message:'اقرأ التصريفات والأمثلة ثم اكتب الصيغة الصحيحة من الذاكرة.',mood:'welcome'),
          const SizedBox(height:12),
          caption('أكملت ${academyVerbs.where((v)=>foundationDone(widget.l,v.topic)).length} من ${academyVerbs.length} فعلًا'),
          const SizedBox(height:8),
          if(verbs.isEmpty)caption('لا يوجد فعل مطابق.'),
          for(final verb in verbs)Padding(padding:const EdgeInsets.only(bottom:8),child:GlassPanel(child:ListTile(
            contentPadding:EdgeInsets.zero,leading:Icon(foundationDone(widget.l,verb.topic)?Icons.check_circle_outline:Icons.edit_note_rounded),
            title:german(verb.infinitive),subtitle:Text(verb.ar+' · 6 تدريبات كتابة'),
            trailing:const Icon(Icons.chevron_left),onTap:()async{
              await Navigator.push(context,MaterialPageRoute(builder:(_)=>FoundationTopicPage(l:widget.l,topic:verb.topic)));
              if(mounted)setState((){});
            }))),
        ])),
      ])));
  }));
}
