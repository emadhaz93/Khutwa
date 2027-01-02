import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'phrases.dart';

class Exercise {
  Exercise(Map<String,dynamic> m):kind=m['kind'],question=m['q'],german=m['de'],
    answer=m['answer'],why=m['why'],solution=m['solution'],usage=m['usage'],
    options=List<String>.from(m['opts']??[]),aliases=List<String>.from(m['aliases']??[]);
  final String kind,question,answer,why;
  final String? german, solution, usage;
  final List<String> options,aliases;
  static String normalize(String value)=>value.trim().toLowerCase()
    .replaceAll(RegExp(r'[.,!?،؟]'),'').replaceAll(RegExp(r'\s+'),' ');
  // Keyboard substitutions are one-way. In particular, schon is not schön.
  bool accepts(String value) {
    final input=normalize(value);
    for(final allowed in [answer,...aliases]) {
      final target=normalize(allowed);
      if(input==target) return true;
      if(kind=='write') {
        final pattern=RegExp.escape(target).replaceAll('ä','(?:ä|ae)').replaceAll('ö','(?:ö|oe)')
          .replaceAll('ü','(?:ü|ue)').replaceAll('ß','(?:ß|ss)');
        if(RegExp('^$pattern\$').hasMatch(input)) return true;
      }
    }
    return false;
  }
}

