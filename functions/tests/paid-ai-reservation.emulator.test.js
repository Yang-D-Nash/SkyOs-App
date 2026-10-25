"use strict";
const test=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const path=require('node:path');
const admin=require('firebase-admin');
const {initializeTestEnvironment,assertFails}=require('@firebase/rules-unit-testing');
const {getDoc,setDoc,deleteDoc,doc}=require('firebase/firestore');
const {preparePaidAiReservation}=require('../src/security/paid-ai-reservation');
const {paidAiWindow}=require('../src/security/paid-ai-policy');
const {runAuthorizedAiText}=require('../src/security/ai-text-stream');
const projectId='demo-skydown-paid-ai';
const now=Date.UTC(2026,9,25);
const entitlement={plan:'creator',provider:'app_store',environment:'Production',status:'active',productId:'creator.monthly',
  policyRevision:'reviewed_v1',periodStartEpochSeconds:Date.UTC(2026,9,10)/1000,
  periodEndEpochSeconds:Date.UTC(2026,10,10)/1000};
const policy={enabled:true,schemaVersion:1,revision:'reviewed_v1',currency:'EUR',plans:{creator:{
  productIds:['creator.monthly'],budgetEurMicros:24000,quotas:{text:100,visual:0,agent:0},
  routes:[{kind:'text',provider:'google_vertex',model:'local-fake',minimumReservationEurMicros:12000}]}}};
let environment,app,db;
const request=id=>({kind:'text',requestId:id,estimatedUnitMicros:12000,estimateCurrency:'EUR',weight:1,
  expectedPlan:'creator',provider:'google_vertex',model:'local-fake'});
const reserve=(id,changes={})=>db.runTransaction(async transaction=>{
  const result=await preparePaidAiReservation({transaction,firestore:db,uid:'buyer',enabled:true,now,
    request:{...request(id),...changes}});
  if(!result.allowed) throw Error(result.reason);
  result.commit();
  // Simulates the existing daily-counter write in the same transaction.
  transaction.set(db.doc('users/buyer/aiUsage/day'),{lastRequest:id},{merge:true});
  return result;
});
test.before(async()=>{
  assert.match(process.env.FIRESTORE_EMULATOR_HOST||'',/^(127\.0\.0\.1|localhost):\d+$/,
    'Refuse production or nonlocal Firestore');
  environment=await initializeTestEnvironment({projectId,firestore:{rules:
    fs.readFileSync(path.resolve(__dirname,'../../firestore.rules'),'utf8')}});
  app=admin.initializeApp({projectId},'paid-ai-local');db=app.firestore();
});
test.beforeEach(async()=>{
  await environment.clearFirestore();
  const batch=db.batch();
  batch.set(db.doc('users/buyer'),{role:'user'});
  batch.set(db.doc('users/buyer/entitlements/ai'),entitlement);
  batch.set(db.doc('adminConfig/aiPaidPolicy'),policy);
  batch.set(db.doc('accountCommerceLifecycle/buyer'),{status:'active'});
  await batch.commit();
});
test.after(async()=>{if(environment)await environment.cleanup();if(app)await app.delete();});

test('parallel requests cannot exceed the period budget',async()=>{
  const outcomes=await Promise.allSettled([reserve('a'),reserve('b'),reserve('c')]);
  assert.equal(outcomes.filter(x=>x.status==='fulfilled').length,2);
  const ledger=(await db.doc(`users/buyer/aiPaidBudgets/${paidAiWindow(entitlement,now).id}`).get()).data();
  assert.equal(ledger.reservedEurMicros,24000);assert.equal(ledger.counts.text,2);
  assert.equal((await db.collection('users/buyer/aiPaidRequests').get()).size,2);
});
test('parallel duplicate IDs reserve once, and do not authorize a second provider run',async()=>{
  let generations=0;
  const run=()=>runAuthorizedAiText({authorize:()=>reserve('same'),generate:async()=>{generations++;return 'local';}});
  const outcomes=await Promise.allSettled([run(),run()]);
  assert.equal(outcomes.filter(x=>x.status==='fulfilled').length,1);
  assert.equal(generations,1);
  assert.equal((await db.collection('users/buyer/aiPaidRequests').get()).size,1);
});
test('rejected budget cannot start a provider or change daily counters',async()=>{
  await reserve('a');await reserve('b');let generations=0;
  await assert.rejects(runAuthorizedAiText({authorize:()=>reserve('c'),generate:async()=>{generations++;}}),/paid_period_budget_reached/);
  assert.equal(generations,0);
  assert.equal((await db.doc('users/buyer/aiUsage/day').get()).data().lastRequest,'b');
});
test('deletion marker and inactive entitlement block new reservations',async()=>{
  await db.doc('accountCommerceLifecycle/buyer').set({status:'deleting'});
  await assert.rejects(reserve('a'),/paid_account_unavailable/);
  await db.doc('accountCommerceLifecycle/buyer').set({status:'active'});
  await db.doc('users/buyer/entitlements/ai').update({status:'expired'});
  await assert.rejects(reserve('b'),/paid_period_unverified/);
  assert.equal((await db.collection('users/buyer/aiPaidRequests').get()).size,0);
});
test('old contracts and missing provider currency fail closed when the gate is explicitly on',async()=>{
  await db.doc('users/buyer/entitlements/ai').update({policyRevision:'old'});
  await assert.rejects(reserve('a'),/paid_terms_migration_required/);
  await db.doc('users/buyer/entitlements/ai').set(entitlement);
  await assert.rejects(reserve('b',{estimateCurrency:'USD'}),/paid_estimate_unverified/);
});
test('same request ID remains blocked after renewal, new ID uses a new verified window',async()=>{
  await reserve('same');
  const renewed={...entitlement,periodStartEpochSeconds:Date.UTC(2026,9,20)/1000,
    periodEndEpochSeconds:Date.UTC(2026,10,20)/1000};
  await db.doc('users/buyer/entitlements/ai').set(renewed);
  await assert.rejects(reserve('same'),/paid_request_already_reserved/);
  assert.equal((await reserve('new')).ledger.reservedEurMicros,12000);
});
test('private budgets and request records cannot be read or forged by clients, including owner',async()=>{
  const result=await reserve('private');
  for(const [uid,token] of [['buyer',{}],['other',{}],['owner',{role:'owner'}]]){
    const client=environment.authenticatedContext(uid,token).firestore();
    for(const target of [`users/buyer/aiPaidBudgets/${result.window.id}`,
      `users/buyer/aiPaidRequests/${result.requestKey}`]){
      await assertFails(getDoc(doc(client,target)));
      await assertFails(setDoc(doc(client,target),{reservedEurMicros:0}));
      await assertFails(deleteDoc(doc(client,target)));
    }
  }
});
test('disabled rollout has no database IO or effect on existing subscribers',async()=>{
  const result=await preparePaidAiReservation({enabled:false,transaction:null,firestore:null,uid:'buyer'});
  assert.equal(result.disabled,true);result.commit();
});
