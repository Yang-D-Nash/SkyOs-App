// Read-only masked subscription configuration/aggregate. No user/request content; never prints credentials.
import {createRequire} from 'node:module';
const requireCLI = createRequire(new URL('../functions/node_modules/firebase-tools/package.json', import.meta.url));
const {Command} = requireCLI('./lib/command.js');
const {requireAuth} = requireCLI('./lib/requireAuth.js');
const {Client} = requireCLI('./lib/apiv2.js');
const decode = v => {
  if (!v) return null;
  if (v.mapValue) return Object.fromEntries(Object.entries(v.mapValue.fields || {}).map(([k,x])=>[k,decode(x)]));
  if (v.arrayValue) return (v.arrayValue.values || []).map(decode);
  if ('integerValue' in v) return Number(v.integerValue);
  for (const key of ['doubleValue','booleanValue','stringValue','timestampValue']) if (key in v) return v[key];
  return null;
};
const specs = [
  ['appConfig/paymentMethods',['aiSubscriptions']],
  ['adminConfig/aiRuntime',['costGuardEnabled','hardDailyCaps','globalDailyCaps','costGuardrails',
    'planRouting','costEstimates','agentProvider','fallbackAgentProvider']],
  ['adminConfig/aiPaidPolicy',['enabled','schemaVersion','currency','revision','plans']],
  [`aiTextRouteBudgets/${new Date().toISOString().slice(0,7)}`,
    ['currency','month','revision','reservedEurMicros','limitEurMicros','model','location']],
];
const command = new Command('operator:read-ai-subscription-readiness').before(requireAuth).action(async()=>{
  const client = new Client({urlPrefix:'https://firestore.googleapis.com',apiVersion:'v1'});
  console.log(JSON.stringify({observedAt:new Date().toISOString(),project:'skydown-a6add',readOnly:true,
    documentTargets:specs.length,readsRequestsOrUsers:false,providerCalls:0,configurationWrites:0}));
  for (const [doc,paths] of specs) {
    try {
      const {body} = await client.get('/projects/skydown-a6add/databases/(default)/documents/'+doc+'?'+paths.map(p=>'mask.fieldPaths='+encodeURIComponent(p)).join('&'));
      console.log(JSON.stringify({doc,exists:true,fields:decode({mapValue:{fields:body.fields || {}}})},null,2));
    } catch (error) {
      const rawStatus = error?.status || error?.statusCode || error?.context?.response?.statusCode;
      const numericStatus = Number(rawStatus);
      const status = Number.isInteger(numericStatus) && numericStatus >= 100 && numericStatus <= 599
        ? numericStatus : null;
      console.log(JSON.stringify({doc,exists:status === 404 ? false : null,status,
        error:status === 404 ? 'not_found' : 'read_failed'}));
    }
  }
});
await command.runner()({project:'skydown-a6add',nonInteractive:true});
