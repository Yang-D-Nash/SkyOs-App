// Focused source wiring only. Memory tests/native compilation have separate evidence.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const ios = 'Skydown App/', android = 'androidApp/src/main/java/com/nash/skyos/';
for (const path of [ios + 'Models/Settings/MembershipFlowPolicy.swift', android + 'model/MembershipFlowPolicy.kt',
  ios + 'ViewModels/Settings/MembershipSyncWindow.swift', ios + 'Models/Settings/SettingsManagedUserSnapshot.swift', android + 'model/catalog/CatalogCreateReceipt.kt']) {
  const s = read(path); assert(s.trimEnd().split('\n').length <= 100, path);
  assert(!/^import (Firebase|StoreKit|SwiftUI|com\.google\.firebase|androidx)/m.test(s), path);
}
const native = read(ios + 'Services/Payments/NativeAISubscriptionStore.swift');
assert(native.trimEnd().split('\n').length <= 450);
assert(native.indexOf('actionGate.begin(') < native.indexOf('product.purchase('));
assert(native.indexOf('MembershipFlowPolicy.mayPurchase(role: accountRole)') < native.indexOf('product.purchase('));
for (const part of ['requireCurrent(ticket)', 'transaction.appAccountToken == appAccountToken', 'syncWindow.run(', 'MembershipFlowPolicy.mayFinishReceipt', 'accountRevision']) {
  assert(native.includes(part), part);
}
assert(!native.includes('status: "cached"') && !native.includes('return .success(plan: plan)'));
assert(read(ios + 'Services/Payments/NativeAISubscriptionReceipts.swift').includes('case .review: throw AISubscriptionSyncError.accountReview') && native.includes('try await collectCurrentEntitlementJWS()'));
const config = read(ios + 'Services/Payments/NativeAISubscriptionConfiguration.swift');
assert(config.includes('isEnabled = s.enabled') && config.includes('isEnabled && hasProductMapping'));
assert(!config.includes('aiSubscriptions.enabled ||') && !config.includes('"6761268946"'));
const coordinator = read(android + 'data/AiMembershipCoordinator.kt');
assert(coordinator.trimEnd().split('\n').length <= 250);
assert(coordinator.includes('gate.begin(') && coordinator.includes('requireCurrent(ticket)') && coordinator.includes('if (annual) selected?.yearly else selected?.monthly'));
assert(!coordinator.includes('selected.yearly ?:') && coordinator.includes('purchase.pending') && coordinator.includes('runtimeConfig.canSell'));
const billing = read(android + 'data/AiNativeBillingManager.kt');
assert(billing.includes('product.membershipOffer(annual)') && billing.includes('MembershipFlowPolicy.matchingReceipt('));
assert(billing.includes('setObfuscatedAccountId(accountID)') && billing.includes('obfuscatedAccountId == accountID'));
assert(!billing.includes('?: matches.firstOrNull()') && billing.includes('if (!continuation.isActive)'));
for (const screen of ['AiScreen', 'AgentScreen']) {
  const s = read(android + `ui/screen/${screen}.kt`);
  assert(s.includes('membershipCoordinator.dispose()') && s.includes('purchaseSelectedPlan(activity, "Creator")') && s.includes('purchaseSelectedPlan(activity, "Studio")'));
  assert(s.includes('onReload = membershipCoordinator::reloadProducts') && s.includes('membershipCoordinator::manageSubscriptions'));
  assert(s.includes('androidx.activity.compose.LocalActivity.current') && s.includes('membershipCoordinator.hostUnavailable()'));
}
for (const path of [ios + 'Views/MainTabView.swift', ios + 'Views/Settings/SettingsView.swift']) {
  const s = read(path); assert(s.includes('case .received(let status, let actualPlan)') && s.includes('MembershipFlowPolicy.restoreMessage'));
}
const create = read(android + 'ui/component/MerchDraftCreation.kt');
assert(create.includes('suspend (String, String, String, List<String>, List<String>, String) -> Boolean'));
assert(create.includes('CatalogCreateReceipt.mayClose(') && create.includes('if (busy || submitted) return@TextButton'));
assert(!create.includes('LaunchedEffect(busy, error)') && !create.includes('if (error == null) { open = false }'));
assert(read(ios + 'Views/Shop/MerchProductEditor.swift').includes('ownerRevision == OwnerSessionContext.revision, originalImages == imageURLsText'));
const server = read('functions/index.js');
const play = server.slice(server.indexOf('exports.syncAndroidAiSubscriptionStatus ='), server.indexOf('exports.ingestRevenueCatAiEntitlementEvent ='));
assert(play.indexOf('assertGoogleSubscriptionAccount({uid, purchase: purchaseData') < play.indexOf('await acknowledgeGooglePlaySubscriptionPurchase('));
for (const name of ['syncAndroidAiSubscriptionStatus', 'syncIosAiSubscriptionStatus']) {
  const start = server.indexOf(`exports.${name} =`), end = server.indexOf('\n});', start);
  assert(!server.slice(start, end).includes('paymentSettings?.aiSubscriptions?.enabled !== true'), 'Verified reconciliation must not be blocked by the new-sale UI flag');
}
const binding = read('functions/src/payments/native-subscription-account.js');
assert(binding.trimEnd().split('\n').length <= 80 && !/require\(["'](?:firebase|google-auth)|\bfetch\(/.test(binding));
console.log('Catalog/membership flows: explicit draft receipt, canonical plans, exact offers, scope-bound purchase/sync, honest status and deliberate restore/retry. Source evidence only.');
