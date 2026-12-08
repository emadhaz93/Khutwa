const assert=require("node:assert/strict");
const K=require("./engine.js");
const s=K.fresh(),l=K.lessons[0],d="2026-12-08";
assert.equal(K.lessons.length,3);
assert.equal(K.lessons.reduce((n,l)=>n+l.steps.length,0),15);
for(const l of K.lessons){assert.equal(l.steps.length,5);for(const q of l.steps){assert(K.correct(q,q.answer));if(q.kind==="choose"||q.kind==="listen")assert(q.opts.includes(q.answer));if(q.kind==="order")assert.deepEqual(q.answer.split(" ").sort(),[...q.opts].sort())}}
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
