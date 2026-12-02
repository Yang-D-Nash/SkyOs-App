// Targeted native source contracts. Not a screenshot, gesture, account, shipping or payment test.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/ui/';
for (const p of [ios + 'Models/Order/OrdersPresentationState.swift', android + 'model/OrdersPresentationState.kt']) {
  const source = read(p);
  assert(source.includes('pageSize = 6') && source.includes('entryKeys') && source.includes('focusConsumed'));
  assert(source.trimEnd().split('\n').length <= 80);
  assert(!/SwiftUI|UIKit|Firebase|androidx|Coroutine|createOrder|updateOrder|URLSession/.test(source));
}
const swift = read(ios + 'Views/Orders/OrderView.swift');
const kotlin = read(android + 'screen/OrderScreen.kt');
assert(swift.includes('presentation.visibleRange(total: viewModel.orders.count)') && swift.includes('SkydownPageControls(page: pageBinding'));
assert(kotlin.includes('presentation.visibleRange(uiState.orders.size)') && kotlin.includes('SkydownPageControls(presentation.currentPage'));
assert(swift.includes('guard !viewModel.isLoading, viewModel.errorMessage == nil else { return }') &&
  kotlin.includes('if (!uiState.isLoading && uiState.errorMessage == null)'));
assert(swift.includes('.id(authManager.currentSessionIdentity)') && swift.includes('presentation = OrdersPresentationState(); scrollTarget = nil') &&
  kotlin.includes('remember(accountEpoch)') && kotlin.includes('key(accountEpoch, entryKey)'));
assert(swift.includes('.scrollPosition(id: $scrollTarget, anchor: .top)') && kotlin.includes('requestScrollToItem(index % OrdersPresentationState.pageSize + 1)'));
const swiftCard = read(ios + 'Views/Orders/OrdersOrderCard.swift');
const kotlinCard = read(android + 'component/OrdersOrderCard.kt');
for (const [source, token] of [[swiftCard, 'orders.scene.details'], [kotlinCard, 'orders_scene_details']]) {
  assert(source.includes('OrdersOrderSummary(') && source.includes('OrdersItemList(') && source.includes(token));
  assert(source.includes('orders.card.tracking') && source.includes('orders.card'));
  for (const field of ['shippingAddress', 'paymentReference', 'trackingNumber', 'shippingCarrier', 'stripePaymentIntentId', 'shopifyOrderId']) assert(source.includes(field));
  assert(!/Firebase|httpsCallable|onConfirmPayment|onDelete|unitCost|supplierCost|productionCost/.test(source));
}
assert(swiftCard.includes('url.scheme?.lowercased() == "https"') && swiftCard.includes('url.user == nil, url.password == nil') &&
  kotlinCard.includes('it.scheme.equals("https", true)') && kotlinCard.includes('it.userInfo == null'));
assert(kotlin.includes('order.paymentStatus == "confirmed"') && swiftCard.includes('order.paymentStatus == "confirmed"'));
for (const p of [ios + 'Views/Orders/OrdersOrderSummary.swift', android + 'component/OrdersOrderSummary.kt']) {
  const source = read(p);
  assert(source.includes('orders.card.summary') && source.includes('amount_unknown') && source.includes('unknown'));
  assert(!/lineLimit|maxLines|repeatForever|infiniteRepeatable/.test(source));
}
for (const p of [ios + 'Views/Orders/OrdersItemList.swift', android + 'component/OrdersItemList.kt']) {
  const source = read(p);
  assert(source.includes('orders.card.items') && source.includes('unit_price') && source.includes('quantity'));
  assert(!/lineLimit|maxLines|unitPrice.*\*|createOrder|httpsCallable/.test(source));
}
assert(read(ios + 'Views/Orders/OrdersOverviewComponents.swift').includes('SkydownCinemaHorizon(colorScheme: colorScheme, world: .shop)') &&
  read(android + 'component/OrdersOverviewCard.kt').includes('SkydownCinemaHorizon(world = SkydownAtmosphereWorld.Shop)'));
console.log('Orders world: bounded six-record window, explicit details, exact notification focus, distinct stored statuses and preserved tracking/owner gates. Source evidence only.');
