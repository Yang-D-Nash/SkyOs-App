// Read-only build evidence, no model execution. Works without the Android toolchain.
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { createReadStream } from 'node:fs';
import { readFile, readdir } from 'node:fs/promises';
import { join } from 'node:path';

const out = process.argv[2];
assert(out, 'Pass the prepared GODAI_NATIVE_ROOT');
const dir = join(out, 'android/assets/godai');
const pins = JSON.parse(await readFile(new URL('../godai/model-candidates.json',import.meta.url)));
const packaged = JSON.parse(await readFile(join(dir,'models.json')));
assert.equal(packaged.length, 3);
const files = ['models.json'];
for (const [tier, {parts,...model}] of packaged.entries()) {
  assert.deepEqual(model, pins[tier]);
  assert.equal(parts, Math.ceil(model.bytes / (512 * 1024 * 1024)));
  const hash = createHash('sha256');
  let size = 0;
  for (let i=0; i<parts; i++) {
    const file = tier + '-' + i + '.gpart';
    files.push(file);
    for await (const chunk of createReadStream(join(dir,file), {highWaterMark:1024*1024})) {
      size += chunk.length;
      hash.update(chunk);
    }
  }
  assert.equal(size,model.bytes);
  assert.equal(hash.digest('hex'),model.sha256);
  console.log(model.name, parts, 'parts, exact SHA-256');
}
assert.deepEqual((await readdir(dir)).sort(), files.sort());
for (const [abi,cpu] of [['arm64-v8a',183],['x86_64',62]]) {
  const so = await readFile(join(out,'android/jni',abi,'libgodai_native.so'));
  assert.equal(so.readUInt32BE(0),0x7f454c46);
  assert.equal(so[4],2);
  assert.equal(so.readUInt16LE(18),cpu);
  for (const symbol of ['answerDialogue','filename']) assert(so.includes('Java_godai_local_GodaiGGUF_'+symbol));
  let loads = 0;
  for (let i=0; i<so.readUInt16LE(56); i++) {
    const offset = Number(so.readBigUInt64LE(32)) + i * so.readUInt16LE(54);
    if (so.readUInt32LE(offset) !== 1) continue;
    assert(so.readBigUInt64LE(offset+48)>=16384n);
    loads++;
  }
  assert(loads>0);
  console.log(abi, loads, 'ELF load segments aligned >= 16 KiB, JNI names present');
}
