// Compare identical fixtures, not a general intelligence score. No inference or external IO.
import { readFileSync } from 'node:fs';
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';

const read = file => readFileSync(new URL(file, import.meta.url));
const report = JSON.parse(read('../../docs/academy/godai-phase04-models.json'));
const fixtures = report.fixtures.map(({ file, sha256 }) => {
  const bytes = read(file);
  assert.equal(createHash('sha256').update(bytes).digest('hex'), sha256, file);
  return JSON.parse(bytes);
});
const normalize = text => text.trim().toLowerCase().replace(/[.!]$/, '').replace(/,\s*/g, ',');
for (const [model, runs] of Object.entries(report.answers)) {
  assert.equal(runs.length, fixtures.length);
  let exact = 0, normalized = 0, total = 0;
  const manual = [];
  for (const [i, rows] of runs.entries()) {
    assert.equal(rows.length, fixtures[i].length);
    const accepted = report.review[model][i];
    assert.equal(new Set(accepted).size, accepted.length);
    assert(accepted.every(n => Number.isInteger(n) && n >= 1 && n <= rows.length));
    manual.push(accepted.length);
    for (const [j, value] of rows.entries()) {
      assert.equal(typeof value, 'string');
      const { group, expected } = fixtures[i][j];
      if (group === 'free') continue;
      assert.equal(group, 'probe');
      total++;
      exact += Number(value.trim() === expected);
      normalized += Number(normalize(value) === normalize(expected));
    }
  }
  console.log(model, { exact, normalized, total, manualBySet: manual });
}
