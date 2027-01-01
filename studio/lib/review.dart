part of 'main.dart';

String reviewDate(String value) {
  final now = DateTime.now();
  if (value.compareTo(Learning.date(now))<=0) return 'اليوم';
  if (value == Learning.date(DateTime(now.year,now.month,now.day+1))) return 'غدًا';
  final d = DateTime.parse(value);
  const months = ['يناير','فبراير','مارس','أبريل','مايو','يونيو','يوليو','أغسطس','سبتمبر','أكتوبر','نوفمبر','ديسمبر'];
  return '${d.day} ${months[d.month-1]}';
}

class ReviewHome extends StatelessWidget {
  const ReviewHome({super.key, required this.learning, required this.questions,
    required this.words, required this.notebook, required this.learn, required this.guide,this.linaReview,this.academyReview,this.memory});
  final Learning learning;
  final VoidCallback questions, words, notebook, learn, guide;
  final VoidCallback? linaReview,academyReview,memory;

  @override
  Widget build(BuildContext context) {
    final l = learning;
    final due = l.due().length;
    final cards = l.wordsDue().length;
    final lina=linaDueModules(l).length;
    final total = due + cards+lina;
    final all = l.scheduled;
    final today = Learning.date(DateTime.now());
    final future = <String>[
      for (final r in all) if (r.due.compareTo(today)>0) r.due,
      for (final w in l.allWords) if (l.cardDate(w).compareTo(today)>0) l.cardDate(w),
      for(final m in linaAllModules)if(LinaReviewPlan.read(l,m) case final plan?)if(plan.due.compareTo(today)>0)plan.due,
    ]..sort();
    final next = future.isEmpty ? null : future.first;
    final hasActivity = l.attempted>0 || l.allWords.isNotEmpty || linaAllModules.any((m)=>LinaReviewPlan.read(l,m)!=null||l.prefs.getBool(linaPassedKey(m))==true);
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Text('مراجعة اليوم',style:Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height:10),
      Container(padding:const EdgeInsets.all(18),
        decoration:BoxDecoration(borderRadius:BorderRadius.circular(22),
          gradient:const LinearGradient(colors:[Color(0xff4f326f),Color(0xff35244e)],
            begin:Alignment.topRight,end:Alignment.bottomLeft)),
        child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Row(children:[
            Icon(!hasActivity?Icons.auto_stories_rounded:total==0?Icons.check_circle_outline_rounded:Icons.history_rounded,color:gold,size:31),
            const SizedBox(width:9),
            Expanded(child:Text(total==0?(hasActivity?'أنهيت مراجعة اليوم':'مراجعتك تبدأ بدرس'):
                'جاهز للمراجعة',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:20,color:Colors.white))),
          ]),
          const SizedBox(height:13),
          if(total>0)
            Row(children:[
              Expanded(child:metric(due,'أسئلة سابقة')),
              const SizedBox(height:38, child:VerticalDivider(color:Colors.white30)),
              Expanded(child:metric(cards,'بطاقات')),
              if(lina>0)...[const SizedBox(height:38,child:VerticalDivider(color:Colors.white30)),Expanded(child:metric(lina,'وحدات لينا'))],
            ])
          else Text(next == null?'عندما تخطئ في سؤال أو تحفظ عبارة، ستجدها هنا.':
              'تعود البطاقات والأسئلة في مواعيدها. يمكنك الآن متابعة تعلّمك.',
              style:const TextStyle(fontSize:14,height:1.6,color:Colors.white)),
          const SizedBox(height:18),
          FilledButton.icon(style:FilledButton.styleFrom(backgroundColor:const Color(0xffef94bc),foregroundColor:const Color(0xff332033)),
            onPressed:due>0?questions:cards>0?words:lina>0?(linaReview??learn):learn,icon:const Icon(Icons.play_arrow_rounded),
            label:Text(due>0?'ابدأ المراجعة':cards>0?'راجع البطاقات':lina>0?'راجع منهج لينا':hasActivity?'تابع تعلّمك':'ابدأ الدرس الأول')),
        ])),
      const SizedBox(height:16),
      tile(Icons.menu_book_rounded,'دفتر أخطائي',
        all.isEmpty?'هنا تجد السؤال والتصحيح معًا.':'اطّلع على إجابتك والتصحيح وموعد التكرار.',
        all.isEmpty?'':'${all.length}',notebook),
      const SizedBox(height:10),
      if(memory!=null)...[
        tile(Icons.psychology_outlined,'ذاكرة لينا الذكية',
          cards==0?'استرجع كلمات درس اليوم.':'جلسة قصيرة تبدأ بالكلمات المنسية وتنوّع بين المعنى والكتابة.',
          cards==0?'':'${math.min(cards,l.dailyMinutes<=5?5:l.dailyMinutes<=10?10:15)}',memory!),
        const SizedBox(height:10),
      ],
      tile(Icons.style_outlined,'بطاقات الكلمات والعبارات',
        cards==0?'أضف عبارة من دليل الحياة إلى مفضّلتك.':'من دروسك ومحادثاتك وعباراتك المفضلة',
        cards==0?'':'$cards',cards>0?words:guide),
      if(lina>0&&linaReview!=null)...[const SizedBox(height:10),tile(Icons.auto_stories_outlined,'مراجعة منهج لينا','استرجع ما تعلمته في وحدات لينا الأصلية.','$lina',linaReview!)],
      const SizedBox(height:10),
      if(academyReview!=null)...[
        tile(Icons.psychology_outlined,'مراجعة الأكاديمية',
          academyWeaknesses(l).isEmpty?'لا توجد أخطاء مسجلة في التدريبات الإضافية.':'أعد تدريب نقاط ضعفك من المعلم والاستماع والصور والاختبارات.',
          '${academyWeaknesses(l).length}',academyReview!),
        const SizedBox(height:10),
      ],
      LinaMemoryOverview(learning:l),
      const SizedBox(height:10),
      GlassPanel(padding:EdgeInsets.zero,child:ExpansionTile(
        shape:const Border(),collapsedShape:const Border(),
        leading:const Icon(Icons.calendar_month_outlined),
        title:Text(next==null?'جدول المراجعة':'المراجعة التالية ${reviewDate(next)}'),
        subtitle:caption('$total مستحق الآن · ${future.length} مجدول لاحقًا'),
        childrenPadding:const EdgeInsets.fromLTRB(16,0,16,16),
        children:[
          for(final day in future.toSet().take(7))
            ListTile(contentPadding:EdgeInsets.zero,dense:true,
              title:Text(reviewDate(day)),trailing:badge('${future.where((d)=>d==day).length}')),
          if(future.toSet().length>7)caption('نعرض أول 7 مواعيد قادمة.'),
          caption('تتباعد المراجعات مع كل إجابة صحيحة. ستظهر هنا مواعيد الأسئلة والبطاقات ووحدات لينا.'),
        ],
      )),
    ]);
  }

  Widget metric(int n,String title)=>Column(children:[
    Text('$n',style:const TextStyle(fontSize:29,color:Colors.white,fontWeight:FontWeight.w800,height:1.4)),
    Text(title,style:const TextStyle(fontSize:13,color:Colors.white)),
  ]);

  Widget tile(IconData icon,String name,String text,String count,VoidCallback tap)=>
    Builder(builder:(context)=>Material(color:auroraNight(context)?const Color(0xff2a2341):Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(18),
      side:BorderSide(color:Theme.of(context).colorScheme.outlineVariant)),child:InkWell(onTap:tap,borderRadius:BorderRadius.circular(18),
        child:Padding(padding:const EdgeInsets.symmetric(horizontal:12,vertical:15),child:Row(children:[
          CircleAvatar(radius:21,backgroundColor:mint,child:Icon(icon,color:teal,size:23)),
          const SizedBox(width:10),
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(name,style:TextStyle(fontSize:16,fontWeight:FontWeight.w800,color:auroraInk(context))),
            const SizedBox(height:3),caption(text),
          ])),
          const SizedBox(width:6),if(count.isNotEmpty)badge(count),const Icon(Icons.chevron_left,color:teal,size:19),
        ])))));
}

