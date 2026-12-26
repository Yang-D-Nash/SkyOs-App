// Source inspection only. No ticket, moderation decision, purchase, upload or network execution.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = file => readFileSync(new URL(`../${file}`, import.meta.url), 'utf8');
const swift = 'Skydown App/Views/Chat/';
const android = 'androidApp/src/main/java/com/nash/skyos/ui/';
for (const name of ['SupportInboxHeader', 'SupportRequestCard', 'SupportConversationSummary']) {
  for (const file of [swift + name + '.swift', android + 'component/' + name + '.kt']) {
    const code = read(file);
    assert(code.split('\n').length <= 120, `Keep support presentation focused: ${file}`);
    assert(!/import (Firebase|com\.google\.firebase)|URLSession|httpsCallable|addSnapshotListener|infiniteRepeatable|repeatForever/.test(code),
      `No infrastructure or endless animation in support UI leaves: ${file}`);
  }
}
const iosInbox = read(swift + 'SupportRequestsView.swift');
const androidInbox = read(android + 'screen/SupportChatScreen.kt');
assert(iosInbox.includes('onOpen: { selected = item; opening = true }') && iosInbox.includes('.navigationDestination(isPresented: $opening)') &&
  androidInbox.includes('onOpen = { model.open(item) }'), 'Conversation buttons need actual destinations, not empty handlers');
assert(iosInbox.includes('.confirmationDialog(AppLocalized.text("chat.support_requests.close_request"') && iosInbox.includes('role: .destructive) { closing = nil; Task { await store.change("close", item: item) } }') && androidInbox.includes('closing?.let { item -> AlertDialog') && androidInbox.includes('confirmButton = { TextButton(onClick = { closing = null; model.change("close", item) }'), 'Ticket closure stays an explicit second action');
assert(!iosInbox.includes('@State private var targetUid') && !androidInbox.includes('var target by'), 'Do not share one assignment draft across all tickets');
assert(read(swift + 'SupportRequestCard.swift').includes('@State private var target') &&
  read(android + 'component/SupportRequestCard.kt').includes('rememberSaveable(item.id)'), 'Assignment draft must remain row-scoped');
assert(read(swift + 'SupportRequestCard.swift').includes('.buttonStyle(.borderless)'), 'List cards must not use automatic row-wide actions');
const appleEligibility = read('Skydown App/Models/Chat/ChatDraftEligibility.swift');
const googleEligibility = read('androidApp/src/main/java/com/nash/skyos/model/chat/ChatDraftEligibility.kt');
assert(appleEligibility.includes('title.utf16.count <= 120') && appleEligibility.includes('details.utf16.count <= 2000') &&
  googleEligibility.includes('title.length <= 120') && googleEligibility.includes('details.length <= 2000') &&
  read(swift + 'SupportRequestDraftForm.swift').includes('ChatDraftEligibility.support(') &&
  read(android + 'component/SupportRequestComposerDialog.kt').includes('ChatDraftEligibility.support('),
  'Production forms use SDK-free UTF-16 eligibility');
assert(appleEligibility.includes('note.utf16.count <= 300') && googleEligibility.includes('note.length <= 300') &&
  !/Firebase|httpsCallable|URLSession/.test(appleEligibility + googleEligibility), 'Reason validation is bounded and independent of SDKs');
assert(read(swift + 'SupportConversationView.swift').includes('.id(item.id)') &&
  androidInbox.includes('key(selected.id) { SupportConversationSummary'), 'Summary expansion must belong to its request');
const draft = read(android + 'component/SupportRequestComposerDialog.kt');
const swiftDraft = read(swift + 'SupportRequestDraftForm.swift');
for (const code of [draft, swiftDraft]) {
  assert(code.includes('completionHint') && code.includes('titleIssue') && code.includes('detailsIssue') &&
    /"support\.experience\.subject"|R\.string\.support_experience_subject\b/.test(code) &&
    /"support\.experience\.details"|R\.string\.support_experience_details\b/.test(code) &&
    /support_request_draft_form\.when_you_close_your|R\.string\.support_request_composer_dialog_when_you_close_your/.test(code),
  'Support explains missing/oversized inputs and scopes draft retention honestly');
}
assert(swiftDraft.includes('errorMessage: titleIssue') && swiftDraft.includes('errorMessage: detailsIssue') &&
  draft.includes('isError = titleIssue != null, supportingText = titleIssue') &&
  draft.includes('isError = detailsIssue != null, supportingText = detailsIssue'),
  'Oversized support inputs must use the shared field error presentation on both platforms');
