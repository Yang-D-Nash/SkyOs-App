import {readFileSync} from 'node:fs';
import {execFileSync} from 'node:child_process';
import {fileURLToPath} from 'node:url';
const root = fileURLToPath(new URL('../',import.meta.url));
execFileSync(process.execPath,['scripts/generate_app_faq.mjs','--check'],{cwd:root,stdio:'pipe'});
for (const name of ['Skydown App/Views/Support/AppQuickStartView.swift','androidApp/src/main/java/com/nash/skyos/ui/help/AppQuickStart.kt',
  'Skydown App/Views/Support/GuidedToolsTour.swift','androidApp/src/main/java/com/nash/skyos/ui/help/GuidedToolsTour.kt',
  'Skydown App/Views/Support/GuidedToolsPractice.swift','androidApp/src/main/java/com/nash/skyos/ui/help/GuidedToolsPractice.kt',
  'Skydown App/Views/Support/TourVisuals.swift','androidApp/src/main/java/com/nash/skyos/ui/help/TourVisuals.kt']) {
  const code = readFileSync(root+name,'utf8');
  if (code.split('\n').length>160 || /^import (Firebase|com\.google\.firebase)/m.test(code) || /httpsCallable\s*\(|Analytics\.|requestAuthorization\s*\(/.test(code)) throw Error('Quick start boundary: '+name);
  if (name.includes('GuidedToolsPractice') && /AppContainer|URLSession|UserDefaults|SharedPreferences|aiChatService|agentChatService|viewModel\.|sendMessage\s*\(|startWorkflow\s*\(/.test(code)) {
    throw Error('Practice drafts must not bind production data or execution: '+name);
  }
}
const swiftShell = readFileSync(root+'Skydown App/Views/MainTabView.swift','utf8');
const swiftGuide = readFileSync(root+'Skydown App/Views/Support/AppQuickStartView.swift','utf8');
const androidGuide = readFileSync(root+'androidApp/src/main/java/com/nash/skyos/ui/help/AppQuickStart.kt','utf8');
if (!swiftGuide.includes('quickStartReadingPage(page, count: entries.count)') ||
    !androidGuide.includes('quickStartReadingPage(page, entries.size)') ||
    /entries\[page\]/.test(swiftGuide + androidGuide) ||
    !androidGuide.includes('if (reduceMotion) EnterTransition.None togetherWith ExitTransition.None')) {
  throw Error('Restored tour reading position must be clamped; reduced motion must suppress page fades');
}
const androidActions = readFileSync(root+'androidApp/src/main/java/com/nash/skyos/ui/component/AppTopBarSessionActions.kt','utf8');
const androidShell = readFileSync(root+'androidApp/src/main/java/com/nash/skyos/ui/SkydownApp.kt','utf8');
if (!swiftShell.includes('Label("App-Tour öffnen", systemImage: "questionmark.circle")') ||
    !androidActions.includes('DropdownMenuItem(text = { Text("App-Tour öffnen") }') ||
    swiftShell.includes('GlobalTourEntryBar()') || androidShell.includes('GlobalTourEntryBar()')) {
  throw Error('Tour entry belongs in existing navigation actions, not an additional shell bar');
}
console.log('Quick start: native offline catalogs/global entry aligned; bounded SDK-free presentation. Not a visual/device test.');
