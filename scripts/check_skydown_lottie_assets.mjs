// Static resource contract only. Does not run players, native tests or profiling.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';

const read = path => readFileSync(new URL(`../${path}`, import.meta.url), 'utf8');
const names = ['horizon', 'signal', 'pending', 'confirmation', 'guidance', 'attention'];
let totalBytes = 0;
for (const name of names) {
  const file = `skydown_${name}.json`;
  const ios = read(`Skydown App/Resources/Motion/${file}`);
  const android = read(`androidApp/src/main/res/raw/${file}`);
  assert.equal(ios, android, `${file}: both native players need identical artwork`);
  totalBytes += Buffer.byteLength(ios);
  const data = JSON.parse(ios);
  assert.equal(data.fr, 30, `${file}: bounded frame rate`);
  assert(data.op > data.ip && data.op / data.fr <= 2, `${file}: short cue`);
  assert(data.w <= 480 && data.h <= 120, `${file}: bounded canvas`);
  assert.deepEqual(data.assets, [], `${file}: no remote/raster assets`);
  assert(data.layers.length > 0 && data.layers.length <= 7, `${file}: layer budget`);
  assert(data.layers.every(layer => layer.ty === 4), `${file}: vector shapes only`);
  assert(data.markers.some(marker => marker.cm === 'reduced motion'), `${file}: rest marker`);
  function inspect(value) {
    if (!value || typeof value !== 'object') return;
    assert(!Object.hasOwn(value, 'masksProperties'), `${file}: avoid masks`);
    assert(!Object.hasOwn(value, 'ef'), `${file}: avoid effect stacks`);
    // Numeric x/y arrays are Bezier easing, whereas expression x is JavaScript text.
    assert(typeof value.x !== 'string', `${file}: no expressions`);
    assert(!['gf', 'gs', 'mm', 'rp'].includes(value.ty), `${file}: simple cross-platform shapes`);
    for (const child of Object.values(value)) inspect(child);
  }
  inspect(data);
  assert(!/https?:|data:|base64|\.png|\.jpg/.test(ios), `${file}: no network payloads`);
}
assert(totalBytes < 24_576, 'Artwork total must stay under 24 KiB per platform');
const swift = read('Skydown App/Utilities/Design/SkydownLottieAccent.swift');
const kotlin = read('androidApp/src/main/java/com/nash/skyos/ui/component/SkydownLottieAccent.kt');
for (const source of [swift, kotlin]) {
  assert(!/https?:|URLSession|Firebase|Firestore|httpsCallable|Task\.sleep|delay\(/.test(source),
    'Animation components must not add remote IO, business writes or delays');
  assert(source.split('\n').length <= 230, 'Keep the animation adapter focused');
}
assert(swift.includes('accessibilityReduceMotion') && swift.includes('scenePhase') &&
  swift.includes('dismantleUIView') && swift.includes('isLowPowerModeEnabled'), 'iOS lifecycle policy');
assert(kotlin.includes('rememberSkydownReduceMotion') && kotlin.includes('rememberSkydownMotionEnvironment') &&
  kotlin.includes('boundsInWindow'), 'Android lifecycle/viewport policy');
assert(swift.includes('visible: appeared && intersectsViewport') &&
  swift.includes('foreground: scenePhase == .active, suppressed: reduceMotion || lowPower') &&
  kotlin.includes('foreground = environment.foreground') &&
  kotlin.includes('suppressed = reduceMotion || environment.lowPower'),
  'Visibility/background pauses are separate from static energy/accessibility alternatives');
assert(swift.includes('coordinator.policy.decide') && swift.includes('coordinator.suppressedProgress = view.currentProgress') &&
  swift.includes('coordinator.playbackGeneration == generation') &&
  kotlin.includes('key(cue)') && kotlin.includes('policy.decide(') && kotlin.includes('restartOnPlay = false') &&
  kotlin.includes('decision.action == SkydownLottiePlaybackAction.Pause && restDisplayed'),
  'Cue lifetimes, finite consumption and retained pause/rest phase use the production playback policies');
assert(swift.includes('view.play(fromProgress: 0,') && swift.includes('toProgress: 1, loopMode: kind.repeats ? .loop : .playOnce'),
  'Resume retains the full authored loop interval; Lottie owns the current-frame offset');
assert(swift.includes('kind == .horizon ? .scaleToFill : .scaleAspectFit') &&
  kotlin.includes('cue == SkydownLottieCue.Horizon) ContentScale.FillBounds else ContentScale.Fit'),
  'Only the abstract Horizon band fills its scene width; status symbols retain their proportions');
for (const path of ['Skydown App/Utilities/Design/SkydownLottiePlaybackPolicy.swift',
  'androidApp/src/main/java/com/nash/skyos/ui/model/SkydownLottiePlaybackPolicy.kt']) {
  const policy = read(path);
  assert(!/import (SwiftUI|UIKit|Lottie|android\.|androidx\.)|Firebase|Firestore|URLSession/.test(policy),
    'Playback decisions remain independently testable without SDKs or providers');
}
assert(swift.includes('.accessibilityHidden(true)') && swift.includes('.allowsHitTesting(false)') &&
  kotlin.includes('clearAndSetSemantics'), 'Decorations do not replace native semantics');
assert(read('androidApp/build.gradle.kts').includes('com.airbnb.android:lottie-compose:6.7.1'), 'Pinned Android runtime');
assert(read('Skydown App.xcodeproj/project.pbxproj').includes('version = 4.6.1;'), 'Pinned iOS runtime');
for (const path of ['Skydown App/Resources/LottieRuntimeNotices.txt',
  'androidApp/src/main/assets/lottie_runtime_notices.txt']) {
  assert(read(path).includes('Apache License'), 'Bundle runtime license text');
}
const swiftCart = read('Skydown App/Views/Shop/MerchCartAddFeedback.swift');
const kotlinCart = read('androidApp/src/main/java/com/nash/skyos/ui/component/MerchCartAddFeedback.kt');
assert(swiftCart.includes('case .added:') && swiftCart.includes('kind: .confirmation') &&
  kotlinCart.includes('MerchCartAddState.Added ->') && kotlinCart.includes('SkydownLottieCue.Confirmation'),
  'Cart confirmation follows added state, not payment inference');
assert(swift.includes('self == .signal || self == .pending') && kotlin.includes('this == Signal || this == Pending'),
  'Only actual activity cues may repeat; guidance and confirmation play once');
const iosTour = read('Skydown App/Views/Support/GuidedToolsTour.swift');
const androidTour = read('androidApp/src/main/java/com/nash/skyos/ui/help/GuidedToolsTour.kt');
assert(iosTour.includes('kind: tour.step == GuidedToolsTour.doneStep ? .confirmation : .guidance') &&
  androidTour.includes('if (step == GuidedToolsTour.DONE_STEP) SkydownLottieCue.Confirmation else SkydownLottieCue.Guidance'),
  'Tour confirmation is only completion of the local practice');
const iosAI = read('Skydown App/Views/AI/AIRequestStatusCard.swift');
const androidAI = read('androidApp/src/main/java/com/nash/skyos/ui/component/AiRequestStatus.kt');
const iosPanel = read('Skydown App/Utilities/Design/SkydownStatePanel.swift');
const androidPanel = read('androidApp/src/main/java/com/nash/skyos/ui/component/SkydownPremiumControls.kt');
const iosNotice = read('Skydown App/Views/AI/AIRequestStatusNotice.swift');
const androidNotice = read('androidApp/src/main/java/com/nash/skyos/ui/component/AiRequestStatusNotice.kt');
const iosNoticePolicy = read('Skydown App/Utilities/Design/AIRequestNoticePresentation.swift');
const androidNoticePolicy = read('androidApp/src/main/java/com/nash/skyos/ui/model/AiRequestNoticePresentation.kt');
assert(iosAI.includes('AIRequestStatusNotice(title: feedback.title') && iosAI.includes('loading: feedback.loading') &&
  androidAI.includes('AiRequestStatusNotice(') && androidAI.includes('loading = feedback.loading'),
  'Compact AI status consumes the original loading truth and full feedback copy');
// Current form also suppresses the decoration under Reduce Motion; the opt-in, loading-only contract is unchanged.
assert(iosPanel.includes('activityIndicator: AnyView? = nil') &&
  /if isLoading,(?: !reduceMotion,)? let activityIndicator/.test(iosPanel) &&
  androidPanel.includes('activityIndicator: (@Composable () -> Unit)? = null') &&
  (androidPanel.includes('if (loading && activityIndicator != null)') ||
    androidPanel.includes('val showActivityArtwork = loading && !reduceMotion && activityIndicator != null')),
  'Generic panels keep opt-in, loading-only decoration');
assert(iosPanel.includes('if isLoading, !reduceMotion, let activityIndicator') &&
  androidPanel.includes('if (showActivityArtwork) activityIndicator?.invoke()'),
  'Loading decoration is suppressed under Reduce Motion on both platforms');
// Same contract; the current form additionally drops the decoration under Reduce Motion (static symbol instead).
assert(iosPanel.includes('statusIndicator: AnyView? = nil') &&
  /else if !isLoading,(?: !reduceMotion,)? let statusIndicator/.test(iosPanel) &&
  androidPanel.includes('statusIndicator: (@Composable () -> Unit)? = null') &&
  /else if \(!loading &&(?: !reduceMotion &&)? statusIndicator != null\)/.test(androidPanel) &&
  androidPanel.includes('loading = loading && !showActivityArtwork'),
  'Nonloading status decoration is optional and never replaces loading truth');
assert(iosNotice.includes('case .attention: SkydownLottieAccent(kind: .attention') &&
  androidNotice.includes('Activity.Attention -> SkydownLottieCue.Attention') &&
  iosNoticePolicy.includes('failed ? .attention') && androidNoticePolicy.includes('failed -> Activity.Attention') &&
  swiftCart.includes('kind: .attention') &&
  kotlinCart.includes('SkydownLottieCue.Attention'), 'Attention is bound to actual error feedback');
assert(iosNoticePolicy.includes('loading && !warning && !failed && !needsApproval') &&
  androidNoticePolicy.includes('loading && !warning && !failed && !needsApproval') &&
  iosNotice.includes('Text(message)') && androidNotice.includes('!presentation.allowsDetailsCollapse || expanded') &&
  !/lineLimit|maxLines|TextOverflow/.test(iosNotice + androidNotice),
  'Only redundant neutral working detail collapses; critical explanation stays complete');
assert(!/\.confirmation|Cue.Confirmation/.test(iosNotice + androidNotice) &&
  iosAI.includes('.id(phaseKey + feedback.title)') && androidAI.includes('key(phase)'),
  'AI results have no decorative success proof; phase changes reset notice presentation');
for (const [root, notice] of [
  ['Skydown App/Views/Chat/DirectChatConversationState.swift', 'busy ? .pending : failed ? .attention : .guidance'],
  ['androidApp/src/main/java/com/nash/skyos/ui/component/DirectChatConversationState.kt', 'if (busy) SkydownLottieCue.Pending else if (failed)'],
]) assert(read(root).includes(notice), 'Empty-chat state must prioritize actual loading over guidance');
for (const path of ['Skydown App/Views/AI/AIReplyActivityIndicator.swift',
  'androidApp/src/main/java/com/nash/skyos/ui/component/AiReplyActivityIndicator.kt']) {
  const reply = read(path);
  assert(/active: activity.animates|active = activity.animates/.test(reply) &&
    !/\.confirmation|Cue.Confirmation|repeatForever|infiniteRepeatable|Timer|Task\.sleep|httpsCallable/.test(reply),
    'Reply accents follow tested stream activity, not a saved record or fabricated completion');
}
for (const path of ['Skydown App/Utilities/Design/AIReplyActivityPresentation.swift',
  'androidApp/src/main/java/com/nash/skyos/ui/model/AiReplyActivityPresentation.kt',
  'Skydown App/Utilities/Design/AIRequestNoticePresentation.swift',
  'androidApp/src/main/java/com/nash/skyos/ui/model/AiRequestNoticePresentation.kt']) {
  assert(!/import (SwiftUI|UIKit|Lottie|android\.|androidx\.)|Firebase|Firestore|URLSession/.test(read(path)),
    'Conversation presentation decisions are independently testable without SDK or IO');
}
assert(read('Skydown App/Views/AI/AgentView.swift').includes('if !isUser, !message.isStreaming, message.resultType != .progress,') &&
  read('Skydown App/Views/AI/AgentView.swift').includes('if !isUser && !message.isStreaming {\n                        HStack') &&
  read('androidApp/src/main/java/com/nash/skyos/ui/screen/AgentScreen.kt').includes('!isUser && !message.isStreaming && hasContinuationPayload'),
  'Agent follow-on action groups must not treat a partial stream as a finished result');
for (const file of ['MusicFocusWork']) {
  const row = read(`Skydown App/Views/Music/${file}.swift`);
  assert(row.includes('MusicPreviewActivityIndicator(activity: activity, colorScheme: colorScheme)') &&
    row.includes('.resolve(requested: isRequested, playing: isPlaying, paused: isPaused, failed: needsRetry)'),
    `${file}: actual activity delegates to the fixed shared slot and its complete state policy`);
  assert(!row.includes('ProgressView(') && !row.includes('font(.system(size: 8'),
    `${file}: transport remains a readable action rather than a spinner over a tiny pause icon`);
}
for (const file of ['MusicFocusWork']) {
  const row = read(`androidApp/src/main/java/com/nash/skyos/ui/component/${file}.kt`);
  assert(row.includes('if (hasPreview) MusicPreviewActivityIndicator(activity)') &&
    row.includes('MusicPreviewActivityPresentation.resolve(') && row.includes('requested = requested') &&
    row.includes('playing = playing') && row.includes('paused = paused') && row.includes('failed = failed'),
    `${file}: complete actual activity delegates to the same fixed helper instead of a second signal-only decision`);
  assert(!row.includes('CircularProgressIndicator('), `${file}: activity does not obscure its transport action`);
}
const iosActivity = read('Skydown App/Views/Music/MusicPreviewActivityIndicator.swift');
const androidActivity = read('androidApp/src/main/java/com/nash/skyos/ui/component/MusicPreviewActivityIndicator.kt');
assert(iosActivity.includes('.frame(width: SkydownLottieTokens.signalWidth, height: SkydownLottieTokens.signalHeight)') &&
  androidActivity.includes('size(width = SkydownLottieTokens.signalWidth.dp') &&
  read('Skydown App/Views/Music/MusicPreviewTrackRow.swift').includes('MusicPreviewActivityIndicator(') &&
  read('androidApp/src/main/java/com/nash/skyos/ui/component/MusicPreviewSongRow.kt').includes('MusicPreviewActivityIndicator('),
  'Compact rows retain a fixed delegated activity footprint');
assert(swiftCart.includes('active: confirmationPolicy.allowsAnimation(isAdded: true)') &&
  swiftCart.includes('.onDisappear { confirmationPolicy.disappear() }') &&
  kotlinCart.includes('active = confirmationPolicy.allowsAnimation(isAdded = true)') &&
  kotlinCart.includes('MerchCartConfirmationPolicy().appear(state == MerchCartAddState.Added)'),
  'Restored Added feedback is static; motion must be armed by the local presentation sequence');
const horizon = JSON.parse(read('Skydown App/Resources/Motion/skydown_horizon.json'));
assert(horizon.layers.some(layer => layer.nm === 'Near reflection') &&
  horizon.layers.find(layer => layer.nm === 'Lens traveller')?.ks.o.k.at(-1)?.s[0] === 0,
  'Finite horizon depth rests without a permanent moving/bright traveller');
for (const file of ['Skydown App/Views/Home/HomeBrandSignature.swift',
  'androidApp/src/main/java/com/nash/skyos/ui/screen/HomeBrandSignature.kt']) {
  const signature = read(file);
  assert(signature.includes('HomeOpeningSceneTokens.markHeight / 2') && /\.horizon|\.Horizon/.test(signature) &&
    !/repeatForever|infiniteRepeatable|Timer|URLSession|httpsCallable/.test(signature),
    'Home signature uses bounded, finite light below the mark, without new waits or IO');
}
assert(iosTour.includes('.id("\\(tour.session):\\(tour.step)")') && androidTour.includes('key(GuidedToolsTour.request, step)'),
  'Tour cues replay for actual step/session changes, not ordinary text recomposition');
console.log(`Skydown Lottie: ${names.length} identical bundled vectors, ${totalBytes} bytes/platform; targeted source policies. Not rendering/performance acceptance.`);
