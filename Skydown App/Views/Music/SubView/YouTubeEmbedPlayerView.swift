import SwiftUI

struct YouTubeEmbedPlayerView: View {
    let item: SkydownYouTubeVideoItem
    @State private var loadError: String?
    @State private var reloadID = UUID()

    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.openURL) private var openURL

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
                    if let embedURL {
                        ExternalVideoEmbedSurface(urlString: embedURL.absoluteString, onLoadError: { loadError = $0 })
                            .id(reloadID)
                            .frame(maxWidth: .infinity)
                            .aspectRatio(16 / 9, contentMode: .fit)
                            .frame(minHeight: 200)
                            .clipShape(
                                RoundedRectangle(
                                    cornerRadius: SkydownLayout.elevatedPanelRadius,
                                    style: .continuous
                                )
                            )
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

                    if let loadError {
                        Label(loadError, systemImage: "exclamationmark.triangle")
                            .font(.subheadline)
                            .foregroundStyle(AppColors.error(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityElement(children: .combine)
                    }
                    if embedURL != nil {
                        Text(AppLocalized.text("videohub.youtube.restrictions",
                            fallback: "Falls YouTube die Wiedergabe hier einschränkt, kannst du das Video direkt in YouTube öffnen. Einbettungs-, Alters- oder Regionsbeschränkungen kann die App nicht aufheben."))
                            .font(.caption).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                        Button(AppLocalized.text("videohub.youtube.reload", fallback: "Player neu laden"), systemImage: "arrow.clockwise") {
                            loadError = nil
                            reloadID = UUID()
                        }
                        .frame(minHeight: SkydownLayout.minimumTouchTarget)
                        .accessibilityIdentifier("video.player.reload")
                    }

                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                        Text(item.title.isEmpty ? "YouTube" : item.title)
                            .font(AppTypography.cardTitle)
                            .foregroundColor(AppColors.text(for: colorScheme))

                        if !item.subtitle.isEmpty {
                            Text(item.subtitle)
                                .font(.subheadline)
                                .foregroundColor(AppColors.secondaryText(for: colorScheme))
                        }
                    }

                    if let watchURL {
                        SkydownBrandActionButton(
                            title: AppLocalized.text("videohub.youtube.watch", fallback: "Auf YouTube ansehen"),
                            systemImage: "arrow.up.right.square",
                            accent: AppColors.youtube(for: colorScheme),
                            colorScheme: colorScheme,
                            font: .headline,
                            cornerRadius: SkydownLayout.denseRadius,
                            verticalPadding: 13,
                            action: {
                                SkydownMediaPlaybackCoordinator.shared.stopAll()
                                openURL(watchURL)
                            }
                        )
                    }
                }
                .padding(.horizontal, SkydownLayout.screenHorizontalPadding)
                .padding(.top, SkydownLayout.screenTopPadding)
                .padding(.bottom, SkydownLayout.screenBottomPadding)
            }
            .background(
                AppColors.screenGradient(
                    for: colorScheme,
                    secondaryAccent: AppColors.youtube(for: colorScheme)
                )
                .ignoresSafeArea()
            )
            .navigationTitle(item.title.isEmpty ? "YouTube" : item.title)
            .navigationBarTitleDisplayMode(.inline)
            .skydownNavigationChrome(colorScheme: colorScheme)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    SkydownBrandActionButton(
                        title: AppLocalized.text("common.done", fallback: "Fertig"),
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        role: .muted,
                        font: .subheadline.weight(.semibold),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 8,
                        expandToFullWidth: false,
                        action: { dismiss() }
                    )
                    .skydownInteractiveFeedback()
                }
            }
        }
    }
}
