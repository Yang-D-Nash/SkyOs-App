// Native source/layout contracts only. Not a screenshot, gesture, persistence or payment test.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/ui/';
const swift = read(ios + 'Views/Cart/CartView.swift');
const kotlin = read(android + 'screen/CartScreen.kt');
const between = (source, start, end) => {
  assert(source.includes(start), `Missing boundary: ${start}`);
  const body = source.split(start)[1];
  assert(body.includes(end), `Missing boundary: ${end}`);
  return body.split(end)[0];
};
const swiftHero = between(swift, 'private struct CartHeroCard: View', 'private struct CartHandoverStrip: View');
const kotlinHero = between(kotlin, 'private fun CartOverviewCard(', 'private fun PaymentMethodAvailabilityCard(');
assert(swiftHero.includes('SkydownCinemaHorizon(colorScheme: colorScheme, world: .shop)') &&
  kotlinHero.includes('SkydownCinemaHorizon(world = SkydownAtmosphereWorld.Shop)'));
assert(swiftHero.includes('AppTypography.cinemaEditorialTitle') && kotlinHero.includes('SkydownCinemaEditorialTextStyle'));
// Premium-Audit 04.12.: one quiet status line instead of framed pills; no decorative bag target.
assert(swiftHero.includes('Text(statusLine)') && swiftHero.includes('.lineLimit(1)') && !swiftHero.includes('CartBadge(') &&
  !swiftHero.includes('.overlay(alignment:'), 'Opening status must occupy layout, not overlay body copy');
assert(kotlinHero.includes('statusParts.joinToString(" · ")') && kotlinHero.includes('maxLines = 1') && !kotlinHero.includes('CartInfoPill('),
  'Opening status is one quiet line');
assert(!swiftHero.includes('bag.fill') && !kotlinHero.includes('ShoppingBag'), 'No decorative bag in the opening');
for (const source of [swiftHero, kotlinHero]) {
  assert(source.includes('cart.scene.opening'));
  assert(!/repeatForever|infiniteRepeatable|httpsCallable|Firestore/.test(source));
}
assert(swift.includes('SkydownAtmosphereBackdrop(colorScheme: colorScheme, world: .shop)') &&
  kotlin.includes('skydownAtmosphereBackground(world = SkydownAtmosphereWorld.Shop, includeScreenGradient = false)'));
const swiftLine = between(swift, 'private struct CartItemCard: View', 'private struct CartInputField: View');
const kotlinLine = between(kotlin, 'private fun CartItemCard(', 'private fun CartInfoPill(');
assert(swiftLine.includes('availableWidth < 340') && swiftLine.includes('.frame(maxWidth: .infinity, alignment: .leading)') &&
  swiftLine.includes('.onGeometryChange(for: CGFloat.self)'), 'Swift line measures a filled parent, not the selected intrinsic layout');
assert(kotlinLine.includes('maxWidth < 340.dp') && kotlinLine.includes('fontScale >= 1.5f') && kotlinLine.includes('FlowRow('));
assert(swiftLine.includes('ViewThatFits(in: .horizontal)') && !swiftLine.includes('lineLimit'));
assert(swiftLine.includes('cartItem.quantity <= 1 : cartItem.quantity >= 10') &&
  kotlinLine.includes('enabled = editable && quantity > 1') && kotlinLine.includes('enabled = editable && quantity < 10'));
for (const source of [swiftLine, kotlinLine]) {
  assert(source.includes('SkydownActionTokens.minimumTarget'));
  assert(source.includes('onQuantityChange(-1)') && source.includes('onQuantityChange(1)'));
  assert(!/httpsCallable|Firestore|createOrder|startHostedCheckout|clearCart/.test(source));
}
for (const [path, titleRole, captionRole] of [
  [ios + 'Views/Shop/MerchCartAddFeedback.swift', 'AppTypography.listTitle', 'AppTypography.bodyCaption'],
  [android + 'component/MerchCartAddFeedback.kt', 'SkydownListTitleTextStyle', 'SkydownBodyCaptionTextStyle'],
]) {
  const feedback = read(path);
  assert(feedback.includes(titleRole) && feedback.includes(captionRole));
  assert(feedback.includes('confirmationPolicy') && feedback.includes('allowsAnimation'));
}
console.log('Cart visual continuity: world opening, one quiet status line, adaptive variant lines, bounded quantity controls and readable post-add feedback. Source evidence only.');
