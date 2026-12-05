import SwiftUI

struct ManualMerchOrdersView: View {
    @Environment(\.colorScheme) private var colorScheme
    @StateObject private var store = ManualMerchOrdersStore()
    @State private var showsOperatingNotes = false

    var body: some View {
        List {
            Section {
                SkydownWorkspaceHeader(section: "Shop · Bestellungen", title: AppLocalized.text("shop.manual_merch_orders.order_processing", fallback: "Bestellbearbeitung"),
                    message: "Bestellung und bestätigte Zahlung prüfen, danach selbst bei PODpartner bestellen. Diese Übersicht löst weder Produktion noch Zahlung aus.",
                    colorScheme: colorScheme, world: .shop)
                    .listRowInsets(EdgeInsets()).listRowBackground(Color.clear)
                DisclosureGroup(AppLocalized.text("shop.manual_merch_orders.editing_notes", fallback: "Hinweise zur Bearbeitung"), isExpanded: $showsOperatingNotes) {
                    Text(AppLocalized.text("shop.manual_merch_orders.search_only_covers_loaded", fallback: "Suche gilt nur für geladene Bestellungen. Ältere Bestellungen unten nachladen. Lieferantenreferenz und Kosten sind nur für den Owner sichtbar. Keine automatische Produktion."))
                        .font(AppTypography.bodyCaption).foregroundStyle(.secondary)
                    Label(AppLocalized.text("shop.manual_merch_orders.installing_the_app_is", fallback: "App-Installation ist kein Backend-Rollout. Speichern und Benachrichtigungen benötigen separat veröffentlichte Funktionen und konfigurierte Dienste."), systemImage: "info.circle")
                        .font(AppTypography.bodyCaption).foregroundStyle(.secondary)
                }
            }
            if store.isLoading {
                SkydownStatePanel(title: "Bestellungen werden geladen",
                    message: "Vorhandene Einträge bleiben sichtbar. Bitte warte, bevor du weitere Seiten anforderst.",
                    colorScheme: colorScheme, isLoading: true)
            }
            if let errorMessage = store.errorMessage {
                SkydownStatePanel(title: store.failedRequestWasAppend ? "Ältere Bestellungen nicht geladen" : "Bestellungen nicht verfügbar", message: errorMessage,
                    colorScheme: colorScheme, systemImage: "exclamationmark.triangle",
                    isLoading: store.isLoading, actionTitle: "Erneut laden",
                    action: { Task { await store.retryLastLoad() } }, tone: .error)
            }
            if !store.isLoading && store.entries.isEmpty && store.errorMessage == nil {
                SkydownStatePanel(title: "Noch keine Bestellungen", message: "Neue Bestellungen erscheinen hier. Diese Ansicht löst keine Produktion aus.",
                    colorScheme: colorScheme, systemImage: "shippingbox")
            }
            ForEach(store.filteredEntries) { entry in
                ManualMerchOrderCard(entry: entry, colorScheme: colorScheme)
            }
            if !store.isLoading && store.errorMessage == nil && !store.search.isEmpty && store.filteredEntries.isEmpty && !store.entries.isEmpty {
                SkydownStatePanel(title: "Keine passenden geladenen Bestellungen",
                    message: "Die Suche umfasst nur bereits geladene Bestell-IDs und Kundennamen. Suchbegriff ändern oder ältere Bestellungen nachladen.",
                    colorScheme: colorScheme, systemImage: "magnifyingglass",
                    actionTitle: "Suche leeren", action: { store.search = "" })
            }
            if store.hasMore {
                SkydownBrandActionButton(
                    title: "Ältere Bestellungen laden", accent: AppColors.accent(for: colorScheme),
                    colorScheme: colorScheme, role: .muted, isEnabled: !store.isLoading,
                    action: { Task { await store.load(append: true) } }
                )
            }
        }
        .navigationTitle(AppLocalized.text("shop.manual_merch_orders.order_processing", fallback: "Bestellbearbeitung"))
        .scrollContentBackground(.hidden)
        .background(SkydownScreenBackground(colorScheme: colorScheme, world: .shop))
        .skydownNavigationChrome(colorScheme: colorScheme)
        .searchable(text: $store.search, prompt: "Geladene Bestell-ID oder Kundenname")
        .task { await store.load() }
        .refreshable { await store.load() }
    }

}
