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
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
            HomeSectionEyebrow(
                AppLocalized.text("home.section.current", fallback: "Current"),
                colorScheme: colorScheme
            )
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

struct HomeLiveSignalSection: View {
    let colorScheme: ColorScheme
    let hasTrackSignal: Bool
    let hasVideoSignal: Bool
    let trackName: String?
    let videoName: String?
    let aiUsageWarning: String?
    let creatorLimitZone: Bool
    let agentRunning: Bool
    let workflowWaiting: Bool
    let commerceHint: String?
    let syncPaused: Bool
    let recoverableError: String?
    let contentSignal: String?

    var body: some View {
        HomeLiveSignalSurface(
            colorScheme: colorScheme,
            hasTrackSignal: hasTrackSignal,
            hasVideoSignal: hasVideoSignal,
            trackName: trackName,
            videoName: videoName,
            aiUsageWarning: aiUsageWarning,
            agentRunning: agentRunning,
            commerceHint: commerceHint,
            syncPaused: syncPaused,
            creatorLimitZone: creatorLimitZone,
            workflowWaiting: workflowWaiting,
            recoverableError: recoverableError,
            contentSignal: contentSignal
        )
    }
}
