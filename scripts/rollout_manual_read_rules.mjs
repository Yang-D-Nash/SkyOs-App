// Exact live base + owner-only reads, emulator-checked in memory before any release.
import {createRequire} from 'node:module';
import {createHash} from 'node:crypto';
const requireApp=createRequire(new URL('../functions/package.json',import.meta.url));
const requireCLI=createRequire(new URL('../functions/node_modules/firebase-tools/package.json',import.meta.url));
const {Command}=requireCLI('./lib/command.js'),{requireAuth}=requireCLI('./lib/requireAuth.js'),{Client}=requireCLI('./lib/apiv2.js');
const {initializeTestEnvironment,assertSucceeds,assertFails}=requireApp('@firebase/rules-unit-testing');
const {doc,setDoc,getDoc}=requireApp('firebase/firestore');
const project='skydown-a6add';
const base='projects/skydown-a6add/rulesets/10563515-7dad-4481-8681-48b56b844da6';
const block=`    // Owner-only manual fulfillment reads. Mutations remain server-owned.
    match /manualMerchFulfillment/{orderId} {
      allow read: if isOwner();
      allow write: if false;
      match /history/{revision} {
        allow read: if isOwner();
        allow write: if false;
      }
    }
    match /orderAdminNotifications/{orderId} {
      allow read: if isOwner();
      allow write: if false;
    }

`;
const command=new Command('operator:manual-read-rules').before(requireAuth).action(async()=>{
  if (!/^(localhost|127\.0\.0\.1):\d+$/.test(process.env.FIRESTORE_EMULATOR_HOST || '')) throw Error('Local Firestore emulator required.');
  const rules=new Client({urlPrefix:'https://firebaserules.googleapis.com',apiVersion:'v1'});
  const releasePath=`/projects/${project}/releases/cloud.firestore`;
  const current=(await rules.get(releasePath)).body;
  if (current.rulesetName!==base) throw Error('Live base changed; review required.');
  const original=(await rules.get('/'+base)).body.source.files[0].content;
  if (original.includes('match /manualMerchFulfillment/') || original.includes('match /orderAdminNotifications/')) throw Error('Existing overlap needs review.');
  const position=original.lastIndexOf('    match /{document=**}');
  if(position<0 || !original.includes('function isOwner()')) throw Error('Expected live boundary absent.');
  const source=original.slice(0,position)+block+original.slice(position);
  if(source.replace(block,'')!==original)throw Error('Unexpected non-local rules change.');
  const environment=await initializeTestEnvironment({projectId:'demo-skydown-owner-reads',firestore:{rules:source}});
  let checks=0;
  try {
    await environment.withSecurityRulesDisabled(async context=>{
      const db=context.firestore();
      for(const [uid,role] of [['owner','owner'],['customer','user'],['admin','admin']]) await setDoc(doc(db,'users',uid),{role});
      await setDoc(doc(db,'manualMerchFulfillment','local-order'),{productionMinor:1234,supplierReference:'LOCAL-ONLY'});
      await setDoc(doc(db,'manualMerchFulfillment/local-order/history/1'),{revision:1});
      await setDoc(doc(db,'orderAdminNotifications/local-order'),{status:'test'});
    });
    const owner=environment.authenticatedContext('owner',{role:'owner'}).firestore();
    for(const path of ['manualMerchFulfillment/local-order','manualMerchFulfillment/local-order/history/1','orderAdminNotifications/local-order']) {
      await assertSucceeds(getDoc(doc(owner,path)));checks++;
      for(const uid of ['customer','admin']) {await assertFails(getDoc(doc(environment.authenticatedContext(uid,{role:uid==='admin'?'admin':'user'}).firestore(),path)));checks++;}
      await assertFails(getDoc(doc(environment.unauthenticatedContext().firestore(),path)));checks++;
      await assertFails(setDoc(doc(owner,path),{changed:true}));checks++;
    }
  } finally {await environment.cleanup();}
  const sha256=createHash('sha256').update(source).digest('hex');
  console.log(JSON.stringify({emulatorAssertionsPassed:checks,base,sha256,onlyAdded:['manualMerchFulfillment owner reads','orderAdminNotifications owner reads'],apply:process.argv.includes('--apply')}));
  if(!process.argv.includes('--apply'))return;
  if((await rules.get(releasePath)).body.rulesetName!==base)throw Error('Base changed after tests; not published.');
  const created=(await rules.post(`/projects/${project}/rulesets`,{source:{files:[{name:'firestore.rules',content:source}]}})).body;
  if((await rules.get(releasePath)).body.rulesetName!==base)throw Error('Base changed during preparation; release untouched.');
  await rules.patch(releasePath,{release:{name:releasePath.slice(1),rulesetName:created.name},updateMask:'rulesetName'});
  const verified=(await rules.get(releasePath)).body;
  if(verified.rulesetName!==created.name)throw Error('Rules release readback failed.');
  console.log(JSON.stringify({verified:true,ruleset:created.name,previous:base,sha256,invoiceDataChanged:false}));
});
await command.runner()({project,nonInteractive:true});
