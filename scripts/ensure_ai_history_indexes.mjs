// Additive operator rollout: only the three checked-in AI history indexes.
// No document reads, rules changes, index deletion or unrelated deployment.
import {createRequire} from 'node:module';
import {readFile} from 'node:fs/promises';
import path from 'node:path';
const cliRoot = process.argv[2];
if (!cliRoot || cliRoot.startsWith('--')) throw new Error('Pass firebase-tools directory.');
const requireCLI = createRequire(path.join(cliRoot, 'package.json'));
const {Command} = requireCLI('./lib/command.js');
const {requireAuth} = requireCLI('./lib/requireAuth.js');
const {Client} = requireCLI('./lib/apiv2.js');
const project = 'skydown-a6add';
const base = `projects/${project}/databases/(default)/collectionGroups`;
const config = JSON.parse(await readFile(new URL('../firestore.indexes.json', import.meta.url), 'utf8'));
const wanted = config.indexes.filter(index => ['aiEntries', 'aiSessions'].includes(index.collectionGroup));
if (wanted.length !== 3 || wanted.some(index => index.queryScope !== 'COLLECTION'))
  throw new Error('Unexpected history index contract.');
const signature = index => JSON.stringify({scope: index.queryScope,
  fields: index.fields.filter(field => field.fieldPath !== '__name__')});
const command = new Command('operator:ensure-ai-history-indexes').before(requireAuth).action(async () => {
  const client = new Client({urlPrefix: 'https://firestore.googleapis.com', apiVersion: 'v1'});
  for (const group of ['aiEntries', 'aiSessions']) {
    const endpoint = `/${base}/${group}/indexes`;
    const existing = (await client.get(endpoint)).body;
    if (existing.nextPageToken) throw new Error('Paginated index listing; stop rather than assume missing.');
    for (const index of wanted.filter(item => item.collectionGroup === group)) {
      const match = (existing.indexes || []).find(item => signature(item) === signature(index));
      if (match) {
        console.log(JSON.stringify({collection: group, fields: index.fields, state: match.state, action: 'unchanged'}));
      } else if (process.argv.includes('--apply')) {
        const operation = (await client.post(endpoint, {queryScope: index.queryScope, fields: index.fields})).body;
        console.log(JSON.stringify({collection: group, fields: index.fields, action: 'creation-requested', operation: operation.name}));
      } else {
        console.log(JSON.stringify({collection: group, fields: index.fields, action: 'missing', dryRun: true}));
      }
    }
  }
});
await command.runner()({project, nonInteractive: true, json: true});
