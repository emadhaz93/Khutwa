part of 'main.dart';

class FirstConversationTurn{
  const FirstConversationTurn(this.question,this.meaning,this.goal,this.hint,this.options,this.answer,this.explanation);
  final String question,meaning,goal,hint,answer,explanation;
  final List<String> options;
}
class FirstConversationScene{
  const FirstConversationScene(this.unit,this.title,this.situation,this.partner,this.turns);
  final String unit,title,situation,partner;
  final List<FirstConversationTurn> turns;
}
const firstConversationScenes=[
  FirstConversationScene('cafe','في مقهى ألماني','أنت في مقهى في برلين. اطلب قهوة من دون حليب، ثم ادفع الحساب.','موظف المقهى',[
    FirstConversationTurn('Guten Tag! Was möchten Sie?','مرحبًا! ماذا ترغب؟','اطلب قهوة بأدب.','Ich möchte = أودّ، Kaffee = قهوة، bitte = من فضلك.', ['Ich möchte einen Kaffee, bitte.','Ich bin Kaffee.','Ich möchte einen Tee, bitte.'],'Ich möchte einen Kaffee, bitte.','رائع! einen Kaffee لأن Kaffee اسم مذكر في المفعول به.'),
    FirstConversationTurn('Mit Milch oder ohne Milch?','مع الحليب أم من دونه؟','اطلبها من دون حليب.','mit = مع، ohne = دون.', ['Mit Milch, bitte.','Ohne Milch, bitte.','Mit Zucker, bitte.'],'Ohne Milch, bitte.','ohne Milch تعني دون حليب. يمكنك الرد بجملة قصيرة دون تكرار الطلب.'),
    FirstConversationTurn('Möchten Sie noch etwas?','هل تريد شيئًا آخر؟','لا، شكرًا. اطلب الحساب.','Nein = لا، danke = شكرًا، die Rechnung = الحساب.', ['Ja, einen Tee, bitte.','Wo ist der Bahnhof?','Nein, danke. Die Rechnung, bitte.'],'Nein, danke. Die Rechnung, bitte.','طلبت الحساب بأدب. تستطيع استخدام Die Rechnung, bitte في أي مطعم.'),
  ]),
  FirstConversationScene('station','في محطة القطار','تحتاج تذكرة إلى هامبورغ ذهابًا فقط، ثم تريد معرفة المسار.','موظف التذاكر',[
    FirstConversationTurn('Guten Morgen! Wohin möchten Sie fahren?','صباح الخير! إلى أين تريد السفر؟','اطلب تذكرة إلى هامبورغ.','Eine Fahrkarte = تذكرة، nach = إلى مدينة.', ['Eine Fahrkarte nach Hamburg, bitte.','Eine Fahrkarte aus Hamburg, bitte.','Ein Wasser, bitte.'],'Eine Fahrkarte nach Hamburg, bitte.','nach Hamburg تحدد وجهة الرحلة.'),
    FirstConversationTurn('Einfach oder hin und zurück?','ذهاب فقط أم ذهاب وإياب؟','اطلب ذهابًا فقط.','einfach = ذهاب فقط، hin und zurück = ذهاب وإياب.', ['Hin und zurück, bitte.','Einfach, bitte.','Mit Milch, bitte.'],'Einfach, bitte.','في سياق التذاكر einfach تعني رحلة ذهاب فقط.'),
    FirstConversationTurn('Hier ist Ihre Fahrkarte.','هذه تذكرتك.','اشكر الموظف واسأل عن المسار.','Von welchem Gleis? = من أي مسار؟',['Wie heißt du?','Wo ist die Apotheke?','Danke! Von welchem Gleis fährt der Zug?'],'Danke! Von welchem Gleis fährt der Zug?','Gleis هو المسار. سؤال مناسب لمعرفة مسار انطلاق القطار.'),
  ]),
  FirstConversationScene('introduce','أول لقاء','تعرّفت إلى زميل جديد في دورة اللغة. قدّم نفسك وتبادل التحية.','زميلك في الدورة',[
    FirstConversationTurn('Hallo! Ich heiße Paul. Wie heißt du?','مرحبًا! اسمي باول. ما اسمك؟','تخيّل أن اسمك سامر. عرّف بنفسك.','Ich heiße = اسمي.', ['Hallo! Ich heiße Samer.','Ich heißt Samer.','Wie heißt Paul?'],'Hallo! Ich heiße Samer.','مع ich نستخدم heiße، وليس heißt.'),
    FirstConversationTurn('Woher kommst du?','من أين أنت؟','قل إنك من الأردن.','Ich komme aus = أنا من، Jordanien = الأردن.', ['Ich wohne in Berlin.','Ich komme aus Jordanien.','Ich komme nach Jordanien.'],'Ich komme aus Jordanien.','aus تستخدم للأصل، وnach للوجهة.'),
    FirstConversationTurn('Schön, dich kennenzulernen!','سعيد بالتعرف إليك!','بادله التحية.','Freut mich auch = وأنا سعيد أيضًا.', ['Gute Nacht!','Nein, danke.','Freut mich auch!'],'Freut mich auch!','رد طبيعي ومختصر في لقاء غير رسمي.'),
  ]),
];

