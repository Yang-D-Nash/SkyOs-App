// Source wiring only; runtime tests and actual SDK auth delivery remain separate.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = file => readFileSync(new URL(`../${file}`, import.meta.url), 'utf8');
const swift = 'Skydown App/';
const kotlin = 'androidApp/src/main/java/com/nash/skyos/';
for (const file of ['AIChatViewModel.swift', 'AgentChatViewModel.swift']) {
    const identity = read(swift + 'ViewModels/AI/' + file).split('let didChangeIdentity')[1]?.slice(0, 1600);
    assert(identity?.includes('draft = ""; messages = []; revenueUsage = nil'), 'Swift identity change must clear private AI drafts/usage');
}
for (const file of ['AiViewModel.kt', 'AgentViewModel.kt']) {
    const identity = read(kotlin + 'ui/viewmodel/' + file).split('if (userKey != currentUserKey || userId != currentUserId)')[1];
    assert(identity?.includes('forAccountChange(advanceRevision = currentUserKey != null)'), 'Kotlin AI must bind the tested reset to identity change');
}
assert(read(kotlin + 'ui/viewmodel/AgentViewModel.kt').includes('accountRevision != accountGeneration'), 'Old task/note callbacks need an account generation, not just UID');
assert(read(kotlin + 'ui/screen/AgentScreen.kt').includes('pickerRevision != uiState.accountRevision'), 'Late attachment results must not enter another session');
assert(read(swift + 'Views/AI/AgentView.swift').includes('attachmentImportGeneration == accountViewGeneration'), 'iOS attachment lifecycle guard missing');
for (const file of ['SupportRequestStore.swift', 'SupportConversationStore.swift']) {
    const source = read(swift + 'ViewModels/Chat/' + file);
    assert(source.includes('service.setAccountChangeHandler') && source.includes('identity == generation'), 'Support stores must clear and reject stale responses');
}
const support = read(kotlin + 'ui/viewmodel/SupportChatViewModel.kt');
assert(support.includes('SessionBoundSupportRepository') && support.includes('this.repository.observeAccountChanges') &&
    support.includes('pendingCreate = null; pendingSend = null'), 'Support private reset must discard pending references');
console.log('KI/Support session-reset source wiring passed; not complete SDK/auth or rendered UI acceptance.');
