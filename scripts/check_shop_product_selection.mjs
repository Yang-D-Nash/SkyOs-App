// Targeted source/resource contracts only; no SDK initialization, domain tests or visual acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = file => readFileSync(new URL(`../${file}`, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/';
const between = (source, start, end) => {
  assert(source.includes(start), `Missing source boundary: ${start}`);
  const body = source.split(start)[1];
  assert(body.includes(end), `Missing closing source boundary: ${end}`);
  return body.split(end)[0];
};
const precedes = (source, first, second) => source.includes(first) && source.includes(second) &&
  source.indexOf(first) < source.indexOf(second);
const swiftOptions = read(ios + 'Models/Merchandise/MerchProductOptions.swift');
const kotlinOptions = read(android + 'ui/model/MerchProductOptions.kt');
for (const source of [swiftOptions, kotlinOptions]) {
  for (const method of ['colors', 'sizes', 'retained', 'preview', 'colorImages', 'genericImages', 'samePurchaseSource']) {
    assert(source.includes(`func ${method}(`) || source.includes(`fun ${method}(`), `Paired buyer API: ${method}`);
  }
  assert(!/import (SwiftUI|UIKit|AVFoundation|android\.|androidx\.)|Firebase|Firestore|URLSession|httpsCallable|addSnapshotListener|startCheckout|createOrder/.test(source),
    'Buyer options are SDK-free values and validation, not UI, transport or payment authority');
}
assert(swiftOptions.match(/includeUnavailable: true/g)?.length === 2 &&
  swiftOptions.includes('requiresAvailability: false') &&
  kotlinOptions.includes('MerchandiseVariantResolver.resolveVariant(item, size, normalized(color)).getOrNull()'),
  'Prepared/non-sale variants stay previewable without authorizing cart addition');
const kotlinOptionLists = between(kotlinOptions, 'fun colors(', 'fun preview(');
assert(kotlinOptionLists.includes('it.id.isNotBlank()') && !kotlinOptionLists.includes('availableForSale') &&
  kotlinOptionLists.includes('normalized(it.color) == normalized(color)') && kotlinOptionLists.includes('.distinctBy { normalized(it) }'),
  'Option lists retain normalized catalog labels, exclude blank identities and do not hide non-sale previews');
assert(swiftOptions.includes('return options.first { normalized($0) == key } ?? ""') &&
  kotlinOptions.includes('options.firstOrNull { normalized(it) == key }') &&
  kotlinOptions.includes('}.orEmpty()'), 'A case-only label refresh retains its canonical option; removal has no replacement');
for (const source of [swiftOptions, kotlinOptions]) {
  assert(source.includes('normalized($0.color) == normalized(color)') || source.includes('normalized(it.color) == normalized(color)'));
  assert(source.includes('normalized($0.size) == normalized(size)') || source.includes('normalized(it.size) == normalized(size)'));
  assert(source.includes('validatedImages('), 'Exact-size images are preferred inside the same selected color');
  for (const field of ['price', 'currency', 'available', 'availableForSale', 'isArchived', 'isVisibleInApp', 'variants']) {
    assert(source.includes(`shown.${field}`) && source.includes(`current.${field}`), `Displayed/current purchase-source field: ${field}`);
  }
}
assert(swiftOptions.includes('url.scheme?.lowercased() == "https"') && swiftOptions.includes('!host.isEmpty') &&
  swiftOptions.includes('url.user == nil, url.password == nil') && swiftOptions.includes('seen.insert(value).inserted') &&
  swiftOptions.includes('.prefix(8)') && kotlinOptions.includes('uri.scheme.equals("https", true)') &&
  kotlinOptions.includes('!uri.host.isNullOrBlank() && uri.userInfo == null') && kotlinOptions.includes('.distinct().take(8)'),
  'Images are HTTPS, credential-free, deduplicated and bounded, including generic overrides');
const swiftResolver = read(ios + 'Services/Merchandise/MerchandiseVariantResolver.swift');
const kotlinResolver = read('shared/src/commonMain/kotlin/com/skydown/shared/usecase/MerchandiseVariantResolver.kt');
assert(swiftResolver.includes('!ids.contains(""), Set(ids).count == ids.count') &&
  kotlinResolver.includes('ids.any(String::isEmpty) || ids.distinct().size != ids.size'),
  'Every variant identity is nonblank and globally unique before resolving any selected combination');
assert(!between(kotlinResolver, 'fun resolveVariant(', '\nprivate fun String?').includes('availableForSale') &&
  swiftResolver.includes('!requiresAvailability || exactMatch.availableForSale'),
  'Shared Android resolution remains availability-neutral; the caller owns eligibility');

