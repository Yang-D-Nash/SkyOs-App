// Explicit owner-requested public content additions. Dry run by default; no account assignments.
import {createRequire} from 'node:module';
import path from 'node:path';
const cliRoot = process.argv[2];
if (!cliRoot || cliRoot.startsWith('--')) throw new Error('Pass firebase-tools directory.');
const requireCLI = createRequire(path.join(cliRoot, 'package.json'));
const {Command} = requireCLI('./lib/command.js');
const {requireAuth} = requireCLI('./lib/requireAuth.js');
const {Client} = requireCLI('./lib/apiv2.js');
const root = 'projects/skydown-a6add/databases/(default)/documents';
const artists = [
  {name: 'Adnan', slug: 'adnan', spotify: '4sFriYUii2u4qQo6KWVnMj'},
  {name: 'J3r-ry', slug: 'j3r-ry', spotify: '1i8NrvRczqOFEdQu9il9iO'},
];
const str = stringValue => ({stringValue});
const key = value => value.toLowerCase().replace(/[^a-z0-9]/g, '');
const command = new Command('operator:add-adnan-j3r-ry').before(requireAuth).action(async () => {
  const client = new Client({urlPrefix: 'https://firestore.googleapis.com', apiVersion: 'v1'});
  const query = async collectionId => (await client.post(`/${root}:runQuery`, {
    structuredQuery: {from: [{collectionId}], limit: 100},
  })).body.filter(row => row.document).map(row => row.document);
  const pages = await query('artistPages');
  if (pages.length >= 100) throw new Error('Artist-page audit bound reached.');
  const config = (await client.get(`/${root}/videographyHubMeta/publicConfig`)).body;
  if (!config.updateTime) throw new Error('Existing collaboration config required.');
  const existing = config.fields?.collaborationItems?.arrayValue?.values || [];
  const collabs = [...existing], writes = [], addedPages = [], addedCollabs = [];
  for (const artist of artists) {
    const name = `${root}/artistPages/zweizwei-${artist.slug}`;
    const page = pages.find(doc => doc.name === name ||
      doc.fields?.brand?.stringValue === 'zweizwei' && key(doc.fields?.artistName?.stringValue || '') === key(artist.name));
    if (!page) {
      writes.push({update: {name, fields: {
        brand: str('zweizwei'), artistName: str(artist.name),
        spotifyURL: str(`https://open.spotify.com/artist/${artist.spotify}`),
        editorUids: {arrayValue: {values: []}}, studioPriceList: {arrayValue: {values: []}},
      }}, currentDocument: {exists: false}, updateTransforms: [
        {fieldPath: 'createdAt', setToServerValue: 'REQUEST_TIME'},
        {fieldPath: 'updatedAt', setToServerValue: 'REQUEST_TIME'},
      ]});
      addedPages.push(artist.name);
    } else if (page.fields?.artistName?.stringValue !== artist.name ||
      page.fields?.spotifyURL?.stringValue !== `https://open.spotify.com/artist/${artist.spotify}`) {
      throw new Error(`Existing page differs; preserve and review: ${artist.name}`);
    }
    const existingCollab = existing.find(value => {
      const f = value.mapValue?.fields || {};
      return key(f.name?.stringValue || '') === key(artist.name) ||
        (f.spotifyArtistID?.stringValue || f.spotifyArtistId?.stringValue) === artist.spotify;
    });
    if (!existingCollab) {
      collabs.push({mapValue: {fields: {
        id: str(`produced-with-${artist.slug}`), name: str(artist.name), role: str('Artist'),
        highlight: str(''), vibe: str(''), spotifyArtistID: str(artist.spotify), spotifyArtistId: str(artist.spotify),
      }}});
      addedCollabs.push(artist.name);
    }
  }
  if (addedCollabs.length) writes.push({update: {name: config.name,
    fields: {collaborationItems: {arrayValue: {values: collabs}}}},
    updateMask: {fieldPaths: ['collaborationItems']}, currentDocument: {updateTime: config.updateTime}});
  console.log(JSON.stringify({dryRun: !process.argv.includes('--apply'), addedPages, addedCollabs,
    preservedCollabs: existing.length, writes: writes.length, editorAccountsAssigned: false, videosChanged: false}));
  if (!process.argv.includes('--apply') || !writes.length) return;
  await client.post(`/${root}:commit`, {writes});
  const afterPages = await query('artistPages');
  const afterConfig = (await client.get(`/${root}/videographyHubMeta/publicConfig`)).body;
  for (const artist of artists) {
    const page = afterPages.find(doc => doc.name === `${root}/artistPages/zweizwei-${artist.slug}`);
    if (page?.fields?.artistName?.stringValue !== artist.name ||
      page.fields.spotifyURL?.stringValue !== `https://open.spotify.com/artist/${artist.spotify}`)
      throw new Error('Artist-page post-write verification failed.');
  }
  const after = afterConfig.fields.collaborationItems.arrayValue.values;
  if (JSON.stringify(after.slice(0, existing.length)) !== JSON.stringify(existing))
    throw new Error('Existing collaborations changed; review required.');
  console.log(JSON.stringify({verified: true, artistPages: artists.map(x => x.name), collaborations: after.length}));
});
await command.runner()({project: 'skydown-a6add', nonInteractive: true, json: true});
