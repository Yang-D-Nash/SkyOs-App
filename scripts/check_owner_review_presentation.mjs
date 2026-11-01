// Presentation-source checks only; no financial data, authorization or server behavior is executed.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = path => readFileSync(new URL(`../${path}`, import.meta.url), 'utf8');
const swift = read('Skydown App/Views/Shop/SubscriptionReviewAdminView.swift');
const android = read('androidApp/src/main/java/com/nash/skyos/ui/screen/SubscriptionReviewAdminDialog.kt');
assert(swift.includes('SkydownEditorChoiceField(label: copy("filter.title"') &&
  android.includes('label = stringResource(R.string.billing_review_filter_title)'), 'Use the shared named filter');
assert(android.includes('SkydownPremiumTextField(search') && !android.includes('OutlinedTextField('),
  'Loaded-reference search uses the shared working surface');
assert((swift.match(/SkydownStatePanel\(/g) ?? []).length >= 4 &&
  (android.match(/SkydownPremiumStatePanel\(/g) ?? []).length >= 2,
  'Both owner queues need real loading/failure presentation');
assert(swift.includes('isLoading: reader.loading') && android.includes('isLoading = loading'),
  'Reload actions show their existing request state');
assert(swift.includes('getDocuments(source: .server)') && android.includes('get(Source.SERVER)') &&
  swift.includes('ownerRevision == OwnerSessionContext.revision') && android.includes('AppSessionStore.isCurrent(lease)'),
  'Presentation changes must not replace current server/owner guards');
assert(!/\.set\(|\.update\(|httpsCallable|invokeCallable|addDocument\(/.test(swift + android),
  'The review screens stay read-only');
const price = read('androidApp/src/main/java/com/nash/skyos/ui/screen/MerchPriceEditorDialog.kt');
assert(price.includes('val saving = state.busy && state.window != null') && price.includes('isLoading = saving'),
  'Price save feedback distinguishes the existing save phase from initial loading');
console.log('Owner review presentation: named filters, readable request state and preserved read-only guards. Not flow/security acceptance.');
