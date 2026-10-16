// Operator batch for the explicitly reviewed 17-piece collection, preview unless --apply.
import {readFile} from 'node:fs/promises';
import {spawn} from 'node:child_process';
import {fileURLToPath} from 'node:url';

const cliRoot = process.argv[2];
if (!cliRoot) throw new Error('Pass the firebase-tools package directory.');
const plan = JSON.parse(await readFile(new URL('../docs/assets/merch-colorway-capture-plan-20261016.json', import.meta.url), 'utf8'));
const script = fileURLToPath(new URL('./import_merch_colorway_images.mjs', import.meta.url));
let count = 0;
for (const id of Object.keys(plan)) {
  const manifest = fileURLToPath(new URL(`../docs/assets/colorways-20261016/${id}.json`, import.meta.url));
  const args = [script, cliRoot, `--manifest=${manifest}`];
  if (process.argv.includes('--apply')) args.push('--apply');
  await new Promise((resolve, reject) => {
    const child = spawn(process.execPath, args, {stdio: 'inherit'});
    child.on('error', reject);
    child.on('exit', code => code === 0 ? resolve() : reject(new Error(`Stopped at ${id}: exit ${code}. Previously completed pieces remain saved.`)));
  });
  count += 1;
}
console.log(JSON.stringify({completedPieces: count, applied: process.argv.includes('--apply')}));
