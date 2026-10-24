// Read-only public content inventory. No auth, account, order or private-cost reads.
const root = 'https://firestore.googleapis.com/v1/projects/skydown-a6add/databases/(default)/documents';
const text = value => value?.stringValue ?? '';
const array = value => value?.arrayValue?.values ?? [];
const read = async relative => {
  const response = await fetch(`${root}/${relative}`, {signal: AbortSignal.timeout(20000)});
  if (!response.ok) throw new Error(`Public content read failed (${response.status}); no permission changes attempted.`);
  return response.json();
};
const key = value => value.trim().normalize('NFKC').toLocaleLowerCase('en-US');
const publicURL = value => {
  if (!value) return null;
  try {
    const url = new URL(value);
    return url.protocol === 'https:' && !url.username && !url.password ? url.href : null;
  } catch { return null; }
};
const config = await read('videographyHubMeta/publicConfig?mask.fieldPaths=collaborationItems');
const videos = [];
let cursor = '';
const cursors = new Set();
do {
  const query = new URLSearchParams({pageSize: '100'});
  for (const field of ['title', 'isPublic', 'externalURL', 'catalogArtistNames', 'catalogCategory', 'catalogSongTitle'])
    query.append('mask.fieldPaths', field);
  if (cursor) query.set('pageToken', cursor);
  const page = await read(`videographyHub?${query}`);
  videos.push(...(page.documents ?? []).filter(doc => doc.fields?.isPublic?.booleanValue === true));
  cursor = page.nextPageToken ?? '';
  if (cursor && (cursors.has(cursor) || cursors.size >= 99)) throw new Error('Catalog pagination incomplete; refusing completeness claim.');
  cursors.add(cursor);
} while (cursor);
const artists = array(config.fields?.collaborationItems).map(row => {
  const f = row.mapValue?.fields ?? {};
  const name = text(f.name);
  const instagram = publicURL(text(f.instagramURLString) || text(f.instagramUrl));
  const youtube = publicURL(text(f.youtubeURLString) || text(f.youtubeUrl));
  const spotify = text(f.spotifyArtistID) || text(f.spotifyArtistId);
  const works = videos.filter(doc => array(doc.fields.catalogArtistNames).some(credit => key(text(credit)) === key(name)))
    .map(doc => ({id: doc.name.split('/').pop(), title: text(doc.fields.title),
      url: publicURL(text(doc.fields.externalURL)), category: text(doc.fields.catalogCategory),
      song: text(doc.fields.catalogSongTitle)}));
  return {id: text(f.id), name, role: text(f.role), instagram, youtube,
    spotifyReference: spotify || null, works,
    gaps: [!instagram && 'instagram_missing_or_invalid', !youtube && 'youtube_missing_or_invalid',
      !spotify && 'spotify_missing', !works.length && 'no_explicit_catalog_credit'].filter(Boolean)};
});
const known = new Set(artists.map(artist => key(artist.name)));
const creditedWithoutCollaborationProfile = [...new Set(videos.flatMap(doc =>
  array(doc.fields.catalogArtistNames).map(text)).filter(name => name && !known.has(key(name))))].sort();
console.log(JSON.stringify({readOnly: true, checkedAt: new Date().toISOString(),
  publicVideos: videos.length, collaborations: artists.length, artists,
  creditedWithoutCollaborationProfile,
  videosWithoutExplicitArtists: videos.filter(doc => !array(doc.fields.catalogArtistNames).length).map(doc => ({
    id: doc.name.split('/').pop(), title: text(doc.fields.title)})),
  limitations: ['Stored links are not verified identities or reachable contacts.',
    'Artist metadata is not a production-role credit or account permission.',
    'No inference from titles, faces or roster membership; no claim of internet-wide completeness.']}, null, 2));
