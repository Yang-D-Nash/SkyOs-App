// Offline editorial validation/export only. No SDK, account, simulator, build or upload calls.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import {fileURLToPath} from 'node:url';
const root=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'..');
const dir=path.join(root,'store-assets/refresh-2026-11-27');
assert(process.argv.slice(2).every(a=>a==='--require-ready'),'No upload, apply or account mode exists');
const read=p=>JSON.parse(fs.readFileSync(p,'utf8'));
const metadata=read(path.join(dir,'metadata.json')), spec=read(path.join(dir,'screenshots.json'));
const sha=p=>crypto.createHash('sha256').update(fs.readFileSync(p)).digest('hex');
const limits=[];
const count=t=>[...t].length;
function field(name,text,max) {
  assert(typeof text==='string'&&text.trim(),name+': empty');
  assert(count(text)<=max,name+': too long');
  assert(!/\bSkyOS\b|\bShopify\b|guaranteed|garantiert|unlimited|unbegrenzt/i.test(text),name+': unreviewed public claim');
  limits.push({name,count:count(text),maximum:max});
  return text;
}
const exports=[];
for(const locale of spec.locales) {
  const a=metadata.apple[locale],g=metadata.googlePlay[locale];
  assert(a&&g,'Missing locale');
  for(const [key,max] of [['name',30],['subtitle',30],['promotionalText',170],['keywords',100],['description',4000],['releaseNotes',4000]]) {
    const text=field('apple.'+locale+'.'+key,a[key],max);
    if(key==='keywords')assert(Buffer.byteLength(text,'utf8')<=100,'Conservative keyword byte budget');
    exports.push({file:'apple/'+locale+'/'+key+'.txt',text});
  }
  assert.equal(g.descriptionFromAppleLocale,locale);
  assert.equal(g.releaseNotesFromAppleLocale,locale);
  const description=a.description.split('\n').filter(line=>!/^Apple(?:-| )/.test(line)).join('\n');
  for(const [key,text,max] of [['title',g.name,30],['short-description',g.shortDescription,80],
    ['full-description',description,4000],['release-notes',a.releaseNotes,500]]) {
    exports.push({file:'google/'+locale+'/'+key+'.txt',text:field('google.'+locale+'.'+key,text,max)});
  }
}
assert.equal(spec.shots.length,8);
assert.equal(new Set(spec.shots.map(s=>s.id)).size,8);
assert.equal(spec.protectedBuild,10060);
assert.deepEqual(spec.locales,['de-DE','en-US']);
for(const shot of spec.shots)for(const locale of spec.locales) {
  field(shot.id+'.'+locale+'.headline',shot[locale].headline,55);
  field(shot.id+'.'+locale+'.subline',shot[locale].subline,70);
  field(shot.id+'.'+locale+'.alt',shot[locale].alt,140);
}
const inventory=[];
const legacyRoots=['screenshots/final/ios','screenshots/final/ios-appstore','screenshots/final/ipad',
  'screenshots/final/android','screenshots/final/google-play/android-phone','docs/assets/google-play'];
function png(file) {
  const b=fs.readFileSync(file);
  assert(b.subarray(0,8).equals(Buffer.from([137,80,78,71,13,10,26,10])),'Not PNG: '+file);
  assert(b.toString('ascii',12,16)==='IHDR','Missing PNG header');
  return {width:b.readUInt32BE(16),height:b.readUInt32BE(20),bitDepth:b[24],colorType:b[25]};
}
for(const relative of legacyRoots) {
  const absolute=path.join(root,relative);
  if(!fs.existsSync(absolute)){inventory.push({path:relative,status:'missing_legacy_directory'});continue;}
  for(const file of fs.readdirSync(absolute).filter(f=>f.endsWith('.png')).sort()) {
    const full=path.join(absolute,file),stat=fs.lstatSync(full);
    assert(stat.isFile()&&!stat.isSymbolicLink(),'Not a regular image');
    inventory.push({path:path.relative(root,full),...png(full),bytes:stat.size,sha256:sha(full),
      status:'legacy_not_approved_for_this_candidate',
      visualInspection:['screenshots/final/ios-appstore/01_home.png','screenshots/final/google-play/android-phone/01_home.png']
        .includes(path.relative(root,full))?'reviewed_old_brand_and_layout':'not_visually_reviewed_in_this_pass'});
  }
}
const blockers=[];
if(metadata.status!=='approved_for_candidate')blockers.push('Editorial metadata draft is not approved for the actual candidate.');
if(!spec.candidateVersion||!Number.isSafeInteger(spec.candidateBuild)||spec.candidateBuild<=10060||!spec.candidateSourceFingerprint)
  blockers.push('No new approved candidate identity/source fingerprint; protected 10060 must not be reused as a new build.');
