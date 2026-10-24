// Read-only photo inventory. Never uploads, identifies faces, edits originals or claims visual review.
import {readdir, stat} from 'node:fs/promises';
import path from 'node:path';
const base = '/Volumes/Yotta';
const roots = ['22 MAIN/Fotos 22', 'NASH/Raw Bewerbung/Fotos', 'NASH/Dari Fotos',
  'Inlitore/Fotos', 'J3rry Adnan Aufttitt MD 3.10.26/Neuer Ordner'];
const extensions = new Set(['.jpg', '.jpeg', '.png', '.heic', '.arw']);
const errors = [], groups = [], rows = [];
async function walk(relative) {
  let entries;
  try { entries = await readdir(path.join(base, relative), {withFileTypes: true}); }
  catch (error) { errors.push({folder: relative, code: error.code}); return; }
  const photos = [];
  for (const entry of entries.sort((a, b) => a.name.localeCompare(b.name))) {
    if (entry.name.startsWith('.')) continue;
    const child = path.join(relative, entry.name);
    if (entry.isDirectory()) await walk(child);
    else if (entry.isFile() && extensions.has(path.extname(entry.name).toLowerCase())) {
      try {
        const info = await stat(path.join(base, child));
        const row = {sourceRelativeToYotta: child, bytes: info.size,
          kind: path.extname(entry.name).toLowerCase() === '.arw' ? 'raw' : 'raster',
          visualReview: 'not-established-by-inventory'};
        photos.push(row); rows.push(row);
        if (rows.length > 10000) throw new Error('Inventory safety bound reached.');
      } catch (error) {
        if (!error.code) throw error;
        errors.push({file: child, code: error.code});
      }
    }
  }
  if (photos.length) groups.push({folder: relative, files: photos.length,
    bytes: photos.reduce((sum, row) => sum + row.bytes, 0),
    raw: photos.filter(row => row.kind === 'raw').length});
}
for (const root of roots) await walk(root);
const summary = {readOnly: true, roots, files: rows.length, groups, errors,
  limitations: ['File count includes alternate exports and duplicates.',
    'No image quality, identity or rights inference; no automatic publication.']};
if (process.argv.includes('--files')) summary.photos = rows;
console.log(JSON.stringify(summary, null, 2));
if (errors.length) process.exitCode = 1;
