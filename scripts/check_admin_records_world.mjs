// Source contracts only: no private data, owner session, SDK request or rendering is exercised.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/ui/';
for (const p of [ios + 'Models/Order/OwnerReviewPresentation.swift', android + 'model/OwnerReviewPresentation.kt']) {
  const code = read(p);
  assert(code.trimEnd().split('\n').length <= 100);
  assert(!/SwiftUI|UIKit|Firebase|androidx\.|httpsCallable|URLSession|AppContainer/.test(code));
  for (const token of ['pageSize = 6', 'requestId', 'eventType', 'reason', 'loadedIDs', 'filteredCount', 'outboxToken', 'reasonToken']) assert(code.includes(token));
}
for (const p of [ios + 'Views/Shop/OwnerReviewRecordCard.swift', android + 'component/OwnerReviewRecordCard.kt']) {
  const code = read(p);
  assert(code.trimEnd().split('\n').length <= 120);
  assert(!/Firebase|httpsCallable|URLSession|load\(|save\(|invokeCallable|repeatForever|infiniteRepeatable|lineLimit|maxLines/.test(code));
  assert(code.includes('billingFields') && code.includes('outboxFields'));
  assert(code.includes('raw_reason') && code.includes('record_reference'));
}
const swift = read(ios + 'Views/Shop/SubscriptionReviewAdminView.swift');
const kotlin = read(android + 'screen/SubscriptionReviewAdminDialog.kt');
// Legacy native roots still own their existing read adapters; these are size/IO ratchets,
// not the clean-presentation assertion applied to the new leaves above.
assert(swift.trimEnd().split('\n').length <= 285 && kotlin.trimEnd().split('\n').length <= 200);
assert((swift.match(/getDocuments\(source: \.server\)/g) ?? []).length === 1 &&
  (kotlin.match(/get\(Source.SERVER\)/g) ?? []).length === 1);
for (const code of [swift, kotlin]) {
  assert(code.includes('OwnerReviewRecordCard(') && code.includes('window.visibleRange('));
  assert(code.includes('SkydownPageControls(') && code.includes('window.reconcile('));
  assert(code.includes('SkydownCinemaHorizon('));
  assert(!/\.set\(|\.update\(|invokeCallable|httpsCallable|addDocument\(/.test(code));
}
assert(swift.includes('window = OwnerReviewWindow()') && swift.includes('ownerRevision == OwnerSessionContext.revision'));
assert(kotlin.includes('key(projectOutbox, epoch)') && kotlin.includes('remember(uid) { mutableStateOf(OwnerReviewWindow()) }'));
assert(swift.includes('if !loading { window.reconcile(') && kotlin.includes('if (!loading) window = window.reconcile('));
assert(kotlin.includes('AppSessionStore.isCurrent(lease)') && swift.includes('getDocuments(source: .server)'));
console.log('Admin records: paired six-record windows, explicit reference disclosures, consistent local search and unchanged read-only/session/source gates. Source evidence only.');