class LinaFirstExperience extends StatefulWidget{
  const LinaFirstExperience({super.key,required this.l});
  final Learning l;
  @override State<LinaFirstExperience> createState()=>_LinaFirstExperienceState();
}
class _LinaFirstExperienceState extends State<LinaFirstExperience>{
  FirstConversationScene? scene;
  int at=0,errors=0;
  bool hint=false,correct=false,finished=false;
  String? picked;
  FirstConversationTurn get turn=>scene!.turns[at];
  void choose(String value){
    if(correct)return;
    setState((){picked=value;correct=value==turn.answer;if(!correct)errors++;});
  }
  void advance(){
    if(!correct)return;
    setState((){if(at+1==scene!.turns.length){finished=true;return;}at++;hint=false;correct=false;picked=null;});
  }
  void restart()=>setState((){scene=null;at=0;errors=0;hint=false;correct=false;finished=false;picked=null;});
  Widget speech(String label,String de,{String? ar,bool reply=false})=>GlassPanel(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    Row(children:[Expanded(child:caption(label)),IconButton(tooltip:'استمع بصوت الجهاز',onPressed:()=>speak(context,de),icon:const Icon(Icons.volume_up_outlined))]),
    german(de,size:reply?17:21),if(ar!=null)Text(ar),
  ]));
  @override Widget build(BuildContext context){
    final active=scene;
    return Scaffold(appBar:AppBar(title:const Text('أول محادثة مع لينا')),
      body:GlassBackdrop(child:SafeArea(bottom:false,child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:540),
        child:ListView(key:ValueKey('$active-$at-$finished'),padding:const EdgeInsets.all(16),children:[
          if(active==null)...[
            LinaCoach(title:'تعلّم قبل التسجيل',message:'اختر موقفًا حقيقيًا. سأساعدك على الرد بالألمانية، خطوة بخطوة، حتى لو كنت تبدأ من الصفر.',mood:'welcome'),
            const SizedBox(height:12),
            for(final item in firstConversationScenes)Padding(padding:const EdgeInsets.only(bottom:12),child:GlassPanel(padding:const EdgeInsets.all(10),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
              if(widget.l.byId(item.unit) case final u?)art(u,height:110),
              const SizedBox(height:8),heading(item.title),Text(item.situation),
              const SizedBox(height:8),PrismAction(label:'ابدأ الموقف',onTap:()=>setState(()=>scene=item),icon:Icons.play_arrow_rounded),
            ]))),
          ]else if(finished)...[
            LinaCoach(title:'أنهيت محادثتك الأولى!',message:'أجبت عن ثلاث رسائل بمساعدة الشرح. هذه الجمل التي استخدمتها، يمكنك سماعها مرة أخرى.',mood:'cheer'),
            const SizedBox(height:12),caption(errors==0?'كل الإجابات صحيحة من أول محاولة.':'صححت $errors محاولة غير صحيحة.'),
            for(final t in active.turns)Padding(padding:const EdgeInsets.only(bottom:8),child:speech('جملة استخدمتها',t.answer,reply:true)),
            const SizedBox(height:8),
            PrismAction(label:'خصص رحلتك التعليمية',onTap:()=>Navigator.pop(context,true),icon:Icons.arrow_forward_rounded),
            TextButton(onPressed:restart,child:const Text('جرّب موقفًا آخر')),
            caption('هذه تجربة تمهيدية مساعدة، وليست اختبارًا لمستواك أو درجة محسوبة في المنهج.'),
          ]else...[
            Row(children:[Expanded(child:progress(at/active.turns.length)),const SizedBox(width:8),PrismRatio(done:at+1,total:active.turns.length)]),
            const SizedBox(height:10),
            if(widget.l.byId(active.unit) case final u?)art(u,height:104),
            const SizedBox(height:8),caption(active.title),
            for(final previous in active.turns.take(at))Padding(padding:const EdgeInsets.only(bottom:6),child:german(previous.answer,size:14)),
            speech(active.partner,turn.question,ar:turn.meaning),
            const SizedBox(height:10),heading(turn.goal),
            if(hint)Padding(padding:const EdgeInsets.only(top:4),child:Text(turn.hint))else
              TextButton.icon(onPressed:()=>setState(()=>hint=true),icon:const Icon(Icons.lightbulb_outline),label:const Text('ساعدني بالرد')),
            for(final option in turn.options)Padding(padding:const EdgeInsets.only(bottom:6),child:OutlinedButton(
              onPressed:correct?null:()=>choose(option),
              style:OutlinedButton.styleFrom(backgroundColor:picked==option?(correct?const Color(0xff216c59):const Color(0xff8b3c50)):null,foregroundColor:picked==option?Colors.white:null,disabledForegroundColor:picked==option?Colors.white:null),
              child:Padding(padding:const EdgeInsets.symmetric(vertical:8),child:Text(option,textDirection:TextDirection.ltr)))),
            if(picked!=null)GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
              heading(correct?'أحسنت!':'جرّب مرة أخرى'),
              Text(correct?turn.explanation:turn.hint),
              if(correct)TextButton.icon(onPressed:()=>speak(context,turn.answer),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع إلى ردك')),
            ])),
          ],
        ]),
      )))),
      bottomNavigationBar:active==null||finished?null:SafeArea(child:Padding(padding:const EdgeInsets.all(12),child:PrismAction(
        label:at+1==active.turns.length?'أنهِ المحادثة':'تابع المحادثة',onTap:correct?advance:null,icon:Icons.arrow_forward_rounded))),
    );
  }
}
