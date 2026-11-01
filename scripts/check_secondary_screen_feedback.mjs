// Focused UI source inspection only, not visual, runtime, permission or persistence acceptance.
import {readFileSync} from 'node:fs';
const read = file => readFileSync(new URL(`../${file}`, import.meta.url), 'utf8');
const home = read('Skydown App/Views/Home/HomeProductivityOverviewSection.swift');
const androidHome = read('androidApp/src/main/java/com/nash/skyos/ui/screen/HomeScreen.kt');
if (!home.includes('hasNoProductivitySignals && !hasRecoveryNotice') ||
    !androidHome.includes('hasNoProductivitySignals && !syncPaused && recoverableError.isNullOrBlank()')) {
  throw Error('Known Home sync failures must not present the first-use empty prompt');
}
for (const file of ['Skydown App/Views/Home/HomeProductivityOverviewSection.swift',
  'androidApp/src/main/java/com/nash/skyos/ui/screen/HomeScreen.kt']) {
  if (/home[._]productivity[._]collapse_summary/.test(read(file))) throw Error(`Technical R/T/N expand label returned: ${file}`);
}
for (const file of ['Skydown App/Views/Profile/ProfileView.swift',
  'androidApp/src/main/java/com/nash/skyos/ui/screen/ProfileScreen.kt']) {
  if (!read(file).includes('profileFeedback')) throw Error(`Explicit profile acknowledgement missing: ${file}`);
}
for (const file of ['Skydown App/Views/Settings/AppNotificationCenterView.swift',
  'androidApp/src/main/java/com/nash/skyos/ui/screen/AppNotificationFeature.kt']) {
  if (!read(file).includes('hasUnsavedPreferences')) throw Error(`Notification selection/save distinction missing: ${file}`);
}
const leaf = read('androidApp/src/main/java/com/nash/skyos/ui/component/HomeOperationalFeedback.kt');
if (leaf.split('\n').length > 100 || /import com\.google\.firebase|invokeCallable|URLSession|repeatForever|infiniteRepeatable/.test(leaf)) {
  throw Error('Home operational feedback must remain focused presentation');
}
console.log('Secondary-screen feedback: focused Home/profile/notification source contracts present. Not visual/runtime acceptance.');
