// Focused presentation/source contracts. Not a behavioral, payment, storage or visual acceptance test.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const ios = 'Skydown App/Views/Cart/';
const android = 'androidApp/src/main/java/com/nash/skyos/ui/';
const swift = read(ios + 'SubView/CartCheckoutConfirmSheet.swift');
const kotlin = read(android + 'component/CartCheckoutReviewDialog.kt');
const swiftItems = read(ios + 'SubView/CartCheckoutReviewItems.swift');
const kotlinItems = read(android + 'component/CartCheckoutReviewItems.kt');
for (const [source, keyPrefix] of [[swift, 'cart.review.'], [kotlin, 'cart_review_']]) {
  let previous = source.indexOf('CartCheckoutReviewItems(');
  assert(previous >= 0);
  for (const key of ['contact', 'address', 'payment', 'total', 'safety']) {
    const index = source.indexOf(keyPrefix + key, previous);
    assert(index > previous, `Review section order: ${keyPrefix + key}`); previous = index;
  }
  assert(source.includes('cart.checkout.review.confirm') && source.includes('cart.checkout.review.back'));
  assert(source.includes('continuesToPayment'));
  assert(!/Firebase|httpsCallable|createOrder|startHostedCheckout|onAppear|LaunchedEffect/.test(source));
}
assert(swift.includes('display.hosted && !display.zeroCost') && kotlin.includes('hosted && !zeroCost'));
assert(swift.includes('isEnabled: !isSubmitting, isLoading: isSubmitting') &&
  swift.includes('action: onCancel') && swift.includes('submittedDisplay = display\n                            onConfirm()'));
assert(kotlin.includes('onConfirm, accent =') && kotlin.includes('onDismissRequest = { if (!isSubmitting) onDismiss() }') &&
  kotlin.includes('decorFitsSystemWindows = false') && kotlin.includes('.systemBarsPadding()'));
for (const [source, limit] of [[swift, 200], [kotlin, 100], [swiftItems, 80], [kotlinItems, 100]]) {
  assert(source.trimEnd().split('\n').length <= limit, `Focused native review exceeds ${limit} lines`);
}
assert(swiftItems.includes('private let pageSize = 3') && kotlinItems.includes('val pageSize = 3'));
assert(swiftItems.includes('items.dropFirst(currentPage * pageSize).prefix(pageSize)') &&
  kotlinItems.includes('items.drop(currentPage * pageSize).take(pageSize)'));
assert(swiftItems.includes('min(max(0, page), pageCount - 1)') && kotlinItems.includes('page.coerceIn(0, pageCount - 1)'));
assert(swiftItems.includes('.onChange(of: items.map(\\.id)) { page = 0 }') &&
  kotlinItems.includes('remember(identity) { mutableIntStateOf(0) }'));
for (const source of [swiftItems, kotlinItems]) {
  assert(source.includes('SkydownPageControls(') && source.includes('pageCount > 1'));
  assert(source.includes('line.size') && source.includes('line.color') && source.includes('line.quantity'));
  assert(!/lineLimit|maxLines|onConfirm|onDismiss|Firestore|httpsCallable|clearCart|startHostedCheckout/.test(source));
}
const swiftRoot = read(ios + 'CartView.swift');
assert(swiftRoot.includes('address: composedShippingAddress') && swiftRoot.includes('customer: [name, email, whatsApp]'));
const kotlinRoot = read(android + 'screen/CartScreen.kt');
assert(kotlinRoot.includes('zeroCost = cartPricingSummary(source).total <= 0.01') && kotlinRoot.includes('total = review.total, hosted = isHosted'));
for (const [path, style] of [[swiftItems, 'AppTypography.listTitle'], [kotlinItems, 'SkydownListTitleTextStyle']]) assert(path.includes(style));
console.log('Checkout review presentation: matching section order, complete variant identity, three-line paging, explicit return and untouched callback ownership. Source evidence only.');
