// Targeted source evidence only; native/rules behavior has separate local tests.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = path => readFileSync(new URL(`../${path}`, import.meta.url), 'utf8');
const swift = 'Skydown App/', android = 'androidApp/src/main/java/com/nash/skyos/';
for (const path of [swift + 'Models/Settings/StoreProductConfiguration.swift', swift + 'Models/Settings/StoreProductConfigurationMutation.swift',
  swift + 'Models/Merchandise/CategoryReferenceSummary.swift', android + 'model/StoreProductConfiguration.kt',
  android + 'model/StoreProductConfigurationMutation.kt', android + 'model/catalog/CategoryReferenceSummary.kt']) {
  const s = read(path); assert(s.trimEnd().split('\n').length <= 100, path);
  assert(!/^import (Firebase|SwiftUI|com\.google\.firebase|androidx)/m.test(s), path);
}
for (const path of [swift + 'ViewModels/Settings/StoreProductConfigurationStore.swift', android + 'model/StoreProductEditor.kt']) {
  const s = read(path); assert(s.trimEnd().split('\n').length <= 110, path);
  assert(s.includes('generation') && s.includes('snapshot.token') && s.includes('loaded'));
  assert(s.includes('isCurrent') && s.includes('invalidated') && s.includes('submitted'));
  assert(!/^import (Firebase|com\.google\.firebase)/m.test(s));
}
for (const path of [swift + 'Views/Settings/StoreProductConfigurationPanel.swift', android + 'ui/screen/StoreProductConfigurationPanel.kt']) {
  const s = read(path); assert(s.trimEnd().split('\n').length <= 100);
  assert(/chat[._](?:chat_operations|administration)[._]reload_server_status/.test(s) && /(?:settings\.)?store_product_configuration_panel[._]replace_draft_with_server/.test(s));
  assert(!/^import (Firebase|com\.google\.firebase)/m.test(s));
}
const apple = read(swift + 'Services/Payments/StoreProductConfigurationService.swift');
const droid = read(android + 'data/StoreProductConfigurationRepository.kt');
assert(apple.includes('getDocument(source: .server)') && droid.includes('get(Source.SERVER)'));
for (const s of [apple, droid]) assert(s.includes('runTransaction') && s.includes('StoreProductConfigurationMutation.prepare(') && s.includes('hasPendingWrites'));
assert(!read(swift + 'Services/Payments/PaymentMethodSettingsStore.swift').split('private static func encode')[1].includes('"aiSubscriptions"'), 'Other payment saves must not overwrite subscription configuration');
assert(read(swift + 'Views/Settings/SettingsView.swift').includes('StoreProductConfigurationPanel(store:'));
assert(read(android + 'ui/screen/SettingsScreen.kt').includes('StoreProductConfigurationPanel(productState'));
for (const path of [swift + 'Views/Shop/MerchCategoryEditor.swift', android + 'ui/component/MerchCategoryMaintenance.kt']) {
  const s = read(path); assert(s.includes('CategoryReferenceSummary.needsHideConfirmation') && s.includes('.complete'));
}
assert(!read(swift + 'Services/Merchandise/MerchCatalogWriter.swift').includes('transaction.deleteDocument'));
assert(!read(swift + 'Services/Merchandise/MerchCatalogWriter.swift').includes('deleteCategory('));
assert(read(android + 'data/MerchCatalogMaintenanceRepository.kt').includes('it.getBoolean("isVisibleInApp") ?: true'));
assert(read(android + 'data/MerchCatalogMaintenanceRepository.kt').includes('CategoryReferenceSummary.matchesLoadedRevision(category.loadedRevision'));
assert(read(android + 'ui/viewmodel/MerchCatalogMaintenanceViewModel.kt').includes('!active() || catalogLoadInFlight'));
assert(read(android + 'ui/component/MerchCategoryMaintenance.kt').includes('value != currentDraft()'));
const rules = read('firestore.rules');
const categoryRules = rules.slice(rules.indexOf('match /merchCategories/'), rules.indexOf('match /merchandiseCosts/'));
assert(categoryRules.includes('allow delete: if false'));
assert(rules.includes('isOwner() && validCategoryReference()') && rules.includes('existsAfter(/databases/$(database)/documents/merchCategories/$(id))'));
console.log('Store/category parity: session-bound native editor, exact subscription CAS, retained unknown mappings, explicit soft hide and no category deletion. Source evidence only.');
