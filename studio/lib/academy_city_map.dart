part of 'main.dart';

typedef CityActivity=(String,String,IconData,Color,Widget);
List<CityActivity> linaCityActivities(Learning l)=><CityActivity>[
        ('Lina Time Machine','غيّر خط الزمن بالجمل الألمانية وأصلح أحداث القصة',Icons.history_rounded,const Color(0xffb5b2f4),AcademyTimeHub(l:l)),
        ('Lina Passport','جواز إنجازاتك الحقيقي من الدروس والألعاب',Icons.badge_outlined,const Color(0xfff5d486),AcademyPassport(l:l)),
        ('عِش في ألمانيا','مهمات واقعية متعددة الخطوات مع وثائق ورسائل ألمانية',Icons.map_outlined,const Color(0xffa8c8fb),AcademyLifeHub(l:l,detective:false)),
        ('المحقق الألماني','اقرأ الأدلة واستنتج الحل دون تخمين',Icons.search_rounded,const Color(0xfff5d486),AcademyLifeHub(l:l,detective:true)),
        ('توصيات لينا','تدريب شخصي مبني على أخطائك المسجلة',Icons.auto_awesome_outlined,const Color(0xffb5b2f4),AcademyLifeCoach(l:l)),
        ('Lina Home','زيّن منزلك بعملات الإنجاز المكتسبة من الدراسة',Icons.home_outlined,const Color(0xffa9d9b4),AcademyLinaHome(l:l)),
        ('Lina Championship','بطولة أسبوعية شخصية · عشرة أسئلة وكأس إنجاز',Icons.emoji_events_outlined,const Color(0xfff5d486),AcademyWeeklyCup(l:l)),
        ('Lina TV','قصص ألمانية تفاعلية تتغير أحداثها باختياراتك',Icons.movie_outlined,const Color(0xffe6b1d8),AcademyInteractiveStories(l:l)),
        ('Lina Grammar Doctor','صحّح الجمل الألمانية واكتشف القاعدة',Icons.healing_outlined,const Color(0xffa9d9b4),AcademyGrammarDoctor(l:l)),
        ('Lina Diary','دفتر يوميات خاص للتعبير بالألمانية',Icons.book_outlined,const Color(0xffe6b1d8),AcademyDiary(l:l)),
        ('Lina Radio','حلقات قصيرة حسب المستوى وتسجيلات بشرية مع النص والفهم',Icons.radio_outlined,const Color(0xffa8c8fb),AcademyRadioHub(l:l)),
        ('Lina Driving','مصطلحات المركبات واللافتات والمواقف اللغوية',Icons.directions_car_outlined,const Color(0xfff5d486),AcademyDrivingHub(l:l)),
        ('Lina Career','تدريبات مهنية ولغة العمل في 10 مسارات',Icons.work_outline,const Color(0xffa9d9b4),AcademyModuleHub(l:l,exam:false)),
        ('Lina Crossword','كلمات ألمانية متقاطعة · تلميحات عربية وكتابة في الشبكة',Icons.grid_on,const Color(0xffb5b2f4),AcademyCrosswordHub(l:l)),
        ('Lina Escape Room','افتح الأبواب بحل ألغاز ألمانية متسلسلة',Icons.lock_open_rounded,const Color(0xfff5d486),AcademyEscapeHub(l:l)),
        ('Lina Writer','تدرّب على كتابة المراسلات ثم قارن بالنموذج',Icons.mail_outline,const Color(0xffa9d9b4),AcademyWriterHub(l:l)),
        ('Lina Typing','اكتب الكلمات والجمل بلوحة المفاتيح · نسخ وإكمال واسترجاع',Icons.keyboard_outlined,const Color(0xffa8c8fb),AcademyTypingHub(l:l)),
        ('Lina Brain','بطاقات مقلوبة لتقوية استرجاع مواقع الكلمات ومعانيها',Icons.grid_view_rounded,const Color(0xffb5b2f4),AcademyBrainGame(l:l)),
        ('Lina Battle','منافسة لاعبين على نفس الهاتف · دون حسابات أو إنترنت',Icons.emoji_events_outlined,const Color(0xfff5d486),AcademyLocalBattle(l:l)),
        ('سباق الذاكرة','اختبر سرعتك دون عدّ تنازلي، وحاول تحسين رقمك الشخصي',Icons.speed_rounded,const Color(0xfff5d486),AcademyMemoryGame(l:l,initialTimed:true)),
        ('حديقة الذاكرة','احفظ 6 كلمات من مستواك ثم استرجع معانيها',Icons.psychology_outlined,const Color(0xffb5b2f4),AcademyMemoryGame(l:l)),
        ('مختبر الاسترجاع','استرجع الكلمة الألمانية كتابةً من معناها',Icons.edit_note_rounded,const Color(0xfff5d486),AcademyRecallGame(l:l)),
        ('برج الجمل','كوّن جملًا صحيحة من A1 إلى C2',Icons.extension_outlined,const Color(0xff8ddbd7),AcademyGamesHub(l:l)),
        ('سوق المفردات','طابق الكلمات وترجمها',Icons.storefront_outlined,const Color(0xfff3b686),AcademyMatchHub(l:l)),
        ('معرض الصور','تعرّف على الأشياء وأدوات التعريف',Icons.image_outlined,const Color(0xffe6b1d8),AcademyPicturePage(l:l,practice:true)),
        ('ساحة المغامرات','تحديات المحادثة في مدينة لينا',Icons.location_city_rounded,const Color(0xffa8c8fb),WorldPage(l:l)),
        ('تحدّي اليوم','خمسة أسئلة من المنهج',Icons.bolt_outlined,const Color(0xfff5d486),DailyHub(l:l)),
        ('منارة التركيز','إشعار يومي اختياري بسؤال قصير',Icons.notifications_none,const Color(0xffa9d9b4),const AcademyFocusSettings()),
        ('الحفظ السريع · 3D','شاهد الكرة وتذكّر حرف الجر',Icons.view_in_ar_rounded,const Color(0xffb5b2f4),SpatialRecall(l:l)),
      ];

