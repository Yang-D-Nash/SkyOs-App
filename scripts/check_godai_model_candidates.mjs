// Offline preflight only. No fetching, loading native code or opening model sessions.
import assert from 'node:assert/strict';
import {createHash} from 'node:crypto';
import {constants} from 'node:fs';
import {open, readFile} from 'node:fs/promises';
import {join} from 'node:path';
import {inspectQwenHeader} from './godai_gguf_header.mjs';

const models = JSON.parse(await readFile(new URL('../godai/model-candidates.json', import.meta.url), 'utf8'));
assert.deepEqual(models.map(m => m.profile), ['Lite', 'Standard', 'Advanced']);
assert.equal(new Set(models.map(m => m.sha256)).size, 3);
const dir = process.argv[2];
const swift = await readFile(new URL('../godai/native/apple/GodaiGGUF.swift', import.meta.url), 'utf8');
const android = await readFile(new URL('../godai/native/android/GodaiNativeTurn.kt', import.meta.url), 'utf8');
assert(process.argv.length === 3 && dir, 'Specify an offline model folder or --manifest-only');
for (const [i, model] of models.entries()) {
  const size = ['0.6', '1.7', '4'][i];
  assert.equal(model.file, 'Qwen3-' + size + 'B-Q4_K_M.gguf');
  assert.equal(model.name, ['Godai Chi 地', 'Godai Ka 火', 'Godai Kū 空'][i]);
  assert(swift.includes(`case .${model.profile.toLowerCase()}: (${i}, "${model.name}")`));
  assert(android.includes(`GodaiProfile.${model.profile} -> ${i} to "${model.name}"`));
  assert.equal(model.repo, (i === 2 ? 'Qwen/' : 'unsloth/') + 'Qwen3-' + size + 'B-GGUF');
  assert.match(model.revision, /^[a-f0-9]{40}$/);
  assert.match(model.sha256, /^[a-f0-9]{64}$/);
  assert(Number.isSafeInteger(model.bytes) && model.bytes > (models[i - 1]?.bytes ?? 0));
  if (dir === '--manifest-only') continue;
  const file = await open(join(dir, model.file), constants.O_RDONLY | constants.O_NOFOLLOW | constants.O_NONBLOCK);
  try {
    const stat = await file.stat();
    assert(stat.isFile() && stat.size === model.bytes, model.file);
    const hash = createHash('sha256');
    let bytes = 0;
    for await (const chunk of file.createReadStream({autoClose: false})) {
      bytes += chunk.length;
      assert(bytes <= model.bytes);
      hash.update(chunk);
    }
    assert.equal(bytes, model.bytes);
    assert.equal(hash.digest('hex'), model.sha256, model.file);
    const header = await inspectQwenHeader(file);
    assert.equal(header.layers, [28, 28, 36][i]);
    assert.equal(header.width, [1024, 2048, 2560][i]);
    console.log(model.name, model.bytes, header);
  } finally { await file.close(); }
}
console.log(dir === '--manifest-only' ? 'Candidate metadata only; no weights checked.' : 'All three file hashes verified; no inference.');
