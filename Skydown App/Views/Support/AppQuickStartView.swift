import SwiftUI

/// Optional local guide. No account access, permissions, analytics or model calls.
struct AppQuickStartEntry: View {
    var title = "App kennenlernen"
    var systemImage = "sparkles.rectangle.stack"
    @State private var show = false
    var body: some View {
        Button { show = true } label: { Label(title, systemImage: systemImage) }
            .frame(minHeight: 44)
            .sheet(isPresented: $show) { AppQuickStartView() }
    }
}

struct AppQuickStartView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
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
                            Text("Wie möchtest du starten?").font(.largeTitle.bold()).accessibilityAddTraits(.isHeader)
                            Text("Lass dir die App erklären oder probiere KI, Agent und Workflows mit Beispielen aus. Alles ist freiwillig.")
                            DisclosureGroup(isExpanded: $showPractice) {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("6 kurze Schritte mit markierten Schaltflächen und eigenen Übungsfeldern. Es wird nichts gesendet oder ausgeführt.").font(.subheadline)
                                    TourPracticePreview()
                                    Text("Die interaktive Tour wechselt Ansichten. Sichere vorher ungesendete Texte und Anhänge.")
                                        .font(.caption).foregroundStyle(.secondary)
                                    Button("KI, Agent & Workflows üben") { dismiss(); GuidedToolsTour.shared.start() }
                                        .buttonStyle(.borderedProminent).frame(minHeight: 44)
                                }.padding(.top, 12)
                            } label: {
                                Label(showPractice ? "KI-Übung einklappen" : "KI-Übung ansehen", systemImage: "sparkles")
                                    .frame(minHeight: 44)
                            }
                            Divider()
                            Text("In Ruhe nachlesen").font(.headline).accessibilityAddTraits(.isHeader)
                            Button("Alle Themen der Reihe nach lesen") { page = 0; readingAll = true; started = true }
                                .frame(minHeight: 44)
                            Text("Oder wähle direkt, was dich interessiert:").font(.subheadline)
                            TextField("Thema suchen", text: $query)
                                .textFieldStyle(.roundedBorder).textInputAutocapitalization(.never)
                                .focused($searchFocused).submitLabel(.search).onSubmit { searchFocused = false }
                                .autocorrectionDisabled().accessibilityLabel("Thema suchen")
                                .onChange(of: query) { _, value in query = String(value.prefix(120)) }
                            if !query.isEmpty {
                                Text("\(matchingIndices.count) passende Themen").font(.caption).foregroundStyle(.secondary)
                                Button("Suche zurücksetzen") { query = "" }.frame(minHeight: 44)
                            }
                            if matchingIndices.isEmpty {
                                Label("Keine passenden Themen. Probiere zum Beispiel Chat, Musik oder Versand.", systemImage: "magnifyingglass")
                            }
                            ForEach(matchingIndices, id: \.self) { index in
                                let entry = entries[index]
                                Button { searchFocused = false; page = index; readingAll = false; started = true } label: {
                                    HStack {
                                        TourTopicIcon(topic: entry.id)
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(entry.category).font(.caption).foregroundStyle(.secondary)
                                            Text(entry.question).multilineTextAlignment(.leading)
                                        }
                                        Spacer(minLength: 8)
                                        Image(systemName: "chevron.right").accessibilityHidden(true)
                                    }.frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                                        .padding(12).background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                } else if !entries.isEmpty {
                    TourReadingMode()
                    Text(readingAll ? "\(readingPage + 1) von \(entries.count) · \(entries[readingPage].category)" : entries[readingPage].category)
                        .font(.subheadline).foregroundStyle(.secondary)
                    if readingAll {
                        ProgressView(value: Double(readingPage + 1), total: Double(entries.count))
                            .accessibilityLabel("Fortschritt").accessibilityValue("Schritt \(readingPage + 1) von \(entries.count)")
                    }
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            TourTopicIcon(topic: entries[readingPage].id)
                            Text(entries[readingPage].question).font(.largeTitle.bold()).accessibilityAddTraits(.isHeader)
                            Text(entries[readingPage].answer).font(.body).textSelection(.enabled)
                        }.frame(maxWidth: .infinity, alignment: .leading)
                            .transition(.opacity)
                    }.id(readingPage).animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: readingPage)
                    Text("Optional, jederzeit erneut aufrufbar. Keine KI-Anfrage und kein Kauf durch diese Tour.")
                        .font(.caption).foregroundStyle(.secondary)
                    if readingAll {
                        Button("Alle Themen") { started = false }.frame(minHeight: 44)
                        HStack {
                            Button("Zurück") { page = readingPage - 1 }.disabled(readingPage == 0)
                            Spacer()
                            Button(readingPage == entries.count - 1 ? "Zur Themenauswahl" : "Nächstes Thema") {
                                if readingPage == entries.count - 1 { started = false } else { page = readingPage + 1 }
                            }.buttonStyle(.borderedProminent)
                        }.frame(minHeight: 44)
                    } else {
                        Button("Zur Themenauswahl") { started = false }
                            .buttonStyle(.borderedProminent).frame(minHeight: 44)
                    }
                }
            }.padding(24)
                .navigationTitle("Deine Welt. Dein Einstieg.").navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Schließen") { dismiss() } } }
        }
    }
}
