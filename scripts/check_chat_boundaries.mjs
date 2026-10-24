// Targeted source inspection only: no backend execution, database, network or test runner.
import {readFileSync, readdirSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import {resolve} from 'node:path';

const root = fileURLToPath(new URL('../', import.meta.url));
const read = path => readFileSync(resolve(root, path), 'utf8');
const violations = [];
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
    !index.includes('await createDirectChatPurger({firestore, HttpsError})({uid, operationId: operation.operationId})')) {
  violations.push('Cleanup: bounded pages and deletion-operation binding/wiring required.');
}
if (violations.length) {
  process.stderr.write(violations.join('\n') + '\n');
  process.exitCode = 1;
} else {
  process.stdout.write('Chat boundaries OK (targeted static inspection; no runtime/security or privacy acceptance).\n');
}
