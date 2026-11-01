// Source inspection only; no accounts, sends, permissions, screenshots or device tests.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = file => readFileSync(new URL(`../${file}`, import.meta.url), 'utf8');
const ios = 'Skydown App/Views/';
const android = 'androidApp/src/main/java/com/nash/skyos/ui/';
for (const file of [ios + 'Profile/ProfileHeaderActions.swift', android + 'component/ProfileHeaderActions.kt',
  ios + 'Chat/DirectChatInboxHeader.swift', android + 'component/DirectChatInboxHeader.kt',
  ios + 'Chat/DirectChatSupportLinks.swift', android + 'component/DirectChatSupportLinks.kt',
  android + 'component/SettingsHeroCard.kt']) {
  const source = read(file);
  assert(source.split('\n').length <= 110, `Keep account UI responsibilities focused: ${file}`);
  assert(!/^import (Firebase|com\.google\.firebase)/m.test(source) &&
    !/URLSession|httpsCallable|addSnapshotListener|repeatForever|infiniteRepeatable/.test(source),
  `Account presentation must not add IO or perpetual animation: ${file}`);
}
const profile = read(ios + 'Profile/ProfileView.swift');
const androidProfile = read(android + 'screen/ProfileScreen.kt');
const navigation = read(ios + 'Settings/SettingsRootNavigation.swift');
const androidNavigation = read(android + 'component/SettingsAreaNavigation.kt');
assert(navigation.includes('isSignedIn && isOwner') && androidNavigation.includes('signedIn && owner') &&
  navigation.includes('switch visibleSelection') && androidNavigation.includes('when (visibleSelection)'),
  'Visible navigation and explanation must fall back together when an account/role disappears');
assert(read(ios + 'Settings/SettingsHeroCard.swift').includes('if isLoggedIn && isOwner') &&
  read(android + 'component/SettingsHeroCard.kt').includes('if (isLoggedIn && isOwner)'),
  'Guest account header must not show a stale owner badge');
const avatar = read(ios + 'Profile/ProfileHeaderActions.swift');
const androidAvatar = read(android + 'component/ProfileHeaderActions.kt');
assert(avatar.includes('.confirmationDialog(') && androidAvatar.includes('AlertDialog(') &&
  avatar.includes('pending == removalContext') && androidAvatar.includes('pending == removalContext'),
  'Profile photo removal needs a context-bound explicit confirmation');
assert(avatar.includes('if let pending = pendingRemoval {') && !avatar.includes('let pending = pendingRemoval\n'),
  'Confirmation payload must be captured before automatic dialog dismissal can clear presentation state');
assert(profile.includes('context == avatarRemovalContext') && androidProfile.includes('context == expected') &&
  androidProfile.includes('viewModel.uiState.value'),
  'Confirmed snapshot must be checked against current feature state, not only captured UI props');
assert(profile.includes('ProfileHeaderActions(') && androidProfile.includes('ProfileHeaderActions('), 'Use the explicit profile action family');
assert(avatar.includes('if hasRemovableAvatar') && androidAvatar.includes('hasAvatar && onRemoveAvatar != null') &&
  avatar.includes('appearance: .quiet') && androidAvatar.includes('appearance = SkydownPanelAppearance.Quiet'),
  'Profile action surfaces match their working role and do not offer removal of an absent photo');
assert(!androidProfile.includes('ProfileHeroFab('), 'Do not leave the old floating toolbar over identity data');
for (const file of [ios + 'Profile/ProfileHeaderActions.swift', android + 'component/ProfileHeaderActions.kt']) {
  const source = read(file);
  assert(source.includes('canUpload') && source.includes('canEdit'), `Keep action availability inputs: ${file}`);
  assert(file.endsWith('.kt') ? source.includes('filled = false') : source.includes('role: .muted'),
    `Keep secondary actions distinct from primary edit: ${file}`);
}
assert(read(ios + 'Profile/ProfileIdentityComponents.swift').includes('Color.black.opacity(0.64)'), 'Protect profile metadata on bright photos');
assert(androidProfile.includes('Color.Black.copy(alpha = 0.64f)'), 'Protect Android metadata on bright photos');
assert(read(ios + 'Settings/SettingsHeroCard.swift').includes('SkydownWorldSectionHeader(') &&
  read(android + 'component/SettingsHeroCard.kt').includes('SkydownWorldSectionHeader('), 'Settings headers must reuse the integrated world family');
const swiftChat = read(ios + 'Chat/DirectChatView.swift');
const androidChat = read(android + 'screen/DirectChatScreen.kt');
assert(swiftChat.includes('compact: true') && androidChat.includes('compact = true'),
  'Inbox keeps a compact entry while connecting and does not expand a marketing intro after loading');
assert(swiftChat.includes('DirectChatConnectionStatus(') && androidChat.includes('DirectChatConnectionStatus(') &&
  !swiftChat.includes('ProgressView("Chatprofil wird geprüft'),
  'Connection uses the inline status without the duplicate iOS loading overlay');
for (const source of [swiftChat, androidChat]) {
  assert(source.includes('DirectChatSupportLinks'), 'Keep support destinations discoverable in a bounded disclosure');
}
for (const file of [ios + 'Chat/DirectChatComposer.swift', android + 'component/DirectChatComposer.kt']) {
  const source = read(file);
  assert(source.includes('sheetHeroRadius') && source.includes('2000') && source.includes('sending'),
    `Keep composer geometry, length limit and actual-send signal: ${file}`);
}
console.log('Account source contracts: profile action placement/availability, photo text plates, shared settings stages and compact inbox/support preserved. Not runtime, security or visual parity acceptance.');
