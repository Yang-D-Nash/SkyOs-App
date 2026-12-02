import SwiftUI

@main struct SandboxClientApp: App {
    var body: some Scene {
        WindowGroup { SandboxCaptureView() }
    }
}

struct SandboxCaptureView: View {
    @StateObject private var store = SandboxClientComposition.makeDefault()
    @Environment(\.scenePhase) private var scenePhase
    @State private var confirmPurchase = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Label("SKYDOWN · SANDBOX LAB", systemImage: "checkmark.shield")
                        .font(.headline)
                    Text("Lokaler Belegtest. Kein Firebase, keine KI-Freischaltung, kein Upload.")
                    Label(store.buildSealed ? "Kauf im Build gesperrt" : "Gesondert freigegebener Prüfbuild",
                          systemImage: store.buildSealed ? "lock.fill" : "exclamationmark.shield")
                        .foregroundStyle(store.buildSealed ? Color.secondary : Color.orange)
                }
                Section("Ein freigegebener Versuch") {
                    LabeledContent("Produkt", value: "Creator · monatlich")
                    LabeledContent("Umgebung", value: "Nur Apple-Sandbox · Deutschland")
                    if let price = store.displayPrice { LabeledContent("Store-Anzeige", value: price) }
                    Text("Sandboxanzeige ist keine echte Zahlung. Normale App-Store-Käufe sind hier kein Testweg.")
                        .font(.footnote).foregroundStyle(.secondary)
                    Toggle("Eigenes Sandboxkonto am Testgerät bewusst ausgewählt", isOn: $store.buyerConfirmed)
                        .disabled(store.buildSealed || store.busy)
                    Text("Der Client kann die Käufer-E-Mail nicht aus StoreKit auslesen. Diese Bestätigung ist eine Bedienerangabe.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                Section("Status") {
                    if store.busy { ProgressView("Vorgang wird geprüft …") }
                    Text(store.status).accessibilityIdentifier("sandbox-status")
                    if store.captured { Label("Beleg bleibt ausschließlich im geschützten Appcontainer", systemImage: "lock.doc") }
                }
                Section {
                    Button {
                        Task { await store.prepare() }
                    } label: {
                        SandboxActionLabel(title: "Sandbox und Produkt prüfen", systemImage: "checkmark.shield",
                                           unavailableReason: commonUnavailableReason)
                    }
                    .disabled(store.buildSealed || store.busy || !store.buyerConfirmed)
                    .accessibilityIdentifier("sandbox-check-product")
                    Button {
                        confirmPurchase = true
                    } label: {
                        SandboxActionLabel(title: "Einmaligen Sandbox-Kauf bestätigen", systemImage: "cart.badge.plus",
                                           unavailableReason: purchaseUnavailableReason)
                    }
                    .disabled(store.buildSealed || store.busy || !store.ready || !store.buyerConfirmed)
                    .accessibilityIdentifier("sandbox-confirm-purchase")
                    Button {
                        Task { await store.recover() }
                    } label: {
                        SandboxActionLabel(title: "Nur offenen Vorgang prüfen", systemImage: "arrow.clockwise",
                                           unavailableReason: commonUnavailableReason)
                    }
                    .disabled(store.buildSealed || store.busy || !store.buyerConfirmed)
                    .accessibilityIdentifier("sandbox-check-pending")
                } header: {
                    Label(store.buildSealed ? "Prüfaktionen gesperrt" : "Prüfaktionen",
                          systemImage: store.buildSealed ? "lock.fill" : "checkmark.shield")
                } footer: {
                    if store.buildSealed {
                        Text("Dieser Prüfbuild erlaubt weder StoreKit-Abfragen noch Käufe. Antippen oder eine Kontoauswahl kann diese Sperre nicht aufheben.")
                    } else {
                        Text("Die Hinweise an jeder Aktion zeigen, welcher Schritt noch fehlt. Ein Kauf benötigt immer eine eigene Bestätigung.")
                    }
                }
                .buttonStyle(.plain)
                Section("Schutzgrenzen") {
                    Text("Kein Zurücksetzen des Einmal-Markers. Kein Teilen oder Kopieren von Belegen. Bei Fehler, Pending oder Appwechsel niemals erneut kaufen.")
                    Text("Diese App ersetzt keine vollständige Kauf-, Server- oder Geräteabnahme.")
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Sandbox-Belegtest")
            .confirmationDialog("Genau einen genehmigten Sandboxversuch starten?", isPresented: $confirmPurchase,
                                titleVisibility: .visible) {
                Button("Einmaligen Test starten") { Task { await store.purchaseConfirmed() } }
                Button("Abbrechen", role: .cancel) { }
            } message: {
                Text("Nur bei nachgewiesener Sandbox. Danach bleibt der Versuch auch bei Abbruch oder unklarem Ausgang gesperrt.")
            }
            .onAppear { store.setVisibility(active: scenePhase == .active, backgrounded: scenePhase == .background) }
            .onChange(of: scenePhase) { _, phase in
                confirmPurchase = false
                store.setVisibility(active: phase == .active, backgrounded: phase == .background)
            }
        }
    }

    // Presentation only. The original disabled conditions and purchase authorization stay independent.
    private var commonUnavailableReason: String? {
        if store.buildSealed { return "In diesem Prüfbuild gesperrt." }
        if store.busy { return "Bitte die laufende Prüfung abwarten." }
        if !store.buyerConfirmed { return "Zuerst das eigene Sandboxkonto bestätigen." }
        return nil
    }

    private var purchaseUnavailableReason: String? {
        if let reason = commonUnavailableReason { return reason }
        if !store.ready { return "Zuerst Sandbox und Produkt prüfen." }
        return nil
    }
}

private struct SandboxActionLabel: View {
    let title: String
    let systemImage: String
    let unavailableReason: String?

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Image(systemName: unavailableReason == nil ? systemImage : "lock.fill")
                .foregroundStyle(unavailableReason == nil ? Color.accentColor : Color.secondary)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .foregroundStyle(unavailableReason == nil ? Color.primary : Color.secondary)
                if let unavailableReason {
                    Text(unavailableReason)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
        .accessibilityValue(unavailableReason == nil ? "Verfügbar" : "Gesperrt")
    }
}
