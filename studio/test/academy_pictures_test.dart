import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio/learning.dart';
import 'package:studio/main.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('every picture has a distinct noun and exactly one correct choice',(){
    expect(academyPictureWords.toSet().length,12);
    for(int i=0;i<academyPictureWords.length;i++){
      final word=academyPictureWords[i];
      expect(academyPictureNoun(word).word,word);
      expect(academyPictureChoices(i).toSet().length,3);
      expect(academyPictureChoices(i).where((c)=>c==word).length,1);
      expect(['der','die','das'],contains(academyPictureNoun(word).article));
    }
  });
  testWidgets('pictures hide answers until selection and record separate article results',(tester)async{
    final l=(await tester.runAsync(()=>Learning.load()))!;
    tester.view.physicalSize=const Size(390,844);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home:AcademyPicturePage(l:l,practice:true)));
    await tester.pumpAndSettle();
    Future<void> tap(Finder f)async{
      if(f.evaluate().isEmpty)await tester.scrollUntilVisible(f,100,scrollable:find.byType(Scrollable).first);
      await tester.ensureVisible(f);await tester.pumpAndSettle();await tester.tap(f);await tester.pumpAndSettle();
    }
    final noun=academyPictureNoun(academyPictureWords.first);
    expect(find.byType(AcademyPictureArt),findsOneWidget);
    expect(find.text(noun.ar),findsNothing);
    await tap(find.widgetWithText(OutlinedButton,noun.word));
    expect(academyLastAnswer(l,'picture',noun.word),isTrue);
    await tap(find.text('تدرّب على أداة التعريف'));
    expect(find.text(noun.singular),findsNothing);
    await tap(find.widgetWithText(OutlinedButton,noun.article=='der'?'die':'der'));
    expect(academyLastAnswer(l,'picture_article',noun.word),isFalse);
    await tap(find.text('التالي'));
    expect(tester.widget<AcademyPictureArt>(find.byType(AcademyPictureArt)).word,academyPictureWords[1]);
    expect(l.attempted,0);
    expect(tester.takeException(),isNull);
  });
}
