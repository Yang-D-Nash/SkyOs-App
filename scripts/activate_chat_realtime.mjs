// Narrow operator rollout: exact emulator-tested source, no unrelated local Rules deploy.
import {createRequire} from 'node:module';
import {readFileSync} from 'node:fs';
import {createHash} from 'node:crypto';
const requireCLI=createRequire(new URL('../functions/node_modules/firebase-tools/package.json',import.meta.url));
const {Command}=requireCLI('./lib/command.js');
const {requireAuth}=requireCLI('./lib/requireAuth.js');
const {Client}=requireCLI('./lib/apiv2.js');
const project='skydown-a6add';
const sourcePath=process.argv.find(x=>x.startsWith('--source='))?.slice(9);
const expected=process.argv.find(x=>x.startsWith('--base='))?.slice(7);
if(!sourcePath || !expected)throw Error('Require --source=<tested rules> and --base=<observed ruleset>.');
const source=readFileSync(sourcePath,'utf8');
const hash=createHash('sha256').update(source).digest('hex');
const root=`projects/${project}/databases/(default)/documents`;
const command=new Command('operator:activate-chat-realtime').before(requireAuth).action(async()=>{
  const rules=new Client({urlPrefix:'https://firebaserules.googleapis.com',apiVersion:'v1'});
  const store=new Client({urlPrefix:'https://firestore.googleapis.com',apiVersion:'v1'});
  const runtime=(await store.get('/'+root+'/system/runtimeConfig')).body;
  const fields=runtime.fields||{};
  for(const key of ['directChatEnabled','directChatModerationReady','directChatDeletionReady']) {
    if(fields[key]?.booleanValue!==true)throw Error('Required rollout gate missing: '+key);
  }
  if(fields.lockdown?.booleanValue===true || fields.userWritesEnabled?.booleanValue===false)throw Error('Platform pause active.');
  const release=(await rules.get(`/projects/${project}/releases/cloud.firestore`)).body;
  if(release.rulesetName!==expected)throw Error('Live rules changed; rebuild and retest narrow source.');
  const live=(await rules.get('/'+expected)).body.source.files[0].content;
  const start=source.indexOf('    function chatRealtimeLifecycle(uid)');
  const end=source.indexOf('    match /{document=**}',start);
  if(start<0 || end<0 || (source.slice(0,start)+source.slice(end)).trimEnd()!==live.trimEnd())throw Error('Source contains changes outside explicit realtime block.');
  if(!source.includes('request.query.limit <= 30') || !source.includes('request.query.limit <= 40') ||
      !source.includes('directChatRealtimeEnabled'))throw Error('Missing bounded opt-in Rules.');
  console.log(JSON.stringify({apply:process.argv.includes('--apply'),sha256:hash,base:expected,
    limits:{inbox:30,messages:40},invoiceCap:false,appCheckForDirectReads:'not globally enforced'}));
  if(!process.argv.includes('--apply'))return;
  const created=(await rules.post(`/projects/${project}/rulesets`,{source:{files:[{name:'firestore.rules',content:source}]}})).body;
  const fresh=(await rules.get(`/projects/${project}/releases/cloud.firestore`)).body;
  if(fresh.rulesetName!==expected)throw Error('Live rules changed during preparation; release untouched.');
  await rules.patch(`/projects/${project}/releases/cloud.firestore`,{
    release:{name:`projects/${project}/releases/cloud.firestore`,rulesetName:created.name},updateMask:'rulesetName'});
  const readback=(await rules.get(`/projects/${project}/releases/cloud.firestore`)).body;
  if(readback.rulesetName!==created.name)throw Error('Rules release readback failed; realtime gate not activated.');
  // Only this flag is changed; do not overwrite chat limits, platform flags or revisions.
  await store.post(`/projects/${project}/databases/(default)/documents:commit`,{writes:[
    {update:{name:root+'/system/runtimeConfig',fields:{directChatRealtimeEnabled:{booleanValue:true}}},
      updateMask:{fieldPaths:['directChatRealtimeEnabled']},currentDocument:{updateTime:runtime.updateTime}},
    {update:{name:root+'/directChatOperationAudit/realtime-rollout-20261030',fields:{
      action:{stringValue:'owner_authorized_realtime_rollout'},at:{timestampValue:new Date().toISOString()},
      ruleset:{stringValue:created.name},previousRuleset:{stringValue:expected},sha256:{stringValue:hash},
      note:{stringValue:'Bounded foreground listeners; no automatic polling, no EUR billing cap; no client installation'},
    }},currentDocument:{exists:false}},
  ]});
  const after=(await store.get('/'+root+'/system/runtimeConfig')).body;
  if(after.fields?.directChatRealtimeEnabled?.booleanValue!==true)throw Error('Realtime gate readback failed.');
  console.log(JSON.stringify({verified:true,ruleset:created.name,previousRuleset:expected,sha256:hash,
    realtimeEnabled:true,deviceDeliveryVerified:false}));
});
await command.runner()({project,nonInteractive:true});
