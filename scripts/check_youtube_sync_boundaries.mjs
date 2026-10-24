// Source-only inspection. No SDK execution, provider calls, tests or deployment.
import {readFileSync, readdirSync} from 'node:fs';
const read = path => readFileSync(new URL(`../${path}`, import.meta.url), 'utf8');
const root = 'functions/src/media/';
const policy = read(root + 'youtube-sync-policy.js');
const preview = read(root + 'youtube-sync-preview.js');
const client = read(root + 'youtube-sync-client.js');
const budget = read(root + 'youtube-sync-budget-repository.js');
const staging = read(root + 'youtube-sync-draft-repository.js');
const availability = read(root + 'youtube-availability-policy.js');
const replacement = read(root + 'youtube-replacement-policy.js');
if (/require\(["']firebase/.test(policy) || /fetch\(|Firestore/.test(policy)) throw new Error('Sync policy owns IO');
for (const token of ['runsPerDay: 1', 'requestsPerRun: 20', 'draftsPerRun: 30',
  'config?.enabled === true', 'costPolicyReviewed === "youtube-sync-v1"'])
  if (!policy.includes(token)) throw new Error(`Missing sync source limit: ${token}`);
if (!budget.includes('firestore.runTransaction') || !budget.includes('reserveUsing(reserveDay, now)') ||
    preview.indexOf('await reserve(now)') > preview.indexOf('await client.channels(')) throw new Error('Sync reservation boundary changed');
if (!client.includes('LIMITS.requestsPerRun') || !client.includes('LIMITS.responseBytes') ||
    !client.includes('AbortSignal.timeout(8000)') || client.includes('search.list') ||
    /\.set\([^\n]*["']key["']/.test(client)) throw new Error('Sync transport budget/credential boundary changed');
if (!preview.includes('automaticallyPublished: false') || !preview.includes('automaticallyHidden: false') ||
    !staging.includes('tx.create(') || /videographyHub|delete\(|update\(/.test(staging))
  throw new Error('Staging must not mutate public catalog');
if (!availability.includes('requestSucceeded !== true') || !availability.includes('observation === "unknown"') ||
    !availability.includes('CONFIRMATION_GAP_MS') || !availability.includes('visibilityChanged: false') ||
    !preview.includes('deferredAvailabilityIds') || !preview.includes('AVAILABILITY_WRITES_PER_RUN'))
  throw new Error('Availability must distinguish unknown/provider failure and bound change proposals');
if (!replacement.includes('requiresFreshProviderCheck: true') || !replacement.includes('requiresDuplicateSourceCheck: true') ||
    !replacement.includes('"catalogSongID"') || !replacement.includes('review?.confirmedExistingVideoId'))
  throw new Error('Replacement must preserve work identity and require explicit source confirmation');
for (const source of [availability, replacement]) {
  if (/require\(["']firebase|fetch\(|\.delete\(/.test(source)) throw new Error('Lifecycle policy owns IO/deletion');
}
for (const file of readdirSync(new URL('../' + root, import.meta.url))) {
  if (!/^youtube-(sync|availability|replacement)-/.test(file)) continue;
  const source = read(root + file);
  if (source.split('\n').length > 200 || /generateContent|GenerativeModel|@genkit/.test(source))
    throw new Error(`Sync module budget/AI boundary: ${file}`);
}
console.log('YouTube sync source limits/private staging OK; endpoint authorization, billing and runtime not accepted.');
