// Source contracts only: no native layout, accounts, history reads, messages or billing calls.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/';
const swiftWindow = read(ios + 'Utilities/AI/AIConversationSessionWindow.swift');
const kotlinWindow = read(android + 'ui/model/AiConversationSessionWindow.kt');
assert(swiftWindow.includes('static let pageSize = 40') && kotlinWindow.includes('const val pageSize = 40'),
  'Loaded sessions form one continuous list on both platforms (no paging, Owner 04.12.)');
assert(!/Firebase|SwiftUI|androidx|URLSession|httpsCallable|\.sorted/.test(swiftWindow + kotlinWindow),
  'Session window decisions preserve supplied order and do not own SDK/network calls');
const swiftBrowser = read(ios + 'Views/AI/AIConversationSessionBrowser.swift');
const kotlinBrowser = read(android + 'ui/component/AiConversationSessionBrowser.kt');
for (const code of [swiftBrowser, kotlinBrowser]) {
  assert(code.includes('visibleIDs') && /\.searching\(/.test(code), 'Browser consumes the actual window/query policy');
  assert(!/Firestore|httpsCallable|\.reload\(|\.loadMore\(|Crossfade|AnimatedContent|repeatForever|infiniteRepeatable/.test(code),
    'Local search/paging cannot fetch data or keep two actionable lists during a transition');
}
assert(swiftBrowser.includes('session.id') && kotlinBrowser.includes('key(session.sessionId)') &&
  swiftBrowser.includes('.id(contextKey + (sessions.isEmpty') && kotlinBrowser.includes('key(contextKey, sessions.isEmpty())'),
  'Real session IDs own rows; finite empty-state cues are not remounted per query character');
assert(read(ios + 'Views/AI/AIConversationSessionViews.swift').includes('.id(contextKey)') &&
  read(android + 'ui/component/AiConversationSessionsContent.kt').includes('key(contextKey)'), 'Whole sheet state is session-scoped');
for (const file of ['AIView', 'AgentView']) assert(read(ios + `Views/AI/${file}.swift`).includes('authManager.currentSessionIdentity.uuidString'),
  'iOS sheet context carries the actual session epoch');
for (const file of ['AiScreen', 'AgentScreen']) assert(read(android + `ui/screen/${file}.kt`).includes('uiState.accountRevision}'),
  'Android sheet context carries the actual account revision');
const sheet = read(android + 'ui/component/AiConversationSessionsContent.kt');
assert(sheet.includes('.imePadding()') && sheet.includes('.verticalScroll(rememberScrollState())') &&
  sheet.indexOf('ai_sessions_done') < sheet.indexOf('.verticalScroll('), 'Android Done remains above the keyboard-aware scroll body');
const swiftNotice = read(ios + 'Views/Chat/DirectChatNotice.swift');
const kotlinNotice = read(android + 'ui/component/DirectChatNotice.kt');
assert(!/lineLimit|maxLines|TextOverflow/.test(swiftNotice + kotlinNotice), 'Recoverable errors must not silently truncate their explanation');
assert(kotlinNotice.includes('heightIn(max = 160.dp).verticalScroll') &&
  kotlinNotice.includes('heightIn(max = 360.dp).verticalScroll') &&
  // Premium-Audit 04.12.: Details folgt der Meldung in Lesereihenfolge; Ladefehler tragen einen eigenen Titel.
  kotlinNotice.includes('Details anzeigen') && kotlinNotice.includes('loadFailure') && swiftNotice.includes('loadFailure') &&
  !/RoundedCornerShape|BorderStroke/.test(kotlinNotice) && !swiftNotice.includes('.stroke('), 'Long Android errors retain a bounded body and accessible full-detail action without a framed box');
const swiftSupport = read(ios + 'Views/Chat/SupportOperationFeedback.swift');
const kotlinSupport = read(android + 'ui/component/SupportOperationFeedback.kt');
assert(swiftSupport.includes('else if let error') && kotlinSupport.includes('else if (error != null)') &&
  kotlinSupport.includes('if (!busy && error == null) return'), 'Support feedback has one current state and no idle layout node');
assert(swiftSupport.includes('failureTitle = AppLocalized.text("support.experience.check_operation"') &&
  kotlinSupport.includes('failureTitle: String = stringResource(R.string.support_experience_check_operation)'),
  'Read/write uncertainty uses the localized neutral operation status, not a failed-write label');
const supportModel = read(android + 'ui/viewmodel/SupportChatViewModel.kt');
assert(supportModel.includes('invalidateTranscript(identity, id)') && supportModel.includes('identity == generation && mutable.value.selected?.id == id') &&
  supportModel.includes('messages = emptyList(), cursor = null, canSend = false'), 'Support access failures clear only the current transcript window and sending grant');
// KI-Chat (Owner 04.12.): „…“ löscht alle Chats nach Rückfrage; einzelne Chats löscht der Verlauf nach Rückfrage.
{
  const code = read(android + 'ui/screen/AiScreen.kt');
  const confirmAll = code.split('pendingDeleteContext?.let { pending ->')[1]?.split('if (membershipState.isOpen)')[0];
  assert(confirmAll?.includes('AiConversationDeleteAllDialog(') && confirmAll.includes('AiConversationActionContext("bot:${latest.accountRevision}", latest.activeSessionId)') &&
    confirmAll.includes('pending.allows(current, latest.botPhase.isBusy)) viewModel.deleteAllConversations()') &&
    code.includes('onClick = { showsHelpMenu = false; pendingDeleteContext = historyActionContext })') &&
    code.includes('onDeleteSession = { viewModel.deleteConversation(it) }'), 'Android AI delete-all is confirmed against the current account epoch and busy phase');
  const sheet = read(android + 'ui/component/AiConversationSessionsContent.kt');
  assert(sheet.includes('AiConversationDeleteOneDialog(') && sheet.includes('AiConversationDeleteAllDialog('),
    'Android history deletions are confirmed before they run');
}
for (const [file, scope, phase] of [['AgentScreen', 'agent', 'agentPhase.shouldBlockComposerChrome']]) {
  const code = read(android + `ui/screen/${file}.kt`);
  const confirmDelete = code.split('pendingDeleteContext?.let { pending ->')[1]?.split('if (membershipState.isOpen)')[0];
  assert(confirmDelete?.includes('AlertDialog(') && confirmDelete.includes(`AiConversationActionContext("${scope}:\${latest.accountRevision}", latest.activeSessionId)`) &&
    confirmDelete.includes(`pending.allows(current, latest.${phase}) && viewModel.deleteActiveConversation()`) &&
    code.includes('onDeleteChat = { pendingDeleteContext =') && code.includes('onDeleteActiveSession = {') &&
    !code.includes('onDeleteChat = viewModel::deleteActiveConversation'),
    'Every Android delete entry needs a confirmation checked against the current account epoch/session and busy phase');
  const rename = code.split('onRenameActiveSession = {')[1]?.split('onDeleteActiveSession')[0];
  assert(rename?.includes(`historyActionContext.allows(current, latest.${phase})`) && rename.includes('viewModel.renameActiveConversation(editor.text)') &&
    !rename.includes('showSessionsSheet = false'), 'Rename acceptance is re-scoped locally and cannot immediately dismiss its editable draft');
  assert(code.includes('if (viewModel.openConversation(sessionId)) showSessionsSheet = false'),
    'A rejected session selection cannot silently dismiss the browser');
}
for (const [file, phase] of [['AIView', 'isBusy'], ['AgentView', 'shouldBlockComposerChrome']]) {
  const code = read(ios + `Views/AI/${file}.swift`);
  assert(code.includes('presenting: pendingDeleteContext') && code.includes('target.allows(current: historyActionContext, busy: viewModel.isHistoryActionBusy)') &&
    code.includes('authManager.currentSessionIdentity.uuidString') && code.includes('sessionID: viewModel.activeSessionID?.uuidString'),
    'iOS delete confirmation carries session ID plus the actual account epoch and rechecks busy state');
  assert(code.includes('renameEditor.synchronizing(context: historyActionContext, title: viewModel.activeSessionTitle)') &&
    code.includes('latest.acceptingLocalTitle') && code.includes('submittedRevision: editor.editRevision'),
    'iOS drafts are re-scoped and only the matching latest edit revision may accept a title');
  const rename = code.split('private func renameActiveConversation(')[1]?.split('private func requestConversationDeletion')[0];
  assert(rename?.includes('await viewModel.renameActiveConversation(editor.text') &&
    rename.includes('expectedTitle: editor.sourceTitle, expectedSessionID: sessionID, epoch: context.epoch') &&
    rename.includes('context == historyActionContext') && rename.includes('case .confirmed(let receipt) = result') &&
    rename.includes('let latest = currentRenameEditor') && rename.includes('!Task.isCancelled'),
    'iOS rename awaits the captured session/epoch/baseline and accepts only a current server-confirmed draft');
}
const swiftSheet = read(ios + 'Views/AI/AIConversationSessionViews.swift');
assert(swiftSheet.indexOf('let snapshot = renameEditorSnapshot') < swiftSheet.indexOf('renameTask = Task') &&
  swiftSheet.includes('await onRenameActiveSession(snapshot)') && swiftSheet.includes('renameAttempt == attempt'),
  'The original iOS gesture captures its draft before scheduling and stale completions cannot clear a new attempt');
for (const path of [ios + 'Utilities/AI/AIConversationActionContext.swift', android + 'ui/model/AiConversationActionContext.kt']) {
  const code = read(path);
  assert(code.includes('epoch') && code.includes('busy') && code.includes('sourceTitle') && code.includes('submitted'),
    'Shared local action/draft policy carries the account epoch, busy guard, metadata baseline and submitted text');
  assert(!/SwiftUI|androidx|Firebase|URLSession|httpsCallable/.test(code), 'Local action and draft decisions remain SDK-free');
}
for (const [file, phase] of [['AIChatViewModel', 'isBusy'], ['AgentChatViewModel', 'shouldBlockComposerChrome']]) {
  const code = read(ios + `ViewModels/AI/${file}.swift`);
  assert(code.includes(`var isHistoryActionBusy: Bool { phase.${phase} || titleStore.state.isPending }`),
    'iOS history actions include both request and cloud-title pending work in their busy fence');
  for (const action of ['openConversation', 'renameActiveConversation', 'deleteActiveConversation',
    ...(file === 'AIChatViewModel' ? ['deleteConversation'] : [])]) {
    const method = code.split(`func ${action}(`)[1]?.split('\n    }')[0];
    assert(method?.includes('!isHistoryActionBusy') && method.includes('sessions.contains'), 'iOS actions reject busy or no-longer-loaded session targets');
    if (action === 'renameActiveConversation') assert(method.includes('target.sessionID == expectedSessionID') &&
      method.includes('titleEpoch == epoch') && method.includes('await titleStore.rename') && method.includes('guard titleTarget == target'),
      'A delayed iOS rename cannot retarget the current session and must recheck its exact target after awaiting');
  }
}
for (const [file, phase] of [['AiViewModel', 'botPhase.isBusy'], ['AgentViewModel', 'agentPhase.shouldBlockComposerChrome']]) {
  const code = read(android + `ui/viewmodel/${file}.kt`);
  for (const action of ['openConversation', 'renameActiveConversation', 'deleteActiveConversation',
    ...(file === 'AiViewModel' ? ['deleteConversation'] : [])]) {
    const method = code.split(`fun ${action}(`)[1]?.split('\n    }')[0];
    assert(method?.includes(phase) && method.includes('sessions.none'), 'Android actions reject busy or no-longer-loaded session targets');
  }
}
assert(!/\.confirmation|\.Confirmation/.test(read(android + 'ui/component/AiConversationRenameFeedback.kt')),
  'The existing local-only Android rename feedback cannot claim cloud confirmation');
const swiftFeedback = read(ios + 'Views/AI/AIConversationRenameFeedback.swift');
const swiftTitleStore = read(ios + 'ViewModels/AI/AIConversationTitleStore.swift');
const swiftTitleWriter = read(ios + 'Services/AI/FirestoreAIConversationTitleWriter.swift');
assert(swiftFeedback.includes('case .confirmed where applied: return .confirmation') &&
  swiftTitleStore.includes('try await writer.rename') && swiftTitleStore.includes('case .confirmed(let receipt)') &&
  swiftTitleWriter.includes('try await firestore.runTransaction') && swiftTitleWriter.includes('getDocument(source: .server)') &&
  swiftTitleWriter.includes('!snapshot.metadata.isFromCache') && swiftTitleWriter.includes('!snapshot.metadata.hasPendingWrites'),
  'iOS confirmation is gated by an awaited writer and an explicit noncached/nonpending server readback contract');
const history = read(ios + 'Views/AI/AIHistoryLoadingControls.swift');
assert(history.includes('if !reading, let error') && history.includes('if reading {') &&
  history.includes('keine neue KI-Antwort'), 'History feedback distinguishes reads from model work and excludes a stale simultaneous error panel');
const swiftInbox = read(ios + 'Views/Chat/DirectChatView.swift');
const kotlinInbox = read(android + 'ui/screen/DirectChatScreen.kt');
const swiftConversation = read(ios + 'Views/Chat/DirectChatConversationView.swift');
assert(swiftConversation.includes('!scopedMessages.isEmpty && store.busy && !store.sending') &&
  kotlinInbox.includes('state.messages.isNotEmpty() && state.busy && !state.sending'),
  'History activity reflects an actual non-send operation and does not replace the empty state');
assert(swiftConversation.includes('store.selectedID == original.id') &&
  swiftConversation.includes('isSelected ? store.messages : []') &&
  swiftConversation.includes('DirectChatMessageSearch(messages: scopedMessages') &&
  swiftConversation.includes('ForEach(Array(scopedMessages.enumerated())'),
  'A retained iOS store cannot paint or search the previous conversation under another contact');
assert(kotlinInbox.indexOf('items(state.messages.asReversed()') < kotlinInbox.indexOf('item(key = "chat.history.activity")'),
  'History decoration remains after actual reversed rows so loaded message search indices do not shift');
for (const path of [ios + 'Views/Chat/DirectChatHistoryActivity.swift', android + 'ui/component/DirectChatHistoryActivity.kt']) {
  const code = read(path);
  assert(/chat\.direct_chat_history_activity\.updating_messages|R\.string\.direct_chat_history_activity_updating_messages/.test(code) && /\.pending|\.Pending/.test(code),
    'Both native history cues communicate the same actual refresh activity');
  assert(!/Task\.sleep|delay\(|Firebase|httpsCallable|confirmation|Confirmation|Crossfade|AnimatedContent/.test(code),
    'History motion cannot add IO, delays or fabricated success');
}
assert(swiftInbox.includes('store.inboxLoaded && filtered.isEmpty') && kotlinInbox.includes('state.inboxLoaded && filtered.isEmpty()'),
  'Inbox empty/search feedback is gated by a confirmed loaded window, not initial connection');
assert(swiftInbox.includes('let term = search.trimmingCharacters') && kotlinInbox.includes('val term = query.trim()'),
  'Loaded inbox search trims its local query without replacing the draft');
for (const path of [ios + 'Utilities/Design/DirectChatInboxPresentation.swift', android + 'ui/model/DirectChatInboxPresentation.kt']) {
  const code = read(path);
  assert(/if busy|busy -> Working/.test(code), 'Busy state has explicit presentation priority');
  assert(!/SwiftUI|androidx|Firebase|httpsCallable/.test(code), 'Inbox presentation remains SDK-free');
}
for (const path of [ios + 'Views/Chat/DirectChatInboxEmptyState.swift', android + 'ui/component/DirectChatInboxEmptyState.kt']) {
  const code = read(path);
  assert(code.includes('canClearSearch') && code.includes('canCompose') && /\.id\(mode\)|key\(mode\)/.test(code),
    'Inbox actions are mode-gated and finite guidance is not keyed to query characters');
  assert(!/Crossfade|AnimatedContent|\.refreshInbox|\.moreChats|\.request\(/.test(code),
    'Inbox feedback cannot overlap actionable states, load or send automatically');
}
for (const path of [ios + 'Views/Chat/DirectChatLiveStatus.swift', android + 'ui/component/DirectChatLiveStatus.kt']) {
  const code = read(path);
  assert((code.includes('if !connected || error != nil') || code.includes('if (connected && error == null) return')) &&
    code.includes('nicht der Online-Status deines Kontakts.'),
    'Healthy chat needs no status banner; connection feedback is never peer presence');
  assert(!/\.confirmation|\.Confirmation|Crossfade|AnimatedContent|repeatForever|infiniteRepeatable/.test(code),
    'Connected state does not fabricate a delivery confirmation or add a decorative loop');
}
const swiftRequest = read(ios + 'Views/Chat/DirectChatRequestSheet.swift');
const kotlinRequest = read(android + 'ui/component/DirectChatRequestDialog.kt');
assert(swiftRequest.includes('guard !busy, DirectChatRecipient.issue') && swiftRequest.includes('.interactiveDismissDisabled(busy)') &&
  kotlinRequest.includes('if (!busy && DirectChatRecipient.issue') && kotlinRequest.includes('dismissOnBackPress = !busy, dismissOnClickOutside = !busy'),
  'Request send and dismiss retain explicit current validation/busy boundaries');
assert(read(ios + 'Views/Chat/DirectChatConversationView.swift').includes('reportReason.utf16.count > 500'),
  'iOS report draft limit uses UTF-16 like the existing Android/server boundary');
console.log('Conversation navigation: loaded-window paging, scoped presentation, full errors, bounded detail surfaces and support recovery source contracts. Not native, provider or security acceptance.');
