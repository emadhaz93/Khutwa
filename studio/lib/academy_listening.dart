part of 'main.dart';

/// Original short listening tasks paired with the foundation curriculum.
/// Only exact matches in the credited human recording bank are labeled human.
class AcademyListeningItem {
  const AcademyListeningItem(this.de,this.ar,this.distractors,this.reason);
  final String de,ar,reason;
  final List<String> distractors;
  List<String> get choices{
    final result=List<String>.of(distractors);
    result.insert(de.runes.fold<int>(0,(n,c)=>n+c)%3,ar);
    return result;
  }
}
const academyListening={
  'greetings':AcademyListeningItem('Guten Abend! Ich heiße Anna.','مساء الخير! اسمي آنا.',['صباح الخير! اسمي آنا.','مساء الخير! أسكن في برلين.'],'Abend مساء، وheiße تعني اسمي.'),
  'cafe':AcademyListeningItem('Einen Tee ohne Milch, bitte.','شايًا دون حليب من فضلك.',['قهوة مع الحليب من فضلك.','شايًا مع الحليب من فضلك.'],'Tee شاي، وohne تعني دون.'),
  'station':AcademyListeningItem('Eine Fahrkarte nach Berlin, bitte.','تذكرة إلى برلين من فضلك.',['أين محطة القطار؟','تذكرة إلى هامبورغ من فضلك.'],'nach Berlin تحدد الوجهة.'),
  'introduce':AcademyListeningItem('Ich komme aus Jordanien und wohne in Köln.','أنا من الأردن وأسكن في كولونيا.',['أنا من ألمانيا وأسكن في عمّان.','أنا من كولونيا وأسكن في الأردن.'],'aus للأصل وwohne in للسكن.'),
  'family':AcademyListeningItem('Ich habe einen Bruder und eine Schwester.','لدي أخ وأخت.',['لدي أختان.','ليس لدي إخوة.'],'Bruder أخ وSchwester أخت.'),
  'numbers':AcademyListeningItem('Das kostet vierundzwanzig Euro.','هذا يكلف أربعة وعشرين يورو.',['هذا يكلف اثنين وأربعين يورو.','هذا يكلف أربعة عشر يورو.'],'vierundzwanzig = 24.'),
  'time':AcademyListeningItem('Ich komme um halb neun.','سآتي الثامنة والنصف.',['سآتي التاسعة والنصف.','سآتي التاسعة تمامًا.'],'halb neun = 8:30.'),
  'food':AcademyListeningItem('Nein, danke. Die Rechnung, bitte.','لا شكرًا، الحساب من فضلك.',['نعم، قائمة الطعام من فضلك.','لا شكرًا، ماء من فضلك.'],'Rechnung الحساب.'),
  'shopping':AcademyListeningItem('Haben Sie die Jacke in Größe L?','هل تتوفر السترة بمقاس L؟',['هل يمكنني إرجاع السترة؟','هل تتوفر السترة بمقاس M؟'],'Größe تعني المقاس.'),
  'directions':AcademyListeningItem('Gehen Sie geradeaus und biegen Sie dann links ab.','اذهب مستقيمًا ثم انعطف يسارًا.',['انعطف يمينًا ثم اذهب مستقيمًا.','اذهب مستقيمًا ثم انعطف يمينًا.'],'geradeaus مستقيمًا وlinks يسارًا.'),
  'routine':AcademyListeningItem('Um sieben Uhr stehe ich auf.','أنهض الساعة السابعة.',['أنام الساعة السابعة.','أنهض الساعة الثامنة.'],'aufstehen يعني ينهض.'),
  'work':AcademyListeningItem('Ich arbeite in Hamburg und lerne Deutsch.','أعمل في هامبورغ وأتعلم الألمانية.',['أعمل في برلين وأتعلم الإنجليزية.','أدرس في هامبورغ ولا أعمل.'],'arbeite أعمل وlerne Deutsch أتعلم الألمانية.'),
  'health':AcademyListeningItem('Ich habe seit gestern Kopfschmerzen.','لدي صداع منذ أمس.',['لدي حمى منذ أمس.','لدي صداع منذ صباح اليوم.'],'seit gestern تعني منذ أمس.'),
  'academy-lesson-3':AcademyListeningItem('Gestern bin ich mit dem Zug nach Bonn gefahren.','ذهبت أمس بالقطار إلى بون.',['ذهبت أمس بالحافلة إلى بون.','سأذهب غدًا بالقطار إلى بون.'],'Gestern تعني أمس، mit dem Zug بالقطار، وbin gefahren صيغة الماضي القريب هنا.'),
  'academy-lesson-4':AcademyListeningItem('Ich kann am Montag nicht kommen, weil ich arbeiten muss. Können wir uns am Mittwoch treffen?','لا أستطيع الحضور يوم الاثنين لأن علي العمل. هل يمكننا اللقاء يوم الأربعاء؟',['لا أستطيع الحضور الأربعاء وأقترح الاثنين.','سآتي يوم الاثنين بعد انتهاء العمل.'],'weil تذكر السبب، Montag الاثنين وMittwoch الأربعاء؛ الموعد المقترح هو الأربعاء.'),
  'academy-lesson-14':AcademyListeningItem('Seit drei Tagen funktioniert die Heizung nicht. Morgen bin ich ab zehn Uhr zu Hause.','التدفئة لا تعمل منذ ثلاثة أيام. سأكون غدًا في المنزل ابتداءً من العاشرة.',['التدفئة لا تعمل منذ يومين وسأكون في المنزل من التاسعة.','الثلاجة لا تعمل منذ ثلاثة أيام وسأكون في المنزل اليوم.'],'seit للمدة المستمرة، Heizung التدفئة، وab zehn Uhr ابتداءً من العاشرة.'),
};

