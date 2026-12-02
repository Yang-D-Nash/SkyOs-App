// Source contracts only, not a rendered/gesture/commerce acceptance test.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/ui/';
const swiftHeader = read(ios + 'Views/Shop/ShopCollectionOpeningHeader.swift');
const kotlinHeader = read(android + 'component/ShopCollectionOpeningHeader.kt');
for (const token of ['galleryMaximumHeight', 'galleryMinimumHeight', 'galleryWidthScale']) {
  const pattern = new RegExp(`(?:let|val) ${token}[^=\\n]*= ([\\d.]+)`);
  const a = Number(swiftHeader.match(pattern)?.[1]), b = Number(kotlinHeader.match(pattern)?.[1]);
  assert(Number.isFinite(a) && a === b, `Gallery token mismatch: ${token}`);
}
assert(swiftHeader.includes('SkydownCinemaHorizon(colorScheme: colorScheme, world: .shop)') &&
  kotlinHeader.includes('SkydownCinemaHorizon(world = SkydownAtmosphereWorld.Shop)'));
for (const header of [swiftHeader, kotlinHeader]) assert(header.includes('skydownCinematicArrival()'));
const swift = read(ios + 'Views/Cart/SubView/MerchandiseDetailView.swift');
const kotlin = read(android + 'component/MerchProductHero.kt');
const root = read(android + 'screen/ShopScreen.kt');
assert(swift.includes('.frame(height: galleryHeight)') && swift.includes('availableWidth * ShopCollectionSceneTokens.galleryWidthScale') &&
  swift.includes('dynamicTypeSize.isAccessibilitySize || verticalSizeClass == .compact'));
assert(kotlin.includes('.height(galleryHeight)') && kotlin.includes('maxWidth * ShopCollectionSceneTokens.galleryWidthScale') &&
  kotlin.includes('density.fontScale >= 1.5f || compactHeight'));
assert(swift.includes('world: .shop') && root.includes('world = SkydownAtmosphereWorld.Shop, includeScreenGradient = false') &&
  root.includes('decorFitsSystemWindows = false'), 'Product detail belongs to its world, not an inset scrim card');
assert(root.includes('priceKnown = hasResolvedPrice') && kotlin.includes('if (priceKnown) SkydownPrimaryActionTextStyle else SkydownBodyCaptionTextStyle'),
  'Unresolved prices retain honest secondary styling');
assert(swift.includes('Text("\\(selectedImageIndex + 1) / \\(imageURLs.count)")') &&
  kotlin.includes('Text("${pager.currentPage + 1} / ${images.size}"'), 'Both galleries expose their position');
for (const source of [swift, kotlin]) {
  assert(source.includes('shop.merch.fullscreen.open') && source.includes('SkydownActionTokens.minimumTarget'));
  assert(source.includes('MerchSpatialStage('));
}
assert(swift.split('private struct MerchDetailHeroImage:')[1]?.includes('.aspectRatio(contentMode: .fit)') &&
  kotlin.includes('contentScale = ContentScale.Fit'), 'Product art stays fully fitted');
const swiftRow = read(ios + 'Views/Shop/SubView/MerchandiseItemView.swift');
const kotlinRow = read(android + 'component/MerchandiseCard.kt');
assert(swiftRow.includes('AppTypography.primaryAction') && kotlinRow.includes('style = SkydownPrimaryActionTextStyle'));
assert(!swiftRow.split('Text(item.name)')[1]?.split('Text(item.price')[0]?.includes('lineLimit') &&
  !kotlinRow.split('text = item.name,')[1]?.split('text = formattedPrice,')[0]?.includes('maxLines'), 'Catalog identity must wrap');
assert(read(ios + 'Views/Shop/SubView/MerchandiseRowView.swift').includes('AppLocalized.text("shop.product.choose_options"') &&
  kotlinRow.includes('stringResource(R.string.shop_product_choose_options)'));
for (const platform of ['swift', 'kotlin']) {
  const shelf = platform === 'swift' ? read(ios + 'Views/Shop/ShopLandingCuratedModule.swift') : read(android + 'component/ShopLandingCuratedModule.kt');
  assert(shelf.includes(platform === 'swift' ? 'AppTypography.listTitle' : 'SkydownListTitleTextStyle'));
  assert(!/lineLimit|maxLines/.test(shelf), 'Product identities must wrap');
  assert(!/Firestore|httpsCallable|createOrder|startCheckout|repeatForever|infiniteRepeatable/.test(shelf));
}
console.log('Shop visual hierarchy: paired responsive gallery, fitted art, world surfaces and readable product roles. Source evidence only.');
