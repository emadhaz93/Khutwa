import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  test('shadowing uses three passes and records separate completion per exact clip',()async{
    SharedPreferences.setMockInitialValues({});
    final l=await Learning.load();
    final clips=shadowingClips(await HumanVoiceBank.load());
    expect(clips.length,greaterThan(1));
    expect(clips.map((c)=>c.file).toSet().length,clips.length);
    expect(shadowingRates,[1.0,.8,1.0]);
    expect(shadowingPasses.length,shadowingRates.length);
    expect(shadowingDone(l,clips.first),isFalse);
    await saveShadowing(l,clips.first);
    final restored=await Learning.load();
    expect(shadowingDone(restored,clips.first),isTrue);
    expect(shadowingDone(restored,clips[1]),isFalse);
    expect(restored.attempted,0);
  });
}
