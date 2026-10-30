// Owner-authorized existing runtime guard. Dry run by default; no provider calls.
import {createRequire} from 'node:module';
const requireCLI = createRequire(new URL('../functions/node_modules/firebase-tools/package.json', import.meta.url));
const {Command} = requireCLI('./lib/command.js');
const {requireAuth} = requireCLI('./lib/requireAuth.js');
const {Client} = requireCLI('./lib/apiv2.js');
const project = 'skydown-a6add';
const root = `projects/${project}/databases/(default)/documents`;
const document = `${root}/adminConfig/aiRuntime`;
const int = value => ({integerValue:String(value)});
const text = value => ({stringValue:value});
const fields = {
  costGuardEnabled:{booleanValue:true},
  costGuardrails:{mapValue:{fields:{dailyBurnCapMicros:int(100000)}}},
};
const masks = ['costGuardEnabled','costGuardrails.dailyBurnCapMicros'];
const command = new Command('operator:activate-ai-burn-protection').before(requireAuth).action(async()=>{
  const client = new Client({urlPrefix:'https://firestore.googleapis.com',apiVersion:'v1'});
  const before = (await client.get('/'+document)).body;
  if (!before.updateTime) throw new Error('Missing concurrency precondition.');
  const previousLimit = before.fields?.costGuardrails?.mapValue?.fields?.dailyBurnCapMicros;
  if (previousLimit && !('integerValue' in previousLimit)) throw new Error('Unexpected existing budget type.');
  const alreadyConfigured = before.fields?.costGuardEnabled?.booleanValue === true &&
    Number(previousLimit?.integerValue) === 100000;
  console.log(JSON.stringify({project,apply:process.argv.includes('--apply'),alreadyConfigured,
    previousExplicitLimit:previousLimit?.integerValue ?? null,newLimit:100000,
    unit:'legacy estimated cost micros, not verified invoice EUR',
    limitations:['owner exception unchanged','no Firebase invoice cap','no provider price reconciliation'],
    storePricesChanged:false,billingExportActivated:false}));
  if (alreadyConfigured || !process.argv.includes('--apply')) return;
  const auditId = `ai-burn-protection-${Date.now()}`;
  await client.post(`/projects/${project}/databases/(default)/documents:commit`,{writes:[
    {update:{name:document,fields},updateMask:{fieldPaths:masks},currentDocument:{updateTime:before.updateTime}},
    {update:{name:`${root}/adminOperationAudit/${auditId}`,fields:{
      action:text('owner_authorized_existing_ai_burn_guard'),
      at:{timestampValue:new Date().toISOString()},dailyBurnCapMicros:int(100000),
      previousExplicitLimit:previousLimit ?? {nullValue:null},
      previousCostGuardEnabled:before.fields?.costGuardEnabled ?? {nullValue:null},
      scope:text('Non-owner AI admission only; estimates, not invoice cap; no price or billing changes'),
    }},currentDocument:{exists:false}},
  ]});
  const after = (await client.get('/'+document)).body;
  if (after.fields?.costGuardEnabled?.booleanValue !== true ||
      Number(after.fields?.costGuardrails?.mapValue?.fields?.dailyBurnCapMicros?.integerValue) !== 100000) {
    throw new Error('Readback failed: do not claim activation.');
  }
  console.log(JSON.stringify({verified:true,updateTime:after.updateTime,auditId,
    note:'Live configuration committed and read back. No paid request executed; cached runtime adoption not proven.'}));
});
await command.runner()({project,nonInteractive:true});