class ErrorNotebook extends StatefulWidget {
  const ErrorNotebook({super.key,required this.l});
  final Learning l;
  @override State<ErrorNotebook> createState()=>_ErrorNotebookState();
}

class _ErrorNotebookState extends State<ErrorNotebook> {
  int filter=0;
  String query='';
  Learning get l=>widget.l;

  Future<void> retry(DueItem row) async {
    final ref = QuestionRef(l.byId(row.unit)!,row.index);
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>ExercisePage(l:l,items:[ref])));
    if (mounted) setState((){});
  }

  @override
  Widget build(BuildContext context) {
    final today=Learning.date(DateTime.now());
    final all=l.scheduled;
    final results=all.where((r) {
      final due = r.due.compareTo(today)<=0;
      if ((filter==1 && !due)||(filter==2 && due)) return false;
      final unit=l.byId(r.unit)!;
      final ex=unit.steps[r.index];
      return [unit.title, unit.level, ex.question,ex.answer,ex.german??'',l.lastWrong[r.key]??'']
          .join(' ').toLowerCase().contains(query);
    }).toList();
    return Scaffold(appBar:AppBar(title:const Text('دفتر أخطائي')),
      body:SafeArea(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:600),
        child:ListView.builder(padding:const EdgeInsets.fromLTRB(16,4,16,24),
          itemCount:results.length+1,
          itemBuilder:(context,i) {
            if(i==0) return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
              if(all.isNotEmpty)...[
                TextField(onChanged:(s)=>setState(()=>query=s.trim().toLowerCase()),
                  decoration:InputDecoration(hintText:'ابحث بالعربية أو الألمانية',prefixIcon:const Icon(Icons.search),
                  filled:true,fillColor:Theme.of(context).colorScheme.surfaceContainerHigh,border:OutlineInputBorder(borderRadius:BorderRadius.circular(16)))),
                const SizedBox(height:8),
                Wrap(spacing:7,children:[
                  for(final f in const [(0,'الكل'),(1,'اليوم'),(2,'لاحقًا')])
                    ChoiceChip(label:Text(f.$2),selected:filter==f.$1,onSelected:(_)=>setState(()=>filter=f.$1)),
                ]),
                const SizedBox(height:12),
              ],
              if(results.isEmpty) panel(Column(children:[
                Icon(Icons.menu_book_rounded,color:auroraAccent(context),size:45),const SizedBox(height:14),
                heading(all.isEmpty?'دفترك فارغ':'لا توجد أسئلة مطابقة'),
                const SizedBox(height:8),
                caption(all.isEmpty?'عند الإجابة بشكل غير صحيح، يظهر السؤال هنا مع الشرح.':'جرّب تغيير البحث أو موعد المراجعة.'),
              ])),
            ]);
            final row=results[i-1];
            final unit=l.byId(row.unit)!;
            final e=unit.steps[row.index];
            final wrong=l.lastWrong[row.key];
            final due=row.due.compareTo(today)<=0;
            return Padding(key:ValueKey(row.key),padding:const EdgeInsets.only(bottom:14),
              child:panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
                Row(children:[badge(unit.level),const SizedBox(width:7),Expanded(child:caption(unit.title)),
                  Text(reviewDate(row.due),style:TextStyle(color:auroraAccent(context),fontWeight:FontWeight.w700,fontSize:13))]),
                const SizedBox(height:14),heading(e.question),
                if(e.german!=null)Row(children:[
                  Expanded(child:german(e.solution??e.german!,size:17)),
                  IconButton(tooltip:'استمع',onPressed:()=>speak(context,e.solution??e.german!),icon:Icon(Icons.volume_up_rounded,color:auroraAccent(context))),
                ]),
                const SizedBox(height:10),
                if(wrong!=null)answer('آخر إجابة خاطئة',wrong,const Color(0xff98451f),const Color(0xfffff1e8)),
                answer('الإجابة الصحيحة',e.answer,teal,mint),
                if(e.usage!=null)usageExample(context,e.usage!),
                const SizedBox(height:6),Text(e.why,style:const TextStyle(fontSize:14,height:1.6)),
                if(due)...[
                  const SizedBox(height:15),
                  fullButton('أعد المحاولة',()=>retry(row),icon:Icons.refresh_rounded),
                ]else ...[
                  const Divider(height:24),
                  Row(children:[Icon(Icons.event_available_outlined,color:auroraAccent(context),size:20),const SizedBox(width:8),
                    Expanded(child:caption('المراجعة التالية ${reviewDate(row.due)}'))]),
                ],
              ])));
          })))));
  }

  Widget answer(String label,String value,Color color,Color bg) {
    final latin=RegExp(r'^[^a-zA-Zء-ي]*[a-zA-ZÄÖÜäöüß]').hasMatch(value);
    return Padding(padding:const EdgeInsets.only(bottom:8),child:DecoratedBox(
      decoration:BoxDecoration(color:bg,borderRadius:BorderRadius.circular(13)),
      child:Padding(padding:const EdgeInsets.symmetric(horizontal:12,vertical:9),
        child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Text(label,style:TextStyle(color:color,fontWeight:FontWeight.w600,fontSize:12)),
          Text(value,textDirection:latin?TextDirection.ltr:TextDirection.rtl,
            style:TextStyle(color:ink,fontFamily:latin?'NotoSans':'NotoSansArabic',fontSize:16,fontWeight:FontWeight.w700)),
        ]))));
  }
}

