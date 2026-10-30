// Explicit operator action; no provider send, bulk replay, Rules or billing changes.
import {createRequire} from 'node:module';
const requireCLI = createRequire(new URL('../functions/node_modules/firebase-tools/package.json', import.meta.url));
const {Command} = requireCLI('./lib/command.js');
const {requireAuth} = requireCLI('./lib/requireAuth.js');
const {Client} = requireCLI('./lib/apiv2.js');
const project = 'skydown-a6add', region = 'us-central1';
const names = ['notificationsV1','notificationChatMessage','notificationChatState','notificationOrderState','notificationSupportMessage','notificationDispatch'];
const command = new Command('operator:notification-rollout').before(requireAuth).action(async () => {
  const db = new Client({urlPrefix:'https://firestore.googleapis.com',apiVersion:'v1'});
  const fn = new Client({urlPrefix:'https://cloudfunctions.googleapis.com',apiVersion:'v2'});
  const root = `projects/${project}/databases/(default)/documents`;
  const runtime = (await db.get('/'+root+'/system/runtimeConfig')).body;
  const fields = runtime.fields || {};
  const previous = fields.notificationsV1?.mapValue?.fields || {};
  if (process.argv.includes('--pause')) {
    await db.patch('/'+root+'/system/runtimeConfig', {fields:{notificationsV1:{mapValue:{fields:{...previous,enabled:{booleanValue:false}}}}}},
      {queryParams:{'updateMask.fieldPaths':'notificationsV1','currentDocument.updateTime':runtime.updateTime}});
    console.log('Notification runtime paused; no jobs replayed or deleted.'); return;
  }
  if (!process.argv.includes('--apply')) throw Error('Explicit --apply or --pause required.');
  if (fields.lockdown?.booleanValue === true || fields.userWritesEnabled?.booleanValue === false) throw Error('Platform pause active.');
  for (const key of ['directChatEnabled','directChatRealtimeEnabled','directChatModerationReady','directChatDeletionReady']) {
    if (fields[key]?.booleanValue !== true) throw Error('Chat prerequisite not ready: '+key);
  }
  const wait = async (client, operation) => {
    for (let count=0;count<120;count++) {
      const row = (await client.get('/'+operation)).body;
      if (row.error) throw Error('Provider operation failed, code '+row.error.code);
      if (row.done) return;
      await new Promise(resolve=>setTimeout(resolve,4000));
    }
    throw Error('Provider operation timed out; runtime not activated.');
  };
  // Inspect everything before changing environment gates.
  const existing = await Promise.all(names.map(async name => {
    const resource = `projects/${project}/locations/${region}/functions/${name}`;
    const row = (await fn.get('/'+resource)).body;
    if (row.state !== 'ACTIVE') throw Error('Function not active: '+name);
    return {name,resource,row};
  }));
  const group = `projects/${project}/databases/(default)/collectionGroups/notificationDevices/indexes`;
  let indexes = (await db.get('/'+group)).body.indexes || [];
  const isIndex = row => row.name?.includes('/collectionGroups/notificationDevices/indexes/') && row.queryScope === 'COLLECTION' && row.fields?.[0]?.fieldPath === 'uid' && row.fields[0].order === 'ASCENDING' && row.fields?.[1]?.fieldPath === 'expiresAt' && row.fields[1].order === 'ASCENDING';
  if (!indexes.some(isIndex)) {
    const operation = (await db.post('/'+group,{queryScope:'COLLECTION',fields:[{fieldPath:'uid',order:'ASCENDING'},{fieldPath:'expiresAt',order:'ASCENDING'}]})).body;
    console.log('Creating only the required notification device index.');
    await wait(db,operation.name);
  }
  indexes = (await db.get('/'+group)).body.indexes || [];
  if (!indexes.some(row => isIndex(row) && row.state === 'READY')) throw Error('Required index not ready.');
  for (const {name,resource,row} of existing) {
    if (row.serviceConfig?.environmentVariables?.NOTIFICATIONS_V1_ENABLED !== 'true') {
      console.log('Enabling environment gate: '+name);
      const operation = (await fn.patch('/'+resource,{name:resource,serviceConfig:{environmentVariables:{...row.serviceConfig?.environmentVariables,NOTIFICATIONS_V1_ENABLED:'true'}}},
        {queryParams:{updateMask:'serviceConfig.environmentVariables'}})).body;
      await wait(fn,operation.name);
    }
    const verified = (await fn.get('/'+resource)).body;
    if (verified.state !== 'ACTIVE' || verified.serviceConfig?.environmentVariables?.NOTIFICATIONS_V1_ENABLED !== 'true') throw Error('Environment readback failed: '+name);
  }
  const current = (await db.get('/'+root+'/system/runtimeConfig')).body;
  if (current.updateTime !== runtime.updateTime) throw Error('Runtime changed during rollout; not overwritten.');
  const capacity = (key, fallback) => {
    const value = previous[key]?.integerValue;
    if (value == null) return fallback;
    if (!Number.isSafeInteger(Number(value)) || Number(value)<1 || Number(value)>500) throw Error('Existing capacity needs owner review: '+key);
    return Number(value);
  };
  const config = {...previous, enabled:{booleanValue:true}, chats:{booleanValue:true},orders:{booleanValue:true},support:{booleanValue:true},
    globalDaily:{integerValue:String(capacity('globalDaily',500))},userDaily:{integerValue:String(capacity('userDaily',50))}};
  await db.patch('/'+root+'/system/runtimeConfig',{fields:{notificationsV1:{mapValue:{fields:config}}}},
    {queryParams:{'updateMask.fieldPaths':'notificationsV1','currentDocument.updateTime':runtime.updateTime}});
  const after = (await db.get('/'+root+'/system/runtimeConfig')).body.fields?.notificationsV1?.mapValue?.fields;
  if (after?.enabled?.booleanValue !== true) throw Error('Runtime readback failed.');
  console.log(JSON.stringify({verified:true,project,functions:names,indexReady:true,globalDaily:config.globalDaily.integerValue,userDaily:config.userDaily.integerValue,
    providerSendAttempted:false,replayedJobs:0,rulesChanged:false,billingChanged:false,invoiceCap:false}));
});
await command.runner()({project,nonInteractive:true});
