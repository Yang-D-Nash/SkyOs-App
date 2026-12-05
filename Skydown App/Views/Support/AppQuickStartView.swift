import SwiftUI

/// Optional local guide. No account access, permissions, analytics or model calls.
struct AppQuickStartEntry: View {
    var title = "App kennenlernen"
    var systemImage = "sparkles.rectangle.stack"
    @State private var show = false
    @Environment(\.colorScheme) private var entryScheme
    var body: some View {
        Button { show = true } label: { Label(title, systemImage: systemImage) }
            .tint(AppColors.accent(for: entryScheme)) // Markenakzent statt Systemblau (Premium-Audit 04.12.)
            .frame(minHeight: 44)
            .sheet(isPresented: $show) { AppQuickStartView() }
    }
}

struct AppQuickStartView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme
    private var accent: Color { AppColors.accent(for: colorScheme) }
    @State private var page = 0
    @State private var started = false
    @State private var readingAll = false
    @State private var showPractice = false
    @State private var query = ""
    @FocusState private var searchFocused: Bool
    private var entries: [AppFAQEntry] {
        AppFAQCatalog.quickStartIDs.compactMap { id in AppFAQCatalog.entries.first { $0.id == id } }
    }
    private var matchingIndices: [Int] {
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return entries.indices.filter { index in
            let entry = entries[index]
            return term.isEmpty || ([entry.question, entry.category] + entry.keywords)
                .joined(separator: " ").localizedCaseInsensitiveContains(term)
        }
    }
    private var readingPage: Int { quickStartReadingPage(page, count: entries.count) }
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 20) {
                if !started && !entries.isEmpty {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            Text(AppLocalized.text("support.app_quick_start.how_would_you_like", fallback: "Wie möchtest du starten?")).font(AppTypography.workspaceTitle).lineLimit(1).minimumScaleFactor(0.8).accessibilityAddTraits(.isHeader)
                            Text(AppLocalized.text("support.app_quick_start.let_the_app_explain", fallback: "Lass dir die App erklären oder übe den KI-Chat mit Beispielen. Alles ist freiwillig."))
                            DisclosureGroup(isExpanded: $showPractice) {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text(AppLocalized.text("support.app_quick_start.3_short_exercises_in", fallback: "3 kurze Übungen im KI-Chat. Es wird nichts gesendet oder ausgeführt.")).font(.inter(.subheadline))
                                    TourPracticePreview()
                                    Text(AppLocalized.text("support.app_quick_start.the_tour_opens_the", fallback: "Die Tour öffnet den KI-Bereich. Sichere vorher ungesendete Texte und Anhänge."))
                                        .font(.inter(.caption)).foregroundStyle(.secondary)
                                    SkydownBrandActionButton(title: AppLocalized.text("ai.ai.practice_the_ai_chat", fallback: "Den KI-Chat üben"), systemImage: "sparkles", accent: accent,
                                        colorScheme: colorScheme) { dismiss(); GuidedToolsTour.shared.start() }
                                }.padding(.top, 12)
                            } label: {
                                Label(showPractice ? "KI-Übung einklappen" : "KI-Übung ansehen", systemImage: "sparkles")
                                    .frame(minHeight: 44)
                            }
                            Text(AppLocalized.text("support.app_quick_start.read_at_your_own", fallback: "In Ruhe nachlesen")).font(.inter(.headline)).accessibilityAddTraits(.isHeader)
                            SkydownBrandActionButton(title: "Alle Themen der Reihe nach lesen", systemImage: "book", accent: accent,
                                colorScheme: colorScheme, role: .muted) { page = 0; readingAll = true; started = true }
                            Text(AppLocalized.text("support.app_quick_start.or_choose_directly_what", fallback: "Oder wähle direkt, was dich interessiert:")).font(.inter(.subheadline))
                            TextField(AppLocalized.text("support.app_quick_start.search_topic", fallback: "Thema suchen"), text: $query)
                                .padding(.horizontal, 14).frame(minHeight: 48).textInputAutocapitalization(.never)
                                .background(AppColors.secondaryText(for: colorScheme).opacity(0.10), in: Capsule())
                                .focused($searchFocused).submitLabel(.search).onSubmit { searchFocused = false }
                                .autocorrectionDisabled().accessibilityLabel(AppLocalized.text("support.app_quick_start.search_topic", fallback: "Thema suchen"))
                                .onChange(of: query) { _, value in query = String(value.prefix(120)) }
                            if !query.isEmpty {
                                Text(AppLocalized.format("support.app_quick_start.matching_topics", fallback: "%@ passende Themen", "\(matchingIndices.count)")).font(.inter(.caption)).foregroundStyle(.secondary)
                                Button(AppLocalized.text("collaboration.portfolio.reset", fallback: "Suche zurücksetzen")) { query = "" }.frame(minHeight: 44)
                            }
                            if matchingIndices.isEmpty {
                                Label(AppLocalized.text("support.app_quick_start.no_matching_topics_try", fallback: "Keine passenden Themen. Probiere zum Beispiel Chat, Musik oder Versand."), systemImage: "magnifyingglass")
                            }
                            ForEach(matchingIndices, id: \.self) { index in
                                let entry = entries[index]
                                Button { searchFocused = false; page = index; readingAll = false; started = true } label: {
                                    HStack {
                                        TourTopicIcon(topic: entry.id)
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(entry.category).font(.inter(.caption)).foregroundStyle(.secondary)
                                            Text(entry.question).multilineTextAlignment(.leading)
                                        }
                                        Spacer(minLength: 8)
                                        Image(systemName: "chevron.right").accessibilityHidden(true)
                                    }.frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                                        .padding(.vertical, 6).contentShape(Rectangle())
                                }
                                .buttonStyle(SkydownTactileButtonStyle())
                            }
                        }
                    }
                } else if !entries.isEmpty {
                    TourReadingMode()
                    Text(readingAll ? "\(readingPage + 1) von \(entries.count) · \(entries[readingPage].category)" : entries[readingPage].category)
                        .font(.inter(.subheadline)).foregroundStyle(.secondary)
                    if readingAll {
                        TourProgressLine(value: CGFloat(readingPage + 1) / CGFloat(max(entries.count, 1)))
                    }
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            TourTopicIcon(topic: entries[readingPage].id)
                            Text(entries[readingPage].question).font(AppTypography.workspaceTitle).accessibilityAddTraits(.isHeader)
                            Text(entries[readingPage].answer).font(.inter(.body)).textSelection(.enabled)
                        }.frame(maxWidth: .infinity, alignment: .leading)
                            .transition(.opacity)
                    }.id(readingPage).animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: readingPage)
                    Text(AppLocalized.text("support.app_quick_start.optional_can_be_opened", fallback: "Optional, jederzeit erneut aufrufbar. Keine KI-Anfrage und kein Kauf durch diese Tour."))
                        .font(.inter(.caption)).foregroundStyle(.secondary)
                    if readingAll {
                        HStack(spacing: 12) {
                            SkydownBrandActionButton(title: "", systemImage: "chevron.backward", accent: accent, colorScheme: colorScheme,
                                role: .muted, isEnabled: readingPage > 0, expandToFullWidth: false) { page = readingPage - 1 }
                                .accessibilityLabel(AppLocalized.text("videohub.viewer.back", fallback: "Zurück"))
                            SkydownBrandActionButton(title: readingPage == entries.count - 1 ? "Zur Themenauswahl" : "Nächstes Thema",
                                accent: accent, colorScheme: colorScheme) {
                                if readingPage == entries.count - 1 { started = false } else { page = readingPage + 1 }
                            }
                        }
                        SkydownBrandActionButton(title: "Alle Themen", accent: accent, colorScheme: colorScheme, role: .muted) { started = false }
                    } else {
                        SkydownBrandActionButton(title: "Zur Themenauswahl", accent: accent, colorScheme: colorScheme) { started = false }
                    }
                }
            }.padding(24)
                .navigationTitle(AppLocalized.text("support.app_quick_start.your_world_your_start", fallback: "Deine Welt. Dein Einstieg.")).navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .cancellationAction) { Button(AppLocalized.text("common.close", fallback: "Schließen")) { dismiss() } } }
        }
    }
}
