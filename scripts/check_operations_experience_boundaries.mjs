// Source contracts only. No server, store, account, notification or interaction is exercised.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = file => readFileSync(new URL(`../${file}`, import.meta.url), 'utf8');
const swift = 'Skydown App/Views/';
const android = 'androidApp/src/main/java/com/nash/skyos/ui/';
const nativeLead = read(swift + 'ProductionCalculator/ProductionLeadCaptureSheet.swift');
const androidLead = read(android + 'screen/ProductionCalculatorSheet.kt');
assert(nativeLead.includes('SkydownWorkspaceHeader(section: "STUDIO / PROJEKT"') &&
  androidLead.includes('SkydownWorkspaceHeader(') && androidLead.includes('section = "STUDIO / PROJEKT"') &&
  nativeLead.includes('ProductionContactHint(') && androidLead.includes('ProductionContactHint('),
  'Studio request has compact workspace context and explains input readiness on both platforms');
assert(nativeLead.includes('.scrollDismissesKeyboard(.interactively)') && nativeLead.includes('.skydownKeyboardDismissToolbar()') &&
  androidLead.includes('.imePadding()') && androidLead.includes('onSubmit = { endEditing(); viewModel.submitConsultation() }'),
  'Studio form preserves keyboard clearance and explicit submission');
assert(read('Skydown App/Models/ProductionCalculator/ProductionCalculatorModels.swift').includes('ProductionContactReadiness.isEmailValid(email)') &&
  read(android + 'viewmodel/ProductionCalculatorViewModel.kt').includes('ProductionContactReadiness.isEmailValid(state.contactEmail)') &&
  androidLead.includes('contactReadiness == ProductionContactReadiness.Ready') &&
  nativeLead.includes('isEnabled: contactDraft.canSubmit && !isSubmitting'),
  'Contact guidance and the actual submit path share the same local address validation; no invented booking');
for (const file of ['Skydown App/Models/ProductionCalculator/ProductionContactReadiness.swift', android + 'model/ProductionContactReadiness.kt']) {
  assert(!/SwiftUI|androidx\.|Firebase|httpsCallable|URLSession/.test(read(file)), 'Contact readiness is SDK-free');
}
for (const file of [swift + 'Shop/FulfillmentPresentationCards.swift', android + 'component/FulfillmentPresentationCards.kt',
  swift + 'Settings/NotificationInboxHeader.swift', android + 'component/NotificationInboxHeader.kt', android + 'component/OrdersOverviewCard.kt']) {
  const code = read(file);
  assert(code.split('\n').length <= 100, `Keep operational presentation focused: ${file}`);
  assert(!/import (Firebase|com\.google\.firebase)|URLSession|httpsCallable|addSnapshotListener|repeatForever|infiniteRepeatable/.test(code),
    `Operational UI leaves must not add IO or perpetual motion: ${file}`);
}
const iosNotification = read(swift + 'Settings/AppNotificationCenterView.swift');
const androidNotification = read(android + 'screen/AppNotificationFeature.kt');
const shipping = read(swift + 'Shop/ManualMerchFulfillmentEditor.swift');
const shippingChoices = read(android + 'component/ManualFulfillmentPickers.kt');
const androidShipping = read(android + 'screen/ManualFulfillmentDialog.kt');
assert(shipping.includes('lifecycle.beginInitialLoad(hasSavedSnapshot: store.savedEditSnapshot != nil)') &&
  shipping.includes('if store.hasUnsavedChanges { confirmReload = true }'),
  'Retained fulfillment drafts never implicitly reload; explicit dirty reload remains confirmed');
assert(androidShipping.includes('rememberUpdatedState(editorContext)') && androidShipping.includes('rememberUpdatedState(model)') &&
  androidShipping.includes('remember(editorContext)') &&
  androidShipping.indexOf('confirmation = null\n                val latest') < androidShipping.indexOf('ManualFulfillmentEditorAction.consume(') &&
  androidShipping.includes('IconButton(onClick = { close() }, enabled = !state.busy)'),
  'Fulfillment confirmation consumes once against latest context, with a persistent close action');
assert((shipping.match(/SkydownEditorChoiceField\(/g) ?? []).length === 2 &&
  (shippingChoices.match(/SkydownEditorChoiceField\(/g) ?? []).length === 2 &&
  shipping.includes('store.statusChoices.map') && shippingChoices.includes('ManualFulfillmentPresentation.choices(saved'),
  'Fulfillment shares named selectors without replacing allowed-transition policy');
assert(read(swift + 'Shop/FulfillmentPresentationCards.swift').includes('appearance: .quiet') &&
  read(android + 'component/FulfillmentPresentationCards.kt').includes('appearance = SkydownPanelAppearance.Quiet'),
  'Customer preview uses a reading plane, not a new execution state');
assert(iosNotification.includes('SkydownEditorChoiceField(label: AppLocalized.text("notifications.ui.filter"') &&
  androidNotification.includes('SkydownEditorChoiceField(label = stringResource(R.string.notifications_ui_filter)'),
  'Notification history uses the shared named selection');
assert(iosNotification.includes('message: error, colorScheme: scheme, tone: .error') &&
  androidNotification.includes('body = message,') && androidNotification.includes('tone = SkydownFeedbackTone.Error'),
  'Inbox failures remain explicit errors, not chat-message notices');
assert(androidNotification.includes('role = Role.Switch') && androidNotification.includes('onCheckedChange = null') &&
  androidNotification.includes('state.loaded && !state.busy'), 'Category rows retain a single gated preference action');
assert(iosNotification.includes('compact: !store.items.isEmpty') && androidNotification.includes('compact = state.items.isNotEmpty()'),
  'Populated inboxes must keep their introduction compact');
assert(iosNotification.includes('if store.hasUnsavedPreferences') && iosNotification.includes('store.discardPreferences()') &&
  androidNotification.includes('if (state.hasUnsavedPreferences)') && androidNotification.includes('model::discardPreferences'), 'Keep explicit preference save/discard handling');
assert(iosNotification.includes('!store.loaded ? AppLocalized.text("notifications.inbox.delivery_unknown"') &&
  androidNotification.includes('if (!state.loaded) stringResource(R.string.notifications_inbox_delivery_unknown)'), 'Unknown delivery is not a denial or permission');
assert(read(swift + 'Settings/OwnerHubView.swift').includes('showsMetrics = false') &&
  read(android + 'screen/OwnerHubScreen.kt').includes('var expanded by rememberSaveable { mutableStateOf(false) }'), 'Keep unbound KPI space optional');
assert(read(swift + 'Shop/ManualMerchFulfillmentEditor.swift').includes('FulfillmentCustomerPreview(statusTitle: ManualFulfillmentPresentation.title(store.status), tracking: store.trackingNumber)') &&
  read(android + 'screen/ManualFulfillmentDialog.kt').includes('FulfillmentCustomerPreview(com.nash.skyos.data.ManualFulfillmentPresentation.title(state.draft.status), state.draft.tracking)'),
  'Customer preview receives status/tracking, not private costs or supplier data');
console.log('Operations UI source contracts: bounded SDK-free leaves, compact inbox, preference drafts, unknown delivery and explicit fulfillment preview. Not functional, security or visual acceptance.');
