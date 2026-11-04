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
for (const file of ['Skydown App/Utilities/Audio/AudioPlayManager.swift']) {
  const source = read(file);
  if (!source.includes('playbackRegistration.activate()') || !source.includes('stopFromCoordinator')) {
    violations.push(`${file}: native player must participate in shared playback coordination.`);
  }
}
const homeOwner = read('Skydown App/Services/Music/HomeInlineVideoPlaybackManager.swift');
if (!homeOwner.includes('private let owner: VideoPlaybackManager') || !homeOwner.includes('owner.pauseForNavigation()') ||
    !homeOwner.includes('owner.play(source: source)') || homeOwner.includes('seek(to: .zero)') ||
    read('Skydown App/Views/Home/HomeMediaCluster.swift').includes('final class HomeInlineVideoPlaybackManager')) {
  violations.push('Home native video: reuse the focused owner instead of duplicating focus or resetting interruption position.');
}
const nativeVideo = read('Skydown App/Services/Music/VideoPlaybackManager.swift');
if (!nativeVideo.includes('playbackRegistration.activate()') ||
    !nativeVideo.includes('self?.pauseForNavigation()') || !nativeVideo.includes('func stop()')) {
  violations.push('Native video transport: keep shared media coordination, retained navigation pause and explicit reset.');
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
const appLifecycle = read('Skydown App/Utilities/Audio/MediaForegroundLifecycle.swift');
const appLifecycleSource = read('Skydown App/Utilities/Audio/MediaForegroundAppSource.swift');
if (!read('Skydown App/SkydownApp.swift').includes('mediaForegroundLifecycle.setSceneActive(phase == .active)') ||
    !read('Skydown App/Services/App/AppServices.swift').includes('SkydownMediaPlaybackCoordinator.shared.setForeground(active)') ||
    !coordinator.includes('if !active { stopAll() }') ||
    !appLifecycle.includes('sceneActive && applicationActive && currentApplicationActive()') ||
    !appLifecycleSource.includes('UIApplication.willResignActiveNotification') ||
    !appLifecycleSource.includes('UIApplication.didEnterBackgroundNotification')) {
  violations.push('App lifecycle: scene plus immediate native inactive/background must revoke the shared media grant.');
}
const factory = read('androidApp/src/main/java/com/nash/skyos/data/SkydownMediaPlayerFactory.kt');
for (const contract of ['setAudioAttributes(', 'setHandleAudioBecomingNoisy(', 'audio != SkydownMediaAudio.SilentVideo',
  'if (audio == SkydownMediaAudio.SilentVideo) volume = 0f', 'playWhenReady = false']) {
  if (!factory.includes(contract)) violations.push(`Android media factory: missing ${contract}`);
}
for (const file of [
  'ui/screen/HomeScreen.kt', 'ui/screen/ArtistPageScreen.kt', 'ui/screen/VideoHubScreen.kt',
  'ui/component/AgentInlineMediaPlayer.kt', 'ui/component/OriginalVideoViewerDialog.kt',
]) {
  const source = read(`androidApp/src/main/java/com/nash/skyos/${file}`);
  if (!source.includes('createSkydownMediaPlayer(') || source.includes('ExoPlayer.Builder('))
    violations.push(`${file}: retain the shared focus/noisy media factory.`);
}
const preview = read('Skydown App/Utilities/Audio/AudioPlayManager.swift');
for (const file of ['ArtistPageScreen.kt', 'IntroScreen.kt']) {
  const source = read(`androidApp/src/main/java/com/nash/skyos/ui/screen/${file}`);
  if (!source.includes('Lifecycle.State.RESUMED') || !source.includes('mediaIsVisible') ||
      source.includes('playWhenReady = true')) {
    violations.push(`${file}: retain visible-lifecycle playback rather than eager background autoplay.`);
  }
}
const artistPage = read('androidApp/src/main/java/com/nash/skyos/ui/screen/ArtistPageScreen.kt');
if (!artistPage.includes('Lifecycle.Event.ON_PAUSE') ||
    !artistPage.includes('LaunchedEffect(heroVideoPlayer, page.slug, displayPage.heroVideoURL, mediaIsVisible, heroVideoRequested)') ||
    !artistPage.includes('if (!mediaIsVisible || !heroVideoRequested || playbackGeneration != com.nash.skyos.data.AppSessionStore.sessionGeneration.value)') ||
    !artistPage.includes('heroVideoPlayer.currentMediaItem?.localConfiguration?.uri != mediaItem.localConfiguration?.uri')) {
  violations.push('Artist page: stop view-owned videos when hidden and gate live media changes by visibility.');
}
const previewAdapter = read('androidApp/src/main/java/com/nash/skyos/data/music/AndroidMusicPreviewPlayer.kt');
if (!previewAdapter.includes('createSkydownMediaPlayer(') || previewAdapter.includes('ExoPlayer.Builder(')) {
  violations.push('The shared music-preview adapter must retain the focus/noisy media factory.');
}
for (const file of ['ui/screen/HomeScreen.kt', 'ui/screen/ArtistPageScreen.kt', 'ui/component/ArtistMusicVideoCatalog.kt']) {
  const source = read(`androidApp/src/main/java/com/nash/skyos/${file}`);
  if (!source.includes('rememberMusicPreviewSession()') || /SkydownMediaAudio\.Music\b/.test(source)) {
    violations.push(`${file}: borrow the feature preview session, never create a competing music player.`);
  }
}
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
const nativeInterruption = read('Skydown App/Services/Music/NativeAudioInterruptionObservation.swift');
if (preview.includes('.mixWithOthers') || !nativeInterruption.includes('AVAudioSession.interruptionNotification') ||
    !nativeInterruption.includes('AVAudioSession.routeChangeNotification') || !preview.includes('guard configureAudioSession()') ||
    !preview.includes('audioInterruption.start')) {
  violations.push('iOS preview: retain exclusive audio, interruption/route handling and activation failure.');
}
for (const [file, budget] of [
  ['Skydown App/Utilities/Audio/MediaForegroundLifecycle.swift', 80],
  ['Skydown App/Utilities/Audio/MediaForegroundAppSource.swift', 35],
  ['Skydown App/Services/Music/NativeAudioInterruptionObservation.swift', 70],
  ['Skydown App/Services/Music/VideoPlaybackActivityMonitor.swift', 70],
  ['Skydown App/Services/Music/HomeInlineVideoPlaybackManager.swift', 80],
  ['Skydown App/Services/AI/AgentMediaPlaybackSession.swift', 100],
  ['Skydown App/Views/AI/AgentInlineMediaPlayers.swift', 110],
  ['Skydown App/Services/App/IntroPlaybackOwnership.swift', 120],
  ['androidApp/src/main/java/com/nash/skyos/ui/component/MediaForegroundObserver.kt', 60],
  ['androidApp/src/main/java/com/nash/skyos/data/music/AndroidMusicPreviewObserver.kt', 110],
  ['androidApp/src/main/java/com/nash/skyos/ui/component/AgentInlineMediaPlayer.kt', 90],
  ['androidApp/src/main/java/com/nash/skyos/ui/component/OneShotMediaPlaybackLifecycle.kt', 90],
]) {
  const source = read(file);
  if (source.split('\n').length > budget || /Firebase|URLSession|httpsCallable/.test(source)) {
    violations.push(`${file}: retain focused foreground/focus adapters without cloud IO.`);
  }
}
const androidForeground = read('androidApp/src/main/java/com/nash/skyos/ui/component/MediaForegroundObserver.kt');
const nativeOwnership = read('androidApp/src/main/java/com/nash/skyos/ui/component/NativeVideoMediaOwnershipLifecycle.kt');
const musicHost = read('androidApp/src/main/java/com/nash/skyos/ui/component/MusicPreviewSessionHost.kt');
if (!androidForeground.includes('Lifecycle.State.RESUMED') || !androidForeground.includes('Lifecycle.Event.ON_PAUSE') ||
    !androidForeground.includes('closed') || !musicHost.includes('MediaForegroundObserver(') ||
    !nativeOwnership.includes('LifecycleEventObserver') || !nativeOwnership.includes('observer.setForeground(false)') ||
    !nativeOwnership.includes('Lifecycle.State.RESUMED')) {
  violations.push('Android foreground: music and native videos need immediate pause/resume delivery, not a coalesced UI snapshot.');
}
const activityMonitor = read('Skydown App/Services/Music/VideoPlaybackActivityMonitor.swift');
if (!nativeVideo.includes('activity.watch(player, item: item)') || !nativeVideo.includes('nativeActivityChanged') ||
    !nativeVideo.includes('SkydownMediaPlaybackCoordinator.shared.isForeground') ||
    !activityMonitor.includes('self.revision == attempt') || !activityMonitor.includes('player.currentItem === item')) {
  violations.push('iOS native controls: exact retained item/watch must adopt AVKit activity through the foreground-gated owner.');
}
const musicObserver = read('androidApp/src/main/java/com/nash/skyos/data/music/AndroidMusicPreviewObserver.kt');
if (!previewAdapter.includes('AndroidMusicPreviewObserver(') || !musicObserver.includes('currentSuppression()') ||
    !musicObserver.includes('currentError() === error') || !musicObserver.includes('if (current()) pause()')) {
  violations.push('Android preview: stale source/error/focus callbacks cannot replace a newer attempt; transport must pause even if a consumer ignores its event.');
}
const agentMedia = read('androidApp/src/main/java/com/nash/skyos/ui/component/AgentInlineMediaPlayer.kt');
const intro = read('androidApp/src/main/java/com/nash/skyos/ui/screen/IntroScreen.kt');
if (!agentMedia.includes('NativeVideoInterruptionLifecycle(') || !agentMedia.includes('NativeVideoMediaOwnershipLifecycle(') ||
    !agentMedia.includes('Lifecycle.Event.ON_PAUSE') || !agentMedia.includes('AppSessionStore.sessionGeneration.value') ||
    !read('androidApp/src/main/java/com/nash/skyos/ui/screen/AgentScreen.kt').includes('AgentInlineMediaPlayer(') ||
    !intro.includes('OneShotMediaPlaybackLifecycle(') || !intro.includes('playbackRequested = false') ||
    !intro.includes('Lifecycle.Event.ON_PAUSE') || !artistPage.includes('if (!heroAutoplayAllowed)')) {
  violations.push('Audible side routes: Agent, one-shot Intro and explicit artist films need scoped focus/foreground; muted decoration stays separate.');
}
const iosAgentOwner = read('Skydown App/Services/AI/AgentMediaPlaybackSession.swift');
const iosAgentViews = read('Skydown App/Views/AI/AgentInlineMediaPlayers.swift');
const iosIntroOwner = read('Skydown App/Services/App/IntroPlaybackOwnership.swift');
const iosLaunch = read('Skydown App/Views/LaunchScreenView.swift');
if (!iosAgentOwner.includes('invalidated = true') || !iosAgentOwner.includes('playback.stop()') ||
    !iosAgentViews.includes('sessionIdentityChanges') || !iosAgentViews.includes('playback.prepare(url: url') ||
    read('Skydown App/Views/AI/AgentView.swift').includes('AVPlayer(url: url)') ||
    !iosIntroOwner.includes('mayStart = false; active = true') || !iosIntroOwner.includes('interruptions.start') ||
    !iosIntroOwner.includes('generation == attempt') || !iosLaunch.includes('introOwnership.bind(') ||
    !read('Skydown App/Views/Home/HomeFullscreenVideoViewer.swift').includes('guard !didRequestInitialPlayback') ||
    !read('Skydown App/Views/Music/ArtistPageView.swift').includes('heroUserPlayback.play(source: source)')) {
  violations.push('iOS audible side routes: managed account-bound Agent media, one-shot Intro/Home and explicit artist ownership must not bypass focus.');
}
if (violations.length) {
  process.stderr.write(`${violations.join('\n')}\n`);
  process.exitCode = 1;
} else {
  process.stdout.write('Media playback boundaries OK (source inspection only; no functional playback proof).\n');
}