class LinaDistrict{
  const LinaDistrict(this.id,this.name,this.german,this.color,this.icon,this.column,this.row,this.activities);
  final String id,name,german;
  final Color color;
  final IconData icon;
  final int column,row;
  final List<int> activities;
  Offset get building=>Offset(column==0?90.0:270.0,(64+row*128).toDouble());
  Offset get door=>Offset(building.dx,(115+row*128).toDouble());
}
const linaDistricts=[
  LinaDistrict('home','المنزل','Zuhause',Color(0xfff0bd78),Icons.home_rounded,0,0,[5,1,9]),
  LinaDistrict('school','الأكاديمية','Akademie',Color(0xff7c9fdf),Icons.school_rounded,1,0,[4,15,8,16,21,22]),
  LinaDistrict('adventure','المغامرات','Abenteuer',Color(0xffad97dc),Icons.explore_rounded,0,1,[0,2,3,14,25]),
  LinaDistrict('arcade','الألعاب','Spielpark',Color(0xffe397b4),Icons.sports_esports_rounded,1,1,[28,6,13,17,18,19,20,23,24]),
  LinaDistrict('media','الإعلام','Medien',Color(0xff89bfc7),Icons.radio_rounded,0,2,[7,10]),
  LinaDistrict('work','الحياة والعمل','Beruf',Color(0xff86be9d),Icons.work_rounded,1,2,[11,12,26,27]),
];
class CityDelivery{
  const CityDelivery(this.district,this.clue,this.translation,this.reply);
  final String district,clue,translation,reply;
}
const linaCityDeliveries=[
  CityDelivery('home','Hole den Brief zu Hause ab.','استلم الرسالة من المنزل.','Hier ist dein Brief!'),
  CityDelivery('school','Bring den Brief zur Akademie.','خذ الرسالة إلى الأكاديمية.','Danke! Hier ist der nächste Hinweis.'),
  CityDelivery('media','Gehe zum Radio und frage nach der Nachricht.','اذهب إلى الراديو واسأل عن الرسالة.','Die Nachricht ist angekommen.'),
  CityDelivery('work','Besuche das Büro im Berufsviertel.','زر المكتب في حي العمل.','Das Dokument ist bereit.'),
  CityDelivery('arcade','Gehe zum Spielpark und hole den Schlüssel.','اذهب إلى مدينة الألعاب واستلم المفتاح.','Du hast den Schlüssel gefunden!'),
  CityDelivery('adventure','Bringe den Schlüssel zum Abenteuerhaus.','خذ المفتاح إلى بيت المغامرات.','Gut gemacht! Deine Reise ist beendet.'),
];
const linaDeliveryKey='studio.lina.city.delivery.v1';
int linaDeliveryAt(Learning l)=>(l.prefs.getInt(linaDeliveryKey)??0).clamp(0,linaCityDeliveries.length).toInt();
Future<bool> linaDeliver(Learning l,int at,String district)async{
  if(at<0||at>=linaCityDeliveries.length||at!=linaDeliveryAt(l))return false;
  if(linaCityDeliveries[at].district!=district)return false;
  if(!await l.prefs.setInt(linaDeliveryKey,at+1))throw StateError('Save failed');
  return true;
}
const linaCityOutfits=[Color(0xff7651ae),Color(0xff278d8b),Color(0xffdc8b46),Color(0xff4b70b7),Color(0xffbc5e82),Color(0xff64874f)];
const linaCityOutfitKey='studio.lina.city.outfit.v1';
int linaCityOutfit(Learning l)=>(l.prefs.getInt(linaCityOutfitKey)??0).clamp(0,linaCityOutfits.length-1).toInt();
const linaCityNightKey='studio.lina.city.night.v1';
Offset linaCityWalk(Offset from,Offset to,double fraction){
  final points=[from,Offset(180,from.dy),Offset(180,to.dy),to];
  final lengths=List.generate(3,(i)=>(points[i+1]-points[i]).distance);
  final total=lengths.fold<double>(0,(a,b)=>a+b);
  if(total==0)return to;
  double remaining=total*fraction.clamp(0.0,1.0).toDouble();
  for(int i=0;i<lengths.length;i++){
    if(lengths[i]>0&&remaining<=lengths[i])return Offset.lerp(points[i],points[i+1],remaining/lengths[i])!;
    remaining-=lengths[i];
  }
  return to;
}

