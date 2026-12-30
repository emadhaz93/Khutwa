import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/main.dart';
import 'package:studio/learning.dart';
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('36 teacher topics cover six bands with unique stable ids and correct options',()async{
    expect(academyTeacherTasks.length,36);
    expect(academyTeacherTasks.map(academyTeacherId).toSet().length,36);
    for(final level in Learning.levels)expect(academyTeacherFor(level).length,6);
    for(final task in academyTeacherTasks){
      expect(task.options.toSet().length,3);
      expect(task.options.where((o)=>o==task.answer).length,1);
      if(task.recallPrompt.isNotEmpty){
        expect(task.recallAnswer,isNotEmpty);
        expect(task.acceptsRecall(task.recallAnswer),isTrue);
        expect(task.acceptsRecall(''),isFalse);
      }
    }
  });
  test('next topic requires successful recall when present and survives restart',()async{
    final l=await Learning.load();
    final topics=academyTeacherFor('A2');
    expect(academyTeacherNext(l,'A2'),topics.first);
    await saveAcademyAnswer(l,'teacher',academyTeacherId(topics.first),true);
    expect(academyTeacherNext(l,'A2'),topics[1]);
    final t=topics[1],id=academyTeacherId(topics[1]);
    await saveAcademyAnswer(l,'teacher',id,true);
    expect(academyTeacherMastered(l,t),isFalse);
    await saveAcademyAnswer(l,'teacher_recall',id,true);
    final restored=await Learning.load();
    expect(academyTeacherMastered(restored,t),isTrue);
    expect(academyTeacherNext(restored,'A2'),topics[2]);
    expect(restored.attempted,0);
  });
}
