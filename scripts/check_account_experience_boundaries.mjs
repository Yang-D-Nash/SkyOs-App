// Source inspection only; no accounts, sends, permissions, screenshots or device tests.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = file => readFileSync(new URL(`../${file}`, import.meta.url), 'utf8');
const ios = 'Skydown App/Views/';
const android = 'androidApp/src/main/java/com/nash/skyos/ui/';
const nativeLabel = (locale, key) => read(`Skydown App/${locale}.lproj/Localizable.strings`)
  .split('\n').find(line => line.startsWith(`"${key}" = `))?.match(/= "(.*)";/)?.[1];
const androidLabel = (locale, key) => read(`androidApp/src/main/res/${locale === 'en' ? 'values' : 'values-' + locale}/strings.xml`)
  .match(new RegExp(`<string name="${key}">([^<]*)</string>`))?.[1];
for (const locale of ['de', 'en']) {
  for (const area of ['personal', 'studio', 'command']) {
    assert(nativeLabel(locale, `settings.root.${area}`) === androidLabel(locale, `settings_root_${area}`),
      `Settings task labels must agree across platforms: ${locale}/${area}`);
  }
  for (const phase of ['intent', 'execution', 'resolution']) {
    assert(nativeLabel(locale, `agent.phase.${phase}`) === androidLabel(locale, `agent_phase_${phase}`),
      `Agent stage labels must agree across platforms: ${locale}/${phase}`);
  }
  assert(nativeLabel(locale, 'profile.ai_status.provider_linked') === androidLabel(locale, 'profile_ai_status_provider_linked'),
    `Unconfirmed provider linkage has neutral paired copy: ${locale}`);
}
const agent = read(android + 'screen/AgentScreen.kt');
assert(agent.includes('when (stageResource)') && agent.includes('val stage = stringResource(stageResource)') &&
  !agent.includes('"Intent" ->') && !agent.includes('Memory Layer · 30 Tage pro Konto.'),
  'Agent presentation uses localized semantic stages, not translated color selectors or unverified retention claims');
const profileStatus = read(android + 'screen/ProfileScreen.kt').split('val aiStatus = when {')[1]?.split('ProfileHistoryRow(')[0];
assert(profileStatus?.includes('profile_ai_status_provider_linked') && !profileStatus.includes('profile_ai_status_premium'),
  'An Android provider identifier alone must not assert an active paid subscription');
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
// Premium-Audit 04.12.: profile actions sit without a panel (no box around two buttons).
assert(avatar.includes('if hasRemovableAvatar') && androidAvatar.includes('hasAvatar && onRemoveAvatar != null') &&
  !avatar.includes('skydownPanelSurface') && !androidAvatar.includes('skydownPanelSurface'),
  'Profile actions stay borderless and do not offer removal of an absent photo');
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
assert(!swiftChat.includes('DirectChatInboxHeader(') && !androidChat.includes('DirectChatInboxHeader(') &&
  swiftChat.indexOf('chatSection("Gespräche"') < swiftChat.indexOf('chatSection("Anfragen"') &&
  androidChat.indexOf('"Gespräche" to filtered.filter') < androidChat.indexOf('"Anfragen" to filtered.filter'),
  'Inbox starts with actual conversations rather than an additional marketing header');
assert(swiftChat.includes('DirectChatConnectionStatus(') && androidChat.includes('DirectChatConnectionStatus(') &&
  !swiftChat.includes('ProgressView("Chatprofil wird geprüft'),
  'Connection uses the inline status without the duplicate iOS loading overlay');
for (const [source, file] of [[swiftChat, ios + 'Chat/DirectChatInfoSheet.swift'],
  [androidChat, android + 'component/DirectChatInfoSheet.kt']]) {
  const info = read(file);
  assert(source.includes('DirectChatInfoSheet(') && info.includes('DirectChatSupportLinks(') &&
    info.includes('nicht Ende-zu-Ende-verschlüsselt'),
    'Keep support/account/privacy destinations available in the explicit messenger info surface');
}
for (const file of [ios + 'Chat/DirectChatComposer.swift', android + 'component/DirectChatComposer.kt']) {
  const source = read(file);
  assert(source.includes('DirectChatComposerTokens.capsuleRadius') && /maxUnits\s*=\s*2000/.test(source) && /!busy && !sending/.test(source),
    `Keep composer geometry, length limit and actual-send signal: ${file}`);
}
const swiftComposer = read(ios + 'Chat/DirectChatComposer.swift');
const composeComposer = read(android + 'component/DirectChatComposer.kt');
const swiftDelivery = read(ios + 'Chat/DirectChatDeliveryNotice.swift');
const composeDelivery = read(android + 'component/DirectChatDeliveryNotice.kt');
assert.match(swiftComposer, /if let unconfirmedText, !sending \{\s*DirectChatDeliveryNotice\(text: unconfirmedText, busy: busy, onRetry: onRetry\)/);
assert.match(composeComposer, /if \(unconfirmedText != null && !sending\) \{\s*DirectChatDeliveryNotice\(text = unconfirmedText, busy = busy, onRetry = onRetry\)/);
assert(swiftDelivery.includes('action: onRetry') && swiftDelivery.includes('.disabled(busy)') &&
  composeDelivery.includes('onClick = onRetry, enabled = !busy') && composeDelivery.includes('LiveRegionMode.Polite'),
  'Extracted delivery feedback preserves the guarded retry and accessibility announcement');
console.log('Account source contracts: profile action placement/availability, photo text plates, shared settings stages and compact inbox/support preserved. Not runtime, security or visual parity acceptance.');
