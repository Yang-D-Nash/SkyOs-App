import SwiftUI
import UIKit

struct ManualMerchFulfillmentEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @StateObject private var store: ManualMerchFulfillmentStore
    @State private var confirmReload = false
    @State private var showsPrivateCosts = false
    @State private var showsNotificationLog = false
    @State private var lifecycle = ManualFulfillmentEditorLifecycle()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(orderID: String) {
        _store = StateObject(wrappedValue: ManualMerchFulfillmentStore(orderID: orderID))
    }

    var body: some View {
        Form {
            FulfillmentContextCard(orderID: store.orderID)
                .listRowInsets(EdgeInsets()).listRowBackground(Color.clear)
            FulfillmentJourneyCard(presentation: FulfillmentJourneyPresentation(
                saved: store.savedEditSnapshot == nil ? nil : store.savedStatus,
                draft: store.status, loaded: store.loaded))
                .listRowInsets(EdgeInsets()).listRowBackground(Color.clear)
            Section("Manuelle PODpartner-Abwicklung") {
                Text(store.savedEditSnapshot == nil ? "Gespeicherter Status noch nicht geladen" : "Gespeichert: \(ManualFulfillmentPresentation.title(store.savedStatus))")
                    .font(.inter(.caption)).foregroundStyle(.secondary)
                SkydownEditorChoiceField(label: "Entwurf: Bearbeitung", selection: $store.status,
                    choices: store.statusChoices.map { .init(id: $0, title: ManualFulfillmentPresentation.title($0)) },
                    colorScheme: colorScheme)
                SkydownTextInput(title: "PODpartner-Bestellnummer", text: $store.supplierReference, colorScheme: colorScheme, placeholder: "PODpartner-Bestellnummer", keyboardType: .asciiCapable, showsKeyboardDone: false)
                Text("Erst die externe Bestellung prüfen und dann dokumentieren. Schritte einzeln speichern; keine Rücksetzung und keine neue Bestellung durch diese Ansicht.")
                    .font(.inter(.caption)).foregroundStyle(.secondary)
            }
            .disabled(!store.loaded)
            Section("Versand") {
                SkydownEditorChoiceField(label: "Versanddienstleister (optional)", selection: $store.shippingCarrier,
                    choices: ManualFulfillmentPresentation.carriers.map { .init(id: $0, title: ManualFulfillmentPresentation.carrierTitle($0)) },
                    colorScheme: colorScheme)
                SkydownTextInput(title: "Sendungsnummer", text: $store.trackingNumber, colorScheme: colorScheme, placeholder: "Sendungsnummer", keyboardType: .asciiCapable, showsKeyboardDone: false)
                SkydownTextInput(title: "Tracking-Link (HTTPS)", text: $store.trackingURL, colorScheme: colorScheme, placeholder: "Tracking-Link (HTTPS)", keyboardType: .URL, showsKeyboardDone: false)
            }
            .disabled(!store.loaded)
            FulfillmentCustomerPreview(statusTitle: ManualFulfillmentPresentation.title(store.status), tracking: store.trackingNumber)
                .listRowInsets(EdgeInsets()).listRowBackground(Color.clear)
            Section("Tatsächliche Lieferantenkosten") {
                DisclosureGroup("Private Kosten bearbeiten (optional)", isExpanded: $showsPrivateCosts.animation(reduceMotion ? nil : SkydownMotion.statusTransition)) {
                    SkydownTextInput(title: "Währung, z. B. EUR", text: $store.currency, colorScheme: colorScheme, placeholder: "Währung, z. B. EUR", keyboardType: .asciiCapable, capitalization: .characters, showsKeyboardDone: false)
                    SkydownTextInput(title: "Produktion", text: $store.production, colorScheme: colorScheme, placeholder: "Unbekannt", keyboardType: .decimalPad, errorMessage: ManualFulfillmentCostInput.errorMessage(for: store.production), showsKeyboardDone: false)
                    SkydownTextInput(title: "Lieferantenversand", text: $store.shipping, colorScheme: colorScheme, placeholder: "Unbekannt", keyboardType: .decimalPad, errorMessage: ManualFulfillmentCostInput.errorMessage(for: store.shipping), showsKeyboardDone: false)
                    SkydownTextInput(title: "Weitere Kosten / Abgaben", text: $store.other, colorScheme: colorScheme, placeholder: "Unbekannt", keyboardType: .decimalPad, errorMessage: ManualFulfillmentCostInput.errorMessage(for: store.other), showsKeyboardDone: false)
                    Text("Leer = unbekannt, 0 = ausdrücklich keine Kosten. Werte gemäß Lieferantenbeleg in dessen Währung. Noch keine Vorsteueraufteilung, Umrechnung oder endgültige Gewinnabrechnung.")
                        .font(AppTypography.bodyCaption).foregroundStyle(.secondary)
                }
            }
            .disabled(!store.loaded)
            if store.loaded && store.hasUnsavedChanges {
                SkydownStatePanel(title: "Änderungen noch nicht dokumentiert",
                    message: "Status, Sendungsnummer und Kosten sind bisher nur dein Entwurf. Erst bestätigtes Speichern aktualisiert die Bestellung.",
                    colorScheme: colorScheme, tone: .warning)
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
            if let message = store.message, !(store.feedbackKind == .success && store.hasUnsavedChanges) {
                SkydownStatePanel(
                    title: feedbackTitle, message: message, colorScheme: colorScheme,
                    systemImage: feedbackIcon,
                    tone: store.feedbackKind == .error ? .error : store.feedbackKind == .success ? .success : .neutral
                )
                .textSelection(.enabled)
            }
            VStack(spacing: 10) {
                SkydownBrandActionButton(
                    title: "Änderungen dokumentieren", systemImage: "square.and.arrow.down", accent: AppColors.accent(for: colorScheme),
                    colorScheme: colorScheme, isEnabled: store.loaded && !store.busy && store.hasUnsavedChanges,
                    action: {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                        Task { await store.save() }
                    }
                )
                SkydownBrandActionButton(
                    title: "Gespeicherten Stand neu laden", systemImage: "arrow.clockwise", accent: AppColors.accent(for: colorScheme),
                    colorScheme: colorScheme, role: .muted, isEnabled: !store.busy,
                    action: {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                        if store.hasUnsavedChanges { confirmReload = true }
                        else { Task { await store.load() } }
                    }
                )
            }
            Text("Neu laden verwirft nicht gespeicherte Eingaben. Bei unklarer Netzwerkantwort zuerst neu laden. Zahlungs- und Steuerdaten werden hier nicht geändert.")
                .font(.inter(.caption)).foregroundStyle(.secondary)
            ManualMerchFulfillmentHistorySection(
                entries: store.history, isLoading: store.historyBusy,
                message: store.historyMessage,
                onRefresh: { Task { await store.refreshHistory() } }
            )
            Section("Admin-Benachrichtigung") {
                DisclosureGroup("Zustellprotokoll anzeigen", isExpanded: $showsNotificationLog) {
                SkydownStatusCard(
                    title: "Zustellprotokoll", message: store.notificationSummary,
                    systemImage: "envelope", accent: AppColors.accent(for: colorScheme),
                    colorScheme: colorScheme
                )
                Button("Zustellstatus prüfen") { Task { await store.refreshNotificationStatus() } }
                    .disabled(store.notificationBusy)
                if store.notificationBusy {
                    SkydownStatePanel(title: "Zustellprotokoll wird geladen",
                        message: "Es wird nur der gespeicherte Versandstatus gelesen, keine Nachricht erneut versendet.",
                        colorScheme: colorScheme, isLoading: true)
                }
                Text("Bei Problemen die Bestellung trotzdem kontrolliert bearbeiten. Diese Aktion sendet keine Nachricht erneut.")
                    .font(.inter(.caption)).foregroundStyle(.secondary)
                }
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
        .task {
            if lifecycle.beginInitialLoad(hasSavedSnapshot: store.savedEditSnapshot != nil) {
                await store.load()
            }
        }
        .onChange(of: store.invalidated) { _, invalidated in
            if invalidated { confirmReload = false; showsPrivateCosts = false; showsNotificationLog = false; dismiss() }
        }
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
