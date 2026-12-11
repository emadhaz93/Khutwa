part of 'main.dart';

const extraScenarios=<Scenario>[
  Scenario('bakery','شراء الخبز','البائع','A1-04.webp','A1',[
    Turn('Guten Morgen! Was darf es sein?','صباح الخير! ماذا ترغب؟',['Zwei Brötchen, bitte.','Zwei Stunden, bitte.','Ich bin zwei.'],0,'Brötchen تعني خبزًا صغيرًا؛ استخدم العدد قبل الاسم.'),
    Turn('Möchten Sie noch etwas?','هل ترغب بشيء آخر؟',['Nein, ich bin hier.','Nein, ich fahre.','Nein, das ist alles.'],2,'Das ist alles = هذا كل شيء.'),
    Turn('Zahlen Sie bar oder mit Karte?','هل تدفع نقدًا أم بالبطاقة؟',['Mit meiner Schwester.','Mit dem Zug.','Mit Karte, bitte.'],2,'Mit Karte تعني بالبطاقة.'),
    Turn('Vielen Dank und einen schönen Tag!','شكرًا جزيلًا ويومًا سعيدًا!',['Danke, gleichfalls!','Danke, gestern.','Danke, um sieben.'],0,'gleichfalls = ولك أيضًا.')
  ]),
  Scenario('directions','السؤال عن الطريق','أحد المارة','A1-11.webp','A1',[
    Turn('Kann ich Ihnen helfen?','هل أستطيع مساعدتك؟',['Wo ist die Post?','Was kostet die Post?','Wann isst die Post?'],0,'Wo للسؤال عن المكان.'),
    Turn('Gehen Sie geradeaus bis zur Ampel.','سر مستقيمًا حتى إشارة المرور.',['Ich kaufe eine Ampel.','Ich trinke geradeaus.','Bis zur Ampel, richtig?'],2,'bis zur = حتى الوصول إلى.'),
    Turn('Dann biegen Sie links ab.','ثم انعطف يسارًا.',['Also nach Hause?','Also nach rechts?','Also nach links?'],2,'links يسار، rechts يمين.'),
    Turn('Die Post ist neben der Bank.','البريد بجانب المصرف.',['Vielen Dank für Ihre Hilfe.','Vielen Dank für das Essen.','Vielen Dank für den Kaffee.'],0,'für Ihre Hilfe = على مساعدتك.')
  ]),
  Scenario('return','إرجاع سلعة','موظف المتجر','A1-08.webp','A2',[
    Turn('Was kann ich für Sie tun?','كيف يمكنني مساعدتك؟',['Ich möchte diese Hose zurückgeben.','Ich möchte diese Hose anziehen.','Ich möchte eine Hose bestellen.'],0,'zurückgeben = يعيد السلعة.'),
    Turn('Warum möchten Sie sie zurückgeben?','لماذا تريد إرجاعها؟',['Weil sie mir zu klein ist.','Weil ich eine Rechnung brauche.','Weil sie gestern angekommen ist.'],0,'zu klein = صغيرة أكثر من اللازم.'),
    Turn('Haben Sie den Kassenbon dabei?','هل لديك إيصال الشراء معك؟',['Ja, hier bin ich.','Ja, hier ist er.','Ja, hier ist sie.'],1,'Kassenbon مذكر، لذا er.'),
    Turn('Möchten Sie Ihr Geld zurück oder eine andere Größe?','هل تريد استرداد نقودك أم مقاسًا آخر؟',['Eine andere Größe, bitte.','Eine andere Uhrzeit, bitte.','Eine andere Straße, bitte.'],0,'eine andere Größe = مقاس آخر.')
  ]),
  Scenario('hotel','تسجيل الوصول للفندق','موظفة الاستقبال','A2-01.webp','A2',[
    Turn('Haben Sie reserviert?','هل لديك حجز؟',['Ja, auf den Namen Saleh.','Ja, in den Namen Saleh.','Ja, mit dem Namen wohnen.'],0,'auf den Namen = باسم.'),
    Turn('Sie bleiben zwei Nächte, richtig?','ستقيم ليلتين، صحيح؟',['Ja, seit Sonntag.','Ja, vor Sonntag.','Ja, bis Sonntag.'],2,'bis يحدد نهاية الإقامة.'),
    Turn('Das Frühstück gibt es von sieben bis zehn Uhr.','الإفطار من السابعة حتى العاشرة.',['Wo arbeitet das Frühstück?','Wo findet das Frühstück statt?','Wo fährt das Frühstück ab?'],1,'stattfinden = يحدث أو يُقام.'),
    Turn('Hier ist Ihre Zimmerkarte.','هذه بطاقة غرفتك.',['Vielen Dank. Gibt es einen Aufzug?','Vielen Dank. Gibt es einen Bahnhof im Zug?','Vielen Dank. Gibt es eine Fahrkarte?'],0,'Aufzug = مصعد.')
  ]),
  Scenario('repair','طلب إصلاح في السكن','إدارة المبنى','A2-01.webp','B1',[
    Turn('Was genau funktioniert nicht?','ما الذي لا يعمل بالتحديد؟',['Die Heizung funktioniert seit gestern nicht mehr.','Ich möchte die Miete erhöhen.','Das Zimmer ist sehr hell.'],0,'seit gestern يحدد بداية المشكلة المستمرة.'),
    Turn('Haben Sie den Thermostat überprüft?','هل فحصت منظم الحرارة؟',['Ja, deshalb ist alles in Ordnung.','Nein, das Problem ist schon gelöst.','Ja, aber das Problem besteht weiterhin.'],2,'weiterhin = لا يزال.'),
    Turn('Ein Techniker könnte morgen zwischen neun und elf kommen.','يمكن لفني الحضور غدًا بين التاسعة والحادية عشرة.',['Er muss nicht kommen, ich habe keine Heizung.','Könnte er etwas später kommen? Ich arbeite bis elf.','Ich habe gestern um elf gegessen.'],1,'könnte صيغة طلب مهذب.'),
    Turn('Dann vereinbaren wir einen Termin um zwölf.','إذًا نتفق على موعد الساعة الثانية عشرة.',['Das passt mir gut, vielen Dank.','Das war gestern, vielen Dank.','Das kostet mir gut, vielen Dank.'],0,'Das passt mir gut = يناسبني.')
  ]),
  Scenario('course','اختيار دورة لغة','مستشارة الدورات','A1-05.webp','B1',[
    Turn('Welche Vorkenntnisse haben Sie?','ما معلوماتك السابقة؟',['Ich habe bereits einen A2-Kurs abgeschlossen.','Ich habe morgen einen A2-Kurs abgeschlossen.','Ich schließe gestern den Kurs ab.'],0,'bereits = بالفعل، abgeschlossen = أتممت.'),
    Turn('Möchten Sie vormittags oder abends lernen?','هل تريد الدراسة صباحًا أم مساءً؟',['Abends, weil arbeite ich tagsüber.','Abends, weil ich arbeite tagsüber.','Abends, weil ich tagsüber arbeite.'],2,'بعد weil يأتي الفعل المصرف في النهاية.'),
    Turn('Der Kurs dauert drei Monate.','تستمر الدورة ثلاثة أشهر.',['Wie lange beginnt der Unterricht?','Wie oft pro Woche findet der Unterricht statt?','Wie oft kostet der Unterricht?'],1,'Wie oft pro Woche = كم مرة أسبوعيًا.'),
    Turn('Sie können sich online anmelden.','يمكنك التسجيل عبر الإنترنت.',['Welche Unterlagen brauche ich dafür?','Welche Unterlagen esse ich dafür?','Welche Unterlagen fahre ich dafür?'],0,'Unterlagen = المستندات.')
  ]),
  Scenario('meeting','اقتراح في اجتماع عمل','زميلة العمل','B2-01.webp','B2',[
    Turn('Wie können wir die Bearbeitungszeit verkürzen?','كيف نقلل مدة المعالجة؟',['Ich schlage vor, wiederkehrende Aufgaben zu automatisieren.','Wir sollten die Bearbeitungszeit verlängern.','Ich halte die Frage für bereits erledigt.'],0,'Ich schlage vor, ... zu = أقترح أن.'),
    Turn('Das könnte allerdings zusätzliche Kosten verursachen.','لكن ذلك قد يسبب تكاليف إضافية.',['Das stimmt. Deshalb entstehen bestimmt keine Kosten.','Das stimmt. Obwohl wir sparen können.','Das stimmt. Dennoch könnten langfristig Kosten eingespart werden.'],2,'Dennoch تربط اعتراضًا بإمكانية أخرى.'),
    Turn('Wie würden Sie den Erfolg messen?','كيف ستقيس النجاح؟',['Ohne konkrete Kriterien.','Anhand der durchschnittlichen Bearbeitungszeit und der Fehlerquote.','Anhand des Wetters und der Bürofarbe.'],1,'anhand + Genitiv = استنادًا إلى.'),
    Turn('Dann testen wir den Vorschlag zunächst im kleinen Rahmen.','إذًا نختبر الاقتراح أولًا على نطاق صغير.',['Einverstanden. Wir sollten die Ergebnisse anschließend auswerten.','Einverstanden. Wir sollten die Ergebnisse vorher vergessen.','Einverstanden. Wir sollten sofort alles abschaffen.'],0,'auswerten = يحلل أو يقيّم النتائج.')
  ]),
  Scenario('complaint','معالجة شكوى خدمة','مسؤول خدمة العملاء','A1-05.webp','B2',[
    Turn('Worin besteht das Problem mit Ihrer Bestellung?','ما مشكلة طلبك؟',['Die Lieferung ist unvollständig angekommen.','Die Lieferung ist vollständig und korrekt.','Ich habe noch nichts bestellt und möchte nichts.'],0,'unvollständig = غير مكتمل.'),
    Turn('Wir können Ihnen eine Ersatzlieferung anbieten.','يمكننا تقديم شحنة بديلة.',['Unter welcher Uhr ist das möglich?','Unter welcher Farbe ist das möglich?','Unter welcher Voraussetzung ist das möglich?'],2,'Voraussetzung = شرط مسبق.'),
    Turn('Wir benötigen einen Nachweis über den fehlenden Artikel.','نحتاج إثباتًا بشأن القطعة الناقصة.',['Ich kann Ihnen meinen Speiseplan schicken.','Ich kann Ihnen Fotos des Paketinhalts zusenden.','Ich kann Ihnen ein Foto der Wettervorhersage schicken.'],1,'Paketinhalt = محتوى الطرد.'),
    Turn('Wir melden uns innerhalb von zwei Werktagen.','سنتواصل خلال يومي عمل.',['Ich wäre Ihnen für eine schriftliche Bestätigung dankbar.','Ich wäre Ihnen für eine weitere Verzögerung dankbar.','Ich wäre Ihnen für keine Antwort dankbar.'],0,'صيغة مهذبة لطلب تأكيد مكتوب.')
  ]),
  Scenario('seminar','مناقشة بحث في ندوة','باحثة','B2-01.webp','C1',[
    Turn('Die Studie zeigt einen deutlichen Zusammenhang. Wie interpretieren Sie ihn?','تظهر الدراسة ارتباطًا واضحًا. كيف تفسره؟',['Der Zusammenhang ist interessant, belegt aber noch keine Kausalität.','Damit ist die Ursache zweifelsfrei bewiesen.','Ein Zusammenhang ist grundsätzlich bedeutungslos.'],0,'الارتباط ليس دليلًا كافيًا على السببية.'),
    Turn('Welche methodische Einschränkung sehen Sie?','ما القيد المنهجي الذي تراه؟',['Jede Einschränkung macht die Studie automatisch wertlos.','Die Schlussfolgerung ersetzt die Datenerhebung.','Mögliche Störvariablen wurden nicht vollständig erfasst.'],2,'Störvariablen = متغيرات مربكة.'),
    Turn('Wie ließe sich die Aussagekraft erhöhen?','كيف يمكن تعزيز قوة النتائج؟',['Durch eine Wiederholung der Behauptung.','Durch eine gezielte Kontrolle relevanter Einflussfaktoren.','Durch den Verzicht auf jede Datenauswertung.'],1,'Aussagekraft = قوة الدلالة.'),
    Turn('Welche Schlussfolgerung wäre derzeit vertretbar?','ما الاستنتاج الممكن الدفاع عنه حاليًا؟',['Die Ergebnisse liefern Hinweise, die weiterer Prüfung bedürfen.','Die Ergebnisse gelten uneingeschränkt für alle Menschen.','Die Ergebnisse beweisen jede denkbare Ursache.'],0,'weiterer Prüfung bedürfen = يحتاج إلى مزيد من الفحص.')
  ]),
  Scenario('debate','مناقشة قرار عام','محاور','B2-01.webp','C2',[
    Turn('Sollte die Nachfrage das einzige Entscheidungskriterium sein?','هل ينبغي أن يكون الطلب معيار القرار الوحيد؟',['Sie ist ein relevantes Indiz, jedoch kein hinreichendes Kriterium.','Sie beweist ausnahmslos den gesellschaftlichen Nutzen.','Jedes andere Kriterium ist grundsätzlich unzulässig.'],0,'hinreichend = كافٍ.'),
    Turn('Welche Aspekte würden Sie zusätzlich einbeziehen?','ما الجوانب التي ستراعيها أيضًا؟',['Ausschließlich dieselbe Nachfrage in anderen Worten.','Nur die Lautstärke der Debatte.','Die Folgekosten sowie den Zugang für benachteiligte Gruppen.'],2,'Folgekosten = التكاليف المترتبة لاحقًا.'),
    Turn('Wie begegnen Sie dem Einwand steigender Kosten?','كيف ترد على اعتراض ارتفاع التكاليف؟',['Jeder Einwand beweist, dass keine Entscheidung möglich ist.','Der Einwand ist berechtigt; er erfordert eine nachvollziehbare Abwägung.','Der Einwand ist irrelevant, weil Kosten nie eine Rolle spielen.'],1,'Abwägung = موازنة الاعتبارات.'),
    Turn('Unter welcher Bedingung wäre ein Pilotprojekt sinnvoll?','تحت أي شرط يكون المشروع التجريبي منطقيًا؟',['Sofern seine Kriterien vorab festgelegt und die Ergebnisse überprüfbar sind.','Sofern keinerlei Ergebnisse erhoben werden.','Sofern die Entscheidung unabhängig vom Ergebnis feststeht.'],0,'sofern = بشرط أن.')
  ])
];
