// Read-only, allowlisted metadata. Never print login objects, environment maps or tokens.
import {createRequire} from 'node:module';
import {createHash} from 'node:crypto';
const requireCLI = createRequire(new URL('../functions/node_modules/firebase-tools/package.json', import.meta.url));
const {Command} = requireCLI('./lib/command.js');
const {requireAuth} = requireCLI('./lib/requireAuth.js');
const {Client} = requireCLI('./lib/apiv2.js');
const project = 'skydown-a6add';
const month = new Date().toLocaleDateString('en-CA', {timeZone:'Europe/Berlin'}).slice(0,7);
const command = new Command('operator:inspect-notifications').before(requireAuth).action(async () => {
  const db = new Client({urlPrefix:'https://firestore.googleapis.com',apiVersion:'v1'});
  const get = async path => { try { return (await db.get(`/projects/${project}/databases/(default)/documents/${path}`)).body; } catch(e) { if (e.status === 404 || e.statusCode === 404) return null; throw Error(`Read failed (${e.status || e.statusCode || 'unknown'})`); } };
  const runtime = await get('system/runtimeConfig');
  const fields = runtime?.fields || {};
  const flags = ['directChatEnabled','directChatRealtimeEnabled','directChatModerationReady','directChatDeletionReady','lockdown','userWritesEnabled'];
  const snapshots = {};
  for (const path of [`systemMetrics/projectBilling_${month}`,'adminConfig/projectBillingSnapshot']) {
    const snap = await get(path);
    snapshots[path] = {exists:!!snap, values:Object.fromEntries(['currency','totalCostEur','monthKey','source','totalActualCostMicros','updatedAt'].map(key => {
      const value = snap?.fields?.[key] || {}; return [key, value.stringValue ?? value.doubleValue ?? value.integerValue ?? value.timestampValue ?? null];
    }))};
  }
  const functions = new Client({urlPrefix:'https://cloudfunctions.googleapis.com',apiVersion:'v2'});
  const rows = (await functions.get(`/projects/${project}/locations/us-central1/functions?pageSize=1000`)).body.functions || [];
  const rules = new Client({urlPrefix:'https://firebaserules.googleapis.com',apiVersion:'v1'});
  const release = (await rules.get(`/projects/${project}/releases/cloud.firestore`)).body;
  const source = (await rules.get('/'+release.rulesetName)).body.source.files.map(row=>row.content).join('\n');
  const ruleMetadata = {ruleset:release.rulesetName,sha256:createHash('sha256').update(source).digest('hex'),
    manualFulfillmentBlockPresent:source.includes('match /manualMerchFulfillment/'),notificationSpecificBlockPresent:source.includes('match /notificationInbox/')};
  const names = ['notificationsV1','notificationChatMessage','notificationChatState','notificationOrderState','notificationSupportMessage','notificationDispatch','saveManualMerchFulfillment','deleteCurrentUserAccount','processDueReminders','directChat'];
  console.log(JSON.stringify({project,readOnly:true,flags:Object.fromEntries(flags.map(k=>[k,fields[k]?.booleanValue ?? null])),
    notificationConfig:fields.notificationsV1?.mapValue?.fields || null, billingSnapshots:snapshots,rules:ruleMetadata,
    functions:names.map(name=>{const row=rows.find(r=>r.name.endsWith('/'+name));return {name,exists:!!row,state:row?.state || null,gate:row?.serviceConfig?.environmentVariables?.NOTIFICATIONS_V1_ENABLED || null};})},null,2));
});
await command.runner()({project,nonInteractive:true});
