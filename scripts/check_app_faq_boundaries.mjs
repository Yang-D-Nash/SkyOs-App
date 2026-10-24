// Static contract only, no UI execution, model, database or network.
import {readFileSync} from 'node:fs';
const read = path => readFileSync(new URL(`../${path}`, import.meta.url), 'utf8');
const catalog = JSON.parse(read('functions/src/help/app-faq.json'));
const failures = [];
for (const path of ['Skydown App/Views/Support/AppFAQView.swift',
  'Skydown App/Models/Help/AppFAQEntry.swift',
  'androidApp/src/main/java/com/nash/skyos/ui/help/AppFAQDialog.kt',
  'androidApp/src/main/java/com/nash/skyos/ui/help/AppFAQEntry.kt']) {
  const source = read(path);
  if (/Firebase|httpsCallable|URLSession|skydownAgent|generateAiText|triggerWorkflowAutomation/.test(source)) {
    failures.push(`${path}: curated help must remain local, not invoke paid/network services`);
  }
}
if (!read('functions/index.js').includes('require("./src/help/faq-knowledge").faqPrompt()')) failures.push('Backend FAQ source not connected');
for (const id of ['chat_privacy', 'ai_limits', 'orders', 'support', 'notification']) {
  if (!catalog.entries.some(entry => entry.id === id)) failures.push(`Missing safety FAQ: ${id}`);
}
if (failures.length) { process.stderr.write(failures.join('\n') + '\n'); process.exitCode = 1; }
else console.log('FAQ offline/source boundaries OK. Not UI, answer quality or legal acceptance.');