/// A compact, optional view of the real vocabulary review queue.
class LinaMemoryOverview extends StatelessWidget{
  const LinaMemoryOverview({super.key,required this.learning});
  final Learning learning;
  @override Widget build(BuildContext context){
    final counts=learning.memoryOverview();
    final total=counts.fresh+counts.missed+counts.due+counts.later;
    final scheme=Theme.of(context).colorScheme;
    Widget entry(String label,int count,IconData icon)=>ListTile(
      dense:true,contentPadding:EdgeInsets.zero,leading:Icon(icon,color:scheme.onSurfaceVariant),
      title:Text(label),trailing:Text('$count',style:TextStyle(color:scheme.onSurface,fontWeight:FontWeight.w700)));
    return GlassPanel(padding:EdgeInsets.zero,child:ExpansionTile(
      key:const PageStorageKey('lina-memory-overview'),
      shape:const Border(),collapsedShape:const Border(),
      leading:Icon(Icons.account_tree_outlined,color:auroraAccent(context)),
      title:const Text('خريطة ذاكرتي',style:TextStyle(fontWeight:FontWeight.w700)),
      subtitle:caption(total==0?'تبدأ مع أول كلماتك':'$total بطاقة · ${counts.fresh+counts.missed+counts.due} للمراجعة الآن'),
      childrenPadding:const EdgeInsets.fromLTRB(16,0,16,12),
      children:[
        entry('كلمات جديدة',counts.fresh,Icons.auto_awesome_outlined),
        entry('كلمات تحتاج إعادة المحاولة',counts.missed,Icons.refresh),
        entry('حان موعد مراجعتها',counts.due,Icons.event_available_outlined),
        entry('مراجعة مجدولة لاحقًا',counts.later,Icons.calendar_today_outlined),
        caption('هذه حالة مواعيد البطاقات، وليست نسبة إتقان اللغة.'),
      ],
    ));
  }
}