class AcademyGameCity extends StatefulWidget{
  const AcademyGameCity({super.key,required this.l});
  final Learning l;
  @override State<AcademyGameCity> createState()=>_AcademyGameCityState();
}
class _AcademyGameCityState extends State<AcademyGameCity>{
  static const initial=Offset(180,243);
  Offset from=initial,to=initial;
  LinaDistrict? district;
  int journey=0;
  Timer? arrivalTimer;
  @override void dispose(){arrivalTimer?.cancel();super.dispose();}
  bool moving=false,all=false,trailStarted=false,hint=false,saving=false;
  late bool night=widget.l.prefs.getBool(linaCityNightKey)??false;
  late int outfit=linaCityOutfit(widget.l);
  String trailMessage='',settingsError='';
  int get trailAt=>linaDeliveryAt(widget.l);
  bool get trailActive=>trailStarted||trailAt>0;
  Future<void> setNight()async{
    if(saving||moving)return;
    setState(()=>saving=true);
    try{final next=!night;if(!await widget.l.prefs.setBool(linaCityNightKey,next))throw StateError('Save failed');
      if(mounted)setState((){night=next;settingsError='';});}
    catch(_){if(mounted)setState(()=>settingsError='تعذّر حفظ الإعداد.');}
    finally{if(mounted)setState(()=>saving=false);}
  }
  Future<void> customize()async{
    if(saving||moving)return;
    final chosen=await showDialog<int>(context:context,builder:(ctx)=>AlertDialog(
      title:const Text('شخصيتي · Meine Figur'),
      content:Wrap(spacing:10,runSpacing:10,children:[
        for(final e in linaCityOutfits.indexed)Semantics(label:'الزي ${e.$1+1}',selected:outfit==e.$1,button:true,child:InkWell(
          key:ValueKey('city-outfit:${e.$1}'),onTap:()=>Navigator.pop(ctx,e.$1),
          child:Container(width:72,height:88,padding:const EdgeInsets.all(8),
            decoration:BoxDecoration(border:Border.all(color:e.$2,width:outfit==e.$1?3:1),borderRadius:BorderRadius.circular(12)),
            child:Column(children:[SizedBox(width:32,height:38,child:CustomPaint(painter:_CityAvatarPainter(e.$2,0))),Text('${e.$1+1}')]),
          ),
        )),
      ]),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('إلغاء'))],
    ));
    if(chosen==null||!mounted)return;
    setState(()=>saving=true);
    try{if(!await widget.l.prefs.setInt(linaCityOutfitKey,chosen))throw StateError('Save failed');
      if(mounted)setState((){outfit=chosen;settingsError='';});}
    catch(_){if(mounted)setState(()=>settingsError='تعذّر حفظ الشخصية.');}
    finally{if(mounted)setState(()=>saving=false);}
  }
  Future<void> deliver()async{
    final d=district,at=trailAt;
    if(d==null||moving||saving||at>=linaCityDeliveries.length||!trailActive)return;
    setState(()=>saving=true);
    try{
      final ok=await linaDeliver(widget.l,at,d.id);
      if(mounted)setState((){trailMessage=ok?linaCityDeliveries[at].reply:'هذا ليس المكان المطلوب. اقرأ الدليل مرة أخرى.';hint=!ok;});
    }catch(_){if(mounted)setState(()=>trailMessage='تعذّر حفظ الرحلة. حاول مرة أخرى.');}
    finally{if(mounted)setState(()=>saving=false);}
  }
  Future<void> chooseDestination()async{
    if(moving||saving)return;
    final next=await showDialog<LinaDistrict>(context:context,builder:(ctx)=>SimpleDialog(
      title:const Text('وجهات المدينة'),
      children:[
        for(final d in linaDistricts)SimpleDialogOption(
          key:ValueKey('city-destination:${d.id}'),
          onPressed:()=>Navigator.pop(ctx,d),
          child:Row(children:[Icon(d.icon),const SizedBox(width:12),Expanded(child:Text(d.german,textDirection:TextDirection.ltr)),if(district==d)const Icon(Icons.check)]),
        ),
        TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('إلغاء')),
      ],
    ));
    if(next!=null&&mounted)travel(next);
  }
  Widget trailCard(){
    final at=trailAt,done=at==linaCityDeliveries.length;
    final clue=done?null:linaCityDeliveries[at];
    return GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Row(children:[Icon(done?Icons.emoji_events_outlined:Icons.local_post_office_outlined,color:auroraAccent(context)),const SizedBox(width:8),Expanded(child:heading('بريد لينا · Stadtpost')),Text('$at/${linaCityDeliveries.length}')]),
      const SizedBox(height:6),progress(at/linaCityDeliveries.length),
      if(done)...[
        Text('أكملت جولة البريد! حصلت على ختم مستكشف المدينة.'),
        TextButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyPassport(l:widget.l))),child:const Text('افتح جواز الإنجازات')),
      ]else if(!trailActive)...[
        caption('مهمة A1–A2: اقرأ التوجيه بالألمانية، وابحث عن المكان على الخريطة، وسلّم الرسالة أو استلمها.'),
        PrismAction(label:'ابدأ جولة البريد',icon:Icons.explore_outlined,onTap:()=>setState(()=>trailStarted=true)),
      ]else if(clue!=null)...[
        caption('وجهتك التالية · ${at+1}/${linaCityDeliveries.length}'),
        german(clue.clue,size:16),
        if(hint)Text(clue.translation),
        caption('اختر المبنى على الخريطة أو من قائمة الوجهات ثم نفّذ المهمة.'),
        OutlinedButton.icon(
          key:const ValueKey('city-mail-destination'),
          onPressed:moving||saving?null:chooseDestination,
          icon:const Icon(Icons.map_outlined),
          label:const Text('اختر وجهتك'),
        ),
        TextButton.icon(onPressed:()=>speak(context,clue.clue),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع إلى الدليل')),
        TextButton(onPressed:()=>setState(()=>hint=!hint),child:Text(hint?'أخفِ الترجمة':'أحتاج ترجمة')),
        if(district!=null&&!moving)...[
          caption('موقعك الحالي: ${district!.german}'),
          PrismAction(label:'نفّذ المهمة هنا',icon:Icons.local_post_office_outlined,onTap:saving?null:deliver),
        ],
      ],
      if(trailMessage.isNotEmpty)...[const SizedBox(height:6),Text(trailMessage)],
    ]));
  }
  Widget dailyRoomsCard(){
    final now=DateTime.now(),rooms=linaCityDailyRooms(now);
    final done=rooms.where((r)=>linaCityRoomToday(widget.l,r,now)).length;
    return GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Row(children:[Expanded(child:heading('مهمات المدينة اليومية')),PrismRatio(done:done,total:rooms.length)]),
      caption('ثلاث غرف تتجدد يوميًا. أكمل تحدّي الأشياء في كل غرفة؛ الإنجازات السابقة لا تُحذف.'),
      progress(done/rooms.length),
      for(final room in rooms)ListTile(contentPadding:EdgeInsets.zero,
        leading:Icon(linaCityRoomToday(widget.l,room,now)?Icons.check_circle_outline:Icons.door_front_door_outlined),
        title:Text(room.title),subtitle:german(room.de,size:14),
        trailing:const Icon(Icons.chevron_left),
        onTap:moving||saving?null:()async{
          await Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyCityRoom(l:widget.l,room:room)));
          if(mounted)setState((){});
        }),
    ]));
  }
  late final activities=linaCityActivities(widget.l);
  void travel(LinaDistrict next){
    if(moving||saving)return;
    if(district==next){setState(()=>all=false);return;}
    final noMotion=MediaQuery.disableAnimationsOf(context);
    arrivalTimer?.cancel();
    setState((){from=to;to=next.door;district=next;all=false;journey++;moving=!noMotion;});
    // ListView may dispose the offscreen map while the user is selecting
    // a destination from the mail card. Arrival cannot depend on a painter
    // or animation that may not be mounted.
    if(!noMotion)arrivalTimer=Timer(const Duration(milliseconds:850),arrive);
  }
  void arrive(){arrivalTimer?.cancel();arrivalTimer=null;if(mounted&&moving)setState(()=>moving=false);}
  Future<void> open(int i)async{
    if(moving||saving)return;
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>activities[i].$5));
    if(mounted)setState((){});
  }
  Widget activity(int i){
    final z=activities[i];
    return Padding(padding:const EdgeInsets.only(bottom:8),child:GlassPanel(child:ListTile(
      contentPadding:EdgeInsets.zero,leading:SizedBox(width:44,height:44,child:CustomPaint(painter:_BuildingPainter(z.$4),child:Icon(z.$3,color:ink,size:22))),
      title:Text(z.$1),subtitle:caption(z.$2),trailing:const Icon(Icons.chevron_left),onTap:()=>open(i),
    )));
  }
  @override Widget build(BuildContext context)=>Theme(data:auroraTheme(Theme.of(context),widget.l.prefs.getBool(nightPreference)??true),child:Builder(builder:(context)=>Scaffold(
    appBar:AppBar(title:const Text('Lina City',maxLines:1),actions:[
      IconButton(tooltip:'افتح سؤال التركيز اليومي',onPressed:moving||saving?null:()=>open(27),icon:const Icon(Icons.notifications_none)),
      IconButton(tooltip:'شخصيتي',onPressed:moving||saving?null:customize,icon:const Icon(Icons.checkroom_outlined)),
      IconButton(tooltip:night?'خريطة نهارية':'خريطة ليلية',onPressed:moving||saving?null:setNight,icon:Icon(night?Icons.wb_sunny_outlined:Icons.nights_stay_outlined)),
      IconButton(tooltip:all?'عرض الخريطة':'كل الألعاب',onPressed:moving||saving?null:()=>setState(()=>all=!all),icon:Icon(all?Icons.map_outlined:Icons.list)),
    ]),
    body:GlassBackdrop(child:ListView(padding:const EdgeInsets.fromLTRB(12,8,12,16),children:[
      heading('Meine Stadt'),
      caption('المس مبنى لتتحرك إليه · ${linaPassportStamps(widget.l).where((s)=>s.done).length} أختام · ${linaCoinsBalance(widget.l)} عملة'),
      Align(alignment:AlignmentDirectional.centerStart,child:TextButton.icon(key:const ValueKey('city-focus-shortcut'),onPressed:moving||saving?null:()=>open(27),icon:const Icon(Icons.notifications_none),label:const Text('سؤال التركيز اليومي'))),
      GlassPanel(padding:const EdgeInsets.all(8),child:ListTile(
        key:const ValueKey('city-personal-journey'),contentPadding:EdgeInsets.zero,
        leading:Icon(Icons.explore_outlined,color:auroraAccent(context)),
        title:const Text('رحلتي في المدينة'),
        subtitle:caption('وجهات حسب مستواك وهدفك ونتائجك'),
        trailing:const Icon(Icons.chevron_left),
        onTap:moving||saving?null:()async{
          await Navigator.push(context,MaterialPageRoute(builder:(_)=>LinaCityJourneyPage(l:widget.l)));
          if(mounted)setState((){});
        })),
      const SizedBox(height:8),
      if(!all)...[
        RepaintBoundary(child:ClipRRect(borderRadius:BorderRadius.circular(20),child:AspectRatio(aspectRatio:360/416,child:LayoutBuilder(builder:(context,box){
          final sx=box.maxWidth/360,sy=box.maxHeight/416;
          return TweenAnimationBuilder<double>(
            key:ValueKey(journey),tween:Tween(begin:moving?0.0:1.0,end:1.0),
            duration:moving?const Duration(milliseconds:850):Duration.zero,curve:Curves.easeInOut,
            builder:(context,fraction,_){
              final avatar=linaCityWalk(from,to,fraction);
              return Stack(children:[
                Positioned.fill(child:RepaintBoundary(child:CustomPaint(painter:LinaCityPainter(district?.id,night:night)))),
                for(final d in linaDistricts)Positioned(
                  left:(d.building.dx-70)*sx,top:(d.building.dy-52)*sy,width:140*sx,height:94*sy,
                  child:Semantics(button:true,label:d.name,selected:district==d,child:InkWell(
                    key:ValueKey('city-district:${d.id}'),borderRadius:BorderRadius.circular(10),onTap:moving||saving?null:()=>travel(d),
                    child:Column(mainAxisAlignment:MainAxisAlignment.end,children:[
                      Icon(d.icon,color:night?const Color(0xfff5e4b7):const Color(0xff263b46),size:19),
                      const SizedBox(height:5),
                      Container(padding:const EdgeInsets.symmetric(horizontal:6,vertical:3),
                        decoration:BoxDecoration(color:district==d?const Color(0xfff7e3a0):const Color(0xff173c3c),borderRadius:BorderRadius.circular(7)),
                        child:Text(d.german,textDirection:TextDirection.ltr,maxLines:1,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:11,fontWeight:FontWeight.bold,color:district==d?const Color(0xff173c3c):Colors.white))),
                    ]),
                  )),
                ),
                Positioned(left:avatar.dx*sx-16,top:avatar.dy*sy-29-(moving?math.sin(fraction*math.pi*10).abs()*3:0),width:32,height:38,child:IgnorePointer(child:Semantics(
                  label:'شخصيتك على الخريطة',child:CustomPaint(painter:_CityAvatarPainter(linaCityOutfits[outfit],moving?math.sin(fraction*math.pi*12)*3:0)),
                ))),
              ]);
            },
          );
        })))),
        const SizedBox(height:10),
        GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          if(district==null)...[
            heading('ابدأ جولتك'),caption('اختر أحد الأحياء الستة. ستسير شخصيتك إلى المدخل، ثم تستطيع فتح الأنشطة هناك.'),
          ]else...[
            heading(moving?'في الطريق إلى ${district!.name}':'وصلت إلى ${district!.name}'),
            caption(district!.german),
            if(!moving)Text('${district!.activities.length} أنشطة في هذا الحي'),
          ],
        ])),
        const SizedBox(height:8),
        trailCard(),
        const SizedBox(height:8),
        if(!moving&&district!=null)...[
          const SizedBox(height:8),
          GlassPanel(child:ListTile(
            key:const ValueKey('city-enter-room'),leading:Icon(district!.icon,color:auroraAccent(context)),title:const Text('ادخل المبنى'),
            subtitle:caption('اكتشف الأشياء وتعلّم أسماءها داخل المكان'),trailing:const Icon(Icons.door_front_door_outlined),
            onTap:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>AcademyCityRoom(l:widget.l,room:cityRooms.firstWhere((v)=>v.id==district!.id))));if(mounted)setState((){});},
          )),
          for(final i in district!.activities)activity(i),
        ],
        dailyRoomsCard(),
      ]else...[
        heading('كل الألعاب'),
        caption('قائمة بديلة للوصول المباشر إلى جميع الأنشطة.'),
        for(final i in List.generate(activities.length,(i)=>i))activity(i),
      ],
      if(settingsError.isNotEmpty)Text(settingsError),
      if(!all)TextButton.icon(onPressed:moving?null:()=>setState(()=>all=true),icon:const Icon(Icons.list),label:const Text('كل الألعاب')),
      if(all)TextButton.icon(onPressed:()=>setState(()=>all=false),icon:const Icon(Icons.map_outlined),label:const Text('عرض الخريطة')),
      caption('مدينة ثنائية الأبعاد تعمل دون إنترنت. اضغط على مبنى للتنقل؛ لا يوجد عالم جماعي متصل بعد.'),
    ])),
  )));
}

