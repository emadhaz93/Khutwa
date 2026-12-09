// Authored Studio lessons are layered on the pinned course, never written into the archive.
const fs = require('node:fs');
const assert = require('node:assert/strict');
const read = name => fs.readFileSync(__dirname + '/content/' + name, 'utf8').trim();
const split = (s, sep, count) => {
  const values = s.split(sep).map(x => x.trim());
  assert.ok(values.every(Boolean) && values.length === count, s);
  return values;
};
function table(name, count) {
  const rows = new Map();
  for (const line of read(name + '.psv').split(/\r?\n/)) {
    const [id, ...data] = split(line, '|', count);
    assert.ok(!rows.has(id), 'Duplicate row ' + id);
    rows.set(id, data);
  }
  return rows;
}
const variants = {
  cafe: ['Bitte einen Kaffee'],
  introduce: ['Aus Jordanien komme ich'],
  numbers: ['Fünf Euro kostet das'],
  time: ['Um acht Uhr komme ich'],
  food: ['Bitte die Rechnung'],
  routine: ['Heute arbeite ich'],
  work: ['In Berlin arbeite ich'],
  health: ['Einen Arzt brauche ich'],
};
const infinitives = {introduce:'يسكن', routine:'ينام', work:'يتعلّم'};
function firstSteps(units) {
  const replies = table('replies',4);
  const blocks = read('first-steps.txt').split(/^@/m).filter(Boolean);
  assert.equal(blocks.length, 13);
  for (const block of blocks) {
    const [id, context, grammar, soundTip, extra, ...lines] = block.trim().split(/\r?\n/);
    const u = units.get(id);
    assert.ok(u && !u.pairs?.length && replies.has(id), id);
    const feedback = lines.pop();
    assert.ok(feedback.startsWith('!') && lines.length >= 5, id);
    Object.assign(u, {context, grammar, soundTip, pairs:lines.map(x => split(x,'|',2))});
    u.words.push(...extra.split('|').map(x => split(x,'=',2)));
    if (id === 'numbers') {
      const seq = 'null eins zwei drei vier fünf sechs sieben acht neun zehn elf zwölf vierzehn fünfzehn zwanzig vierundzwanzig vierzig fünfzig'.split(' ');
      const rank = w => seq.includes(w[0]) ? seq.indexOf(w[0]) : 100;
      u.words.sort((a,b) => rank(a)-rank(b));
    }
    split(feedback.slice(1),'|',u.steps.length).forEach((why,i) => u.steps[i].why = why);
    if (variants[id]) u.steps[2].aliases = variants[id];
    if (infinitives[id]) u.steps[3].q = 'اكتب مصدر الفعل الذي يعني «' + infinitives[id] + '»';
    const [q, ...alternatives] = replies.get(id);
    const reply = u.steps[4];
    reply.q = q;
    reply.opts = reply.opts.map(o => o === reply.answer ? o : alternatives.shift());
    assert.ok(u.words.some(([de]) => de === u.steps[3].answer || de.endsWith(' ' + u.steps[3].answer)), id);
  }
  assert.equal(replies.size,blocks.length);
}
function exercise(m, index) {
  const opts = [m.model, m.other];
  if ((index * 37 % 101) < 50) opts.reverse();
  return {kind:'choose', q:m.task, opts, answer:m.model, why:m.why};
}
function lessons(units) {
  const missions = table('missions',7);
  const cues = table('listening',2);
  assert.equal(cues.size,60);
  assert.equal(missions.size,73);
  let index = 0;
  for (const [key, [goal,task,cloze,translation,other,why]] of missions) {
    const u = units.get(/^\d+$/.test(key) ? 'academy-lesson-' + key : key);
    assert.equal(u.kind, 'lesson');
    if (!u.context) {
      const [cue] = cues.get(key);
      assert.equal(u.steps[0].kind, 'listen');
      u.steps[0].why = cue;
    }
    const parts = /^([^\[\]]*)\[([^\[\]]+)\]([^\[\]]*)$/.exec(cloze);
    assert.ok(parts,cloze);
    const [, before, answer, after] = parts;
    const model = before + answer + after;
    u.goal = goal;
    u.mission = {task, model, translation, other, why};
    const contrast = exercise(u.mission, index++);
    const recall = {kind:'write', de:before + '___' + after, q:'أكمل من الذاكرة بمعنى «' + translation + '»',
                    answer, solution:model, why};
    u.steps.push(contrast, recall);
  }
}
function readings(units) {
  const items = table('reading',6);
  assert.equal(items.size,34);
  let index = 0;
  for (const [key, [goal,task,model,other,why]] of items) {
    const u = units.get('academy-' + (key.startsWith('s') ? 'story-' : 'article-') + key.slice(1));
    const source = u.pairs[0][0];
    for (const quote of [model,other]) assert.ok(source.includes(quote), key + ' ' + quote);
    u.goal = goal;
    u.mission = {task,model,other,why};
    u.steps.push(exercise(u.mission,index++));
  }
}
module.exports = function enrich(source) {
  const units = new Map(source.map(u => [u.id,structuredClone(u)]));
  firstSteps(units);
  lessons(units);
  readings(units);
  const result = [...units.values()];
  assert.equal(new Set(result.map(u => u.goal)).size,107);
  let count = 0;
  for (const u of result) {
    assert.ok(u.mission && u.pairs.length && u.words.length, u.id);
    for (const step of u.steps) {
      count++;
      if (step.opts) assert.equal(new Set(step.opts).size, step.opts.length, u.id);
      if (step.kind === 'choose' || step.kind === 'listen') assert.ok(step.opts.includes(step.answer), u.id);
      if (step.solution) assert.equal(step.de.replace('___', step.answer), step.solution);
      if (step.kind === 'listen' && step.why.includes(' = ')) {
        step.why = 'المعنى بالعربية «' + step.answer + '»';
      }
      if (step.kind === 'choose' && step.why.includes(' = ') && step.q.startsWith('ما معنى')) {
        const term = step.why.split(' = ')[0];
        const example = u.pairs.find(([de]) => de.toLowerCase().includes(term.replace(/^(der|die|das) /,'').toLowerCase()));
        if (example && u.kind === 'lesson') {
          step.why = example[0] + '\n' + example[1];
        } else step.why = 'معنى «' + term + '» هنا «' + step.answer + '».';
      }
    }
  }
  assert.equal(count,693);
  console.log('Validated',count,'activities across',missionsSummary(result));
  return result;
};
function missionsSummary(result) {
  return result.filter(u => u.kind === 'lesson').length + ' lessons and ' +
    result.filter(u => u.kind !== 'lesson').length + ' readings';
}
