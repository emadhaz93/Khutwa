part of 'main.dart';

class Achievement {
 const Achievement(this.title,this.description,this.icon,this.current,this.target);
 final String title,description;final IconData icon;final int current,target;
 bool get earned=>current>=target;
}
List<Achievement> achievements(Learning l,{DateTime? now}){
 final mastered=l.completed.keys.where((id)=>l.byId(id)!=null).length;
 final conversations=scenarios.where((s)=>(l.conversations[s.id]??0)>=s.turns.length).length;
 final stories=storyEpisodes.where((s)=>l.storyScores[s.id]==s.steps.length).length;
 final exams=l.examScores.values.where((v)=>v>=15).length;
 final chapters=l.methodScores.values.where((v)=>v>=7).length;
 final weekly=weeklyLessonIds(l,now:now).length;
 return [
  Achievement('الخطوة الأولى','أتقن درسًا واحدًا',Icons.flag_rounded,mastered,1),
  Achievement('رحلة المعرفة','أتقن عشرة دروس مختلفة',Icons.menu_book_rounded,mastered,10),
  Achievement('بطل الأكاديمية','أتقن خمسين درسًا مختلفًا',Icons.school_rounded,mastered,50),
  Achievement('صوت واثق','أكمل ثلاث محادثات تدريبية بنتيجة كاملة',Icons.forum_rounded,conversations,3),
  Achievement('مستكشف القصص','حقق النتيجة الكاملة في ثلاث قصص مختلفة',Icons.auto_stories_rounded,stories,3),
  Achievement('نجمة الامتحان','حقق 15 من 18 في نموذجين مختلفين',Icons.fact_check_rounded,exams,2),
  Achievement('رائد منهاج خطوة','حقق 7 من 8 في امتحاني الفصلين',Icons.workspace_premium_rounded,chapters,2),
  Achievement('ساعي المدينة','أكمل مهمات التوصيل الثلاث المختلفة',Icons.local_shipping_outlined,l.deliveryBest.length,3),
  Achievement('تحدي الأسبوع','أتقن خمسة دروس مختلفة هذا الأسبوع',Icons.calendar_today_rounded,weekly,5),
 ];
}
class RewardsPage extends StatelessWidget{
 const RewardsPage({super.key,required this.l});final Learning l;
 @override Widget build(BuildContext context){
  final items=achievements(l),earned=items.where((a)=>a.earned).length;
  return Scaffold(appBar:AppBar(title:const Text('إنجازاتي وأوسمتي')),body:ListView(padding:const EdgeInsets.all(16),children:[
   Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(color:navy,borderRadius:BorderRadius.circular(24)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(children:[const Icon(Icons.emoji_events_rounded,size:54,color:gold),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('كل خطوة إنجاز',style:TextStyle(color:Colors.white,fontSize:23,fontWeight:FontWeight.w800)),Text('$earned / ${items.length} أوسمة · ${learningXp(l)} XP',style:const TextStyle(color:gold))]))]),
    const SizedBox(height:12),progress(earned/items.length),const SizedBox(height:8),const Text('تعلّم على وتيرتك. لا عقوبة على الانقطاع ولا شراء للأوسمة.',style:TextStyle(color:Colors.white70))
   ])),
   const SizedBox(height:14),
   for(final a in items)Padding(padding:const EdgeInsets.only(bottom:10),child:glass(Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
    CircleAvatar(radius:29,backgroundColor:a.earned?gold:const Color(0xffe9edf8),child:Icon(a.icon,color:a.earned?navy:muted,size:29)),const SizedBox(width:11),
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading(a.title),caption(a.description),const SizedBox(height:8),progress((a.current/a.target).clamp(0.0,1.0).toDouble()),const SizedBox(height:5),Text(a.earned?'تم الإنجاز':'${a.current.clamp(0,a.target)} / ${a.target}',style:TextStyle(color:teal,fontWeight:FontWeight.w700))])),
    if(a.earned)const Icon(Icons.check_circle_rounded,color:teal)
   ]))),
   const SizedBox(height:6),caption('الأوسمة مشتقة من سجل تقدمك الفعلي. وسام الأسبوع يعاد احتسابه كل أسبوع. لا قيمة نقدية للأوسمة أو نقاط الخبرة، ولا يمكن نقلها بين الحسابات.')
  ]));
 }
}
