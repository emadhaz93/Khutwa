part of 'main.dart';

/// Original mini mocks. Not official exams or calibrated CEFR assessments.
class LinaExamContent{
  const LinaExamContent(this.band,this.minutes,this.audio,this.listening,this.writing,this.speaking,{this.variant='a',this.readingOverride});
  final String band,audio,writing,speaking,variant;
  final List<AcademyModuleItem>? readingOverride;
  final int minutes;
  final List<AcademyModuleItem> listening;
  List<AcademyModuleItem> get reading=>readingOverride??academyModulesFor(true).firstWhere((m)=>m.band==band).items.where((i)=>i.passage.isNotEmpty&&!i.written).toList();
  List<AcademyModuleItem> get objective=>[...reading,...listening];
  int get count=>objective.length+2;
}
const linaExamForms=[
  LinaExamContent('A1',12,'Guten Tag. Der Kurs beginnt morgen um acht Uhr. Bitte bringen Sie einen Stift mit.',[
    AcademyModuleItem('','Wann beginnt der Kurs?',['Um sieben Uhr','Um acht Uhr','Um neun Uhr'],'Um acht Uhr','Der Kurs beginnt um acht Uhr.',[]),
    AcademyModuleItem('','Was soll man mitbringen?',['Ein Buch','Eine Tasche','Einen Stift'],'Einen Stift','Bitte bringen Sie einen Stift mit.',[]),
  ],'Schreiben Sie eine kurze Nachricht an Ihre Freundin: Sie kommen am Samstag. Nennen Sie die Uhrzeit und fragen Sie nach der Adresse.','Stellen Sie sich vor: Name, Herkunft, Wohnort und ein Hobby.'),
  LinaExamContent('A2',15,'Wegen einer Reparatur bleibt das Schwimmbad heute geschlossen. Morgen öffnet es wieder um zehn Uhr. Bereits gekaufte Eintrittskarten gelten auch morgen.',[
    AcademyModuleItem('','Warum ist das Schwimmbad geschlossen?',['Wegen einer Reparatur','Wegen eines Feiertags','Wegen schlechten Wetters'],'Wegen einer Reparatur','Wegen einer Reparatur bleibt es geschlossen.',[]),
    AcademyModuleItem('','Was gilt für gekaufte Karten?',['Sie sind ungültig','Sie gelten auch morgen','Man muss neue kaufen'],'Sie gelten auch morgen','Die Karten gelten auch morgen.',[]),
  ],'Schreiben Sie Ihrem Vermieter: Die Heizung ist kaputt. Beschreiben Sie das Problem, schlagen Sie einen Termin vor und bitten Sie um eine Antwort.','Erzählen Sie von einem Ausflug: Wohin sind Sie gefahren, was haben Sie gemacht und wie hat es Ihnen gefallen?'),
  LinaExamContent('B1',20,'Die Stadtbibliothek bietet ab Februar einen kostenlosen Bewerbungskurs an. Anmelden kann man sich bis zum zwanzigsten Januar. Wer keinen Computer hat, kann vor Ort einen benutzen. Die Teilnahme ist auf zwölf Personen begrenzt.',[
    AcademyModuleItem('','Was müssen Interessierte tun?',['Bis 20. Januar anmelden','Im Februar bezahlen','Einen Computer kaufen'],'Bis 20. Januar anmelden','Die Anmeldung endet am 20. Januar.',[]),
    AcademyModuleItem('','Was wird für Personen ohne Computer angeboten?',['Ein Gerät vor Ort','Ein kostenloses Handy','Ein Kurs zu Hause'],'Ein Gerät vor Ort','Man kann vor Ort einen Computer benutzen.',[]),
  ],'Schreiben Sie eine E-Mail an die Kursleitung: Erklären Sie Ihr Interesse, beschreiben Sie Ihre bisherige Erfahrung und fragen Sie nach den Unterrichtszeiten.','Sollten öffentliche Verkehrsmittel günstiger sein? Nennen Sie Ihre Meinung, zwei Gründe und ein Beispiel.'),
  LinaExamContent('B2',25,'Ein Betrieb testet die Vier-Tage-Woche zunächst in zwei Abteilungen. Die Beschäftigten berichten von weniger Stress, doch die Kundenzufriedenheit wurde noch nicht ausgewertet. Die Geschäftsleitung will deshalb vor einer Ausweitung weitere Daten sammeln.',[
    AcademyModuleItem('','Welche Aussage trifft zu?',['Alle Abteilungen nehmen teil','Der Versuch ist begrenzt','Das Modell wurde abgeschafft'],'Der Versuch ist begrenzt','Zunächst nehmen zwei Abteilungen teil.',[]),
    AcademyModuleItem('','Warum wird noch nicht ausgeweitet?',['Weil Daten fehlen','Weil niemand teilnehmen möchte','Weil Stress gestiegen ist'],'Weil Daten fehlen','Die Kundenzufriedenheit wurde noch nicht ausgewertet.',[]),
  ],'Verfassen Sie eine Stellungnahme zur Vier-Tage-Woche. Wägen Sie Vorteile und Risiken ab, nennen Sie Bedingungen und ziehen Sie ein begründetes Fazit.','Vergleichen Sie Präsenzunterricht und Onlineunterricht. Erläutern Sie Vor- und Nachteile und schlagen Sie eine sinnvolle Kombination vor.'),
  LinaExamContent('C1',30,'Eine Untersuchung deutet darauf hin, dass flexible Lernzeiten die Motivation fördern könnten. Allerdings beruht sie auf freiwilligen Angaben einer kleinen Stichprobe. Die Forschenden betonen, dass keine kausalen Schlüsse möglich sind, und empfehlen eine kontrollierte Folgestudie.',[
    AcademyModuleItem('','Welche Einschränkung wird genannt?',['Keine kausalen Schlüsse möglich','Die Daten wurden gefälscht','Die Motivation wurde nicht erwähnt'],'Keine kausalen Schlüsse möglich','Die Studie erlaubt keine kausalen Schlüsse.',[]),
    AcademyModuleItem('','Welche Maßnahme empfehlen die Forschenden?',['Sofortige allgemeine Einführung','Eine kontrollierte Folgestudie','Verzicht auf Forschung'],'Eine kontrollierte Folgestudie','Eine kontrollierte Folgestudie soll folgen.',[]),
  ],'Verfassen Sie eine kritische Stellungnahme zur Nutzung digitaler Lernplattformen. Unterscheiden Sie empirische Befunde, plausible Annahmen und offene Fragen. Entwickeln Sie eine begründete Empfehlung.','Erörtern Sie, unter welchen Voraussetzungen künstliche Intelligenz die Bildung verbessern kann. Gehen Sie auf Grenzen, Gegenargumente und Verantwortlichkeiten ein.'),
  LinaExamContent('C2',35,'Die Kommission hält die Reform insofern für tragfähig, als sie Zuständigkeiten klärt. Daraus lässt sich jedoch weder eine generelle Effizienzsteigerung noch eine gerechtere Verteilung ableiten. Eine abschließende Beurteilung setzt voraus, dass auch unbeabsichtigte Folgen untersucht werden.',[
    AcademyModuleItem('','Worauf ist das positive Urteil beschränkt?',['Auf geklärte Zuständigkeiten','Auf eine gerechtere Verteilung','Auf sämtliche Folgen'],'Auf geklärte Zuständigkeiten','Insofern als beschränkt das Urteil auf diesen Aspekt.',[]),
    AcademyModuleItem('','Was verlangt die Kommission vor dem abschließenden Urteil?',['Auch unbeabsichtigte Folgen untersuchen','Die Reform sofort widerrufen','Nur die Effizienz messen'],'Auch unbeabsichtigte Folgen untersuchen','Die Beurteilung setzt diese Untersuchung voraus.',[]),
  ],'Schreiben Sie einen differenzierten Kommentar zu einer Reform, die Verfahrensabläufe vereinfacht, deren gesellschaftliche Auswirkungen aber offen sind. Trennen Sie Bewertungskriterien, Evidenz und Schlussfolgerungen.','Verteidigen Sie eine nuancierte Position zur Rolle öffentlicher Institutionen bei technologischen Umbrüchen. Antizipieren Sie einen starken Einwand und reagieren Sie präzise darauf.'),
];
/// A second independently authored mini mock at each band. These are
/// skill-practice forms, not replicas of any provider's official exam.
const linaExamAlternateForms=[
  LinaExamContent('A1',12,'Die Apotheke öffnet um neun Uhr. Heute schließt sie schon um sechzehn Uhr.',[
    AcademyModuleItem('','Wann öffnet die Apotheke?',['Um acht Uhr','Um neun Uhr','Um zehn Uhr'],'Um neun Uhr','öffnet um neun Uhr تعني تفتح الساعة التاسعة.',[]),
    AcademyModuleItem('','Wann schließt sie heute?',['Um 16 Uhr','Um 18 Uhr','Um 19 Uhr'],'Um 16 Uhr','sechzehn Uhr تعني الرابعة مساءً.',[]),
  ],'Schreiben Sie an einen Freund: Sie möchten am Sonntag zusammen frühstücken. Nennen Sie einen Ort und eine Uhrzeit.','Beschreiben Sie Ihren Alltag: Wann stehen Sie auf, was essen Sie morgens und was machen Sie abends?',variant:'b',readingOverride:[
    AcademyModuleItem('Heute gibt es Suppe für drei Euro. Ein Brötchen kostet einen Euro.','كم سعر الشوربة؟',['يورو واحد','ثلاثة يورو','أربعة يورو'],'ثلاثة يورو','für drei Euro تعني بسعر ثلاثة يورو.',[]),
    AcademyModuleItem('Der Bus nach Bonn fährt von Haltestelle 4.','من أي موقف تنطلق الحافلة؟',['4','5','9'],'4','Haltestelle تعني موقف الحافلة.',[]),
    AcademyModuleItem('Hallo Max, ich bin im Supermarkt. Ich komme in zehn Minuten nach Hause.','أين يوجد المرسل الآن؟',['في البيت','في المدرسة','في السوبرماركت'],'في السوبرماركت','im Supermarkt تعني في السوبرماركت.',[]),
  ]),
  LinaExamContent('A2',15,'Der Zug nach Köln fällt heute aus. Fahrgäste können den nächsten Zug um elf Uhr nehmen. Die Fahrkarten bleiben gültig.',[
    AcademyModuleItem('','Was ist passiert?',['Der Zug fällt aus','Der Zug fährt früher','Die Fahrkarten sind ungültig'],'Der Zug fällt aus','fällt aus تعني أُلغي.',[]),
    AcademyModuleItem('','Wann fährt der nächste Zug?',['Um zehn Uhr','Um elf Uhr','Um zwölf Uhr'],'Um elf Uhr','الموعد البديل هو الحادية عشرة.',[]),
  ],'Schreiben Sie an eine Kollegin: Sie können morgen nicht zur Arbeit kommen. Erklären Sie kurz warum und bitten Sie um eine Nachricht.','Beschreiben Sie Ihre Wohnung und erklären Sie, was Ihnen in Ihrer Wohngegend gefällt.',variant:'b',readingOverride:[
    AcademyModuleItem('Bitte melden Sie sich bis Donnerstag für den Ausflug an. Die Fahrt kostet 15 Euro.','متى ينتهي التسجيل؟',['الأربعاء','الخميس','الجمعة'],'الخميس','bis Donnerstag يحدد آخر موعد.',[]),
    AcademyModuleItem('Die Praxis zieht nächste Woche in die Gartenstraße 8. Die Telefonnummer bleibt gleich.','ما الذي سيتغير؟',['العنوان','رقم الهاتف','اسم الطبيب'],'العنوان','zieht ... in تدل على الانتقال إلى عنوان آخر.',[]),
    AcademyModuleItem('Ich kann heute nicht kochen. Wollen wir stattdessen etwas bestellen?','ماذا يقترح الكاتب؟',['الطبخ معًا','طلب الطعام','إلغاء العشاء'],'طلب الطعام','bestellen تعني الطلب.',[]),
  ]),
  LinaExamContent('B1',20,'Das Jugendzentrum sucht Ehrenamtliche für einen Sprachclub. Die Treffen finden zweimal im Monat statt. Vorkenntnisse sind nicht nötig, aber Interessierte müssen an einer kurzen Einführung teilnehmen.',[
    AcademyModuleItem('','Wie oft trifft sich der Sprachclub?',['Jeden Tag','Zweimal im Monat','Einmal im Jahr'],'Zweimal im Monat','zweimal im Monat تعني مرتين في الشهر.',[]),
    AcademyModuleItem('','Was müssen Interessierte tun?',['Eine Einführung besuchen','Eine Prüfung bestehen','Eine Gebühr bezahlen'],'Eine Einführung besuchen','يجب حضور لقاء تعريفي.',[]),
  ],'Schreiben Sie eine E-Mail an einen Verein. Fragen Sie nach einer freiwilligen Tätigkeit, erklären Sie Ihre Motivation und nennen Sie Ihre verfügbaren Zeiten.','Sollten Schulen mehr praktische Projekte anbieten? Begründen Sie Ihre Meinung und nennen Sie ein Beispiel.',variant:'b',readingOverride:[
    AcademyModuleItem('Die Reparatur ist kostenlos, sofern das Gerät noch unter Garantie steht. Schäden durch falsche Bedienung sind ausgeschlossen.','متى يكون الإصلاح مجانيًا؟',['دون شروط','ضمن الضمان مع مراعاة الاستثناء','بعد انتهاء الضمان'],'ضمن الضمان مع مراعاة الاستثناء','sofern تحدد الشرط وausgeschlossen يوضح الاستثناء.',[]),
    AcademyModuleItem('Viele Mitarbeitende begrüßen das Homeoffice. Manche wünschen sich jedoch regelmäßige Treffen, um den persönlichen Austausch zu erhalten.','ما التحفظ المذكور؟',['رفض العمل عن بعد','الرغبة في لقاءات منتظمة','رفض التواصل الشخصي'],'الرغبة في لقاءات منتظمة','jedoch يقدم تحفظًا.',[]),
    AcademyModuleItem('Der Kurs findet nur statt, wenn sich mindestens acht Personen anmelden. Andernfalls erhalten Sie Ihr Geld zurück.','ماذا يحدث إذا لم يكتمل العدد؟',['تسترد الرسوم','تدفع مبلغًا إضافيًا','تعقد الدورة حتمًا'],'تسترد الرسوم','andernfalls تعني وإلا.',[]),
  ]),
  LinaExamContent('B2',25,'Die Hochschule erprobt ein digitales Beratungssystem. Erste Rückmeldungen sind positiv, allerdings wurden Studierende ohne regelmäßigen Internetzugang bislang kaum berücksichtigt. Vor der dauerhaften Einführung soll deshalb eine breitere Befragung stattfinden.',[
    AcademyModuleItem('','Welche Einschränkung gibt es?',['Alle Gruppen sind vertreten','Eine Gruppe wurde kaum berücksichtigt','Es gibt keine Rückmeldungen'],'Eine Gruppe wurde kaum berücksichtigt','kaum berücksichtigt تعني لم تؤخذ في الاعتبار إلا قليلًا.',[]),
    AcademyModuleItem('','Was soll vor der Einführung geschehen?',['Eine breitere Befragung','Eine sofortige Abschaltung','Eine Preiserhöhung'],'Eine breitere Befragung','المطلوب استطلاع أوسع.',[]),
  ],'Nehmen Sie Stellung zur Einführung digitaler Beratungsangebote. Erläutern Sie Nutzen und mögliche Zugangshürden und schlagen Sie Maßnahmen vor.','Diskutieren Sie, wie Unternehmen Weiterbildung und Arbeitsbelastung miteinander vereinbaren können.',variant:'b',readingOverride:[
    AcademyModuleItem('Die Maßnahme senkt zwar den Energieverbrauch im Betrieb, erfordert jedoch beträchtliche Anfangsinvestitionen.','ما التوازن الذي يعرضه النص؟',['توفير الطاقة مقابل تكلفة البداية','عدم وجود تكاليف','زيادة الاستهلاك دائمًا'],'توفير الطاقة مقابل تكلفة البداية','zwar ... jedoch تقابل الفائدة بالقيد.',[]),
    AcademyModuleItem('Die Förderung wird nur gewährt, sofern das Vorhaben vor der Antragstellung noch nicht begonnen wurde.','ما شرط التمويل؟',['بدء المشروع قبل الطلب','عدم بدء المشروع قبل الطلب','انتهاء المشروع'],'عدم بدء المشروع قبل الطلب','sofern تحدد شرطًا.',[]),
    AcademyModuleItem('Die Nachfrage hat zugenommen. Ob dies dauerhaft ist, hängt unter anderem von der weiteren Preisentwicklung ab.','ما الذي لا يزال غير محسوم؟',['ارتفاع الطلب سابقًا','استمرار ارتفاع الطلب','وجود الأسعار'],'استمرار ارتفاع الطلب','dauerhaft تشير إلى الاستمرار.',[]),
  ]),
  LinaExamContent('C1',30,'Eine Evaluation bescheinigt dem Programm eine hohe Akzeptanz unter den Teilnehmenden. Die Befragung erfasst jedoch weder langfristige Lernerfolge noch Personen, die das Programm abgebrochen haben. Die Aussagekraft der Ergebnisse ist somit begrenzt.',[
    AcademyModuleItem('','Was wurde festgestellt?',['Hohe Akzeptanz unter Teilnehmenden','Gesicherte langfristige Lernerfolge','Ergebnisse aller Abbrechenden'],'Hohe Akzeptanz unter Teilnehmenden','Akzeptanz لا تعني بالضرورة نجاحًا طويل الأمد.',[]),
    AcademyModuleItem('','Warum ist die Aussagekraft begrenzt?',['Wichtige Gruppen und Ergebnisse fehlen','Alle Daten sind erfunden','Es gab keine Teilnehmenden'],'Wichtige Gruppen und Ergebnisse fehlen','لم تشمل الدراسة المنسحبين والنتائج طويلة الأمد.',[]),
  ],'Verfassen Sie eine differenzierte Bewertung eines Bildungsprogramms. Trennen Sie Zufriedenheit, nachgewiesene Lernerfolge und methodische Grenzen.','Erörtern Sie, wie Institutionen mit unvollständiger Evidenz umgehen sollten, und begründen Sie konkrete Kriterien.',variant:'b',readingOverride:[
    AcademyModuleItem('Die Autorin bestreitet nicht, dass die Reform Vorteile haben könnte. Sie bezweifelt vielmehr, dass die vorliegenden Zahlen deren Umfang belegen.','ما موضع اعتراض الكاتبة؟',['إمكان وجود أي فائدة','قدرة الأرقام على إثبات حجم الفائدة','وجود الإصلاح نفسه'],'قدرة الأرقام على إثبات حجم الفائدة','vielmehr يحدد موضع الاعتراض.',[]),
    AcademyModuleItem('Aus der beobachteten Entwicklung lässt sich ohne Kenntnis der Ausgangsbedingungen kein belastbarer Vergleich ableiten.','ما الشرط اللازم للمقارنة؟',['معرفة ظروف البداية','تجاهل ظروف البداية','زيادة عدد الاستنتاجات'],'معرفة ظروف البداية','ohne Kenntnis تعني دون معرفة.',[]),
    AcademyModuleItem('Der Bericht empfiehlt eine schrittweise Einführung, nicht zuletzt um mögliche Nebenwirkungen frühzeitig erfassen zu können.','لماذا يوصى بالتدرج؟',['لاستبعاد التقييم','لرصد الآثار الجانبية مبكرًا','لإلغاء المشروع'],'لرصد الآثار الجانبية مبكرًا','frühzeitig erfassen تعني رصدًا مبكرًا.',[]),
  ]),
  LinaExamContent('C2',35,'Der Ausschuss betrachtet die bisherigen Resultate als ermutigend, ohne daraus bereits einen Anspruch auf flächendeckende Übertragbarkeit abzuleiten. Ausschlaggebend sei, ob die Voraussetzungen in anderen Kontexten hinreichend vergleichbar seien.',[
    AcademyModuleItem('','Welche Schlussfolgerung wird ausdrücklich vermieden?',['Eine generelle Übertragbarkeit','Eine positive Zwischenbewertung','Die Untersuchung weiterer Kontexte'],'Eine generelle Übertragbarkeit','لم يُستنتج إمكان التعميم.',[]),
    AcademyModuleItem('','Worauf kommt es laut Ausschuss an?',['Auf vergleichbare Voraussetzungen','Auf eine möglichst kurze Debatte','Auf die bloße Zahl der Berichte'],'Auf vergleichbare Voraussetzungen','hinreichend vergleichbar تعني قابلة للمقارنة بدرجة كافية.',[]),
  ],'Analysieren Sie eine positive Zwischenbilanz einer Reform, deren Übertragbarkeit ungeklärt ist. Entwickeln Sie eine Empfehlung mit überprüfbaren Bedingungen und Grenzen.','Verteidigen Sie eine Position zur Abwägung zwischen Innovationsfreiheit und öffentlicher Verantwortung. Präzisieren Sie mögliche Ausnahmen.',variant:'b',readingOverride:[
    AcademyModuleItem('Dass die Einwände bislang nicht entkräftet wurden, bedeutet keineswegs, dass die vorgeschlagene Lösung grundsätzlich untauglich wäre.','ما الذي لا يمكن استنتاجه؟',['أن الاعتراضات لم تُدحض','أن الحل غير صالح من حيث المبدأ','أن الاعتراضات موجودة'],'أن الحل غير صالح من حيث المبدأ','keineswegs تنفي لزوم الاستنتاج.',[]),
    AcademyModuleItem('Die Zustimmung erfolgte vorbehaltlich einer erneuten Prüfung, falls sich die Rahmenbedingungen wesentlich ändern sollten.','ما القيد على الموافقة؟',['موافقة غير مشروطة','مراجعة جديدة عند تغير الظروف جوهريًا','رفض مسبق لجميع التغييرات'],'مراجعة جديدة عند تغير الظروف جوهريًا','vorbehaltlich تدل على شرط أو تحفظ.',[]),
    AcademyModuleItem('Der Verfasser räumt dem Gegenargument Gewicht ein, hält dessen Konsequenzen jedoch für weiterreichend, als die Daten rechtfertigen.','كيف يقيّم الحجة المعارضة؟',['يعترف بوزنها لكن ينتقد تجاوز النتائج للأدلة','يرفضها دون نقاش','يقبل نتائجها دون قيد'],'يعترف بوزنها لكن ينتقد تجاوز النتائج للأدلة','weiterreichend als ... rechtfertigen تعني أبعد مما تبرره الأدلة.',[]),
  ]),
];
List<LinaExamContent> linaExamFormsFor(String band)=>[
  ...linaExamForms.where((f)=>f.band==band),...linaExamAlternateForms.where((f)=>f.band==band),
];
({int reading,int listening}) linaExamScore(LinaExamContent form,List<String> responses){
  if(responses.length!=form.count)throw ArgumentError('Incomplete response list');
  final reading=form.reading;
  return (reading:reading.indexed.where((e)=>e.$2.accepts(responses[e.$1])).length,
    listening:form.listening.indexed.where((e)=>e.$2.accepts(responses[reading.length+e.$1])).length);
}
int linaExamSeconds(DateTime deadline,DateTime now)=>math.max(0,(deadline.difference(now).inMilliseconds/1000).ceil());
String linaExamResultKey(LinaExamContent f)=>'studio.lina.exam-room.v1.${f.band}${f.variant=='a'?'':'.${f.variant}'}';
class LinaExamAttempt {
  const LinaExamAttempt(this.reading,this.listening,this.writingSubmitted,this.spoken,
    this.expired,this.date,this.missed,this.unanswered);
  final int reading,listening;
  final bool writingSubmitted,spoken,expired;
  final String date;
  final List<int> missed,unanswered;
  Map<String,dynamic> toJson()=>{'reading':reading,'listening':listening,
    'writingSubmitted':writingSubmitted,'speakingSelfReported':spoken,'expired':expired,'date':date,
    'missed':missed,'unanswered':unanswered};
  static LinaExamAttempt? parse(Object? raw,LinaExamContent f){
    if(raw is! Map)return null;
    final r=raw['reading'],h=raw['listening'],date=raw['date'];
    if(r is! int||h is! int||r<0||r>f.reading.length||h<0||h>f.listening.length||
      date is! String||DateTime.tryParse(date)==null)return null;
    List<int> indexes(Object? value)=>value is List
      ?value.whereType<int>().where((i)=>i>=0&&i<f.objective.length).toSet().toList():[];
    return LinaExamAttempt(r,h,raw['writingSubmitted']==true,raw['speakingSelfReported']==true,
      raw['expired']==true,date,indexes(raw['missed']),indexes(raw['unanswered']));
  }
}
List<LinaExamAttempt> linaExamHistory(Learning l,LinaExamContent f){
  try{
    final raw=jsonDecode(l.prefs.getString(linaExamResultKey(f))??'null');
    if(raw is! Map)return [];
    final history=raw['history'];
    if(history is List)return history.map((v)=>LinaExamAttempt.parse(v,f)).whereType<LinaExamAttempt>().take(10).toList();
    final old=LinaExamAttempt.parse(raw,f);
    return old==null?[]:[old];
  }catch(_){return [];}
}
Future<void> saveLinaExamResult(Learning l,LinaExamContent f,List<String> responses,{required bool spoke,required bool expired})async{
  final score=linaExamScore(f,responses);
  final attempt=LinaExamAttempt(score.reading,score.listening,responses[f.objective.length].trim().isNotEmpty,
    spoke,expired,Learning.date(DateTime.now()),
    [for(final e in f.objective.indexed)if(!e.$2.accepts(responses[e.$1]))e.$1],
    [for(final e in f.objective.indexed)if(responses[e.$1].trim().isEmpty)e.$1]);
  final history=[attempt,...linaExamHistory(l,f)].take(10).map((a)=>a.toJson()).toList();
  if(!await l.prefs.setString(linaExamResultKey(f),jsonEncode({...attempt.toJson(),'history':history})))throw StateError('Save failed');
}
class LinaExamHistoryPage extends StatelessWidget{
  const LinaExamHistoryPage({super.key,required this.l,required this.form});
  final Learning l;
  final LinaExamContent form;
  @override Widget build(BuildContext context){
    final history=linaExamHistory(l,form);
    return Scaffold(appBar:AppBar(title:Text('نتائجي · ${form.band} / ${form.variant.toUpperCase()}')),
      body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
        LinaCoach(title:'راجع محاولاتك',message:'آخر عشر محاولات لهذا النموذج على الجهاز. لا نحفظ نصوص إجاباتك أو تسجيلاتك.',mood:'welcome'),
        const SizedBox(height:12),
        if(history.isEmpty)const Text('لا توجد محاولات محفوظة بعد.'),
        for(final entry in history.indexed)Padding(padding:const EdgeInsets.only(bottom:10),child:GlassPanel(
          child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            heading(entry.$1==0?'آخر محاولة':entry.$2.date),
            caption('${entry.$2.date} · ${entry.$2.expired?'انتهى الوقت':'تم التسليم'}'),
            Text('Lesen: ${entry.$2.reading} / ${form.reading.length}'),
            Text('Hören: ${entry.$2.listening} / ${form.listening.length}'),
            caption(entry.$2.writingSubmitted?'سلّمت مهمة الكتابة (غير مصححة آليًا)':'لم تسلّم كتابة'),
            caption(entry.$2.spoken?'أفدت بأنك أجبت شفهيًا':'لم تؤكد الإجابة الشفهية'),
            if(entry.$2.missed.isNotEmpty)ExpansionTile(tilePadding:EdgeInsets.zero,title:const Text('راجع الأسئلة التي تحتاج تدريبًا'),
              children:[for(final i in entry.$2.missed)Padding(padding:const EdgeInsets.only(bottom:12),child:Column(
                crossAxisAlignment:CrossAxisAlignment.stretch,children:[
                  caption(entry.$2.unanswered.contains(i)?'سؤال بلا إجابة':'إجابة تحتاج مراجعة'),
                  german(i<form.reading.length?form.objective[i].passage:form.audio,size:15),
                  Text(form.objective[i].prompt),Text(form.objective[i].model),caption(form.objective[i].why),
                ]))]),
          ]))),
        caption('النتائج خاصة بكل نموذج، ولا تعادل درجات أو شهادات Goethe أو telc أو ÖSD.'),
      ])));
  }
}
class LinaExamHub extends StatefulWidget{
  const LinaExamHub({super.key,required this.l});
  final Learning l;
  @override State<LinaExamHub> createState()=>_LinaExamHubState();
}
class _LinaExamHubState extends State<LinaExamHub>{
  late String band=widget.l.level;
  String variant='a';
  @override Widget build(BuildContext context){
    final forms=linaExamFormsFor(band);
    final f=forms.firstWhere((v)=>v.variant==variant);
    final history=linaExamHistory(widget.l,f);
    return Scaffold(appBar:AppBar(title:const Text('Lina Exam Center')),body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
      LinaCoach(title:'قاعة الامتحان',message:'اختر نموذجًا أصليًا A أو B لكل مستوى. تمارين قصيرة لأربع مهارات، مستوحاة من أنواع المهام الشائعة، وليست نماذج رسمية أو شهادات Goethe أو telc أو ÖSD. القراءة والاستماع بتصحيح موضوعي، والكتابة والتحدث للتقييم الذاتي.',mood:'welcome'),
      const SizedBox(height:12),
      Wrap(spacing:8,children:[for(final v in linaExamForms)ChoiceChip(label:Text(v.band),selected:band==v.band,onSelected:(_)=>setState(()=>band=v.band))]),
      const SizedBox(height:12),
      Wrap(spacing:8,children:[for(final form in forms)ChoiceChip(
        key:ValueKey('exam-variant:${form.variant}'),label:Text('النموذج ${form.variant.toUpperCase()}'),
        selected:variant==form.variant,onSelected:(_)=>setState(()=>variant=form.variant))]),
      const SizedBox(height:12),
      GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        heading('$band · ${f.minutes} دقيقة تدريبية'),
        Text('Lesen · Hören · Schreiben · Sprechen'),
        const SizedBox(height:8),
        caption('${f.reading.length} قراءة · ${f.listening.length} استماع · مهمة كتابة · مهمة تحدث'),
        caption('الصوت من محرك النطق الألماني في الجهاز. يمكن تجاوز الاستماع إذا لم يتوفر. التحدث بصوت عالٍ دون تسجيل أو تقييم آلي. لا تظهر الحلول حتى التسليم.'),
        if(history.isNotEmpty)...[
          const SizedBox(height:8),
          Text('آخر نتيجة: قراءة ${history.first.reading}/${f.reading.length} · استماع ${history.first.listening}/${f.listening.length}'),
          TextButton.icon(key:const ValueKey('exam-history'),onPressed:()=>Navigator.push(context,
            MaterialPageRoute(builder:(_)=>LinaExamHistoryPage(l:widget.l,form:f))),
            icon:const Icon(Icons.history),label:Text('سجل المحاولات (${history.length})')),
        ],
        const SizedBox(height:12),
        PrismAction(label:'ابدأ الامتحان',icon:Icons.timer_outlined,onTap:()async{
          await Navigator.push(context,MaterialPageRoute(builder:(_)=>LinaExamRoom(l:widget.l,form:f)));
          if(mounted)setState((){});
        }),
      ])),
      const SizedBox(height:12),
      GlassPanel(child:ListTile(contentPadding:EdgeInsets.zero,
        leading:const Icon(Icons.assignment_outlined),title:const Text('نماذج القراءة والقواعد القصيرة'),
        subtitle:caption('التدريبات الأصلية السابقة واختبار أساسيات A1'),
        trailing:const Icon(Icons.chevron_left),onTap:()=>Navigator.push(context,
          MaterialPageRoute(builder:(_)=>AcademyModuleHub(l:widget.l,exam:true))))),
    ])));
  }
}
class LinaExamRoom extends StatefulWidget{
  const LinaExamRoom({super.key,required this.l,required this.form,this.playOverride});
  final Learning l;
  final LinaExamContent form;
  final Future<bool> Function(String)? playOverride;
  @override State<LinaExamRoom> createState()=>_LinaExamRoomState();
}
class _LinaExamRoomState extends State<LinaExamRoom> with WidgetsBindingObserver{
  LinaExamContent get f=>widget.form;
  late final items=f.objective;
  late final responses=List<String>.filled(f.count,'');
  late final deadline=DateTime.now().add(Duration(minutes:f.minutes));
  final input=TextEditingController(),tts=FlutterTts();
  Timer? timer;
  int at=0,plays=0,generation=0;
  bool heard=false,playing=false,spoke=false,finished=false,saving=false,expired=false,submitted=false;
  String status='';
  late int remaining=linaExamSeconds(deadline,DateTime.now());
  bool get locked=>submitted||saving||remaining==0;
  bool get listening=>at>=f.reading.length&&at<items.length;
  @override void initState(){
    super.initState();WidgetsBinding.instance.addObserver(this);
    timer=Timer.periodic(const Duration(seconds:1),(_)=>tick());
  }
  void tick(){
    if(!mounted||submitted)return;
    final value=linaExamSeconds(deadline,DateTime.now());
    if(value==0){setState(()=>remaining=0);unawaited(submit(timeout:true));}
    else if(value!=remaining)setState(()=>remaining=value);
  }
  Future<void> stopAudio()async{
    generation++;
    if(mounted)setState(()=>playing=false);
    if(widget.playOverride==null){try{await tts.stop();}catch(_){}}
  }
  @override void didChangeAppLifecycleState(AppLifecycleState state){
    if(state==AppLifecycleState.resumed){tick();}
    else{unawaited(stopAudio());}
  }
  @override void dispose(){
    WidgetsBinding.instance.removeObserver(this);timer?.cancel();generation++;input.dispose();
    if(widget.playOverride==null)unawaited(tts.stop().then<void>((_){}).catchError((Object _){}));
    super.dispose();
  }
  Future<void> play()async{
    if(locked||playing||plays>=2)return;
    final token=++generation;
    setState((){playing=true;status='';});
    try{
      if(widget.playOverride!=null){
        if(!await widget.playOverride!(f.audio))throw StateError('Unavailable');
      }else{
        final ready=await tts.isLanguageAvailable('de-DE');
        if(ready!=true&&ready!=1)throw StateError('Unavailable');
        await tts.setLanguage('de-DE');await tts.setSpeechRate(.43);await tts.awaitSpeakCompletion(true);
        if(!mounted||token!=generation)return;
        final result=await tts.speak(f.audio);
        if(result!=1&&result!=true)throw StateError('Unavailable');
      }
      if(mounted&&token==generation&&!locked)setState((){heard=true;plays++;});
    }catch(_){if(mounted&&token==generation)setState(()=>status='تعذّر تشغيل الصوت. يمكنك تجاوز الاستماع.');}
    finally{if(mounted&&token==generation)setState(()=>playing=false);}
  }
  void go(int next){
    if(locked||playing||next<0||next>=f.count)return;
    FocusScope.of(context).unfocus();
    setState((){at=next;status='';input.text=at==items.length?responses[at]:'';});
  }
  Future<void> confirm()async{
    if(locked)return;
    final unanswered=responses.take(items.length).where((r)=>r.isEmpty).length;
    final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
      title:const Text('تسليم الامتحان؟'),content:Text('$unanswered سؤال موضوعي بلا إجابة. بعد التسليم لا يمكن تعديل الإجابات.'),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('متابعة الامتحان')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('سلّم الآن'))]));
    if(yes==true&&mounted&&!submitted)await submit();
  }
  Future<void> submit({bool timeout=false})async{
    if(saving||finished)return;
    final first=!submitted;
    final wasPlaying=playing;
    setState((){
      saving=true;status='';
      if(first){submitted=true;expired=timeout||linaExamSeconds(deadline,DateTime.now())==0;}
    });
    if(first){
      timer?.cancel();
      // Invalidate pending playback immediately; a native audio call must
      // not delay submission, even if the device engine does not respond.
      generation++;
      playing=false;
      if(wasPlaying&&widget.playOverride==null){
        unawaited(tts.stop().timeout(const Duration(seconds:2)).then<void>((_){}).catchError((Object _){}));
      }
    }
    try{
      await saveLinaExamResult(widget.l,f,List.of(responses),spoke:spoke,expired:expired);
      if(mounted)setState(()=>finished=true);
    }catch(_){if(mounted)setState(()=>status='تعذّر حفظ التقرير. أعد المحاولة دون تغيير الإجابات.');}
    finally{if(mounted)setState(()=>saving=false);}
  }
  @override Widget build(BuildContext context){
    final score=linaExamScore(f,responses);
    final time='${remaining~/60}:${(remaining%60).toString().padLeft(2,'0')}';
    return Scaffold(appBar:AppBar(title:Text('Lina Exam · ${f.band}'),actions:[
      if(!submitted)Padding(padding:const EdgeInsets.all(12),child:Center(child:Text(time,style:const TextStyle(fontWeight:FontWeight.bold)))),
    ]),body:GlassBackdrop(child:ListView(key:ValueKey('exam-$submitted-$finished'),padding:const EdgeInsets.all(16),children:[
      if(finished)...[
        heading(expired?'انتهى الوقت':'تم تسليم الامتحان'),
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Text('Lesen: ${score.reading} / ${f.reading.length}'),
          Text('Hören: ${score.listening} / ${f.listening.length}'),
          caption('الكتابة والتحدث غير مصححين آليًا. هذه ليست نتيجة مستوى معتمدة.'),
        ])),
        for(final entry in items.indexed)Padding(padding:const EdgeInsets.only(top:8),child:GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          if(entry.$1>=f.reading.length)german(f.audio,size:15)else german(entry.$2.passage,size:15),
          Text(entry.$2.prompt),caption('إجابتك: ${responses[entry.$1].isEmpty?'لم تجب':responses[entry.$1]}'),Text(entry.$2.model),Text(entry.$2.why),
        ]))),
        const SizedBox(height:10),
        heading('Schreiben · تقييم ذاتي'),Text(f.writing),
        SelectableText(responses[items.length].isEmpty?'لم تسلّم نصًا':responses[items.length]),
        const Text('راجع إنجاز المطلوب، الترابط، المفردات والقواعد والإملاء. اطلب تصحيحًا بشريًا قبل اعتبار المهمة متقنة.'),
        const SizedBox(height:10),
        heading('Sprechen · تقييم ذاتي'),Text(f.speaking),
        caption(spoke?'أشرت إلى أنك أجبت شفهيًا.':'لم تؤكد الإجابة الشفهية.'),
        const Text('راجع وضوح النطق، الطلاقة، تنظيم الأفكار وإنجاز المطلوب. لم يسجل التطبيق صوتك أو يقيمه.'),
        const SizedBox(height:12),
        fullButton('العودة إلى مركز الامتحانات',()=>Navigator.pop(context)),
      ]else if(submitted)...[
        heading('تم إغلاق الإجابات'),if(status.isNotEmpty)Text(status),
        if(saving)const LinearProgressIndicator()else fullButton('أعد حفظ التقرير',()=>submit()),
      ]else...[
        progress((at+1)/f.count),
        caption('${at+1} / ${f.count} · الوقت المتبقي $time'),
        const SizedBox(height:10),
        Wrap(spacing:5,runSpacing:4,children:[for(var i=0;i<f.count;i++)ChoiceChip(
          label:Text('${i+1}'),avatar:(i==f.count-1?spoke:responses[i].trim().isNotEmpty)?const Icon(Icons.check,size:14):null,
          selected:i==at,onSelected:playing||locked?null:(_)=>go(i))]),
        caption('تمت الإجابة عن ${responses.take(f.count-1).where((r)=>r.trim().isNotEmpty).length+(spoke?1:0)} من ${f.count} مهام'),
        const SizedBox(height:10),
        if(at<items.length)...[
          heading(listening?'Hören · الاستماع':'Lesen · القراءة'),
          const SizedBox(height:8),
          if(listening)...[
            OutlinedButton.icon(onPressed:playing?()=>stopAudio():plays>=2||locked?null:play,icon:Icon(playing?Icons.stop:Icons.headphones),label:Text(playing?'إيقاف':'استمع · $plays / 2')),
            if(!heard)caption('أكمل تشغيل المقطع قبل الإجابة، أو انتقل للسؤال التالي.'),
          ]else german(items[at].passage,size:18),
          const SizedBox(height:8),Text(items[at].prompt),
          for(final option in items[at].options)Padding(padding:const EdgeInsets.only(top:7),child:OutlinedButton(
            style:OutlinedButton.styleFrom(backgroundColor:responses[at]==option?const Color(0xff7250b3):null,foregroundColor:responses[at]==option?Colors.white:null),
            onPressed:locked||playing||(listening&&!heard)?null:()=>setState(()=>responses[at]=option),child:Text(option))),
        ]else if(at==items.length)...[
          heading('Schreiben · الكتابة'),Text(f.writing),const SizedBox(height:8),
          TextField(controller:input,enabled:!locked,textDirection:TextDirection.ltr,minLines:5,maxLines:10,maxLength:4000,onChanged:(v)=>responses[at]=v,
            decoration:const InputDecoration(labelText:'Ihre Antwort',border:OutlineInputBorder())),
        ]else...[
          heading('Sprechen · التحدث'),Text(f.speaking),
          caption('تحدث بصوت عالٍ. لا تسجيل ولا تصحيح آلي في هذه المحاكاة.'),
          CheckboxListTile(value:spoke,onChanged:locked?null:(v)=>setState(()=>spoke=v??false),title:const Text('أجبت شفهيًا')),
        ],
        if(status.isNotEmpty)Text(status),
        const SizedBox(height:12),
        Row(children:[
          Expanded(child:OutlinedButton(onPressed:at==0||playing||locked?null:()=>go(at-1),child:const Text('السابق'))),
          const SizedBox(width:8),
          Expanded(child:FilledButton(onPressed:playing||locked?null:at==f.count-1?confirm:()=>go(at+1),child:Text(at==f.count-1?'التسليم':'التالي'))),
        ]),
        TextButton(onPressed:locked||playing?null:confirm,child:const Text('تسليم الامتحان')),
        caption('الإجابات تُحفظ في هذه المحاولة حتى التسليم. الخروج قبل التسليم يفقد المحاولة غير المكتملة.'),
      ],
    ])));
  }
}
