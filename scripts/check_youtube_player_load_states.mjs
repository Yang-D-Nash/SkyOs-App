// Source boundaries only. Not native timers, navigation, provider or visual/accessibility acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const ui = 'androidApp/src/main/java/com/nash/skyos/ui/';
for (const p of [ios + 'Models/Music/YouTubePlayerLoadPresentation.swift', ui + 'model/YouTubePlayerLoadPresentation.kt']) {
  const s = read(p);
  assert(s.includes('resolve(') && s.includes('showsRecovery'));
  assert(!/import (SwiftUI|UIKit|WebKit|android\.|androidx\.)|Firestore|URLSession|httpsCallable/.test(s));
}
const swift = read(ios + 'Views/Music/SubView/YouTubePlayerLoadStatus.swift');
const kotlin = read(ui + 'component/YouTubePlayerLoadStatus.kt');
for (const s of [swift, kotlin]) {
  assert(s.includes('video.player.load_status') && s.includes('video.player.reload') && s.includes('video.player.invalid_source'));
  assert(s.includes('SkydownLottieAccent(') && s.includes('showsRecovery') && s.includes('retryEnabled'));
  assert(!/ProgressView\(|CircularProgressIndicator\(|repeatForever|infiniteRepeatable|URLSession|httpsCallable|\.overlay/.test(s));
}
assert(swift.includes('if state == .loading') && kotlin.includes('if (presentation == YouTubePlayerLoadPresentation.Loading)'),
  'Only actual initial loading may mount the pending accent; slow/error are static');
assert(swift.includes('if state != .ready') && kotlin.includes('YouTubePlayerLoadPresentation.Ready -> return'),
  'Ready must not leave an empty panel or a false playback/success indication');
assert(swift.includes('detail ?? AppLocalized') && swift.includes('.disabled(!retryEnabled)'),
  'Preserve existing human-readable platform capability warnings and disable only actual pending actions');
const swiftRoot = read(ios + 'Views/Music/SubView/YouTubeEmbedPlayerView.swift');
const kotlinRoot = read(ui + 'component/YouTubePlayerDialog.kt');
for (const s of [swiftRoot, kotlinRoot]) assert(s.includes('YouTubePlayerInvalidSource(') && s.includes('YouTubePlayerLoadStatus('));
assert(kotlinRoot.includes('Triple(item.id, item.url, accountEpoch)') &&
  kotlinRoot.includes('playerIdentity.third != AppSessionStore.sessionGeneration.value') &&
  kotlinRoot.includes('requestedIdentity.third == AppSessionStore.sessionGeneration.value'),
  'Android player/capture/load callbacks distinguish synchronous account epochs, not only visible recomposition');
assert(swiftRoot.includes('guard !Task.isCancelled, attempt == reloadID, account == session.accountRevision,'),
  'Slow deadline must retain the captured iOS account as well as the reload attempt');
assert(!swiftRoot.includes('ProgressView()') && !kotlinRoot.includes('CircularProgressIndicator('));
for (const [lang, folder] of [['en', 'values'], ['de', 'values-de']]) {
  const apple = read(ios + `${lang}.lproj/Localizable.strings`);
  const google = read(`androidApp/src/main/res/${folder}/strings.xml`);
  for (const field of ['title', 'body']) {
    const a = apple.match(new RegExp(`"video\\.player\\.invalid\\.${field}" = "([^"]+)";`))?.[1];
    const b = google.match(new RegExp(`<string name="video_player_invalid_${field}">([^<]+)</string>`))?.[1];
    assert(a && a === b, `Consumer invalid-source copy ${lang}/${field}`);
  }
}
console.log('Player load states: honest pending/slow/error/ready, explicit recovery and account-scoped Android identity. Source evidence only.');
