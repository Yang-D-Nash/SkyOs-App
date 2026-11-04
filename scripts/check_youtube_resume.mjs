// Targeted source/bundle contracts, not actual WebView origin, playback or provider acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = path => readFileSync(new URL(`../${path}`, import.meta.url), 'utf8');
const swift = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/';
for (const [path, budget] of [
  [swift + 'Models/Music/YouTubePlaybackCheckpoint.swift', 140],
  [swift + 'Models/Music/YouTubePlaybackActivity.swift', 60],
  [swift + 'Models/Music/YouTubeExternalNavigationPolicy.swift', 50],
  [android + 'ui/model/YouTubePlaybackCheckpoint.kt', 110],
  [android + 'ui/model/YouTubePlaybackSession.kt', 65],
  [android + 'ui/model/YouTubePlaybackMessage.kt', 90],
  [android + 'ui/model/YouTubePlaybackObservation.kt', 60],
  [android + 'ui/model/YouTubePlaybackActivity.kt', 60],
  [android + 'data/MediaPlaybackArbitrator.kt', 60],
  [android + 'ui/model/YouTubeExternalLinkPolicy.kt', 50],
]) {
  const source = read(path);
  assert(source.split('\n').length <= budget, `Keep YouTube state/decoder contracts focused: ${path}`);
  assert(!/import (?:SwiftUI|UIKit|WebKit|Firebase|android\.|androidx\.|com\.google\.firebase)|URLSession|httpsCallable/.test(source),
    `Checkpoint/validation must not initialize platform IO: ${path}`);
}
for (const [path, budget] of [
  [swift + 'Services/Music/YouTubeResumeCoordinator.swift', 250],
  [swift + 'Services/Music/YouTubeResumeNavigationDelegate.swift', 130],
  [swift + 'Services/Music/YouTubeResumePauseDeadline.swift', 60],
  [swift + 'Services/Music/YouTubeResumeDocument.swift', 70],
  [swift + 'Services/Music/YouTubeResumeCommands.swift', 60],
  [swift + 'Views/Music/SubView/YouTubeResumeSurface.swift', 140],
  [android + 'ui/component/YouTubeResumeController.kt', 220],
  [android + 'ui/component/YouTubeResumeWebPlayer.kt', 180],
  [android + 'ui/component/YouTubeExternalWindow.kt', 120],
]) assert(read(path).split('\n').length <= budget, `Keep native YouTube leaves bounded: ${path}`);
for (const name of ['youtube-resume.js', 'youtube-resume.html']) {
  const canonical = read(`shared/media/${name}`);
  for (const root of [swift + 'Resources/YouTube', 'androidApp/src/main/assets/youtube']) {
    assert.equal(read(`${root}/${name}`), canonical, `Native assets must match the tested shared wrapper: ${root}/${name}`);
  }
}
const script = read('shared/media/youtube-resume.js');
assert(script.includes('cueVideoById({ videoId: config.videoID, startSeconds: config.startSeconds })') &&
  script.includes('player.getCurrentTime()') && script.includes('player.getVideoUrl()') && script.includes('}, 1000)'),
  'Use official cue/current-time/current-video APIs and a finite active-player sampler');
assert(!/\.playVideo\s*\(|\.seekTo\s*\(|\.loadVideoBy(?:Id|Url)\s*\(/.test(script),
  'Restoring a checkpoint must not invoke a play/seek-to-autoplay API');
const coordinator = read(swift + 'Services/Music/YouTubeResumeCoordinator.swift');
assert(coordinator.includes('message.frameInfo.isMainFrame') && coordinator.includes('message.webView === webView') &&
  coordinator.includes('sender.protocol == "https"') && coordinator.includes('originVerified') &&
  coordinator.includes('closingLease') && coordinator.includes('closingRequest == nil'),
  'WK message, eval and close boundaries must retain origin/frame/view/lease fences');
const controller = read(android + 'ui/component/YouTubeResumeController.kt');
assert(controller.includes('WebViewCompat.addWebMessageListener(') && controller.includes('!isMainFrame') &&
  controller.includes('sourceOrigin.toString() != origin') && controller.includes('if (!verified)') &&
  !/addJavascriptInterface\s*\(/.test(controller), 'Android bridges may not grant arbitrary iframe JavascriptInterface access');
assert(coordinator.includes('!envelope.tracked || session.receive(') && controller.includes('YouTubePlaybackObservation('),
  'Foreign provider videos may coordinate playback but cannot overwrite the configured video checkpoint');
for (const source of [coordinator, controller]) {
  assert(source.includes('activity.beginPause(') && source.includes('activity.acknowledge(') &&
    source.includes('activity.observeAccepted(') && source.includes('nativeFailed'),
    'Native owners must apply correlated pause barriers, edge-only arbitration and visible manual recovery');
}
assert(script.includes('pausePending') && script.includes('if (ready) return;') &&
  script.includes('hasPlayed = false;') && script.includes('issuingPause'),
  'Provider pause latency, duplicate Ready and foreign-source returns need distinct guarded state');
const navigation = read(swift + 'Services/Music/YouTubeResumeNavigationDelegate.swift');
assert(navigation.includes('navigation === self.navigation') && navigation.includes('attempt == self.generation') &&
  navigation.includes('YouTubeExternalNavigationPolicy.destination(') &&
  coordinator.includes('self.session.accountRevision == expectedAccount'),
  'Queued native navigation/origin/loading reports must belong to the loaded navigation and account');
assert(controller.includes('arbitration.register(::pauseForTakeover)') &&
  controller.includes('registration?.close()') &&
  read(android + 'data/music/AndroidMusicPreviewPlayer.kt').includes('MediaPlaybackArbitrator.shared'),
  'YouTube/music handoffs must share a scoped arbiter and release their registration');
assert(read(swift + 'Services/App/AppServices.swift').includes('youTubePlaybackSession.bindAccounts(authManager.sessionIdentityChanges)'),
  'The RAM workspace must bind atomic account/login lifetimes');
assert(read(swift + 'Views/Music/SubView/ExternalVideoEmbedSurface.swift').includes('YouTubeResumePlayer(') &&
  read(android + 'ui/component/ExternalVideoWebPlayer.kt').includes('YouTubeWebPlayer('),
  'All valid YouTube routes use the dedicated player; generic providers remain unprivileged');
assert(read('androidApp/build.gradle.kts').includes('fixtures/youtube-playback-resume.json'),
  'Shared checkpoint vectors must invalidate Gradle test caching');
assert(read('androidApp/build.gradle.kts').includes('fixtures/youtube-playback-activity.json'),
  'Shared activity vectors must invalidate Gradle test caching');
const fixture = JSON.parse(read('scripts/tests/fixtures/youtube-playback-resume.json'));
assert.equal(fixture.scenarios.length, 8);
assert.equal(fixture.scenarios.flatMap(scenario => scenario.actions).length, 110);
const activity = JSON.parse(read('scripts/tests/fixtures/youtube-playback-activity.json'));
assert.equal(activity.scenarios.length, 6);
assert.equal(activity.scenarios.flatMap(scenario => scenario.actions).length, 36);
console.log('YouTube resume source/bundle contracts: bounded RAM, matched native assets, silent cue restore and isolated bridges. Not native/provider/security acceptance.');
