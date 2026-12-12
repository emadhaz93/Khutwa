import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'story_content.dart';

class Exercise {
  Exercise(Map<String,dynamic> m): kind=m['kind'],question=m['q'],german=m['de'],answer=m['answer'],why=m['why'],options=List<String>.from(m['opts']??[]);
  final String kind,question,answer,why;
  final String? german;
  final List<String> options;
  static String normalize(String value)=>value.trim().toLowerCase().replaceAll(RegExp(r'[.,!?،؟]'),'').replaceAll(RegExp(r'\s+'),' ');
  bool accepts(String value)=>normalize(answer)==normalize(value);
}
class Unit {
  Unit(Map<String,dynamic> m): id=m['id'],level=m['level'],kind=m['kind'],title=m['title'],subtitle=m['subtitle'],goal=m['goal'],art=m['art'],grammar=m['grammar']??'',words=(m['words'] as List).map((w)=>List<String>.from(w)).toList(),pairs=(m['pairs'] as List? ?? []).map((w)=>List<String>.from(w)).toList(),steps=(m['steps'] as List).map((e)=>Exercise(Map<String,dynamic>.from(e))).toList();
  final String id,level,kind,title,subtitle,goal,grammar;
  final String? art;
  final List<List<String>> words,pairs;
  final List<Exercise> steps;
  int get threshold=>(steps.length*.8).ceil();
  String get image=>'assets/art/${art??'$level-01.webp'}';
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
  Learning(this.units,this.prefs,{Map<String,dynamic>? backup}){
    try{
      final raw=backup??(jsonDecode(prefs.getString('studio.learning.v1')??'{}') as Map<String,dynamic>);
      completed.addAll(Map<String,int>.from(raw['completed']??{}));
      days.addAll((raw['days'] as Map? ?? {}).map((k,v)=>MapEntry(k.toString(),Set<String>.from(v))));
      reviews.addAll((raw['reviews'] as Map? ?? {}).map((k,v)=>MapEntry(k.toString(),DueItem.fromJson(Map<String,dynamic>.from(v)))));
      conversations.addAll(Map<String,int>.from(raw['conversations']??{}));
      final delivery=raw['deliveryBest'];
      if(delivery is Map){for(final e in delivery.entries){if(e.key is String&&e.value is int&&validDelivery(e.key as String,e.value as int)){deliveryBest[e.key as String]=e.value as int;}else if(backup!=null){throw const FormatException('Delivery result');}}}else if(delivery!=null&&backup!=null){throw const FormatException('Delivery results');}
      cards.addAll((raw['cards'] as Map? ?? {}).map((k,v)=>MapEntry(k.toString(),Map<String,dynamic>.from(v))));
      drafts.addAll((raw['drafts'] as Map? ?? {}).map((k,v)=>MapEntry(k.toString(),Map<String,dynamic>.from(v))));
      challenges.addAll(Map<String,int>.from(raw['challenges']??{}));
      favorites.addAll(List<String>.from(raw['favorites']??[]));
      readingScores.addAll(Map<String,int>.from(raw['readingScores']??{}));
      writingDrafts.addAll(Map<String,String>.from(raw['writingDrafts']??{}));
      // Migrate older standalone preference keys once; the next save records
      // both maps in the same snapshot as the rest of learning progress.
      if(backup==null&&(!raw.containsKey('readingScores')||!raw.containsKey('writingDrafts'))){
        for(final key in prefs.getKeys()){
          if(!raw.containsKey('readingScores')&&key.startsWith('studio.training.read.')){
            final v=prefs.get(key);if(v is int&&v>=0&&v<=3)readingScores[key.substring('studio.training.read.'.length)]=v;
          }
          if(!raw.containsKey('writingDrafts')&&key.startsWith('studio.training.write.')){
            final v=prefs.get(key);if(v is String&&v.length<=3000)writingDrafts[key.substring('studio.training.write.'.length)]=v;
          }
        }
      }
      uiLang=languages.contains(raw['uiLang'])?raw['uiLang']:'ar';teachLang=languages.contains(raw['teachLang'])?raw['teachLang']:'ar';purpose=purposes.contains(raw['purpose'])?raw['purpose']:'daily';minutes=[5,10,15,20].contains(raw['minutes'])?raw['minutes']:10;
      internationalScores.addAll(Map<String,int>.from(raw['internationalScores']??{}));
      storyScores.addAll(Map<String,int>.from(raw['storyScores']??{}));examScores.addAll(Map<String,int>.from(raw['examScores']??{}));methodScores.addAll(Map<String,int>.from(raw['methodScores']??{}));
      targetLang=targets.contains(raw['targetLang'])?raw['targetLang']:'de';
      name=raw['name'] as String? ?? '';level=levels.contains(raw['level'])?raw['level']:'A1';
      goal=(raw['goal'] is int && [1,2,3].contains(raw['goal']))?raw['goal']:1;
      started=raw['started']==true;attempted=raw['attempted'] as int? ?? 0;correct=raw['correct'] as int? ?? 0;
    }catch(_){if(backup!=null)rethrow;completed.clear();days.clear();reviews.clear();conversations.clear();deliveryBest.clear();cards.clear();drafts.clear();challenges.clear();favorites.clear();readingScores.clear();writingDrafts.clear();internationalScores.clear();storyScores.clear();examScores.clear();methodScores.clear();}
  }
  static const languages=['ar','en','fr'];
  static const targets=['de','en','fr'];
  String targetLang='de';
  String get targetLevel=>targetLang=='de'?level:'A1';
  Future<void> selectTarget(String target)async{if(!targets.contains(target))throw ArgumentError.value(target);final previous=targetLang;targetLang=target;try{await save();}catch(_){targetLang=previous;rethrow;}}
  static const purposes=['daily','work','study','exam','travel'];
  String uiLang='ar',teachLang='ar',purpose='daily';int minutes=10;
  final internationalScores=<String,int>{};
  final storyScores=<String,int>{};final examScores=<String,int>{};final methodScores=<String,int>{};
  bool get international=>targetLang!='de'||uiLang!='ar'||teachLang!='ar';
  static const levels=['A1','A2','B1','B2','C1','C2'];
  final List<Unit> units;
  final SharedPreferences prefs;
  final completed=<String,int>{};
  final days=<String,Set<String>>{};
  final reviews=<String,DueItem>{};
  final conversations=<String,int>{};
  final deliveryBest=<String,int>{};
  static const deliveryBounds={'bread':(9,10),'books':(11,12),'station':(11,11)};
  static bool validDelivery(String id,int moves){final bounds=deliveryBounds[id];return bounds!=null&&moves>=bounds.$1&&moves<=bounds.$2;}
  Future<void> saveDelivery(String id,int moves)async{
    if(!validDelivery(id,moves))throw ArgumentError('Delivery result');
    final old=deliveryBest[id];if(old!=null&&old<=moves)return;
    deliveryBest[id]=moves;
    try{await save();}catch(_){if(old==null){deliveryBest.remove(id);}else{deliveryBest[id]=old;}rethrow;}
  }
  final cards=<String,Map<String,dynamic>>{};
  final drafts=<String,Map<String,dynamic>>{};
  final challenges=<String,int>{};
  final favorites=<String>{};
  final readingScores=<String,int>{};
  final writingDrafts=<String,String>{};
  String name='',level='A1';
  int goal=1,attempted=0,correct=0;
  bool started=false;
  static Future<Learning> load() async {
    final content=await rootBundle.loadString('assets/curriculum.json');
    final data=jsonDecode(content) as List;
    return Learning(data.map((m)=>Unit(Map<String,dynamic>.from(m))).toList(),await SharedPreferences.getInstance());
  }
  static String date(DateTime d)=>'${d.year.toString().padLeft(4,'0')}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';
  List<Unit> forLevel(String l,{bool reading=false})=>units.where((u)=>u.level==l&&(reading?u.kind!='lesson':u.kind=='lesson')).toList();
  Unit? byId(String id){for(final u in units){if(u.id==id)return u;}return null;}
  Unit get next {final list=forLevel(level);return list.firstWhere((u)=>!completed.containsKey(u.id),orElse:()=>list.first);}
  int get today=>days[date(DateTime.now())]?.length??0;
  int get streak {var d=DateTime.now();if(!days.containsKey(date(d)))d=DateTime(d.year,d.month,d.day-1);var n=0;while((days[date(d)]?.isNotEmpty??false)&&n<3650){n++;d=DateTime(d.year,d.month,d.day-1);}return n;}
  List<DueItem> due([DateTime? now]) {final today=date(now??DateTime.now());return reviews.values.where((r)=>r.due.compareTo(today)<=0&&(byId(r.unit)?.steps.length??0)>r.index&&r.index>=0).toList()..sort((a,b)=>a.due.compareTo(b.due));}
  Map<String,dynamic> snapshot()=>{'completed':completed,'days':days.map((k,v)=>MapEntry(k,v.toList())),'reviews':reviews.map((k,v)=>MapEntry(k,v.toJson())),'conversations':conversations,'deliveryBest':deliveryBest,'cards':cards,'drafts':drafts,'challenges':challenges,'favorites':favorites.toList(),'readingScores':readingScores,'writingDrafts':writingDrafts,'uiLang':uiLang,'teachLang':teachLang,'targetLang':targetLang,'purpose':purpose,'minutes':minutes,'internationalScores':internationalScores,'storyScores':storyScores,'examScores':examScores,'methodScores':methodScores,'name':name,'level':level,'goal':goal,'started':started,'attempted':attempted,'correct':correct};
  Future<void> save() async {final success=await prefs.setString('studio.learning.v1',jsonEncode(snapshot()));if(!success)throw StateError('Could not save progress');}
  Future<void> saveReading(String id,int score)async{
    final old=readingScores[id];readingScores[id]=math.max(old??0,score);
    try{await save();}catch(_){if(old==null){readingScores.remove(id);}else{readingScores[id]=old;}rethrow;}
  }
  Future<void> saveWriting(String id,String text)async{
    final old=writingDrafts[id];writingDrafts[id]=text;
    try{await save();}catch(_){if(old==null){writingDrafts.remove(id);}else{writingDrafts[id]=old;}rethrow;}
  }
  Future<void> saveInternational(String id,int score)async{final previous=internationalScores[id];internationalScores[id]=math.max(previous??0,score);try{await save();}catch(_){if(previous==null){internationalScores.remove(id);}else{internationalScores[id]=previous;}rethrow;}}
  Future<void> saveStory(String id,int score)async{final episode=storyById(id);if(episode==null||score<0||score>episode.steps.length)throw ArgumentError('Story score');final old=storyScores[id];storyScores[id]=math.max(old??0,score);try{await save();}catch(_){if(old==null){storyScores.remove(id);}else{storyScores[id]=old;}rethrow;}}
  Future<void> saveExam(String id,int score)async{if(!RegExp(r'^(A1|A2|B1|B2|C1|C2)-[12]$').hasMatch(id)||score<0||score>18)throw ArgumentError('Exam score');final old=examScores[id];examScores[id]=math.max(old??0,score);try{await save();}catch(_){if(old==null){examScores.remove(id);}else{examScores[id]=old;}rethrow;}}
  Future<void> saveMethod(String id,int score)async{if(!['de-a1-01','de-a1-02'].contains(id)||score<0||score>8)throw ArgumentError('Method assessment');final old=methodScores[id];methodScores[id]=math.max(old??0,score);try{await save();}catch(_){if(old==null){methodScores.remove(id);}else{methodScores[id]=old;}rethrow;}}
  String exportProgress()=>jsonEncode({'format':'khutwa-progress','version':2,'data':snapshot()});
  Learning inspectProgress(String code){
    if(code.length>2000000)throw const FormatException('Backup too large');
    final root=jsonDecode(code);
    if(root is! Map||root['format']!='khutwa-progress'||![1,2].contains(root['version'])||root['data'] is! Map)throw const FormatException('Unknown backup');
    final raw=Map<String,dynamic>.from(root['data']);
    if(!levels.contains(raw['level'])||![1,2,3].contains(raw['goal'])||raw['name'] is! String||raw['started'] is! bool)throw const FormatException('Profile');
    for(final k in ['completed','days','reviews','conversations','cards','drafts','challenges']){if(raw[k] is! Map)throw const FormatException('Missing data');}
    if(raw['favorites'] is! List||raw['attempted'] is! int||raw['correct'] is! int)throw const FormatException('Missing data');
    if(root['version']==2&&(raw['readingScores'] is! Map||raw['writingDrafts'] is! Map))throw const FormatException('Skills');
    // Old backup codes never included these fields; preserve local skills.
    if(root['version']==1){raw['readingScores']=Map<String,int>.of(readingScores);raw['writingDrafts']=Map<String,String>.of(writingDrafts);}
    // Older exports lack language settings and international-course scores.
    raw.putIfAbsent('uiLang',()=>uiLang);raw.putIfAbsent('teachLang',()=>teachLang);raw.putIfAbsent('purpose',()=>purpose);raw.putIfAbsent('minutes',()=>minutes);raw.putIfAbsent('internationalScores',()=>Map<String,int>.of(internationalScores));
    if(!languages.contains(raw['uiLang'])||!languages.contains(raw['teachLang'])||!purposes.contains(raw['purpose'])||![5,10,15,20].contains(raw['minutes'])||raw['internationalScores'] is! Map)throw const FormatException('Language profile');
    raw.putIfAbsent('targetLang',()=>targetLang);
    if(!targets.contains(raw['targetLang']))throw const FormatException('Target language');
    raw.putIfAbsent('storyScores',()=>Map<String,int>.of(storyScores));
    if(raw['storyScores'] is! Map)throw const FormatException('Story scores');
    raw.putIfAbsent('examScores',()=>Map<String,int>.of(examScores));if(raw['examScores'] is! Map)throw const FormatException('Exam scores');
    raw.putIfAbsent('methodScores',()=>Map<String,int>.of(methodScores));if(raw['methodScores'] is! Map)throw const FormatException('Method scores');
    raw.putIfAbsent('deliveryBest',()=>Map<String,int>.of(deliveryBest));
    if(raw['deliveryBest'] is! Map)throw const FormatException('Delivery results');
    final candidate=Learning(units,prefs,backup:raw);
    if(candidate.methodScores.entries.any((e)=>!['de-a1-01','de-a1-02'].contains(e.key)||e.value<0||e.value>8))throw const FormatException('Method scores');
    if(candidate.examScores.entries.any((e)=>!RegExp(r'^(A1|A2|B1|B2|C1|C2)-[12]$').hasMatch(e.key)||e.value<0||e.value>18))throw const FormatException('Exam scores');
    for(final e in candidate.storyScores.entries){final episode=storyById(e.key);if(episode==null||e.value<0||e.value>episode.steps.length)throw const FormatException('Story score');}
    if(candidate.internationalScores.entries.any((e)=>!e.key.startsWith('intl-')||e.value<0||e.value>3))throw const FormatException('International scores');
    final idPattern=RegExp(r'^[a-z0-9-]{1,80}$');
    if(candidate.readingScores.entries.any((e)=>!idPattern.hasMatch(e.key)||e.value<0||e.value>3)||candidate.writingDrafts.entries.any((e)=>!idPattern.hasMatch(e.key)||e.value.length>3000))throw const FormatException('Skills');
    bool validDate(String s)=>RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(s)&&DateTime.tryParse(s)!=null;
    if(candidate.attempted<0||candidate.correct<0||candidate.correct>candidate.attempted||candidate.name.length>200)throw const FormatException('Stats');
    for(final e in candidate.completed.entries){final u=byId(e.key);if(u==null||e.value<u.threshold||e.value>u.steps.length)throw const FormatException('Lesson');}
    for(final e in candidate.days.entries){if(!validDate(e.key)||e.value.any((id)=>!candidate.completed.containsKey(id)))throw const FormatException('Days');}
    for(final e in candidate.reviews.entries){final r=e.value,u=byId(r.unit);if(e.key!=r.key||u==null||r.index<0||r.index>=u.steps.length||r.stage<0||r.stage>4||!validDate(r.due))throw const FormatException('Review');}
    for(final e in candidate.cards.entries){final d=e.value['due'],stage=e.value['stage'];if(d is! String||!validDate(d)||stage is! int||stage<0||stage>4)throw const FormatException('Card');}
    for(final id in candidate.drafts.keys){final u=byId(id);if(u==null||candidate.draft(u)==null)throw const FormatException('Draft');}
    if(candidate.challenges.values.any((v)=>v<0||v>5)||candidate.conversations.values.any((v)=>v<0||v>100))throw const FormatException('Score');
    return candidate;
  }
  Future<void> restoreProgress(String code)async{
    final c=inspectProgress(code);
    // Store the full replacement before changing the active in-memory state.
    await c.save();
    completed..clear()..addAll(c.completed);days..clear()..addAll(c.days);reviews..clear()..addAll(c.reviews);
    deliveryBest..clear()..addAll(c.deliveryBest);
    conversations..clear()..addAll(c.conversations);cards..clear()..addAll(c.cards);drafts..clear()..addAll(c.drafts);
    challenges..clear()..addAll(c.challenges);favorites..clear()..addAll(c.favorites);
    readingScores..clear()..addAll(c.readingScores);writingDrafts..clear()..addAll(c.writingDrafts);
    storyScores..clear()..addAll(c.storyScores);examScores..clear()..addAll(c.examScores);methodScores..clear()..addAll(c.methodScores);
    internationalScores..clear()..addAll(c.internationalScores);uiLang=c.uiLang;teachLang=c.teachLang;targetLang=c.targetLang;purpose=c.purpose;minutes=c.minutes;
    name=c.name;level=c.level;goal=c.goal;started=c.started;attempted=c.attempted;correct=c.correct;
  }
  void record(Unit u,int index,bool right,{DateTime? now}) {attempted++;if(right)correct++;final key='${u.id}:$index';final old=reviews[key];final d=now??DateTime.now();if(!right){reviews[key]=DueItem(u.id,index,0,date(d));}else if(old!=null){final stage=math.min(4,old.stage+1);reviews[key]=DueItem(u.id,index,stage,date(DateTime(d.year,d.month,d.day+[0,1,3,7,14][stage])));}}
  // Extra practice uses only already completed lessons. It is intentionally
  // independent of spaced-repetition scheduling and completion statistics.
  List<DueItem> practiceQuestions({int limit=5,DateTime? now}){
    final pool=forLevel(level).where((u)=>completed.containsKey(u.id)).expand((u)=>List.generate(u.steps.length,(i)=>DueItem(u.id,i,0,date(now??DateTime.now())))).toList();
    if(pool.isEmpty||limit<=0)return [];
    final today=date(now??DateTime.now());
    final seed=('$today:$level:practice').codeUnits.fold<int>(0,(a,b)=>(a*31+b)&0x7fffffff);
    final start=seed%pool.length;
    return [...pool.skip(start),...pool.take(start)].take(limit).toList();
  }
  List<DueItem> scheduledReviews([DateTime? now]){
    final today=date(now??DateTime.now());
    return reviews.values.where((r)=>r.due.compareTo(today)>0&&r.index>=0&&r.index<(byId(r.unit)?.steps.length??0)).toList()..sort((a,b)=>a.due.compareTo(b.due));
  }
  List<WordCard> wordsDue([DateTime? now]){
    final today=date(now??DateTime.now());
    return units.where((u)=>completed.containsKey(u.id)).expand((u)=>List.generate(u.words.length,(i)=>WordCard('${u.id}:$i',u.words[i][0],u.words[i][1]))).where((w)=>(cards[w.id]?['due'] as String? ?? '').compareTo(today)<=0).toList();
  }
  void rate(WordCard word,bool known,{DateTime? now}){
    final stage=known?math.min(4,(cards[word.id]?['stage'] as int? ?? 0)+1):0;
    final d=now??DateTime.now();
    cards[word.id]={'stage':stage,'due':date(DateTime(d.year,d.month,d.day+[0,1,3,7,14][stage]))};
  }
  void finishConversation(String id,int score){conversations[id]=math.max(conversations[id]??0,score);}
  Map<String,dynamic>? draft(Unit u){
    final d=drafts[u.id];if(d==null)return null;
    final at=d['at'],score=d['score'],checked=d['checked'];
    if(at is! int||at<0||at>=u.steps.length||score is! int||checked is! bool||score<0||score>at+(checked?1:0))return null;
    final j=d['journal'];if(j is! List||j.length!=at+(checked?1:0))return null;
    if(j.any((v)=>v is! Map||['answer','expected','why','right'].any((k)=>v[k] is! String)))return null;
    if(j.where((v)=>v['right']=='yes').length!=score)return null;
    return d;
  }
  String challengeKey([DateTime? now])=>'${date(now??DateTime.now())}:$level';
  List<DueItem> dailyChallenge([DateTime? now]){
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
    challenges[key]=score;return true;
  }
  bool finish(Unit u,int score,{DateTime? now}){if(score<u.threshold)return false;completed[u.id]=math.max(completed[u.id]??0,score);(days[date(now??DateTime.now())]??=<String>{}).add(u.id);return true;}
}

class WordCard {const WordCard(this.id,this.german,this.arabic);final String id,german,arabic;}
