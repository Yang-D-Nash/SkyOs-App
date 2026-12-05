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
                    Label(AppLocalized.text("support.appfaq.app_help_no_ai", fallback: "App-Hilfe · ohne KI-Verbrauch"), systemImage: "questionmark.bubble")
                    Text(AppLocalized.text("support.appfaq.choose_a_matching_question", fallback: "Wähle eine passende Frage. Antworten stammen aus dem geprüften Fragenkatalog, nicht aus deinem Konto. Deine Suche bleibt auf dem Gerät."))
                        .font(.inter(.footnote)).foregroundStyle(.secondary)
                }
                if results.isEmpty {
                    ContentUnavailableView(AppLocalized.text("support.appfaq.no_matching_help_found", fallback: "Keine passende Hilfe gefunden"), systemImage: "questionmark.circle",
                        description: Text(AppLocalized.text("support.appfaq.try_a_keyword_like", fallback: "Versuche ein Stichwort wie Chat, Abo, Erinnerung oder Bestellung. Bei persönlichen Anliegen kontaktiere den Support.")))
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
                                Label(AppLocalized.text("support.appfaq.share_answer", fallback: "Antwort teilen"), systemImage: "square.and.arrow.up")
                            }
                        }
                    }
                }
                Section(AppLocalized.text("support.appfaq.another_question", fallback: "Noch eine Frage?")) {
                    Link(AppLocalized.text("support.appfaq.support_by_email", fallback: "Support per E-Mail"), destination: URL(string: "mailto:skydownent@gmail.com")!)
                    Text(AppLocalized.text("support.appfaq.don_t_send_passwords", fallback: "Keine Passwörter oder Zugangscodes senden. Antworten sind allgemeine Hilfe, keine Bestell-, Kauf- oder Rechtsbestätigung."))
                        .font(.inter(.footnote)).foregroundStyle(.secondary)
                    Text(AppLocalized.format("support.appfaq.knowledge_base", fallback: "Wissensstand: %@", "\(AppFAQCatalog.version)")).font(.inter(.caption)).foregroundStyle(.secondary)
                }
            }
            .searchable(text: $query, prompt: "Frage oder Stichwort")
            .navigationTitle(AppLocalized.text("support.appfaq.faq_helper", fallback: "FAQ-Helfer"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(AppLocalized.text("common.close", fallback: "Schließen")) { dismiss() } } }
        }
    }
}
