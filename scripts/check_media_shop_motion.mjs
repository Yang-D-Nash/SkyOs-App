// Targeted presentation contracts, not native navigation/gesture or payment acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = path => readFileSync(new URL(`../${path}`, import.meta.url), 'utf8');
const ios = read('Skydown App/Views/Music/MusicPreviewTrackRow.swift');
const android = read('androidApp/src/main/java/com/nash/skyos/ui/component/MusicPreviewSongRow.kt');
assert(ios.includes('if !reduceMotion') && android.includes('buffering && !reduceMotion'),
  'Buffering must retain its text/action without a spinner under reduced motion');
assert(ios.includes('"pause.fill"') && android.includes('requested && !paused -> Icons.Default.Pause') &&
  !android.includes('Icons.Default.Stop'), 'Buffering action is pause, not an unrelated stop affordance');
const iosBar = read('Skydown App/Views/Music/MusicActivePreviewBar.swift');
const androidBar = read('androidApp/src/main/java/com/nash/skyos/ui/component/ActiveMusicPreviewTransport.kt');
assert(iosBar.includes('animatesLayout: false') && androidBar.includes('animatesLayout = false'),
  'Active transport owns the row layout transition');
for (const code of [ios, android, iosBar, androidBar]) {
  assert(!/repeatForever|infiniteRepeatable|Task\.sleep|httpsCallable|Firestore|setTimeout/.test(code),
    'Presentation must not add waits, ambient loops or persistence');
}
const feedback = read('Skydown App/Views/Shop/MerchCartAddFeedback.swift');
assert(feedback.includes('reduceMotion ? nil : SkydownMotion.statusTransition') &&
  !feedback.includes('.transition(.opacity)'), 'Cart feedback changes layout without crossfading actionable branches');
assert(feedback.includes('case .idle, .adding:') && feedback.includes('case .added:') &&
  feedback.includes('case .failed(let message):'), 'Feedback follows actual addition state, not an invented purchase');
const detail = read('androidApp/src/main/java/com/nash/skyos/ui/screen/ShopScreen.kt');
assert(detail.includes('durationMillis = com.nash.skyos.ui.component.SkydownMotionTokens.statusEnterDurationMillis'),
  'Shop addition shares the status rhythm');
assert(!/AnimatedContent|Crossfade/.test(read('androidApp/src/main/java/com/nash/skyos/ui/component/MerchCartAddFeedback.kt')),
  'Do not retain two actionable shop states for a decorative crossfade');
console.log('Media/shop motion: finite state feedback, current actions and reduced-motion handling. Not visual parity or flow acceptance.');
