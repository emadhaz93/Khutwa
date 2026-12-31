import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/main.dart';
import 'package:studio/learning.dart';
void main(){
 TestWidgetsFlutterBinding.ensureInitialized();
 setUp(()=>SharedPreferences.setMockInitialValues({}));
 test('backup excludes personal text and merges results without erasing local study',()async{
   final l=await Learning.load(),u=l.units.first;
   l.name='private name';l.lastWrong['private']='private answer';l.drafts['private']={'text':'private draft'};
   l.completed[u.id]=u.threshold;l.attempted=8;l.correct=5;
   final snapshot=linaCloudSnapshot(l);
   expect(snapshot.toString(),isNot(contains('private')));
   final remote={'format':'khutwa-progress','version':2,'data':{'completed':{u.id:u.steps.length},'days':{},'reviews':{},'challenges':{},'attempted':10,'correct':7}};
   await LinaCloudMerge.parse(l,remote).apply(l);
   expect(l.completed[u.id],u.steps.length);expect(l.name,'private name');expect(l.attempted,10);expect(l.correct,7);
   expect((await Learning.load()).completed[u.id],u.steps.length);
 });
 test('invalid version is rejected',()async{
   final l=await Learning.load();
   expect(()=>LinaCloudMerge.parse(l,{'format':'khutwa-progress','version':3}),throwsFormatException);
 });
}
