// Targeted source boundaries, not native navigation, player timing or authorization acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = path => readFileSync(new URL(`../${path}`, import.meta.url), 'utf8');
const swift = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/';
for (const [path, limit] of [
  [swift + 'Models/Music/ArtistMediaHandoff.swift', 120],
  [swift + 'Models/Music/ArtistMediaPresentationState.swift', 60],
  [swift + 'Models/Music/ArtistMediaPreviewGate.swift', 40],
  [swift + 'Models/Music/ArtistVideoCatalogSnapshot.swift', 40],
  [android + 'ui/model/ArtistMediaHandoff.kt', 110],
  [android + 'ui/model/ArtistMediaPreviewGate.kt', 40],
  [android + 'ui/model/ArtistVideoCatalogSnapshot.kt', 30],
  [android + 'ui/model/ArtistMediaSourceSelection.kt', 30],
]) {
  const source = read(path);
  assert(source.split('\n').length <= limit, `Keep media return contracts focused: ${path}`);
  assert(!/import (?:Firebase|SwiftUI|UIKit|androidx\.|com\.google\.firebase)|URLSession|httpsCallable/.test(source),
    `Media navigation/visibility policies must not construct SDKs or perform IO: ${path}`);
}
for (const [path, limit] of [
  [swift + 'Views/Music/VideoArtistLinks.swift', 70],
  [swift + 'Views/Music/ArtistMediaDestinationView.swift', 80],
  [swift + 'Views/Music/ArtistHeroUserPlayback.swift', 60],
  [android + 'ui/component/VideoArtistLinks.kt', 80],
  [android + 'ui/component/VideoArtistDestinationHost.kt', 100],
  [android + 'ui/component/VideoArtistPresentation.kt', 90],
  [android + 'ui/component/ArtistVideoCatalogBinding.kt', 50],
  [android + 'ui/component/ArtistHeroPlaybackLifecycle.kt', 50],
]) assert(read(path).split('\n').length <= limit, `Keep presentation leaves bounded: ${path}`);
const hub = read(swift + 'Views/Music/VideoHubView.swift');
const androidHub = read(android + 'ui/screen/VideoHubScreen.kt');
assert(hub.includes('ArtistMediaPresentationState()') && hub.includes('pauseForNavigation()') &&
  hub.includes('context.uid == authManager.userSession?.id') && hub.includes('context.revision == OwnerSessionContext.revision') &&
  hub.includes('mediaIsVisible: artistPresentation.presentationID == nil'),
  'iOS handoff must use current source/account, pause rather than reset, and retire hidden embeds');
assert(androidHub.includes('VideoArtistDestinationHost(') && androidHub.includes('artistGeneration') &&
  androidHub.includes('ArtistMediaSourceSelection.allows(source.id, selectedVideoId, selectedVideoUnavailable,') && androidHub.includes('player.pause()'),
  'Android handoff must validate the source and session without replacing the root route');
const destination = read(swift + 'Views/Music/ArtistMediaDestinationView.swift');
const androidDestination = read(android + 'ui/component/VideoArtistDestinationHost.kt');
assert(destination.includes('boundPageID: page.id, allowsHeroAutoplay: false') &&
  destination.includes('sourceSnapshot: sourceSnapshot') &&
  androidDestination.includes('boundPageID = target.slug') && androidDestination.includes('heroAutoplayAllowed = false') &&
  androidDestination.includes('dismissOnBackPress = false, dismissOnClickOutside = false'),
  'Artist return must be ID-bound, user-initiated and retain the child editor back guard');
const binding = read(android + 'ui/component/ArtistVideoCatalogBinding.kt');
assert(binding.indexOf('if (provided != null) return') < binding.indexOf('viewModel<ArtistVideoCatalogViewModel>()'),
  'Supplied source videos must return before creating an observer-owning Android ViewModel');
const model = read(swift + 'ViewModels/Music/ArtistVideoCatalogViewModel.swift');
assert(model.includes('snapshotOnly ? nil :') && model.includes('func receiveSnapshot('),
  'Swift supplied snapshots must not construct a second default SDK service/listener');
for (const path of [swift + 'Services/Music/MusicPreviewSession.swift', android + 'ui/model/MusicPreviewSession.kt']) {
  const source = read(path);
  assert(source.includes('beginArtistPresentation') && source.includes('endArtistPresentation') && source.includes('artistPresentation.reset()'),
    'Explicit presentation permission must be retired on account changes');
}
const fixture = JSON.parse(read('scripts/tests/fixtures/artist-media-return-flow.json'));
assert.equal(fixture.scenarios.length, 9);
assert.equal(fixture.scenarios.flatMap(s => s.actions).length, 43);
assert.equal(fixture.previewGateCases.length, 5);
console.log('Media return source contracts: stable local targets, scoped preview permission, reusable public snapshots and guarded dismissal. Not native/player/security acceptance.');
