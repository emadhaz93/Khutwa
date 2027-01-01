part of 'main.dart';

const goalLabels = ['درس واحد','درسان','ثلاثة دروس'];
const bandNames = ['مبتدئ','أساسي','متوسط','فوق المتوسط','متقدّم','إتقان'];
const bandHints = [
  'سأبدأ من التحية والتعريف بنفسي.',
  'أفهم عبارات قصيرة عن يومي واحتياجاتي.',
  'أستطيع وصف تجربة والتحدّث عن خططي.',
  'أناقش فكرة وأشرح وجهة نظري.',
  'أستخدم الألمانية بطلاقة في الدراسة والعمل.',
  'أفهم التفاصيل الدقيقة وأعبّر عنها بسهولة.',
];

class SetupPage extends StatefulWidget {
  const SetupPage({super.key,required this.l,this.onDone,this.onBack});
  final Learning l;
  final VoidCallback? onDone,onBack;
  @override
  State<SetupPage> createState()=>_SetupPageState();
}

class _SetupPageState extends State<SetupPage> {
  late final name=TextEditingController(text:widget.l.name);
  late String level=widget.l.level;
  late int goal=widget.l.goal;
  bool busy=false;
  bool get editing => widget.onDone==null;
  @override
  void dispose(){name.dispose();super.dispose();}

  Future<void> done() async {
    if(busy) return;
    FocusScope.of(context).unfocus();
    final l=widget.l;
    final old=(l.name,l.level,l.goal,l.started,l.dailyMinutes);
    setState(()=>busy=true);
    l.name=name.text.trim();l.level=level;if(l.goal!=goal)l.dailyMinutes=[5,10,15][goal-1];l.goal=goal;l.started=true;
    try {
      await l.save();
    } catch(_) {
      l.name=old.$1;l.level=old.$2;l.goal=old.$3;l.started=old.$4;l.dailyMinutes=old.$5;
      if(mounted) {
        setState(()=>busy=false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content:Text('تعذّر حفظ إعداداتك. حاول مجددًا.')));
      }
      return;
    }
    if(!mounted) return;
    if(editing) {Navigator.pop(context,true);} else {widget.onDone!();}
  }

  Widget choice(String text,bool active,VoidCallback tap,{String? detail}) {
    final scheme=Theme.of(context).colorScheme;
    final foreground=active?scheme.onSecondaryContainer:scheme.onSurface;
    return Semantics(button:true,selected:active,child:Material(
      color:active?scheme.secondaryContainer:scheme.surfaceContainer,
      shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(15),
        side:BorderSide(color:active?scheme.primary:scheme.outlineVariant,width:active?1.8:1)),
      child:InkWell(borderRadius:BorderRadius.circular(15),onTap:busy?null:tap,
        child:ConstrainedBox(constraints:BoxConstraints(minHeight:detail==null?50:66),
          child:Stack(alignment:Alignment.center,children:[
            Padding(padding:const EdgeInsets.symmetric(vertical:9,horizontal:3),
              child:Column(mainAxisSize:MainAxisSize.min,children:[
                Text(text,textAlign:TextAlign.center,
                  textDirection:detail==null?TextDirection.rtl:TextDirection.ltr,
                  style:TextStyle(fontFamily:detail==null?'NotoSansArabic':'NotoSans',
                    height:1.35,fontSize:detail==null?14:18,
                    color:foreground,fontWeight:FontWeight.w700)),
                if(detail!=null) Text(detail,textAlign:TextAlign.center,
                  style:TextStyle(fontSize:11.5,color:active?foreground:scheme.onSurfaceVariant,height:1.5)),
              ])),
            if(active&&detail!=null)PositionedDirectional(top:6,end:6,
              child:Icon(Icons.check_circle_rounded,color:foreground,size:14)),
          ])))));
  }

  Widget options(int start, {bool goals=false}) {
    return IntrinsicHeight(child:Row(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      for (int i=start;i<start+3;i++) ...[
        if(i!=start) const SizedBox(width:8),
        Expanded(child:goals
          ?choice(goalLabels[i],goal==i+1,()=>setState(()=>goal=i+1))
          :choice(Learning.levels[i],level==Learning.levels[i],
            ()=>setState(()=>level=Learning.levels[i]),detail:bandNames[i])),
      ],
    ]));
  }

  @override
  Widget build(BuildContext context) {
    final page=Scaffold(
      body: SafeArea(bottom:false,child:Center(child:ConstrainedBox(
        constraints:const BoxConstraints(maxWidth:560),
        child:ListView(padding:const EdgeInsets.fromLTRB(20,8,20,18),
          keyboardDismissBehavior:ScrollViewKeyboardDismissBehavior.onDrag,children:[
            Row(children:[
              BackButton(onPressed:busy?(){}:editing?()=>Navigator.pop(context):widget.onBack),
              const Spacer(),brandLogo(size:38),
            ]),
            const SizedBox(height:8),
            Text(editing?'إعدادات ملفي':'لنبدأ رحلتك',style:Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height:4),
            Text('يمكنك تغيير المستوى والهدف من ملفك في أي وقت.',
              style:TextStyle(fontSize:13.5,color:auroraMuted(context),height:1.6)),
            const SizedBox(height:20),
            TextField(controller:name,maxLength:30,enabled:!busy,
              textInputAction:TextInputAction.done,autofillHints:const [AutofillHints.givenName],
              decoration:InputDecoration(labelText:'الاسم (اختياري)',hintText:'كيف نناديك؟',counterText:'',
                prefixIcon:Icon(Icons.person_outline_rounded,color:auroraAccent(context)),
                filled:true,fillColor:Theme.of(context).colorScheme.surfaceContainerHigh,
                border:OutlineInputBorder(borderRadius:BorderRadius.circular(15)),
                enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(15),
                  borderSide:BorderSide(color:Theme.of(context).colorScheme.outlineVariant)))),
            const SizedBox(height:21),
            heading('اختر مستواك'),const SizedBox(height:11),
            options(0),const SizedBox(height:9),options(3),
            const SizedBox(height:12),
            Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Icon(Icons.lightbulb_outline_rounded,size:19,color:auroraAccent(context)),const SizedBox(width:6),
              Expanded(child:Text(bandHints[Learning.levels.indexOf(level)],
                style:TextStyle(fontSize:13.5,height:1.5,color:auroraMuted(context)))),
            ]),
            const SizedBox(height:21),
            heading('هدفك اليومي'),const SizedBox(height:11),options(0,goals:true),
          ])))),
      bottomNavigationBar:SafeArea(top:false,child:Align(alignment:Alignment.bottomCenter,
        heightFactor:1,child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:560),
          child:Padding(padding:const EdgeInsets.fromLTRB(20,8,20,16),
            child:fullButton(editing?'حفظ التغييرات':'ابدأ رحلتي',busy?null:done,
              icon:editing?Icons.check:Icons.arrow_forward_rounded))))),
    );
    return PopScope<Object?>(canPop:editing&&!busy,onPopInvokedWithResult:(popped,_) {
      if(!popped&&!busy&&!editing)widget.onBack?.call();
    },child:page);
  }
}
