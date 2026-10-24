// Static asset integrity only: no network, image generation, functional tests or cloud access.
import {readFileSync, existsSync} from 'node:fs';
import {createHash} from 'node:crypto';
import {resolve, dirname, basename, sep} from 'node:path';
import {fileURLToPath} from 'node:url';
const root = fileURLToPath(new URL('../', import.meta.url));
const manifest = JSON.parse(readFileSync(resolve(root, 'docs/media/app-photo-assets.json')));
const editorial = JSON.parse(readFileSync(resolve(root, 'docs/media/photo-editorial-registry.json')));
if (editorial.version !== 1 || !Array.isArray(editorial.decisions)) throw new Error('Invalid editorial registry.');
const decisions = new Map();
for (const decision of editorial.decisions) {
  if (decisions.has(decision.sourceRelativeToYotta)) throw new Error('Duplicate editorial decision.');
  decisions.set(decision.sourceRelativeToYotta, decision);
}
if (manifest.version !== 1 || !manifest.assets?.length) throw new Error('Invalid asset manifest.');
let bytes = 0;
const ids = new Set();
for (const asset of manifest.assets) {
  const decision = decisions.get(asset.sourceRelativeToYotta);
  if (!decision || decision.status !== 'selected-scene')
    throw new Error(`Bundled source lacks explicit scene selection: ${asset.id}`);
  if (ids.has(asset.id)) throw new Error('Duplicate photo ID.');
  ids.add(asset.id);
  for (const relative of [asset.ios, asset.android]) {
    const target = resolve(root, relative);
    if (!target.startsWith(root.endsWith(sep) ? root : root + sep)) throw new Error('Asset outside repository.');
    const data = readFileSync(target);
    if (data[0] !== 255 || data[1] !== 216 || data.at(-2) !== 255 || data.at(-1) !== 217)
      throw new Error(`Invalid JPEG: ${asset.id}`);
    if (data.length !== asset.bytes || data.length > manifest.maxBytesPerImage ||
        createHash('sha256').update(data).digest('hex') !== asset.sha256)
      throw new Error(`Photo size/hash differs: ${asset.id}`);
    if (existsSync(target.replace(/\.jpg$/, '.png'))) throw new Error('Duplicate PNG would ship alongside JPEG.');
  }
  const catalog = JSON.parse(readFileSync(resolve(root, dirname(asset.ios), 'Contents.json')));
  if (catalog.images?.[0]?.filename !== basename(asset.ios)) throw new Error('Image catalog references wrong file.');
  bytes += asset.bytes;
}
console.log(`Bundled photos: ${ids.size} byte-identical iOS/Android assets, ${bytes} bytes per platform. Not visual/runtime acceptance.`);
