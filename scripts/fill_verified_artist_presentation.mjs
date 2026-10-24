// Owner-requested enrichment. Missing fields only, exact provider identity, revision-checked commit.
// No account/role/commerce writes; dry run unless --apply. No media downloads.
import {createRequire} from 'node:module';
import path from 'node:path';
const cliRoot = process.argv[2];
if (!cliRoot || cliRoot.startsWith('--')) throw new Error('Pass firebase-tools directory.');
const requireCLI = createRequire(path.join(cliRoot, 'package.json'));
const {Command} = requireCLI('./lib/command.js');
const {requireAuth} = requireCLI('./lib/requireAuth.js');
const {Client} = requireCLI('./lib/apiv2.js');
const root = 'projects/skydown-a6add/databases/(default)/documents';
const roster = [
  ['4sFriYUii2u4qQo6KWVnMj', ['Adnan'], 'https://www.instagram.com/zweiachtadnan/'],
  ['1i8NrvRczqOFEdQu9il9iO', ['J3r-ry'], 'https://www.instagram.com/j3r_ry.g/'],
  ['7hpiHzP9aLLb5liDLxtwhM', ['JANNO']],
  ['063fLJsBxNLbnInxl0BnDg', ['MAVE040']],
  ['0OA5dgpVdwzI8K82m8FPxN', ['Tangajoe007']],
  ['08rIanUNO6en6coKEafyPO', ['Dangu', 'DANGU61']],
  ['63Sh0kQAWW3ZWn2aKDksbo', ['Yang D. Nash']],
  ['0Jmb7DXFkKxxRjqD70vi0e', ['ThaDude']],
  ['0OoRIo7pJjtLgg3qyf1oDS', ['NICMA MUSIC'], 'https://www.instagram.com/nicma.music/', 'nicma'],
];
const value = field => field?.stringValue?.trim() || '';
const key = text => text.toLowerCase().replace(/[^a-z0-9]/g, '');
function spotifyID(raw) {
  try {
    const u = new URL(raw);
    return u.protocol === 'https:' && u.hostname === 'open.spotify.com'
      ? u.pathname.match(/^\/artist\/([A-Za-z0-9]{22})\/?$/)?.[1] : undefined;
  } catch { return undefined; }
}
async function portrait(id, names) {
  const url = `https://open.spotify.com/artist/${id}`;
  const response = await fetch(`https://open.spotify.com/oembed?url=${encodeURIComponent(url)}`,
    {signal: AbortSignal.timeout(15000), redirect: 'error'});
  if (!response.ok) throw new Error(`Provider unavailable: ${names[0]}`);
  const data = await response.json();
  if (data.provider_name !== 'Spotify' || !names.some(name => key(name) === key(data.title || '')))
    throw new Error(`Provider identity differs: ${names[0]}`);
  const image = new URL(data.thumbnail_url);
  if (image.protocol !== 'https:' || image.username || image.password ||
      !['i.scdn.co', 'image-cdn-fa.spotifycdn.com', 'image-cdn-ak.spotifycdn.com'].includes(image.hostname))
    throw new Error(`Unexpected artwork host: ${names[0]}`);
  const reachable = await fetch(image, {method: 'HEAD', signal: AbortSignal.timeout(15000), redirect: 'error'});
  if (!reachable.ok || !reachable.headers.get('content-type')?.startsWith('image/'))
    throw new Error(`Artwork unreachable: ${names[0]}`);
  return image.href;
}
const command = new Command('operator:fill-verified-artist-presentation').before(requireAuth).action(async () => {
  const client = new Client({urlPrefix: 'https://firestore.googleapis.com', apiVersion: 'v1'});
  const fields = ['artistName', 'brand', 'profileImageURL', 'instagramURL', 'spotifyURL'];
  const read = async () => (await client.post(`/${root}:runQuery`, {structuredQuery: {
    from: [{collectionId: 'artistPages'}], limit: 100,
    select: {fields: fields.map(fieldPath => ({fieldPath}))},
  }})).body.filter(row => row.document).map(row => row.document);
  const pages = await read();
  if (pages.length >= 100) throw new Error('Inventory incomplete; refusing changes.');
  const changes = [], skipped = [];
  for (const [id, names, instagram, brand = 'zweizwei'] of roster) {
    const matching = pages.filter(page => value(page.fields?.brand) === brand &&
      (spotifyID(value(page.fields?.spotifyURL)) === id ||
        brand === 'nicma' && page.name.endsWith('/nicma-nicma-music') && !value(page.fields?.spotifyURL)) &&
      names.some(name => key(name) === key(value(page.fields?.artistName))));
    if (!matching.length) { skipped.push({name: names[0], reason: 'no exact existing profile'}); continue; }
    let image;
    if (matching.some(page => !value(page.fields?.profileImageURL))) image = await portrait(id, names);
    for (const page of matching) {
      const additions = {};
      if (!value(page.fields?.profileImageURL) && image) additions.profileImageURL = {stringValue: image};
      if (!value(page.fields?.instagramURL) && instagram) additions.instagramURL = {stringValue: instagram};
      if (!value(page.fields?.spotifyURL) && brand === 'nicma')
        additions.spotifyURL = {stringValue: `https://open.spotify.com/artist/${id}`};
      if (Object.keys(additions).length) changes.push({page, additions});
    }
  }
  // Explicit client canonicalization maps the legacy Mave document to MAVE040.
  // Reuse that canonical portrait; do not rewrite or bless the legacy Spotify ID.
  const canonicalMave = pages.find(page => page.name.endsWith('/zweizwei-mave040'));
  const legacyMave = pages.find(page => page.name.endsWith('/zweizwei-mave'));
  if (canonicalMave && legacyMave && !value(legacyMave.fields?.profileImageURL)) {
    const canonicalImage = value(canonicalMave.fields?.profileImageURL) ||
      value(changes.find(row => row.page.name === canonicalMave.name)?.additions.profileImageURL);
    if (canonicalImage) changes.push({page: legacyMave, additions: {profileImageURL: {stringValue: canonicalImage}}});
  }
  console.log(JSON.stringify({dryRun: !process.argv.includes('--apply'),
    changes: changes.map(({page, additions}) => ({document: page.name.split('/').at(-1),
      name: value(page.fields.artistName), fields: Object.keys(additions)})), skipped,
    existingValuesPreserved: true, rolesAndCreditsChanged: false, heroImagesChanged: false}, null, 2));
  if (!process.argv.includes('--apply') || !changes.length) return;
  await client.post(`/${root}:commit`, {writes: changes.map(({page, additions}) => ({
    update: {name: page.name, fields: additions}, updateMask: {fieldPaths: Object.keys(additions)},
    currentDocument: {updateTime: page.updateTime},
  }))});
  const after = await read();
  for (const {page, additions} of changes) {
    const result = after.find(row => row.name === page.name);
    for (const [field, expected] of Object.entries(additions)) {
      if (value(result?.fields?.[field]) !== value(expected)) throw new Error('Read-back mismatch.');
    }
    for (const field of fields.filter(field => !(field in additions))) {
      if (JSON.stringify(result?.fields?.[field]) !== JSON.stringify(page.fields?.[field]))
        throw new Error('Concurrent public-field change during verification; review required.');
    }
  }
  console.log(JSON.stringify({verified: true, documentsUpdated: changes.length,
    fieldsAdded: changes.reduce((n, row) => n + Object.keys(row.additions).length, 0)}));
});
await command.runner()({project: 'skydown-a6add', nonInteractive: true, json: true});
