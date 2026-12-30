import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('advanced lessons cover four bands with distinct original texts and valid keys',(){
    expect(advancedLessons.length,8);
    expect(advancedLessons.map((s)=>s.id).toSet().length,8);
    for(final level in ['B1','B2','C1','C2'])expect(advancedFor(level).length,2);
    for(final s in advancedLessons){
      expect(s.passage.length,greaterThan(200));
      expect(s.model.length,greaterThan(200));
      expect(s.questions.length,3);
      expect(s.rubric.length,4);
      for(final q in s.questions){
        expect(q.accepts(q.answer),isTrue);expect(q.accepts(''),isFalse);
        if(q.options.isNotEmpty)expect(q.options.where(q.accepts).length,1);
      }
    }
  });
  test('written draft persists independently from scored understanding',()async{
    final l=await Learning.load(),s=advancedLessons.first;
    await saveAdvancedDraft(l,s,'  Mein Text.  ');
    await saveAcademyAnswer(l,'advanced',advancedQuestionId(s,0),true);
    final restored=await Learning.load();
    expect(advancedDraft(restored,s),'Mein Text.');
    expect(advancedCorrect(restored,s),1);
    expect(restored.attempted,0);
    expect(advancedDraft(restored,advancedLessons[1]),isEmpty);
  });
}
