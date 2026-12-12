part of 'main.dart';

// A spatial listening game: follow German directions on a small city map.
// Every move changes the player's position; no timer or vocabulary-only quiz.
class RouteMission{
 const RouteMission(this.title,this.level,this.instructions,this.path);
 final String title,level;final List<String> instructions;final List<int> path;
}
const routeMissions=[
 RouteMission('إلى المخبز','A1',['Geh nach rechts.','Geh nach oben.','Geh noch einmal nach rechts.'],[6,7,4,5]),
 RouteMission('إلى المكتبة','A1',['Geh nach oben.','Geh nach links.','Geh noch einmal nach oben.'],[8,5,4,1]),
 RouteMission('موعد في المدينة','A2',['Gehen Sie ein Feld nach links.','Gehen Sie dann ein Feld nach oben.','Biegen Sie nach rechts ab.','Gehen Sie noch ein Feld nach oben.'],[8,7,4,5,2]),
 RouteMission('الوصول إلى المدرسة','A2',['Gehen Sie zuerst ein Feld nach oben.','Gehen Sie anschließend nach rechts.','Gehen Sie ein weiteres Feld nach rechts.','Gehen Sie zum Schluss nach unten.'],[6,3,4,5,8]),
 RouteMission('جولة منظمة','B1',['Bewegen Sie sich zunächst ein Feld nach rechts.','Gehen Sie danach in die obere Reihe.','Gehen Sie von dort ein Feld nach links.'],[3,4,1,0]),
 RouteMission('مسار بديل','B2',['Weichen Sie zunächst nach links aus.','Begeben Sie sich anschließend ein Feld nach unten.','Setzen Sie Ihren Weg ein Feld nach rechts fort.'],[2,1,4,5]),
 RouteMission('توجيه دقيق','C1',['Wechseln Sie zunächst in das unmittelbar darunterliegende Feld.','Setzen Sie die Bewegung horizontal nach links fort.','Kehren Sie in die obere Reihe zurück.'],[2,5,4,1]),
 RouteMission('التنقل وفق التعليمات','C2',['Verlagern Sie Ihre Position zunächst um ein Feld nach oben.','Verschieben Sie den Standort anschließend um ein Feld nach rechts.','Korrigieren Sie die vertikale Position um ein Feld nach unten.'],[6,3,4,7])
];
class RouteBoard{
 RouteBoard(this.mission):position=mission.path.first;
 final RouteMission mission;
 int position,step=0,errors=0;
 bool get complete=>step==mission.instructions.length;
 bool adjacent(int n)=>n>=0&&n<9&&((n~/3-position~/3).abs()+(n%3-position%3).abs()==1);
 bool move(int n){
  if(complete||!adjacent(n))return false;
  if(n!=mission.path[step+1]){errors++;return false;}
  position=n;step++;return true;
 }
}
class CityRouteGame extends StatefulWidget{
 const CityRouteGame({super.key,required this.level});final String level;
 @override State<CityRouteGame> createState()=>_CityRouteGameState();
}
class _CityRouteGameState extends State<CityRouteGame>{
 late final missions=routeMissions.where((m)=>m.level==widget.level).toList();
 int index=0;
 late RouteBoard board=RouteBoard(missions.first);
 bool showText=false;
 String feedback='استمع إلى التعليمات ثم تحرك إلى مربع مجاور.';
 void move(int position){
  if(!board.adjacent(position)||board.complete)return;
  setState((){final good=board.move(position);feedback=good?'أحسنت! وصلت إلى المربع الصحيح.':'ليس هذا الاتجاه. استمع وحاول من جديد.';if(good){showText=false;HapticFeedback.lightImpact();}});
 }
 void restart(){setState((){board=RouteBoard(missions[index]);showText=false;feedback='استمع ثم تحرك.';});}
 @override Widget build(BuildContext context){
  final m=board.mission;
  const icons=[Icons.park_outlined,Icons.local_library_outlined,Icons.train_outlined,Icons.local_cafe_outlined,Icons.location_city_outlined,Icons.bakery_dining_outlined,Icons.home_outlined,Icons.storefront_outlined,Icons.school_outlined];
  const names=['Park','Bibliothek','Bahnhof','Café','Platz','Bäckerei','Haus','Laden','Schule'];
  return Scaffold(appBar:AppBar(title:const Text('مغامرة المدينة')),body:ListView(padding:const EdgeInsets.all(16),children:[
   heading(m.title),caption('${m.level} · مهمة ${index+1} / ${missions.length}'),const SizedBox(height:8),progress(board.step/m.instructions.length),
   const SizedBox(height:12),glass(Row(children:[LinaPortrait(size:60,mood:board.complete?'success':'welcome'),const SizedBox(width:10),Expanded(child:Text(board.complete?'وصلت! أحسنت تنفيذ التعليمات.':feedback))]),color:mint),
   const SizedBox(height:12),if(!board.complete)...[
    fullButton('استمع إلى الاتجاه',()=>speak(context,m.instructions[board.step]),icon:Icons.volume_up_rounded),
    TextButton(onPressed:()=>setState(()=>showText=!showText),child:Text(showText?'إخفاء التعليمات':'إظهار التعليمات الألمانية')),
    if(showText)german(m.instructions[board.step],size:18),
   ],
   const SizedBox(height:8),
   Directionality(textDirection:TextDirection.ltr,child:GridView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),itemCount:9,gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:3,mainAxisSpacing:6,crossAxisSpacing:6,childAspectRatio:1.05),itemBuilder:(context,i){
    final current=board.position==i,reachable=board.adjacent(i)&&!board.complete;
    return Semantics(button:reachable,label:'${names[i]} · ${i~/3+1},${i%3+1}${current?' · موقعك الحالي':''}',child:Material(color:current?gold:reachable?const Color(0xffe0f3ea):const Color(0xffe9edf8),borderRadius:BorderRadius.circular(14),child:InkWell(key:ValueKey('route-cell-$i'),onTap:reachable?()=>move(i):null,borderRadius:BorderRadius.circular(14),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(current?Icons.person_pin_circle_rounded:icons[i],size:30,color:current?navy:teal),const SizedBox(height:4),Text(names[i],textAlign:TextAlign.center,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w700))]))));
   })),
   const SizedBox(height:12),caption('${board.step} / ${m.instructions.length} خطوات صحيحة · ${board.errors} محاولات غير صحيحة'),
   if(board.complete)...[const SizedBox(height:10),fullButton(index+1<missions.length?'المهمة التالية':'إنهاء المغامرة',index+1<missions.length?()=>setState((){index++;board=RouteBoard(missions[index]);showText=false;feedback='استمع ثم تحرك.';}):()=>Navigator.pop(context,true))],
   TextButton(onPressed:restart,child:const Text('إعادة المهمة')),caption('لا مؤقت إجباري ولا تغيير لدرجات الدروس.')
  ]));
 }
}