if(!spec.reviewApproved)blockers.push('Manual content, privacy, brand, availability and locale review pending.');
if(!spec.uploadApproved||!spec.releaseApproved)blockers.push('Upload/release decisions not approved; this script never grants them.');
const seen=new Set();
function localFile(relative) {
  assert(typeof relative==='string'&&!path.isAbsolute(relative),'Expected relative asset path');
  const file=path.resolve(dir,relative);
  assert(file.startsWith(dir+path.sep),'Asset path outside package');
  assert(fs.lstatSync(file).isFile()&&fs.realpathSync(file)===file,'Symlink/invalid asset');
  return file;
}
for(const c of spec.captures) {
  const shot=spec.shots.find(s=>s.id===c.shotID),format=spec.formats[c.format];
  assert(shot&&format&&spec.locales.includes(c.locale),'Unknown capture mapping');
  const key=c.format+'/'+c.locale+'/'+c.shotID;
  assert(!seen.has(key),'Duplicate capture');seen.add(key);
  const file=localFile(c.file),info=png(file);
  assert.equal(info.width,format.width);assert.equal(info.height,format.height);
  assert.equal(info.colorType,2,'Screenshots must be PNG RGB without alpha channel');
  assert.equal(info.bitDepth,8);
  assert.equal(sha(file),c.sha256);
  const p=c.provenance;
  if(!p||!['native_simulator','native_device'].includes(p.captureMode)||!p.device||
    p.version!==spec.candidateVersion||p.build!==spec.candidateBuild||p.sourceFingerprint!==spec.candidateSourceFingerprint||
    !Number.isFinite(Date.parse(p.capturedAt))||c.reviewStatus!=='approved'||
    !shot.acceptance.every(check=>c.acceptedChecks?.includes(check)))blockers.push(key+': provenance/manual acceptance incomplete.');
}
for(const format of Object.keys(spec.formats))for(const locale of spec.locales) {
  for(const shot of spec.shots.filter(s=>s.required))if(!seen.has(format+'/'+locale+'/'+shot.id))
    blockers.push(format+'/'+locale+'/'+shot.id+': fresh capture missing.');
}
for(const g of spec.graphics) {
  if(!g.file||g.status!=='approved'){blockers.push(g.id+': current-brand graphic review missing.');continue;}
  const file=localFile(g.file),info=png(file);
  assert.equal(info.width,g.width);assert.equal(info.height,g.height);
  assert.equal(info.bitDepth,8);assert.equal(info.colorType,g.format==='PNG_RGBA'?6:2);
}
for(const {file,text} of exports) {
  const output=path.join(dir,'exports',file);
  fs.mkdirSync(path.dirname(output),{recursive:true});
  fs.writeFileSync(output,text+'\n');
}
fs.writeFileSync(path.join(dir,'inventory.json'),JSON.stringify({generatedAt:new Date().toISOString(),images:inventory},null,2)+'\n');
const report={generatedAt:new Date().toISOString(),mode:'local_preparation_only',textFiles:exports.length,
  metadataValidated:true,metadataApproval:'pending_candidate_review',imageValidation:'PNG header/dimensions/hash only; manual visual review still required',
  preparedScreenshotMotifs:spec.shots.length,capturesProvided:spec.captures.length,
  uploadReady:blockers.length===0,blockers,fieldCounts:limits,legacyImagesInventoried:inventory.length,
  liveWrites:false,buildsStarted:false,installations:false,push:false};
fs.writeFileSync(path.join(dir,'preparation-report.json'),JSON.stringify(report,null,2)+'\n');
console.log('Store preparation: '+exports.length+' DE/EN text files, '+inventory.length+' legacy assets inventoried, '+spec.captures.length+' new captures.');
console.log('Upload ready: '+report.uploadReady+'. '+blockers.length+' pending checks; see preparation-report.json.');
if(process.argv.includes('--require-ready')&&!report.uploadReady)process.exitCode=2;
