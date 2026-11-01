import assert from 'node:assert/strict';
import {findLegacyActionFeedback} from '../check_native_action_wrappers.mjs';

const fixtures = [
    ['direct wrapper', 'SkydownBrandActionButton(title: "Save", action: save)\n.skydownInteractiveFeedback()', 1],
    ['other modifiers', 'SkydownBrandActionButton(title: "(", action: save)\n.disabled(true)\n.skydownInteractiveFeedback()', 1],
    ['trailing closure', 'SkydownBrandActionButton(title: "Save") { if ready { save() } }\n.skydownInteractiveFeedback()', 1],
    ['modifier closure', 'SkydownBrandActionButton(title: "Save", action: save).overlay { Text(".") }.skydownInteractiveFeedback()', 1],
    ['named trailing closure', 'SkydownBrandActionButton(title: "Save") { save() } label: { Text("Save") }.skydownInteractiveFeedback()', 1],
    ['comments', '// SkydownBrandActionButton().skydownInteractiveFeedback()\n/* nested /* SkydownBrandActionButton() */ .skydownInteractiveFeedback() */', 0],
    ['ordinary string', 'let text = "SkydownBrandActionButton().skydownInteractiveFeedback()"', 0],
    ['raw string', 'let text = #"SkydownBrandActionButton(title: "nested").skydownInteractiveFeedback()"#', 0],
    ['multiline string', 'let text = """\nSkydownBrandActionButton().skydownInteractiveFeedback()\n"""', 0],
    ['interpolated string', String.raw`let text = "\(render("SkydownBrandActionButton().skydownInteractiveFeedback()"))"`, 0],
    ['unrelated native button', 'SkydownBrandActionButton(title: "Save", action: save)\nButton(action: cancel) { Text("Cancel") }.skydownInteractiveFeedback()', 0],
    ['unrelated parent gesture', 'VStack { SkydownBrandActionButton(title: "Save", action: save) }.skydownInteractiveFeedback()', 0],
    ['style override is not gesture', 'SkydownBrandActionButton(title: "Save", action: save).skydownTactileAction()', 0],
    ['inner unrelated gesture', 'SkydownBrandActionButton(title: "Save", action: { render(Button(action: {}) {}.skydownInteractiveFeedback()) })', 0],
];
for (const [name, source, count] of fixtures) assert.equal(findLegacyActionFeedback(source).length, count, name);
console.log(`${fixtures.length} local Swift-source scanner fixtures passed; no native app interactions were run.`);
