// Operator-only: import reviewed PODpartner previews; never changes prices or store flags.
import {createRequire} from 'node:module';
import {readFile} from 'node:fs/promises';
import {createHash, randomUUID} from 'node:crypto';
import {Readable} from 'node:stream';
import path from 'node:path';

const cliRoot = process.argv[2];
if (!cliRoot) throw new Error('Pass the firebase-tools package directory.');
const requireCLI = createRequire(path.join(cliRoot, 'package.json'));
const {Command} = requireCLI('./lib/command.js');
const {requireAuth} = requireCLI('./lib/requireAuth.js');
const {Client} = requireCLI('./lib/apiv2.js');
const bucket = 'skydown-a6add.firebasestorage.app';
const documentRoot = 'projects/skydown-a6add/databases/(default)/documents';
const manifestArgument = process.argv.find(x => x.startsWith('--manifest='))?.slice('--manifest='.length);
const manifest = JSON.parse(await readFile(manifestArgument || new URL('../docs/assets/main-t-shirt-colorway-previews-20261016.json', import.meta.url), 'utf8'));
const plan = JSON.parse(await readFile(new URL('../docs/assets/merch-colorway-capture-plan-20261016.json', import.meta.url), 'utf8'));
const expectedColors = plan[manifest.pieceID]?.colors;
if (manifest.schemaVersion !== 1 || !expectedColors ||
    manifest.images.length !== expectedColors.length || expectedColors.some(c => manifest.images.filter(x => x.color === c).length !== 1)) {
  throw new Error('Unexpected preview manifest.');
}
const assets = manifest.images.flatMap(x => ['front', 'back'].map(side => {
  const data = Buffer.from(x[side], 'base64');
  if (data.length < 10000 || data.length > 250000 || data[0] !== 255 || data[1] !== 216 || data[2] !== 255) {
    throw new Error('Invalid reviewed JPEG.');
  }
  const sha256 = createHash('sha256').update(data).digest('hex');
  const colorSlug = x.color.toLowerCase().replace(/[^a-z0-9]+/g, '-');
  return {color: x.color, side, data, sha256,
    name: `merchandise/colorways/20261016/${manifest.pieceID}-${colorSlug}-${side}-${sha256}.jpg`};
}));
const command = new Command('operator:import-merch-colorways').before(requireAuth).action(async () => {
  const firestore = new Client({urlPrefix: 'https://firestore.googleapis.com', apiVersion: 'v1'});
  const storage = new Client({urlPrefix: 'https://storage.googleapis.com'});
  const getProduct = async () => (await firestore.get(`/${documentRoot}/merchandise/${manifest.pieceID}`)).body;
  const original = await getProduct();
  const variants = original.fields.variants?.arrayValue?.values;
  if (original.fields.source?.stringValue !== 'manual' || !variants?.length ||
      variants.some(v => !expectedColors.includes(v.mapValue.fields.color?.stringValue))) {
    throw new Error('Live product differs from the approved color scope.');
  }
  for (const color of expectedColors) {
    if (!variants.some(v => v.mapValue.fields.color?.stringValue === color)) throw new Error('Missing color.');
  }
  console.log(JSON.stringify({preview: true, piece: manifest.pieceID, images: assets.length,
    bytes: assets.reduce((n, a) => n + a.data.length, 0), variants: variants.length}));
  if (!process.argv.includes('--apply')) return;
  const urls = new Map(expectedColors.map(c => [c, []]));
  for (const asset of assets) {
    const objectPath = `/storage/v1/b/${bucket}/o/${encodeURIComponent(asset.name)}`;
    const existing = await storage.get(objectPath, {resolveOnHTTPError: true});
    let metadata;
    if (existing.status === 200) {
      metadata = existing.body;
    } else if (existing.status === 404) {
      const boundary = `skyos-${randomUUID()}`;
      const object = {name: asset.name, contentType: 'image/jpeg',
        cacheControl: 'public,max-age=31536000,immutable',
        metadata: {sha256: asset.sha256, firebaseStorageDownloadTokens: randomUUID()}};
      const body = Buffer.concat([
        Buffer.from(`--${boundary}\r\nContent-Type: application/json; charset=UTF-8\r\n\r\n${JSON.stringify(object)}\r\n--${boundary}\r\nContent-Type: image/jpeg\r\n\r\n`),
        asset.data, Buffer.from(`\r\n--${boundary}--\r\n`),
      ]);
      metadata = (await storage.request({method: 'POST', path: `/upload/storage/v1/b/${bucket}/o`,
        queryParams: {uploadType: 'multipart', ifGenerationMatch: '0'},
        headers: {'Content-Type': `multipart/related; boundary=${boundary}`},
        body: Readable.from([body]), retries: 0, timeout: 30000})).body;
    } else throw new Error(`Storage metadata lookup failed: ${existing.status}`);
    if (metadata.metadata?.sha256 !== asset.sha256 || Number(metadata.size) !== asset.data.length ||
        metadata.contentType !== 'image/jpeg' || !metadata.metadata?.firebaseStorageDownloadTokens) {
      throw new Error('Object metadata differs; no existing image was overwritten.');
    }
    const token = metadata.metadata.firebaseStorageDownloadTokens.split(',')[0];
    const url = `https://firebasestorage.googleapis.com/v0/b/${bucket}/o/${encodeURIComponent(asset.name)}?alt=media&token=${encodeURIComponent(token)}`;
    const response = await fetch(url);
    if (!response.ok) throw new Error('Uploaded preview is not downloadable.');
    const downloaded = Buffer.from(await response.arrayBuffer());
    if (createHash('sha256').update(downloaded).digest('hex') !== asset.sha256) throw new Error('Downloaded JPEG differs.');
    urls.get(asset.color).push(url);
  }
  // All non-image variant fields remain exactly as read; concurrent product edits abort the commit.
  for (const variant of variants) {
    variant.mapValue.fields.imageURLs = {arrayValue: {values:
      urls.get(variant.mapValue.fields.color.stringValue).map(stringValue => ({stringValue}))}};
  }
  await firestore.post(`/${documentRoot}:commit`, {writes: [{
    update: {name: original.name, fields: {variants: {arrayValue: {values: variants}}}},
    updateMask: {fieldPaths: ['variants']}, currentDocument: {updateTime: original.updateTime},
    updateTransforms: [{fieldPath: 'updatedAt', setToServerValue: 'REQUEST_TIME'}],
  }]});
  const saved = await getProduct();
  const savedVariants = saved.fields.variants.arrayValue.values;
  if (savedVariants.length !== variants.length || savedVariants.some(v => {
    const f = v.mapValue.fields;
    return JSON.stringify(f.imageURLs.arrayValue.values.map(x => x.stringValue)) !== JSON.stringify(urls.get(f.color.stringValue));
  })) throw new Error('Variant image readback differs.');
  console.log(JSON.stringify({saved: true, piece: manifest.pieceID, colorways: expectedColors.length,
    images: assets.length, variants: savedVariants.length, downloadedHashesVerified: true,
    priceAndStoreFlagsUnchanged: true}));
});
await command.runner()({project: 'skydown-a6add', nonInteractive: true, json: true});
