// Editorial inspection only: copy an existing embedded JPEG, never develop or modify RAW pixels.
import {readFile, writeFile} from 'node:fs/promises';
const [source, destination] = process.argv.slice(2);
if (!source?.toLowerCase().endsWith('.arw') || !destination?.endsWith('.jpg'))
  throw new Error('Usage: node extract_embedded_photo_preview.mjs INPUT.ARW NEW-OUTPUT.jpg');
const bytes = await readFile(source);
if (bytes.length > 150_000_000) throw new Error('Source exceeds inspection bound.');
const startMarker = Buffer.from([0xff, 0xd8, 0xff]);
const endMarker = Buffer.from([0xff, 0xd9]);
let offset = 0, best;
while (offset < bytes.length) {
  const start = bytes.indexOf(startMarker, offset);
  if (start < 0) break;
  const end = bytes.indexOf(endMarker, start + 3);
  if (end >= 0) {
    const candidate = bytes.subarray(start, end + 2);
    if (candidate.length > 10_000 && (!best || candidate.length > best.length)) best = candidate;
  }
  offset = start + 3;
}
if (!best) throw new Error('No embedded JPEG found; RAW development required.');
await writeFile(destination, best, {flag: 'wx'});
console.log(JSON.stringify({preview: destination, bytes: best.length, sourceUnchanged: true,
  limitation: 'Embedded camera preview, not final RAW development or color grade.'}));
