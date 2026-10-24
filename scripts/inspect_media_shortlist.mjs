// Read-only source availability/size report. Never copies, uploads or modifies media.
import {readFile, stat} from 'node:fs/promises';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const manifest = JSON.parse(await readFile(path.join(root, 'docs/media/yotta-shortlist-2026-10-24.json'), 'utf8'));
if (manifest.version !== 1 || !Array.isArray(manifest.entries)) throw new Error('Unsupported shortlist.');
const ids = new Set();
let missing = 0;
for (const entry of manifest.entries) {
  if (!entry.id || ids.has(entry.id) || !path.isAbsolute(entry.source)) throw new Error('Invalid/duplicate entry.');
  ids.add(entry.id);
  if (!['candidate', 'hold', 'reject-current-file', 'retain'].includes(entry.decision)) throw new Error('Invalid decision.');
  if (entry.publication !== 'not-approved') throw new Error('This shortlist does not authorize publication.');
  try {
    const source = await stat(entry.source);
    if (!source.isFile()) throw new Error('Source is not a file.');
    console.log(JSON.stringify({id: entry.id, decision: entry.decision, bytes: source.size,
      MiB: +(source.size / 1048576).toFixed(2), review: entry.review, rights: entry.rights}));
  } catch (error) {
    if (error.code !== 'ENOENT') throw error;
    missing++;
    console.log(JSON.stringify({id: entry.id, available: false}));
  }
}
console.log(JSON.stringify({entries: ids.size, missing, originalsModified: false, uploaded: false}));
if (missing) process.exitCode = 1;