class LinaCityPainter extends CustomPainter{
  const LinaCityPainter(this.selected,{this.night=false});
  final String? selected;
  final bool night;
  @override void paint(Canvas c,Size size){
    c.save();c.scale(size.width/360,size.height/416);
    final paint=Paint()..isAntiAlias=true;
    void fill(Rect rect,Color color,double radius){paint.color=color;c.drawRRect(RRect.fromRectAndRadius(rect,Radius.circular(radius)),paint);}
    void line(Offset a,Offset b,Color color,double width){paint.color=color;paint.strokeWidth=width;paint.strokeCap=StrokeCap.round;c.drawLine(a,b,paint);}
    void polygon(List<Offset> points,Color color){final path=Path()..moveTo(points.first.dx,points.first.dy);for(final p in points.skip(1)){path.lineTo(p.dx,p.dy);}path.close();paint.color=color;c.drawPath(path,paint);}
    void circle(Offset p,double r,Color color){paint.color=color;c.drawCircle(p,r,paint);}
    final ground=night?const Color(0xff233d43):const Color(0xff8fbd8d);
    paint.shader=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[ground,Color.lerp(ground,night?const Color(0xff14243b):const Color(0xffdbdb9d),.5)!]).createShader(const Rect.fromLTWH(0,0,360,416));
    c.drawRect(const Rect.fromLTWH(0,0,360,416),paint);paint.shader=null;
    for(final d in linaDistricts){
      final x=d.building.dx,y=d.building.dy;
      fill(Rect.fromLTWH(x-78,y-58,156,103),night?const Color(0xff355454):const Color(0xffabd0a1),13);
      fill(Rect.fromLTWH(x-66,y-45,132,83),selected==d.id?const Color(0xffffdf89):night?const Color(0xff435756):const Color(0xffd6d1a5),10);
    }
    line(const Offset(180,0),const Offset(180,416),const Color(0xffc4c7b7),43);
    line(const Offset(180,0),const Offset(180,416),const Color(0xff667c7a),31);
    for(final y in [115.0,243.0,371.0]){
      line(Offset(12,y),Offset(348,y),const Color(0xffc4c7b7),35);
      line(Offset(12,y),Offset(348,y),const Color(0xff667c7a),24);
      for(double x=18;x<346;x+=24){line(Offset(x,y),Offset(x+10,y),const Color(0xfff4dd9d),1.6);}
    }
    for(double y=4;y<410;y+=23){line(Offset(180,y),Offset(180,y+9),const Color(0xfff4dd9d),1.6);}
    for(final d in linaDistricts){
      final x=d.building.dx,y=d.building.dy;
      final front=night?Color.lerp(d.color,const Color(0xff243450),.45)!:d.color,side=Color.lerp(front,const Color(0xff26394e),.34)!,roof=Color.lerp(front,night?const Color(0xff8b9cbf):Colors.white,.37)!;
      fill(Rect.fromLTWH(x-48,y+19,108,18),const Color(0x330b3238),8);
      fill(Rect.fromLTWH(x-48,y-11,90,46),front,3);
      polygon([Offset(x+42,y-11),Offset(x+58,y-27),Offset(x+58,y+19),Offset(x+42,y+35)],side);
      if(d.id=='home'||d.id=='school'){
        polygon([Offset(x-54,y-10),Offset(x-5,y-47),Offset(x+48,y-10)],roof);
        polygon([Offset(x-5,y-47),Offset(x+13,y-58),Offset(x+63,y-28),Offset(x+48,y-10)],side);
      }else{
        polygon([Offset(x-48,y-11),Offset(x-32,y-27),Offset(x+58,y-27),Offset(x+42,y-11)],roof);
        if(d.id=='media'){line(Offset(x+10,y-30),Offset(x+10,y-50),const Color(0xff384d57),3);circle(Offset(x+10,y-51),4,const Color(0xffffd67a));}
        if(d.id=='adventure'){circle(Offset(x,y-25),11,const Color(0xfff5d78e));circle(Offset(x,y-25),6,const Color(0xff8166b4));}
        if(d.id=='arcade'){fill(Rect.fromLTWH(x-24,y-34,48,12),const Color(0xfff5d78e),3);}
      }
      for(final wx in [x-35,x+18]){fill(Rect.fromLTWH(wx,y-2,17,15),night?const Color(0xffffd78a):const Color(0xff3f656f),2);line(Offset(wx+8,y-2),Offset(wx+8,y+13),const Color(0xffd9edf0),1);}
      if(d.id=='school'){
        fill(Rect.fromLTWH(x-8,y-41,16,19),const Color(0xffe9edf2),2);
        circle(Offset(x,y-32),5,const Color(0xff384d57));
        line(Offset(x,y-32),Offset(x,y-35),Colors.white,1);
        line(Offset(x,y-32),Offset(x+3,y-32),Colors.white,1);
      }
      if(d.id=='home'){
        fill(Rect.fromLTWH(x+24,y-47,10,23),side,1);
      }
      if(d.id=='work'){
        fill(Rect.fromLTWH(x-40,y-21,68,9),side,1);
        for(final dx in [-27.0,-5.0,17.0])fill(Rect.fromLTWH(x+dx,y-19,12,5),night?const Color(0xffffd78a):const Color(0xff628b98),1);
      }
      fill(Rect.fromLTWH(x-9,y+12,18,23),const Color(0xff485960),2);
      fill(Rect.fromLTWH(x-10,y+36,20,6),const Color(0xffeddfb2),2);
      // Doorways, planters and lit street lanterns give every parcel a street-level detail.
      for(final dx in [-23.0,23.0]){
        fill(Rect.fromLTWH(x+dx-6,y+27,12,7),const Color(0xff8c6657),2);
        circle(Offset(x+dx,y+26),4,const Color(0xff6a9f70));
      }
      line(Offset(x-58,y+30),Offset(x-58,y+43),const Color(0xff384550),2);
      if(night)circle(Offset(x-58,y+27),10,const Color(0x44ffdb91));
      circle(Offset(x-58,y+27),3.5,const Color(0xffffdc90));
      for(final dx in [-65.0,65.0]){
        line(Offset(x+dx,y+13),Offset(x+dx,y+23),const Color(0xff786649),3);
        circle(Offset(x+dx,y+9),9,const Color(0xff457a55));
        circle(Offset(x+dx-2,y+5),6,const Color(0xff76a96b));
      }
    }
    for(int i=0;i<5;i++)fill(Rect.fromLTWH((162+i*8).toDouble(),235,4,16),const Color(0xffe6e9d9),1);
    c.restore();
  }
  @override bool shouldRepaint(covariant LinaCityPainter oldDelegate)=>oldDelegate.selected!=selected||oldDelegate.night!=night;
}
class _CityAvatarPainter extends CustomPainter{
  const _CityAvatarPainter(this.outfit,this.stride);
  final Color outfit;
  final double stride;
  @override void paint(Canvas c,Size s){
    final p=Paint()..isAntiAlias=true;
    p.color=const Color(0x44000000);c.drawOval(Rect.fromCenter(center:Offset(s.width/2,s.height-4),width:25,height:8),p);
    p.color=const Color(0xff322c56);c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(7,20+stride,7,13),const Radius.circular(3)),p);c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(18,20-stride,7,13),const Radius.circular(3)),p);
    p.color=outfit;c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(5,14,22,13),const Radius.circular(6)),p);
    p.color=const Color(0xfff4ceaa);c.drawCircle(const Offset(16,10),9,p);
    p.color=const Color(0xff4a3440);c.drawArc(const Rect.fromLTWH(7,0,18,16),math.pi,math.pi,true,p);
    p.color=const Color(0xff322c56);c.drawCircle(const Offset(13,11),1,p);c.drawCircle(const Offset(19,11),1,p);
  }
  @override bool shouldRepaint(covariant _CityAvatarPainter oldDelegate)=>oldDelegate.outfit!=outfit||oldDelegate.stride!=stride;
}

