import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio/main.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  test('human listening questions resolve to exact bundled recordings',()async{
    final sessions=await const ListeningLibrary().load();
    final bank=HumanVoiceBank(sessions);
    expect(sessions.length,6);
    expect(bank.questions,isNotEmpty);
    expect(bank.questions.map((q)=>q.clip.file).toSet().length,bank.questions.length);
    for(final q in bank.questions){
      expect(q.choices.length,inInclusiveRange(2,3));
      expect(q.choices.toSet().length,q.choices.length);
      expect(q.choices,contains(q.clip.ar));
      expect((await rootBundle.load('assets/${q.clip.file}')).lengthInBytes,greaterThan(1000));
      final matches=sessions.expand((s)=>s.pairs).where((p)=>p['audio']==q.clip.file);
      expect(matches.any((p)=>p['de']==q.clip.de&&p['ar']==q.clip.ar),isTrue);
    }
    expect(bank.match('A sentence that is not in the archive.'),isNull);
  });
  test('reference lookup does not silently match a different German phrase',(){
    final bank=HumanVoiceBank([ListeningSession({
      'title':'Test','subtitle':'','level':'A1','audio':'sound/fsi-1.mp3','art':'',
      'pairs':[
        {'de':'Guten Tag!','ar':'مرحبًا','audio':'sound/fsi-1.mp3'},
        {'de':'Guten Morgen!','ar':'صباح الخير','audio':'sound/fsi-2.mp3'},
      ],
    })]);
    expect(bank.match('  Guten  Tag! ')?.file,'sound/fsi-1.mp3');
    expect(bank.match('Guten Tag?'),isNull);
    expect(bank.match('Guten Abend!'),isNull);
    expect(bank.questions.length,2);
    expect(bank.questions.first.choices.first,'مرحبًا');
  });
}
