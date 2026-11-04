// Focused source inspection; not a native visual/gesture/session acceptance test.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const swift = 'Skydown App/Views/';
const kotlin = 'androidApp/src/main/java/com/nash/skyos/ui/';
const home = read(swift + 'Home/HomeProductivityOverviewSection.swift');
const androidHome = read(kotlin + 'screen/HomeScreen.kt');
assert(home.includes('HomeCaptureShortcuts(') && androidHome.includes('HomeCaptureShortcuts(onCreateReminder, onCreateTask, onCreateNote)'), 'Shortcuts must invoke existing capture paths');
const settings = read(swift + 'Settings/SettingsView.swift');
const androidSettings = read(kotlin + 'screen/SettingsScreen.kt');
for (const [root, leaf] of [[settings, read(swift + 'Settings/SettingsPersonalNavigation.swift')],
    [androidSettings, read(kotlin + 'component/SettingsPersonalNavigation.kt')]]) {
  assert(root.includes('SettingsPersonalNavigation('), 'Wire the personal settings navigation');
  for (const destination of ['profile', 'membership', 'notifications', 'appearance', 'help']) {
    assert(leaf.toLowerCase().includes(destination), `Retain personal destination ${destination}`);
  }
}
const ai = read(swift + 'AI/AIView.swift');
const androidAI = read(kotlin + 'screen/AiScreen.kt');
assert(ai.includes('AIRevenueUsageCard(usage: usage') && androidAI.includes('AiRevenueUsageCard(usage, uiState.planLabel)'), 'Actual quota/details cards must remain reachable, not dead definitions');
assert(ai.includes('AIQuotaExceptionNotice(usage: usage') && androidAI.includes('AiQuotaExceptionNotice(usage,'), 'Exceptional quota/reset/retry notices cannot be buried with optional details');
assert(ai.includes('pendingDeleteContext') && ai.includes('target.allows(current: historyActionContext') &&
  androidAI.includes('pendingDeleteContext') && androidAI.includes('pending.allows(current, latest.botPhase.isBusy)'),
  'Conversation deletion remains contextual, confirmed and rechecked against the current account/session');
assert(ai.includes('pendingMembershipSessionIdentity') && ai.includes('configuredUsageObservationKey == sessionObservationKey') &&
  androidAI.includes('usageSheetContext == currentUsageContext()'), 'Usage presentation and deferred membership actions stay bound to their originating account context');
for (const [root, stage] of [[read(swift + 'Cart/SubView/MerchandiseDetailView.swift'), read(swift + 'Shop/MerchSpatialStage.swift')],
    [read(kotlin + 'component/MerchProductHero.kt'), read(kotlin + 'component/MerchSpatialStage.kt')]]) {
  assert(root.includes('MerchSpatialStage('), 'Wire spatial staging around existing product images');
  assert(!/Firebase|URLSession|httpsCallable|repeatForever|infiniteRepeatable|Timer\(/.test(stage), 'Decoration cannot add IO or idle loops');
}
const image = read(swift + 'Cart/SubView/MerchImageInspector.swift');
const androidImage = read(kotlin + 'component/MerchImageInspector.kt');
assert(image.includes('scroll.maximumZoomScale = 4') && image.includes('scrollView.panGestureRecognizer.isEnabled = scrollView.zoomScale > 1.01') &&
  androidImage.includes('coerceIn(1f, 4f)') && androidImage.includes('canPan = { scale > 1.01f }'), 'Bound zoom and leave original-size paging available');
assert(read(swift + 'Cart/SubView/MerchandiseDetailView.swift').includes('MerchImageInspector(image: image, isActive: isActive).id(urlString)') &&
  read(kotlin + 'screen/ShopScreen.kt').includes('MerchImageInspector('), 'Inspect the selected image, not an unbound demo');
console.log('Consumer spatial UX structure OK. No native visual, gesture, billing or session-runtime acceptance implied.');
