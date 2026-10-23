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
];
const command = new Command('operator:link-reviewed-collaboration-videos').before(requireAuth).action(async () => {
  const client = new Client({urlPrefix: 'https://firestore.googleapis.com', apiVersion: 'v1'});
  const get = async () => (await client.get(`/${root}/videographyHubMeta/publicConfig`)).body;
  const config = await get();
  if (!config.updateTime) throw new Error('Versioned public config required.');
  const rows = (await client.post(`/${root}:runQuery`, {structuredQuery: {
    from: [{collectionId: 'videographyHub'}], limit: 1000,
    select: {fields: ['sourceFileID', 'isPublic', 'externalURL'].map(fieldPath => ({fieldPath}))},
  }})).body.filter(row => row.document).map(row => row.document);
  if (rows.length >= 1000) throw new Error('Catalog bound reached.');
  const original = config.fields.collaborationItems.arrayValue.values;
  const collabs = structuredClone(original), changed = [];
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
  console.log(JSON.stringify({dryRun: !process.argv.includes('--apply'), changed,
    unrelatedCollabsPreserved: original.length - reviewed.length, artistPagesChanged: false, videosChanged: false}));
  if (!process.argv.includes('--apply') || !changed.length) return;
  await client.post(`/${root}:commit`, {writes: [{update: {name: config.name,
    fields: {collaborationItems: {arrayValue: {values: collabs}}}},
    updateMask: {fieldPaths: ['collaborationItems']}, currentDocument: {updateTime: config.updateTime}}]});
  const after = await get();
  if (JSON.stringify(after.fields.collaborationItems.arrayValue.values) !== JSON.stringify(collabs))
    throw new Error('Collaboration readback mismatch.');
  console.log(JSON.stringify({verified: true, linked: changed.length}));
});
await command.runner()({project: 'skydown-a6add', nonInteractive: true, json: true});