class Mission {
  Mission(Map<String,dynamic> m):task=m['task'],model=m['model'],other=m['other'],
    translation=m['translation']??'',why=m['why'];
  final String task,model,other,translation,why;
}
// Meanings in the context of this course, not literal word-for-word glosses.
const _courseMeanings=<String,String>{
  'dazu':'معه أو إلى جانبه، مثل الخبز مع الشوربة',
  'zum Mitnehmen':'لأخذه معي خارج المطعم',
  'die Fahrkarte':'تذكرة سفر أو مواصلات',
  'das Gleis':'مسار القطار في المحطة',
  'geradeaus':'مباشرة إلى الأمام',
  'die Schmerzen':'الآلام',
  'anrufen':'يتّصل بشخص هاتفيًا',
  'verschieben':'يؤجّل الموعد أو ينقله إلى وقت آخر',
  'absagen':'يلغي الموعد',
  'die Rückerstattung':'استرداد المبلغ المدفوع',
  'sich wenden an':'يتواصل مع شخص أو جهة لطلب المساعدة',
  'laut':'بحسب مصدر، مثل بحسب التقرير',
  'der Antrag':'طلب رسمي',
  'nahelegen':'يوحي بشيء دون أن يثبته',
  'die Stichprobe':'عيّنة من مجموعة أكبر للدراسة',
  'warten':'يصون جهازًا، وليس ينتظر في هذا السياق',
  'kaum':'بالكاد، أو من المستبعد حسب السياق',
  'mitnichten':'ليس كذلك إطلاقًا',
  'zu kurz greifen':'لا يقدّم تفسيرًا كافيًا',
  'die Auslastung':'نسبة استخدام السعة المتاحة',
  'geschweige denn':'فما بالك بـ، بعد نفي شيء أسهل',
};
List<String> _coursePair(List<dynamic> raw){
  final pair=List<String>.from(raw);
  if(pair.length>=2)pair[1]=_courseMeanings[pair.first]??pair[1];
  return pair;
}
class Unit {
  Unit(Map<String,dynamic> m): id=m['id'],context=m['context']??'',soundTip=m['soundTip']??'',mission=Mission(m['mission']),level=m['level'],kind=m['kind'],title=m['title'],subtitle=m['subtitle'],goal=m['goal'],art=m['art'],grammar=m['grammar']??'',words=(m['words'] as List).map((w)=>_coursePair(w as List)).toList(),pairs=(m['pairs'] as List? ?? []).map((w)=>List<String>.from(w)).toList(),steps=(m['steps'] as List).map((e)=>Exercise(Map<String,dynamic>.from(e))).toList();
  final String id,level,kind,title,subtitle,goal,grammar,context,soundTip;
  final Mission mission;
  List<String> get readingLines => pairs.first.first.split(
    RegExp(r'(?<=[.!?])\s+|(?<=[.!?]“)\s+'));
  final String? art;
  final List<List<String>> words,pairs;
  final List<Exercise> steps;
  int get threshold=>(steps.length*.8).ceil();
  String get image {
    if (id == 'cafe') return 'assets/art/lina-cafe.webp';
    if (id == 'greetings') return 'assets/art/lina-greetings.webp';
    return 'assets/art/${art ?? '$level-01.webp'}';
  }
}
class DueItem {
  const DueItem(this.unit,this.index,this.stage,this.due);
  final String unit;
  final int index,stage;
  final String due;
  String get key=>'$unit:$index';
  Map<String,dynamic> toJson()=>{'unit':unit,'index':index,'stage':stage,'due':due};
  factory DueItem.fromJson(Map<String,dynamic> m)=>DueItem(m['unit'],m['index'],m['stage'],m['due']);
}
class Learning {
  Learning(this.units,this.prefs){
    try{
      final raw=jsonDecode(prefs.getString('studio.learning.v1')??'{}') as Map<String,dynamic>;
      completed.addAll(Map<String,int>.from(raw['completed']??{}));
      days.addAll((raw['days'] as Map? ?? {}).map((k,v)=>MapEntry(k.toString(),Set<String>.from(v))));
      reviews.addAll((raw['reviews'] as Map? ?? {}).map((k,v)=>MapEntry(k.toString(),DueItem.fromJson(Map<String,dynamic>.from(v)))));
      conversations.addAll(Map<String,int>.from(raw['conversations']??{}));
      cards.addAll((raw['cards'] as Map? ?? {}).map((k,v)=>MapEntry(k.toString(),Map<String,dynamic>.from(v))));
      drafts.addAll((raw['drafts'] as Map? ?? {}).map((k,v)=>MapEntry(k.toString(),Map<String,dynamic>.from(v))));
      challenges.addAll(Map<String,int>.from(raw['challenges']??{}));
      favorites.addAll(List<String>.from(raw['favorites']??[]));
      // A damaged optional session must never erase an otherwise valid profile.
      final pending = raw['challengeDrafts'];
      if (pending is Map) {
        for (final entry in pending.entries) {
          if (entry.key is String && entry.value is Map<String, dynamic>) {
            challengeDrafts[entry.key as String] = entry.value as Map<String, dynamic>;
          }
        }
      }
      final wrong = raw['lastWrong'];
      if (wrong is Map) {
        for (final entry in wrong.entries) {
          if (entry.key is String && entry.value is String && reviews.containsKey(entry.key)) {
            lastWrong[entry.key as String] = entry.value as String;
          }
        }
      }
      final inProgress = raw['dialogueDrafts'];
      if (inProgress is Map) {
        for (final entry in inProgress.entries) {
          final v = entry.value;
          if (entry.key is String && v is List && v.every((x) => x is int)) {
            dialogueDrafts[entry.key as String] = List<int>.from(v);
          }
        }
      }
      final saved = raw['replyCards'];
      if (saved is Map) {
        for (final entry in saved.entries) {
          final v = entry.value;
          if (entry.key is String && v is List && v.length==2 && v.every((x) => x is String)) {
            replyCards[entry.key as String] = List<String>.from(v);
          }
        }
      }
      name=raw['name'] as String? ?? '';level=levels.contains(raw['level'])?raw['level']:'A1';
      goal=(raw['goal'] is int && [1,2,3].contains(raw['goal']))?raw['goal']:1;
      nativeLanguage=const ['ar','en','de','tr','fr','es','other'].contains(raw['nativeLanguage'])?raw['nativeLanguage'] as String:'ar';
      learningPurpose=const ['life','work','study','travel','exam'].contains(raw['learningPurpose'])?raw['learningPurpose'] as String:'life';
      dailyMinutes=const [5,10,15,20,30].contains(raw['dailyMinutes'])?raw['dailyMinutes'] as int:[5,10,15][goal-1];
      final focus=raw['focusSkills'];
      if(focus is List)focusSkills=focus.whereType<String>().where(const ['talk','listen','pronounce','read','write'].contains).toSet();
      started=raw['started']==true;attempted=raw['attempted'] as int? ?? 0;correct=raw['correct'] as int? ?? 0;
    }catch(_){challengeDrafts.clear();lastWrong.clear();completed.clear();days.clear();reviews.clear();dialogueDrafts.clear();replyCards.clear();conversations.clear();cards.clear();drafts.clear();challenges.clear();favorites.clear();}
  }
  static const levels=['A1','A2','B1','B2','C1','C2'];
  final List<Unit> units;
  final SharedPreferences prefs;
  final completed=<String,int>{};
  final days=<String,Set<String>>{};
  final reviews=<String,DueItem>{};
  final conversations=<String,int>{};
  // [current turn, ...choice indices]. Never store recordings or transcripts.
  final dialogueDrafts=<String,List<int>>{};
  final replyCards=<String,List<String>>{};
  final cards=<String,Map<String,dynamic>>{};
  final drafts=<String,Map<String,dynamic>>{};
  final challenges=<String,int>{};
  final challengeDrafts = <String,Map<String,dynamic>>{};
  final lastWrong = <String,String>{};
  final favorites=<String>{};
  String name='',level='A1';
  int goal=1,attempted=0,correct=0;
  String nativeLanguage='ar',learningPurpose='life';
  int dailyMinutes=5;
  Set<String> focusSkills={'talk'};
  bool started=false;
  static Future<Learning> load() async {
    final content=await rootBundle.loadString('assets/curriculum.json');
    final data=jsonDecode(content) as List;
    return Learning(data.map((m)=>Unit(Map<String,dynamic>.from(m))).toList(),await SharedPreferences.getInstance());
  }
  static String date(DateTime d)=>'${d.year.toString().padLeft(4,'0')}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';
  List<Unit> forLevel(String l,{bool reading=false})=>units.where((u)=>u.level==l&&(reading?u.kind!='lesson':u.kind=='lesson')).toList();
  Unit? byId(String id){for(final u in units){if(u.id==id)return u;}return null;}
  // Map order survives our JSON round-trip. The most recently checked
  // lesson takes precedence over the first unfinished lesson in the level.
  Unit nextIn(String band) {
    final list = forLevel(band);
    for (final id in drafts.keys.toList().reversed) {
      final u = byId(id);
      if (u != null && u.level == band && u.kind == 'lesson' && draft(u) != null) return u;
    }
    return list.firstWhere((u) => !completed.containsKey(u.id), orElse: () => list.first);
  }
  Unit get next => nextIn(level);
  int get lessonCount => units.where((u) => u.kind == 'lesson' && completed.containsKey(u.id)).length;
  int lessonsOn(DateTime day) => (days[date(day)] ?? const <String>{})
      .where((id) => byId(id)?.kind == 'lesson').length;

