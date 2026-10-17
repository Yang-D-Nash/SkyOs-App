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
    @State private var player = AVPlayer()
    @State private var isPlaying = false
    @State private var playbackRegistration: SkydownMediaPlaybackRegistration?

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Color.black.ignoresSafeArea()

                if video.usesEmbeddedPreview {
                    ExternalVideoEmbedSurface(urlString: video.embedURL)
                        .ignoresSafeArea()
                } else if let url = URL(string: video.nativePlaybackURLString), !video.nativePlaybackURLString.isEmpty {
                    VideoPlayer(player: player)
                        .ignoresSafeArea()
                        .onAppear {
                            registerPlayback()
                            player.replaceCurrentItem(with: AVPlayerItem(url: url))
                            playbackRegistration?.activate()
                            player.play()
                            isPlaying = true
                        }
                } else {
                    VStack(spacing: SkydownLayout.stackSpacingCompact) {
                        Image(systemName: "play.rectangle.fill")
                            .font(.system(size: 48, weight: .bold))
                            .foregroundColor(.white.opacity(0.72))
                        Text(video.title)
                            .font(.headline.weight(.bold))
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
        .onDisappear {
            playbackRegistration?.deactivate()
            playbackRegistration = nil
            player.pause()
            player.replaceCurrentItem(with: nil)
            isPlaying = false
        }
    }

    private var supportsAppPlaybackControls: Bool {
        !video.usesEmbeddedPreview && !video.nativePlaybackURLString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func togglePlayback() {
        guard supportsAppPlaybackControls else { return }
        if isPlaying {
            player.pause()
            isPlaying = false
            playbackRegistration?.deactivate()
        } else {
            registerPlayback()
            playbackRegistration?.activate()
            player.play()
            isPlaying = true
        }
    }

    private func registerPlayback() {
        guard playbackRegistration == nil else { return }
        playbackRegistration = SkydownMediaPlaybackCoordinator.shared.makeRegistration { [player] in
            player.pause()
        }
    }

    private func seekCurrentVideo(by seconds: Double) {
        guard supportsAppPlaybackControls else { return }
        let currentSeconds = player.currentTime().seconds
        guard currentSeconds.isFinite else { return }

        var targetSeconds = currentSeconds + seconds
        if let durationSeconds = player.currentItem?.duration.seconds,
           durationSeconds.isFinite,
           durationSeconds > 0 {
            targetSeconds = min(targetSeconds, durationSeconds)
        }
        targetSeconds = max(0, targetSeconds)

        player.seek(
            to: CMTime(seconds: targetSeconds, preferredTimescale: 600),
            toleranceBefore: .zero,
            toleranceAfter: .zero
        )
    }
}