enum LinaCityMissionState {resume,correction,newMission,mastered}
class LinaCityMission {
  const LinaCityMission({required this.id,required this.place,required this.title,
    required this.tags,required this.state,required this.correct,required this.total,
    this.scene,this.life,this.linkedLesson=false,this.weakLesson=false});
  final String id,place,title;
  final Set<String> tags;
  final LinaCityMissionState state;
  final int correct,total;
  final Scenario? scene;
  final LifeMission? life;
  final bool linkedLesson,weakLesson;
  String get status=>switch(state){
    LinaCityMissionState.resume=>'تابع من حيث توقفت',
    LinaCityMissionState.correction=>'أعد التدريب لتصحيح الإجابات',
    LinaCityMissionState.newMission=>'مهمة جديدة',
    LinaCityMissionState.mastered=>'جميع الإجابات صحيحة',
  };
}
/// Build a level-specific route from existing dialogue and life-mission
/// records. Browsing or entering a place never grants completion.
List<LinaCityMission> linaCityJourney(Learning l,DateTime now){
  const scenarioTags=<String,Set<String>>{
    'intro':{'life','study'},'order':{'life','travel'},'travel':{'travel','life'},
    'shop':{'life','travel'},'doctor':{'life'},'work':{'work'},
    'housing':{'life'},'appointment':{'life','work'},'complaint_b1':{'life','work'},
    'meeting_b2':{'work','study'},'evidence_c1':{'study','exam'},'nuance_c2':{'study','exam','work'},
  };
  const lifePlaces=<String,(String,Set<String>)>{
    'train':('محطة القطار',{'travel','life'}),'market':('السوق',{'life'}),
    'appointment':('العيادة',{'life'}),'housing':('حي السكن',{'life'}),
    'work':('مركز الأعمال',{'work'}),'lost-bag':('المفقودات',{'travel'}),
    'library':('المكتبة',{'study'}),'archive':('الأرشيف',{'study','exam'}),
    'contract':('مركز الأعمال',{'work'}),'civic':('المجلس البلدي',{'life','exam'}),
    'keys':('المنزل',{'life'}),'parcel':('البريد',{'life','work'}),
    'research':('الجامعة',{'study','exam'}),'city-airport':('المطار',{'travel'}),
    'city-bank':('البنك',{'life','work'}),
  };
  final weakScenes=<String>{};
  for(final item in l.due(now)){
    final unit=l.byId(item.unit);
    if(unit!=null&&unit.level==l.level&&item.stage==0){
      final scene=scenarioFor(unit);
      if(scene!=null&&scene.level==l.level)weakScenes.add(scene.id);
    }
  }
  final linked=scenarioFor(l.next)?.id;
  final out=<LinaCityMission>[];
  for(final place in worldPlaces){
    for(final scene in place.scenes.where((s)=>s.level==l.level)){
      final saved=l.conversations[scene.id];
      final state=l.dialogueDrafts.containsKey(scene.id)?LinaCityMissionState.resume
        :worldMastered(l,scene)?LinaCityMissionState.mastered
        :saved!=null?LinaCityMissionState.correction:LinaCityMissionState.newMission;
      out.add(LinaCityMission(id:'dialogue:${scene.id}',place:place.name,title:scene.title,
        tags:scenarioTags[scene.id]??const <String>{},state:state,correct:saved??0,
        total:scene.turns.length,scene:scene,linkedLesson:linked==scene.id,
        weakLesson:weakScenes.contains(scene.id)));
    }
  }
  for(final mission in academyLifeMissions.where((m)=>m.level==l.level)){
    final choices=loadLifeRound(l,mission);
    final score=lifeRoundScore(mission,choices);
    final state=choices.isEmpty?LinaCityMissionState.newMission
      :choices.length<mission.steps.length?LinaCityMissionState.resume
      :score==mission.steps.length?LinaCityMissionState.mastered:LinaCityMissionState.correction;
    final place=lifePlaces[mission.id];
    out.add(LinaCityMission(id:'life:${mission.id}',place:place?.$1??'المدينة',
      title:mission.title,tags:place?.$2??const <String>{},state:state,
      correct:score,total:mission.steps.length,life:mission));
  }
  int rank(LinaCityMission m)=>switch(m.state){
    LinaCityMissionState.resume=>0,LinaCityMissionState.correction=>1,
    LinaCityMissionState.newMission=>2,LinaCityMissionState.mastered=>3,
  };
  int relevance(LinaCityMission m)=>(m.weakLesson?8:0)+(m.tags.contains(l.learningPurpose)?4:0)
    +(m.linkedLesson?2:0)+(m.scene!=null&&l.focusSkills.contains('talk')?1:0);
  out.sort((a,b){
    final state=rank(a).compareTo(rank(b));
    if(state!=0)return state;
    final score=relevance(b).compareTo(relevance(a));
    return score!=0?score:a.id.compareTo(b.id);
  });
  return out;
}

