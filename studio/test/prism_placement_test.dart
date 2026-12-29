import 'package:flutter_test/flutter_test.dart';
import 'package:studio/main.dart';

void main(){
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
}
