const assert=require("node:assert/strict");
const K=require("./engine.js");
const s=K.fresh(),l=K.lessons[0],d="2026-12-08";
assert.equal(K.lessons.length,107);
assert.equal(K.lessons.reduce((n,l)=>n+l.steps.length,0),513);
for(const l of K.lessons){assert(l.steps.length>=3&&l.steps.length<=6);for(const q of l.steps){assert(K.correct(q,q.answer));if(q.kind==="choose"||q.kind==="listen")assert(q.opts.includes(q.answer));if(q.kind==="order")assert.deepEqual(q.answer.split(" ").sort(),[...q.opts].sort())}}
assert.equal(K.finish(s,l,3,d),false);
assert.equal(K.next(s).id,l.id);
assert.equal(K.finish(s,l,4,d),true);
K.finish(s,l,5,d);assert.equal(s.days[d].length,1);
assert.equal(K.streak(s,d),1);assert.equal(K.streak(s,"2026-12-09"),1);assert.equal(K.streak(s,"2026-12-10"),0);
assert.equal(K.next(s).id,"cafe");
K.record(s,l,0,false,d);assert.equal(K.due(s,d).length,1);
K.record(s,l,0,true,d);assert.equal(K.due(s,d).length,0);assert.equal(K.due(s,"2026-12-09").length,1);
K.record(s,l,0,true,"2026-12-09");assert.equal(K.due(s,"2026-12-11").length,0);assert.equal(K.due(s,"2026-12-12").length,1);
assert.deepEqual(K.load(JSON.stringify(s)),s);
assert.deepEqual(K.load("corrupt"),K.fresh());
console.log("PASS: curriculum, mastery, progress, streak, review scheduling and persistence");
assert.equal(new Set(K.lessons.map(l=>l.id)).size,107);
assert.equal(K.metrics(s).completed,1);
assert.equal(K.learnedWords(s).length,3);
assert.equal(K.metrics(s).total,3);
assert.equal(K.metrics(s).accuracy,67);
const word=K.learnedWords(s)[0];assert(K.rateCard(s,word.id,true,d));
assert.equal(s.cards[word.id].due,"2026-12-09");
assert(K.rateCard(s,word.id,false,d));
assert.equal(s.cards[word.id].due,d);
assert.equal(K.rateCard(s,"not-a-word",true,d),false);
const old=K.load(JSON.stringify({version:1,done:s.done,days:s.days,reviews:s.reviews,goal:2}));
assert.equal(old.goal,2);assert.deepEqual(old.attempts,{});assert.equal(old.done.greetings,5);
console.log("PASS: 107 modules, 513 questions, real metrics, vocabulary rating and migration");

assert.equal(K.lessons.filter(l=>l.kind==="lesson").length,73);
assert.equal(K.lessons.filter(l=>l.kind!=="lesson").length,34);
assert.equal(K.listening.length,6);
for(const level of K.levels){
 const ls=K.levelLessons(level,"lesson");
 assert(ls.length>=10,level);
 assert.equal(K.next(s,level).level,level);
}
const integrated=K.fresh();
for(const l of K.lessons){
 assert.equal(K.finish(integrated,l,K.mastery(l)-1,d),false);
 assert.equal(K.finish(integrated,l,l.steps.length,d),true);
 for(const q of l.steps)assert(K.correct(q,q.answer));
}
assert.equal(K.metrics(integrated).completed,107);
assert.equal(K.metrics(integrated).words,433);
assert.equal(K.load(JSON.stringify(integrated)).done["academy-lesson-1"],K.lessons.find(l=>l.id==="academy-lesson-1").steps.length);
console.log("PASS: six accessible levels, integrated reading and correct mastery thresholds");

const daily=K.fresh();K.record(daily,K.lessons[0],0,false,d);
const c=K.dailyChallenge(daily,d,"A1");
assert.equal(c.items.length,5);assert.equal(c.items[0].lesson,"greetings");assert.equal(c.items[0].index,0);
assert.equal(new Set(c.items.map(x=>x.lesson+":"+x.index)).size,5);
assert.deepEqual(K.dailyChallenge(daily,d,"A1"),c);
assert(K.finishChallenge(daily,c,3));assert(!K.finishChallenge(daily,c,5));assert.equal(daily.challenges[c.key].score,3);
assert.equal(K.metrics(daily).completed,0);
assert(K.dailyChallenge(daily,d,"B2").items.every(x=>K.lessons.find(l=>l.id===x.lesson).level==="B2"));
assert(K.toggleFavorite(daily,"phrase-travel-0"));assert(K.load(JSON.stringify(daily)).favorites["phrase-travel-0"]);
assert(!K.toggleFavorite(daily,"phrase-travel-0"));
console.log("PASS: adaptive challenge selection, unique questions, first result protection, no fake mastery and saved phrases");