  int get today => lessonsOn(DateTime.now());
  int get streak {var d=DateTime.now();if(!days.containsKey(date(d)))d=DateTime(d.year,d.month,d.day-1);var n=0;while((days[date(d)]?.isNotEmpty??false)&&n<3650){n++;d=DateTime(d.year,d.month,d.day-1);}return n;}
  List<DueItem> get scheduled {
    final valid = reviews.values.where((r) =>
      r.index >= 0 && r.index < (byId(r.unit)?.steps.length ?? 0) &&
      r.stage >= 0 && r.stage <= 4 && DateTime.tryParse(r.due) != null).toList();
    valid.sort((a,b) {
      final day = a.due.compareTo(b.due);
      return day != 0 ? day : a.key.compareTo(b.key);
    });
    return valid;
  }

  List<DueItem> due([DateTime? now]) {
    final today = date(now ?? DateTime.now());
    return scheduled.where((r) => r.due.compareTo(today) <= 0).toList();
  }
  Future<void> save() async {final success=await prefs.setString('studio.learning.v1',jsonEncode({'completed':completed,'days':days.map((k,v)=>MapEntry(k,v.toList())),'reviews':reviews.map((k,v)=>MapEntry(k,v.toJson())),'conversations':conversations,'dialogueDrafts':dialogueDrafts,'replyCards':replyCards,'cards':cards,'drafts':drafts,'challenges':challenges,'challengeDrafts':challengeDrafts,'lastWrong':lastWrong,'favorites':favorites.toList(),'name':name,'level':level,'goal':goal,'nativeLanguage':nativeLanguage,'learningPurpose':learningPurpose,'dailyMinutes':dailyMinutes,'focusSkills':focusSkills.toList(),'started':started,'attempted':attempted,'correct':correct}));if(!success)throw StateError('Could not save progress');}
  void record(Unit u, int index, bool right, {DateTime? now, String? answer}) {
    attempted++;
    if (right) correct++;
    final key = '${u.id}:$index';
    final old = reviews[key];
    final d = now ?? DateTime.now();
    if (!right) {
      reviews[key] = DueItem(u.id,index,0,date(d));
      if (answer != null && answer.trim().isNotEmpty) {
        lastWrong[key] = String.fromCharCodes(answer.trim().runes.take(180));
      } else {
        lastWrong.remove(key);
      }
    } else if (old != null) {
      final stage = math.min(4, math.max(0,old.stage) + 1);
      final next = DateTime(d.year,d.month,d.day + [0,1,3,7,14][stage]);
      reviews[key] = DueItem(u.id,index,stage,date(next));
    }
  }

