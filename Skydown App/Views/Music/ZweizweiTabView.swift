import SwiftUI

private enum ZweizweiDestination: Equatable {
    case hub
    case catalog
    case artistPage(String)
    case nicma
}

struct ZweizweiTabView: View {
    @Environment(\.accessibilityReduceMotion) private var accessibilityReduceMotion
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.openURL) private var openURL
    @EnvironmentObject private var services: AppServices
    @ObservedObject private var screenHeaderSettingsStore = ScreenHeaderSettingsStore.shared
    @ObservedObject private var artistPagesStore = ArtistPagesStore.shared
    @State private var destination: ZweizweiDestination = .catalog
    @State private var catalogInitialArtist: String?
    @State private var catalogEntryRequestRevision = 0
    @State private var handledCatalogEntryRequestRevision = 0
    @State private var highlightedSocialArtist = "JANNO"
    let artistPageRequest: String?
    let onConsumeArtistPageRequest: () -> Void
    var catalogArtistRequest: String? = nil
    var onConsumeCatalogArtistRequest: (String) -> Void = { _ in }
    let onOpenCart: () -> Void
    let onOpenProfile: () -> Void
    let onOpenSettings: () -> Void
    let onGuestSignIn: (() -> Void)?

    var body: some View {
        Group {
            switch destination {
            case .hub:
                NavigationStack {
                    GeometryReader { proxy in
                        let layout = SkydownResponsiveLayout(availableWidth: proxy.size.width)
                        let contentWidth = min(
                            layout.contentMaxWidth,
                            max(proxy.size.width - (layout.horizontalPadding * 2), 0)
                        )
                        let isShortHubHeight = !layout.prefersDesktopChrome && proxy.size.height < 760
                        let sectionSpacing = isShortHubHeight ? max(layout.sectionSpacing - 4, 8) : layout.sectionSpacing
                        let topPadding = isShortHubHeight ? 10.0 : SkydownLayout.screenTopPadding
                        let bottomPadding = isShortHubHeight ? 14.0 : SkydownLayout.screenBottomPadding

                        ScrollView(.vertical, showsIndicators: true) {
                            LazyVStack(alignment: .leading, spacing: sectionSpacing) {
                                BrandHeroSurface(
                                    colorScheme: colorScheme,
                                    eyebrow: screenHeaderSettingsStore.settings.resolvedMusicHubEyebrow
                                        ?? AppLocalized.text("music.hub.hero.eyebrow.fallback", fallback: "Skydown"),
                                    title: screenHeaderSettingsStore.settings.resolvedMusicHubTitle
                                        ?? AppLocalized.text("music.hub.hero.title.fallback", fallback: "Music"),
                                    subtitle: screenHeaderSettingsStore.settings.resolvedMusicHubSubtitle
                                        ?? AppLocalized.text("music.hub.hero.subtitle.fallback", fallback: "One hub · three paths."),
                                    detail: screenHeaderSettingsStore.settings.resolvedMusicHubDetail
                                        ?? AppLocalized.text("music.hub.hero.detail.fallback", fallback: "Catalog, releases, studio."),
                                    backgroundImageURL: screenHeaderSettingsStore.settings.resolvedMusicHubImageURL,
                                    accent: AppColors.spotify(for: colorScheme),
                                    secondaryAccent: AppColors.accent(for: colorScheme),
                                    marks: [.zweizwei],
                                    world: .music,
                                    edgeToEdge: true,
                                    blendsWithWorld: true,
                                    onSurfaceTap: {
                                        catalogInitialArtist = "JANNO"
                                        withAnimation(
                SkydownMotion.preferredScreenTransition(accessibilityReduceMotion: accessibilityReduceMotion)
            ) {
                                            destination = .catalog
                                        }
                                    }
                                ) {
                                    HStack(spacing: SkydownLayout.stackSpacingPill) {
                                        BrandHeroPill(
                                            text: AppLocalized.text("music.hub.pill.catalog", fallback: "Catalog"),
                                            colorScheme: colorScheme,
                                            tint: AppColors.spotify(for: colorScheme),
                                            onTap: {
                                                catalogInitialArtist = "JANNO"
                                                withAnimation(
                SkydownMotion.preferredScreenTransition(accessibilityReduceMotion: accessibilityReduceMotion)
            ) {
                                                    destination = .catalog
                                                }
                                            }
                                        )
                                        BrandHeroPill(
                                            text: AppLocalized.text("music.hub.pill.studio", fallback: "Studio"),
                                            colorScheme: colorScheme,
                                            tint: AppColors.accentMystic(for: colorScheme),
                                            onTap: {
                                                withAnimation(
                SkydownMotion.preferredScreenTransition(accessibilityReduceMotion: accessibilityReduceMotion)
            ) {
                                                    destination = .nicma
                                                }
                                            }
                                        )
                                    }
                                }

                                if layout.prefersThreeColumn && !isShortHubHeight {
                                    HStack(spacing: SkydownLayout.stackSpacingCompact) {
                                        MusicHubStatusCard(
                                            title: AppLocalized.text("music.hub.status.catalog_title", fallback: "Catalog"),
                                            value: AppLocalized.text("music.hub.status.catalog_value", fallback: "Artists · tracks · pages"),
                                            accent: AppColors.spotify(for: colorScheme)
                                        )
                                        MusicHubStatusCard(
                                            title: AppLocalized.text("music.hub.status.studio_title", fallback: "Studio"),
                                            value: AppLocalized.text("music.hub.status.studio_value", fallback: "Record · mix · master"),
                                            accent: AppColors.accentMystic(for: colorScheme)
                                        )
                                    }
                                }

                                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                                    Text(AppLocalized.text("music.hub.section.direct_entry", fallback: "Direct entry"))
                                        .font(.inter(.caption).weight(.semibold))
                                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                                    compactMusicHubAction(
                                        title: AppLocalized.text("music.hub.pill.catalog", fallback: "Catalog"),
                                        systemImage: "waveform.circle.fill",
                                        accent: AppColors.spotify(for: colorScheme),
                                        accessibilityID: "music.hub.open_catalog"
                                    ) {
                                        catalogInitialArtist = "JANNO"
                                        withAnimation(
                SkydownMotion.preferredScreenTransition(accessibilityReduceMotion: accessibilityReduceMotion)
            ) {
                                            destination = .catalog
                                        }
                                    }
                                    HStack(spacing: SkydownLayout.stackSpacingMicro) {
                                        compactMusicHubAction(
                                            title: AppLocalized.text("music.hub.pill.studio", fallback: "Studio"),
                                            systemImage: "sparkles",
                                            accent: AppColors.accentMystic(for: colorScheme),
                                            accessibilityID: "music.hub.open_studio"
                                        ) {
                                            withAnimation(
                SkydownMotion.preferredScreenTransition(accessibilityReduceMotion: accessibilityReduceMotion)
            ) {
                                                destination = .nicma
                                            }
                                        }
                                    }
                                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
                                        Text(AppLocalized.text("music.hub.section.artist_links", fallback: "Artist links"))
                                            .font(.inter(.caption2).weight(.semibold))
                                            .foregroundColor(AppColors.secondaryText(for: colorScheme))
                                        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
                                            ForEach(musicHubSocialDestinations, id: \.id) { destination in
                                                compactMusicHubSocialLink(
                                                    destination: destination,
                                                    secondaryAction: .instagram
                                                )
                                            }
                                        }
                                    }
                                }
                            }
                            .frame(maxWidth: contentWidth, alignment: .leading)
                            .padding(.horizontal, layout.horizontalPadding)
                            .padding(.top, topPadding)
                            .padding(.bottom, bottomPadding)
                            .frame(maxWidth: .infinity, alignment: .top)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                        .accessibilityIdentifier("music.hub.root")
                    }
                    .background(
                        AppColors.screenGradient(
                            for: colorScheme,
                            secondaryAccent: AppColors.spotify(for: colorScheme)
                        )
                        .overlay {
                            SkydownAtmosphereBackdrop(colorScheme: colorScheme, world: .music)
                        }
                        .ignoresSafeArea()
                    )
                    .navigationTitle(AppLocalized.text("nav.title.music", fallback: "Music"))
                    .navigationBarTitleDisplayMode(.inline)
                    .skydownNavigationChrome(colorScheme: colorScheme)
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            AppSessionToolbarActions(
                                onOpenCart: onOpenCart,
                                onOpenProfile: onOpenProfile,
                                onOpenSettings: onOpenSettings,
                                onGuestSignIn: onGuestSignIn
                            )
                        }
                    }
                }

            case .catalog:
                MusicView(
                    brand: .zweizwei,
                    initialArtist: catalogInitialArtist,
                    entryRequestRevision: catalogEntryRequestRevision,
                    handledEntryRequestRevision: $handledCatalogEntryRequestRevision,
                    onOpenStudio: {
                        catalogInitialArtist = highlightedSocialArtist
                        destination = .nicma
                    },
                    onArtistContextChange: { highlightedSocialArtist = $0 },
                    onOpenCart: onOpenCart,
                    onOpenProfile: onOpenProfile,
                    onOpenSettings: onOpenSettings,
                    onGuestSignIn: onGuestSignIn
                )

            case .artistPage(let artistName):
                ArtistPageView(
                    authManager: services.authManager,
                    store: artistPagesStore,
                    brand: ArtistPageCatalogResolver.brand(for: artistName, pages: artistPagesStore.pages, fallback: musicCatalogArtistPageBrand(artistName)),
                    artistName: artistName,
                    onBack: {
                        withAnimation(
                            SkydownMotion.preferredScreenTransition(
                                accessibilityReduceMotion: accessibilityReduceMotion
                            )
                        ) {
                            destination = .catalog
                        }
                    }
                )

            case .nicma:
                NicmaProducerView {
                    withAnimation(
                SkydownMotion.preferredScreenTransition(accessibilityReduceMotion: accessibilityReduceMotion)
            ) {
                        destination = .catalog
                    }
                }
            }
        }
        .skydownSceneMotion(trigger: destination, axis: .horizontal, travel: 24)
        .skydownSelectionFeedback(trigger: destination)
        .onAppear {
            openRequestedArtistPageIfNeeded(artistPageRequest)
            openRequestedCatalogIfNeeded(catalogArtistRequest)
        }
        .onChange(of: artistPageRequest) { _, newValue in
            openRequestedArtistPageIfNeeded(newValue)
        }
        .onChange(of: catalogArtistRequest) { _, newValue in
            openRequestedCatalogIfNeeded(newValue)
        }
    }

    private func openRequestedCatalogIfNeeded(_ artistName: String?) {
        let requested = artistName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !requested.isEmpty else { return }
        if case .ambiguous = ArtistPageCatalogResolver.resolve(name: requested, pages: artistPagesStore.pages) {
            if let artistName { onConsumeCatalogArtistRequest(artistName) }; return
        }
        let pageBrand = ArtistPageCatalogResolver.brand(for: requested, pages: artistPagesStore.pages, fallback: musicCatalogArtistPageBrand(requested))
        catalogInitialArtist = artistPagesStore.page(for: pageBrand, artistName: requested).artistName
        catalogEntryRequestRevision &+= 1
        highlightedSocialArtist = requested
        withAnimation(SkydownMotion.preferredScreenTransition(accessibilityReduceMotion: accessibilityReduceMotion)) {
            destination = .catalog
        }
        if let artistName { onConsumeCatalogArtistRequest(artistName) }
    }

    private func openRequestedArtistPageIfNeeded(_ artistName: String?) {
        let requestedArtist = artistName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !requestedArtist.isEmpty else { return }
        if case .ambiguous = ArtistPageCatalogResolver.resolve(name: requestedArtist, pages: artistPagesStore.pages) { onConsumeArtistPageRequest(); return }
        let pageBrand = ArtistPageCatalogResolver.brand(for: requestedArtist, pages: artistPagesStore.pages, fallback: musicCatalogArtistPageBrand(requestedArtist))
        let requestedPage = artistPagesStore.page(for: pageBrand, artistName: requestedArtist)
        highlightedSocialArtist = requestedPage.artistName
        withAnimation(
                SkydownMotion.preferredScreenTransition(accessibilityReduceMotion: accessibilityReduceMotion)
            ) {
            if requestedPage.catalogLookupName.caseInsensitiveCompare("NICMA STUDIO") == .orderedSame {
                destination = .nicma
            } else {
                catalogInitialArtist = requestedPage.artistName
                destination = .artistPage(requestedPage.artistName)
            }
        }
        onConsumeArtistPageRequest()
    }

    private func compactMusicHubAction(
        title: String,
        systemImage: String,
        accent: Color,
        accessibilityID: String? = nil,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: SkydownLayout.stackSpacingMicro) {
                Image(systemName: systemImage)
                    .font(.footnote.weight(.semibold))
                Text(title)
                    .font(.inter(.subheadline).weight(.semibold))
                Spacer(minLength: 0)
            }
            .foregroundColor(AppColors.text(for: colorScheme))
            .padding(.horizontal, 12)
            .padding(.vertical, 11)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous)
                    .fill(AppColors.secondaryBackground(for: colorScheme))
            )
            .overlay(
                RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous)
                    .stroke(accent.opacity(0.35), lineWidth: 1)
            )
        }
        .accessibilityIdentifier(accessibilityID ?? title)
        .buttonStyle(.plain)
        .skydownTactileAction()
    }

    private var musicHubSocialDestinations: [MusicInstagramDestination] {
        let fallbackByArtistName = artistInstagramDestinations
        var pages = artistPagesStore.pages(for: .zweizwei)
        if case .found(let producer) = ArtistPageCatalogResolver.resolve(name: "NICMA MUSIC", pages: artistPagesStore.pages) { pages.append(producer) }
        let preferredArtistOrder = ArtistPageCatalogResolver.orderedNames(pages: pages, seeds: zweizweiCanonicalArtists)
        let dynamicArtists = preferredArtistOrder.map { artistName -> MusicInstagramDestination? in
            let pageBrand = ArtistPageCatalogResolver.brand(for: artistName, pages: artistPagesStore.pages, fallback: musicCatalogArtistPageBrand(artistName))
            let page = artistPagesStore.page(for: pageBrand, artistName: artistName)
            let fallback = fallbackByArtistName[musicArtistKey(page.catalogLookupName)]
            let resolvedInstagram = page.instagramURL?.trimmingCharacters(in: .whitespacesAndNewlines)
            let resolvedSpotify = page.spotifyURL?.trimmingCharacters(in: .whitespacesAndNewlines)
            let fallbackURL = instagramSearchURLString(for: page.catalogLookupName)
            return MusicInstagramDestination(
                id: fallback?.id ?? "artist_\(artistPageSlug(from: artistName))",
                title: artistName,
                handle: musicHubInstagramHandle(from: (resolvedInstagram?.isEmpty == false) ? resolvedInstagram! : (fallback?.urlString ?? fallbackURL))
                    ?? fallback?.handle
                    ?? artistName,
                urlString: (resolvedInstagram?.isEmpty == false) ? resolvedInstagram! : (fallback?.urlString ?? fallbackURL),
                helper: fallback?.helper,
                spotifyURLString: (resolvedSpotify?.isEmpty == false) ? resolvedSpotify : (fallback?.spotifyURLString ?? spotifySearchURLString(for: page.catalogLookupName)),
                artistPageName: artistName
            )
        }

        return dynamicArtists.compactMap { destination in
            guard let destination else { return nil }
            let trimmedURL = destination.urlString.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmedURL.isEmpty else { return nil }
            return destination
        }
    }

    private func musicHubInstagramHandle(from urlString: String) -> String? {
        guard let url = URL(string: urlString) else { return nil }
        if url.path.contains("/explore/search") { return nil }
        let pathParts = url.pathComponents.filter { $0 != "/" && !$0.isEmpty }
        guard let firstPart = pathParts.first?.trimmingCharacters(in: .whitespacesAndNewlines), !firstPart.isEmpty else {
            return nil
        }
        return firstPart.hasPrefix("@") ? firstPart : "@\(firstPart)"
    }

    private func musicHubSocialAccent(for destination: MusicInstagramDestination) -> Color {
        switch musicArtistKey(destination.title) {
        case "janno":
            return AppColors.accent(for: colorScheme)
        case "yangdnash":
            return AppColors.accentHighlight(for: colorScheme)
        case "mave040":
            return AppColors.accentHighlight(for: colorScheme)
        case "dangu", "dangu61":
            return AppColors.accentMystic(for: colorScheme)
        case "thadude":
            return AppColors.accent(for: colorScheme)
        default:
            return AppColors.spotify(for: colorScheme)
        }
    }

    private func instagramSearchURLString(for artistName: String) -> String {
        let query = artistName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? artistName
        return "https://www.instagram.com/explore/search/keyword/?q=\(query)"
    }

    private func spotifySearchURLString(for artistName: String) -> String {
        let query = artistName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? artistName
        return "https://open.spotify.com/search/\(query)"
    }

    private var instagramGradientColors: [Color] {
        [
            Color(red: 0.99, green: 0.74, blue: 0.28),
            Color(red: 0.98, green: 0.36, blue: 0.45),
            Color(red: 0.74, green: 0.20, blue: 0.73),
            Color(red: 0.32, green: 0.35, blue: 0.89)
        ]
    }

    private func openMusicHubArtistPage(for destination: MusicInstagramDestination) {
        highlightedSocialArtist = destination.title
        guard let artistName = destination.artistPageName else { return }
        withAnimation(
                SkydownMotion.preferredScreenTransition(accessibilityReduceMotion: accessibilityReduceMotion)
            ) {
            self.destination = .artistPage(artistName)
        }
    }

    private func openMusicHubSpotify(for destination: MusicInstagramDestination) {
        highlightedSocialArtist = destination.title
        guard let url = destination.spotifyURL else { return }
        openURL(url)
    }

    private func compactMusicHubArtistAction(
        title: String,
        systemImage: String,
        tint: Color,
        accessibilityID: String,
        isEnabled: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: SkydownLayout.stackSpacingTick) {
                Image(systemName: systemImage)
                    .font(.caption.weight(.semibold))
                Text(title)
                    .font(.inter(.caption2).weight(.bold))
                    .lineLimit(1)
            }
            .foregroundColor(isEnabled ? tint : AppColors.secondaryText(for: colorScheme))
            .padding(.horizontal, 9)
            .padding(.vertical, 7)
            .background(
                Capsule(style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: isEnabled
                                ? [
                                    AppColors.secondaryBackground(for: colorScheme).opacity(colorScheme == .dark ? 0.78 : 0.68),
                                    tint.opacity(colorScheme == .dark ? 0.24 : 0.16),
                                    tint.opacity(colorScheme == .dark ? 0.14 : 0.10)
                                ]
                                : [
                                    AppColors.secondaryBackground(for: colorScheme).opacity(0.70),
                                    AppColors.secondaryBackground(for: colorScheme).opacity(0.58)
                                ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(
                        isEnabled ? tint.opacity(0.46) : AppColors.secondaryText(for: colorScheme).opacity(0.20),
                        lineWidth: 1
                    )
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [
                                .white.opacity(colorScheme == .dark ? 0.22 : 0.30),
                                tint.opacity(isEnabled ? 0.42 : 0.10)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.8
                    )
            )
            .accessibilityElement(children: .ignore)
            .accessibilityIdentifier(accessibilityID)
            .accessibilityLabel(title)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .skydownTactileAction()
        .accessibilityElement(children: .ignore)
        .accessibilityIdentifier(accessibilityID)
        .accessibilityLabel(title)
    }

    private enum MusicHubSecondaryArtistAction {
        case instagram
        case spotify
    }

    private func compactMusicHubSocialLink(
        destination: MusicInstagramDestination,
        secondaryAction: MusicHubSecondaryArtistAction
    ) -> some View {
        let accent = musicHubSocialAccent(for: destination)
        let isActive = destination.title == highlightedSocialArtist
        return HStack(alignment: .center, spacing: SkydownLayout.stackSpacingPill) {
            ZStack {
                Circle()
                    .fill(accent.opacity(isActive ? 0.34 : 0.20))
                Image(systemName: "person.crop.circle")
                    .font(.caption.weight(.bold))
                    .foregroundColor(isActive ? .white : accent)
            }
            .frame(width: 24, height: 24)

            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingHairline) {
                Text(destination.title)
                    .font(.inter(.caption).weight(.semibold))
                    .foregroundColor(AppColors.text(for: colorScheme))
                Text(destination.handle)
                    .font(.inter(.caption2).weight(.medium))
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    .lineLimit(1)
            }

            Spacer(minLength: 6)

            HStack(spacing: SkydownLayout.stackSpacingTick) {
                compactMusicHubArtistAction(
                    title: "Artist Page",
                    systemImage: "person.text.rectangle",
                    tint: accent,
                    accessibilityID: "music.hub.artist_page.\(destination.id)",
                    isEnabled: destination.artistPageName != nil
                ) {
                    openMusicHubArtistPage(for: destination)
                }

                compactMusicHubArtistAction(
                    title: secondaryAction == .instagram ? "Insta" : "Spotify",
                    systemImage: secondaryAction == .instagram ? "arrow.up.right" : "music.note",
                    tint: secondaryAction == .instagram ? accent : AppColors.spotify(for: colorScheme),
                    accessibilityID: secondaryAction == .instagram
                        ? "music.hub.instagram.\(destination.id)"
                        : "music.hub.spotify.\(destination.id)",
                    isEnabled: secondaryAction == .instagram || destination.spotifyURL != nil
                ) {
                    if secondaryAction == .instagram, let url = URL(string: destination.urlString) {
                        highlightedSocialArtist = destination.title
                        openURL(url)
                    } else {
                        openMusicHubSpotify(for: destination)
                    }
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: SkydownLayout.tightRadius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            AppColors.secondaryBackground(for: colorScheme),
                            accent.opacity(0.08),
                            instagramGradientColors[1].opacity(isActive ? 0.18 : 0.10),
                            instagramGradientColors[2].opacity(isActive ? 0.18 : 0.10)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.tightRadius, style: .continuous)
                .stroke(accent.opacity(isActive ? 0.58 : 0.32), lineWidth: isActive ? 1.4 : 1)
        )
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.tightRadius, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: instagramGradientColors.map { $0.opacity(isActive ? 0.55 : 0.28) },
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: isActive ? 1.6 : 1
                )
        )
        .accessibilityIdentifier("music.hub.artist_link.\(destination.id)")
    }
}
