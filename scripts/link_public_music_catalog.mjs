// Explicit reviewed source IDs only. No title-based matching, deletion or account assignment.
import {createRequire} from 'node:module';
import path from 'node:path';

const cliRoot = process.argv[2];
if (!cliRoot || cliRoot.startsWith('--')) throw new Error('Pass firebase-tools directory.');
const requireCLI = createRequire(path.join(cliRoot, 'package.json'));
const {Command} = requireCLI('./lib/command.js');
const {requireAuth} = requireCLI('./lib/requireAuth.js');
const {Client} = requireCLI('./lib/apiv2.js');
const root = 'projects/skydown-a6add/databases/(default)/documents';
const text = stringValue => ({stringValue});
const reviewedVideos = {
  '7TtBrXOVLdI': ['Neckbreaker', ['MAVE040', 'JANNO', 'DANGU']],
  'm8c8o30PrCM': ["Chill’n Bars", ['Yang D. Nash', 'ThaDude']],
  'Xbs7pTSsQek': ['Sandmann', ['Tangajoe007']],
  'KTxfK74Kf-E': ['Schokolade', ['Tangajoe007', 'FiRaBeatz']],
  '5yufwHfdku4': ['Hyperaktiv', ['MAVE040', 'JANNO', 'NICMA MUSIC']],
  'Q9z9d-IgRtc': ['Lifestyle', ['Tangajoe007', 'MAVE040']],
  'f0Wn_TDSR1I': ['NullNullSieben Teneriffa', ['Tangajoe007']],
  'mRwrUavvicI': ['Kokaina', ['Tangajoe007']],
  'xO2P0q3crQ8': ['ZweiZwei Cypher 2025', ['Tangajoe007']],
  'edBSP4f20-g': ['Jungs auf ner Bank', ['Tangajoe007']],
  'J0VisYvW1G4': ['Interlude Mic check', ['Tangajoe007']],
};
const groups = [
  ['gj_g-ulp9OY', ['3ZJETr5N7f0', 'Ix4FPVMRehM', 'Y78uqYtMOag', 'ZnCwznsm_ac', 'BkrR7QXA2Go', 'rk57APF2908', '-ZdZBCIoWWo', '1rbhLlyOZwU']],
  ['OpRtObFwOrk', ['ScRr8Cp3NUo', 'N4Q6Iofkgf4', '1NLPTcnSp5U', 'YF_ATapvi_0', 'LNPBpS3UJ10', 'cU-PO0h2VZk', 'pnkcsa7OjQg']],
  ['OTuHpMPTAn8', ['BjeW5qcrpM8', 'J2SmuEgNX7A', 'Q4gL4wzXo3M', 'TPTgMkhz6zs']],
  ['6eN-ZVHV0G4', ['yqnVqvgL0_E', 'X3fy2dlaqJc', 'QbBIOtCIDUU', 'zxO3k5kq8Uo']],
  ['7TtBrXOVLdI', ['_WqJepp24h4', 'R4h1r_LkmNY', 'qauk2ZAtQTo', 'Vsz0bnmIopM', 'pKiD0zmghiY']],
  ['m8c8o30PrCM', []], ['Xbs7pTSsQek', []], ['KTxfK74Kf-E', []],
  ['5yufwHfdku4', ['DcNglAMOrKM', 'SVAf6TPoMf0', 'XqXI4KK6Wb0', 'q5rtxNIsavk', 'vllVfoOeBrA']],
  ['Q9z9d-IgRtc', ['WZfi5AQ6htI', 'k8gF5rFX5dA', '4_oeEaoHyMI', 'v7f1dviH7MI']],
  ['f0Wn_TDSR1I', []], ['mRwrUavvicI', []], ['xO2P0q3crQ8', []],
  ['edBSP4f20-g', []], ['J0VisYvW1G4', []],
];
const command = new Command('operator:link-public-music-catalog').before(requireAuth).action(async () => {
  const client = new Client({urlPrefix: 'https://firestore.googleapis.com', apiVersion: 'v1'});
  const read = async () => (await client.post(`/${root}:runQuery`, {structuredQuery: {
    from: [{collectionId: 'videographyHub'}], limit: 2000,
    select: {fields: ['title', 'sourceFileID', 'isPublic', 'catalogSongTitle', 'catalogArtistNames',
      'catalogCategory', 'catalogSongID', 'sourceReleasePlaylistID'].map(fieldPath => ({fieldPath}))},
  }})).body.filter(row => row.document).map(row => row.document);
  const before = await read();
  if (before.length >= 2000) throw new Error('Catalog exceeds bounded read.');
  const byID = new Map(before.map(doc => [doc.fields.sourceFileID?.stringValue, doc]));
  const writes = [], planned = [];
  for (const [seedID, ids] of groups) {
    const existingSeed = byID.get(seedID)?.fields;
    const reviewed = reviewedVideos[seedID];
    if (!existingSeed || existingSeed.isPublic?.booleanValue !== true) throw new Error(`Missing public seed: ${seedID}`);
    const seed = reviewed ? {
      catalogSongTitle: text(reviewed[0]), catalogArtistNames: {arrayValue: {values: reviewed[1].map(text)}},
      sourceReleasePlaylistID: text(`youtube:${seedID}`),
    } : existingSeed;
    if (!seed?.catalogSongTitle?.stringValue || !seed.catalogArtistNames?.arrayValue?.values?.length ||
        !seed.sourceReleasePlaylistID?.stringValue) throw new Error(`Missing verified release metadata: ${seedID}`);
    for (const id of [seedID, ...ids]) {
      const doc = byID.get(id);
      if (!doc || doc.fields.isPublic?.booleanValue !== true) throw new Error(`Missing public clip: ${id}`);
      const fields = {catalogSongTitle: seed.catalogSongTitle, catalogArtistNames: seed.catalogArtistNames,
        catalogSongID: seed.sourceReleasePlaylistID};
      for (const key of Object.keys(fields)) {
        const current = doc.fields[key];
        const populated = current?.stringValue || current?.arrayValue?.values?.length;
        if (populated && JSON.stringify(current) !== JSON.stringify(fields[key])) {
          throw new Error(`Conflicting curated metadata: ${id}/${key}`);
        }
      }
      if (Object.keys(fields).every(key => JSON.stringify(doc.fields[key]) === JSON.stringify(fields[key]))) continue;
      planned.push({id, title: doc.fields.title?.stringValue, song: seed.catalogSongTitle.stringValue});
      writes.push({update: {name: doc.name, fields}, updateMask: {fieldPaths: Object.keys(fields)},
        currentDocument: {updateTime: doc.updateTime}});
    }
  }
  console.log(JSON.stringify({dryRun: !process.argv.includes('--apply'), planned}, null, 2));
  if (!process.argv.includes('--apply') || !writes.length) return;
  await client.post(`/${root}:commit`, {writes});
  const after = await read();
  const changed = new Set(writes.map(write => write.update.name));
  for (const write of writes) {
    const doc = after.find(item => item.name === write.update.name);
    if (!doc || Object.keys(write.update.fields).some(key =>
      JSON.stringify(doc.fields[key]) !== JSON.stringify(write.update.fields[key]))) throw new Error('Readback differs.');
  }
  for (const doc of before.filter(item => !changed.has(item.name))) {
    if (after.find(item => item.name === doc.name)?.updateTime !== doc.updateTime) {
      throw new Error('Unrelated content changed; review required.');
    }
  }
  console.log(JSON.stringify({linked: writes.length, verified: true, artistPermissionsChanged: false}));
});
await command.runner()({project: 'skydown-a6add', nonInteractive: true, json: true});