  List<WordCard> get allWords {
    // A word introduced in a daily recall session can join the same
    // review queue before its full lesson is completed. Keep canonical IDs.
    final lessonWords = units.expand((u)=>[
      for(var i=0;i<u.words.length;i++)
        if(completed.containsKey(u.id)||cards.containsKey('${u.id}:$i'))
          WordCard('${u.id}:$i',u.words[i][0],u.words[i][1]),
    ]);
    final replies = replyCards.entries.map((r)=>WordCard(r.key,r.value[0],r.value[1]));
    final guide = <WordCard>[];
    for (final group in phraseGroups) {
      for (final p in group.phrases.asMap().entries) {
        final id = '${group.id}:${p.key}';
        if (favorites.contains(id)) {
          guide.add(WordCard('guide:$id', p.value.first, p.value.last));
        }
      }
    }
    return [...replies, ...guide, ...lessonWords];
  }

  String cardDate(WordCard word) {
    final due = cards[word.id]?['due'];
    return due is String && DateTime.tryParse(due) != null ? due : '';
  }
  List<WordCard> wordsDue([DateTime? now]){
    final today=date(now??DateTime.now());
    return allWords.where((w)=>cardDate(w).compareTo(today)<=0).toList();
  }
  /// Observable scheduling states, not a measure of language mastery.
  ({int fresh,int missed,int due,int later}) memoryOverview([DateTime? now]){
    final today=date(now??DateTime.now());
    int fresh=0,missed=0,due=0,later=0;
    for(final word in allWords){
      final scheduled=cardDate(word);
      if(scheduled.isEmpty){fresh++;}
      else if(scheduled.compareTo(today)>0){later++;}
      else if(cards[word.id]?['stage']==0){missed++;}
      else{due++;}
    }
    return (fresh:fresh,missed:missed,due:due,later:later);
  }
  /// Short due-only recall batch; missed cards precede overdue and new cards.
  List<WordCard> memoryBatch({required int limit,DateTime? now}){
    if(limit<=0)return [];
    final due=wordsDue(now);
    int priority(WordCard w){
      final stage=cards[w.id]?['stage'];
      return stage==0&&cardDate(w).isNotEmpty?0:cardDate(w).isNotEmpty?1:2;
    }
    due.sort((a,b){
      final rank=priority(a).compareTo(priority(b));
      if(rank!=0)return rank;
      final day=cardDate(a).compareTo(cardDate(b));
      return day!=0?day:a.id.compareTo(b.id);
    });
    return due.take(limit).toList(growable:false);
  }
  void rate(WordCard word,bool known,{DateTime? now}){
    final stage=known?math.min(4,(cards[word.id]?['stage'] as int? ?? 0)+1):0;
    final d=now??DateTime.now();
    cards[word.id]={'stage':stage,'due':date(DateTime(d.year,d.month,d.day+[0,1,3,7,14][stage]))};
  }
  void finishConversation(String id,int score){conversations[id]=math.max(conversations[id]??0,score);}
  Map<String,dynamic>? draft(Unit u) =>
      _validated(drafts[u.id], u.steps, requireMatch:false);

