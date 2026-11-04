// Focused source contracts, not Firestore/Rules/concurrency or native UX acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = path => readFileSync(new URL(`../${path}`, import.meta.url), 'utf8');
const swift = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/data/';
for (const [path, budget] of [
  [swift + 'Models/Music/ArtistPageMutationVersion.swift', 120],
  [swift + 'Models/Music/ArtistPageDocumentValue.swift', 80],
  [swift + 'Models/Music/ArtistCatalogIdentity.swift', 120],
  [swift + 'Models/Music/ArtistPageCatalogResolver.swift', 120],
  [android + 'ArtistPageMutationVersion.kt', 100], [android + 'ArtistPageRawFingerprint.kt', 80],
  [android + 'ArtistCatalogIdentity.kt', 120], [android + 'ArtistPageCatalog.kt', 120],
]) {
  const source = read(path);
  assert(source.split('\n').length <= budget, `Keep artist mutation contracts focused: ${path}`);
  assert(!/import (?:Firebase|SwiftUI|UIKit|androidx\.|com\.google\.firebase)|URLSession|httpsCallable/.test(source),
    `Artist mutation policy must remain independent of SDK and UI: ${path}`);
}
for (const [path, budget] of [
  [swift + 'Services/Music/FirebaseArtistPageMutationWriter.swift', 140],
  [swift + 'Services/Music/ArtistPageDocumentFingerprint.swift', 100],
  [swift + 'Services/Music/ArtistPageMutationPayload.swift', 100],
  [swift + 'Services/Music/ArtistPageMutationLease.swift', 60],
  [swift + 'Services/Music/ArtistPagesStore.swift', 420],
  [android + 'FirebaseArtistPageMutationWriter.kt', 130],
  [android + 'ArtistPageDocumentFingerprint.kt', 100],
  [android + 'ArtistPageMutationPayload.kt', 100], [android + 'ArtistPagesStore.kt', 400],
]) assert(read(path).split('\n').length <= budget, `Keep artist adapters bounded: ${path}`);
const nativeStore = read(swift + 'Services/Music/ArtistPagesStore.swift');
const androidStore = read(android + 'ArtistPagesStore.kt');
assert(nativeStore.includes('id: document.documentID') && androidStore.includes('slug = document.id'),
  'Loaded identity must retain the actual document path, including legacy aliases');
for (const path of [swift + 'Services/Music/ArtistPageMutationPayload.swift', android + 'ArtistPageMutationPayload.kt']) {
  const source = read(path);
  assert(!source.includes('"mutationVersion"') && source.includes('createdAtSeconds') && source.includes('createdAtNanoseconds'),
    'Mutation baselines are ephemeral and loaded creation timestamps retain full precision');
}
for (const path of [swift + 'Services/Music/FirebaseArtistPageMutationWriter.swift', android + 'FirebaseArtistPageMutationWriter.kt']) {
  const source = read(path);
  assert(source.includes('runTransaction') && source.includes('ArtistPageMutationDriver.save(') &&
    source.includes('ArtistPageMutationDriver.delete('), 'One transaction owns source/target/mirror mutation');
}
assert(read(swift + 'Services/Music/FirebaseArtistPageMutationWriter.swift').includes('let destinationID = plan.destinationID') &&
  read(swift + 'Models/Music/ArtistCatalogIdentity.swift').includes('destinationID = version.source.id') &&
  read(android + 'FirebaseArtistPageMutationWriter.kt').includes('val destination = version.source.id'),
  'Native renames retain the loaded artist address instead of moving media identity');
for (const path of [swift + 'Services/Music/ArtistPageMutationPayload.swift', android + 'ArtistPageMutationPayload.kt']) {
  const source = read(path);
  assert(source.includes('"catalogArtistNames"') && source.includes('version.storedSlug'),
    'Public bounded credit history and the raw stable slug are retained by explicit payload construction');
}
const rules = read('firestore.rules');
assert(rules.includes('retainedArtistCatalogNames()') &&
  rules.includes('!request.resource.data.diff(resource.data).affectedKeys().hasAny(["catalogArtistNames"])'),
  'Owner history retains its prefix; assigned editors may not add, remove or rewrite catalogue identity');
console.log('Artist mutation source contracts: exact/stable IDs, bounded public credit history, ephemeral CAS baselines, timestamp precision and focused transaction adapters. Not SDK/Rules/ACID acceptance.');
