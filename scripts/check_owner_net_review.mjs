// Bounded source checks; not owner authorization, rendering or deployed verification.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/';
for (const file of [ios + 'Models/Settings/OwnerNetReview.swift', ios + 'ViewModels/Settings/OwnerNetReviewStore.swift',
  android + 'ui/model/OwnerNetReview.kt', android + 'ui/viewmodel/OwnerNetReviewStore.kt']) {
  const source = read(file);
  assert(source.trimEnd().split('\n').length <= 150);
  assert(!/Firebase|SwiftUI|UIKit|androidx\.|URLSession|httpsCallable/.test(source));
}
for (const file of [ios + 'Views/Settings/OwnerNetReviewView.swift', ios + 'Views/Settings/OwnerNetReviewDetails.swift',
  android + 'ui/screen/OwnerNetReviewDialog.kt', android + 'ui/component/OwnerNetReviewDetails.kt']) {
  const source = read(file); assert(source.trimEnd().split('\n').length <= 150);
  assert(!/Firebase|httpsCallable|URLSession|repeatForever|infiniteRepeatable/.test(source));
}
for (const path of [ios + 'Services/Payments/OwnerNetReviewGateway.swift', android + 'data/OwnerNetReviewGateway.kt']) {
  const source = read(path); assert(/enabled: Bool = false|enabled: Boolean = false/.test(source));
  assert(!/import Firebase|import com.google.firebase/.test(source), 'no actual callable transport or SDK initialization yet');
}
for (const file of ['owner-net-review-handler', 'owner-net-review-reader', 'owner-net-review-projection']) {
  const source = read(`functions/src/payments/${file}.js`); assert(source.trimEnd().split('\n').length <= 150);
  assert(!/require\(["']firebase|\bfetch\(/.test(source));
}
const handler = read('functions/src/payments/owner-net-review-handler.js');
for (const marker of ['deps.enabled !== true', 'request.auth?.uid', 'request.app?.appId', 'client_actor_forbidden', '300000', 'createAppleAllocationApproval']) assert(handler.includes(marker));
const reader = read('functions/src/payments/owner-net-review-reader.js');
assert(reader.includes('.limit(10)') && reader.includes('.select("reportKey", "scope", "status")'));
assert(!/transaction\.(create|update|set)\(/.test(reader), 'inspection must be read-only');
assert(!read('functions/index.js').includes('createOwnerNetReviewHandler'), 'no public export or live activation');
for (const key of ['pooled', 'not_payout', 'confirm_body', 'needs_check_body', 'unavailable_body', 'unknown', 'reason_claimed']) {
  for (const locale of ['en', 'de']) assert(read(`${ios}${locale}.lproj/Localizable.strings`).includes(`"owner.net.${key}"`));
  for (const locale of ['values', 'values-de']) assert(read(`androidApp/src/main/res/${locale}/owner_net_review.xml`).includes(`name="owner_net_${key}"`));
}
assert(read(ios + 'Views/Shop/MerchCatalogAdminView.swift').includes('OwnerNetReviewView()'));
assert(read(android + 'ui/screen/ShopScreen.kt').includes('OwnerNetReviewDialog('));
console.log('Owner net review: paired owner-only review/confirmation states, exact server snapshots, uncertain-outcome inspection and disabled transport. Static evidence only.');
