// Owner-reviewed portfolio videos, not channel ownership. Dry run unless --apply.
import {createRequire} from 'node:module';
import path from 'node:path';
const cliRoot = process.argv[2];
if (!cliRoot || cliRoot.startsWith('--')) throw new Error('Pass firebase-tools directory.');
const requireCLI = createRequire(path.join(cliRoot, 'package.json'));
const {Command} = requireCLI('./lib/command.js');
const {requireAuth} = requireCLI('./lib/requireAuth.js');
const {Client} = requireCLI('./lib/apiv2.js');
const root = 'projects/skydown-a6add/databases/(default)/documents';
const reviewed = [
  {id: 'produced-with-toprack941', video: 'TcnT2JK77OQ'},
  {id: 'produced-with-adnan', video: 'M2eyX8VF1rk', previous: 'https://www.youtube.com/@Adnan39128'},
  {id: 'produced-with-j3r-ry', video: 'M2eyX8VF1rk'},
  {id: 'produced-with-jojee', video: '4mzWG77LfZU'},
  {id: 'produced-with-directa', video: '4mzWG77LfZU'},
];
const command = new Command('operator:link-reviewed-collaboration-videos').before(requireAuth).action(async () => {
  const client = new Client({urlPrefix: 'https://firestore.googleapis.com', apiVersion: 'v1'});
  const get = async () => (await client.get(`/${root}/videographyHubMeta/publicConfig`)).body;
  const config = await get();
  if (!config.updateTime) throw new Error('Versioned public config required.');
  const rows = (await client.post(`/${root}:runQuery`, {structuredQuery: {
    from: [{collectionId: 'videographyHub'}], limit: 1000,
    select: {fields: ['sourceFileID', 'isPublic', 'externalURL', 'catalogArtistNames', 'catalogCategory'].map(fieldPath => ({fieldPath}))},
  }})).body.filter(row => row.document).map(row => row.document);
  if (rows.length >= 1000) throw new Error('Catalog bound reached.');
  const original = config.fields.collaborationItems.arrayValue.values;
  const collabs = structuredClone(original), changed = [];
  const writes = [], metadataUpdates = [], normalizedSpotify = [];
  for (const link of reviewed) {
    const url = `https://www.youtube.com/watch?v=${link.video}`;
    if (!rows.some(row => row.fields.sourceFileID?.stringValue === link.video &&
      row.fields.isPublic?.booleanValue === true && row.fields.externalURL?.stringValue === url))
      throw new Error(`Reviewed public clip missing: ${link.video}`);
    const matches = collabs.filter(item => item.mapValue?.fields?.id?.stringValue === link.id);
    if (matches.length !== 1) throw new Error(`Ambiguous/missing collab: ${link.id}`);
    const fields = matches[0].mapValue.fields;
    let updated = false;
    for (const field of ['youtubeURLString', 'youtubeUrl']) {
      const old = fields[field]?.stringValue;
      if (old && old !== url && old !== link.previous) throw new Error(`Existing video differs: ${link.id}`);
      if (old !== url) { fields[field] = {stringValue: url}; updated = true; }
    }
    if (updated) changed.push({id: link.id, url});
  }
  // Only repair the confirmed full Spotify URL stored as Phil's ID. Preserve all other fields.
  const phil = collabs.find(item => item.mapValue?.fields?.id?.stringValue === 'produced-with-phil')?.mapValue?.fields;
  if (phil) for (const field of ['spotifyArtistID', 'spotifyArtistId']) {
    const old = phil[field]?.stringValue;
    if (old === 'https://open.spotify.com/intl-de/artist/46tbx34YFWD46t1Uflfbjc') {
      phil[field] = {stringValue: '46tbx34YFWD46t1Uflfbjc'};
      normalizedSpotify.push(field);
    }
  }
  // Both titles and descriptions explicitly name Jojee B2B Directa. They are BTS, not songs.
  for (const id of ['4mzWG77LfZU', 'l9X8H_KIIoA']) {
    const doc = rows.find(row => row.fields.sourceFileID?.stringValue === id);
    if (!doc || doc.fields.isPublic?.booleanValue !== true) throw new Error(`Reviewed Inlitore clip missing: ${id}`);
    const fields = {};
    const credits = doc.fields.catalogArtistNames?.arrayValue?.values?.map(x => x.stringValue) || [];
    if (!credits.length) fields.catalogArtistNames = {arrayValue: {values: ['Jojee', 'Directa'].map(stringValue => ({stringValue}))}};
    else if (credits.join('|') !== 'Jojee|Directa') throw new Error(`Different existing credits: ${id}`);
    if (!doc.fields.catalogCategory?.stringValue) fields.catalogCategory = {stringValue: 'backstage'};
    if (Object.keys(fields).length) {
      writes.push({update: {name: doc.name, fields}, updateMask: {fieldPaths: Object.keys(fields)},
        currentDocument: {updateTime: doc.updateTime}});
      metadataUpdates.push({name: doc.name, fields});
    }
  }
  const audit = collabs.map(item => {
    const f = item.mapValue.fields;
    return {id: f.id.stringValue, name: f.name.stringValue,
      spotify: !!(f.spotifyArtistID?.stringValue || f.spotifyArtistId?.stringValue),
      instagram: !!(f.instagramURLString?.stringValue || f.instagramUrl?.stringValue),
      video: f.youtubeURLString?.stringValue || f.youtubeUrl?.stringValue || null};
  });
  const configChanged = JSON.stringify(original) !== JSON.stringify(collabs);
  if (configChanged) writes.push({update: {name: config.name,
    fields: {collaborationItems: {arrayValue: {values: collabs}}}},
    updateMask: {fieldPaths: ['collaborationItems']}, currentDocument: {updateTime: config.updateTime}});
  console.log(JSON.stringify({dryRun: !process.argv.includes('--apply'), changed,
    normalizedSpotify, videoMetadataUpdates: metadataUpdates.length, artistPagesChanged: false, audit}));
  if (!process.argv.includes('--apply') || !writes.length) return;
  await client.post(`/${root}:commit`, {writes});
  const after = await get();
  if (JSON.stringify(after.fields.collaborationItems.arrayValue.values) !== JSON.stringify(collabs))
    throw new Error('Collaboration readback mismatch.');
  for (const update of metadataUpdates) {
    const doc = (await client.get(`/${update.name}`)).body;
    for (const [key, value] of Object.entries(update.fields))
      if (JSON.stringify(doc.fields[key]) !== JSON.stringify(value)) throw new Error('Video metadata readback mismatch.');
  }
  console.log(JSON.stringify({verified: true, linked: changed.length, videoMetadataUpdated: metadataUpdates.length}));
});
await command.runner()({project: 'skydown-a6add', nonInteractive: true, json: true});
