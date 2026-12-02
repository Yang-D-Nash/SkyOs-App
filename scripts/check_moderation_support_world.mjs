// Native source contracts only. No account, transcript, moderation, send or provider action.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/';
for (const p of [ios + 'Models/Chat/ChatWorkspaceInteraction.swift', android + 'ui/model/ChatWorkspaceInteraction.kt']) {
  const source = read(p);
  assert(source.trimEnd().split('\n').length <= 100);
  assert(!/SwiftUI|UIKit|Firebase|androidx\.|URLSession|httpsCallable/.test(source));
  for (const token of ['ChatWorkspaceContext', 'ChatWorkspaceLeaveRequest', 'ChatModerationDecision', 'SupportRequestActions', 'isCurrent', 'canDiscard']) assert(source.includes(token));
}
for (const p of [ios + 'Views/Chat/ChatModerationReportCard.swift', android + 'ui/component/ChatModerationReportCard.kt',
  ios + 'Views/Chat/ChatWorkspaceDiscardConfirmation.swift', android + 'ui/component/ChatWorkspaceDiscardConfirmation.kt']) {
  const source = read(p);
  assert(source.trimEnd().split('\n').length <= 80);
  assert(!/Firebase|URLSession|httpsCallable|repeatForever|infiniteRepeatable|lineLimit|maxLines/.test(source));
}
const swift = read(ios + 'Views/Chat/ChatModerationView.swift');
const kotlin = read(android + 'ui/screen/ChatAdministrationScreen.kt');
for (const source of [swift, kotlin]) {
  assert(source.includes('ChatModerationReportCard(') && source.includes('SkydownCinemaHorizon('));
  assert(source.includes('ChatModerationDecision.prepare(') && source.includes('submitted.isCurrent('));
  assert(source.includes('ChatWorkspaceDiscardConfirmation(') && source.includes('resolutionConfirmed'));
}
const store = read(ios + 'ViewModels/Chat/ChatModerationStore.swift');
const model = read(android + 'ui/viewmodel/ChatAdministrationViewModel.kt');
assert(store.indexOf('resolutionConfirmed = true') > store.indexOf('try await service.resolve('));
assert(model.indexOf('resolutionConfirmed = true') > model.indexOf('repository.resolve(report'));
assert(model.indexOf('completed()') < model.indexOf('val page = repository.reports(null)'));
assert(store.includes('detail?.revision == report.revision') && model.includes('report.revision == expectedReport.revision'));
for (const p of [ios + 'Views/Chat/SupportRequestCard.swift', android + 'ui/component/SupportRequestCard.kt']) {
  const source = read(p);
  assert(source.includes('SupportRequestActions.canManage(') && source.includes('Anliegen anzeigen'));
  assert(!/lineLimit|maxLines/.test(source));
}
const conversation = read(ios + 'Views/Chat/SupportConversationView.swift');
const nativeSupport = read(android + 'ui/screen/SupportChatScreen.kt');
assert(conversation.includes('outcome(draft: draft, busy: sending)') && nativeSupport.includes('outcome(draft, latest.sending)'));
assert(conversation.includes('pendingLeave = nil; dismiss()') && nativeSupport.includes('draft = ""; pendingLeave = null'));
assert(conversation.includes('ChatWorkspaceDiscardConfirmation(') && nativeSupport.includes('ChatWorkspaceDiscardConfirmation('));
assert(swift.includes('canDiscard: { $0.canDiscard(context: context, draft: note, busy: store.busy) }') &&
  conversation.includes('canDiscard: { $0.canDiscard(context: context, draft: draft, busy: sending) }'),
  'iOS confirmation must ask its owner for current state at the tap, not use a presentation-value snapshot');
console.log('Moderation/support: frozen report decisions, exact draft/context discard checks, distinct write/read receipts and known-status-only ticket actions. Source evidence only.');
