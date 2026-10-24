import SwiftUI

/// Brand chapters: one deliberate expansion, readable previews, real destination actions.
struct HomeServicesOverview: View {
    let colorScheme: ColorScheme
    var onOpenMerch: (() -> Void)? = nil
    var onOpenStudio: (() -> Void)? = nil
    @State private var expanded: Chapter? = nil
    @State private var showsProjectDraft = false
    @State private var showsBrandStory = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private enum Chapter: String, CaseIterable, Identifiable {
        case video, studio, development, merch
        var id: String { rawValue }
        var number: String {
            switch self { case .video: return "01"; case .studio: return "02"; case .development: return "03"; case .merch: return "04" }
        }
        var icon: String {
            switch self { case .video: return "viewfinder"; case .studio: return "waveform"; case .development: return "curlybraces"; case .merch: return "tshirt" }
        }
        var title: String {
            switch self { case .video: return "Video"; case .studio: return "Studio"; case .development: return "Apps & AI"; case .merch: return "Merch" }
        }
        var preview: String {
            switch self {
            case .video: return AppLocalized.text("home.chapter.video.preview", fallback: "Konzept. Kamera. Schnitt.")
            case .studio: return AppLocalized.text("home.chapter.studio.preview", fallback: "Dein Sound. Klar ausgearbeitet.")
            case .development: return AppLocalized.text("home.chapter.development.preview", fallback: "Aus einer Idee wird ein Produkt.")
            case .merch: return AppLocalized.text("home.chapter.merch.preview", fallback: "Die Marke wird tragbar.")
            }
        }
        var detail: String {
            switch self {
            case .video: return AppLocalized.text("home.chapter.video.detail", fallback: "Musikvideos, Content und visuelle Projekte – vom ersten Gedanken bis zum fertigen Schnitt. Gemeinsam klären wir Format, Stil und Umfang.")
            case .studio: return AppLocalized.text("home.chapter.studio.detail", fallback: "Recording, Mixing und Mastering. Wir arbeiten an Performance, Klang und einem Ergebnis, das zur Musik passt.")
            case .development: return AppLocalized.text("home.chapter.development.detail", fallback: "App-Entwicklung und KI-Expertise für konkrete Aufgaben. Erst das Problem verstehen, dann Funktionen und Umsetzung sinnvoll aufbauen.")
            case .merch: return AppLocalized.text("home.chapter.merch.detail", fallback: "Eigene Pieces und Kollektionen von 22kydwn. Entdecke verfügbare Designs, Varianten und Produktdetails direkt im Shop.")
            }
        }
    }

    private func accent(_ chapter: Chapter) -> Color {
        switch chapter {
        case .video: return AppColors.accentHighlight(for: colorScheme)
        case .studio: return AppColors.accent(for: colorScheme)
        case .development: return AppColors.accentMystic(for: colorScheme)
        case .merch: return AppColors.text(for: colorScheme)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Rectangle().fill(AppColors.accent(for: colorScheme)).frame(width: 26, height: 2)
                    Text("22KYDWN / CREATIVE STUDIO")
                        .font(.caption2.weight(.semibold)).tracking(1.8)
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                }
                Text(AppLocalized.text("home.chapter.headline", fallback: "Eine Idee.\nDeine Handschrift."))
                    .font(AppTypography.heroTitle)
                    .tracking(-1)
                    .fixedSize(horizontal: false, vertical: true)
                    .foregroundStyle(AppColors.text(for: colorScheme))
                Text(AppLocalized.text("home.chapter.intro", fallback: "22kydwn brings ZweiZwei and Skydown together: music, film, digital ideas and original pieces."))
                    .font(.subheadline)
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
            }

