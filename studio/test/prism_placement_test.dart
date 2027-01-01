import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio/main.dart';

void main(){
  testWidgets('English placement instructions and German questions stay distinct',(tester)async{
    await tester.pumpWidget(const MaterialApp(home:PrismPlacementPage(language:'en')));
    await tester.pumpAndSettle();
    expect(find.text('Placement check'),findsOneWidget);
    expect(find.text(prismPlacementItems.first.prompt),findsOneWidget);
    final skip=find.text("I don't know");
    for(var i=0;i<4;i++){
      await tester.ensureVisible(skip);await tester.tap(skip);await tester.pumpAndSettle();
    }
    expect(find.text('A1'),findsOneWidget);
    expect(find.text('0 / 4 correct answers'),findsOneWidget);
    expect(find.text('4 questions skipped'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
  test('setup localization covers six languages with safe fallback',(){
    expect(prismSetupText('ar','التالي'),'التالي');
    expect(prismSetupText('en','التالي'),'Next');
    expect(prismSetupText('fr','التالي'),'Suivant');
    expect(prismSetupText('de','التالي'),'Weiter');
    expect(prismSetupText('tr','التالي'),'İleri');
    expect(prismSetupText('es','التالي'),'Siguiente');
    expect(prismSetupText('other','التالي'),'Next');
    for(final locale in ['ar','en','fr','de','tr','es']){
      for(var i=0;i<6;i++){expect(prismSetupBand(locale,i),isNotEmpty);}
    }
  });
  testWidgets('wheel supports drag and accessible arrow selection',(tester)async{
    var selected='A1';
    await tester.pumpWidget(MaterialApp(home:Scaffold(body:StatefulBuilder(builder:(context,setState)=>PrismWheel(
      values:const ['A1','A2','B1','B2','C1','C2'],labels:const ['A1','A2','B1','B2','C1','C2'],
      value:selected,onChanged:(v)=>setState(()=>selected=v),
    )))));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('الخيار التالي'));await tester.pumpAndSettle();
    expect(selected,'A2');
    await tester.drag(find.byType(ListWheelScrollView),const Offset(0,-100));await tester.pumpAndSettle();
    expect(['B1','B2','C1','C2'],contains(selected));
    expect(tester.takeException(),isNull);
  });
  test('written starting-level screening is complete and conservative',(){
    final correct=prismPlacementItems.map((q)=>q.correct).toList();
    expect(correct.length,12);
    expect(prismPlacementBand(correct),'B2');
    expect(prismPlacementBand(correct.take(11).toList()),isNull);
    expect(prismPlacementBand([...correct.take(11),99]),isNull);
    for(int block=0;block<3;block++){
      final answers=List<int>.of(correct);
      for(int i=block*4;i<block*4+2;i++){answers[i]=(correct[i]+1)%3;}
      expect(prismPlacementBand(answers),['A1','A2','B1'][block]);
    }
    expect(prismPlacementItems.every((q)=>q.options.toSet().length==3&&q.correct>=0&&q.correct<3),isTrue);
  });
  test('adaptive screening stops after the first weak block',(){
    final answers=prismPlacementItems.map((i)=>i.correct).toList();
    expect(prismPlacementAdaptiveBand(answers.take(3).toList()),isNull);
    expect(prismPlacementAdaptiveBand(answers.take(4).toList()),isNull);
    final wrong=answers.take(4).map((i)=>(i+1)%3).toList();
    expect(prismPlacementAdaptiveBand(wrong),'A1');
    expect(prismPlacementAdaptiveBand([-1,-1,-1,-1]),'A1');
    expect(prismPlacementAdaptiveBand([-2,-1,-1,-1]),isNull);
    expect(prismPlacementAdaptiveBand(answers),'B2');
  });
  testWidgets('screening returns a recommendation only after explicit acceptance',(tester)async{
    tester.view.physicalSize=const Size(360,768);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    String? chosen;
    await tester.pumpWidget(MaterialApp(home:Builder(builder:(context)=>Scaffold(
      body:TextButton(onPressed:()async{
        chosen=await Navigator.push<String>(context,MaterialPageRoute(builder:(_)=>const Directionality(
          textDirection:TextDirection.rtl,child:PrismPlacementPage())));
      },child:const Text('Open screening')),
    ))));
    await tester.tap(find.text('Open screening'));await tester.pumpAndSettle();
    expect(tester.widget<PrismAction>(find.byType(PrismAction)).onTap,isNull);
    for(final item in prismPlacementItems){
      final option=find.text(item.options[item.correct]);
      if(option.evaluate().isEmpty)await tester.scrollUntilVisible(option,120);
      await tester.ensureVisible(option);await tester.pumpAndSettle();
      await tester.tap(option);await tester.pumpAndSettle();
      final next=find.text('التالي');
      if(next.evaluate().isEmpty)await tester.scrollUntilVisible(next,120);
      await tester.ensureVisible(next);await tester.pumpAndSettle();
      expect(next.hitTestable(),findsOneWidget);
      await tester.tap(next);await tester.pumpAndSettle();
      expect(tester.takeException(),isNull);
    }
    expect(chosen,isNull);
    expect(find.text('B2'),findsOneWidget);
    final accept=find.text('اعتمد المستوى المقترح');
    if(accept.evaluate().isEmpty)await tester.scrollUntilVisible(accept,120);
    await tester.ensureVisible(accept);await tester.pumpAndSettle();
    await tester.tap(accept);await tester.pumpAndSettle();
    expect(chosen,'B2');
    expect(find.text('Open screening'),findsOneWidget);
    await tester.tap(find.text('Open screening'));await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));await tester.pumpAndSettle();
    expect(chosen,isNull);
  });

}
