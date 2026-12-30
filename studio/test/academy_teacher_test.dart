import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/main.dart';
import 'package:studio/learning.dart';
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  test('teacher covers six levels and has unambiguous answers',()async{
    SharedPreferences.setMockInitialValues({});
    final l=await Learning.load();
    expect(academyTeacherTasks.map((t)=>t.level).toList(),['A1','A2','B1','B2','C1','C2']);
    for(final task in academyTeacherTasks){
      expect(task.options.where((o)=>o==task.answer).length,1);
      expect(academyTeacherNext(l,task.level),task);
    }
    await saveAcademyAnswer(l,'teacher','B2',true);
    expect(academyLastAnswer(await Learning.load(),'teacher','B2'),isTrue);
  });
}
