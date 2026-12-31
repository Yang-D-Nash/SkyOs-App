// Manual decisions are one-based; never infer semantic correctness from keywords.
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { createHash } from 'node:crypto';

const read = file => readFileSync(new URL(file, import.meta.url), 'utf8');
const runs = JSON.parse(read('../../docs/academy/godai-phase04-hybrids.json'));
const pins = JSON.parse(read('hybrid-host-pins.json'));
const rows = runs.fixtures.flatMap(({file, sha256}) => {
  const data = read(file);
  assert.equal(createHash('sha256').update(data).digest('hex'), sha256);
  return JSON.parse(data);
});
assert.equal(rows.length, 30);
const normal = s => s.trim().toLowerCase().replace(/[.!]$/, '').replace(/,\s*/g, ',');
const median = values => {
  const sorted = values.slice().sort((a,b) => a-b);
  return sorted[Math.floor(sorted.length/2)];
};
for (const pin of pins) {
  const { answers, review, peakBytes } = runs.models[pin.arch];
  assert.equal(answers.length, rows.length);
  assert.equal(new Set(review).size, review.length);
  assert(review.every(i => Number.isInteger(i) && i >= 1 && i <= rows.length));
  assert(answers.every(a => a.output <= 192 && a.input <= 768 && a.elapsedMs >= a.firstMs));
  const short = answers.slice(0,24);
  const hits = fn => short.filter((a,i) => fn(a.text) === fn(rows[i].expected)).length;
  console.log(pin.arch, {
    exact:hits(s => s), normalized:hits(normal),
    short:review.filter(i => i <= 24).length, dialogue:review.filter(i => i > 24).length,
    incomplete:answers.filter(a => !a.eos || !a.text).length,
    peakMiB:Math.round(peakBytes/1048576),
    medianFirstMs:median(answers.slice(1).map(a => a.firstMs)),
    medianTotalMs:median(answers.slice(1).map(a => a.elapsedMs))
  });
}
