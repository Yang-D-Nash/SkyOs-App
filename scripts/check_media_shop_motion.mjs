// Targeted presentation contracts, not native navigation/gesture or payment acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = path => readFileSync(new URL(`../${path}`, import.meta.url), 'utf8');
const ios = read('Skydown App/Views/Music/MusicPreviewTrackRow.swift');
const android = read('androidApp/src/main/java/com/nash/skyos/ui/component/MusicPreviewSongRow.kt');
const iosActivity = read('Skydown App/Views/Music/MusicPreviewActivityIndicator.swift');
const androidActivity = read('androidApp/src/main/java/com/nash/skyos/ui/component/MusicPreviewActivityIndicator.kt');
const iosPolicy = read('Skydown App/Utilities/Design/MusicPreviewActivityPresentation.swift');
const androidPolicy = read('androidApp/src/main/java/com/nash/skyos/ui/model/MusicPreviewActivityPresentation.kt');
assert(ios.includes('MusicPreviewActivityIndicator(') && android.includes('MusicPreviewActivityIndicator(') &&
  iosActivity.includes('case .pending: return .pending') && androidActivity.includes('Pending -> SkydownLottieCue.Pending') &&
  read('Skydown App/Utilities/Design/SkydownLottieAccent.swift').includes('suppressed: reduceMotion || lowPower') &&
  read('androidApp/src/main/java/com/nash/skyos/ui/component/SkydownLottieAccent.kt').includes('suppressed = reduceMotion || environment.lowPower') &&
  !/ProgressView|CircularProgressIndicator/.test(ios + android),
  'Buffering keeps text/action and a dedicated activity slot with a static reduced-motion alternative');
assert(iosPolicy.includes('case .signal, .pending: return "pause.fill"') &&
  androidActivity.includes('MusicPreviewActivityPresentation.Signal, MusicPreviewActivityPresentation.Pending -> Icons.Default.Pause') &&
  !android.includes('Icons.Default.Stop'), 'Buffering action is pause, not an unrelated stop affordance');
assert(iosPolicy.includes('if paused { return .paused }') && androidPolicy.includes('paused -> Paused') &&
  iosActivity.includes('.transaction { $0.animation = nil }') && !/Crossfade|AnimatedContent/.test(androidActivity),
  'Paused/error priorities and stable player replacement must not retain overlapping activity loops');
const iosBar = read('Skydown App/Views/Music/MusicActivePreviewBar.swift');
const androidBar = read('androidApp/src/main/java/com/nash/skyos/ui/component/ActiveMusicPreviewTransport.kt');
assert(iosBar.includes('animatesLayout: false') && androidBar.includes('animatesLayout = false'),
  'Active transport owns the row layout transition');
assert(iosBar.includes('reservesStatusSpace: true') && androidBar.includes('reservesStatusSpace = true') &&
  !androidBar.includes('animateContentSize'), 'Active transport reserves status height instead of resizing on every phase');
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
const purchaseBar = read('androidApp/src/main/java/com/nash/skyos/ui/component/MerchDetailPurchaseBar.kt');
assert(detail.includes('MerchDetailPurchaseBar(') &&
  purchaseBar.includes('.animateContentSize(skydownContentSizeRevealSpec(SkydownMotionTokens.statusEnterDurationMillis))') &&
  purchaseBar.includes('.heightIn(max = maximumHeight)') && purchaseBar.includes('.verticalScroll(rememberScrollState())'),
  'Fixed shop addition shares the reduced-motion-aware status rhythm and keeps overflow scrollable');
assert(!/AnimatedContent|Crossfade/.test(read('androidApp/src/main/java/com/nash/skyos/ui/component/MerchCartAddFeedback.kt')),
  'Do not retain two actionable shop states for a decorative crossfade');
console.log('Media/shop motion: finite state feedback, current actions and reduced-motion handling. Not visual parity or flow acceptance.');
