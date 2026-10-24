// Authenticated read of PUBLIC content only. No writes, cookies, video downloads or retries.
import {createRequire} from 'node:module';
import path from 'node:path';
const cliRoot = process.argv[2];
if (!cliRoot || cliRoot.startsWith('--')) throw new Error('Pass firebase-tools directory.');
const requireCLI = createRequire(path.join(cliRoot, 'package.json'));
const {Command} = requireCLI('./lib/command.js');
const {requireAuth} = requireCLI('./lib/requireAuth.js');
const {Client} = requireCLI('./lib/apiv2.js');
const root = 'projects/skydown-a6add/databases/(default)/documents';
const command = new Command('operator:audit-public-video-links').before(requireAuth).action(async () => {
  const client = new Client({urlPrefix: 'https://firestore.googleapis.com', apiVersion: 'v1'});
  const response = (await client.post(`/${root}:runQuery`, {structuredQuery: {
    from: [{collectionId: 'videographyHub'}],
    where: {fieldFilter: {field: {fieldPath: 'isPublic'}, op: 'EQUAL', value: {booleanValue: true}}},
    select: {fields: ['title', 'sourceProvider', 'sourceFileID', 'externalURL'].map(fieldPath => ({fieldPath}))},
    limit: 1000,
  }})).body;
  const documents = response.filter(row => row.document).map(row => row.document);
  if (documents.length >= 1000) throw new Error('Incomplete inventory bound; refusing full audit.');
  const rows = documents.filter(doc => doc.fields.sourceProvider?.stringValue === 'youtube').map(doc => ({
    documentId: doc.name.split('/').pop(), title: doc.fields.title?.stringValue ?? '',
    videoId: doc.fields.sourceFileID?.stringValue ?? '', url: doc.fields.externalURL?.stringValue ?? '',
  }));
  if (process.argv.includes('--metadata-check')) {
    let next = 0;
    await Promise.all(Array.from({length: 3}, async () => {
      while (next < rows.length) {
        const row = rows[next++];
        if (!/^[A-Za-z0-9_-]{11}$/.test(row.videoId)) { row.status = 'invalid_video_id'; continue; }
        try {
          const query = new URLSearchParams({url: `https://www.youtube.com/watch?v=${row.videoId}`, format: 'json'});
          const metadata = await fetch(`https://www.youtube.com/oembed?${query}`, {signal: AbortSignal.timeout(8000)});
          row.http = metadata.status;
          // oEmbed errors alone do not distinguish deleted/private, restrictions and rate limits.
          row.status = metadata.ok ? 'metadata_available_not_playback_proof' : 'unverified_provider_response';
          if (metadata.ok) row.currentTitle = (await metadata.json()).title ?? '';
        } catch { row.status = 'unverified_network_error'; }
      }
    }));
  }
  console.log(JSON.stringify({readOnly: true, checkedAt: new Date().toISOString(), publicDocuments: documents.length,
    youtubeDocuments: rows.length, metadataChecked: process.argv.includes('--metadata-check'), rows}, null, 2));
});
await command.runner()({project: 'skydown-a6add', nonInteractive: true, json: true});
