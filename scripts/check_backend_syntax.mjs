// Parse production backend modules without loading them, authenticating or executing tests.
import {readdirSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import {relative, resolve} from 'node:path';
import {spawnSync} from 'node:child_process';

const root = fileURLToPath(new URL('../', import.meta.url));
function collect(directory) {
  return readdirSync(directory, {withFileTypes: true}).flatMap(entry => {
    const file = resolve(directory, entry.name);
    if (entry.isDirectory()) return collect(file);
    return entry.isFile() && /\.(?:js|cjs|mjs)$/.test(entry.name) ? [file] : [];
  });
}
const files = [resolve(root, 'functions/index.js'), ...collect(resolve(root, 'functions/src'))].sort();
let failures = 0;
for (const file of files) {
  const result = spawnSync(process.execPath, ['--check', file], {encoding: 'utf8'});
  if (result.status !== 0) {
    failures += 1;
    process.stderr.write(`${relative(root, file)}: ${result.error?.message ?? result.stderr}\n`);
  }
}
if (failures) process.exitCode = 1;
else process.stdout.write(`Backend syntax OK: ${files.length} source modules parsed; no execution, tests or deployment.\n`);