// A virtual shop: physically fill a basket to satisfy an original task.
// Price and item checks are separate so students reason and self-correct.
class ShopItem{
 const ShopItem(this.name,this.price,this.icon);
 final String name;final int price;final IconData icon;
}
const shopItems=[
 ShopItem('Brot',3,Icons.bakery_dining_outlined),ShopItem('Milch',2,Icons.local_drink_outlined),
 ShopItem('Apfel',1,Icons.eco_outlined),ShopItem('Käse',4,Icons.restaurant_outlined),
 ShopItem('Wasser',1,Icons.water_drop_outlined),ShopItem('Tee',2,Icons.emoji_food_beverage_outlined)
];
class ShopMission{
 const ShopMission(this.level,this.title,this.prompt,this.budget,this.required);
 final String level,title,prompt;final int budget;final Map<int,int> required;
}
const shopMissions=[
 ShopMission('A1','فطور بسيط','Kaufe ein Brot und zwei Äpfel. Du hast 6 Euro.',6,{0:1,2:2}),
 ShopMission('A1','مشروبات','Kaufe zwei Flaschen Wasser und eine Packung Milch. Du hast 5 Euro.',5,{4:2,1:1}),
 ShopMission('A2','قائمة للعائلة','Du brauchst zwei Brote, einmal Käse und eine Packung Milch. Gib höchstens 13 Euro aus.',13,{0:2,3:1,1:1}),
 ShopMission('B1','طلبات الضيوف','Für die Gäste sollen drei Äpfel, zwei Packungen Tee und eine Flasche Wasser besorgt werden. Das Budget beträgt zehn Euro.',10,{2:3,5:2,4:1}),
 ShopMission('B2','إدارة المشتريات','Besorgen Sie zwei Packungen Milch und je eine Einheit Käse und Brot, ohne die Obergrenze von zwölf Euro zu überschreiten.',12,{1:2,3:1,0:1}),
 ShopMission('C1','تلبية المتطلبات','Die Lieferung soll aus jeweils zwei Einheiten Brot und Wasser sowie drei Äpfeln bestehen. Der Gesamtbetrag darf zwölf Euro nicht übersteigen.',12,{0:2,4:2,2:3}),
 ShopMission('C2','تنفيذ مواصفات الطلب','Die Bestellung umfasst Käse in doppelter Menge, eine Packung Tee und drei Flaschen Wasser. Ein Gesamtbetrag von vierzehn Euro ist nicht zu überschreiten.',14,{3:2,5:1,4:3})
];
class ShopBasket{
 ShopBasket(this.mission);
 final ShopMission mission;
 final quantities=<int,int>{};
 int get total=>quantities.entries.fold(0,(sum,e)=>sum+shopItems[e.key].price*e.value);
 int get remaining=>mission.budget-total;
 bool get correct=>remaining>=0&&quantities.length==mission.required.length&&mission.required.entries.every((e)=>quantities[e.key]==e.value);
 void change(int i,int delta){
  if(i<0||i>=shopItems.length)return;
  final next=((quantities[i]??0)+delta).clamp(0,9).toInt();
  if(next==0){quantities.remove(i);}else{quantities[i]=next;}
 }
}
class MarketGame extends StatefulWidget{
 const MarketGame({super.key,required this.level});final String level;
 @override State<MarketGame> createState()=>_MarketGameState();
}
class _MarketGameState extends State<MarketGame>{
 late final missions=shopMissions.where((m)=>m.level==widget.level).toList();
 int at=0,attempts=0;
 late ShopBasket basket=ShopBasket(missions.first);
 bool done=false;
 String feedback='';
 void change(int i,int delta){if(done)return;setState(()=>basket.change(i,delta));}
 void checkout(){setState((){attempts++;done=basket.correct;feedback=done?'أحسنت! نفذت قائمة التسوق دون تجاوز الميزانية.':basket.remaining<0?'تجاوزت الميزانية. أزل بعض المنتجات وراجع الطلب.':'راجع الكميات والمنتجات المطلوبة في القائمة.';});if(done)HapticFeedback.lightImpact();}
 @override Widget build(BuildContext context){
  final m=basket.mission;
  return Scaffold(appBar:AppBar(title:const Text('سوق خطوة')),body:ListView(padding:const EdgeInsets.all(16),children:[
   heading(m.title),caption('${m.level} · طلب ${at+1} / ${missions.length}'),const SizedBox(height:8),
   glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[german(m.prompt,size:18),TextButton.icon(onPressed:()=>speak(context,m.prompt),icon:const Icon(Icons.volume_up_outlined),label:const Text('استمع إلى الطلب'))]),color:mint),
   const SizedBox(height:10),glass(Row(children:[const Icon(Icons.account_balance_wallet_outlined,color:teal),const SizedBox(width:8),Expanded(child:Text('الميزانية: ${m.budget} €')),Text('المتبقي: ${basket.remaining} €',style:TextStyle(color:basket.remaining<0?Colors.red:teal,fontWeight:FontWeight.w800))])),
   const SizedBox(height:12),heading('أضف إلى السلة'),const SizedBox(height:7),
   for(int i=0;i<shopItems.length;i++)Padding(padding:const EdgeInsets.only(bottom:6),child:glass(Row(children:[CircleAvatar(backgroundColor:mint,child:Icon(shopItems[i].icon,color:teal)),const SizedBox(width:8),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[german(shopItems[i].name,size:17),caption('${shopItems[i].price} €')])),IconButton(key:ValueKey('shop-minus-$i'),tooltip:'إزالة ${shopItems[i].name}',onPressed:done||(basket.quantities[i]??0)==0?null:()=>change(i,-1),icon:const Icon(Icons.remove_circle_outline)),Text('${basket.quantities[i]??0}'),IconButton(key:ValueKey('shop-plus-$i'),tooltip:'إضافة ${shopItems[i].name}',onPressed:done?null:()=>change(i,1),icon:const Icon(Icons.add_circle_outline))]))),
   const SizedBox(height:8),glass(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('السلة · ${basket.total} €'),if(basket.quantities.isEmpty)caption('السلة فارغة'),for(final e in basket.quantities.entries)Text('${e.value} × ${shopItems[e.key].name}'),if(feedback.isNotEmpty)...[const SizedBox(height:7),Text(feedback)] ]),color:done?mint:Colors.white),
   const SizedBox(height:10),fullButton(done?(at+1<missions.length?'الطلب التالي':'إنهاء الجولة'):'تحقق من الطلب',done?()=>setState((){if(at+1==missions.length){Navigator.pop(context,true);}else{at++;basket=ShopBasket(missions[at]);done=false;feedback='';attempts=0;}}):checkout,icon:done?Icons.check_circle_outline:Icons.shopping_cart_outlined),
   caption('$attempts محاولة تحقق · متجر افتراضي للتعلّم فقط، لا عمليات شراء حقيقية.')
  ]));
 }
}
