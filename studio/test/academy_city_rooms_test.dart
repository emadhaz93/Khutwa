import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/main.dart';
import 'package:studio/learning.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('six interiors map uniquely to districts and require every object for completion',()async{
    final l=await Learning.load();
    expect(cityRooms.map((r)=>r.id).toSet(),linaDistricts.map((r)=>r.id).toSet());
    expect(cityRooms.expand((r)=>r.objects).length,24);
    for(final room in cityRooms){
      expect(room.objects.map((o)=>o.id).toSet().length,4);
      await expectLater(saveCityRoom(l,room,{}),throwsStateError);
      expect(cityRoomDone(l,room),isFalse);
      await saveCityRoom(l,room,room.objects.map((o)=>o.id).toSet());
      expect(cityRoomDone(await Learning.load(),room),isTrue);
    }
    expect(linaPassportStamps(l).firstWhere((s)=>s.title=='مستكشف المباني').done,isTrue);
  });
  test('missed object is prioritized for review',()async{
    final l=await Learning.load(),room=cityRooms.first,o=room.objects.last;
    await saveAcademyAnswer(l,'city_objects',cityObjectId(room,o),false);
    expect(cityRoomQueue(l,room).first,o);
    expect(academyWeaknesses(l).any((w)=>w.id=='city-objects:${room.id}'),isTrue);
  });
  testWidgets('touch objects, learn vocabulary and correct a wrong object',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!,room=cityRooms.first;
    tester.view.physicalSize=const Size(390,844);tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:AcademyCityRoom(l:l,room:room)));await tester.pumpAndSettle();
    for(final o in room.objects){
      final f=find.byKey(ValueKey('room-object:${o.id}'));
      await tester.ensureVisible(f);await tester.pumpAndSettle();await tester.tap(f);await tester.pumpAndSettle();
    }
    final start=find.text('ابدأ تحدّي الأشياء');
    await tester.scrollUntilVisible(start,120,scrollable:find.byType(Scrollable).first);await tester.pumpAndSettle();await tester.tap(start);await tester.pumpAndSettle();
    final wrong=find.byKey(ValueKey('room-object:${room.objects.last.id}'));
    await tester.scrollUntilVisible(wrong,-120,scrollable:find.byType(Scrollable).first);await tester.pumpAndSettle();await tester.tap(wrong);await tester.pumpAndSettle();
    expect(academyLastAnswer(l,'city_objects',cityObjectId(room,room.objects.first)),isFalse);
    final right=find.byKey(ValueKey('room-object:${room.objects.first.id}'));
    await tester.ensureVisible(right);await tester.pumpAndSettle();await tester.tap(right);await tester.pumpAndSettle();
    expect(academyLastAnswer(l,'city_objects',cityObjectId(room,room.objects.first)),isTrue);
    expect(tester.takeException(),isNull);
  });
}