const swiftDetail = read(ios + 'Views/Cart/SubView/MerchandiseDetailView.swift');
const shop = read(android + 'ui/screen/ShopScreen.kt');
for (const method of ['colors', 'sizes', 'preview', 'colorImages', 'genericImages']) {
  assert(swiftDetail.includes(`MerchProductOptions.${method}(`) && shop.includes(`MerchProductOptions.${method}(`),
    `Both native details consume the same focused presentation API: ${method}`);
}
assert(swiftDetail.includes('MerchBuyerSelection(') && shop.includes('MerchBuyerPickers(') &&
  shop.includes('MerchQuantityStepper('), 'Both details retain their native focused buyer controls instead of duplicating selection UI');
assert(swiftDetail.includes('guard !didInitializeSelection || selectionProductID != item.id else { return }') &&
  swiftDetail.includes('didInitializeSelection = true') && swiftDetail.includes('selectionSessionIdentity = authManager.currentSessionIdentity'),
  'Even a nil product ID initializes only once, and records the initiating account epoch');
assert(swiftDetail.includes('MerchProductOptions.retained(selectedColor, in: availableColors)') &&
  swiftDetail.includes('MerchProductOptions.retained(selectedSize, in: availableSizes)') &&
  shop.includes('MerchProductOptions.retained(selectedColor, colorOptions)') &&
  shop.includes('MerchProductOptions.retained(selectedSize, sizeOptions)'),
  'Native catalog changes canonicalize real choices without silently substituting another color or size');
assert(swiftDetail.includes('(1...10).contains(selectedQuantity)') && shop.includes('quantity in 1..10') &&
  shop.includes('canCheckout && isCurrentSession() && quantityValid'), 'A forged/restored quantity cannot enable addition');
assert(swiftDetail.includes('selectedURL.flatMap { current.firstIndex(of: $0) } ?? 0') &&
  shop.includes('heroImages.indexOf(selectedImage).coerceAtLeast(0)'), 'Gallery refresh retains a still-present image by URL, not stale index');
