import SwiftUI

/// Discoverable inbox entry; no fabricated unread count or delivery status.
struct HomeChatEntry: View {
    let colorScheme: ColorScheme
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .center, spacing: 16) {
                Image(systemName: "bubble.left.and.bubble.right")
                    .font(.title2)
                    .foregroundStyle(AppColors.accent(for: colorScheme))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(AppLocalized.text("home.chats.title", fallback: "Chats"))
                        .font(AppTypography.sectionHeadline)
                        .foregroundStyle(AppColors.text(for: colorScheme))
                    Text(AppLocalized.text("home.chats.subtitle", fallback: "Gespräche & Kontaktanfragen"))
                        .font(AppTypography.bodyCaption)
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                }
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 18)
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .contentShape(Rectangle())
            .overlay(alignment: .bottom) {
                Rectangle().fill(AppColors.secondaryText(for: colorScheme).opacity(0.18)).frame(height: 1)
            }
        }
        .buttonStyle(.plain)
        .skydownInteractiveFeedback()
        .accessibilityIdentifier("home.chats.entry")
    }
}


private struct HomeRevealModifier: ViewModifier {
    let order: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isVisible = false

    private var revealAnimation: Animation {
        if reduceMotion {
            return .linear(duration: 0.01)
        }
        return SkydownMotion.contentReveal.delay(Double(order) * SkydownMotion.listStaggerDelay)
    }

    func body(content: Content) -> some View {
        content
            .opacity(isVisible ? 1 : 0)
            .offset(y: reduceMotion || isVisible ? 0 : 10)
            .animation(revealAnimation, value: isVisible)
            .onAppear { isVisible = true }
    }
}

extension View {
    func homeReveal(_ order: Int) -> some View {
        modifier(HomeRevealModifier(order: order))
    }
}

struct HomeArtistSocialLinksRow: View {
    let colorScheme: ColorScheme
    let onOpenArtistPage: (String) -> Void
    @Environment(\.openURL) private var openURL
    @ObservedObject private var artistPagesStore = ArtistPagesStore.shared

    private struct ArtistSocialEntry: Identifiable {
        let id: String
        let title: String
        let subtitle: String?
        let instagramURL: String
        let spotifyURL: String?
    }

    private var entries: [ArtistSocialEntry] {
        let yangPage = artistPagesStore.page(for: .zweizwei, artistName: "Yang D. Nash")
        let skydownPage = artistPagesStore.page(for: .skydown, artistName: "Skydown")

        return [
            ArtistSocialEntry(
                id: "yang-d-nash",
                title: "Yang D. Nash",
                subtitle: "Inhaber / Betreiber",
                instagramURL: resolvedURL(
                    yangPage.instagramURL,
                    fallback: "https://www.instagram.com/y.d.nash/"
                ),
                spotifyURL: resolvedOptionalURL(
                    yangPage.spotifyURL,
                    fallback: "https://open.spotify.com/artist/63Sh0kQAWW3ZWn2aKDksbo"
                )
            ),
            ArtistSocialEntry(
                id: "skydown",
                title: "Skydown",
                subtitle: nil,
                instagramURL: resolvedURL(
                    skydownPage.instagramURL,
                    fallback: "https://www.instagram.com/skydown_entertainment/"
                ),
                spotifyURL: nil
            ),
            ArtistSocialEntry(
                id: "zweizwei",
                title: "Zweizwei",
                subtitle: nil,
                instagramURL: "https://www.instagram.com/zweizwei_music/",
                spotifyURL: nil
            )
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
                ForEach(entries) { entry in
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingTick) {
                        if entry.id == "yang-d-nash" {
                            Text(entry.title)
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(AppColors.text(for: colorScheme))
                            if let subtitle = entry.subtitle {
                                Text(subtitle)
                                    .font(.caption)
                                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                            }

                            HStack(spacing: SkydownLayout.stackSpacingPill) {
                                artistPageButton(
                                    title: "Artist Page",
                                    icon: "person.crop.circle",
                                    tint: AppColors.accent(for: colorScheme)
                                ) {
                                    onOpenArtistPage(entry.title)
                                }
                                socialButton(
                                    title: AppLocalized.text("home.artist_links.instagram", fallback: "Instagram"),
                                    icon: "camera.circle.fill",
                                    urlString: entry.instagramURL,
                                    tint: AppColors.accentHighlight(for: colorScheme)
                                )
                                if let spotifyURL = entry.spotifyURL {
                                    socialButton(
                                        title: AppLocalized.text("home.artist_links.spotify", fallback: "Spotify"),
                                        icon: "music.note",
                                        urlString: spotifyURL,
                                        tint: AppColors.spotify(for: colorScheme)
                                    )
                                }
                            }
                        } else {
                            socialButton(
                                title: "\(entry.title) · Instagram",
                                icon: "camera.circle.fill",
                                urlString: entry.instagramURL,
                                tint: AppColors.accentHighlight(for: colorScheme)
                            )
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func socialButton(title: String, icon: String, urlString: String, tint: Color) -> some View {
        if let url = URL(string: urlString) {
            SkydownPremiumLinkSurface(
                title: title,
                systemImage: icon,
                tint: tint,
                colorScheme: colorScheme
            ) {
                openURL(url)
            }
        }
    }

    private func artistPageButton(title: String, icon: String, tint: Color, action: @escaping () -> Void) -> some View {
        SkydownPremiumLinkSurface(
            title: title,
            systemImage: icon,
            tint: tint,
            colorScheme: colorScheme,
            action: action
        )
    }

    private func resolvedURL(_ value: String?, fallback: String) -> String {
        let normalized = value?.trimmingCharacters(in: .whitespacesAndNewlines)
        return (normalized?.isEmpty == false ? normalized : nil) ?? fallback
    }

    private func resolvedOptionalURL(_ value: String?, fallback: String?) -> String? {
        if let value, !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return value.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return fallback
    }

}
