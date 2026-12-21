#!/usr/bin/env node
// Static source contract only. No Firebase, messages, model calls or test suites.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';

const read = path => readFileSync(new URL('../' + path, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/';
const swiftChat = read(ios + 'ViewModels/Chat/DirectChatStore.swift');
const swiftAttempt = read(ios + 'Models/Chat/DirectChatSendAttempt.swift');
const kotlinChat = read(android + 'ui/viewmodel/DirectChatViewModel.kt');
const kotlinAttempt = read(android + 'model/chat/DirectChatSendAttempt.kt');
assert(swiftAttempt.includes('pending[chatID] ?? DirectChatSendAttempt(text: text)') &&
  swiftChat.includes('messageID: pending.id') && swiftChat.includes('outgoing = .init()'));
assert(kotlinChat.includes('pending.getOrPut(chat.id) { DirectChatSendAttempt(text) }') &&
  kotlinChat.includes('repository.send(chat.id, text, request.id)') && kotlinChat.includes('pending.clear()') &&
  kotlinChat.includes('selected?.takeIf { it.id == expectedChatId }'));
assert(swiftAttempt.includes('drafts[chatID] == attempt.text') &&
  kotlinChat.includes('current.drafts[chatId] == request.text'));
assert(swiftAttempt.includes('$0.own && $0.id.hasSuffix("_" + id)') &&
  kotlinAttempt.includes('it.own && it.id.endsWith("_" + id)'));
assert(swiftChat.includes('if !page.cached {') && kotlinChat.includes('if (!page.cached) reconcileDelivery'));

for (const path of [ios + 'ViewModels/AI/AIChatViewModel.swift', android + 'ui/viewmodel/AiViewModel.kt']) {
  const vm = read(path);
  assert.equal((vm.match(/historyStore\.saveEntry\(|AiConversationHistoryStore\.saveEntry\(/g) || []).length, 2,
    path + ': only the confirmed text/visual routes save history');
  assert(vm.includes('keepDraftBeforeLeaving()') && vm.includes('loadConversationDraft(') &&
    vm.includes('transientTurn?.contains('), path);
}
assert(read(ios + 'Views/AI/AIRequestStatusCard.swift').includes('phase == .sending ? 8 : (phase == .toolPending ? 15 : nil)'));
const status = read(android + 'ui/component/AiRequestStatus.kt');
assert(status.includes('BotInteractionPhase.Sending -> 8_000L') && status.includes('BotInteractionPhase.ToolPending -> 15_000L'));
console.log('SKYDOWN chat retry: account-scoped delivery keys, confirmed history only, retained drafts and slow-request cues.');
