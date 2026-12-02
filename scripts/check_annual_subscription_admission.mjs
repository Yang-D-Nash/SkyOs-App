// Wiring/size guard only. Store SDK, emulator concurrency and pure tests have separate evidence.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const ios = 'Skydown App/', android = 'androidApp/src/main/java/com/nash/skyos/';
for (const p of [ios + 'Models/Settings/MembershipBillingPeriod.swift', ios + 'Models/Settings/MembershipPurchaseIntent.swift', android + 'model/MembershipPurchaseIntent.kt']) {
  const s = read(p); assert(s.trimEnd().split('\n').length <= 100, p);
  assert(!/^import (Firebase|StoreKit|SwiftUI|com\.google\.firebase|androidx)/m.test(s));
}
for (const p of [ios + 'Services/Payments/MembershipPurchaseAdmission.swift', android + 'data/MembershipPurchaseAdmission.kt']) {
  const s = read(p); assert(s.includes('aiSubscriptionPurchaseGate') && (s.includes('intent.accepts') || s.includes('intent::accepts')));
  assert(s.includes('accountID') && s.includes('"cancel"'));
}
const swift = read(ios + 'Services/Payments/NativeAISubscriptionStore.swift'), kotlin = read(android + 'data/AiMembershipCoordinator.kt');
assert(swift.indexOf('admission.reserve(intent)') < swift.indexOf('product.purchase('));
assert(kotlin.indexOf('admission.reserve(intent)') < kotlin.indexOf('billing.launchSubscriptionPurchase('));
for (const s of [swift, kotlin]) assert(s.includes('admission.cancel(intent)') && s.includes('requireCurrent(ticket)'));
assert(swift.includes('MembershipCatalogPolicy.safeGroups') && swift.includes('chosenPeriod.rawValue'));
assert(read(ios + 'Services/Payments/NativeAISubscriptionReceipts.swift').includes('transaction.productType == .autoRenewable, config.plan(for: transaction.productID) == nil'));
for (const p of [ios + 'Views/AI/NativeAIMembershipSheet.swift', ios + 'Views/Settings/NativeAISubscriptionStatusCard.swift']) assert(read(p).includes('Jährliche Laufzeit'));
for (const p of [ios + 'Models/Settings/StoreProductConfiguration.swift', android + 'model/StoreProductConfiguration.kt']) {
  assert(read(p).includes('iosCreatorYearlyProductId') && read(p).includes('androidStudioYearlyProductId'));
}
for (const [p, max] of [['subscription-purchase-policy', 80], ['subscription-purchase-gate', 130], ['subscription-purchase-exports', 45], ['native-subscription-catalog', 45]]) {
  const s = read(`functions/src/payments/${p}.js`); assert(s.trimEnd().split('\n').length <= max, p);
  assert(!/require\(["']firebase|\bfetch\(/.test(s), p);
}
const server = read('functions/index.js');
const gateExport = server.match(/exports\.aiSubscriptionPurchaseGate\s*=\s*onCall\(\{([\s\S]*?)\},\s*async/);
assert(gateExport, 'Admission export must exist');
assert(/region:\s*"us-central1"/.test(gateExport[1]) && /enforceAppCheck:\s*true/.test(gateExport[1]) &&
  /timeoutSeconds:\s*60/.test(gateExport[1]) && /maxInstances:\s*3/.test(gateExport[1]));
assert(server.includes('await assertCallableSecurity(request, "aiSubscriptionPurchaseGate")'));
assert(server.includes('purchaseRequestID: reservation.requestID') && server.includes('profileUpdates: {'));
assert(server.includes('appleNativeStore.apply({uid, state: resolvedState})') && server.includes('googlePlayNativeStore.apply(preparedReconciliation)'));
const appleStore = read('functions/src/payments/apple-native-store.js');
assert(appleStore.includes('admission.provider === "app_store" && admission.productID === state.productId') &&
  appleStore.includes('tx.update(gateRef, {status: "confirmed"'));
assert(read('functions/src/payments/google-play-rtdn-store.js').includes('c.gate.provider === "play_store" && c.gate.productID === state.productId'));
assert(server.includes('return nativeSubscriptionProductMap(paymentSettings, "ios")') && server.includes('return nativeSubscriptionProductMap(paymentSettings, "android")'));
const stripe = read('functions/src/payments/stripe-checkout.js');
assert(stripe.includes('`ai-sub:${normalizedUserId}:${purchaseRequestID}`') && stripe.includes('metadata[purchaseRequestID]'));
assert(read('functions/src/security/account-commerce-lifecycle.js').includes('collection("aiSubscriptionPurchaseGates")'));
assert(read('firestore.rules').includes('match /aiSubscriptionPurchaseGates/{uid}'));
console.log('Annual/native admission: exact periods/groups, account-bound mandatory preflight, common provider transaction, no entitlement grant in admission. Source evidence only.');
