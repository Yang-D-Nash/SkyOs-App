// Explicit one-time content operation, not a recurring sync. Default is dry run; --apply creates only.
import {createRequire} from 'node:module';
import path from 'node:path';
import {approvedChannels, discoverPublicChannel} from './lib/public-youtube-channel-inventory.mjs';

const inventory = [];
const handle = process.argv.find(arg => arg.startsWith('--channel='))?.slice('--channel='.length);
const channels = handle ? approvedChannels.filter(channel => channel.handle === handle) : approvedChannels;
if (!channels.length) throw new Error('Channel is not in the owner-approved allowlist.');
for (const channel of channels) inventory.push(await discoverPublicChannel(channel));
if (process.argv.includes('--inventory')) {
  console.log(JSON.stringify({schemaVersion: 1, inventory}, null, 2));
} else {
  const cliRoot = process.argv[2];
  if (!cliRoot || cliRoot.startsWith('--')) throw new Error('Pass firebase-tools directory.');
  const requireCLI = createRequire(path.join(cliRoot, 'package.json'));
  const {Command} = requireCLI('./lib/command.js');
  const {requireAuth} = requireCLI('./lib/requireAuth.js');
  const {Client} = requireCLI('./lib/apiv2.js');
  const root = 'projects/skydown-a6add/databases/(default)/documents';
  const fields = ['title', 'projectName', 'sourceProvider', 'sourceFileID', 'externalURL', 'embedURL', 'downloadURL', 'isPublic', 'isHomeFeatured'];
  const value = s => ({stringValue: s});
  const videoId = fields => {
    if (fields.sourceProvider?.stringValue === 'youtube' && /^[A-Za-z0-9_-]{11}$/.test(fields.sourceFileID?.stringValue || '')) return fields.sourceFileID.stringValue;
    for (const key of ['externalURL', 'embedURL', 'downloadURL']) {
      try {
        const url = new URL(fields[key]?.stringValue);
        if (!['youtube.com', 'www.youtube.com', 'm.youtube.com', 'youtu.be', 'www.youtube-nocookie.com'].includes(url.hostname)) continue;
        const id = url.searchParams.get('v') || (url.hostname === 'youtu.be' ? url.pathname.slice(1) : url.pathname.match(/^\/(?:embed|shorts|live)\/([A-Za-z0-9_-]{11})/)?.[1]);
        if (/^[A-Za-z0-9_-]{11}$/.test(id || '')) return id;
      } catch (_) { /* Other providers are left untouched. */ }
    }
    return null;
  };
  const command = new Command('operator:import-public-youtube-channels').before(requireAuth).action(async () => {
    const client = new Client({urlPrefix: 'https://firestore.googleapis.com', apiVersion: 'v1'});
    const readExisting = async () => {
      const result = (await client.post(`/${root}:runQuery`, {structuredQuery: {
        from: [{collectionId: 'videographyHub'}], select: {fields: fields.map(fieldPath => ({fieldPath}))}, limit: 2000,
      }})).body;
      const docs = result.filter(row => row.document).map(row => row.document);
      if (docs.length >= 2000) throw new Error('Existing catalog exceeds bounded audit; stop.');
      return docs;
    };
    const existing = await readExisting();
    const known = new Set(existing.map(doc => videoId(doc.fields || {})).filter(Boolean));
    const seen = new Set(), skipped = [], additions = [];
    for (const group of inventory) for (const item of group.items) {
      if (seen.has(item.id)) continue;
      seen.add(item.id);
      if (known.has(item.id)) skipped.push(item.id);
      else additions.push(item);
    }
    console.log(JSON.stringify({dryRun: !process.argv.includes('--apply'), existingDocuments: existing.length,
      channels: inventory.map(g => ({name: g.channel.name, tabs: g.tabs, videos: g.items.length})),
      discovered: seen.size, existingPreserved: skipped.length, embeddingRestricted: additions.filter(x => !x.embeddingAllowed).map(x => x.id),
      additions: additions.map(x => ({id: x.id, title: x.title, channel: x.channelName, kind: x.kind}))}, null, 2));
    if (!process.argv.includes('--apply') || !additions.length) return;
    if (additions.length > 450) throw new Error('Import exceeds atomic batch bound.');
    const writes = additions.map(item => ({update: {name: `${root}/videographyHub/youtube-${item.id}`, fields: {
      title: value(item.title), projectName: value(item.channelName),
      catalogChannel: value(item.channelName),
      ...(item.releaseTitle ? {catalogCategory: value('music'), catalogSongTitle: value(item.releaseSongTitle),
        catalogArtistNames: {arrayValue: {values: item.releaseArtistNames.map(value)}},
        sourceReleasePlaylistID: value(item.releasePlaylistId)} : {}),
      notes: value(`${item.channelName} · YouTube${item.kind === 'shorts' ? ' Short' : item.kind === 'streams' ? ' Livestream' : ''}`),
      fileName: value(`source-${item.id}`), mimeType: value('video/youtube'),
      externalURL: value(item.url), embedURL: value(`https://www.youtube.com/embed/${item.id}`),
      downloadURL: value(''), storagePath: value(''), uploaderName: value(item.channelName),
      uploaderEmail: value(''), uploaderID: value(''), email: value(''),
      isPublic: {booleanValue: true}, isHomeFeatured: {booleanValue: false},
      sourceProvider: value('youtube'), sourceFileID: value(item.id),
      sourceChannelID: value(item.channelId), sourceChannelHandle: value(item.channelHandle),
      sourceCatalogChannelID: value(item.catalogChannelId),
      sourceContentKind: value(item.kind), importSource: value('owner-approved-public-channels-2026-10-16'),
      createdAt: {timestampValue: item.publishedAt}, sourcePublishedAt: {timestampValue: item.publishedAt},
      embeddingAllowed: {booleanValue: item.embeddingAllowed},
    }}, currentDocument: {exists: false}, updateTransforms: [
      {fieldPath: 'importedAt', setToServerValue: 'REQUEST_TIME'},
    ]}));
    // All-or-nothing create-only commit. Existing hand-edited/hidden/featured entries are never updated.
    await client.post(`/${root}:commit`, {writes});
    const after = await readExisting();
    for (const item of additions) {
      const saved = after.find(doc => doc.name.endsWith(`/youtube-${item.id}`))?.fields;
      if (!saved || saved.sourceFileID?.stringValue !== item.id || saved.title?.stringValue !== item.title ||
          saved.projectName?.stringValue !== item.channelName || saved.isPublic?.booleanValue !== true ||
          saved.isHomeFeatured?.booleanValue !== false) throw new Error(`Readback differs: ${item.id}`);
    }
    for (const old of existing) {
      const current = after.find(doc => doc.name === old.name);
      if (!current || current.updateTime !== old.updateTime) throw new Error('Existing content changed during import; review required.');
    }
    console.log(JSON.stringify({created: additions.length, existingPreserved: existing.length, verified: true,
      videosStoredInFirebase: false, storeChanged: false, automaticSync: false}));
  });
  await command.runner()({project: 'skydown-a6add', nonInteractive: true, json: true});
}
