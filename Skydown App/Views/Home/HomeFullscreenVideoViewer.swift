import AVKit
import SwiftUI

struct HomeOriginalVideoViewerTarget: Identifiable {
    let id = UUID()
    let urlString: String
    let title: String
}

struct HomeFullscreenVideoTarget: Identifiable {
    let video: FeaturedHomeVideo
    var id: String { video.id }
}

struct HomeFullscreenVideoViewer: View {
    let video: FeaturedHomeVideo
    @Environment(\.dismiss) private var dismiss
    @StateObject private var playback = VideoPlaybackManager()
    @State private var didRequestInitialPlayback = false
    private var source: NativeVideoPlaybackPolicy.Identity {
        .init(id: video.id, sourceURL: video.nativePlaybackURLString)
    }
    private var isPlaying: Bool { playback.playingVideoID == source.id }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Color.black.ignoresSafeArea()

                if video.usesEmbeddedPreview {
                    ExternalVideoEmbedSurface(urlString: video.embedURL)
                        .ignoresSafeArea()
                } else if URL(string: video.nativePlaybackURLString) != nil, !video.nativePlaybackURLString.isEmpty {
                    VideoPlayer(player: playback.player)
                        .ignoresSafeArea()
                        .onAppear {
                            guard !didRequestInitialPlayback else { return }
                            didRequestInitialPlayback = true
                            playback.play(source: source)
                        }
                } else {
                    VStack(spacing: SkydownLayout.stackSpacingCompact) {
                        Image(systemName: "play.rectangle.fill")
                            .font(.system(size: 48, weight: .bold))
                            .foregroundColor(.white.opacity(0.72))
                        Text(video.title)
                            .font(.inter(.headline).weight(.bold))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                    }
                    .padding(24)
                }

                if supportsAppPlaybackControls {
                    HStack {
                        Spacer()

                        SkydownVideoFullscreenControlBar(
                            isPlaying: isPlaying,
                            showsClipNavigation: false,
                            canGoToPreviousClip: false,
                            canGoToNextClip: false,
                            onPreviousClip: {},
                            onRewind: { seekCurrentVideo(by: -10) },
                            onPlayPause: togglePlayback,
                            onForward: { seekCurrentVideo(by: 10) },
                            onNextClip: {},
                            onClose: { dismiss() }
                        )
                    }
                    .padding(.trailing, 18)
                    .padding(.bottom, max(proxy.safeAreaInsets.bottom + 82, 94))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    .zIndex(14)
                }

                VStack {
                    HStack {
                        Spacer()

                        SkydownVideoFullscreenCloseButton {
                            dismiss()
                        }
                    }
                    .padding(.top, max(proxy.safeAreaInsets.top + 12, 22))
                    .padding(.trailing, 18)

                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .zIndex(1_100)
            }
            .ignoresSafeArea()
        }
        .onDisappear { playback.pauseForNavigation() }
    }

    private var supportsAppPlaybackControls: Bool {
        !video.usesEmbeddedPreview && !video.nativePlaybackURLString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func togglePlayback() {
        guard supportsAppPlaybackControls, SkydownMediaPlaybackCoordinator.shared.isForeground else { return }
        if isPlaying {
            playback.pauseForNavigation()
        } else { playback.play(source: source) }
    }

    private func seekCurrentVideo(by seconds: Double) {
        guard supportsAppPlaybackControls, SkydownMediaPlaybackCoordinator.shared.isForeground else { return }
        playback.seek(by: seconds, source: source)
    }
}
