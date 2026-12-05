import SwiftUI

struct HomeMediaClusterSection: View {
    let colorScheme: ColorScheme
    @Binding var showsVideo: Bool
    let viewModel: HomeViewModel
    let playbackManager: MusicPreviewSession
    let videoPlaybackManager: HomeInlineVideoPlaybackManager
    let onOpenVideoHub: (FeaturedHomeVideo) -> Void
    let onOpenOriginal: (FeaturedHomeVideo) -> Void

    var body: some View {
        // Ohne zusätzliches „Aktuell“: die Reiter benennen den Bereich bereits.
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
            HomeMediaCluster(
                colorScheme: colorScheme,
                showsVideo: $showsVideo,
                viewModel: viewModel,
                playbackManager: playbackManager,
                videoPlaybackManager: videoPlaybackManager,
                onOpenVideoHub: onOpenVideoHub,
                onOpenOriginal: onOpenOriginal
            )
        }
    }
}