class AcademyListeningPage extends StatefulWidget{
  const AcademyListeningPage({super.key,required this.l,required this.unit, this.playOverride});
  final Learning l;
  final Unit unit;
  final Future<bool> Function(String)? playOverride;
  @override State<AcademyListeningPage> createState()=>_AcademyListeningPageState();
}
class _AcademyListeningPageState extends State<AcademyListeningPage>{
  late final Future<HumanVoiceBank> bank=HumanVoiceBank.load();
  final player=HumanReferencePlayer();
  final tts=FlutterTts();
  bool heard=false,busy=false;
  String? answer;
  String status='';
  AcademyListeningItem get item=>academyListening[widget.unit.id]!;
  @override void dispose(){unawaited(player.close().catchError((Object _){}));if(widget.playOverride==null)unawaited(tts.stop().then<void>((_){}).catchError((Object _){}));super.dispose();}
  Future<void> play(HumanClip? clip)async{
    if(busy)return;
    setState((){busy=true;status='';});
    try{
      if(widget.playOverride!=null){
        if(!await widget.playOverride!(item.de))throw StateError('unavailable');
      }else if(clip!=null){
        await player.play(clip.file);
      }else{
        final available=await tts.isLanguageAvailable(germanCourseLanguage.voiceLocale);
        if(available!=true&&available!=1)throw StateError('voice unavailable');
        await tts.setLanguage(germanCourseLanguage.voiceLocale);
        await tts.setSpeechRate(.40);
        if(!mounted)return;
        final result=await tts.speak(item.de);
        if(result!=1&&result!=true)throw StateError('speak failed');
      }
      if(mounted)setState(()=>heard=true);
    }catch(_){if(mounted)setState(()=>status='الصوت غير متاح الآن. يمكنك العودة إلى الدرس أو إعادة المحاولة.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> choose(String choice)async{
    if(!heard||busy||answer!=null)return;
    setState((){busy=true;status='';});
    try{
      await saveAcademyAnswer(widget.l,'listen',widget.unit.id,choice==item.ar);
      if(mounted)setState(()=>answer=choice);
    }catch(_){if(mounted)setState(()=>status='تعذّر حفظ الإجابة. حاول مرة أخرى.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),
    child:Builder(builder:(context)=>Scaffold(appBar:AppBar(title:const Text('استمع وافهم')),
      body:GlassBackdrop(child:ListView(padding:const EdgeInsets.all(16),children:[
        LinaCoach(title:widget.unit.title,message:'استمع للجملة دون قراءة النص، ثم اختر ما فهمته.',mood:'welcome'),
        const SizedBox(height:12),
        FutureBuilder<HumanVoiceBank>(future:bank,builder:(context,snapshot){
          final clip=snapshot.data?.match(item.de);
          final ready=snapshot.connectionState==ConnectionState.done||widget.playOverride!=null;
          return GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            caption(clip==null?'صوت الجهاز الألماني عند توفره':'تسجيل بشري · ${clip.session}'),
            const SizedBox(height:12),
            PrismAction(label:'استمع إلى الجملة',onTap:busy||!ready?null:()=>play(clip),icon:Icons.headphones_rounded),
            if(status.isNotEmpty)Text(status),
          ]));
        }),
        const SizedBox(height:12),
        for(final choice in item.choices)Padding(padding:const EdgeInsets.only(bottom:8),child:OutlinedButton(
          onPressed:!heard||busy||answer!=null?null:()=>choose(choice),
          child:Text(choice))),
        if(answer!=null)GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          heading(answer==item.ar?'أحسنت!':'استمع مرة أخرى'),
          german(item.de),Text(item.ar),Text(item.reason),
          TextButton(onPressed:()=>setState((){answer=null;heard=false;}),child:const Text('أعد المحاولة')),
        ])),
        const SizedBox(height:10),caption('تدريب فهم اختياري؛ تُحفظ آخر إجابة في لوحة الأكاديمية ولا تتغير نتيجة الدرس.'),
      ])))));
}