assert(draft.includes('role = Role.Switch') && draft.includes('onCheckedChange = null') && draft.includes('isLoading = busy'),
  'Live support request uses a single accessible row action and actual busy feedback');
const nativeOps = read(swift + 'ChatOperationsView.swift');
const nativeModeration = read(swift + 'ChatModerationView.swift');
const androidModeration = read(android + 'screen/ChatAdministrationScreen.kt');
assert(!nativeModeration.includes('if store.reports.isEmpty {') && !androidModeration.includes('if (state.reports.isEmpty()) item'),
  'Moderation context must not disappear when the list is populated');
assert(nativeModeration.includes('.pickerStyle(.segmented)') && androidModeration.includes('SingleChoiceSegmentedButtonRow'),
  'Open/resolved reports share a single-selection presentation');
assert(nativeModeration.includes('appearance: .quiet') && androidModeration.includes('appearance = SkydownPanelAppearance.Quiet') &&
  androidModeration.includes('timeFormat.format(Date(message.sentAt))'), 'Submitted excerpts have readable paired metadata planes');
assert(nativeModeration.includes('chat.chat_moderation.save_review_result') && androidModeration.includes('R.string.chat_administration_save_review_result') &&
  nativeModeration.includes('store.resolve(report: report, decision: submitted.decision, note: submitted.note)') &&
  androidModeration.includes('model.resolve(submitted.decision, submitted.note, report)') &&
  nativeModeration.includes('decision = nil') && androidModeration.includes('decision = null') &&
  nativeModeration.includes('submitted.isCurrent(') && androidModeration.includes('submitted.isCurrent('),
  'Explicit confirmation consumes the frozen decision against current report/context before the revision-checked resolution command');
const androidOps = read(android + 'screen/ChatOperationsScreen.kt');
assert(nativeOps.includes('SkydownWorkspaceHeader(') && androidOps.includes('SkydownWorkspaceHeader(') &&
  nativeOps.includes('world: .administration') && androidOps.includes('SkydownAtmosphereWorld.Administration'),
  'Operations must use the shared administration context');
assert(nativeOps.includes('ChatDraftEligibility.operationReason(note, busy: store.busy)') &&
  androidOps.includes('ChatDraftEligibility.operationReason(note, state.busy)') &&
  nativeOps.includes('note.utf16.count') && androidOps.includes('note.length'),
  'Operation reason eligibility and visible length remain transport-compatible');
assert(nativeOps.includes('.onChange(of: store.accessRevision)') && androidOps.includes('LaunchedEffect(state.accessRevision)'),
  'Presentation must retain access-revision draft cleanup');
assert(read(swift + 'SupportConversationView.swift').includes('DirectChatMessageBubble(') && androidInbox.includes('DirectChatComposer('),
  'Support should reuse the native chat bubble/composer family');
const supportState = read(android + 'viewmodel/SupportChatViewModel.kt');
assert(androidInbox.includes('sending = state.sending') && supportState.includes('= operation(sending = true)') &&
  supportState.includes('if (identity == generation) mutable.update { it.copy(busy = false, sending = false) }'),
  'Support composer uses the actual operation kind and generation-bound cleanup, not a hardcoded send flag');
assert(androidInbox.includes('item("support.context:${selected.id}")'), 'Request context must scroll with the Android timeline, not occupy its fixed space');
for (const file of ['Skydown App/Views/Music/VideoCatalogEditor.swift', android + 'component/VideoCatalogEditor.kt']) {
  assert(/video_catalog_editor[._]local_assignment_save_via/.test(read(file)), 'Catalog metadata editing is a draft, not a persisted result');
}
console.log('Support/editor source contracts: bounded presentation, row-scoped assignments, real navigation, explicit closure, draft limits and shared chat controls. Not runtime, security or visual acceptance.');
