import SwiftUI

/// Brand chapters: one deliberate expansion, readable previews, real destination actions.
struct HomeServicesOverview: View {
    let colorScheme: ColorScheme
    var onOpenMerch: (() -> Void)? = nil
    var onOpenStudio: (() -> Void)? = nil
    @State private var expanded: Chapter? = nil
    @State private var showsProjectDraft = false
    @State private var showsBrandStory = false
    @SceneStorage("home.editorial.selected-film") private var selectedFilmSlug = ""
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.colorSchemeContrast) private var contrast

    private enum Chapter: String, CaseIterable, Identifiable {
        case video, studio, development, merch
        var id: String { rawValue }
        var number: String {
            switch self { case .video: return "01"; case .studio: return "02"; case .development: return "03"; case .merch: return "04" }
        }
        var artwork: String {
            switch self {
            case .video: return "SkydownChapterFilm"
            case .studio: return "SkydownChapterStudio"
            case .development: return "SkydownBrandLogo"
            case .merch: return "SkydownChapterPieces"
            }
        }
        var title: String {
            switch self { case .video: return "Video"; case .studio: return "Studio"; case .development: return "Apps & AI"; case .merch: return "Merch" }
        }
        var preview: String {
            switch self {
            case .video: return AppLocalized.text("home.chapter.video.preview", fallback: "Musikvideo und Liveproduktion")
            case .studio: return AppLocalized.text("home.chapter.studio.preview", fallback: "Aufnahme und Postproduktion")
            case .development: return AppLocalized.text("home.chapter.development.preview", fallback: "SKYDOWN")
            case .merch: return AppLocalized.text("home.chapter.merch.preview", fallback: "SKYDOWN Kollektionen")
            }
        }
        var scope: String {
            switch self {
            case .video: return AppLocalized.text("home.chapter.video.scope", fallback: "Musikvideos · Content · Schnitt")
            case .studio: return "Recording · Mixing · Mastering"
            case .development: return AppLocalized.text("home.chapter.development.scope", fallback: "App-Entwicklung · KI-Expertise")
            case .merch: return AppLocalized.text("home.chapter.merch.scope", fallback: "Kollektionen · Designs · Varianten")
            }
        }
        var detail: String {
            switch self {
            case .video: return AppLocalized.text("home.chapter.video.detail", fallback: "Bei Musikvideos synchronisieren wir die Performance mit dem Audiomaster. Für Livefilme verbinden wir die Kameraperspektiven von Bühne und Publikum im Multicam-Schnitt.")
            case .studio: return AppLocalized.text("home.chapter.studio.detail", fallback: "Vor der Aufnahme stimmen wir Arrangement und Vocalspuren ab. Im Mix bearbeiten wir die Einzelspuren und legen die Balance zwischen Stimme und Instrumental fest.")
            case .development: return AppLocalized.text("home.chapter.development.detail", fallback: "SKYDOWN verbindet den Film- und Musikkatalog mit dem Shop. Die App nutzt SwiftUI auf iOS und Jetpack Compose auf Android. Godai unterstützt Text- und Bildanfragen.")
            case .merch: return AppLocalized.text("home.chapter.merch.detail", fallback: "SKYDOWN entwickelt die Motive der Kollektionen. Im Shop findest du die verfügbaren Artikel, Farben und Größen.")
            }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text("SKYDOWN / CREATIVE STUDIO")
                    .font(.inter(.caption2).weight(.semibold)).tracking(1.8)
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                Text(AppLocalized.text("home.chapter.headline", fallback: "Fachbereiche"))
                    .font(AppTypography.heroTitle).skydownLineHeight(.spray)
                    .tracking(-1)
                    .fixedSize(horizontal: false, vertical: true)
                    .foregroundStyle(AppColors.text(for: colorScheme))
                    .accessibilityAddTraits(.isHeader)
                Text(AppLocalized.text("home.chapter.intro", fallback: "Filmproduktion, Tonstudio, Softwareentwicklung und die Kollektionen von SKYDOWN."))
                    .font(.inter(.subheadline))
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
            }

            VStack(spacing: 0) {
                ForEach(Chapter.allCases) { chapter in
                    chapterRow(chapter)
                }
            }
            DisclosureGroup(isExpanded: $showsBrandStory) {
                VStack(alignment: .leading, spacing: 12) {
                    Text(AppLocalized.text("home.story.metaphor_label", fallback: "Our metaphor"))
                        .font(.inter(.caption).weight(.semibold))
                    Text(AppLocalized.text("home.story.metaphor", fallback: "When the sky falls, another horizon begins."))
                        .font(.inter(.title3).weight(.medium))
                        .fixedSize(horizontal: false, vertical: true)
                    Divider()
                    Text(AppLocalized.text("home.story.fact_label", fallback: "Another perspective · a real phenomenon"))
                        .font(.inter(.caption).weight(.semibold))
                    Text(AppLocalized.text("home.story.fact", fallback: "Layers of air at different temperatures can bend light so distant objects appear displaced or distorted. A Fata Morgana is a complex form of superior mirage."))
                        .font(.inter(.body)).fixedSize(horizontal: false, vertical: true)
                    Link(destination: URL(string: "https://cloudatlas.wmo.int/en/mirage.html")!) {
                        Label(AppLocalized.text("home.story.source", fallback: "Source: WMO · Mirages (English)"), systemImage: "arrow.up.right")
                            .font(.inter(.subheadline))
                            .frame(minHeight: SkydownLayout.minimumTouchTarget, alignment: .leading)
                    }
                }
                .foregroundStyle(AppColors.text(for: colorScheme))
                .padding(.top, 12)
            } label: {
                Text(AppLocalized.text("home.story.title", fallback: "Beyond the horizon"))
                    .font(.inter(.subheadline).weight(.medium))
                    .frame(minHeight: SkydownLayout.minimumTouchTarget, alignment: .leading)
            }
            .tint(AppColors.accent(for: colorScheme))
            .accessibilityIdentifier("home.brand_story")
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.24), value: showsBrandStory)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityIdentifier("home.services")
        .sheet(isPresented: $showsProjectDraft) { ProjectInquiryDraftSheet() }
    }

    private func chapterRow(_ chapter: Chapter) -> some View {
        let isExpanded = expanded == chapter
        let tint = AppColors.text(for: colorScheme)
        return VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.24)) {
                    expanded = isExpanded ? nil : chapter
                }
            } label: {
                VStack(alignment: .leading, spacing: 12) {
                    if dynamicTypeSize.isAccessibilitySize {
                        chapterFrame(chapter, expanded: true)
                    }
                    HStack(spacing: 12) {
                        if !dynamicTypeSize.isAccessibilitySize {
                            chapterFrame(chapter, expanded: isExpanded)
                                .frame(width: 82)
                        }
                        VStack(alignment: .leading, spacing: 5) {
                            Text(chapter.title)
                                .font(AppTypography.sectionTitle)
                                .foregroundStyle(tint)
                            Text(chapter.scope)
                                .font(.inter(.subheadline))
                                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                        Image(systemName: isExpanded ? "minus" : "plus")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(tint)
                            .accessibilityHidden(true)
                    }
                }
                .padding(.vertical, 16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(chapter.title). \(chapter.scope)")
            .accessibilityValue(isExpanded ? AppLocalized.text("home.chapter.expanded", fallback: "Aufgeklappt") : AppLocalized.text("home.chapter.collapsed", fallback: "Zugeklappt"))
            .accessibilityHint(AppLocalized.text("home.chapter.toggle_hint", fallback: "Leistungen ein- oder ausblenden"))
            .accessibilityIdentifier("home.services.\(chapter.rawValue)")

            if isExpanded {
                VStack(alignment: .leading, spacing: 16) {
                    Text(chapter.preview)
                        .font(.inter(.headline))
                        .foregroundStyle(AppColors.text(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                    Text(chapter.detail)
                        .font(.inter(.body)).lineSpacing(4)
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                    if chapter == .video || chapter == .development {
                        HomePublicStudioLinks(accent: AppColors.accent(for: colorScheme),
                                              development: chapter == .development,
                                              selectedFilmSlug: $selectedFilmSlug)
                    }
                    if chapter == .studio {
                        VStack(alignment: .leading, spacing: 8) {
                            Label(AppLocalized.text("home.home_services_overview.recording_yang_d_nash", fallback: "Recording · Yang D. Nash (Inhaber)"), systemImage: "mic")
                            Label("Mixing & Mastering · Nicma", systemImage: "slider.horizontal.3")
                        }
                        .font(.inter(.subheadline).weight(.medium))
                        .foregroundStyle(AppColors.text(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                    }
                    if chapter != .merch || onOpenMerch != nil {
                        Button {
                            if chapter == .merch { onOpenMerch?() }
                            else if chapter == .studio, let onOpenStudio { onOpenStudio() }
                            else { showsProjectDraft = true }
                        } label: {
                            HStack(spacing: 10) {
                                Text(chapter == .merch
                                    ? AppLocalized.text("home.chapter.shop", fallback: "Kollektion entdecken")
                                    : (chapter == .studio && onOpenStudio != nil
                                       ? "Studio & Leistungen entdecken"
                                       : AppLocalized.text("home.chapter.project", fallback: "Projekt vorbereiten")))
                                    .font(.inter(.subheadline).weight(.semibold))
                                    .fixedSize(horizontal: false, vertical: true)
                                Spacer(minLength: 8)
                                Image(systemName: "arrow.right")
                                    .foregroundStyle(tint)
                            }
                            .padding(.horizontal, 16).padding(.vertical, 14)
                            .background(AppColors.cardBackground(for: colorScheme), in: RoundedRectangle(cornerRadius: 14))
                            .overlay {
                                RoundedRectangle(cornerRadius: 14).strokeBorder(tint.opacity(0.45), lineWidth: 1)
                            }
                            .foregroundStyle(AppColors.text(for: colorScheme))
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier(chapter == .merch ? "home.services.open_merch" : "home.services.prepare_project.\(chapter.rawValue)")
                        Text(actionPreview(for: chapter))
                            .font(.inter(.caption))
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if chapter == .studio, onOpenStudio != nil {
                        Button(AppLocalized.text("home.home_services_overview.prepare_your_own_project", fallback: "Eigenes Projekt vorbereiten")) { showsProjectDraft = true }
                            .font(.inter(.subheadline))
                            .frame(minHeight: SkydownLayout.minimumTouchTarget)
                            .accessibilityIdentifier("home.services.prepare_studio_project")
                    }
                }
                .padding(.bottom, 20)
            }
        }
        .overlay(alignment: .top) {
            Rectangle()
                .fill(tint.opacity(contrast == .increased ? 0.8 : 0.24))
                .frame(height: contrast == .increased ? 2 : 1)
                .allowsHitTesting(false)
        }
    }

    private func chapterFrame(_ chapter: Chapter, expanded: Bool) -> some View {
        Color.black
            .frame(height: dynamicTypeSize.isAccessibilitySize ? 110 : 76)
            .overlay {
                Image(chapter.artwork)
                    .resizable()
                    .aspectRatio(contentMode: chapter == .development ? .fit : .fill)
                    .scaleEffect(expanded && !reduceMotion && chapter != .development ? 1.07 : 1)
            }
            .clipped()
            .overlay(alignment: .bottomLeading) {
                Text(chapter.number)
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(.white)
                    .padding(4)
                    .background(.black.opacity(0.82))
            }
            .accessibilityHidden(true)
    }

    private func actionPreview(for chapter: Chapter) -> String {
        if chapter == .merch {
            return AppLocalized.text("home.chapter.shop.next", fallback: "Designs, Varianten und Produktdetails im Shop.")
        }
        if chapter == .studio, onOpenStudio != nil {
            return AppLocalized.text("home.chapter.studio.next", fallback: "Studio-Leistungen und Pakete ansehen.")
        }
        return AppLocalized.text("home.chapter.project.next", fallback: "Lokaler Entwurf · kein Versand, keine Buchung.")
    }
}
