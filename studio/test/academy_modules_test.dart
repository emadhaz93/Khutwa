import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('six independent written exam bands and ten career modules have valid questions',(){
    expect(academyModulesFor(true).map((m)=>m.band).toList(),Learning.levels);
    expect(academyModulesFor(false).length,10);
    expect(academyModules.map((m)=>m.id).toSet().length,12);
    expect(academyModulesFor(true).expand((m)=>m.items).length,36);
    expect(academyModulesFor(false).expand((m)=>m.items).length,36);
    for(final m in [...academyModules,...linaNewCareerModules,...linaDrivingModules])for(final item in m.items){
      expect(item.accepts(item.model),isTrue);
      expect(item.accepts(''),isFalse);
      if(!item.written)expect(item.options.where(item.accepts).length,1);
    }
  });
  test('complete results persist separately, incomplete results are rejected',()async{
    final l=await Learning.load(),a=academyModulesFor(true).first,b=academyModulesFor(false).first;
    expect(academyModuleMarks(l,a),isNull);
    await expectLater(saveAcademyModule(l,a,[true]),throwsStateError);
    await saveAcademyModule(l,a,List.filled(a.items.length,true));
    await saveAcademyModule(l,b,List.filled(b.items.length,false));
    final restored=await Learning.load();
    expect(academyModuleMarks(restored,a),everyElement(true));
    expect(academyModuleMarks(restored,b),everyElement(false));
    expect(restored.completed,isEmpty);
    expect(restored.attempted,0);
  });
}
