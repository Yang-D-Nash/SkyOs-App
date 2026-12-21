import SwiftUI

struct YouTubeEmbedPlayerView: View {
    let item: SkydownYouTubeVideoItem
    var originArtist = ""
    @EnvironmentObject private var services: AppServices

    var body: some View {
        YouTubeEmbedPlayerContent(item: item, originArtist: originArtist, session: services.youTubePlaybackSession)
            .id(YouTubePlayerIdentity(id: item.id, url: item.urlString))
            // Use the visible close action so the bounded position capture runs before teardown.
            .interactiveDismissDisabled()
    }
}

private struct YouTubePlayerIdentity: Hashable {
    let id: String
    let url: String
}

/// Playback/loading/menu state belongs to one exact public clip, not the reused sheet slot.
private struct YouTubeEmbedPlayerContent: View {
    let item: SkydownYouTubeVideoItem
    let originArtist: String
    @ObservedObject var session: YouTubePlaybackSession
    @StateObject private var commands = YouTubeResumeCommands()
    @State private var loadError: String?
    @State private var reloadID = UUID()
    @State private var isLoading = true
    @State private var loadSlow = false
    @State private var isClosing = false
    @State private var isPresented = false

    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase

    private var embedURL: URL? {
        skydownYouTubeEmbedURL(from: item.urlString)
    }

    private var watchURL: URL? {
        skydownYouTubeWatchURL(from: item.urlString)
    }
    private var origin: String { originArtist.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
                    if let videoID = skydownYouTubeVideoID(from: item.urlString) {
                        let attempt = reloadID
                        let account = session.accountRevision
                        YouTubeResumeSurface(videoID: videoID, session: session, commands: commands,
                            onLoadError: { error in
                                guard attempt == reloadID, account == session.accountRevision else { return }
                                loadError = error
                            }, onLoadingChange: { loading in
                                guard attempt == reloadID, account == session.accountRevision else { return }
                                isLoading = loading
                                loadSlow = false
                            }, mediaIsVisible: isPresented && scenePhase == .active)
                            .id(reloadID.uuidString + String(session.accountRevision))
                            .frame(maxWidth: .infinity)
                            .aspectRatio(16 / 9, contentMode: .fit)
                            .frame(minHeight: 200)
                    } else {
                        YouTubePlayerInvalidSource(colorScheme: colorScheme)
                    }

                    VideoSceneHeading(title: item.title, subtitle: item.subtitle, colorScheme: colorScheme)

                    if embedURL != nil {
                        YouTubePlayerLoadStatus(state: .resolve(loading: isLoading, slow: loadSlow, failed: loadError != nil),
                            detail: loadError, colorScheme: colorScheme, retryEnabled: !isClosing, onReload: reloadPlayer)
                    }

                    if let watchURL {
                        Button { captureThen { dismiss(); openURL(watchURL) } } label: {
                            HStack(spacing: SkydownLayout.stackSpacingCompact) {
                                Text(AppLocalized.text("videohub.youtube.watch", fallback: "Watch on YouTube"))
                                    .fixedSize(horizontal: false, vertical: true)
                                Spacer(minLength: SkydownLayout.stackSpacingCompact)
                                Image(systemName: "arrow.up.right.square").accessibilityHidden(true)
                            }
                            .font(AppTypography.bodyCaption)
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                            .padding(.horizontal, SkydownActionTokens.horizontalPadding)
                            .frame(maxWidth: .infinity, minHeight: SkydownActionTokens.minimumTarget, alignment: .leading)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(SkydownTactileButtonStyle())
                        .accessibilityIdentifier("video.player.external")
                    }
                }
                .padding(.horizontal, SkydownLayout.screenHorizontalPadding)
                .padding(.top, SkydownLayout.screenTopPadding)
                .padding(.bottom, SkydownLayout.screenBottomPadding)
            }
            .background(SkydownScreenBackground(colorScheme: colorScheme, world: .video))
            .navigationTitle(origin.isEmpty ? AppLocalized.text("videohub.nav.title", fallback: "Video") : origin)
            .task(id: item.urlString + reloadID.uuidString + String(isLoading)) {
                let attempt = reloadID
                let account = session.accountRevision
                guard embedURL != nil, isLoading, loadError == nil else { return }
                do { try await Task.sleep(for: .seconds(20)) } catch { return }
                guard !Task.isCancelled, attempt == reloadID, account == session.accountRevision,
                      isLoading, loadError == nil else { return }
                loadSlow = true
            }
            .navigationBarTitleDisplayMode(.inline)
            .onChange(of: session.accountRevision) { _, _ in
                isClosing = false; loadError = nil; isLoading = true; loadSlow = false; reloadID = UUID()
            }
            .onAppear { isPresented = true }
            .onDisappear { isPresented = false; commands.captureAndPause() }
            .skydownNavigationChrome(colorScheme: colorScheme)
            .toolbar {
                if !origin.isEmpty {
                    ToolbarItem(placement: .topBarLeading) {
                        SkydownToolbarAction(
                            title: String(format: AppLocalized.text("video.player.back_to_artist", fallback: "Back to %@"), origin),
                            systemImage: "chevron.backward", prefersIconOnly: true,
                            action: { captureThen { dismiss() } }
                        ).accessibilityIdentifier("video.player.close")
                    }
                }
                if embedURL != nil {
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            Button(AppLocalized.text("videohub.youtube.reload", fallback: "Player neu laden"),
                                systemImage: "arrow.clockwise", action: reloadPlayer)
                                .accessibilityIdentifier("video.player.menu.reload")
                        } label: {
                            Image(systemName: "ellipsis")
                                .frame(minWidth: SkydownLayout.minimumTouchTarget,
                                       minHeight: SkydownLayout.minimumTouchTarget)
                        }
                        .accessibilityLabel(AppLocalized.text("video.player.more", fallback: "Weitere Videoaktionen"))
                        .accessibilityIdentifier("video.player.more")
                        .id(reloadID)
                    }
                }
                if origin.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        SkydownToolbarAction(
                            title: AppLocalized.text("common.close", fallback: "Schließen"),
                            systemImage: "xmark", prefersIconOnly: true,
                            action: { captureThen { dismiss() } }
                        ).accessibilityIdentifier("video.player.close")
                    }
                }
            }
            .disabled(isClosing)
            .accessibilityAction(.escape) { captureThen { dismiss() } }
        }
    }

    private func reloadPlayer() {
        guard embedURL != nil else { return }
        captureThen {
            loadError = nil; isLoading = true; loadSlow = false; reloadID = UUID()
        }
    }

    private func captureThen(_ action: @escaping () -> Void) {
        guard !isClosing else { return }
        isClosing = true
        let attempt = reloadID
        let account = session.accountRevision
        commands.finish {
            guard attempt == reloadID, account == session.accountRevision else { return }
            isClosing = false
            action()
        }
    }
}
