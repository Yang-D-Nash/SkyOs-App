// Targeted source contracts only; not native UI, SDK, storage or payment acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL('../' + p, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/';
for (const [file, max] of [
  [ios + 'Models/CartItem/DirectOrderResumeAdmission.swift', 40],
  [ios + 'Models/CartItem/DirectOrderRecoverySelection.swift', 100],
  [ios + 'Services/Order/DirectOrderRecoveryClient.swift', 80],
  [ios + 'Views/Cart/SubView/DirectOrderRecoveryCard.swift', 90],
  [android + 'model/catalog/DirectOrderResumeAdmission.kt', 40],
  [android + 'data/DirectOrderRecoveryClient.kt', 100],
  [android + 'ui/component/DirectOrderRecoveryCard.kt', 100],
]) assert(read(file).split('\n').length <= max, `Keep recovery modules focused: ${file}`);
for (const file of [ios + 'Models/CartItem/DirectOrderResumeAdmission.swift', android + 'model/catalog/DirectOrderResumeAdmission.kt']) {
  const source = read(file);
  assert(source.includes('expectedRequest == currentRequest') && source.includes('expectedEpoch == currentEpoch') &&
    source.includes('owner == currentOwner') && source.includes('!busy') && source.includes('!blocked'));
  assert(!/Firebase|Firestore|Functions|URLSession|SwiftUI|androidx/.test(source));
}
const swiftVM = read(ios + 'ViewModels/Cart/CartViewModel.swift');
const kotlinVM = read(android + 'ui/viewmodel/CartViewModel.kt');
assert(swiftVM.includes('DirectOrderResumeAdmission.allows(') && kotlinVM.includes('DirectOrderResumeAdmission.allows('));
assert(swiftVM.includes('DirectOrderRecoveryClient.saved(owner: saved.owner) == saved') &&
  kotlinVM.includes('DirectOrderRecoveryClient.saved(saved.owner) == saved'), 'Late results cannot consume a replaced device journal');
for (const source of [swiftVM, kotlinVM]) assert(source.includes('refreshDirectOrderRecovery()') && source.includes('acknowledgeDirectOrder'));
const swiftClient = read(ios + 'Services/Order/DirectOrderRecoveryClient.swift');
const kotlinClient = read(android + 'data/DirectOrderRecoveryClient.kt');
for (const source of [swiftClient, kotlinClient]) {
  assert(source.includes('directOrderRequestID') && source.includes('submitMerchOrder'));
  assert(!/UUID\(\)|randomUUID|\.remove\(|\.delete\(|confirmed.*true/.test(source), 'Resuming never generates an ID, deletes intent or confirms payment');
}
const swiftCard = read(ios + 'Views/Cart/SubView/DirectOrderRecoveryCard.swift');
const kotlinCard = read(android + 'ui/component/DirectOrderRecoveryCard.kt');
assert(swiftCard.includes('.confirmationDialog(') && swiftCard.includes('expectedEpoch: epoch') &&
  swiftCard.includes('.onChange(of: cart.directRecoveryRequestID)'));
assert(kotlinCard.includes('remember(context, requestID)') && !kotlinCard.includes('rememberSaveable') &&
  kotlinCard.includes('if (requestID == expected) onResume(expected)'));
assert(read(ios + 'Views/Cart/CartView.swift').includes('DirectOrderRecoveryCard(onOpenOrders:') &&
  read(android + 'ui/screen/CartScreen.kt').includes('viewModel.resumeDirectOrder(id, directEpoch, directCartEpoch)'));
assert(read(android + 'ui/model/CartCheckoutReviewPolicy.kt').includes('current.directRecoverySummary != null || current.directRecoveryBusy'));
const swiftSubmit = read(ios + 'Services/Order/OrderServicing.swift');
const kotlinSubmit = read(android + 'data/repository/AndroidOrderRepository.kt');
assert(swiftSubmit.includes('KeychainDirectOrderJournal().load(owner: owner) == intent') &&
  swiftSubmit.includes('orderID == expectedOrderID'), 'Normal direct submission must validate journal and receipt before returning');
assert(!swiftSubmit.includes('if let orderID = result.data as? String, !orderID.isEmpty'));
assert(kotlinSubmit.includes('CheckoutPendingStore.loadDirectOrder(owner) == intent') &&
  kotlinSubmit.includes('check(receipt == com.nash.skyos.data.CheckoutPendingStore.expectedDirectOrderID(owner, intent.requestID))'));
assert(swiftSubmit.includes('.validateReceipt(intent: intent, orderID: orderID, expectedOrderID: expectedOrderID)') &&
  kotlinSubmit.includes('CheckoutPendingStore.validateDirectOrderReceipt(intent, receipt)'));
const orderList = read(ios + 'ViewModels/Order/OrderViewModel.swift');
assert(orderList.includes('sessionIdentityChanges.sink') && orderList.includes('self.generation == request') &&
  orderList.includes('self.authManager?.currentSessionIdentity == epoch'));
assert(read(ios + 'Views/Orders/OrderView.swift').includes('viewModel.bind(to: authManager)'));
console.log('Direct order recovery source contracts OK; no native/runtime acceptance implied.');
