// Static presentation inspection only. No controls, accounts, SDKs or saves are exercised.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = path => readFileSync(new URL(`../${path}`, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/ui/';
for (const file of [ios + 'Utilities/Design/SkydownWorkspaceHeader.swift',
  ios + 'Utilities/Design/SkydownEditorChoiceField.swift',
  android + 'component/SkydownWorkspaceHeader.kt', android + 'component/SkydownEditorChoiceField.kt']) {
  const code = read(file);
  assert(code.split('\n').length <= 110, `Keep editor UI leaves bounded: ${file}`);
  assert(!/import (Firebase|com\.google\.firebase)|URLSession|httpsCallable|addSnapshotListener|repeatForever|infiniteRepeatable/.test(code),
    `No IO or perpetual decoration in shared editor UI: ${file}`);
  assert(!/lineLimit\(|maxLines\s*=/.test(code), `Editor context/value must wrap: ${file}`);
}
for (const [apple, google] of [
  ['Shop/MerchCatalogAdminView.swift', 'screen/MerchCatalogMaintenanceDialog.kt'],
  ['Shop/MerchCategoryEditor.swift', 'component/MerchCategoryMaintenance.kt'],
  ['Shop/MerchProductEditor.swift', 'screen/MerchPriceEditorDialog.kt'],
  ['Shop/FulfillmentPresentationCards.swift', 'component/FulfillmentPresentationCards.kt'],
  ['Chat/ChatModerationView.swift', 'screen/ChatAdministrationScreen.kt'],
  ['Shop/SubscriptionReviewAdminView.swift', 'screen/SubscriptionReviewAdminDialog.kt'],
]) {
  assert(read(ios + 'Views/' + apple).includes('SkydownWorkspaceHeader(') &&
    read(android + google).includes('SkydownWorkspaceHeader('), `Use the paired editor family: ${apple}/${google}`);
}
const managedAccountHeader = read(android + 'screen/SettingsAdminAccountHeader.kt');
assert(managedAccountHeader.includes('role = SkydownWorldHeaderRole.Workspace') &&
  managedAccountHeader.includes('isSaving') && managedAccountHeader.includes('hasPendingChanges') && managedAccountHeader.includes('hasSaved') &&
  !/com\.google\.firebase|httpsCallable|addSnapshotListener|viewModel\(/.test(managedAccountHeader) &&
  read(android + 'screen/SettingsScreen.kt').includes('SettingsAdminAccountHeader('),
  'Managed-account context is a value-only leaf; account writes and status ownership remain outside it');
const appleChoice = read(ios + 'Utilities/Design/SkydownEditorChoiceField.swift');
const googleChoice = read(android + 'component/SkydownEditorChoiceField.kt');
assert(appleChoice.includes('.frame(minHeight: 48)') && googleChoice.includes('.heightIn(min = 48.dp)'), 'Selection labels need generous native targets');
assert(appleChoice.includes('.frame(width: 20, height: 20)') && googleChoice.includes('Modifier.size(20.dp)') &&
  googleChoice.includes('PaddingValues(horizontal = 12.dp, vertical = 8.dp)'), 'Keep paired selection geometry explicit');
assert(appleChoice.includes('?.title ?? selection') && googleChoice.includes('?.second ?: value'), 'Unknown selection must stay visible, not silently default');
assert(appleChoice.includes('.accessibilityValue(currentTitle)') && googleChoice.includes('selected = id == value'), 'Selections need native accessibility state');
assert(googleChoice.includes('LaunchedEffect(value, enabled, choices, label) { open = false }') && googleChoice.includes('expanded = open && enabled'), 'Close transient menus when context/availability changes');
assert(googleChoice.includes('choices.none { it.first == value }') && googleChoice.includes('id != currentValue') &&
  googleChoice.includes('currentChoices.any { it.first == id }') && appleChoice.includes('next != selection'),
  'Preserve unknown choices without repeating or accepting removed options');
const appleVideo = read(ios + 'Views/Music/VideoCatalogEditor.swift');
const googleVideo = read(android + 'component/VideoCatalogEditor.kt');
assert(appleVideo.includes('appearance: .quiet') && googleVideo.includes('appearance = SkydownPanelAppearance.Quiet') &&
  googleVideo.includes('testTag("video.catalog.editor")'), 'Catalog metadata uses the paired quiet working surface');
assert(appleVideo.includes('videoTitles[song.songID]') && googleVideo.includes('it.title.ifBlank { it.catalogSongId }'),
  'Missing song names must not leave an unnamed choice');
assert((appleVideo.match(/SkydownEditorChoiceField\(/g) ?? []).length === 3 &&
  (googleVideo.match(/SkydownEditorChoiceField\(/g) ?? []).length === 3, 'Song, format and category need the shared selection family');
assert(googleVideo.includes('if (id.isBlank()) onChange(value.copy(songId = ""))'), 'Unlinking must preserve title/artist draft like iOS');
assert(appleVideo.includes('!linkedSongs.isEmpty || !metadata.songID.isEmpty') &&
  googleVideo.includes('songs.isNotEmpty() || value.songId.isNotBlank()'), 'Existing song reference must remain editable without fresh catalog choices');
console.log('Workspace source contracts: paired headers, bounded SDK-free leaves, wrapping 48pt/dp choices and visible preserved selections. Not functional or visual acceptance.');
