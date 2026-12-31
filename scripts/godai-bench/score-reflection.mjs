// Feed the Swift or Kotlin reflection replay to stdin. No model or network calls.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const fixture = readFileSync(new URL('./phase04-reflection.tsv', import.meta.url), 'utf8').trim().split('\n');
const rows = readFileSync(0,'utf8').trim().split('\n');
assert.equal(rows.length, fixture.length);
const counts = new Map();
for (const [i, line] of rows.entries()) {
  const [tier, , , , expected, raw, other] = fixture[i].split('\t');
  const [model, truth, first, final] = line.split(' ');
  assert.equal(model, tier);
  assert.equal(truth, expected);
  const normalize = s => s.trim().replace(/\.$/, '').toLowerCase();
  assert.equal(normalize(first), normalize(raw));
  assert.equal(final, normalize(raw) === normalize(other) ? first : '~');
  for (const key of [model, 'Total']) {
    const tally = counts.get(key) ?? {firstCorrect:0, firstWrong:0, correct:0, wrong:0, open:0};
    tally[first === truth ? 'firstCorrect' : 'firstWrong']++;
    tally[final === '~' ? 'open' : final === truth ? 'correct' : 'wrong']++;
    counts.set(key,tally);
  }
}
console.table(Object.fromEntries(counts));