class LinaCityJourneyPage extends StatefulWidget{
  const LinaCityJourneyPage({super.key,required this.l});
  final Learning l;
  @override State<LinaCityJourneyPage> createState()=>_LinaCityJourneyPageState();
}
class _LinaCityJourneyPageState extends State<LinaCityJourneyPage>{
  Learning get l=>widget.l;
  Future<void> open(LinaCityMission m)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>m.scene!=null
      ?DialoguePage(l:l,scene:m.scene!):AcademyLifePage(l:l,mission:m.life!)));
    if(mounted)setState((){});
  }
  @override Widget build(BuildContext context){
    final missions=linaCityJourney(l,DateTime.now());
    final mastered=missions.where((m)=>m.state==LinaCityMissionState.mastered).length;
    final next=missions.firstOrNull;
    return Scaffold(appBar:AppBar(title:const Text('رحلتي في مدينة لينا')),
      body:GlassBackdrop(child:SafeArea(top:false,child:Center(child:ConstrainedBox(
        constraints:const BoxConstraints(maxWidth:600),child:ListView(
          padding:const EdgeInsets.all(16),children:[
            LinaCoach(title:'عِش الألمانية داخل المدينة',
              message:'اخترنا مهمات تناسب مستواك وهدفك. أكمل الحوار أو اقرأ وثائق المكان وتعلّم من النتيجة.',mood:'welcome'),
            const SizedBox(height:12),
            Wrap(spacing:8,runSpacing:5,children:[badge(l.level),
              if(prismPurposes.containsKey(l.learningPurpose))badge(prismPurposes[l.learningPurpose]!)]),
            const SizedBox(height:10),
            GlassPanel(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
              Row(children:[Expanded(child:heading('جواز رحلتي')),PrismRatio(done:mastered,total:missions.length)]),
              const SizedBox(height:6),progress(missions.isEmpty?0:mastered/missions.length),
              caption('مهمات جميع إجاباتها صحيحة في مستواك، وليست شهادة إتقان.'),
              if(next!=null)...[
                const SizedBox(height:10),heading(mastered==missions.length?'راجع إحدى مهماتك':'وجهتك التالية'),
                Text(next.place),caption(next.title),
                caption(next.weakLesson?'تطبيق مرتبط بخطأ مسجل في المنهج':next.status),
                const SizedBox(height:8),
                PrismAction(label:'ابدأ وجهتك',onTap:()=>open(next),icon:Icons.explore_outlined),
              ],
            ])),
            const SizedBox(height:14),heading('محطات الرحلة'),
            const SizedBox(height:8),
            for(final m in missions)Padding(padding:const EdgeInsets.only(bottom:8),child:GlassPanel(
              padding:const EdgeInsets.all(10),child:ListTile(
                key:ValueKey('city-journey:${m.id}'),contentPadding:EdgeInsets.zero,
                leading:Icon(m.state==LinaCityMissionState.mastered?Icons.check_circle_outline
                  :m.scene!=null?Icons.forum_outlined:Icons.assignment_outlined,color:auroraAccent(context)),
                title:Text(m.place),subtitle:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  Text(m.title),caption(m.status),
                  if(m.state!=LinaCityMissionState.newMission)caption('${m.correct} / ${m.total} إجابات صحيحة'),
                ]),trailing:const Icon(Icons.chevron_left),onTap:()=>open(m)))),
            caption('المهمات محاكاة تعليمية محلية. لا تتغير درجات الدروس عند تصفح الخريطة.'),
          ]),
        )))));
  }
}
