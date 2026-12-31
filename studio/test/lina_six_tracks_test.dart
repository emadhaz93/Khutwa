import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/main.dart';
import 'package:studio/learning.dart';
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('camera saves a local review card once and keeps its schedule',()async{
    final l=await Learning.load();
    const word=LinaCameraWord('der Testbegriff','مصطلح تجريبي');
    expect(await saveLinaCameraWord(l,word),isTrue);
    final card=l.allWords.firstWhere((w)=>w.id==linaCameraCardId(word));
    l.rate(card,true,now:DateTime(2026,12,31));await l.save();
    final before=l.cardDate(card);
    expect(await saveLinaCameraWord(l,word),isFalse);
    final restored=await Learning.load();
    expect(linaCameraSaved(restored,word),isTrue);
    expect(restored.cardDate(card),before);
    expect(restored.completed,isEmpty);
  });
  test('saved AI note is explicit, replaceable and removable',()async{
    final l=await Learning.load();
    expect(linaAiNote(l),isNull);
    await saveLinaAiNote(l,'Frage','Antwort');
    expect(linaAiNote(await Learning.load()),('Frage','Antwort'));
    await saveLinaAiNote(l,'Neu','Neue Antwort');
    expect(linaAiNote(l),('Neu','Neue Antwort'));
    await l.prefs.remove(linaAiNoteKey);
    expect(linaAiNote(await Learning.load()),isNull);
  });
  test('daily recommendation uses due mistakes without changing core path or saved session',()async{
    final l=await Learning.load(),day=DateTime(2026,12,31);
    final next=l.next;
    final unit=l.forLevel(l.level).firstWhere((u)=>u.id!=next.id&&u.steps.isNotEmpty&&dailyStudyWords(u,3).isNotEmpty);
    l.record(unit,0,false,now:day);
    expect(linaAdaptiveStudyUnit(l,day).id,unit.id);
    expect(l.next.id,next.id);
    final session=loadDailyStudy(l,day);
    await saveDailyStudy(l,day,session);
    l.record(unit,0,true,now:day);
    expect(loadDailyStudy(l,day).unit.id,unit.id);
    expect(linaAdaptiveStudyUnit(l,day).id,next.id);
  });
  test('city tasks rotate and completion counts only on the actual day',()async{
    final l=await Learning.load(),day=DateTime(2026,12,31);
    final rooms=linaCityDailyRooms(day),tomorrow=DateTime(2027,1,1);
    expect(rooms.map((r)=>r.id).toSet().length,3);
    expect(linaCityDailyRooms(tomorrow).map((r)=>r.id).toSet().intersection(rooms.map((r)=>r.id).toSet()),isEmpty);
    final room=rooms.first;
    expect(linaCityRoomToday(l,room,day),isFalse);
    await expectLater(saveCityRoom(l,room,{},now:day),throwsStateError);
    await saveCityRoom(l,room,room.objects.map((o)=>o.id).toSet(),now:day);
    final restored=await Learning.load();
    expect(linaCityRoomToday(restored,room,day),isTrue);
    expect(linaCityRoomToday(restored,room,tomorrow),isFalse);
    expect(cityRoomDone(restored,room),isTrue);
  });
}
