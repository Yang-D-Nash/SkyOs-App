// Owner-approved Adnan channel, reviewed Done Enough release. J3r-ry has no own channel.
// Dry run by default. No media downloads, account assignments or existing-video rewrites.
import {createRequire} from 'node:module';
import path from 'node:path';
import {approvedChannels, discoverPublicChannel} from './lib/public-youtube-channel-inventory.mjs';
const cliRoot = process.argv[2];
if (!cliRoot || cliRoot.startsWith('--')) throw new Error('Pass firebase-tools directory.');
const requireCLI = createRequire(path.join(cliRoot, 'package.json'));
const {Command} = requireCLI('./lib/command.js');
const {requireAuth} = requireCLI('./lib/requireAuth.js');
const {Client} = requireCLI('./lib/apiv2.js');
const root = 'projects/skydown-a6add/databases/(default)/documents';
const channel = approvedChannels.find(x => x.handle === 'Adnan39128');
const channelURL = 'https://www.youtube.com/@Adnan39128';
const reviewed = new Map([['M2eyX8VF1rk', 'videos'], ['_4jYfRtYIYI', 'shorts']]);
const str = stringValue => ({stringValue});
const command = new Command('operator:add-adnan-youtube').before(requireAuth).action(async () => {
  const inventory = await discoverPublicChannel(channel);
  const items = [...reviewed].map(([id, kind]) => {
    const item = inventory.items.find(x => x.id === id && x.kind === kind);
    if (!item) throw new Error(`Reviewed video missing or format changed: ${id}`);
    return item;
  });
  const client = new Client({urlPrefix: 'https://firestore.googleapis.com', apiVersion: 'v1'});
  const get = async relative => (await client.get(`/${root}/${relative}`)).body;
  const before = (await client.post(`/${root}:runQuery`, {structuredQuery: {
    from: [{collectionId: 'videographyHub'}], limit: 2000,
    select: {fields: ['sourceFileID', 'externalURL'].map(fieldPath => ({fieldPath}))},
  }})).body.filter(row => row.document).map(row => row.document);
  if (before.length >= 2000) throw new Error('Bounded catalog audit exceeded.');
  const page = await get('artistPages/zweizwei-adnan');
  const config = await get('videographyHubMeta/publicConfig');
  const oldCollabs = config.fields.collaborationItems.arrayValue.values;
  const collabs = structuredClone(oldCollabs);
  const adnan = collabs.find(x => x.mapValue?.fields?.id?.stringValue === 'produced-with-adnan');
  if (!adnan || page.fields?.artistName?.stringValue !== 'Adnan') throw new Error('Expected Adnan records missing.');
  const writes = [], created = [];
  for (const item of items) {
    if (before.some(d => d.fields.sourceFileID?.stringValue === item.id || d.fields.externalURL?.stringValue === item.url)) continue;
    writes.push({update: {name: `${root}/videographyHub/youtube-${item.id}`, fields: {
      title: str(item.title.trim()), projectName: str('Adnan'), catalogChannel: str('Adnan'),
      catalogCategory: str('music'), catalogSongTitle: str('Done Enough'), catalogSongID: str('youtube:M2eyX8VF1rk'),
      catalogArtistNames: {arrayValue: {values: ['Adnan', 'J3r-ry'].map(str)}},
      notes: str('Adnan · YouTube' + (item.kind === 'shorts' ? ' Short' : '')),
      sourceProvider: str('youtube'), sourceFileID: str(item.id), sourceChannelID: str(channel.id),
      sourceChannelHandle: str(channel.handle), sourceCatalogChannelID: str(channel.id), sourceContentKind: str(item.kind),
      externalURL: str(item.url), embedURL: str(`https://www.youtube.com/embed/${item.id}`),
      downloadURL: str(''), storagePath: str(''), fileName: str(`source-${item.id}`), mimeType: str('video/youtube'),
      uploaderName: str('Adnan'), uploaderID: str(''), uploaderEmail: str(''), email: str(''),
      isPublic: {booleanValue: true}, isHomeFeatured: {booleanValue: false},
      embeddingAllowed: {booleanValue: item.embeddingAllowed},
      createdAt: {timestampValue: item.publishedAt}, sourcePublishedAt: {timestampValue: item.publishedAt},
      importSource: str('owner-approved-adnan-channel-2026-10-24'),
    }}, currentDocument: {exists: false}, updateTransforms: [{fieldPath: 'importedAt', setToServerValue: 'REQUEST_TIME'}]});
    created.push(item.id);
  }
  const existingURL = page.fields.youtubeURL?.stringValue;
  if (existingURL && existingURL !== channelURL) throw new Error('Existing artist channel differs; preserve and review.');
  if (existingURL !== channelURL) writes.push({update: {name: page.name, fields: {youtubeURL: str(channelURL)}},
    updateMask: {fieldPaths: ['youtubeURL']}, currentDocument: {updateTime: page.updateTime},
    updateTransforms: [{fieldPath: 'updatedAt', setToServerValue: 'REQUEST_TIME'}]});
  const fields = adnan.mapValue.fields;
  for (const key of ['youtubeURLString', 'youtubeUrl']) {
    if (fields[key]?.stringValue && fields[key].stringValue !== channelURL) throw new Error('Collab channel differs; preserve and review.');
    fields[key] = str(channelURL);
  }
  if (JSON.stringify(collabs) !== JSON.stringify(oldCollabs)) writes.push({update: {name: config.name,
    fields: {collaborationItems: {arrayValue: {values: collabs}}}}, updateMask: {fieldPaths: ['collaborationItems']},
    currentDocument: {updateTime: config.updateTime}});
  console.log(JSON.stringify({dryRun: !process.argv.includes('--apply'), created, writes: writes.length,
    channelAssignedOnlyTo: 'Adnan', videoCredits: ['Adnan', 'J3r-ry'], existingVideosPreserved: before.length}));
  if (!process.argv.includes('--apply') || !writes.length) return;
  await client.post(`/${root}:commit`, {writes});
  for (const id of created) {
    const saved = await get(`videographyHub/youtube-${id}`);
    if (saved.fields.catalogSongID?.stringValue !== 'youtube:M2eyX8VF1rk' ||
      saved.fields.catalogArtistNames?.arrayValue?.values?.map(x => x.stringValue).join('|') !== 'Adnan|J3r-ry')
      throw new Error('Video-credit readback mismatch.');
  }
  const afterPage = await get('artistPages/zweizwei-adnan');
  const afterConfig = await get('videographyHubMeta/publicConfig');
  if (afterPage.fields.youtubeURL?.stringValue !== channelURL ||
    JSON.stringify(afterConfig.fields.collaborationItems.arrayValue.values) !== JSON.stringify(collabs))
    throw new Error('Channel-link readback mismatch.');
  console.log(JSON.stringify({verified: true, created: created.length, j3rRyChannelAssigned: false}));
});
await command.runner()({project: 'skydown-a6add', nonInteractive: true, json: true});
