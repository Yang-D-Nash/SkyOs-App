import SwiftUI


struct HomeHeroIntroCard: View {
    @ObservedObject var viewModel: HomeViewModel
    let colorScheme: ColorScheme
    let onOpenTrack: () -> Void
    var onOpenArtistPage: ((String) -> Void)? = nil
    var onOpenMusicForArtist: ((String) -> Void)? = nil
    var hidesThirdPartyMediaSurfaces = false
    @ObservedObject private var screenHeaderSettingsStore = ScreenHeaderSettingsStore.shared
    @ObservedObject private var artistPagesStore = ArtistPagesStore.shared

    private var featuredTrack: Track? {
        hidesThirdPartyMediaSurfaces ? nil : viewModel.featuredTrack
    }

    private var featuredArtistPage: ArtistPage? {
        guard let credit = nonempty(featuredTrack?.artistName) else { return nil }
        // A credit can contain several people. Never infer a profile from one substring.
        if case .found(let page) = ArtistPageCatalogResolver.resolve(name: credit, pages: artistPagesStore.pages),
           case .found(let displayMatch) = ArtistPageCatalogResolver.resolve(name: page.artistName, pages: artistPagesStore.pages),
           displayMatch.id == page.id { return page }
        return nil
    }

    private var dynamicTitle: String {
        nonempty(featuredTrack?.trackName) ?? AppLocalized.text("home.hero.title", fallback: "SKYDOWN")
    }
    private var dynamicSubtitle: String {
        if hidesThirdPartyMediaSurfaces {
            return AppLocalized.text("home.hero.subtitle.review", fallback: "AI, tasks, notes and merch")
        }
        return nonempty(featuredTrack?.artistName)
            ?? AppLocalized.text("home.hero.business.subtitle", fallback: "Between the street and the horizon.")
    }
    private var dynamicDetail: String {
        if hidesThirdPartyMediaSurfaces {
            return AppLocalized.text("home.hero.detail.review", fallback: "Create with AI, organize work, and shop from one calm app.")
        }
        let metadata = homeReleaseLine(collectionName: featuredTrack?.collectionName, releaseDate: featuredTrack?.releaseDate)
        return metadata.isEmpty
            ? AppLocalized.text("home.hero.business.detail", fallback: "Music, films and original pieces. Discover the work and the people behind it.")
            : metadata
    }

    var body: some View {
        HomeOpeningScene(
            colorScheme: colorScheme,
            eyebrow: screenHeaderSettingsStore.settings.resolvedHomeEyebrow
                ?? AppLocalized.text("home.cinema.eyebrow", fallback: "Musik · Film · Eigene Wege"),
            title: screenHeaderSettingsStore.settings.resolvedHomeTitle ?? (hidesThirdPartyMediaSurfaces ? dynamicTitle
                : AppLocalized.text("home.cinema.title", fallback: "WENN DER\nHIMMEL FÄLLT.")),
            subtitle: screenHeaderSettingsStore.settings.resolvedHomeSubtitle ?? (hidesThirdPartyMediaSurfaces ? dynamicSubtitle
                : AppLocalized.text("home.cinema.subtitle", fallback: "Öffnet sich ein neuer Horizont.\nWillkommen in unserer Welt.")),
            detail: screenHeaderSettingsStore.settings.resolvedHomeDetail ?? (hidesThirdPartyMediaSurfaces ? dynamicDetail : ""),
            imageURL: screenHeaderSettingsStore.settings.resolvedHomeImageURL,
            onOpenWork: hidesThirdPartyMediaSurfaces ? nil : openMusic
        ) {
            if !hidesThirdPartyMediaSurfaces {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
                    Button(action: openMusic) {
                        HStack {
                            Text(AppLocalized.text("home.cinema.action.music", fallback: "Die Musik entdecken"))
                                .font(AppTypography.primaryAction)
                            Spacer(minLength: 12)
                            HomeCinemaActionIndicator(colorScheme: colorScheme)
                        }
                        .foregroundStyle(AppColors.text(for: colorScheme))
                        .frame(maxWidth: .infinity, minHeight: 54)
                        .contentShape(Rectangle())
                        .overlay(alignment: .bottom) {
                            Rectangle().fill(AppColors.secondaryText(for: colorScheme).opacity(0.25)).frame(height: 1)
                        }
                    }
                    .buttonStyle(HomeCinemaActionStyle())
                    .accessibilityIdentifier("home.music.open")

                    if let artist = featuredArtistPage?.artistName, let onOpenArtistPage {
                        secondaryAction(title: String(format: AppLocalized.text("music.journey.artist_named", fallback: "Zu %@"), artist),
                            icon: "person.crop.circle", action: { onOpenArtistPage(artist) })
                            .accessibilityIdentifier("home.artist.open")
                    }
                }
                .padding(.top, SkydownLayout.stackSpacingMicro)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private func secondaryAction(title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: SkydownLayout.stackSpacingCompact) {
                Image(systemName: icon).accessibilityHidden(true)
                Text(title).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: SkydownLayout.stackSpacingCompact)
                Image(systemName: "chevron.forward").accessibilityHidden(true)
            }
            .font(AppTypography.bodyCaption)
            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
            .frame(maxWidth: .infinity, minHeight: SkydownActionTokens.minimumTarget, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(SkydownTactileButtonStyle())
    }

    private func nonempty(_ value: String?) -> String? {
        guard let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty else { return nil }
        return trimmed
    }

    private func openMusic() {
        if let page = featuredArtistPage, let onOpenMusicForArtist {
            onOpenMusicForArtist(page.catalogLookupName)
        } else {
            onOpenTrack()
        }
    }
}
