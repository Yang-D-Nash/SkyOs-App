// Presentation/source contracts only; no provider, persistence, gesture or payment acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/ui/';
const swiftHeader = read(ios + 'Views/Cart/SubView/CartRecoveryHeader.swift');
const kotlinHeader = read(android + 'component/CartRecoveryHeader.kt');
for (const header of [swiftHeader, kotlinHeader]) {
  assert(header.trimEnd().split('\n').length <= 60);
  assert(!/Firestore|Firebase|URLSession|Task\s*\{|LaunchedEffect|onClick|onAppear|onChange|repeatForever|infiniteRepeatable|lineLimit|maxLines/.test(header));
  assert(header.includes('SkydownActionTokens.indicatorSize') && header.includes('SkydownLottieAccent'));
  assert(header.includes('active: busy') || header.includes('active = busy'));
}
assert(swiftHeader.includes('AppTypography.sectionHeadline') && kotlinHeader.includes('SkydownSectionHeadlineTextStyle'));
const swift = read(ios + 'Views/Cart/SubView/CartCheckoutRecoveryCard.swift');
const kotlin = read(android + 'component/CartCheckoutRecoveryCard.kt');
assert(swift.includes('role: store.canRestore ? .muted : .primary') && kotlin.includes('filled = !canRestore'));
assert(swift.includes('role: !store.pending && !store.canRestore && !busy ? .primary : .muted') &&
  kotlin.includes('filled = !pending && !canRestore && !busy'));
assert(kotlin.includes('enabled = !busy, isLoading = working') &&
  read(android + 'screen/CartScreen.kt').includes('working = uiState.checkoutRecoveryBusy || uiState.isSubmitting'),
  'An authentication gate is not displayed as a running status request');
for (const [source, prefix] of [[swift, 'cart.resume.'], [kotlin, 'cart_resume_']]) {
  assert(source.includes('CartRecoveryHeader('));
  const actions = source === kotlin ? source.split('SkydownCard(appearance = SkydownPanelAppearance.Quiet')[1] : source;
  const orders = actions.indexOf(prefix + 'orders');
  assert(orders >= 0 && orders < actions.indexOf(prefix + 'close') && orders < actions.indexOf(prefix + 'discard'), 'Order viewing precedes optional cleanup');
  for (const id of ['cart.checkout.recovery', 'cart.checkout.resume', 'cart.checkout.orders', 'cart.checkout.recover']) assert(source.includes(id));
}
const swiftDirect = read(ios + 'Views/Cart/SubView/DirectOrderRecoveryCard.swift');
const kotlinDirect = read(android + 'component/DirectOrderRecoveryCard.kt');
for (const source of [swiftDirect, kotlinDirect]) assert(source.includes('CartRecoveryHeader(') && source.includes('cart.direct.recovery'));
assert(swiftDirect.includes('cart.directRecoveryBusy || !cart.directRecoveryCanResume') &&
  kotlinDirect.includes('enabled = canResume && !busy'));
const keys = ['cart.recovery.busy', 'cart.direct_recovery.title', 'cart.direct_recovery.hint',
  'cart.direct_recovery.resume', 'cart.direct_recovery.reload', 'cart.direct_recovery.confirm.title',
  'cart.direct_recovery.confirm.action', 'cart.direct_recovery.confirm.body'];
for (const [locale, folder] of [['de', 'values-de'], ['en', 'values']]) {
  const apple = read(ios + locale + '.lproj/Localizable.strings');
  const google = read('androidApp/src/main/res/' + folder + '/strings.xml');
  for (const key of keys) {
    const a = apple.match(new RegExp('"' + key.replaceAll('.', '\\.') + '" = "([^"\\n]+)";'))?.[1];
    const b = google.match(new RegExp('<string name="' + key.replaceAll('.', '_') + '">([^<]+)</string>'))?.[1];
    assert(a && a === b, `Recovery copy differs: ${locale}/${key}`);
  }
}
console.log('Recovery presentation: shared quiet header, honest busy copy, orders before cleanup and paired DE/EN original-intent confirmation. Source evidence only.');
