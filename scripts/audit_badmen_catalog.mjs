// Read-only, bounded public catalog audit. No user documents or credentials printed.
import {createRequire} from 'node:module';
const requireCLI = createRequire(new URL('../functions/node_modules/firebase-tools/package.json', import.meta.url));
const {Command} = requireCLI('./lib/command.js');
const {requireAuth} = requireCLI('./lib/requireAuth.js');
const {Client} = requireCLI('./lib/apiv2.js');
const fields = ['title','projectName','sourceProvider','sourceFileID','externalURL','embedURL',
  'downloadURL','isPublic','isHomeFeatured','linkedSongId','songId','artistName','category','format'];
const command = new Command('operator:audit-badmen-catalog').before(requireAuth).action(async () => {
  const client = new Client({urlPrefix:'https://firestore.googleapis.com',apiVersion:'v1'});
  const response = await client.post('/projects/skydown-a6add/databases/(default)/documents:runQuery', {
    structuredQuery:{from:[{collectionId:'videographyHub'}],select:{fields:fields.map(fieldPath=>({fieldPath}))},limit:2000},
  });
  const docs = response.body.filter(row=>row.document).map(row=>row.document);
  if (docs.length >= 2000) throw Error('Audit cap reached; incomplete.');
  const matches = docs.filter(doc=>/bad\s*men/i.test(JSON.stringify(doc.fields)));
  if (process.argv.includes('--archive-full')) {
    const name = 'projects/skydown-a6add/databases/(default)/documents/videographyHub/youtube-3ZJETr5N7f0';
    const target = docs.find(doc=>doc.name===name);
    if (!target || target.fields.sourceFileID?.stringValue!=='3ZJETr5N7f0' ||
        target.fields.title?.stringValue!=='BADMEN — FULL SONG') throw Error('Exact target changed; stop.');
    const urls = ['externalURL','embedURL','downloadURL'];
    if (target.fields.isPublic?.booleanValue===false && urls.every(key=>!target.fields[key]?.stringValue)) {
      console.log(JSON.stringify({alreadyHidden:true,id:'youtube-3ZJETr5N7f0'}));
      return;
    }
    await client.post('/projects/skydown-a6add/databases/(default)/documents:commit', {writes:[{
      update:{name,fields:{isPublic:{booleanValue:false},isHomeFeatured:{booleanValue:false},
        availabilityStatus:{stringValue:'owner_confirmed_unavailable'},
        archiveReason:{stringValue:'Owner confirmed original full-song YouTube upload removed; await approved reupload.'},
        retiredSource:{mapValue:{fields:Object.fromEntries(['sourceFileID',...urls].map(key=>[key,target.fields[key] || {stringValue:''}]))}},
        ...Object.fromEntries(urls.map(key=>[key,{stringValue:''}]))}},
      updateMask:{fieldPaths:['isPublic','isHomeFeatured','availabilityStatus','archiveReason','retiredSource',...urls]},
      currentDocument:{updateTime:target.updateTime},
      updateTransforms:[{fieldPath:'archivedAt',setToServerValue:'REQUEST_TIME'}],
    }]});
    const saved = (await client.get('/'+name+'?'+['isPublic','isHomeFeatured','availabilityStatus',...urls].map(key=>'mask.fieldPaths='+key).join('&'))).body;
    if (saved.fields?.isPublic?.booleanValue!==false || saved.fields?.isHomeFeatured?.booleanValue!==false ||
        urls.some(key=>saved.fields?.[key]?.stringValue!=='')) throw Error('Readback failed');
    console.log(JSON.stringify({archived:true,deleted:false,id:'youtube-3ZJETr5N7f0',readback:saved.fields}));
    return;
  }
  console.log(JSON.stringify({readOnly:true,count:docs.length,matches},null,2));
});
await command.runner()({project:'skydown-a6add',nonInteractive:true});
