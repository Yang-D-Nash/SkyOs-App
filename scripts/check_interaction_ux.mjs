// Targeted structural review only; does not execute gestures, models, purchases or live IO.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const ios = 'Skydown App/Views/';
const android = 'androidApp/src/main/java/com/nash/skyos/ui/';
const nativeSettings = read(ios + 'Settings/SettingsView.swift');
const settings = read(android + 'screen/SettingsScreen.kt');
assert(nativeSettings.includes('SettingsPersonalMenu(') && settings.includes('SettingsPersonalMenu('), 'Settings sections stay reachable from the app bar');
assert(nativeSettings.includes('settings.personal.content') && nativeSettings.includes('.id(authManager.currentSessionIdentity)') &&
  settings.includes('LaunchedEffect(ownerSessionEpoch, activeSettingsRootArea, personalRevealRequest)'), 'Settings content reveals and scroll resets must be session-scoped');
assert(settings.includes('personalRevealRequest != lastHandledPersonalReveal'), 'Only explicit section reveals jump to content; role returns reset to top');
const ai = read(ios + 'AI/AIView.swift');
const androidAI = read(android + 'screen/AiScreen.kt');
assert(ai.includes('ai.thread.next_draft.placeholder') && androidAI.includes('R.string.ai_thread_next_draft_placeholder') &&
  ai.includes('ai.composer.new_chat_hint') && androidAI.includes('R.string.ai_composer_new_chat_hint'), 'Distinguish next draft from expanded new-chat composer');
assert(ai.includes('onStop: viewModel.stopResponse') && androidAI.includes('onStop = viewModel::stopResponse'), 'Keep explicit stop callback in the follow-up composer');
const gallery = read(ios + 'Cart/SubView/MerchandiseDetailView.swift');
const androidGallery = read(android + 'screen/ShopScreen.kt');
assert(gallery.includes('MerchGalleryNavigation(') && androidGallery.includes('MerchGalleryNavigation('), 'Provide image navigation outside the zoomed photograph');
assert(gallery.includes('MerchInspectionControls(') || read(ios + 'Cart/SubView/MerchImageInspector.swift').includes('MerchInspectionControls('), 'Native zoom level/actions are actual controls');
assert(androidGallery.includes('onDismiss = { inspectedPage ->') && androidGallery.includes('pagerState.scrollToPage(inspectedPage)'), 'Return the inspected Android image to the product pager');
for (const path of [ios + 'Cart/SubView/MerchInspectionControls.swift', android + 'component/MerchInspectionControls.kt']) {
  const source = read(path);
  assert(source.includes('scale * 100') && !/repeatForever|infiniteRepeatable|Timer\(/.test(source), 'Zoom percentage reflects actual scale, never a fake loading percentage');
}
const artist = read(ios + 'Music/ArtistPageView.swift');
assert(artist.indexOf('studioContactActions\n') >= 0 && artist.indexOf('studioContactActions\n') < artist.indexOf('studioPriceListCard\n'), 'Studio contact comes before the service list');
console.log('Interaction UX source contracts OK. Native visual, gesture, session and draft-runtime acceptance remain separate.');