const destination = read(ios + 'Views/Shop/ShopProductDetailDestination.swift');
assert(destination.includes('@ObservedObject var viewModel: MerchandiseViewModel') &&
  destination.includes('viewModel.merchandiseItems.filter { $0.id == id }') &&
  destination.includes('matches.count == 1 ? matches.first : nil') && destination.includes('if let item = currentItem') &&
  destination.includes('MerchProductOptions.samePurchaseSource(item, current)') &&
  destination.includes('shop.detail.catalog_changed') && destination.includes('action: { dismiss() }') &&
  !/MerchandiseViewModel\(\)|\.task\s*\{|Firestore|URLSession|loadItems\(/.test(destination),
  'Detail borrows one uniquely loaded current product; missing/ambiguous identity has an explicit safe return, not stale data or extra IO');
assert(read(ios + 'Views/Shop/ShopView.swift').includes('ShopProductDetailDestination('), 'The actual shop sheet uses its current-catalog destination');
const swiftAdd = between(swiftDetail, 'private func addToCart()', 'private func openCartFromDetail()');
assert(precedes(swiftAdd, 'guard canOrder', 'cartVM.addItem(') &&
  precedes(swiftAdd, 'let result = cartVM.addItem(', 'guard selectionSessionIdentity == authManager.currentSessionIdentity, isContextCurrent()') &&
  precedes(swiftAdd, 'guard selectionSessionIdentity == authManager.currentSessionIdentity, isContextCurrent()', 'cartAddState = .added'),
  'Swift checks actual catalog/session eligibility before addition and again before publishing success');
assert(destination.includes('.id(sessionIdentity)') &&
  destination.includes('authManager.currentSessionIdentity == sessionIdentity') &&
  swiftDetail.includes('session == authManager.currentSessionIdentity') &&
  read(ios + 'Views/Shop/ShopView.swift').includes('requestedSession == authManager.currentSessionIdentity'),
  'Swift modal state and delayed cart return are bound to account epoch, not UID alone');
const shopModel = read(android + 'ui/viewmodel/ShopViewModel.kt');
const androidAdd = between(shopModel, 'fun addSelectionToCart(', '\n    fun refresh()');
assert(androidAdd.includes('allItems.singleOrNull { it.id == item.id }') &&
  androidAdd.includes('filterVisibleItems(allItems,') && androidAdd.includes('isAdmin = AppContainer.currentUser.value?.isPlatformOwner == true') &&
  precedes(androidAdd, 'MerchProductOptions.samePurchaseSource(item, currentItem)', 'AppCartStore.commitAddition(uid)') &&
  precedes(androidAdd, 'requireCartSelectionSession(uid, expectedAccountID, expectedSessionGeneration)', 'AppCartStore.commitAddition(uid)') &&
  androidAdd.includes('item = currentItem'), 'Android addition rejects stale/ambiguous/hidden snapshots and former account epochs without another read');
const cartSession = between(shopModel, 'private fun requireCartSelectionSession(', '\n    fun addSelectionToCart(');
assert(cartSession.includes('uid != expectedAccountID') && cartSession.includes('AppContainer.currentUser.value?.id != expectedAccountID') &&
  cartSession.includes('AppSessionStore.sessionGeneration.value != expectedSessionGeneration') &&
  cartSession.includes('throw MerchCartSelectionFailure(MerchCartBlocker.STATE_CHANGED)') &&
  androidAdd.split('requireCartSelectionSession(uid, expectedAccountID, expectedSessionGeneration)').length === 3,
  'The shared session assertion retains identity/epoch checks before and inside the cart commit');
assert(shop.includes('val detailAccountID = currentUser?.id') && shop.includes('val detailSessionGeneration = sessionGeneration') &&
  shop.includes('expectedAccountID = detailAccountID') && shop.includes('expectedSessionGeneration = detailSessionGeneration') &&
  shop.includes('AppSessionStore.sessionGeneration.value == sessionGeneration') &&
  shop.includes('choice.accountId == AppSessionStore.currentUser.value?.id') &&
  shop.includes('choice.sessionGeneration == AppSessionStore.sessionGeneration.value'),
  'Android captures immutable callback identity and gates cart return on the actual current epoch');
assert(shop.includes('selected.id?.takeIf(String::isNotBlank)') &&
  shop.includes('uiState.items.singleOrNull { it.id == id }') &&
  shop.includes('if (item == null) {\n                    MerchProductUnavailableDialog(') &&
  shopModel.match(/singleOrNull \{ item -> !selected\.id\.isNullOrBlank\(\) && item\.id == selected\.id \} \?: selected/g)?.length === 2 &&
  read(android + 'ui/component/MerchProductUnavailableDialog.kt').includes('onAction = onClose'),
  'Android keeps missing/ambiguous selection understandable but never uses its old snapshot as a purchase fallback');
const androidAddTap = between(shop, '                onAdd = {', '                onContinueShopping =');
assert(precedes(androidAddTap, 'canAddToCart && isCurrentSession()', 'val result = onAddToCart(') &&
  precedes(androidAddTap, 'val result = onAddToCart(', 'if (isCurrentSession()) cartAddState = MerchCartAddState.completed(result)') &&
  shop.includes('if (result.isSuccess && AppSessionStore.currentUser.value?.id == detailAccountID &&\n                            AppSessionStore.sessionGeneration.value == detailSessionGeneration)'),
  'Android revalidates actual epoch after the response before publishing Added or its parent acknowledgement');

const swiftPolicy = read(ios + 'Models/CartItem/MerchCartAddition.swift');
const androidPolicy = read(android + 'model/catalog/MerchCartSelectionPolicy.kt');
assert(precedes(swiftPolicy, 'return .failure(.priceChanged)', 'updated[index].quantity += selection.quantity') &&
  swiftPolicy.includes('updated[index].effectiveUnitPrice == price') &&
  precedes(androidPolicy, 'throw MerchCartSelectionFailure(MerchCartBlocker.PRICE_CHANGED)', 'val updated = CartUseCase.addItem(') &&
  androidPolicy.includes('(existing.unitPrice ?: existing.item.price) != price'),
  'An old cart price or currency is blocked before quantity merge; it is never silently repriced');
assert(swiftDetail.includes('(selectedUnitPrice * Double(selectedQuantity)).isFinite') &&
  shop.includes('(selectedUnitPrice * quantity).isFinite()') &&
  swiftPolicy.includes('(price * Double(selection.quantity)).isFinite') &&
  precedes(swiftPolicy, '(price * Double(updated[index].quantity + selection.quantity)).isFinite', 'updated[index].quantity += selection.quantity') &&
  androidPolicy.includes('!(price * quantity).isFinite()') &&
  precedes(androidPolicy, '!(price * (existing.quantity + quantity)).isFinite()', 'val updated = CartUseCase.addItem('),
  'Finite unit price does not authorize a nonfinite selected or merged line total');
assert(swiftPolicy.includes('priceChanged') && read(ios + 'Views/Shop/MerchCartAddFeedback.swift').includes('case .priceChanged:') &&
  androidAdd.includes('MerchCartBlocker.PRICE_CHANGED -> R.string.shop_cart_add_price_changed'),
  'Changed price has a typed local failure and explicit recovery copy on each platform');
const fixturePath = 'scripts/tests/fixtures/merch-product-options.json';
const fixture = JSON.parse(read(fixturePath));
assert.equal(fixture.schemaVersion, 1, 'Shared product fixture has an explicit schema');
for (const [section, count] of [['optionCases', 13], ['purchaseCases', 17], ['cartCases', 9]]) {
  assert(Array.isArray(fixture[section]));
  assert.equal(fixture[section].length, count, `Retain the shared ${section} vectors`);
  assert.equal(new Set(fixture[section].map(vector => vector.id)).size, count, `Unique ${section} identities`);
  for (const vector of fixture[section]) assert(typeof vector.id === 'string' && vector.id.length > 0);
}
for (const vector of fixture.optionCases) {
  assert(vector.item && Array.isArray(vector.item.variants) && typeof vector.size === 'string' && typeof vector.color === 'string');
  for (const key of ['colors', 'sizes', 'colorImages', 'genericImages']) {
    assert(Array.isArray(vector.expected[key]) && vector.expected[key].every(value => typeof value === 'string'));
  }
  for (const key of ['retainedColor', 'retainedSize']) assert(typeof vector.expected[key] === 'string');
  for (const key of ['previewID', 'previewCurrency']) assert(vector.expected[key] === null || typeof vector.expected[key] === 'string');
  assert(vector.expected.previewPrice === null || Number.isFinite(vector.expected.previewPrice));
  assert(vector.expected.previewAvailable === null || typeof vector.expected.previewAvailable === 'boolean');
}
for (const vector of fixture.purchaseCases) {
  assert(vector.shown && vector.current && typeof vector.expected === 'boolean');
}
for (const vector of fixture.cartCases) {
  assert(vector.oldItem && vector.currentItem && Number.isSafeInteger(vector.quantity) && Number.isSafeInteger(vector.addQuantity));
  assert((vector.initiallyEmpty === undefined || typeof vector.initiallyEmpty === 'boolean') &&
    ['added', 'merged', 'priceChanged', 'blocked'].includes(vector.expected));
}
const gradleTestInputs = read('androidApp/build.gradle.kts')
  .split('tasks.withType<org.gradle.api.tasks.testing.Test>().configureEach {')[1] ?? '';
assert(gradleTestInputs.includes(`rootProject.file("${fixturePath}")`) && gradleTestInputs.includes('inputs.files(') &&
  gradleTestInputs.includes('.withPathSensitivity(org.gradle.api.tasks.PathSensitivity.RELATIVE)'),
  'The parsed shared fixture is an actual Android test input, not a runtime catalog');
assert(read(android.replace('src/main/java', 'src/test/java') + 'ui/model/MerchProductOptionsFixtureTest.kt')
  .includes(`val path = "${fixturePath}"`) &&
  read('scripts/tests/run-merch-product-options-local.sh').includes(`$repo_root/${fixturePath}`),
  'Both actual native test entry points refer to this fixture; this guard does not execute them');
const keys = ['shop.detail.catalog_changed.title', 'shop.detail.catalog_changed.body', 'shop.detail.catalog_changed.back',
  'shop.cart.add.price_changed', 'shop.detail.readiness.login', 'shop.detail.readiness.detail.login_required',
  'shop.detail.readiness.variant_unavailable', 'shop.detail.readiness.detail.variant_unavailable'];
const decodeXML = value => value.replaceAll('&amp;', '&').replaceAll('&lt;', '<').replaceAll('&gt;', '>')
  .replaceAll('&quot;', '"').replaceAll('&apos;', "'");
for (const language of ['de', 'en']) {
  const swiftCopy = read(ios + `${language}.lproj/Localizable.strings`);
  const androidCopy = read(`androidApp/src/main/res/${language === 'de' ? 'values-de' : 'values'}/strings.xml`);
  for (const key of keys) {
    const swiftMatches = [...swiftCopy.matchAll(new RegExp(`^"${key.replaceAll('.', '\\.')}" = "([^"\\n]*)";`, 'gm'))];
    const androidMatches = [...androidCopy.matchAll(new RegExp(`<string name="${key.replaceAll('.', '_')}">([^<]*)</string>`, 'g'))];
    assert.equal(swiftMatches.length, 1, `Exactly one iOS ${language} product key: ${key}`);
    assert.equal(androidMatches.length, 1, `Exactly one Android ${language} product key: ${key}`);
    assert(swiftMatches[0][1].trim().length > 0, `Nonempty product copy: ${key}`);
    assert.equal(swiftMatches[0][1], decodeXML(androidMatches[0][1]), `Paired ${language} product copy: ${key}`);
  }
}
console.log('Shop product selection source/resource contracts: canonical options, exact-color media, current products/session gates, typed stale-cart-price/nonfinite-total blocking, parsed shared fixture and scoped DE/EN copy. Not domain/runtime, payment/security or visual acceptance.');
