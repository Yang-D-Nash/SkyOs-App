// Static source contracts only. No app execution, screenshots, requests or functional tests.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = file => readFileSync(new URL(`../${file}`, import.meta.url), 'utf8');
const swift = 'Skydown App/Views/AI/';
const android = 'androidApp/src/main/java/com/nash/skyos/ui/';
for (const file of [swift + 'PromptStageHeader.swift', swift + 'PromptStarterConfirmation.swift',
  android + 'component/PromptStageHeader.kt', android + 'component/PromptStarterConfirmation.kt']) {
  const source = read(file);
  assert(source.split('\n').length <= 180, `Prompt leaf grows beyond focused responsibility: ${file}`);
  assert(!/Firebase|URLSession|httpsCallable|addSnapshotListener|repeatForever|infiniteRepeatable|Timer\./.test(source),
    `Prompt presentation must stay local and bounded: ${file}`);
}
const sh = read(swift + 'PromptStageHeader.swift');
const kh = read(android + 'component/PromptStageHeader.kt');
assert(sh.includes('width: 52, height: 52') && kh.includes('size(52.dp)'), 'Brand medallion size mismatch');
assert(sh.includes('accessibilityReduceMotion') && kh.includes('rememberSkydownReduceMotion'), 'Optional sections need motion fallback');
assert(sh.includes('scaledToFit') && kh.includes('ContentScale.Fit'), 'Keep original logo proportions');
for (const [file, marker, agent] of [
  [swift + 'AIView.swift', 'private struct AIPromptComposerSheet', false],
  [swift + 'AgentView.swift', 'private struct AgentPromptComposerSheet', true],
  [android + 'screen/AiScreen.kt', 'private fun AiPromptComposerSheet(', false],
  [android + 'screen/AgentScreen.kt', 'private fun AgentPromptComposerSheet(', true],
]) {
  const source = read(file).split(marker)[1]?.split(file.endsWith('.swift') ? '\nprivate struct ' : '\n@Composable')[0];
  assert(source, `Missing composer: ${file}`);
  assert(source.includes('pendingStarter') && source.includes('PromptStarterConfirmation'), `Missing local draft protection: ${file}`);
  const afterHeader = source.slice(source.indexOf('PromptSheetHeader') >= 0 ? source.indexOf('PromptSheetHeader') : source.indexOf('PromptStageHeader'));
  assert(afterHeader.includes('PromptOptionalSection'), `Missing deliberate optional detail: ${file}`);
  const field = afterHeader.indexOf(file.endsWith('.swift') ? 'TextField(' : 'SkydownPremiumTextField(');
  assert(field >= 0 && field < afterHeader.indexOf('PromptOptionalSection'), `Draft must precede optional inspiration: ${file}`);
  if (agent) {
    const settings = afterHeader.indexOf(file.endsWith('.swift') ? 'agentSettingsDropdownRows' : 'AgentModeMenu(');
    assert(settings >= 0 && settings < field, `Keep execution mode visible before draft: ${file}`);
  }
}
for (const file of [swift + 'PromptStarterConfirmation.swift', android + 'component/PromptStarterConfirmation.kt']) {
  const source = read(file);
  assert(!/onSend\s*\(|submitPrompt|generateContent/.test(source), 'Starter confirmation must not execute a request');
  assert(source.includes('canReplace'), 'Busy guard must protect replacement');
}
assert(read(android + 'screen/AiScreen.kt').includes('text = stringResource(R.string.prompt_starter_apply)'),
  'Choosing a template must not be labelled as generating or starting a request');
assert(read('Skydown App/Utilities/Design/SkydownBrandActionButton.swift').includes('prompt.starter.hint'),
  'Starter selection needs a non-execution explanation');
console.log('Prompt source contracts: local brand/optional sections, input order, visible Agent mode and draft-replacement confirmation present. Not runtime, accessibility or visual acceptance.');
