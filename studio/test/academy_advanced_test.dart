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
    expect(advancedScaffolds.keys.toSet(),advancedLessons.map((s)=>s.id).toSet());
    expect(advancedLessons.expand((s)=>s.questions).length,48);
    for(final level in ['B1','B2','C1','C2'])expect(advancedFor(level).length,2);
    for(final s in advancedLessons){
      expect(s.passage.length,greaterThan(200));
      expect(s.model.length,greaterThan(200));
      expect(s.baseQuestions.length,3);
      expect(s.questions.length,6);
      expect(s.scaffold.contrasts.length,2);
      expect(s.scaffold.outline.length,4);
      expect(s.scaffold.practice.length,3);
      expect(s.scaffold.practice.every((q)=>q.options.isEmpty),isTrue);
      for(int i=0;i<s.questions.length;i++)expect(advancedOptions(s,i).toSet(),s.questions[i].options.toSet());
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
