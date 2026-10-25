// Metadata only: no BigQuery jobs, provider calls, secrets or configuration changes.
import {createRequire} from 'node:module';
const requireCLI = createRequire(new URL('../functions/node_modules/firebase-tools/package.json', import.meta.url));
const {Command} = requireCLI('./lib/command.js');
const {requireAuth} = requireCLI('./lib/requireAuth.js');
const {Client} = requireCLI('./lib/apiv2.js');
const command = new Command('operator:read-catalog-billing-connections').before(requireAuth).action(async () => {
  const results = {};
  const store = new Client({urlPrefix:'https://firestore.googleapis.com',apiVersion:'v1'});
  try {
    const data = (await store.get('/projects/skydown-a6add/databases/(default)/documents/youtubeCatalogSyncPrivate/config?mask.fieldPaths=enabled&mask.fieldPaths=costPolicyReviewed')).body.fields || {};
    results.youtubeSync = {configured:true,enabled:data.enabled?.booleanValue===true,
      policyReviewed:data.costPolicyReviewed?.stringValue==='youtube-sync-v1'};
  } catch (e) { results.youtubeSync = {configured:false,status:e.status || e.statusCode || null}; }
  try {
    const bq = new Client({urlPrefix:'https://bigquery.googleapis.com/bigquery',apiVersion:'v2'});
    const response = await bq.get('/projects/skydown-a6add/datasets?maxResults=100');
    results.bigQuery = {datasets:(response.body.datasets || []).map(row=>row.datasetReference?.datasetId),
      complete:!response.body.nextPageToken};
  } catch (e) { results.bigQuery = {readable:false,status:e.status || e.statusCode || null,
    error:typeof e.message==='string' ? e.message.slice(0,500) : 'unknown'}; }
  try {
    const billing = new Client({urlPrefix:'https://cloudbilling.googleapis.com',apiVersion:'v1'});
    const {body} = await billing.get('/projects/skydown-a6add/billingInfo');
    results.billing = {enabled:body.billingEnabled===true,account:body.billingAccountName || null};
  } catch (e) { results.billing = {readable:false,status:e.status || e.statusCode || null}; }
  console.log(JSON.stringify({project:'skydown-a6add',readOnly:true,queryJobsStarted:0,results},null,2));
});
await command.runner()({project:'skydown-a6add',nonInteractive:true});
