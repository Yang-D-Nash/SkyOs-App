// Compare fixed short-answer constraints. Free replies stay available for human review.
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { createHash } from 'node:crypto';
const read = file => readFileSync(new URL(file,import.meta.url));
const raw = read('phase04-chi-tuning.json');
const { runs, hash, followHash, selected } = JSON.parse(read('../../docs/academy/godai-phase04-chi-tuning.json'));
assert.equal(createHash('sha256').update(raw).digest('hex'),hash);
const tasks = JSON.parse(raw);
const follow = read('phase04-chi-follow.json');
assert.equal(createHash('sha256').update(follow).digest('hex'),followHash);
tasks.follow = JSON.parse(follow);
const normalize = s => s.trim().toLowerCase().replace(/[.!]$/,'');
const seen = new Set();
const buckets = new Map();
for (const {variant,seed,split,answers} of runs) {
  const key = split + ':' + variant;
  assert(!seen.has(key + ':' + seed));
  seen.add(key + ':' + seed);
  assert.equal(answers.length,tasks[split].length);
  if(split !== 'tune') assert([selected,'base-greedy','focus-greedy'].includes(variant));
  const stats = buckets.get(key) ?? {exact:0,normalized:0,total:0,first:[],incomplete:0};
  buckets.set(key,stats);
  answers.forEach(([answer,first,elapsed,n,out,eos],i) => {
    assert(n>0 && n<=768 && out<=192 && first<=elapsed);
    if(!answer || !eos) stats.incomplete++;
    if(first>=0) stats.first.push(first);
    const [,expected,context] = tasks[split][i];
    if(['live','follow'].includes(split) && [0,1,3].includes(i)) return; // acknowledgement only
    // Hold #11 includes history as well as an open-ended summary rubric.
    if(context==='free' || (split==='hold' && i===10)) return;
    stats.total++;
    stats.exact += Number(answer === expected);
    stats.normalized += Number(normalize(answer)===normalize(expected));
  });
}
for(const variant of ['base-greedy','compact-greedy','focus-greedy']) {
  for(const split of Object.keys(tasks)) assert(seen.has(split+':'+variant+':42'));
}
for(const variant of ['base-cool','compact-cool','base-balanced','compact-balanced']) {
  for(const seed of [42,137,701]) assert(seen.has('tune:'+variant+':'+seed));
}
assert.equal(seen.size,24);
for (const [k,{first,...s}] of buckets) {
  first.sort((a,b)=>a-b);
  const mid = (first.length-1)/2;
  console.log(k, {...s,medianFirstMs:(first[Math.floor(mid)]+first[Math.ceil(mid)])/2});
}
