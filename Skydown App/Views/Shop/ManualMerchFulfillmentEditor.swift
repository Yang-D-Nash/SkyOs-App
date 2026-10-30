import SwiftUI

struct ManualMerchFulfillmentEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @StateObject private var store: ManualMerchFulfillmentStore
    @State private var confirmReload = false

    init(orderID: String) {
        _store = StateObject(wrappedValue: ManualMerchFulfillmentStore(orderID: orderID))
    }

    var body: some View {
        Form {
            Section("Manuelle PODpartner-Abwicklung") {
                Text(store.orderID).font(.caption.monospaced()).textSelection(.enabled)
                Text("Gespeichert: \(ManualFulfillmentPresentation.title(store.savedStatus))").font(.caption).foregroundStyle(.secondary)
                Picker("Bearbeitung", selection: $store.status) {
                    ForEach(store.statusChoices, id: \.self) { value in Text(ManualFulfillmentPresentation.title(value)).tag(value) }
                }
                .pickerStyle(.menu)
                SkydownTextInput(title: "PODpartner-Bestellnummer", text: $store.supplierReference, colorScheme: colorScheme, placeholder: "PODpartner-Bestellnummer", keyboardType: .asciiCapable, showsKeyboardDone: false)
                Text("Erst die externe Bestellung prüfen und dann dokumentieren. Schritte einzeln speichern; keine Rücksetzung und keine neue Bestellung durch diese Ansicht.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            .disabled(!store.loaded)
            Section("Tatsächliche Lieferantenkosten") {
                DisclosureGroup("Private Kosten bearbeiten (optional)") {
                    SkydownTextInput(title: "Währung, z. B. EUR", text: $store.currency, colorScheme: colorScheme, placeholder: "Währung, z. B. EUR", keyboardType: .asciiCapable, capitalization: .characters, showsKeyboardDone: false)
                    SkydownTextInput(title: "Produktion", text: $store.production, colorScheme: colorScheme, placeholder: "Unbekannt", keyboardType: .decimalPad, errorMessage: ManualFulfillmentCostInput.errorMessage(for: store.production), showsKeyboardDone: false)
                    SkydownTextInput(title: "Lieferantenversand", text: $store.shipping, colorScheme: colorScheme, placeholder: "Unbekannt", keyboardType: .decimalPad, errorMessage: ManualFulfillmentCostInput.errorMessage(for: store.shipping), showsKeyboardDone: false)
                    SkydownTextInput(title: "Weitere Kosten / Abgaben", text: $store.other, colorScheme: colorScheme, placeholder: "Unbekannt", keyboardType: .decimalPad, errorMessage: ManualFulfillmentCostInput.errorMessage(for: store.other), showsKeyboardDone: false)
                    Text("Leer = unbekannt, 0 = ausdrücklich keine Kosten. Werte gemäß Lieferantenbeleg in dessen Währung. Noch keine Vorsteueraufteilung, Umrechnung oder endgültige Gewinnabrechnung.")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            .disabled(!store.loaded)
            Section("Versand") {
                Picker("Versanddienstleister (optional)", selection: $store.shippingCarrier) {
                    ForEach(ManualFulfillmentPresentation.carriers, id: \.self) { value in Text(ManualFulfillmentPresentation.carrierTitle(value)).tag(value) }
                }
                SkydownTextInput(title: "Sendungsnummer", text: $store.trackingNumber, colorScheme: colorScheme, placeholder: "Sendungsnummer", keyboardType: .asciiCapable, showsKeyboardDone: false)
                SkydownTextInput(title: "Tracking-Link (HTTPS)", text: $store.trackingURL, colorScheme: colorScheme, placeholder: "Tracking-Link (HTTPS)", keyboardType: .URL, showsKeyboardDone: false)
            }
            .disabled(!store.loaded)
            Section("Vorschau für den Kunden") {
                Text(ManualFulfillmentPresentation.title(store.status)).font(.headline)
                if !store.trackingNumber.isEmpty { Text("Sendungsnummer: \(store.trackingNumber)").textSelection(.enabled) }
                Text("Erst Speichern aktualisiert die Bestellung. Bei freigegebenen Benachrichtigungen kann danach ein Hinweis versendet werden. Der Picker bestellt und bezahlt nichts.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            if !store.loaded && !store.busy {
                Section("Serverzugriff erforderlich") {
                    SkydownStatusCard(
                        title: "Bearbeitung noch nicht verfügbar",
                        message: "Verbindung, Owner-Berechtigung sowie veröffentlichte Backend-Funktion und Rules prüfen. Eine App-Installation aktiviert diese nicht. Bei unklarer Speicherantwort zuerst neu laden; nicht erneut beim Lieferanten bestellen.",
                        systemImage: "exclamationmark.shield",
                        accent: AppColors.error(for: colorScheme), colorScheme: colorScheme
                    )
                }
            }
            if let message = store.message {
                SkydownStatusCard(
                    title: feedbackTitle, message: message, systemImage: feedbackIcon,
                    accent: store.feedbackKind == .error ? AppColors.error(for: colorScheme) : AppColors.accent(for: colorScheme),
                    colorScheme: colorScheme
                )
                .textSelection(.enabled)
            }
            SkydownActionGroup {
                SkydownBrandActionButton(
                    title: "Änderungen dokumentieren", accent: AppColors.accent(for: colorScheme),
                    colorScheme: colorScheme, isEnabled: store.loaded && !store.busy && store.hasUnsavedChanges,
                    action: { Task { await store.save() } }
                )
                SkydownBrandActionButton(
                    title: "Gespeicherten Stand neu laden", accent: AppColors.accent(for: colorScheme),
                    colorScheme: colorScheme, role: .muted, isEnabled: !store.busy,
                    action: { confirmReload = true }
                )
            }
            Text("Neu laden verwirft nicht gespeicherte Eingaben. Bei unklarer Netzwerkantwort zuerst neu laden. Zahlungs- und Steuerdaten werden hier nicht geändert.")
                .font(.caption).foregroundStyle(.secondary)
            ManualMerchFulfillmentHistorySection(
                entries: store.history, isLoading: store.historyBusy,
                message: store.historyMessage,
                onRefresh: { Task { await store.refreshHistory() } }
            )
            Section("Admin-Benachrichtigung") {
                SkydownStatusCard(
                    title: "Zustellprotokoll", message: store.notificationSummary,
                    systemImage: "envelope", accent: AppColors.accent(for: colorScheme),
                    colorScheme: colorScheme
                )
                Button("Zustellstatus prüfen") { Task { await store.refreshNotificationStatus() } }
                    .disabled(store.notificationBusy)
                if store.notificationBusy { ProgressView("Zustellstatus laden …") }
                Text("Bei Problemen die Bestellung trotzdem kontrolliert bearbeiten. Diese Aktion sendet keine Nachricht erneut.")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .disabled(store.busy)
        .scrollDismissesKeyboard(.interactively)
        .skydownKeyboardDismissToolbar()
        .safeAreaInset(edge: .bottom) {
            if store.busy {
                SkydownStatePanel(title: "Serverabgleich läuft",
                    message: "Bitte warte auf die Rückmeldung. Diese Ansicht löst keine neue PODpartner-Bestellung aus.",
                    colorScheme: colorScheme, isLoading: true)
                    .padding(.horizontal)
            }
        }
        .navigationTitle("Abwicklung pflegen")
        .scrollContentBackground(.hidden)
        .background(SkydownScreenBackground(colorScheme: colorScheme, world: .shop))
        .skydownNavigationChrome(colorScheme: colorScheme)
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

    private var feedbackTitle: String {
        switch store.feedbackKind {
        case .information: return "Serverstand"
        case .success: return "Änderungen dokumentiert"
        case .error: return "Bearbeitung prüfen"
        }
    }

    private var feedbackIcon: String {
        switch store.feedbackKind {
        case .information: return "info.circle"
        case .success: return "checkmark.circle"
        case .error: return "exclamationmark.triangle"
        }
    }


}
