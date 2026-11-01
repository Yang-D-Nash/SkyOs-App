// Structural inspection only: no native rendering, playback or functional state tests.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = path => readFileSync(new URL(`../${path}`, import.meta.url), 'utf8');
const ios = 'Skydown App/Views/Home/';
const android = 'androidApp/src/main/java/com/nash/skyos/ui/screen/';
const native = read(ios + 'HomeView.swift');
const compose = read(android + 'HomeScreen.kt');
const nativeComposition = read(ios + 'HomeComposition.swift');
const androidComposition = read(android + 'HomeCompositionSections.kt');
const nativeMedia = read(ios + 'HomeMediaCluster.swift');
for (const source of [native, compose]) {
  assert(source.includes('HomeDestinationAccess('), 'Wire actual compact destination access');
  assert(!source.includes('HomeUtilityRow('), 'Do not restore the redundant utility destination stack');
  for (const callback of ['onOpenToday', 'onOpenUpcoming', 'onOpenTasks', 'onOpenNotes', 'onCreateReminder', 'onCreateTask', 'onCreateNote', 'onRetryRecovery']) {
    assert(source.includes(callback), `Keep existing productivity/recovery callback ${callback}`);
  }
}
for (const [source, caller] of [[nativeComposition, native], [androidComposition, compose]]) {
  for (const id of ['home.destinations', 'home.workspace.expand', 'home.world.expand']) {
    // Expandable IDs are bound by the Android caller, not by a global helper.
    assert((source + caller).includes(id), `Keep inspectable composition marker ${id}`);
  }
  assert(!/Firebase|Firestore|URLSession|repeatForever|infiniteRepeatable|Timer\(/.test(source), 'Composition cannot introduce IO or ambient loops');
}
assert(native.includes('onOpenShop: onOpenShop ?? onOpenCart') && compose.includes('onOpenPieces = onOpenShop ?: onOpenCart'), 'Keep shop/cart fallback');
assert(nativeComposition.includes('HomeServicesOverview(') && nativeComposition.includes('HomeArtistSocialLinksRow(') &&
  compose.includes('HomeServicesOverview(') && compose.includes('HomeArtistSocialLinksRow('), 'Preserve project inquiries, brand story and artist/social destinations');
assert(native.includes('workspaceRequiresAttention') && nativeComposition.includes('if requiresAttention') &&
  compose.includes('workspaceExpanded || workspaceNeedsAttention') && compose.includes('canCollapse = !workspaceNeedsAttention'), 'Recovery and active briefing cannot be silently collapsed');
assert(native.includes('authManager.currentSessionIdentity') && native.includes('homeComposition = HomeCompositionState()') &&
  compose.includes('remember(currentUser?.id, ownerSessionGeneration)'), 'Private expansion is session-scoped');
assert(native.includes('homeComposition.showsVideo = false') && native.includes('homeComposition.showsVideo = true') &&
  native.includes('proxy.scrollTo("home.media"') && compose.includes('homeMediaClusterSectionIndex = 1'), 'Keep pane-aware fallback and media scroll address');
assert(nativeMedia.includes('if showsVideo { videoCard } else { releaseCard }') && nativeMedia.includes('MusicActivePreviewBar()') &&
  nativeMedia.includes('videoPlaybackManager.stop()') && nativeMedia.includes('playbackManager.pause()'), 'Native single lane retains transport and explicit media handoff');
assert(compose.includes('HomeMediaSelection(showVideo, onSelectVideo)') && compose.includes('if (showVideo) {') &&
  compose.includes('ActiveMusicPreviewTransport()') && compose.includes('if (next != homeVideoSelected) {\n                                    if (next) musicPreview.pause()\n                                    videoPlayer.stop()'), 'Android pauses music entering Film, preserves resumed audio returning to Music and stops hidden inline video');
assert(nativeComposition.includes('isExpanded: $artistLinksExpanded') && compose.includes('HomeArtistLinksAccess(artistLinksExpanded') &&
  androidComposition.includes('home.artist_links.expand'), 'Artist links are separately expandable on both platforms');
assert(read(ios + 'HomeOpeningScene.swift').includes('sceneWidthScale') &&
  read(android + 'HomeOpeningScene.kt').includes('sceneWidthScale'), 'Use paired width-adaptive entry geometry');
console.log('Compact Home composition structure OK. Not a native visual, navigation, playback or session-runtime acceptance.');