  Map<String,dynamic>? _validated(Map<String,dynamic>? d, List<Exercise> steps,
      {bool requireMatch=true}) {
    if (d==null) return null;
    final at=d['at'],score=d['score'],checked=d['checked'];
    if(at is! int||at<0||at>=steps.length||score is! int||checked is! bool||score<0||score>at+(checked?1:0))return null;
    final j=d['journal'];
    if(j is! List||j.length!=at+(checked?1:0))return null;
    if(j.any((v)=>v is! Map||['answer','expected','why','right'].any((k)=>v[k] is! String)))return null;
    if(j.where((v)=>v['right']=='yes').length!=score)return null;
    if (requireMatch) {
      for (int i=0; i<j.length; i++) {
        final step=steps[i],row=j[i] as Map;
        if (row['expected']!=(step.solution??step.answer) || row['right']!=(step.accepts(row['answer'] as String)?'yes':'no')) {
          return null;
        }
      }
    }
    return d;
  }

  // Store the chosen questions as well as the answers. Solving a due item
  // changes the priority queue and must not change an unfinished challenge.
  List<DueItem>? pinnedQuestions(String key) {
    if (challenges.containsKey(key)) return null;
    final draft = challengeDrafts[key];
    final refs = draft?['refs'];
    if (refs is! List || refs.length != 5) return null;
    final band = key.split(':').last;
    final items = <DueItem>[];
    final steps = <Exercise>[];
    final seen = <String>{};
    for (final ref in refs) {
      if (ref is! Map || ref['unit'] is! String || ref['index'] is! int) return null;
      final unit = byId(ref['unit'] as String);
      final index = ref['index'] as int;
      if (unit == null || unit.level != band || index < 0 || index >= unit.steps.length) return null;
      final item = DueItem(unit.id,index,0,key.split(':').first);
      if (!seen.add(item.key)) return null;
      items.add(item);
      steps.add(unit.steps[index]);
    }
    return _validated(draft,steps)==null ? null : items;
  }

  Map<String,dynamic>? activeChallenge(String key) =>
      pinnedQuestions(key) == null ? null : challengeDrafts[key];

  List<DueItem> startChallenge([DateTime? now]) {
    final day = now ?? DateTime.now();
    final key = challengeKey(day);
    challengeDrafts.removeWhere((k,_) => !k.startsWith('${date(day)}:'));
    if (challenges.containsKey(key)) return [];
    final resumed = pinnedQuestions(key);
    if (resumed != null) return resumed;
    final items = dailyChallenge(day);
    if (items.length != 5) return [];
    challengeDrafts[key] = {
      'at':0, 'checked':false, 'score':0, 'journal':[], 'order':[],
      'refs':[for (final item in items) {'unit':item.unit,'index':item.index}],
    };
    return items;
  }

  String challengeKey([DateTime? now])=>'${date(now??DateTime.now())}:$level';
  List<DueItem> dailyChallenge([DateTime? now]){
    final pinned = pinnedQuestions(challengeKey(now));
    if (pinned != null) return pinned;
    final d=date(now??DateTime.now());
    final pool=forLevel(level).expand((u)=>List.generate(u.steps.length,(i)=>DueItem(u.id,i,0,d))).toList();
    if(pool.isEmpty)return [];
    final seed=('$d:$level').codeUnits.fold<int>(0,(a,b)=>(a*31+b)&0x7fffffff);
    final start=seed%pool.length;
    final rotated=[...pool.skip(start),...pool.take(start)];
    final prioritized=due(now).where((r)=>byId(r.unit)?.level==level);
    final seen=<String>{};
    return [...prioritized,...rotated.where((r)=>completed.containsKey(r.unit)),...rotated].where((r)=>seen.add(r.key)).take(5).toList();
  }
  bool finishChallenge(String key,int score){
    if(challenges.containsKey(key)||score<0||score>5)return false;
    challenges[key]=score;challengeDrafts.remove(key);return true;
  }
  bool finish(Unit u,int score,{DateTime? now}){if(score<u.threshold)return false;completed[u.id]=math.max(completed[u.id]??0,score);(days[date(now??DateTime.now())]??=<String>{}).add(u.id);return true;}
}

class WordCard {const WordCard(this.id,this.german,this.arabic);final String id,german,arabic;}
