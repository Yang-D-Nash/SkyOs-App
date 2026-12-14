// Targeted native source contracts. Not an account, price, purchase, upload or SDK test.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/';
for (const path of [ios + 'Models/Settings/ManagedAccountEditorInput.swift', android + 'ui/model/ManagedAccountEditorInput.kt',
  ios + 'Models/Merchandise/CatalogEditorAttempt.swift', android + 'ui/model/CatalogEditorAttempt.kt']) {
  const source = read(path);
  assert(source.trimEnd().split('\n').length <= 100);
  assert(!/SwiftUI|UIKit|Firebase|androidx\.|httpsCallable|URLSession/.test(source));
}
for (const path of [ios + 'Views/Settings/SettingsManagedAccountControls.swift', android + 'ui/screen/SettingsManagedAccountControls.kt']) {
  const source = read(path);
  assert(source.trimEnd().split('\n').length <= 130);
  assert(source.includes('ManagedAccountEditorInput.issue(') && /settings[._]managed_account_controls[._]saved_profile_state/.test(source) && /settings[._]managed_account_controls[._]your_draft/.test(source));
  assert(!/import (Firebase|com\.google\.firebase)|httpsCallable|URLSession|repeatForever|infiniteRepeatable/.test(source));
}
const swift = read(ios + 'Views/Settings/SettingsView.swift');
const kotlin = read(android + 'ui/screen/SettingsScreen.kt');
assert(swift.includes('ManagedAccountEditorInput.valid(') && swift.includes('hasPendingChanges && hasValidLimits') && swift.includes('guard !isSaving, hasPendingChanges, hasValidLimits'));
assert(kotlin.includes('ManagedAccountEditorInput.valid(') && kotlin.includes('hasPendingChanges && validLimits') && kotlin.includes('val submitted = draftUser'));
assert(swift.includes('ManagedAccountEditorInput.plan(role: draftRole.rawValue') && kotlin.includes('ManagedAccountEditorInput.plan(resolvedRole.rawValue'));
assert(kotlin.includes('if (!roleInitialized)') && kotlin.includes('if (!planInitialized)'), 'Opening must not apply role/plan defaults over saved custom values');
const roleEffect = kotlin.slice(kotlin.indexOf('LaunchedEffect(resolvedRole)'));
const premiumEffect = roleEffect.slice(roleEffect.indexOf('UserRole.Subadmin ->'), roleEffect.indexOf('UserRole.User ->'));
for (const field of ['aiTextRequestsPerDay', 'aiVisualRequestsPerDay', 'aiAgentRequestsPerDay', 'aiHistoryRetentionDays'])
  assert(premiumEffect.includes(`UserQuotaPlan.Creator.${field}`), 'An explicit Premium role change must reset all suggested limits even when Creator was already selected');
assert(swift.includes('SettingsManagedAccountSummary(') && kotlin.includes('SettingsManagedAccountSummary('));
assert(swift.includes('hasValidLimits && hasCurrentRevision') && kotlin.includes('validLimits && currentRevision'));
assert(swift.includes('updatedUser.managedSettingsRevision = openingRevision') && kotlin.includes('managedSettingsRevision = openingRevision'));
assert(!kotlin.includes('rememberSaveable(user.id, user.aiTextRequestsPerDay)') && !kotlin.includes('rememberSaveable(user.id, user.role)'));
assert(swift.includes('isExpanded: $showsEditor') && kotlin.includes('showsEditor, { if (!isSaving)'), 'Folding must not own or clear draft fields');
assert(swift.includes('SettingsManagedReloadAction(') && swift.includes('private func adoptLoadedProfile()') && kotlin.includes('SettingsManagedReloadAction {'));
for (const path of [ios + 'Views/Settings/SettingsManagedReloadAction.swift', android + 'ui/screen/SettingsManagedReloadAction.kt']) {
  const source = read(path);
  assert(source.trimEnd().split('\n').length <= 70 && source.includes('onReload'));
  assert(!/Firebase|httpsCallable|URLSession|updateUser|setManagedUser/.test(source));
}
assert(read(ios + 'Views/Settings/SettingsQuotaPlanSelection.swift').includes('ManagedAccountEditorInput.planChoices('));
const category = read(android + 'ui/component/MerchCategoryMaintenance.kt');
assert(category.includes('CatalogImageDraftCheckpoint(') && category.includes('checkpoint.canApply(') && category.includes('editorToken == submittedToken'));
const appleCategory = read(ios + 'Views/Shop/MerchCategoryEditor.swift');
assert(appleCategory.includes('checkpoint.canApply(') && appleCategory.includes('ownerRevision == OwnerSessionContext.revision'));
assert(appleCategory.includes('0...100_000') && category.includes('0..100000'));
for (const path of [ios + 'Views/Shop/MerchProductEditor.swift', android + 'ui/screen/MerchPriceEditorDialog.kt']) assert(read(path).includes('Private Basiskosten (optional)'));
for (const path of [ios + 'Views/Settings/StoreProductConfigurationPanel.swift', android + 'ui/screen/StoreProductConfigurationPanel.kt']) {
  const subscription = read(path);
  assert(subscription.includes('Eingetragene Kennungen sind kein Nachweis') && !subscription.includes('Stripe ok') && !subscription.includes('iOS ok'));
}
console.log('Catalog/account world: shared strict limits, compatible plan retention, saved/draft separation, opening-bound image/save callbacks and honest subscription-reference status. Source evidence only.');
