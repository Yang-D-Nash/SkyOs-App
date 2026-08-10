import SwiftUI

struct YouTubeEmbedPlayerView: View {
    let item: SkydownYouTubeVideoItem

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
                        ExternalVideoEmbedSurface(urlString: embedURL.absoluteString)
                            .frame(maxWidth: .infinity)
                            .aspectRatio(16 / 9, contentMode: .fit)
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

                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                        Text(item.title.isEmpty ? "YouTube" : item.title)
                            .font(.title3.weight(.bold))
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
                            action: { openURL(watchURL) }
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
