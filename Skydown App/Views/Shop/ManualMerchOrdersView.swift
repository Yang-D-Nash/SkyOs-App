import SwiftUI

struct ManualMerchOrdersView: View {
    @StateObject private var store = ManualMerchOrdersStore()

    var body: some View {
        List {
            Section {
                Text("Bestellung und bestätigte Zahlung prüfen, danach selbst bei PODpartner bestellen. Diese Übersicht löst weder Produktion noch Zahlung aus.")
                Text("Suche gilt nur für geladene Bestellungen. Ältere Bestellungen unten nachladen. Lieferantenreferenz und Kosten sind nur für den Owner sichtbar. Keine automatische Produktion.")
                    .font(.caption).foregroundStyle(.secondary)
                Label("App-Installation ist kein Backend-Rollout. Speichern und Benachrichtigungen benötigen separat veröffentlichte Funktionen und konfigurierte Dienste.", systemImage: "info.circle")
                    .font(.caption).foregroundStyle(.secondary)
            }
            if store.isLoading { ProgressView("Bestellungen laden …") }
            if let errorMessage = store.errorMessage {
                Text(errorMessage).foregroundStyle(.red)
                Button("Erneut laden") { Task { await store.load() } }
            }
            if !store.isLoading && store.entries.isEmpty && store.errorMessage == nil {
                Text("Noch keine Bestellungen vorhanden.").foregroundStyle(.secondary)
            }
            ForEach(store.filteredEntries) { entry in
                DisclosureGroup {
                    Text(entry.id).font(.caption.monospaced()).textSelection(.enabled)
                    Text(entry.address.isEmpty ? "Lieferadresse fehlt – nicht beim Lieferanten bestellen." : entry.address)
                        .textSelection(.enabled)
                    ForEach(Array(entry.items.enumerated()), id: \.offset) { _, item in
                        Text(item).textSelection(.enabled)
                    }
                    LabeledContent("Zahlung", value: entry.payment)
                    LabeledContent("Abwicklung", value: entry.provider)
                    LabeledContent("Lieferstatus", value: entry.fulfillmentLabel)
                    if entry.provider == "manual", entry.payment == "confirmed" {
                        NavigationLink("Abwicklung und Ist-Kosten pflegen") {
                            ManualMerchFulfillmentEditor(orderID: entry.id)
                        }
                    }
                    if entry.payment != "confirmed" {
                        Label("Nicht zur Produktion freigeben: Zahlung nicht bestätigt.", systemImage: "hand.raised")
                            .font(.caption).foregroundStyle(.orange)
                    } else {
                        Text("Zahlungssnapshot bestätigt. Vor einer manuellen Bestellung Erstattungen, Adresse, Variante und bereits erfolgte Lieferantenübergabe abgleichen.")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                } label: {
                    VStack(alignment: .leading) {
                        Text(entry.customer.isEmpty ? "Bestellung" : entry.customer)
                        Text(entry.payment == "confirmed" ? "Zahlung bestätigt · Details prüfen" : "Zahlung offen / prüfen")
                            .font(.caption).foregroundStyle(.secondary)
                        Text(entry.fulfillmentLabel).font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
            if !store.search.isEmpty && store.filteredEntries.isEmpty && !store.entries.isEmpty {
                Text("Keine passenden geladenen Bestellungen. Gegebenenfalls ältere Bestellungen nachladen.")
                    .foregroundStyle(.secondary)
            }
            if store.hasMore {
                Button("Ältere Bestellungen laden") { Task { await store.load(append: true) } }
                    .disabled(store.isLoading)
            }
        }
        .navigationTitle("Bestellbearbeitung")
        .searchable(text: $store.search, prompt: "Geladene Bestell-ID oder Kundenname")
        .task { await store.load() }
        .refreshable { await store.load() }
    }

}
