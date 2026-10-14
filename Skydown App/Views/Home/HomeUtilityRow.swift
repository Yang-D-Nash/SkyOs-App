import SwiftUI

/// Business offerings are informational; navigation stays explicit and separate.
struct HomeServicesOverview: View {
    let colorScheme: ColorScheme
    @State private var showsProjectDraft = false

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            Text(AppLocalized.text("home.services.title", fallback: "What we create"))
                .font(AppTypography.sectionHeadline)
                .foregroundStyle(AppColors.text(for: colorScheme))
            service("video", title: "Video", fallback: "Video production and creative projects.")
            service("studio", title: "Studio", fallback: "Recording, mixing and mastering.")
            service("development", title: "Apps & AI", fallback: "App development and AI expertise for your project.")
            service("merch", title: "Merch", fallback: "Clothing and pieces from our brand.")
            Button { showsProjectDraft = true } label: {
                Label(AppLocalized.text("project.draft.title", fallback: "Prepare a project"), systemImage: "square.and.pencil")
                    .font(AppTypography.sectionHeadline)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            }
            .accessibilityIdentifier("home.services.prepare_project")
        }
        .padding(SkydownLayout.panelPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .skydownPanelSurface(colorScheme: colorScheme, accent: AppColors.accent(for: colorScheme))
        .accessibilityIdentifier("home.services")
        .sheet(isPresented: $showsProjectDraft) { ProjectInquiryDraftSheet() }
    }

    private func service(_ id: String, title: String, fallback: String) -> some View {
        DisclosureGroup {
            Text(AppLocalized.text("home.services.\(id).detail", fallback: fallback))
                .font(AppTypography.bodyCaption)
                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 8)
        } label: {
            Text(AppLocalized.text("home.services.\(id).title", fallback: title))
                .font(AppTypography.sectionHeadline)
                .foregroundStyle(AppColors.text(for: colorScheme))
                .frame(minHeight: 44, alignment: .leading)
        }
        .tint(AppColors.accent(for: colorScheme))
        .accessibilityIdentifier("home.services.\(id)")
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

        return items
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
            Text(
                AppLocalized.text("home.explore.title", fallback: "Portals")
            )
            .font(AppTypography.sectionEyebrow)
            .foregroundColor(AppColors.secondaryText(for: colorScheme))
            .textCase(.uppercase)
            .tracking(1.5)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: SkydownLayout.stackSpacingPill),
                                     count: dynamicTypeSize.isAccessibilitySize ? 1 : 2),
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
        let zweizweiPage = artistPagesStore.page(for: .zweizwei, artistName: "JANNO")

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
                instagramURL: resolvedURL(
                    zweizweiPage.instagramURL,
                    fallback: "https://www.instagram.com/zweizwei_music/"
                ),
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
