// Make the two prepared non-selling pieces visible for browsing; never enable sales.
import {createRequire} from 'node:module';
import path from 'node:path';
const cliRoot = process.argv[2];
if (!cliRoot) throw new Error('Pass firebase-tools directory.');
const requireCLI = createRequire(path.join(cliRoot, 'package.json'));
const {Command} = requireCLI('./lib/command.js');
const {requireAuth} = requireCLI('./lib/requireAuth.js');
const {Client} = requireCLI('./lib/apiv2.js');
const root = 'projects/skydown-a6add/databases/(default)/documents';
const ids = ['catalog-main-full-zip', 'catalog-horizon-tank'];
const command = new Command('operator:publish-merch-previews').before(requireAuth).action(async () => {
  const client = new Client({urlPrefix: 'https://firestore.googleapis.com', apiVersion: 'v1'});
  const get = async id => (await client.get(`/${root}/${id}`)).body;
  const store = await get('appConfig/merchandiseStore');
  if (store.fields.isOpen?.booleanValue !== false) throw new Error('Store must remain closed.');
  const writes = [{verify: store.name, currentDocument: {updateTime: store.updateTime}}];
  for (const id of ids) {
    const product = await get(`merchandise/${id}`), f = product.fields;
    const variants = f.variants?.arrayValue?.values || [];
    if (f.source?.stringValue !== 'manual' || f.isArchived?.booleanValue !== false ||
        f.available?.booleanValue !== false || f.availableForSale?.booleanValue !== false ||
        !variants.length || variants.some(v => v.mapValue.fields.availableForSale?.booleanValue !== false ||
          v.mapValue.fields.imageURLs?.arrayValue?.values?.length !== 2)) {
      throw new Error(`Unexpected preview state: ${id}`);
    }
    writes.push({update: {name: product.name, fields: {isVisibleInApp: {booleanValue: true}}},
      updateMask: {fieldPaths: ['isVisibleInApp']}, currentDocument: {updateTime: product.updateTime},
      updateTransforms: [{fieldPath: 'updatedAt', setToServerValue: 'REQUEST_TIME'}]});
  }
  if (!process.argv.includes('--apply')) { console.log(JSON.stringify({preview: true, ids})); return; }
  await client.post(`/${root}:commit`, {writes});
  for (const id of ids) {
    const p = (await get(`merchandise/${id}`)).fields;
    if (p.isVisibleInApp?.booleanValue !== true || p.available?.booleanValue !== false ||
        p.availableForSale?.booleanValue !== false) throw new Error('Preview readback differs.');
  }
  console.log(JSON.stringify({visiblePreviewPieces: ids, salesEnabled: false, storeOpened: false, verified: true}));
});
await command.runner()({project: 'skydown-a6add', nonInteractive: true, json: true});
