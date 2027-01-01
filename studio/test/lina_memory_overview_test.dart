import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('memory overview partitions real cards without changing dates',()async{
    final l=await Learning.load(),today=DateTime(2027,1,1);
    for(final id in ['fresh','missed','due','later']){
      l.replyCards['overview:$id']=[id,'معنى'];
    }
    final words={for(final w in l.allWords)w.id:w};
    l.rate(words['overview:missed']!,false,now:today);
    l.rate(words['overview:due']!,true,now:DateTime(2026,12,30));
    l.rate(words['overview:later']!,true,now:today);
    final before=l.cards.toString();
    expect(l.memoryOverview(today),(fresh:1,missed:1,due:1,later:1));
    expect(l.memoryOverview(today.add(const Duration(days:1))),(fresh:1,missed:1,due:2,later:0));
    expect(l.cards.toString(),before);
    expect(l.wordsDue(today).length,3);
  });
}
