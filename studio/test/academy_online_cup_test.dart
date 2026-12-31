import 'package:flutter_test/flutter_test.dart';
import 'package:studio/main.dart';
void main(){
 test('round accepts questions without answers and restores completed score',(){
   final questions=[for(int i=1;i<=3;i++){'position':i,'prompt':'Frage $i','options':['a','b','c']}];
   final r=LinaOnlineRound.parse({'week':'2026-12-28','level':'A1','score':null,'questions':questions});
   expect(r.questions.length,3);
   expect(LinaOnlineRound.parse({'week':'2026-12-28','level':'A1','score':2,'questions':[]}).score,2);
   expect(()=>LinaOnlineRound.parse({'week':'2026-12-28','level':'A1','score':null,'questions':[...questions.take(2),{...questions.last,'answer':1}]}),throwsFormatException);
 });
}
