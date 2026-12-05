import SwiftUI

/// Read-only operational history; loading and account ownership remain in the store.
struct ManualMerchFulfillmentHistorySection: View {
    let entries: [ManualMerchFulfillmentHistoryEntry]
    let isLoading: Bool
    let message: String?
    let onRefresh: () -> Void
    @Environment(\.colorScheme) private var scheme
    @State private var isExpanded = false

    var body: some View {
            Section(AppLocalized.text("shop.manual_merch_fulfillment_history_section.edit_history", fallback: "Bearbeitungshistorie")) {
                DisclosureGroup(AppLocalized.text("shop.manual_merch_fulfillment_history_section.show_saved_edit", fallback: "Gespeicherte Bearbeitung anzeigen"), isExpanded: $isExpanded) {
                if isLoading {
                    SkydownStatePanel(title: "Bearbeitungshistorie wird geladen",
                        message: "Vorhandene Einträge bleiben sichtbar. Es wird keine Bestellung verändert.",
                        colorScheme: scheme, isLoading: true)
                }
                if let message = message { Text(message).font(.inter(.caption)).foregroundStyle(.secondary) }
                if entries.isEmpty && !isLoading && message == nil {
                    Text(AppLocalized.text("shop.manual_merch_fulfillment_history_section.no_documented_edits_yet", fallback: "Noch keine dokumentierte Bearbeitung.")).foregroundStyle(.secondary)
                }
                ForEach(entries) { entry in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(AppLocalized.format("shop.manual_merch_fulfillment_history_section.revision", fallback: "Revision %1$@ · %2$@", "\(entry.revision)", "\(historyStatus(entry.status))")).font(.inter(.subheadline))
                        if let date = entry.date {
                            Text(date, format: .dateTime.day().month().year().hour().minute()).font(.inter(.caption))
                        } else { Text(AppLocalized.text("shop.manual_merch_fulfillment_history_section.time_unknown", fallback: "Zeitpunkt unbekannt")).font(.inter(.caption)) }
                        Text(AppLocalized.format("shop.manual_merch_fulfillment_history_section.editor_id", fallback: "Bearbeiter-ID: %@", "\(entry.actor)")).font(.inter(.caption2)).textSelection(.enabled)
                        if !entry.reference.isEmpty { Text(AppLocalized.format("shop.manual_merch_fulfillment_history_section.podpartner", fallback: "PODpartner: %@", "\(entry.reference)")).font(.inter(.caption)).textSelection(.enabled) }
                        if !entry.tracking.isEmpty { Text(AppLocalized.format("shop.manual_merch_fulfillment_history_section.shipment", fallback: "Sendung: %@", "\(entry.tracking)")).font(.inter(.caption)).textSelection(.enabled) }
                    }
                }
                Button(AppLocalized.text("shop.manual_merch_fulfillment_history_section.refresh_history", fallback: "Historie aktualisieren"), action: onRefresh)
                    .disabled(isLoading)
                Text(AppLocalized.text("shop.manual_merch_fulfillment_history_section.documents_entries_in_the", fallback: "Dokumentiert Eingaben in der App, nicht die tatsächliche Ausführung beim Lieferanten. Änderungen im gleichen Status bleiben ebenfalls nachvollziehbar."))
                    .font(.inter(.caption)).foregroundStyle(.secondary)
                }
            }
    }

    private func historyStatus(_ value: String) -> String {
        ManualFulfillmentPresentation.title(value)
    }
}
