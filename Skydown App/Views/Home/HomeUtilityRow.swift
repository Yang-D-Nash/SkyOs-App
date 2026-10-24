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


struct HomeUtilityRow: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let colorScheme: ColorScheme
    let onOpenMusic: () -> Void
    let onOpenVideo: () -> Void
    let onOpenMerch: () -> Void
    let onOpenSettings: () -> Void
    var hidesThirdPartyMediaSurfaces = false

    private enum UtilityKind: String, Hashable { case music, video, merch, settings }

    private struct UtilityItem {
        let kind: UtilityKind
        let title: String
        let icon: String
        let action: () -> Void
    }

    private var utilities: [UtilityItem] {
        var items = [
            UtilityItem(
                kind: .music,
                title: AppLocalized.text("home.utility.music", fallback: "Music"),
                icon: "music.note",
                action: onOpenMusic
            ),
            UtilityItem(
                kind: .video,
                title: AppLocalized.text("home.utility.videos", fallback: "Videos"),
                icon: "play.rectangle",
                action: onOpenVideo
            ),
            UtilityItem(
                kind: .merch,
                title: AppLocalized.text("home.utility.merch", fallback: "Merch"),
                icon: "bag",
                action: onOpenMerch
            ),
            UtilityItem(
                kind: .settings,
                title: AppLocalized.text("home.utility.settings", fallback: "Settings"),
                icon: "gearshape",
                action: onOpenSettings
            )
        ]

        if hidesThirdPartyMediaSurfaces {
            items.removeAll { $0.kind == .music || $0.kind == .video }
        }

        // Music and film already have explicit hero actions immediately above.
        return items.filter { $0.kind != .music && $0.kind != .video }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
            if !hidesThirdPartyMediaSurfaces { HomeHorizonStatement(colorScheme: colorScheme) }
            Text(
                AppLocalized.text("home.explore.title", fallback: "Portals")
            )
            .font(AppTypography.sectionEyebrow)
            .foregroundColor(AppColors.secondaryText(for: colorScheme))
            .textCase(.uppercase)
            .tracking(1.5)

            LazyVGrid(columns: dynamicTypeSize.isAccessibilitySize ? [GridItem(.flexible())]
                      : [GridItem(.adaptive(minimum: 260), spacing: SkydownLayout.stackSpacingPill)],
                      spacing: SkydownLayout.stackSpacingPill) {
                ForEach(utilities, id: \.kind) { utility in
                    utilityButton(utility)
                }
            }
        }
        .padding(.top, 4)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func utilityButton(_ utility: UtilityItem) -> some View {
        SkydownDestinationCard(title: utility.title, systemImage: utility.icon,
                               tint: utilityTint(for: utility.kind), colorScheme: colorScheme,
                               subtitle: utilitySubtitle(for: utility.kind),
                               action: utility.action)
        .accessibilityIdentifier("home.utility.\(utility.kind.rawValue)")
    }

    private func utilityTint(for kind: UtilityKind) -> Color {
        switch kind {
        case .music:
            return AppColors.accent(for: colorScheme).opacity(0.94)
        case .video:
            return AppColors.accentHighlight(for: colorScheme).opacity(0.94)
        case .merch:
            return AppColors.accentMystic(for: colorScheme).opacity(0.94)
        case .settings:
            return AppColors.text(for: colorScheme).opacity(0.76)
        }
    }

    private func utilitySubtitle(for kind: UtilityKind) -> String {
        switch kind {
        case .music:
            return AppLocalized.text("home.explore.music.detail", fallback: "Artists & releases")
        case .video:
            return AppLocalized.text("home.explore.video.detail", fallback: "Films & projects")
        case .merch:
            return AppLocalized.text("home.explore.shop.detail", fallback: "Collections & pieces")
        case .settings:
            return AppLocalized.text("home.explore.settings.detail", fallback: "Account & app")
        }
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
