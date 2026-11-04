import SwiftUI

struct YouTubeEmbedPlayerView: View {
    let item: SkydownYouTubeVideoItem
    @EnvironmentObject private var services: AppServices

    var body: some View {
        YouTubeEmbedPlayerContent(item: item, session: services.youTubePlaybackSession)
            .id(YouTubePlayerIdentity(id: item.id, url: item.urlString))
    }
}

private struct YouTubePlayerIdentity: Hashable {
    let id: String
    let url: String
}

/// Playback/loading/menu state belongs to one exact public clip, not the reused sheet slot.
private struct YouTubeEmbedPlayerContent: View {
    let item: SkydownYouTubeVideoItem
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

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                        Text(item.title.isEmpty ? "YouTube" : item.title)
                            .font(AppTypography.cardTitle)
                            .foregroundStyle(AppColors.text(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)
                        if !item.subtitle.isEmpty {
                            Text(item.subtitle)
                                .font(AppTypography.bodyCaption)
                                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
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
                        ContentUnavailableView(
                            AppLocalized.text("videohub.youtube.unavailable", fallback: "YouTube Player nicht verfuegbar"),
                            systemImage: "play.rectangle",
                            description: Text(
                                AppLocalized.text(
                                    "videohub.youtube.invalid_link",
                                    fallback: "Der Link enthaelt keine gueltige Video-Adresse."
                                )
                            )
                        )
                        .frame(maxWidth: .infinity, minHeight: 220)
                    }

                    if embedURL != nil && isLoading && loadError == nil {
                        HStack(alignment: .top, spacing: SkydownLayout.stackSpacingCompact) {
                            ProgressView().tint(AppColors.secondaryText(for: colorScheme)).accessibilityHidden(true)
                            Text(loadSlow
                                ? AppLocalized.text("videohub.youtube.slow", fallback: "Loading is taking longer. You can reload or open YouTube.")
                                : AppLocalized.text("videohub.youtube.loading", fallback: "Loading player…"))
                                .font(AppTypography.bodyCaption)
                                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .accessibilityElement(children: .combine)
                    }
                    if let loadError {
                        Label(loadError, systemImage: "exclamationmark.triangle")
                            .font(.subheadline)
                            .foregroundStyle(AppColors.error(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityElement(children: .combine)
                    }
                    if embedURL != nil && (loadSlow || loadError != nil) {
                        Text(AppLocalized.text("videohub.youtube.restrictions",
                            fallback: "Falls YouTube die Wiedergabe hier einschränkt, kannst du das Video direkt in YouTube öffnen. Einbettungs-, Alters- oder Regionsbeschränkungen kann die App nicht aufheben."))
                            .font(.caption).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                        Button(AppLocalized.text("videohub.youtube.reload", fallback: "Player neu laden"),
                            systemImage: "arrow.clockwise", action: reloadPlayer)
                        .frame(minHeight: SkydownLayout.minimumTouchTarget)
                        .accessibilityIdentifier("video.player.reload")
                    }

                    if let watchURL {
                        SkydownBrandActionButton(
                            title: AppLocalized.text("videohub.youtube.watch", fallback: "Auf YouTube ansehen"),
                            systemImage: "arrow.up.right.square",
                            accent: AppColors.youtube(for: colorScheme),
                            colorScheme: colorScheme,
                            role: .muted,
                            font: .body.weight(.semibold),
                            cornerRadius: SkydownLayout.denseRadius,
                            verticalPadding: 10,
                            expandToFullWidth: false,
                            action: {
                                captureThen { dismiss(); openURL(watchURL) }
                            }
                        )
                        .accessibilityIdentifier("video.player.external")
                    }
                }
                .padding(.horizontal, SkydownLayout.screenHorizontalPadding)
                .padding(.top, SkydownLayout.screenTopPadding)
                .padding(.bottom, SkydownLayout.screenBottomPadding)
            }
            .background(SkydownScreenBackground(colorScheme: colorScheme, world: .video))
            .navigationTitle(AppLocalized.text("videohub.nav.title", fallback: "Video"))
            .task(id: item.urlString + reloadID.uuidString + String(isLoading)) {
                let attempt = reloadID
                guard embedURL != nil, isLoading, loadError == nil else { return }
                do { try await Task.sleep(for: .seconds(20)) } catch { return }
                guard !Task.isCancelled, attempt == reloadID, isLoading, loadError == nil else { return }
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
                ToolbarItem(placement: .topBarTrailing) {
                    SkydownToolbarAction(
                        title: AppLocalized.text("common.close", fallback: "Schließen"),
                        systemImage: "xmark",
                        prefersIconOnly: true,
                        action: { captureThen { dismiss() } }
                    )
                    .accessibilityIdentifier("video.player.close")
                }
            }
            .disabled(isClosing)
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
