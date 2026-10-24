// Public artist presentation fields only. No account IDs, private galleries or downloads.
import {createRequire} from 'node:module';
import path from 'node:path';
const cliRoot = process.argv[2];
if (!cliRoot || cliRoot.startsWith('--')) throw new Error('Pass firebase-tools directory.');
const requireCLI = createRequire(path.join(cliRoot, 'package.json'));
const {Command} = requireCLI('./lib/command.js');
const {requireAuth} = requireCLI('./lib/requireAuth.js');
const {Client} = requireCLI('./lib/apiv2.js');
const root = 'projects/skydown-a6add/databases/(default)/documents';
const text = field => field?.stringValue?.trim() || '';
const host = raw => { try { const url = new URL(raw); return url.protocol === 'https:' && !url.username && !url.password ? url.hostname : null; } catch { return null; } };
const command = new Command('operator:audit-public-artist-artwork').before(requireAuth).action(async () => {
  const client = new Client({urlPrefix: 'https://firestore.googleapis.com', apiVersion: 'v1'});
  const rows = (await client.post(`/${root}:runQuery`, {structuredQuery: {
    from: [{collectionId: 'artistPages'}], limit: 200,
    select: {fields: ['artistName', 'brand', 'profileImageURL', 'heroImageURL', 'instagramURL', 'spotifyURL', 'youtubeURL']
      .map(fieldPath => ({fieldPath}))},
  }})).body.filter(row => row.document).map(row => row.document);
  if (rows.length >= 200) throw new Error('Incomplete artwork inventory; stop.');
  const config = (await client.get(`/${root}/videographyHubMeta/publicConfig?mask.fieldPaths=collaborationItems`)).body;
  const artists = rows.map(row => {
    const f = row.fields;
    return {document: row.name.split('/').at(-1), name: text(f.artistName), brand: text(f.brand), profileImageHost: host(text(f.profileImageURL)),
      heroImageHost: host(text(f.heroImageURL)), instagram: text(f.instagramURL) || null,
      spotify: text(f.spotifyURL) || null, youtube: text(f.youtubeURL) || null};
  });
  const collaborations = (config.fields?.collaborationItems?.arrayValue?.values || []).map(row => {
    const f = row.mapValue.fields;
    return {name: text(f.name), role: text(f.role),
      spotifyArtistID: text(f.spotifyArtistID) || text(f.spotifyArtistId) || null,
      imageHost: host(text(f.imageURLString) || text(f.imageUrl)),
      instagram: text(f.instagramURLString) || text(f.instagramUrl) || null};
  });
  console.log(JSON.stringify({readOnly: true, checkedAt: new Date().toISOString(), artists, collaborations,
    totals: {artistPages: artists.length, profileImages: artists.filter(row => row.profileImageHost).length,
      heroImages: artists.filter(row => row.heroImageHost).length, collaborations: collaborations.length,
      collaborationImages: collaborations.filter(row => row.imageHost).length},
    limitations: ['Canonical presentation fields only; legacy aliases may require separate review.',
      'Stored URL is not proof of rights, identity, image quality or reachability.', 'No images downloaded or published.']}, null, 2));
});
await command.runner()({project: 'skydown-a6add', nonInteractive: true, json: true});