            VStack(spacing: 10) {
                ForEach(Chapter.allCases) { chapter in
                    chapterCard(chapter)
                }
            }
            DisclosureGroup(isExpanded: $showsBrandStory) {
                VStack(alignment: .leading, spacing: 12) {
                    Text(AppLocalized.text("home.story.metaphor_label", fallback: "Our metaphor"))
                        .font(.caption.weight(.semibold))
                    Text(AppLocalized.text("home.story.metaphor", fallback: "When the sky falls, another horizon begins."))
                        .font(.title3.weight(.medium))
                        .fixedSize(horizontal: false, vertical: true)
                    Divider()
                    Text(AppLocalized.text("home.story.fact_label", fallback: "Another perspective · a real phenomenon"))
                        .font(.caption.weight(.semibold))
                    Text(AppLocalized.text("home.story.fact", fallback: "Layers of air at different temperatures can bend light so distant objects appear displaced or distorted. A Fata Morgana is a complex form of superior mirage."))
                        .font(.body).fixedSize(horizontal: false, vertical: true)
                    Link(destination: URL(string: "https://cloudatlas.wmo.int/en/mirage.html")!) {
                        Label(AppLocalized.text("home.story.source", fallback: "Source: WMO · Mirages (English)"), systemImage: "arrow.up.right")
                            .font(.subheadline)
                            .frame(minHeight: SkydownLayout.minimumTouchTarget, alignment: .leading)
                    }
                }
                .foregroundStyle(AppColors.text(for: colorScheme))
                .padding(.top, 12)
            } label: {
                Label(AppLocalized.text("home.story.title", fallback: "Beyond the horizon"), systemImage: "sparkles")
                    .font(.subheadline.weight(.medium))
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

    private func chapterCard(_ chapter: Chapter) -> some View {
        let isExpanded = expanded == chapter
        let tint = accent(chapter)
        return VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.24)) {
                    expanded = isExpanded ? nil : chapter
                }
            } label: {
                HStack(alignment: .center, spacing: 14) {
                    VStack(spacing: 8) {
                        Text(chapter.number).font(.caption2.monospaced().weight(.medium))
                        Image(systemName: chapter.icon).font(.title3.weight(.medium))
                    }
                    .foregroundStyle(tint)
                    .frame(width: 40)
                    VStack(alignment: .leading, spacing: 5) {
                        Text(chapter.title).font(AppTypography.sectionTitle).tracking(-0.4)
                            .foregroundStyle(AppColors.text(for: colorScheme))
                        Text(chapter.preview).font(.subheadline)
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: isExpanded ? "minus" : "plus")
                        .font(.body.weight(.medium))
                        .foregroundStyle(tint)
                        .frame(minWidth: 24, minHeight: 44)
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(chapter.title). \(chapter.preview)")
            .accessibilityValue(isExpanded ? AppLocalized.text("home.chapter.expanded", fallback: "Aufgeklappt") : AppLocalized.text("home.chapter.collapsed", fallback: "Zugeklappt"))
            .accessibilityHint(AppLocalized.text("home.chapter.toggle_hint", fallback: "Leistungen ein- oder ausblenden"))
            .accessibilityIdentifier("home.services.\(chapter.rawValue)")

            if isExpanded {
                VStack(alignment: .leading, spacing: 16) {
                    Rectangle().fill(tint.opacity(0.22)).frame(height: 1)
                    Text(chapter.detail)
                        .font(.body).lineSpacing(4)
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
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
                                    .font(.subheadline.weight(.semibold))
                                Spacer(minLength: 8)
                                Image(systemName: "arrow.up.right")
                            }
                            .padding(.horizontal, 16).padding(.vertical, 14)
                            .background(tint.opacity(colorScheme == .dark ? 0.16 : 0.08), in: RoundedRectangle(cornerRadius: 14))
                            .foregroundStyle(AppColors.text(for: colorScheme))
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier(chapter == .merch ? "home.services.open_merch" : "home.services.prepare_project.\(chapter.rawValue)")
                    }
                    if chapter == .studio, onOpenStudio != nil {
                        Button("Eigenes Projekt vorbereiten") { showsProjectDraft = true }
                            .font(.subheadline)
                            .frame(minHeight: SkydownLayout.minimumTouchTarget)
                            .accessibilityIdentifier("home.services.prepare_studio_project")
                    }
                }
                .padding(.horizontal, dynamicTypeSize.isAccessibilitySize ? 18 : 24)
                .padding(.bottom, 20)
            }
        }
        .background(AppColors.secondaryBackground(for: colorScheme).opacity(colorScheme == .dark ? 0.65 : 0.9),
                    in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(tint.opacity(isExpanded ? 0.36 : 0.10), lineWidth: 1)
                .allowsHitTesting(false)
        }
    }
}
