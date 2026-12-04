// Source contract for the AI sidebar (projects, custom assistants; Owner 04.12.2026).
// Static only: no Firestore, no app run, no visual or runtime acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {createRequire} from 'node:module';
const read = file => readFileSync(new URL(`../${file}`, import.meta.url), 'utf8');
const require = createRequire(import.meta.url);
const ios = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/';

const pureSource = read('functions/src/ai/workspace.js');
assert(!/require\((?!["']\.)/.test(pureSource), 'Workspace rules stay pure: no SDK or network modules');
const ws = require('../functions/src/ai/workspace.js');
assert.deepEqual(ws.workspaceLimitsFor('free'), {projects: 3, assistants: 1, unlimited: false});
assert.deepEqual(ws.workspaceLimitsFor('creator'), {projects: 10, assistants: 5, unlimited: false});
assert.deepEqual(ws.workspaceLimitsFor('studio'), {projects: 50, assistants: 20, unlimited: false});
for (const plan of ['owner_unlimited', 'internal_team']) {
  assert.equal(ws.workspaceLimitsFor(plan).unlimited, true, `${plan} (owner/crew) has no workspace limit`);
}
assert.equal(ws.workspacePlanKey({quotaPlan: 'free', entitlementPlan: 'studio'}), 'studio');
assert.equal(ws.workspacePlanKey({isOwner: true}), 'owner_unlimited');
assert.throws(() => ws.normalizeAssistantInput({name: 'X', instructions: ''}), 'Assistants need instructions');
assert.equal(ws.normalizeProjectInput({name: 'A', instructions: 'x'.repeat(9000)}).instructions.length, ws.INSTRUCTIONS_MAX);
assert(ws.composeWorkspaceContext({project: {name: 'P', instructions: 'y'.repeat(20000)}}).length < ws.CONTEXT_MAX + 200,
  'Prompt context stays bounded');

const rules = read('firestore.rules');
for (const path of ['aiProjects', 'aiAssistants', 'aiWorkspace']) {
  assert(!rules.includes(path), `${path} stays server-only (no client rule)`);
}
const store = read('functions/src/ai/workspace-store.js');
assert(store.includes('runTransaction') && store.includes('limitReachedMessage'), 'Creation counts inside a transaction');

const index = read('functions/index.js');
assert(index.includes('exports.manageAiWorkspace = onCall(') && index.includes('assertAiAccess(request.auth)'),
  'Workspace callable requires AI access');
assert(index.includes('workspaceContext: workspace.context') && index.includes('await workspace.record()'),
  'Chat reads project/assistant instructions on the server and records the assignment');
assert(/assistantId: z\.string\(\)\.regex/.test(index), 'generateAiText validates workspace ids');

assert(read(ios + 'Services/AI/AIChatServicing.swift').includes('request["assistantId"] = assistantID'),
  'iOS chat sends the workspace selection');
assert(read(android + 'data/ServerStreamingAiTextClient.kt').includes('put("assistantId", it)'),
  'Android chat sends the workspace selection');
assert(read(ios + 'Views/AI/AIView.swift').includes('AIWorkspaceSidebar(') &&
  read(android + 'ui/screen/AiScreen.kt').includes('AiWorkspaceSidebar('), 'Sidebar on iOS and Android');
for (const lang of ['de', 'en']) {
  assert(read(`${ios}${lang}.lproj/Localizable.strings`).includes('"ai.sidebar.limit.assistants"'), `iOS ${lang} strings`);
}
for (const dir of ['values', 'values-de']) {
  assert(read(`androidApp/src/main/res/${dir}/strings.xml`).includes('name="ai_sidebar_limit_assistants"'), `Android ${dir} strings`);
}
console.log('AI workspace: pure limits (3/10/50 projects, 1/5/20 assistants, owner/crew unlimited), server-only storage, server-side instructions, sidebar on both apps. Not runtime or visual acceptance.');
