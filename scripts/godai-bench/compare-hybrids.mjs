// Host-only synthetic fixtures. No download, no model discovery, no app routing.
import assert from 'node:assert/strict';
import { readFileSync, lstatSync, createReadStream } from 'node:fs';
import { createHash } from 'node:crypto';
import { spawnSync } from 'node:child_process';
import { join } from 'node:path';

const [host, directory, architecture] = process.argv.slice(2);
const read = file => readFileSync(new URL(file, import.meta.url), 'utf8');
const pin = JSON.parse(read('hybrid-host-pins.json')).find(m => m.arch === architecture);
assert(pin);
const file = join(directory, pin.file);
const stat = lstatSync(file);
assert(stat.isFile() && stat.size === pin.size);
const digest = createHash('sha256');
for await (const chunk of createReadStream(file)) digest.update(chunk);
assert.equal(digest.digest('hex'), pin.sha256);
const fixtures = JSON.parse(read('../../docs/academy/godai-phase04-models.json')).fixtures;
const cases = fixtures.flatMap(({file, sha256}) => {
  const content = read(file);
  assert.equal(createHash('sha256').update(content).digest('hex'), sha256);
  return JSON.parse(content);
});
const source = read('../../godai/core/android/qwen/GodaiDeviceModel.kt');
const block = source.split('val system = ')[1].split('val current =')[0];
const system = block.match(/"[^"]+"/g).map(s => JSON.parse(s)).join('');
assert(system.startsWith('<|im_start|>system\n') && system.endsWith('<|im_end|>\n'));
const turn = (name, value) => {
  assert(!/[<>\r\x1e]/.test(value));
  return '<|im_start|>' + name + '\n' + value.trim() + '<|im_end|>\n';
};
const input = cases.map(({question,history=[]}) => {
  const past = history.map(([q,a]) => turn('user',q) + turn('assistant',a)).join('');
  const suffix = architecture === 'lfm2' ? '' : '<think>\n\n</think>\n\n';
  return (system + past + turn('user',question) + '<|im_start|>assistant\n' + suffix).replaceAll('\n','\x1e');
}).join('\n') + '\n';
const result = spawnSync('/usr/bin/time', ['-l',host,file,architecture], {
  input, encoding:'utf8', timeout: 600000
});
assert.equal(result.status, 0, result.stderr);
const answers = result.stdout.trimEnd().split('\n').map(line => {
  const [first,elapsed,n,out,eos,hex=''] = line.split(' ');
  return { firstMs:+first, elapsedMs:+elapsed, input:+n, output:+out, eos:eos==='1',
    text:Buffer.from(hex,'hex').toString('utf8').trim() };
});
assert.equal(answers.length, cases.length);
const peakBytes = Number(result.stderr.match(/(\d+)\s+peak memory footprint/)[1]);
console.log(JSON.stringify({architecture,peakBytes,answers}));
