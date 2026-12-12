part of 'main.dart';

class LogicQuest{
 const LogicQuest(this.title,this.level,this.story,this.choices,this.correct,this.reason);
 final String title,level,story,reason;final List<String> choices;final int correct;
}
const logicQuests=[
 LogicQuest('الحق بالدورة','A1','Der Kurs beginnt um 9 Uhr. Der Bus fährt um 8:20 Uhr und braucht 25 Minuten. Der zweite Bus fährt um 8:50 Uhr und braucht 25 Minuten. Welche Fahrt passt?',['08:50','08:20','كلتاهما'],1,'تبدأ الدورة 09:00. الحافلة الأولى تصل 08:45، والثانية 09:15.'),
 LogicQuest('ميزانية الغداء','A1','Du hast 10 Euro. Ein Sandwich kostet 4 Euro, ein Saft 3 Euro und ein Salat 5 Euro. Du möchtest ein Sandwich und einen Saft. Wie viel Geld bleibt?',['7 Euro','2 Euro','3 Euro'],2,'4 + 3 = 7، ويتبقى 3 يورو.'),
 LogicQuest('موعد مناسب للجميع','A2','Mira kann am Montag oder Mittwoch. Karim kann am Dienstag oder Mittwoch. Das Büro ist am Mittwoch bis 16 Uhr geöffnet. Wann können sich alle treffen?',['Montag, 14 Uhr','Mittwoch, 15 Uhr','Mittwoch, 17 Uhr'],1,'الأربعاء هو اليوم المشترك، والموعد قبل إغلاق المكتب الساعة 16.'),
 LogicQuest('رتّب يومك','A2','Du musst zuerst zur Post, danach zum Arzt. Der Arzttermin ist um 11 Uhr. Die Post öffnet um 9 Uhr. Welche Reihenfolge ist sinnvoll?',['Post 9:30, Arzt 11:00','Arzt 11:00, Post 12:00','Post 8:00, Arzt 11:00'],0,'أولًا البريد بعد افتتاحه، ثم الطبيب في الموعد.'),
 LogicQuest('قرار الفريق','B1','Das Team braucht einen Raum für sechs Personen. Raum A hat vier Plätze, Raum B hat acht Plätze und ist frei, Raum C ist bereits belegt. Welcher Raum ist geeignet?',['Raum A','Raum B','Raum C'],1,'الغرفة B تتسع لستة أشخاص وهي متاحة.'),
 LogicQuest('اختيار العرض','B2','Angebot A kostet 90 Euro, enthält aber keinen Versand. Der Versand kostet 15 Euro. Angebot B kostet inklusive Versand 100 Euro. Die Qualität ist gleich. Welches Angebot ist insgesamt günstiger?',['Angebot A','Angebot B','Beide kosten gleich viel'],1,'التكلفة الكلية للأول 105 يورو، والثاني 100 يورو.'),
 LogicQuest('قراءة الأدلة','C1','Eine Untersuchung findet einen Zusammenhang zwischen Lernzeit und Testergebnissen. Die Teilnehmenden wurden nicht zufällig zugeteilt. Welche Schlussfolgerung ist durch diese Information gedeckt?',['Längere Lernzeit verursacht nachweislich bessere Ergebnisse.','Ein Zusammenhang wurde beobachtet; Kausalität ist nicht gesichert.','Lernzeit hat keinen Einfluss.'],1,'الارتباط المرصود لا يكفي لإثبات السببية.'),
 LogicQuest('تحليل الحجة','C2','Ein Bericht behauptet: Alle erfolgreichen Projekte nutzten Methode X. Daraus folge, dass jedes Projekt mit Methode X erfolgreich sei. Welche Kritik trifft den logischen Fehler?',['Die Aussage verwechselt eine notwendige mit einer hinreichenden Bedingung.','Die Aussage belegt die Wirksamkeit bereits vollständig.','Die Methode wurde gar nicht erwähnt.'],0,'استخدام الطريقة في كل المشاريع الناجحة لا يثبت أن كل مشروع يستخدمها سينجح.')
];
class QuestLibrary extends StatelessWidget{
 const QuestLibrary({super.key,required this.l});final Learning l;
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('مهمات التفكير')),body:ListView(padding:const EdgeInsets.all(16),children:[
  glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('حلّ الموقف، لا تحفظ الإجابة'),caption('مهمات من الحياة اليومية والعمل والدراسة. اقرأ الأدلة بالألمانية، ثم اتخذ قرارًا.')]),color:mint),const SizedBox(height:12),
  for(final q in logicQuests)Padding(padding:const EdgeInsets.only(bottom:8),child:glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[badge(q.level),heading(q.title),const SizedBox(height:8),fullButton('حلّ المهمة',()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>BrainRound(title:q.title,questions:[BrainQuestion(prompt:q.story,options:q.choices,answer:q.choices[q.correct],explanation:q.reason,audio:'',source:'تفكير · ${q.level}')]))),icon:Icons.psychology_outlined)]))),
  caption('جولات بلا مؤقت إجباري، ولا تغير مستوى الطالب أو درجة إتقانه.')
 ]));
}
