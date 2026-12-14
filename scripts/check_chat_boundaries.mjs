// Targeted source inspection only: no backend execution, database, network or test runner.
import {readFileSync, readdirSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import {resolve} from 'node:path';

const root = fileURLToPath(new URL('../', import.meta.url));
const read = path => readFileSync(resolve(root, path), 'utf8');
const violations = [];
const androidRoot = 'androidApp/src/main/java/com/nash/skyos';
for (const file of ['ui/component/DirectChatMessageActions.kt', 'model/chat/DirectChatTimelinePosition.kt', 'model/chat/DirectChatRecipient.kt', 'ui/component/DirectChatRequestDialog.kt', 'ui/component/DirectChatConversationState.kt', 'ui/component/DirectChatNotice.kt', 'ui/component/DirectChatMessageSearch.kt', 'ui/component/DirectChatDaySeparator.kt', 'ui/component/DirectChatComposer.kt', 'ui/component/DirectChatInboxRow.kt', 'model/chat/ChatAdministration.kt', 'ui/viewmodel/ChatAdministrationViewModel.kt',
  'ui/screen/ChatAdministrationScreen.kt', 'ui/screen/ChatOperationsScreen.kt',
  'model/chat/SupportChat.kt', 'ui/viewmodel/SupportChatViewModel.kt',
  'ui/screen/SupportChatScreen.kt', 'model/chat/DirectChat.kt', 'ui/viewmodel/DirectChatViewModel.kt',
  'ui/screen/DirectChatScreen.kt', 'ui/component/DirectChatMessageBubble.kt', 'ui/component/DirectChatHomeEntry.kt']) {
  const source = read(`${androidRoot}/${file}`);
  if (/^import com\.google\.firebase/m.test(source)) violations.push(`${file}: no direct Firebase in Android presentation/state/domain.`);
  if (source.split('\n').length > 300) violations.push(`${file}: keep Android chat modules focused.`);
}
const androidTransport = read(`${androidRoot}/data/repository/FirebaseDirectChatRepository.kt`);
for (const required of ['checkAccount()', 'awaitClose', 'listener.remove()', 'auth.removeAuthStateListener',
  'snapshot.metadata.isFromCache', 'callWithAppCheckRetry("directChat"', '.limit(30)', '.limit(40)']) {
  if (!androidTransport.includes(required)) violations.push(`Android chat transport guard missing: ${required}`);
}
if (/\.(set|update|delete)\(/.test(androidTransport)) violations.push('Android chat must not write directly to Firestore.');
const supportTransport = read(`${androidRoot}/data/repository/FirebaseSupportChatRepository.kt`);
if (!supportTransport.includes('callWithAppCheckRetry("supportRequests"') ||
    !supportTransport.includes('checkAccount()') || /\.(set|update|delete)\(/.test(supportTransport)) {
  violations.push('Android support must remain account-bound and callable-only.');
}
const adminTransport = read(`${androidRoot}/data/repository/FirebaseChatAdministrationRepository.kt`);
if (!adminTransport.includes('"directChatModeration"') || !adminTransport.includes('"directChatOperations"') ||
    !adminTransport.includes('checkAccount()') || /FirebaseFirestore|\.collection\(/.test(adminTransport)) {
  violations.push('Android chat administration must remain account-bound and callable-only, not arbitrary chat reads.');
}
const iosLiveTransport = read('Skydown App/Services/Chat/FirebaseDirectChatLiveService.swift');
for (const required of ['addStateDidChangeListener', 'removeStateDidChangeListener', 'registration?.remove()',
  'includeMetadataChanges: true', 'snapshot.metadata.isFromCache']) {
  if (!iosLiveTransport.includes(required)) violations.push(`iOS live-chat lifecycle missing: ${required}`);
}
const androidErrors = read(`${androidRoot}/data/repository/ChatServiceErrors.kt`);
if (!androidErrors.includes('catch (cancel: CancellationException)') || !androidErrors.includes('throw cancel')) {
  violations.push('Chat errors must preserve coroutine cancellation, not turn it into a retry.');
}
for (const layer of ['Models', 'ViewModels', 'Views']) {
  const directory = `Skydown App/${layer}/Chat`;
  for (const file of readdirSync(resolve(root, directory)).filter(name => name.endsWith('.swift'))) {
    const source = read(`${directory}/${file}`);
    if (/^import Firebase\w*/m.test(source) || /\b(Firestore|Functions|URLSession)\s*\./.test(source)) {
      violations.push(`${layer}/${file}: no direct infrastructure in presentation/state/domain.`);
    }
    if (source.split('\n').length > 300) violations.push(`${layer}/${file}: keep chat modules focused.`);
  }
}
const handler = read('functions/src/chat/direct-chat-handler.js');
const moderation = read('functions/src/chat/direct-chat-moderation.js');
const cleanup = read('functions/src/chat/direct-chat-cleanup.js');
const runtime = read('functions/src/security/runtime-config.js');
const index = read('functions/index.js');
for (const required of ['sanitizeChatCostPolicy', 'reserveChatDay', 'directChatOperations',
  'tx.set(globalRef, reservation.ledger)', 'perUserDailySendAttempts']) {
  if (!handler.includes(required)) violations.push(`Chat admission boundary missing: ${required}`);
}
if (!runtime.includes('directChatCostPolicy: sanitizeChatCostPolicy(data.directChatCostPolicy)')) {
  violations.push('Chat runtime cost policy must be sanitized.');
}
for (const flag of ['directChatEnabled', 'directChatModerationReady', 'directChatDeletionReady']) {
  if (!runtime.includes(`${flag}: data.${flag} === true`) || !handler.includes(`config.${flag} !== true`)) {
    violations.push(`${flag}: explicit opt-in gate must remain in sanitizer and handler.`);
  }
}
for (const name of ['directChat', 'directChatModeration', 'directChatOperations', 'supportRequests']) {
  const block = index.slice(index.indexOf(`exports.${name} = onCall(`));
  if (!block.slice(0, block.indexOf('}));') + 4).includes('enforceAppCheck: true')) {
    violations.push(`${name}: mandatory callable App Check wiring missing.`);
  }
}
if (!moderation.includes('await assertOwner(request.auth)') ||
    /\.collection\(["'](?:directChats|messages)["']\)/.test(moderation)) {
  violations.push('Moderation: owner-gate and report-only IO boundary required.');
}
if (!handler.includes('ownAccount.data().disabled === true') || !handler.includes('other.data().disabled === true') ||
    !handler.includes('tx.set(accountRef(uid), {handle, name}, {merge: true})')) {
  violations.push('Chat account suspension must not be bypassed by send/request/profile setup.');
}
if (!cleanup.includes('marker.data()?.operationId !== operationId') ||
    !cleanup.includes('marker.data()?.status !== "deleting"') || !cleanup.includes('.limit(100)') ||
    !(index.includes('purgeChats: input => createDirectChatPurger({firestore: admin.firestore(), HttpsError})(input)') && read('functions/src/security/account-deletion.js').includes('await purgeChats({uid, operationId: operation.operationId})'))) {
  violations.push('Cleanup: bounded pages and deletion-operation binding/wiring required.');
}
const inboxStore = read('Skydown App/ViewModels/Chat/DirectChatStore.swift');
const inboxModel = read(`${androidRoot}/ui/viewmodel/DirectChatViewModel.kt`);
const initialIOSLoad = inboxStore.split('func load() async {')[1]?.split('private func reloadInbox')[0];
const initialAndroidLoad = inboxModel.split('private fun loadFromServer() = operation {')[1]?.split('private suspend fun reloadInbox')[0];
if (!initialIOSLoad?.includes('liveService == nil') || !initialAndroidLoad || initialAndroidLoad.includes('reloadInbox()')) {
  violations.push('Initial realtime inbox must not wait for a duplicate callable list request.');
}
const inboxView = read('Skydown App/Views/Chat/DirectChatView.swift');
const androidInboxView = read(`${androidRoot}/ui/screen/DirectChatScreen.kt`);
const iosOpening = inboxStore.split('func open(')[1]?.split('func refreshMessages(')[0];
const iosLiveStart = inboxStore.split('func startLive(')[1]?.split('private func perform')[0];
if (!iosOpening?.includes('if liveService != nil { startLive(chat: chat); return }') ||
    iosOpening.includes('service.messages(') ||
    !inboxStore.includes('func refreshMessages(') ||
    iosLiveStart.indexOf('guard chat == nil || selectedID == chat?.id') < 0 ||
    iosLiveStart.indexOf('guard chat == nil || selectedID == chat?.id') > iosLiveStart.indexOf('connection.begin(')) {
  violations.push('iOS first-page chat must select before reserving its live scope and cannot duplicate the initial callable read.');
}
const androidOpening = inboxModel.split('fun open(')[1]?.split('fun closeConversation')[0];
const androidAccept = inboxModel.split('fun act(')[1]?.split('fun visibility(')[0];
if (androidOpening?.includes('refreshMessages()') || androidAccept?.includes('repository.messages(') ||
    !androidOpening?.includes('selected?.id == chat.id') ||
    !inboxView.includes('await store.loadIfNeeded()') || !androidInboxView.includes('viewModel.loadIfNeeded()')) {
  violations.push('Reentry reuses ready account state; opening/accepting cannot duplicate realtime message reads or cancel a deduplicated same-thread listener.');
}
const iosWorkspace = read('Skydown App/ViewModels/Chat/DirectChatWorkspace.swift');
const iosWorkspaceView = read('Skydown App/Views/Chat/DirectChatWorkspaceView.swift');
const androidWorkspace = read(`${androidRoot}/ui/viewmodel/DirectChatWorkspaceViewModel.kt`);
if (!iosWorkspace.includes('retainedIdentity = nil') || !iosWorkspace.includes('previous?.retire()') ||
    !iosWorkspace.includes('retainedIdentity == Identity(uid: uid, epoch: epoch)') ||
    !iosWorkspaceView.includes('authManager.currentSessionIdentity == epoch') ||
    !iosWorkspaceView.includes('if accountMatches, let store = workspace.store(') ||
    !androidWorkspace.includes('requested != currentAccount()') || !androidWorkspace.includes('previous.clear()') ||
    /Firebase|UserDefaults|FileManager|httpsCallable/.test(iosWorkspace)) {
  violations.push('A retained chat workspace is bounded RAM state scoped to current UID plus login generation, not a cross-account or disk cache.');
}
if (!inboxStore.includes('func retire() { retired = true; clearPrivateState() }') ||
    !inboxStore.includes('guard !retired, !busy') || !inboxStore.includes('guard !retired, let profile')) {
  violations.push('An obsolete retained iOS store cannot restart IO after a later login to the same UID.');
}
if (/FirebaseDirectChatService|StateObject/.test(inboxView) ||
    !read('Skydown App/Services/App/AppServices.swift').includes('directChatWorkspace.bindAccounts(authManager.sessionIdentityChanges)') ||
    !read('Skydown App/Views/MainTabView.swift').includes('DirectChatWorkspaceView(workspace: services.directChatWorkspace') ||
    !read('Skydown App/Views/Settings/AppNotificationCenterView.swift').includes('DirectChatWorkspaceView(workspace: services.directChatWorkspace')) {
  violations.push('Main and notification chat entries share an app-owned account-scoped workspace; views cannot recreate their own transport.');
}
if (!inboxView.includes('store.inboxLoaded && filtered.isEmpty') ||
    !androidInboxView.includes('state.inboxLoaded && filtered.isEmpty()')) {
  violations.push('An unconfirmed initial inbox is not an empty inbox.');
}
const liveConnection = read('Skydown App/ViewModels/Chat/DirectChatLiveConnection.swift');
if (!inboxStore.includes('connection.matches(chatID: chat?.id, status: chat?.status)') ||
    !liveConnection.includes('guard isCurrent(captured) else { observation.cancel(); return false }') ||
    !inboxModel.includes('if (liveScope == scope) return') ||
    !inboxStore.includes('func refreshInbox() async') || !inboxModel.includes('fun refreshInbox()')) {
  violations.push('Keep scoped listener deduplication, late-token cancellation and explicit metered fallback.');
}
if (violations.length) {
  process.stderr.write(violations.join('\n') + '\n');
  process.exitCode = 1;
} else {
  process.stdout.write('Chat boundaries OK (targeted static inspection; no runtime/security or privacy acceptance).\n');
}
