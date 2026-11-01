import SwiftUI

/// Read-only operational history; loading and account ownership remain in the store.
struct ManualMerchFulfillmentHistorySection: View {
    let entries: [ManualMerchFulfillmentHistoryEntry]
    let isLoading: Bool
    let message: String?
    let onRefresh: () -> Void
    @Environment(\.colorScheme) private var scheme

    var body: some View {
            Section("Bearbeitungshistorie") {
                if isLoading {
                    SkydownStatePanel(title: "Bearbeitungshistorie wird geladen",
                        message: "Vorhandene Einträge bleiben sichtbar. Es wird keine Bestellung verändert.",
                        colorScheme: scheme, isLoading: true)
                }
                if let message = message { Text(message).font(.caption).foregroundStyle(.secondary) }
                if entries.isEmpty && !isLoading && message == nil {
                    Text("Noch keine dokumentierte Bearbeitung.").foregroundStyle(.secondary)
                }
                ForEach(entries) { entry in
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Revision \(entry.revision) · \(historyStatus(entry.status))").font(.subheadline)
                        if let date = entry.date {
                            Text(date, format: .dateTime.day().month().year().hour().minute()).font(.caption)
                        } else { Text("Zeitpunkt unbekannt").font(.caption) }
                        Text("Bearbeiter-ID: \(entry.actor)").font(.caption2).textSelection(.enabled)
                        if !entry.reference.isEmpty { Text("PODpartner: \(entry.reference)").font(.caption).textSelection(.enabled) }
                        if !entry.tracking.isEmpty { Text("Sendung: \(entry.tracking)").font(.caption).textSelection(.enabled) }
                    }
                }
                Button("Historie aktualisieren", action: onRefresh)
                    .disabled(isLoading)
                Text("Dokumentiert Eingaben in der App, nicht die tatsächliche Ausführung beim Lieferanten. Änderungen im gleichen Status bleiben ebenfalls nachvollziehbar.")
                    .font(.caption).foregroundStyle(.secondary)
            }
    }

    private func historyStatus(_ value: String) -> String {
        switch value {
        case "preparing": return "Vorbereitung"
        case "ordered": return "Bei PODpartner bestellt"
        case "shipped": return "Versendet"
        case "completed": return "Abgeschlossen"
        default: return "Unbekannter Zustand"
        }
    }
}
