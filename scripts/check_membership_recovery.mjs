// Local source wiring/size checks, not native store acceptance or concurrency proof.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const ios = 'Skydown App/', android = 'androidApp/src/main/java/com/nash/skyos/';
const strings = source => [...source.matchAll(/"([^"\n]*)"/g)].map(m => m[1]).sort();
assert.deepEqual(strings(read(ios + 'Models/Settings/MembershipRecovery.swift')), strings(read(android + 'model/MembershipRecovery.kt')), 'Recovery user copy must match across platforms');
for (const [path, cap] of [[ios + 'Models/Settings/MembershipRecovery.swift', 100], [ios + 'ViewModels/Settings/MembershipRecoveryStore.swift', 140],
  [android + 'model/MembershipRecovery.kt', 100], [android + 'model/MembershipRecoveryStore.kt', 150]]) {
  const s = read(path); assert(s.trimEnd().split('\n').length <= cap, path);
  assert(!/^import (Firebase|StoreKit|SwiftUI|com\.google\.firebase|androidx)/m.test(s), path);
  if (path.includes('Store.')) {
    assert(!s.includes('.reserve(') && !s.includes('.cancel(') && !s.includes('.purchase('));
    for (const part of ['cachedProofs', 'recordVerified', 'inspectionFailed', 'rerun', 'requireCurrent']) assert(s.includes(part), path + part);
  }
}
const androidRecovery = read(android + 'data/AiSubscriptionRecovery.kt');
assert(androidRecovery.includes('withTimeout(30_000L)') && androidRecovery.includes('billing.purchaseChanges.collect'));
assert(androidRecovery.includes('setForeground(active: Boolean)') && androidRecovery.includes('if (active) request(MembershipRecoveryReason.Foreground)'));
assert(androidRecovery.includes('currentContext() == context && user?.id == context.accountID'));
assert(read(android + 'MainActivity.kt').includes('AiSubscriptionRecovery.get(applicationContext).setForeground(true)'));
const billing = read(android + 'data/AiNativeBillingManager.kt');
assert(billing.indexOf('changes.tryEmit(Unit)') < billing.indexOf('val continuation = pendingPurchaseContinuation ?: return'));
assert(billing.includes('connectionMutex.withLock') && billing.includes('hasOpenPurchaseFlow'));
const coordinator = read(android + 'data/AiMembershipCoordinator.kt');
assert(coordinator.includes('recovery.beginPurchase()') && coordinator.includes('recovery.recordVerified(') && !coordinator.includes('billing.dispose()'));
const native = read(ios + 'Services/Payments/NativeAISubscriptionStore.swift');
assert(native.trimEnd().split('\n').length <= 450 && native.includes('recovery.beginPurchase()') && native.includes('await recovery.resume(.event)'));
assert(native.includes('case .none where forceEmptySync') && native.includes('recovery.invalidate(); recoveryService.invalidate()'));
assert(read(ios + 'SkydownApp.swift').includes('resumeOpenPurchases(foreground: true)'));
const receipts = read(ios + 'Services/Payments/NativeAISubscriptionReceipts.swift');
assert(receipts.includes('Transaction.unfinished') && receipts.includes('Transaction.currentEntitlements') && receipts.includes('MembershipFlowPolicy.mayFinishReceipt'));
for (const path of [ios + 'Views/AI/NativeAIMembershipSheet.swift', ios + 'Views/Settings/NativeAISubscriptionStatusCard.swift',
  android + 'ui/component/AiMembershipSheet.kt', android + 'ui/component/SettingsMembershipControls.kt']) assert(read(path).includes('MembershipRecoveryPanel'));
assert(read(android + 'ui/screen/SettingsScreen.kt').includes('SettingsMembershipControls('));
assert(read(android + 'ui/component/SettingsMembershipControls.kt').trimEnd().split('\n').length <= 80);
const server = read('functions/src/payments/subscription-purchase-recovery.js');
assert(server.trimEnd().split('\n').length <= 80 && server.includes('readLifecycle'));
assert(!/\b(?:tx\.(?:set|update|delete)|fetch)\(/.test(server), 'Inspection must remain read-only');
assert(read('functions/src/payments/subscription-purchase-exports.js').includes('if (data.action === "inspect") return inspect(uid)'));
console.log('Membership recovery: app-owned pending listener, foreground reconciliation, durable own-account inspection, explicit no-repurchase states and SDK-free context gates. Source evidence only.');
