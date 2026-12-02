import {readFileSync} from 'node:fs';
const read=p=>readFileSync(new URL('../'+p,import.meta.url),'utf8');
const files=['paid-ai-policy','paid-ai-reservation','estimated-ai-cost'];
for(const name of files){
  const source=read(`functions/src/security/${name}.js`);
  if(source.split('\n').length>180)throw Error(`${name}: focused module budget exceeded`);
  if(/require\(["'](?:firebase|genkit)|\bfetch\(/.test(source))throw Error(`${name}: injected modules must not initialize SDKs or call providers`);
}
const root=read('functions/index.js');
if(!root.includes('paidPolicyEnabled:process.env.AI_PAID_POLICY_V1_ENABLED === "true"') ||
  !root.includes('fundingEnabled:process.env.AI_REVENUE_FUNDING_ENABLED === "true"'))throw Error('Explicit rollout gates missing');
const appleStore=read('functions/src/payments/apple-native-store.js');
if(!root.includes('appleNativeStore.apply({uid, state: resolvedState})') ||
  !appleStore.includes('periodStartEpochSeconds: state.currentPeriodStartEpochSeconds || 0'))throw Error('Verified Apple window start missing');
if(root.indexOf('paidBudget.commit();')>root.indexOf('transaction.set(usageRef, {'))throw Error('Atomic budget wiring moved after usage writes');
if(!root.includes('return estimatedAiUnitCost('))throw Error('Server price floor wiring missing');
console.log('Paid AI focused source boundaries OK; not a whole-provider or live billing verification.');
