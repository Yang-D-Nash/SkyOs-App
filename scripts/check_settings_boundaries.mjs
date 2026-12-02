import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { resolve } from 'node:path';

const root = fileURLToPath(new URL('../', import.meta.url));
const components = new Map([
  ['SettingsManagedAccountControls.swift', 130],
  ['SettingsManagedReloadAction.swift', 70],
  ['SettingsOwnerControlNote.swift', 40],
  ['SettingsQuotaPlanSelection.swift', 80],
  ['SettingsAdminCapabilities.swift', 60],
  ['SettingsPresentationRoute.swift', 80],
  ['SettingsAdminRoleGuideCard.swift', 60],
  ['SettingsNotificationCard.swift', 100],
  ['SettingsAdminAccountHeader.swift', 80],
  ['NativeAISubscriptionStatusCard.swift', 210],
  ['StoreProductConfigurationPanel.swift', 100],
  ['PaymentProviderSettingsCard.swift', 130],
  ['StripeBackendSecretsCard.swift', 120],
  ['BankTransferSettingsCard.swift', 130],
  ['SettingsArtistPageCard.swift', 220],
  ['SettingsArtistDeleteAction.swift', 100],
  ['SettingsArtistPageCreateCard.swift', 80],
  ['SettingsInputFields.swift', 180],
  ['SettingsProfileEditorCard.swift', 120],
  ['SettingsHeroCard.swift', 110],
  ['OwnerCommandCenterCard.swift', 230],
  ['SettingsSurfaceComponents.swift', 210],
  ['SettingsStatusComponents.swift', 190],
  ['SettingsAdminWorkspaceNavigation.swift', 300],
]);
const errors = [];
for (const [file, budget] of [
  ['Skydown App/Models/Settings/ArtistPageEditorDraft.swift', 100],
  ['androidApp/src/main/java/com/nash/skyos/ui/model/ArtistPageEditorDraft.kt', 80],
  ['Skydown App/Models/Settings/ArtistPageDeletionState.swift', 60],
  ['androidApp/src/main/java/com/nash/skyos/ui/model/ArtistPageDeletionState.kt', 60],
  ['Skydown App/ViewModels/Settings/ArtistPageEditorCommand.swift', 60],
]) {
  const source = readFileSync(resolve(root, file), 'utf8');
  if (source.split('\n').length > budget || /import .*firebase|import SwiftUI|import androidx|URLSession/.test(source)) {
    errors.push(`${file}: editor draft policy must stay bounded and SDK/UI independent`);
  }
}
const nativeArtistEdit = readFileSync(resolve(root, 'Skydown App/Views/Settings/SettingsArtistPageCard.swift'), 'utf8');
const androidArtistEdit = readFileSync(resolve(root, 'androidApp/src/main/java/com/nash/skyos/ui/screen/SettingsArtistEditors.kt'), 'utf8');
const nativeDelete = readFileSync(resolve(root, 'Skydown App/Views/Settings/SettingsArtistDeleteAction.swift'), 'utf8');
const androidDelete = readFileSync(resolve(root, 'androidApp/src/main/java/com/nash/skyos/ui/screen/SettingsArtistDeleteAction.kt'), 'utf8');
if (!nativeArtistEdit.includes('deletion.allowsEditing') || !androidArtistEdit.includes('deletion.value.allowsEditing') ||
    !nativeDelete.includes('.confirmationDialog(') || !androidDelete.includes('AlertDialog(') ||
    !nativeDelete.includes('await remove(confirmedTarget.page)') || !androidDelete.includes('remove(confirmedTarget.second)') ||
    !nativeDelete.includes('ArtistPageDeletionState.receiptMatches(') || !androidDelete.includes('ArtistPageDeletionState.receiptMatches(')) {
  errors.push('Artist deletion must be named/confirmed, mutually exclusive with saving and scoped to the observed target version');
}
if (!nativeArtistEdit.includes('async -> Bool') || !nativeArtistEdit.includes('draft.beginSave()') ||
    !nativeArtistEdit.includes('let save = onSave') || !nativeArtistEdit.includes('await save(payload)') || !nativeArtistEdit.includes('draft.refresh(') ||
    !androidArtistEdit.includes('suspend (ArtistPageUi) -> Boolean') || !androidArtistEdit.includes('draft.startingSave()') ||
    !androidArtistEdit.includes('val succeeded = save(updatedPage)') || !androidArtistEdit.includes('rememberArtistEditorDraft(')) {
  errors.push('Artist metadata editing must reserve one awaited save and retain dirty draft fields on refresh');
}
if (nativeArtistEdit.includes('.task(id: draft.pending)') || nativeArtistEdit.includes('.onDisappear { draft.cancel() }')) {
  errors.push('Artist editor must not replay/cancel a submitted save merely on viewport disappearance');
}
for (const file of [
  'Skydown App/Models/Settings/ArtistCreationAttempt.swift',
  'androidApp/src/main/java/com/nash/skyos/ui/model/ArtistCreationAttempt.kt',
]) {
  const source = readFileSync(resolve(root, file), 'utf8');
  if (source.split('\n').length > 40 || /import .*firebase|import SwiftUI|import androidx|URLSession/.test(source)) {
    errors.push(`${file}: creation policy must remain bounded and SDK/UI independent`);
  }
}
const artistCreate = readFileSync(resolve(root, 'androidApp/src/main/java/com/nash/skyos/ui/screen/SettingsArtistCreateCard.kt'), 'utf8');
const nativeArtistCreate = readFileSync(resolve(root, 'Skydown App/Views/Settings/SettingsArtistPageCreateCard.swift'), 'utf8');
if (!artistCreate.includes('suspend (ArtistPageUi) -> Boolean') || !artistCreate.includes('shouldClear(') ||
    !nativeArtistCreate.includes('async -> Bool') || !nativeArtistCreate.includes('shouldClear(')) {
  errors.push('Artist creation: await confirmed result before clearing an unchanged draft');
}
const fieldWrappers = readFileSync(resolve(root, 'Skydown App/Views/Settings/SettingsInputFields.swift'), 'utf8');
if (/\b(TextField|SecureField|TextEditor)\s*\(/.test(fieldWrappers)) {
  errors.push('SettingsInputFields: delegate actual controls to shared input components');
}
for (const [file, budget] of components) {
  const source = readFileSync(resolve(root, 'Skydown App/Views/Settings', file), 'utf8');
  if (source.split('\n').length > budget) errors.push(`${file}: exceeds focused UI budget ${budget}`);
  // Require member access followed by a call/member chain: prose such as
  // "not stored in Firestore. Live or test keys..." is not infrastructure code.
  if (/^import Firebase\w*/m.test(source) || /\b(Firestore|Functions|URLSession)\s*\.\s*[A-Za-z_]\w*\s*(?:\(|\.)/.test(source)) {
    errors.push(`${file}: infrastructure belongs outside presentation components`);
  }
  if (/\b(invokeCallable|addSnapshotListener)\s*\(/.test(source) || /\b\w+Store\.shared\b/.test(source)) {
    errors.push(`${file}: use explicit values, bindings and action callbacks`);
  }
}
// Ratchet only: this legacy root still contains orchestration to migrate.
const settings = readFileSync(resolve(root, 'Skydown App/Views/Settings/SettingsView.swift'), 'utf8');
if (/^import FirebaseFunctions\b/m.test(settings) || /\b(invokeCallable|Functions\.functions)\b/.test(settings)) {
  errors.push('SettingsView: callable transport must stay in an injected adapter');
}
for (const [path, budget] of [
  ['Skydown App/Models/Settings/ManusKeyValidating.swift', 80],
  ['Skydown App/Models/Settings/NotificationPermissionState.swift', 40],
  ['Skydown App/ViewModels/Settings/ManusKeyValidationStore.swift', 130],
]) {
  const source = readFileSync(resolve(root, path), 'utf8');
  if (source.split('\n').length > budget || /^import (Firebase\w*|SwiftUI|UIKit)\b/m.test(source)) {
    errors.push(`${path}: keep contract/state focused and SDK/UI independent`);
  }
}
for (const file of ['SkydownChoiceTokens.swift', 'SkydownChoiceCard.swift', 'SkydownStatusTokens.swift', 'SkydownStatusCard.swift', 'SkydownStatusBadge.swift', 'SkydownFieldTokens.swift', 'SkydownFieldSurface.swift', 'SkydownFieldAccessories.swift', 'SkydownTextInput.swift', 'SkydownSecureInput.swift', 'SkydownTextEditor.swift', 'SkydownDisclosureTokens.swift', 'SkydownDisclosureSection.swift', 'SkydownPanelTokens.swift', 'SkydownPanelSurface.swift', 'SkydownSectionCard.swift', 'SkydownToggleTokens.swift', 'SkydownToggleRow.swift', 'SkydownPremiumToggleStyle.swift', 'SkydownActionGroup.swift']) {
  const source = readFileSync(resolve(root, 'Skydown App/Utilities/Design', file), 'utf8');
  if (source.split('\n').length > 120 || /^import Firebase\w*/m.test(source) || /\b(invokeCallable|addSnapshotListener)\s*\(/.test(source)) {
    errors.push(`${file}: keep reusable design components focused and free of infrastructure`);
  }
  if (/\bSettings\w+\b/.test(source)) errors.push(`${file}: shared design must not depend on Settings components`);
}
const validator = readFileSync(resolve(root, 'Skydown App/Services/App/FirebaseManusKeyValidator.swift'), 'utf8');
const notifications = readFileSync(resolve(root, 'Skydown App/Services/App/NotificationPermissionStore.swift'), 'utf8');
if (notifications.split('\n').length > 120 || /^import (SwiftUI|Firebase\w*)\b/m.test(notifications)) {
  errors.push('NotificationPermissionStore: keep device permission adapter focused and independent of Firebase/UI');
}
if (/notificationsToggleBinding/.test(settings)) {
  errors.push('SettingsView: do not model iOS authorization as a local on/off preference');
}
if (validator.split('\n').length > 80 || /^import (SwiftUI|UIKit)\b/m.test(validator)) {
  errors.push('FirebaseManusKeyValidator: keep transport focused and UI independent');
}
if (settings.split('\n').length > 5570) errors.push('SettingsView: legacy root must not grow beyond 5570 lines');
const roleGuide = readFileSync(resolve(root, 'androidApp/src/main/java/com/nash/skyos/ui/screen/SettingsRoleGuide.kt'), 'utf8');
const androidSettings = readFileSync(resolve(root, 'androidApp/src/main/java/com/nash/skyos/ui/screen/SettingsScreen.kt'), 'utf8');
if (androidSettings.split('\n').length > 5880) errors.push('SettingsScreen: legacy root must not grow beyond 5880 lines');
for (const [file, budget] of [
  ['SettingsPaymentProviderCard.kt', 170],
  ['SettingsStripeSecretsCard.kt', 160],
  ['SettingsBankTransferCard.kt', 170],
  ['SettingsBadge.kt', 110],
  ['SettingsToggleRow.kt', 90],
  ['SettingsAdminCapabilities.kt', 70],
  ['SettingsManagedAccountControls.kt', 130],
  ['SettingsManagedReloadAction.kt', 70],
  ['SettingsOwnerCommandCenter.kt', 230],
  ['SettingsAppearanceChoice.kt', 120],
  ['SettingsAdminNavigation.kt', 220],
  ['SettingsArtistEditors.kt', 280],
  ['SettingsArtistCreateCard.kt', 120],
  ['SettingsArtistEditorDraftState.kt', 80],
  ['SettingsArtistDeleteAction.kt', 110],
]) {
  const source = readFileSync(resolve(root, 'androidApp/src/main/java/com/nash/skyos/ui/screen', file), 'utf8');
  if (source.split('\n').length > budget || /import .*firebase|ViewModel|addSnapshotListener|invokeCallable|println\s*\(|Log\./.test(source)) {
    errors.push(`${file}: focused payment/settings presentation only; no transport or logging`);
  }
}
const selections = readFileSync(resolve(root, 'androidApp/src/main/java/com/nash/skyos/ui/screen/SettingsSelectionSurfaces.kt'), 'utf8');
if (selections.split('\n').length > 140 || /import .*firebase|ViewModel|addSnapshotListener|remember\s*\{/.test(selections)) {
  errors.push('SettingsSelectionSurfaces: bounded stateless presentation only');
}
const inputWrappers = readFileSync(resolve(root, 'androidApp/src/main/java/com/nash/skyos/ui/screen/SettingsInputFields.kt'), 'utf8');
if (/fun (SettingsPremiumTextField|PremiumSettingsTextField)\s*\(/.test(androidSettings)) {
  errors.push('SettingsScreen: input wrappers must stay in their focused module');
}
if (!inputWrappers.includes('SkydownPremiumTextField(') || !inputWrappers.includes('focusManager.clearFocus(force = true)')) {
  errors.push('SettingsInputFields: preserve shared controls and explicit IME focus dismissal');
}
if (inputWrappers.split('\n').length > 120 || /import .*firebase|ViewModel|addSnapshotListener/.test(inputWrappers)) {
  errors.push('SettingsInputFields: bounded input presentation without infrastructure or feature state');
}
if (roleGuide.split('\n').length > 80 || /import .*firebase|\bUserRole\b|ViewModel|addSnapshotListener/.test(roleGuide)) {
  errors.push('SettingsRoleGuide: bounded value-only presentation, no SDK, roles policy or ViewModel');
}
if (errors.length) {
  process.stderr.write(`${errors.join('\n')}\n`);
  process.exitCode = 1;
} else {
  process.stdout.write('Settings component boundaries OK (static only; legacy root migration remains open).\n');
}
