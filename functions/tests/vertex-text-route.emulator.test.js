"use strict";
const test=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const path=require('node:path');
const admin=require('firebase-admin');
const {initializeTestEnvironment,assertFails}=require('@firebase/rules-unit-testing');
const {doc,getDoc,setDoc}=require('firebase/firestore');
const {reserveTextRoute,REVISION,MONTHLY_EUR_MICROS,RESERVATION_EUR_MICROS}=require('../src/security/vertex-text-route');
const {readAccountWriteLifecycle,recordAccountWriteLifecycle}=require('../src/security/account-commerce-lifecycle');
const {runAuthorizedAiText}=require('../src/security/ai-text-stream');
const projectId='demo-skydown-text-route';
const now=Date.UTC(2026,9,26);
let app,db,environment;
const reserve=(uid,id,at=now)=>reserveTextRoute({firestore:db,uid,requestId:id,now:at,
  readAccountWriteLifecycle,recordAccountWriteLifecycle});
test.before(async()=>{
  assert.match(process.env.FIRESTORE_EMULATOR_HOST||'',/^(localhost|127\.0\.0\.1):\d+$/);
  environment=await initializeTestEnvironment({projectId,
    firestore:{rules:fs.readFileSync(path.resolve(__dirname,'../../firestore.rules'),'utf8')}});
  app=admin.initializeApp({projectId},'text-route-local');db=app.firestore();
});
test.beforeEach(async()=>{await environment.clearFirestore();});
test.after(async()=>{if(environment)await environment.cleanup();if(app)await app.delete();});
test('final slot is shared by owner and consumers and cannot be overdrawn in parallel',async()=>{
  await db.doc('aiTextRouteBudgets/2026-10').set({month:'2026-10',currency:'EUR',revision:REVISION,
    reservedEurMicros:MONTHLY_EUR_MICROS-RESERVATION_EUR_MICROS});
  const rows=await Promise.allSettled([reserve('owner','a'),reserve('buyer','b')]);
  assert.equal(rows.filter(x=>x.status==='fulfilled').length,1);
  assert.equal((await db.doc('aiTextRouteBudgets/2026-10').get()).data().reservedEurMicros,MONTHLY_EUR_MICROS);
});
test('duplicate request admits only one fake provider run and one reservation',async()=>{
  let generated=0;
  const run=()=>runAuthorizedAiText({authorize:()=>reserve('owner','same'),generate:async()=>{generated++;return 'fake';}});
  const rows=await Promise.allSettled([run(),run()]);
  assert.equal(rows.filter(x=>x.status==='fulfilled').length,1);assert.equal(generated,1);
  assert.equal((await db.doc('aiTextRouteBudgets/2026-10').get()).data().reservedEurMicros,RESERVATION_EUR_MICROS);
});
test('exhausted/invalid ledger and deletion cannot start a fake provider',async()=>{
  let generated=0;
  for(const data of [{month:'2026-10',currency:'EUR',revision:REVISION,reservedEurMicros:MONTHLY_EUR_MICROS},
    {month:'2026-10',currency:'USD',revision:REVISION,reservedEurMicros:0}]) {
    await db.doc('aiTextRouteBudgets/2026-10').set(data);
    await assert.rejects(runAuthorizedAiText({authorize:()=>reserve('user','denied'),generate:async()=>{generated++;}}));
  }
  await db.doc('aiTextRouteBudgets/2026-10').delete();
  await db.doc('accountCommerceLifecycle/user').set({status:'deleting'});
  await assert.rejects(reserve('user','deleting'));
  assert.equal(generated,0);
  assert.equal((await db.doc('aiTextRouteBudgets/2026-10').get()).exists,false);
});
test('UTC month rollover starts a separate budget and failed runs retain their reservation',async()=>{
  await assert.rejects(runAuthorizedAiText({authorize:()=>reserve('owner','failed'),generate:async()=>{throw Error('fake failure');}}));
  assert.equal((await db.doc('aiTextRouteBudgets/2026-10').get()).data().reservedEurMicros,RESERVATION_EUR_MICROS);
  await reserve('owner','new',Date.UTC(2026,10,1));
  assert.equal((await db.doc('aiTextRouteBudgets/2026-11').get()).data().reservedEurMicros,RESERVATION_EUR_MICROS);
});
test('budget and request records are inaccessible to user and owner clients',async()=>{
  await reserve('owner','private');
  for(const uid of ['owner','buyer']) {
    const client=environment.authenticatedContext(uid,{role:uid==='owner'?'owner':'user'}).firestore();
    await assertFails(getDoc(doc(client,'aiTextRouteBudgets/2026-10')));
    await assertFails(setDoc(doc(client,'aiTextRouteBudgets/2026-10'),{reservedEurMicros:0}));
    const row=(await db.collection('aiTextRouteBudgets/2026-10/requests').get()).docs[0];
    await assertFails(getDoc(doc(client,row.ref.path)));
  }
});
