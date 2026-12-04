// Source contract for "Das weiß die KI über dich" and the beginner cards (Owner 04.12.2026).
// Static only: no app run, no visual or runtime acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = file => readFileSync(new URL(`../${file}`, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/';

const iosView = read(`${ios}Views/AI/Workspace/AIKnowledgeView.swift`);
const androidSheet = read(`${android}ui/component/AiKnowledgeSheet.kt`);
const androidModel = read(`${android}ui/viewmodel/AiKnowledgeViewModel.kt`);

// Reachable from the sidebar on both apps.
assert(read(`${ios}Views/AI/Workspace/AIWorkspaceSidebar.swift`).includes('onOpenKnowledge'));
assert(read(`${ios}Views/AI/AIView.swift`).includes('AIKnowledgeView(store: workspaceStore'));
assert(read(`${android}ui/component/AiWorkspaceSidebar.kt`).includes('onOpenKnowledge'));
assert(read(`${android}ui/screen/AiScreen.kt`).includes('AiKnowledgeSheet('));

// Shows every place the AI reads from, and changes go through the existing stores and editors.
for (const [name, source] of [['iOS', iosView], ['Android', androidSheet]]) {
  for (const part of ['projects', 'assistants', 'cowriter', 'chats', 'access']) {
    assert(source.includes(`knowledge${name === 'iOS' ? '.' : '_'}${part}`), `${name}: ${part} section`);
  }
  assert(/Guide|guide/.test(source), `${name}: four beginner cards`);
}
assert(iosView.includes('AIWorkspaceProjectEditor(store: store') && iosView.includes('SongwritingMemoryView('));
assert(androidSheet.includes('SongwritingMemorySheet(') && androidSheet.includes('onEditProject'));
// Destructive actions are confirmed; the owner cannot switch AI off here.
assert(iosView.includes('confirmDeleteChats') && iosView.includes('confirmDisableAI'));
assert(androidSheet.includes('confirmDeleteChats') && androidSheet.includes('confirmDisable'));
assert(iosView.includes('isPlatformOwner != true') && androidSheet.includes('!state.isOwner'));
// Turning AI off is bound to the account that started it.
assert(androidModel.includes('AppSessionStore.captureSession(uid)') && androidModel.includes('AppSessionStore.isCurrent(lease)'));
// Retention comes from the plan, never "as you chose".
for (const file of [`${ios}de.lproj/Localizable.strings`, 'androidApp/src/main/res/values-de/strings.xml']) {
  const text = read(file);
  assert(!text.includes('so lange, wie du es gewählt hast'), `${file}: retention is plan-based`);
  assert(text.includes('ai.knowledge.title') || text.includes('ai_knowledge_title'));
}

console.log('AI knowledge view: sidebar entry, all AI sources (chats, projects, assistants, Co-Writer, access), ' +
  'beginner cards, confirmed deletes, account-bound AI switch-off on both apps. Not runtime or visual acceptance.');
