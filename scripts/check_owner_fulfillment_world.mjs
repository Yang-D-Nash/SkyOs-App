// Targeted source contracts, not native gesture, backend, authorization or delivery acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/ui/';
for (const p of [ios + 'Models/Order/FulfillmentJourneyPresentation.swift', android + 'model/FulfillmentJourneyPresentation.kt']) {
  const code = read(p);
  assert(code.trimEnd().split('\n').length <= 40);
  assert(!/SwiftUI|UIKit|Firebase|androidx\.|httpsCallable|URLSession|Repository/.test(code));
  assert(code.includes('unavailable') && code.includes('unknown') && code.includes('loaded'));
}
for (const p of [ios + 'Views/Shop/FulfillmentJourneyCard.swift', android + 'component/FulfillmentJourneyCard.kt']) {
  const code = read(p);
  assert(code.trimEnd().split('\n').length <= 100);
  assert(!/Firebase|httpsCallable|URLSession|repeatForever|infiniteRepeatable|onClick|Button\(/.test(code));
  assert(!/lineLimit|maxLines/.test(code));
  assert(code.includes('cue') && code.includes('guidance'));
}
const swift = read(ios + 'Views/Shop/ManualMerchFulfillmentEditor.swift');
const kotlin = read(android + 'screen/ManualFulfillmentDialog.kt');
for (const code of [swift, kotlin]) {
  const sections = ['FulfillmentContextCard(', 'FulfillmentJourneyCard(', 'Manuelle PODpartner-Abwicklung',
    '"Versand"', 'FulfillmentCustomerPreview(', '"Tatsächliche Lieferantenkosten"'].map(marker => code.indexOf(marker));
  assert(sections.every((offset, index) => offset >= 0 && (index === 0 || offset > sections[index - 1])),
    'Owner orientation and shipping precede customer preview and private costs');
  assert(/shop[._]manual_merch_fulfillment_editor[._]edit_private_costs_optional/.test(code));
  assert(!/FirebaseFirestore|httpsCallable|addSnapshotListener|repeatForever|infiniteRepeatable/.test(code));
}
assert(swift.includes('Zustellprotokoll anzeigen') &&
  read(android + 'component/ManualFulfillmentAuxiliarySections.kt').includes('Zustellprotokoll anzeigen'));
assert(swift.includes('store.feedbackKind == .success && store.hasUnsavedChanges') &&
  kotlin.includes('state.feedback == ManualFulfillmentFeedback.Success && state.dirty'));
assert(swift.includes('lifecycle.beginInitialLoad(hasSavedSnapshot: store.savedEditSnapshot != nil)') &&
  kotlin.includes('ManualFulfillmentEditorAction.consume(pending, currentContext, latest.busy, latest.invalidated)'));
for (const p of [ios + 'Views/Shop/FulfillmentPresentationCards.swift', android + 'component/FulfillmentPresentationCards.kt']) {
  assert(read(p).includes('SkydownCinemaHorizon('));
}
const swiftCard = read(ios + 'Views/Orders/OrdersOrderCard.swift');
const kotlinCard = read(android + 'component/OrdersOrderCard.kt');
assert(swiftCard.indexOf('orders.card.manage') < swiftCard.indexOf('orders.scene.details'));
assert(kotlinCard.indexOf('orders.card.manage') < kotlinCard.indexOf('orders_scene_details'));
assert(!/Firebase|httpsCallable/.test(kotlinCard));
console.log('Owner fulfillment: paired read-only orientation, saved/draft distinction, shipping before private costs, explicit feedback and scoped existing actions. Source checks only.');
