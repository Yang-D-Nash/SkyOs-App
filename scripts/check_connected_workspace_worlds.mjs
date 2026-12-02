// Source contracts only; no app/account/request execution or rendered parity claims.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = file => readFileSync(new URL(`../${file}`, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/ui/';
const appleHeader = read(ios + 'Utilities/Design/SkydownWorldSectionHeader.swift');
const googleHeader = read(android + 'component/SkydownWorldSectionHeader.kt');
for (const token of ['padding', 'spacing', 'eyebrowSpacing', 'lineWidth', 'lineHeight', 'titleShadow', 'titleOffset',
  'workspacePadding', 'workspaceSpacing', 'workspaceLineWidth', 'workspaceTitleSize']) {
  const apple = Number(appleHeader.match(new RegExp(`let ${token}: CGFloat = ([\\d.]+)`))?.[1]);
  const google = Number(googleHeader.match(new RegExp(`val ${token} = ([\\d.]+)f`))?.[1]);
  assert(Number.isFinite(apple) && apple === google, `Workspace header geometry mismatch: ${token}`);
}
assert(appleHeader.includes('role: SkydownWorldHeaderRole = .editorial') &&
  googleHeader.includes('role: SkydownWorldHeaderRole = SkydownWorldHeaderRole.Editorial') &&
  read(ios + 'Utilities/Design/SkydownWorkspaceHeader.swift').includes('role: .workspace') &&
  read(android + 'component/SkydownWorkspaceHeader.kt').includes('role = SkydownWorldHeaderRole.Workspace'),
  'Editorial scenes retain their default; editor consumers explicitly use the compact workspace role');
assert(appleHeader.includes('Footer.self != EmptyView.self') && googleHeader.includes('if (content != null)'),
  'An absent footer does not reserve an extra content/spacing slot');
assert(read(ios + 'Views/Settings/SettingsHeroCard.swift').includes('role: .workspace') &&
  read(android + 'component/SettingsHeroCard.kt').includes('role = SkydownWorldHeaderRole.Workspace') &&
  read(ios + 'Views/Settings/SettingsAdminAccountHeader.swift').includes('role: .workspace') &&
  read(android + 'screen/SettingsAdminAccountHeader.kt').includes('role = SkydownWorldHeaderRole.Workspace'),
  'Consumer account context and managed account headers share the compact task hierarchy');
for (const source of [appleHeader, googleHeader]) {
  assert(source.split('\n').length < 150, 'World heading must remain a focused UI leaf');
  assert(!/Firebase|httpsCallable|URLSession|addSnapshotListener|repeatForever|infiniteRepeatable|Timer\./.test(source),
    'Shared heading must not own IO or a persistent renderer');
  const orientation = source === appleHeader ? source.split('private var titleText: some View')[0] : source;
  assert(!/\bSurface\(|\.shadow\(|\.border\(|\.clipShape\(/.test(orientation),
    'Orientation must not restore an enclosing reading card');
  assert(!/lineLimit\(|maxLines\s*=/.test(source), 'Orientation text must wrap, not truncate');
}
const title = appleHeader.split('private var titleText: some View')[1];
assert(title.includes('Text(title)') && !/\.background\(|\.border\(|skydownPanelSurface/.test(title),
  'Title depth is a text finish, not another backdrop/card');
assert(appleHeader.includes('value: world') && googleHeader.includes('label = "worldHeaderLight"') &&
  appleHeader.includes('reduceMotion ? nil') && googleHeader.includes('if (reduceMotion) snap()'),
  'World accent motion stays finite and optional');
assert(appleHeader.includes('.isHeader') && googleHeader.includes('heading()'), 'Keep native heading semantics');
assert(appleHeader.includes('titleText.accessibilityIdentifier(titleAccessibilityIdentifier)'),
  'AI welcome title identifier belongs to the actual title, not the outer container');
for (const [apple, google] of [
  ['Views/Chat/DirectChatInboxHeader.swift', 'component/DirectChatInboxHeader.kt'],
  ['Views/Chat/SupportInboxHeader.swift', 'component/SupportInboxHeader.kt'],
  ['Views/Settings/NotificationInboxHeader.swift', 'component/NotificationInboxHeader.kt'],
  ['Views/Settings/SettingsHeroCard.swift', 'component/SettingsHeroCard.kt'],
  ['Views/Settings/OwnerHubView.swift', 'screen/OwnerHubScreen.kt'],
  ['Views/AI/PromptStageHeader.swift', 'component/PromptStageHeader.kt'],
  ['Utilities/Design/SkydownWorkspaceHeader.swift', 'component/SkydownWorkspaceHeader.kt'],
]) {
  // Support now intentionally uses the compact wrapper, whose workspace role and
  // WorldSectionHeader delegation are verified above, including when populated.
  const header = apple === 'Views/Chat/SupportInboxHeader.swift' ? 'SkydownWorkspaceHeader(' : 'SkydownWorldSectionHeader(';
  assert(read(ios + apple).includes(header) && read(android + google).includes(header),
    `Missing shared workspace orientation: ${apple}/${google}`);
}
for (const file of ['AIView.swift', 'AgentView.swift']) {
  assert(read(ios + 'Views/AI/' + file).includes('SkydownWorldSectionHeader('), `Missing Intelligence orientation: ${file}`);
}
for (const file of ['AiScreen.kt', 'AgentScreen.kt']) {
  assert(read(android + 'screen/' + file).includes('SkydownWorldSectionHeader('), `Missing Compose Intelligence orientation: ${file}`);
}
assert(read(ios + 'Views/Settings/AppNotificationCenterView.swift').includes('world: .connection') &&
  read(android + 'screen/AppNotificationFeature.kt').includes('SkydownAtmosphereWorld.Connection'),
  'Consumer notification inbox belongs in Connection, not the operator room');
for (const file of [ios + 'Views/Chat/DirectChatComposer.swift', android + 'component/DirectChatComposer.kt']) {
  const source = read(file);
  assert(source.includes('2000') && source.includes('sending') && source.includes('onSend'),
    'Presentation must preserve actual sending state, draft limit and explicit send action');
}
console.log('Workspace worlds: paired editorial/task tokens, explicit roles, optional footers, account/editor and existing feature wiring aligned. Not visual, chat, model or permission acceptance.');
