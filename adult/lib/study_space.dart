part of 'main.dart';

class LifeSpace extends StatelessWidget{
 const LifeSpace({super.key,required this.store,required this.onCase});final Progress store;final ValueChanged<CaseFile> onCase;
 @override Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
  title('خارج الدرس',size:30),gap(5),small('انتقل من جملة واحدة إلى موقف كامل.'),gap(20),
  title('رحلات المنهج',size:18),gap(8),
  FlatAction(key:const ValueKey('arrival-portal'),number:'01',name:'مركز اللغة',detail:'التسجيل والوصول إلى الصف · A1',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ArrivalMap(store:store)))),
  FlatAction(key:const ValueKey('appointment-portal'),number:'02',name:'موعد في المكتبة',detail:'الوقت والرسالة · A1',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AppointmentWorld(store:store)))),
  gap(25),title('حوارات الحياة اليومية',size:18),gap(7),
  for(int i=0;i<cases.length;i++)FlatAction(key:ValueKey('world-case-${cases[i].id}'),number:cases[i].level,name:cases[i].title,detail:store.best[cases[i].id]==null?'${cases[i].minutes} دقائق · حوار متفرع':'أفضل نتيجة ${store.best[cases[i].id]} / ${cases[i].steps.length}',onTap:()=>onCase(cases[i])),
 ]);
}
