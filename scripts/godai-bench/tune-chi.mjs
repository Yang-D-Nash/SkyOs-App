// Local, synthetic Qwen3.5 experiment only. No user history or remote calls.
import assert from 'node:assert/strict';
import { readFileSync, lstatSync, createReadStream } from 'node:fs';
import { createHash } from 'node:crypto';
import { spawn } from 'node:child_process';
import { createInterface } from 'node:readline';
import { once } from 'node:events';
import { join } from 'node:path';

const [host, directory, split, variant, seed='42'] = process.argv.slice(2);
const read = file => readFileSync(new URL(file, import.meta.url), 'utf8');
const pin = JSON.parse(read('hybrid-host-pins.json')).find(m => m.arch === 'qwen35');
const file = join(directory, pin.file);
const stat = lstatSync(file);
assert(stat.isFile() && stat.size === pin.size);
const digest = createHash('sha256');
for await (const chunk of createReadStream(file)) digest.update(chunk);
assert.equal(digest.digest('hex'), pin.sha256);
const data = read('phase04-chi-tuning.json');
assert.equal(createHash('sha256').update(data).digest('hex'),
  'd5893380fbae6d3d7f02b8b6d5928da6423bca3deaed538a9b28d74b1f008a8c');
const fixtures = JSON.parse(data);
const follow = read('phase04-chi-follow.json');
assert.equal(createHash('sha256').update(follow).digest('hex'),'c51d78e332782042c42bdd47f65b9c678030b04c4c2776bd1673a7a72779a727');
fixtures.follow = JSON.parse(follow);
assert(['tune','hold','live','follow'].includes(split));
assert(/^(base|compact|focus)-(greedy|cool|balanced)$/.test(variant));
assert(/^\d{1,8}$/.test(seed));
const [style, mode] = variant.split('-');
const turn = (name, value) => '<|im_start|>' + name + '\n' +
  value.trim().replaceAll('<','＜').replaceAll('>','＞').replace(/[\r\x1e]/g,' ') + '<|im_end|>\n';
const base = JSON.parse(read('../../docs/academy/godai-phase04-generation.json')).prompts.FreeC;
assert(typeof base === 'string' && base.includes('No internet'));
const compact = 'You are GODAI by SKYDOWN. Offline only: no internet, accounts or actions. ' +
  'Reply directly in the requested language and format. Keep distinct facts separate. ' +
  'Apply updates only to what changed. Never guess missing information. Check the result before replying.';
const focus = 'Du bist GODAI von SKYDOWN. Du arbeitest offline ohne externe Aktionen. ' +
  'Antworte direkt in der gewünschten Sprache und Form. Nutze bei Rückfragen die Angaben im Gespräch. ' +
  'Bei Änderungen gilt die neueste Angabe zum jeweiligen Thema. Fehlende Angaben bleiben unbekannt.';
const system = turn('system',{base,compact,focus}[style]);
const child = spawn(host,[file,pin.arch,mode,seed],{stdio:['pipe','pipe','inherit']});
const exited = once(child,'exit');
const lines = createInterface({input:child.stdout})[Symbol.asyncIterator]();
const history = [], answers = [];
try {
  for (const [q,expected,context] of fixtures[split]) {
    const ongoing = split==='live' || split==='follow';
    const past = ongoing ? history :
      Array.isArray(context) ? context.map(msg => [msg,'OK']) : [];
    const dialog = past.map(([u,a]) => turn('user',u)+turn('assistant',a)).join('');
    const text = system + dialog + turn('user',q) + '<|im_start|>assistant\n<think>\n\n</think>\n\n';
    child.stdin.write(text.replaceAll('\n','\x1e')+'\n');
    const {value,done} = await lines.next();
    assert(!done,'host stopped');
    const [first,elapsed,n,out,eos,hex=''] = value.split(' ');
    const answer = Buffer.from(hex,'hex').toString('utf8').trim();
    answers.push([answer,+first,+elapsed,+n,+out,eos==='1']);
    if(ongoing) history.push([q,answer]);
  }
} finally { child.stdin.end(); }
assert.equal((await exited)[0],0);
console.log(JSON.stringify({variant,seed:+seed,split,answers}));
