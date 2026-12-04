import SwiftUI

/// Curated offline help, not a generative model or a personal account lookup.
struct AppFAQView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""
    @State private var expanded: String?
    private var results: [AppFAQEntry] { AppFAQCatalog.entries.filter { $0.matches(query) } }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    AppQuickStartEntry()
                    Label("App-Hilfe · ohne KI-Verbrauch", systemImage: "questionmark.bubble")
                    Text("Wähle eine passende Frage. Antworten stammen aus dem geprüften Fragenkatalog, nicht aus deinem Konto. Deine Suche bleibt auf dem Gerät.")
                        .font(.inter(.footnote)).foregroundStyle(.secondary)
                }
                if results.isEmpty {
                    ContentUnavailableView("Keine passende Hilfe gefunden", systemImage: "questionmark.circle",
                        description: Text("Versuche ein Stichwort wie Chat, Abo, Erinnerung oder Bestellung. Bei persönlichen Anliegen kontaktiere den Support."))
                }
                ForEach(results) { entry in
                    Section {
                        Button {
                            expanded = expanded == entry.id ? nil : entry.id
                        } label: {
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(entry.category).font(.inter(.caption)).foregroundStyle(.secondary)
                                    Text(entry.question).foregroundStyle(.primary)
                                }
                                Spacer(minLength: 8)
                                Image(systemName: expanded == entry.id ? "minus" : "plus").accessibilityHidden(true)
                            }.frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        }.accessibilityValue(expanded == entry.id ? "Geöffnet" : "Geschlossen")
                        if expanded == entry.id {
                            Text(entry.answer).textSelection(.enabled)
                            ShareLink(item: entry.question + "\n\n" + entry.answer + "\n\nSkydown App-Hilfe · Stand " + AppFAQCatalog.version) {
                                Label("Antwort teilen", systemImage: "square.and.arrow.up")
                            }
                        }
                    }
                }
                Section("Noch eine Frage?") {
                    Link("Support per E-Mail", destination: URL(string: "mailto:skydownent@gmail.com")!)
                    Text("Keine Passwörter oder Zugangscodes senden. Antworten sind allgemeine Hilfe, keine Bestell-, Kauf- oder Rechtsbestätigung.")
                        .font(.inter(.footnote)).foregroundStyle(.secondary)
                    Text("Wissensstand: \(AppFAQCatalog.version)").font(.inter(.caption)).foregroundStyle(.secondary)
                }
            }
            .searchable(text: $query, prompt: "Frage oder Stichwort")
            .navigationTitle("FAQ-Helfer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Schließen") { dismiss() } } }
        }
    }
}
