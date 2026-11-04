// Targeted source contracts only, not native navigation, Firestore ordering or provider acceptance.
import {readFileSync} from 'node:fs';
const read = path => readFileSync(new URL(`../${path}`, import.meta.url), 'utf8');
const swift = read('Skydown App/Views/Music/VideoHubView.swift');
const android = read('androidApp/src/main/java/com/nash/skyos/ui/screen/VideoHubScreen.kt');
const swiftOwner = read('Skydown App/ViewModels/Music/MusicViewModel.swift');
const androidOwner = read('androidApp/src/main/java/com/nash/skyos/ui/viewmodel/VideoHubViewModel.kt');
const service = read('androidApp/src/main/java/com/nash/skyos/data/VideoHubService.kt');
const require = (code, fragment) => { if (!code.includes(fragment)) throw Error(`Missing VideoHub contract: ${fragment}`); };
if (swift.includes('?? viewModel.videos.first') || android.includes('?: fallbackSelectedVideo')) {
  throw Error('An existing selection must not silently become the first other video');
}
for (const code of [swift, android]) {
  for (const required of ['VideoHubSelectionDecision.resolve', 'selectedVideoUnavailable', 'videoCatalogRevision', 'reelVideos']) {
    require(code, required);
  }
}
require(swift, 'availableIDs: videos.map(\\.id)');
require(android, 'uiState.videos.map { it.id }');
require(swift, 'guard let selectedVideo else { return }');
require(swift, 'guard !(selectedVideoUnavailable && selectedVideoID == video.id && !viewModel.isVideoCatalogAuthoritative)');
require(swift, 'catalogVideoID: video.id,');
require(swift, 'init(catalogVideoID: String? = nil, urlString: String, title: String)');
require(swift, 'else if let targetID = originalViewerTarget?.catalogVideoID, targetID == selectedVideoID');
require(android, 'if (video.isYouTubeSource || !video.supportsInlinePlayback)');
require(swiftOwner, 'includeMetadataChanges: true');
require(swiftOwner, '!snapshot.metadata.isFromCache && !snapshot.metadata.hasPendingWrites');
require(service, '.addSnapshotListener(MetadataChanges.INCLUDE)');
require(service, '!snapshot.metadata.isFromCache && !snapshot.metadata.hasPendingWrites()');
require(swiftOwner, 'VideoHubSnapshot(videos: $0, isAuthoritative: false)');
require(androidOwner, 'VideoHubSnapshot(it, isAuthoritative = false)');
require(swiftOwner, 'self.videoObservationID == observationID');
require(androidOwner, 'generation != videoObservationGeneration');
require(read('androidApp/src/main/java/com/nash/skyos/data/AppContainer.kt'), 'FirebaseVideoHubService()');
require(read('androidApp/src/main/java/com/nash/skyos/data/VideoHubSnapshotObserving.kt'), 'class FirebaseVideoHubService : VideoHubService(), VideoHubSnapshotObserving');
for (const path of ['Skydown App/Models/Music/VideoHubSelectionDecision.swift',
  'androidApp/src/main/java/com/nash/skyos/ui/model/VideoHubSelectionDecision.kt']) {
  const code = read(path);
  if (code.split('\n').length > 75 || /Firebase|URLSession|SwiftUI|androidx\.|httpsCallable/.test(code)) {
    throw Error(`Selection policy must stay focused and SDK-free: ${path}`);
  }
  for (const fragment of ['wasUnavailable', 'isAuthoritative', 'handledInitialSelection']) require(code, fragment);
}
console.log('VideoHub selection contracts: stable identity, full-catalog authority, legacy uncertainty and correct destinations. Not SDK/native playback acceptance.');
