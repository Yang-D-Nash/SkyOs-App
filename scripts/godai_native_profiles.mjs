// Generate only a private build input; never fetch weights or build the application.
import {readFileSync, writeFileSync} from 'node:fs';
import {execFileSync} from 'node:child_process';
import {fileURLToPath} from 'node:url';
import assert from 'node:assert/strict';

const output = process.argv[2];
assert(output && output.endsWith('/godai_profiles.inc'));
execFileSync(process.execPath, [fileURLToPath(new URL('./check_godai_model_candidates.mjs', import.meta.url)), '--manifest-only']);
const models = JSON.parse(readFileSync(new URL('../godai/model-candidates.json', import.meta.url)));
const rows = models.map(({file, bytes, sha256}, index) =>
  JSON.stringify([file, bytes, sha256, index + 2, 192 << index]).replace('[', '{').replace(']', '},'));
writeFileSync(output, rows.join('\n') + '\n');
