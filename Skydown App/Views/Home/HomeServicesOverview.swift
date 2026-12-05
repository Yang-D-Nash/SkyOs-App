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
    @Environment(\.colorSchemeContrast) private var contrast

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
            case .video: return AppLocalized.text("home.chapter.video.detail", fallback: "Musikvideos, Content und visuelle Projekte – vom ersten Gedanken bis zum fertigen Schnitt. Gemeinsam klären wir Format, Stil und Umfang.")
            case .studio: return AppLocalized.text("home.chapter.studio.detail", fallback: "Recording, Mixing und Mastering. Wir arbeiten an Performance, Klang und einem Ergebnis, das zur Musik passt.")
            case .development: return AppLocalized.text("home.chapter.development.detail", fallback: "App-Entwicklung und KI-Expertise für konkrete Aufgaben. Erst das Problem verstehen, dann Funktionen und Umsetzung sinnvoll aufbauen.")
            case .merch: return AppLocalized.text("home.chapter.merch.detail", fallback: "Eigene Pieces und Kollektionen von Skydown. Entdecke verfügbare Designs, Varianten und Produktdetails direkt im Shop.")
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
                    Capsule().fill(AppColors.accent(for: colorScheme)).frame(width: 26, height: 4)
                    Text("22KYDWN / CREATIVE STUDIO")
                        .font(.inter(.caption2).weight(.semibold)).tracking(1.8)
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                }
                Text(AppLocalized.text("home.chapter.headline", fallback: "Eine Idee.\nDeine Handschrift."))
                    .font(AppTypography.heroTitle).skydownLineHeight(.spray)
                    .tracking(-1)
                    .fixedSize(horizontal: false, vertical: true)
                    .foregroundStyle(AppColors.text(for: colorScheme))
                    .accessibilityAddTraits(.isHeader)
                Text(AppLocalized.text("home.chapter.intro", fallback: "Skydown brings together the music of ZweiZwei, film, digital ideas and original pieces."))
                    .font(.inter(.subheadline))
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
                Label(AppLocalized.text("home.story.title", fallback: "Beyond the horizon"), systemImage: "sparkles")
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

    private func chapterCard(_ chapter: Chapter) -> some View {
        let isExpanded = expanded == chapter
        let tint = accent(chapter)
        return VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.24)) {
                    expanded = isExpanded ? nil : chapter
                }
            } label: {
                HStack(alignment: dynamicTypeSize.isAccessibilitySize ? .top : .center,
                       spacing: dynamicTypeSize.isAccessibilitySize ? 10 : 14) {
                    VStack(spacing: 8) {
                        if !dynamicTypeSize.isAccessibilitySize {
                            Text(chapter.number).font(.inter(.caption2).monospaced().weight(.medium))
                                .foregroundStyle(AppColors.text(for: colorScheme))
                        }
                        Image(systemName: chapter.icon).font(.system(size: 20, weight: .medium))
                    }
                    .foregroundStyle(tint)
                    .frame(width: dynamicTypeSize.isAccessibilitySize ? 44 : 54)
                    .frame(minHeight: dynamicTypeSize.isAccessibilitySize ? 52 : 68)
                    .background {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(LinearGradient(colors: [tint.opacity(colorScheme == .dark ? 0.26 : 0.14), tint.opacity(0.04)],
                                                 startPoint: .topLeading, endPoint: .bottomTrailing))
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(tint.opacity(contrast == .increased ? 0.8 : 0.30), lineWidth: 1)
                    }
                    .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 5) {
                        Text(chapter.title).font(AppTypography.sectionTitle).skydownLineHeight(.display).tracking(-0.4)
                            .foregroundStyle(AppColors.text(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                        Text(chapter.scope).font(.inter(.subheadline))
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: isExpanded ? "minus" : "plus")
                        .contentTransition(.symbolEffect(.replace))
                        .animation(SkydownMotion.microInteraction, value: isExpanded)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(tint)
                        .frame(width: 36, height: 36)
                        .background(tint.opacity(isExpanded ? 0.22 : 0.09), in: Circle())
                        .overlay { Circle().strokeBorder(tint.opacity(isExpanded ? 0.6 : 0.28), lineWidth: 1) }
                        .frame(minHeight: SkydownLayout.minimumTouchTarget)
                        .accessibilityHidden(true)
                }
                .padding(dynamicTypeSize.isAccessibilitySize ? 16 : 18)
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
                    Rectangle().fill(tint.opacity(0.35)).frame(height: 1)
                    Text(chapter.preview)
                        .font(.inter(.headline))
                        .foregroundStyle(AppColors.text(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                    Text(chapter.detail)
                        .font(.inter(.body)).lineSpacing(4)
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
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
                .padding(.horizontal, dynamicTypeSize.isAccessibilitySize ? 18 : 24)
                .padding(.bottom, 20)
            }
        }
        .background {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(AppColors.secondaryBackground(for: colorScheme))
                .overlay {
                    LinearGradient(colors: [tint.opacity(contrast == .increased ? 0 : (isExpanded ? 0.17 : 0.10)), .clear],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                }
        }
        .overlay(alignment: .leading) {
            Capsule().fill(tint.opacity(isExpanded ? 0.95 : 0.55))
                .frame(width: 4).padding(.vertical, 22)
                .allowsHitTesting(false)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(tint.opacity(contrast == .increased ? 0.8 : (isExpanded ? 0.55 : 0.25)),
                              lineWidth: contrast == .increased ? 2 : 1)
                .allowsHitTesting(false)
        }
        .shadow(color: tint.opacity(colorScheme == .dark ? 0.10 : 0.06), radius: isExpanded ? 16 : 10, y: 6)
        .shadow(color: .black.opacity(colorScheme == .dark ? 0.18 : 0.06), radius: 12, y: 8)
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
