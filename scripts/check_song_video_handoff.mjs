// Focused source contracts only, not native seek, decoder, audio-focus or provider acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = path => readFileSync(new URL(`../${path}`, import.meta.url), 'utf8');
const swift = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/';
for (const [path, budget] of [
  [swift + 'Models/Music/NativeVideoPlaybackPolicy.swift', 160],
  [swift + 'Models/Music/SongVideoHandoff.swift', 60],
  [android + 'ui/model/NativeVideoPlaybackCheckpoint.kt', 80],
  [android + 'ui/model/NativeVideoPlaybackSession.kt', 90],
  [android + 'ui/model/SongVideoHandoff.kt', 60],
]) {
  const source = read(path);
  assert(source.split('\n').length <= budget, `Keep native handoff policies focused: ${path}`);
  assert(!/import (?:AVFoundation|SwiftUI|UIKit|Firebase|android\.|androidx\.|com\.google\.firebase)|URLSession|httpsCallable/.test(source),
    `Navigation/checkpoint contracts must not initialize SDKs or perform IO: ${path}`);
}
const native = read(swift + 'Services/Music/VideoPlaybackManager.swift');
assert(native.split('\n').length <= 250 && native.includes('NativeVideoPlaybackPolicy()') &&
  native.includes('func pauseForNavigation()') && native.includes('func stop()'),
  'Native player IO stays in a focused adapter with distinct pause and reset');
assert(!read(swift + 'Views/Music/VideoHubView.swift').includes('final class VideoPlaybackManager'),
  'Do not move native transport ownership back into the video presentation root');
const controller = read(swift + 'Models/Music/MusicPreviewController.swift');
const session = read(android + 'ui/model/MusicPreviewSession.kt');
assert(controller.includes('retainedPosition') && controller.includes('adapter.retains(url:') &&
  controller.includes('func retains(url: URL) -> Bool') && session.includes('transport.retains(identity)') &&
  session.includes('fun retains(identity: MusicPreviewIdentity): Boolean'),
  'Actual item ownership is required before resume; paused position is separate from transient transport state');
assert(!session.includes('fun retains(identity: MusicPreviewIdentity): Boolean = true'),
  'No permissive fallback may claim that a missing player item remains prepared');
assert(read(swift + 'Utilities/Audio/AudioPlayManager.swift').includes('func retains(url: URL)') &&
  read(android + 'data/music/AndroidMusicPreviewPlayer.kt').includes('override fun retains(identity:'),
  'Production adapters, not only test doubles, must implement readonly ownership checks');
const audioInterruption = read(swift + 'Services/Music/NativeAudioInterruptionObservation.swift');
assert(audioInterruption.includes('AVAudioSession.interruptionNotification') &&
  audioInterruption.includes('AVAudioSession.RouteChangeReason.oldDeviceUnavailable') &&
  native.includes('audioInterruption.start') &&
  native.includes('policy.finishSeek(ticket, finished: finished)'),
  'Native interruption/restore callbacks must remain fenced to the current playback intent');
const interruption = read(android + 'ui/component/NativeVideoInterruptionLifecycle.kt');
assert(interruption.split('\n').length <= 60 && interruption.includes('currentSuppression()') &&
  interruption.includes('capture(); if (current()) pause()') && interruption.includes('listener.close()') &&
  interruption.includes('key(player, ownerKey)'), 'Keep the scoped native focus observer bounded, context-fenced and pause-only');
for (const path of ['ui/screen/VideoHubScreen.kt', 'ui/component/OriginalVideoViewerDialog.kt']) {
  assert(read(android + path).includes('NativeVideoInterruptionLifecycle('),
    `Touched native scopes must disarm focus auto-resume: ${path}`);
}
assert.equal(read(android + 'ui/screen/VideoHubScreen.kt').split('NativeVideoInterruptionLifecycle(').length - 1, 2,
  'Inline and fullscreen reel owners both bind the scoped native interruption observer');
const ownership = read(android + 'ui/component/NativeVideoMediaOwnershipLifecycle.kt');
assert(ownership.split('\n').length <= 160 && ownership.includes('key(player, ownerKey, lifecycle)') &&
  ownership.includes('arbitration.register(::captureAndPause)') && ownership.includes('registration?.close()') &&
  ownership.includes('capture()') && ownership.includes('if (!closed && isCurrent()) pause()') &&
  ownership.includes('Player.STATE_BUFFERING, Player.STATE_READY') && ownership.includes('pendingPause') &&
  !/\.play\s*\(|\.prepare\s*\(|\.seekTo\s*\(|Firebase|URLSession|httpsCallable/.test(ownership),
  'Scoped native ownership must remain bounded, capture-before-pause, context-fenced and unable to play/load/seek');
const hub = read(android + 'ui/screen/VideoHubScreen.kt');
const original = read(android + 'ui/component/OriginalVideoViewerDialog.kt');
assert.equal(hub.split('NativeVideoMediaOwnershipLifecycle(').length - 1, 2,
  'Inline and reel scopes must both participate in the existing arbiter');
assert.equal(original.split('NativeVideoMediaOwnershipLifecycle(').length - 1, 1,
  'Original direct native playback must participate without granting ownership to a generic browser');
assert(hub.includes('isMediaVisible = inlineMediaVisible') &&
  hub.includes('ownerKey = Triple(artistGeneration, inlineVideoID, inlineSource)') &&
  hub.includes('ownerKey = Triple(boundGeneration, currentVideo?.id, currentVideo?.nativePlaybackUrl)') &&
  original.includes('ownerKey = Triple(boundGeneration, workID ?: url, url)') &&
  original.includes('isMediaVisible = directVideoUrl'),
  'Native scopes must bind actual account/work/source and explicit presentation visibility');
for (const source of [hub, original]) {
  assert(source.includes('boundGeneration != com.nash.skyos.data.AppSessionStore.sessionGeneration.value') &&
    source.includes('playWhenReady == ') && source.includes('playbackState == '),
    'Standalone scopes require account revocation cleanup and live-fact guarded playback UI');
}
for (const entry of ['val openVideoDestination:', 'val openSpecificVideoPlayer:']) {
  const action = hub.slice(hub.indexOf(entry), hub.indexOf(entry) + 360);
  assert(action.includes('nativePosition.capture()') && action.indexOf('nativePosition.capture()') < action.indexOf('musicPreview.pause()'),
    `The source position must be captured synchronously before another native checkpoint lease can be minted: ${entry}`);
}
for (const path of ['Views/Music/MusicView.swift', 'Views/Music/ArtistPageView.swift']) {
  assert(read(swift + path).includes('SongVideoHandoff.resolve(video:'),
    `Song actions must resolve against the current source, not a captured row: ${path}`);
}
const related = read(android + 'ui/component/ArtistMusicVideoCatalog.kt');
assert(related.includes('SongVideoHandoff.resolve(video, track, currentTracks.value, currentCredited.value)'),
  'Related taps must bind the current song and clip before pausing the preview');
const fixture = JSON.parse(read('scripts/tests/fixtures/song-video-preview-handoff.json'));
assert.equal(fixture.scenarios.length, 9);
assert.equal(fixture.scenarios.flatMap(scenario => scenario.actions).length, 94);
const gradle = read('androidApp/build.gradle.kts');
assert(gradle.includes('song-video-preview-handoff.json'), 'The shared session fixture must be a Gradle test input');
console.log('Song/video source contracts: exact-source resume, bounded native checkpoints and required adapter ownership. Not native/provider acceptance.');
