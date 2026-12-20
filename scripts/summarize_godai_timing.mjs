#!/usr/bin/env node
// Read local debug exports only. Never forwards or prints raw log lines.
import { createReadStream } from 'node:fs';
import { createInterface } from 'node:readline';

const groupPattern = /^(ios|android):(cold|warm)=(.+)$/;
const timingLine = /\bscope=view_model delivery=(stream|complete) feedback_ms=(\d+|-) first_text_ms=(\d+|-) first_source=(delta|final|none) total_ms=(\d+) outcome=(completed|blocked|retryable|failed|cancelled)\s*$/;
const inputs = process.argv.slice(2);
const minSamplesForP95 = 40;
const targetSamplesForP95 = 100;
const emptyGroup = () => ({ records: [], invalid: 0 });

function readMs(value) {
  return value === '-' ? null : Number(value);
}

async function collect(file, group) {
  const lines = createInterface({ input: createReadStream(file), crlfDelay: Infinity });
  for await (const line of lines) {
    if (!line.includes('scope=view_model delivery=')) continue;
    const match = timingLine.exec(line);
    if (!match) { group.invalid++; continue; }
    const [, delivery, rawFeedback, rawText, source, rawTotal, outcome] = match;
    const feedback = readMs(rawFeedback);
    const first = readMs(rawText);
    const total = readMs(rawTotal);
    const valid = [feedback, first, total].every(ms => ms === null || (Number.isSafeInteger(ms) && ms <= total)) &&
      ((source === 'none') === (first === null)) &&
      (source !== 'delta' || delivery === 'stream') &&
      (first === null || (feedback !== null && first >= feedback));
    if (!valid) { group.invalid++; continue; }
    group.records.push({ delivery, feedback, first, source, total, outcome });
  }
}

function percentiles(values) {
  const sorted = values.filter(ms => ms !== null).sort((a, b) => a - b);
  const n = sorted.length;
  const middle = Math.floor(n / 2);
  const median = n === 0 ? null : n % 2 ? sorted[middle] : (sorted[middle - 1] + sorted[middle]) / 2;
  return {
    n,
    min: sorted[0] ?? null,
    p50: median,
    max: sorted[n - 1] ?? null,
    p95: n >= minSamplesForP95 ? sorted[Math.ceil(n * 0.95) - 1] : null,
    p95Evidence: n < minSamplesForP95 ? 'insufficient' : n < targetSamplesForP95 ? 'indicative' : 'target_met',
  };
}

function describe(rows) {
  const completed = rows.filter(row => row.outcome === 'completed');
  const result = {};
  for (const outcome of ['completed', 'blocked', 'retryable', 'failed', 'cancelled']) {
    result[outcome] = rows.filter(row => row.outcome === outcome).length;
  }
  return {
    outcomes: result,
    feedbackMs: percentiles(rows.map(row => row.feedback)),
    completedTotalMs: percentiles(completed.map(row => row.total)),
    completedFirstDeltaMs: percentiles(completed.filter(row => row.source === 'delta').map(row => row.first)),
    completedFirstFinalMs: percentiles(completed.filter(row => row.source === 'final').map(row => row.first)),
    completedWithoutFirstText: completed.filter(row => row.first === null).length,
  };
}

const keys = new Set(inputs.map(input => input.split('=', 1)[0]));
if (inputs.length === 0 || keys.size !== inputs.length || !inputs.every(input => groupPattern.test(input))) {
  console.error('Usage: node scripts/summarize_godai_timing.mjs ios:cold=FILE ios:warm=FILE android:cold=FILE android:warm=FILE');
  process.exitCode = 2;
} else {
  const groups = new Map();
  for (const input of inputs) {
    const [, platform, start, file] = groupPattern.exec(input);
    const key = platform + ':' + start;
    const group = emptyGroup();
    groups.set(key, group);
    try { await collect(file, group); }
    catch {
      console.error('Lokale Datei nicht vollständig lesbar; keine Auswertung für ' + key + '.');
      groups.delete(key);
      process.exitCode = 2;
    }
  }
  const report = {};
  for (const [key, { records, invalid }] of groups) {
    report[key] = {
      records: records.length,
      invalid,
      stream: describe(records.filter(row => row.delivery === 'stream')),
      complete: describe(records.filter(row => row.delivery === 'complete')),
    };
  }
  console.log(JSON.stringify({ scope: 'view_model', minSamplesForP95, targetSamplesForP95, groups: report }, null, 2));
  if ([...groups.values()].some(group => group.invalid > 0) || [...groups.values()].every(group => group.records.length === 0)) {
    process.exitCode = 2;
  }
}
