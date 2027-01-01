import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('short memory batch prioritizes missed and overdue cards without changing the schedule',()async{
    final l=await Learning.load(),now=DateTime(2027,1,1);
    for(final id in ['new','miss','old','future'])l.replyCards['memory:$id']=[id,'معنى $id'];
    final words={for(final w in l.allWords)w.id:w};
    l.rate(words['memory:miss']!,false,now:now);
    l.rate(words['memory:old']!,true,now:DateTime(2026,12,28));
    l.rate(words['memory:future']!,true,now:now);
    final before=l.cards.toString();
    expect(l.memoryBatch(limit:2,now:now).map((w)=>w.id),['memory:miss','memory:old']);
    expect(l.memoryBatch(limit:10,now:now).map((w)=>w.id),['memory:miss','memory:old','memory:new']);
    expect(l.memoryBatch(limit:0,now:now),isEmpty);
    expect(l.cards.toString(),before);
  });
}
