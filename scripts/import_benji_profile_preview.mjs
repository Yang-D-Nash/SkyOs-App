// Narrow operator import: reviewed exact-account avatar, missing collaborator image only.
import {createRequire} from 'node:module';
import {readFile} from 'node:fs/promises';
import {createHash, randomUUID} from 'node:crypto';
import {Readable} from 'node:stream';
import path from 'node:path';
const cliRoot = process.argv[2];
if (!cliRoot || cliRoot.startsWith('--')) throw new Error('Pass firebase-tools directory.');
const requireCLI = createRequire(path.join(cliRoot, 'package.json'));
const {Command} = requireCLI('./lib/command.js');
const {requireAuth} = requireCLI('./lib/requireAuth.js');
const {Client} = requireCLI('./lib/apiv2.js');
const isKazzal = process.argv.includes('--kazzal');
const artist = isKazzal ? 'kazzal' : 'benji';
const id = isKazzal ? 'produced-with-kazzal' : 'produced-with-benji7';
const handle = isKazzal ? 'kazzal_offiziell' : 'benji_4w';
const source = `https://www.instagram.com/${handle}/`;
const expectedHash = isKazzal ? '498c3dd3f44a3405e04da2e64f2a55a610a535a547e701689fd6cb6facd75794'
  : '1b28d10738d513df906e54a7575bd0131aec3c08bf0e70c3743553749e909193';
const data = await readFile(`/Users/yangd.nashblank/.cache/skyos-${artist}-profile-preview.jpg`);
const hash = createHash('sha256').update(data).digest('hex');
if (hash !== expectedHash) throw new Error('Unreviewed image.');
const root = 'projects/skydown-a6add/databases/(default)/documents';
const bucket = 'skydown-a6add.firebasestorage.app';
const command = new Command('operator:import-benji-avatar').before(requireAuth).action(async () => {
  const firestore = new Client({urlPrefix: 'https://firestore.googleapis.com', apiVersion: 'v1'});
  const storage = new Client({urlPrefix: 'https://storage.googleapis.com'});
  const document = (await firestore.get(`/${root}/videographyHubMeta/publicConfig`)).body;
  const values = structuredClone(document.fields.collaborationItems.arrayValue.values);
  const matches = values.filter(item => item.mapValue.fields.id?.stringValue === id);
  if (matches.length !== 1) throw new Error('Ambiguous collaborator.');
  const fields = matches[0].mapValue.fields;
  if (fields.instagramURLString?.stringValue !== source) throw new Error('Account changed.');
  if (fields.imageURLString?.stringValue || fields.imageUrl?.stringValue) {
    console.log(JSON.stringify({unchanged: true, reason: 'Existing image preserved.'})); return;
  }
  console.log(JSON.stringify({dryRun: !process.argv.includes('--apply'), bytes: data.length, resolution: '100x100', collaborator: id}));
  if (!process.argv.includes('--apply')) return;
  const name = `portfolio/collaborators/${isKazzal ? 'kazzal' : 'benji7'}/avatar-${hash}.jpg`;
  const endpoint = `/storage/v1/b/${bucket}/o/${encodeURIComponent(name)}`;
  const existing = await storage.get(endpoint, {resolveOnHTTPError: true});
  let metadata;
  if (existing.status === 200) metadata = existing.body;
  else if (existing.status === 404) {
    const boundary = `skyos-${randomUUID()}`;
    const object = {name, contentType: 'image/jpeg', cacheControl: 'public,max-age=31536000,immutable',
      metadata: {sha256: hash, source, firebaseStorageDownloadTokens: randomUUID()}};
    const body = Buffer.concat([Buffer.from(`--${boundary}\r\nContent-Type: application/json\r\n\r\n${JSON.stringify(object)}\r\n--${boundary}\r\nContent-Type: image/jpeg\r\n\r\n`), data, Buffer.from(`\r\n--${boundary}--\r\n`)]);
    metadata = (await storage.request({method: 'POST', path: `/upload/storage/v1/b/${bucket}/o`,
      queryParams: {uploadType: 'multipart', ifGenerationMatch: '0'},
      headers: {'Content-Type': `multipart/related; boundary=${boundary}`}, body: Readable.from([body]), retries: 0, timeout: 30000})).body;
  } else throw new Error('Storage lookup failed.');
  if (metadata.metadata?.sha256 !== hash || Number(metadata.size) !== data.length || !metadata.metadata?.firebaseStorageDownloadTokens) throw new Error('Storage mismatch.');
  const url = `https://firebasestorage.googleapis.com/v0/b/${bucket}/o/${encodeURIComponent(name)}?alt=media&token=${encodeURIComponent(metadata.metadata.firebaseStorageDownloadTokens.split(',')[0])}`;
  const downloaded = await fetch(url, {signal: AbortSignal.timeout(20000)});
  if (!downloaded.ok || createHash('sha256').update(Buffer.from(await downloaded.arrayBuffer())).digest('hex') !== hash) throw new Error('Public image verification failed.');
  fields.imageURLString = {stringValue: url};
  fields.imageUrl = {stringValue: url};
  await firestore.post(`/${root}:commit`, {writes: [{update: {name: document.name,
    fields: {collaborationItems: {arrayValue: {values}}}}, updateMask: {fieldPaths: ['collaborationItems']},
    currentDocument: {updateTime: document.updateTime}}]});
  const after = (await firestore.get(`/${document.name}`)).body;
  if (JSON.stringify(after.fields.collaborationItems.arrayValue.values) !== JSON.stringify(values)) throw new Error('Readback mismatch.');
  console.log(JSON.stringify({saved: true, readbackVerified: true, publicImageHashVerified: true, documentsChanged: 1, otherCollaboratorsChanged: false}));
});
await command.runner()({project: 'skydown-a6add', nonInteractive: true, json: true});
