import SwiftUI

struct ManualMerchFulfillmentEditor: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var store: ManualMerchFulfillmentStore
    @State private var confirmReload = false

    init(orderID: String) {
        _store = StateObject(wrappedValue: ManualMerchFulfillmentStore(orderID: orderID))
    }

    var body: some View {
        Form {
            Section("Manuelle PODpartner-Abwicklung") {
                Text(store.orderID).font(.caption.monospaced()).textSelection(.enabled)
                Picker("Bearbeitung", selection: $store.status) {
                    Text("Vorbereiten").tag("preparing")
                    Text("Bei PODpartner bestellt").tag("ordered")
                    Text("Versendet").tag("shipped")
                    Text("Abgeschlossen").tag("completed")
                }
                TextField("PODpartner-Bestellnummer", text: $store.supplierReference)
                Text("Erst die externe Bestellung prüfen und dann dokumentieren. Schritte einzeln speichern; keine Rücksetzung und keine neue Bestellung durch diese Ansicht.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            .disabled(!store.loaded)
            Section("Tatsächliche Lieferantenkosten") {
                TextField("Währung, z. B. EUR", text: $store.currency).textInputAutocapitalization(.characters)
                TextField("Produktion", text: $store.production).keyboardType(.decimalPad)
                TextField("Lieferantenversand", text: $store.shipping).keyboardType(.decimalPad)
                TextField("Weitere Kosten / Abgaben", text: $store.other).keyboardType(.decimalPad)
                Text("Leer = unbekannt, 0 = ausdrücklich keine Kosten. Werte gemäß Lieferantenbeleg in dessen Währung. Noch keine Vorsteueraufteilung, Umrechnung oder endgültige Gewinnabrechnung.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            .disabled(!store.loaded)
            Section("Versand") {
                TextField("Sendungsnummer", text: $store.trackingNumber)
                TextField("Tracking-Link (HTTPS)", text: $store.trackingURL).keyboardType(.URL)
            }
            .disabled(!store.loaded)
            if !store.loaded && !store.busy {
                Section("Serverzugriff erforderlich") {
                    Label("Bearbeitung noch nicht verfügbar", systemImage: "exclamationmark.shield")
                    Text("Verbindung, Owner-Berechtigung sowie veröffentlichte Backend-Funktion und Rules prüfen. Eine App-Installation aktiviert diese nicht. Bei unklarer Speicherantwort zuerst neu laden; nicht erneut beim Lieferanten bestellen.")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            if let message = store.message { Text(message).font(.caption).textSelection(.enabled) }
            Button("Änderungen dokumentieren") { Task { await store.save() } }.disabled(!store.loaded || store.busy)
            Button("Gespeicherten Stand neu laden") { confirmReload = true }.disabled(store.busy)
            Text("Neu laden verwirft nicht gespeicherte Eingaben. Bei unklarer Netzwerkantwort zuerst neu laden. Zahlungs- und Steuerdaten werden hier nicht geändert.")
                .font(.caption).foregroundStyle(.secondary)
            Section("Bearbeitungshistorie") {
                if store.historyBusy { ProgressView("Historie laden …") }
                if let message = store.historyMessage { Text(message).font(.caption).foregroundStyle(.secondary) }
                if store.history.isEmpty && !store.historyBusy && store.historyMessage == nil {
                    Text("Noch keine dokumentierte Bearbeitung.").foregroundStyle(.secondary)
                }
                ForEach(store.history) { entry in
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
                Button("Historie aktualisieren") { Task { await store.refreshHistory() } }
                    .disabled(store.historyBusy)
                Text("Dokumentiert Eingaben in der App, nicht die tatsächliche Ausführung beim Lieferanten. Änderungen im gleichen Status bleiben ebenfalls nachvollziehbar.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Section("Admin-Benachrichtigung") {
                Text(store.notificationSummary).font(.caption).foregroundStyle(.secondary)
                Button("Zustellstatus prüfen") { Task { await store.refreshNotificationStatus() } }
                Text("Bei Problemen die Bestellung trotzdem kontrolliert bearbeiten. Diese Aktion sendet keine Nachricht erneut.")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .disabled(store.busy)
        .navigationTitle("Abwicklung pflegen")
        .task { await store.load() }
        .interactiveDismissDisabled(store.busy || store.hasUnsavedChanges)
        .navigationBarBackButtonHidden(store.busy || store.hasUnsavedChanges)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                MerchEditorDiscardButton(hasChanges: store.hasUnsavedChanges, isBusy: store.busy,
                    onDiscard: { dismiss() },
                    discardMessage: "Nicht dokumentierte Änderungen an Referenz, Kosten und Versand werden verworfen. Eine bereits extern bei PODpartner ausgelöste Bestellung wird dadurch nicht storniert.")
            }
        }
        .confirmationDialog("Nicht gespeicherte Eingaben verwerfen und Serverstand laden?", isPresented: $confirmReload, titleVisibility: .visible) {
            Button("Verwerfen und neu laden", role: .destructive) { Task { await store.load() } }
            Button("Abbrechen", role: .cancel) {}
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
