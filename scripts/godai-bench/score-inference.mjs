// Scores only the fixed, short-answer fixtures. Not a semantic evaluator.
import { readFileSync } from 'node:fs';
import assert from 'node:assert/strict';

const read = file => JSON.parse(readFileSync(new URL(file, import.meta.url), 'utf8'));
const report = read('../../docs/academy/godai-phase04-inference.json');
const normalize = text => text.trim().toLowerCase().replace(/[.!]$/, '').replace(/,\s*/g, ',');
function score(label, answers, cases) {
  assert.equal(answers.length, cases.length);
  const hits = transform => answers.filter((answer, i) =>
    transform(answer) === transform(cases[i].expected)).length;
  console.log(label, { cases: cases.length, exact: hits(s => s.trim()), normalized: hits(normalize) });
}
for (const [name, rows] of Object.entries(report.onnx)) {
  const cases = read('./' + name + '.json');
  assert.equal(rows.length, cases.length * 3);
  for (const [j, temp] of [0.7, 0, 0.3].entries()) {
    const answers = cases.map((_, i) => {
      const row = rows[i * 3 + j];
      assert.equal(row[0], temp);
      return row[1];
    });
    score(name + ' T=' + temp, answers, cases);
  }
}
for (const [name, answers] of Object.entries(report.gguf)) {
  score(name, answers, read('./phase04-inference.json'));
}
