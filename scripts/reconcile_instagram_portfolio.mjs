// Reviewed public credits, 2026-10-24. No roster membership or account permissions.
import {createRequire} from 'node:module';
import path from 'node:path';
const cliRoot = process.argv[2];
if (!cliRoot || cliRoot.startsWith('--')) throw new Error('Pass firebase-tools directory.');
const requireCLI = createRequire(path.join(cliRoot, 'package.json'));
const {Command} = requireCLI('./lib/command.js');
const {requireAuth} = requireCLI('./lib/requireAuth.js');
const {Client} = requireCLI('./lib/apiv2.js');
const root = 'projects/skydown-a6add/databases/(default)/documents';
const str = stringValue => ({stringValue});
const reviewedClips = [
  {id: 'wd-sdedr6_I', artists: ['Adnan'], title: 'Cop'},
  {id: 'stRv21Ozhno', artists: ['J3r-ry']},
  {id: 'dqMKC6M9qkU', artists: ['Adnan', 'J3r-ry']},
];
const command = new Command('operator:reconcile-instagram-portfolio').before(requireAuth).action(async () => {
  const client = new Client({urlPrefix: 'https://firestore.googleapis.com', apiVersion: 'v1'});
  const get = async relative => (await client.get(`/${root}/${relative}`)).body;
  const config = await get('videographyHubMeta/publicConfig');
  const original = config.fields.collaborationItems.arrayValue.values;
  const collabs = structuredClone(original), writes = [], expected = [];
  for (const [id, handle] of [['produced-with-adnan', 'zweiachtadnan'], ['produced-with-j3r-ry', 'j3r_ry.g']]) {
    const matches = collabs.filter(x => x.mapValue.fields.id.stringValue === id);
    if (matches.length !== 1) throw new Error(`Missing/ambiguous collaborator: ${id}`);
    for (const field of ['instagramURLString', 'instagramUrl']) {
      const f = matches[0].mapValue.fields, url = `https://www.instagram.com/${handle}/`;
      if (f[field]?.stringValue && f[field].stringValue !== url) throw new Error(`Preserve existing Instagram: ${id}`);
      f[field] = str(url);
    }
  }
  // Directly credited filmed performances, not label membership or endorsements.
  for (const artist of [
    {id: 'kazzal', name: 'Kazzal', handle: 'kazzal_offiziell', role: 'Artist', highlight: 'RawSeason 2 · All Eyez on Me'},
    {id: 'benji7', name: 'Benji7', handle: 'benji_4w', role: 'Live-Performance', highlight: 'Hill of Dreams · mit Jojee und Directa'},
  ]) {
    const id = `produced-with-${artist.id}`, url = `https://www.instagram.com/${artist.handle}/`;
    const found = collabs.filter(x => x.mapValue.fields.id?.stringValue === id ||
      x.mapValue.fields.instagramURLString?.stringValue === url ||
      x.mapValue.fields.name?.stringValue.toLowerCase() === artist.name.toLowerCase());
    if (found.length > 1) throw new Error(`Ambiguous collaborator: ${id}`);
    if (!found.length) collabs.push({mapValue: {fields: {
      id: str(id), name: str(artist.name), role: str(artist.role), highlight: str(artist.highlight),
      vibe: str(''), instagramURLString: str(url), instagramUrl: str(url),
    }}});
  }
  if (JSON.stringify(original) !== JSON.stringify(collabs)) {
    const fields = {collaborationItems: {arrayValue: {values: collabs}}};
    writes.push({update: {name: config.name, fields}, updateMask: {fieldPaths: Object.keys(fields)},
      currentDocument: {updateTime: config.updateTime}});
    expected.push({name: config.name, fields});
  }
  for (const clip of reviewedClips) {
    const doc = await get(`videographyHub/youtube-${clip.id}`);
    if (doc.fields.sourceFileID?.stringValue !== clip.id || doc.fields.isPublic?.booleanValue !== true)
      throw new Error(`Reviewed public video missing: ${clip.id}`);
    const fields = {}, credits = {arrayValue: {values: clip.artists.map(str)}};
    const old = doc.fields.catalogArtistNames?.arrayValue?.values || [];
    if (old.length && JSON.stringify(old) !== JSON.stringify(credits.arrayValue.values))
      throw new Error(`Preserve different credits: ${clip.id}`);
    if (!old.length) fields.catalogArtistNames = credits;
    // These are live/BTS recordings; never fabricate a Spotify song ID.
    if (!doc.fields.catalogCategory?.stringValue) fields.catalogCategory = str('backstage');
    if (clip.title) {
      if (doc.fields.catalogSongTitle?.stringValue && doc.fields.catalogSongTitle.stringValue !== clip.title)
        throw new Error(`Preserve song title: ${clip.id}`);
      if (!doc.fields.catalogSongTitle?.stringValue) fields.catalogSongTitle = str(clip.title);
    }
    if (Object.keys(fields).length) {
      writes.push({update: {name: doc.name, fields}, updateMask: {fieldPaths: Object.keys(fields)},
        currentDocument: {updateTime: doc.updateTime}});
      expected.push({name: doc.name, fields});
    }
  }
  console.log(JSON.stringify({dryRun: !process.argv.includes('--apply'), writes: writes.length,
    collaborations: collabs.length, reviewedClips, permissionsChanged: false}));
  if (!process.argv.includes('--apply') || !writes.length) return;
  await client.post(`/${root}:commit`, {writes});
  for (const item of expected) {
    const after = (await client.get(`/${item.name}`)).body;
    for (const [field, value] of Object.entries(item.fields))
      if (JSON.stringify(after.fields[field]) !== JSON.stringify(value)) throw new Error(`Readback mismatch: ${field}`);
  }
  console.log(JSON.stringify({verified: true, documentsChanged: writes.length}));
});
await command.runner()({project: 'skydown-a6add', nonInteractive: true, json: true});
