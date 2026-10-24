// Static guardrails for the shared playback contract. This does not prove media behaviour.
import {readFileSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import {resolve} from 'node:path';

const root = fileURLToPath(new URL('../', import.meta.url));
const read = name => readFileSync(resolve(root, name), 'utf8');
const violations = [];
const coordinator = read('Skydown App/Utilities/Audio/SkydownMediaPlaybackCoordinator.swift');
if (!coordinator.includes('registrations') || !coordinator.includes('func stopAll()') || coordinator.split('\n').length > 110) {
  violations.push('Media coordination: retain a small shared registration and app-wide stop boundary.');
}
for (const file of [
  'Skydown App/Utilities/Audio/AudioPlayManager.swift',
  'Skydown App/Views/Home/HomeMediaCluster.swift',
  'Skydown App/Views/Music/VideoHubView.swift',
]) {
  const source = read(file);
  if (!source.includes('playbackRegistration.activate()') || !source.includes('stopFromCoordinator')) {
    violations.push(`${file}: native player must participate in shared playback coordination.`);
  }
}
for (const file of [
  'Skydown App/Views/Music/SubView/ExternalVideoEmbedSurface.swift',
  'Skydown App/Views/Music/SubView/SpotifyEmbedPlayerView.swift',
]) {
  const source = read(file);
  if (!source.includes('pauseAllMediaPlayback') || !source.includes('playbackRegistration')) {
    violations.push(`${file}: embedded media must be pausable by the shared coordinator.`);
  }
}
if (!read('Skydown App/SkydownApp.swift').includes('SkydownMediaPlaybackCoordinator.shared.stopAll()')) {
  violations.push('App lifecycle: inactive/background must stop in-app media.');
}
const factory = read('androidApp/src/main/java/com/nash/skyos/data/SkydownMediaPlayerFactory.kt');
for (const contract of ['setAudioAttributes(', 'setHandleAudioBecomingNoisy(', 'audio != SkydownMediaAudio.SilentVideo',
  'if (audio == SkydownMediaAudio.SilentVideo) volume = 0f', 'playWhenReady = false']) {
  if (!factory.includes(contract)) violations.push(`Android media factory: missing ${contract}`);
}
for (const file of [
  'ui/screen/HomeScreen.kt', 'ui/screen/ArtistPageScreen.kt', 'ui/screen/VideoHubScreen.kt',
  'ui/screen/AgentScreen.kt', 'ui/component/ArtistMusicVideoCatalog.kt', 'ui/component/OriginalVideoViewerDialog.kt',
]) {
  const source = read(`androidApp/src/main/java/com/nash/skyos/${file}`);
  if (!source.includes('createSkydownMediaPlayer(') || source.includes('ExoPlayer.Builder('))
    violations.push(`${file}: retain the shared focus/noisy media factory.`);
}
const preview = read('Skydown App/Utilities/Audio/AudioPlayManager.swift');
const embed = read('androidApp/src/main/java/com/nash/skyos/ui/component/ExternalVideoWebPlayer.kt');
if (embed.includes('"Origin" to "https://www.youtube.com"') ||
    !embed.includes('"Referer" to "https://$appID"') || !embed.includes('request?.isForMainFrame == true')) {
  violations.push('Android video embed: retain app identity and main-frame-only load errors.');
}
const androidVideoLinks = read('androidApp/src/main/java/com/nash/skyos/data/YouTubeUrlSupport.kt');
if (!androidVideoLinks.includes('uri.userInfo == null') || !androidVideoLinks.includes('[A-Za-z0-9_-]{11}')) {
  violations.push('Android YouTube links: reject credentials and non-ASCII/noncanonical IDs.');
}
const dialog = read('androidApp/src/main/java/com/nash/skyos/ui/component/YouTubePlayerDialog.kt');
if (dialog.includes('resolveYouTubeExternalUrl(item.url) ?: item.url') ||
    !dialog.includes('reloadGeneration') || !dialog.includes('coerceAtLeast(200.dp)')) {
  violations.push('Android YouTube dialog: retain canonical external target, retry and minimum player viewport.');
}
const managedWebView = read('androidApp/src/main/java/com/nash/skyos/ui/component/ManagedAndroidWebView.kt');
if (managedWebView.includes('pauseTimers(') || !managedWebView.includes('Lifecycle.State.STARTED') ||
    !managedWebView.includes('onRelease =')) {
  violations.push('Android embeds: retain per-view lifecycle release without global timer pausing.');
}
if (!read('androidApp/src/main/java/com/nash/skyos/ui/component/MediaWebViewSecurity.kt')
    .includes('mediaPlaybackRequiresUserGesture = true')) {
  violations.push('Android embeds: media playback requires user activation.');
}
if (preview.includes('.mixWithOthers') || !preview.includes('AVAudioSession.interruptionNotification') ||
    !preview.includes('AVAudioSession.routeChangeNotification') || !preview.includes('guard configureAudioSession()')) {
  violations.push('iOS preview: retain exclusive audio, interruption/route handling and activation failure.');
}
if (violations.length) {
  process.stderr.write(`${violations.join('\n')}\n`);
  process.exitCode = 1;
} else {
  process.stdout.write('Media playback boundaries OK (source inspection only; no functional playback proof).\n');
}
