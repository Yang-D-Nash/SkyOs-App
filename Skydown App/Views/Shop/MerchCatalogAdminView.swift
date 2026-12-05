import SwiftUI
import UniformTypeIdentifiers

struct MerchCatalogAdminView: View {
    private enum Section: String, CaseIterable, Identifiable {
        case products = "Pieces"
        case categories = "Kategorien"
        case finances = "Finanzen"
        var id: String { rawValue }
    }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @StateObject private var store = MerchCatalogAdminStore()
    @State private var section: Section = .products
    @State private var productDraft: MerchandiseItem?
    @State private var categoryDraft: MerchandiseCategory?
    @State private var search = ""
    @State private var showLegacyImports = false
    @State private var showArchived = false
    @State private var selectedCategory = "all"
    @State private var selectedStatus = "all"
    @State private var exportDocument: MerchFinanceCSV?
    @State private var isExportPresented = false
    @State private var isImportPresented = false
    @State private var pendingProducts: [MerchandiseItem] = []

    private var query: String { search.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var canReorderProducts: Bool {
        query.isEmpty && selectedCategory == "all" && selectedStatus == "all" && !showLegacyImports && !showArchived && !store.isReordering
    }
    private var filteredProducts: [MerchandiseItem] {
        store.products.filter { product in
            product.isLegacyShopifyImport == showLegacyImports &&
                product.isArchived == showArchived &&
                (selectedCategory == "all" || product.categoryId == selectedCategory) &&
                (selectedStatus == "all" || (selectedStatus == "visible" ? product.isVisibleInApp : !product.isVisibleInApp)) &&
                (query.isEmpty || [product.name, product.category, product.sku ?? ""]
                .contains { $0.localizedStandardContains(query) })
        }
    }
    private var filteredCategories: [MerchandiseCategory] {
        store.categories.filter { category in
            query.isEmpty || [category.name, category.slug, category.subtitle]
                .contains { $0.localizedStandardContains(query) }
        }
    }
    private var filteredFinancials: [MerchCatalogAdminStore.OrderFinancialSummary] {
        store.financials.filter { query.isEmpty || $0.id.localizedStandardContains(query) }
    }

    var body: some View {
        NavigationStack {
            Group {
                if store.isLoading {
                    SkydownStatePanel(title: "Katalog wird geladen",
                        message: "Vollständige Serverdaten werden benötigt, bevor du den Katalog bearbeiten kannst.",
                        colorScheme: colorScheme, isLoading: true)
                        .padding()
                } else {
                    List {
                        SkydownCinemaHorizon(colorScheme: colorScheme, world: .shop)
                            .listRowInsets(EdgeInsets()).listRowBackground(Color.clear).listRowSeparator(.hidden)
                        SkydownWorkspaceHeader(section: "Shop · Verwaltung", title: "Katalogpflege",
                            message: "Pieces, Bilder und Zuordnungen gezielt bearbeiten. Prüfe deinen Entwurf vor dem Speichern.",
                            colorScheme: colorScheme, world: .shop)
                            .listRowInsets(EdgeInsets()).listRowBackground(Color.clear).listRowSeparator(.hidden)
                        ForEach(MerchCatalogSource.allCases, id: \.self) { source in
                            if let message = store.readErrors[source] {
                                VStack(alignment: .leading, spacing: 6) {
                                    Label(source.title, systemImage: "exclamationmark.shield")
                                        .font(.inter(.subheadline).weight(.semibold))
                                    Text(message).font(.inter(.body)).textSelection(.enabled)
                                }
                                .accessibilityElement(children: .combine)
                            }
                        }
                        if !store.readErrors.isEmpty {
                            SkydownBrandActionButton(title: "Serverzugriffe erneut laden", systemImage: "arrow.clockwise",
                                                     accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme,
                                                     role: .muted) { store.reloadCatalog() }
                                .listRowBackground(Color.clear).listRowSeparator(.hidden)
                        }
                        if !store.isCatalogReady {
                            Label(AppLocalized.text("shop.merch_catalog_admin.editing_paused_complete_server", fallback: "Bearbeitung pausiert – vollständige Serverdaten fehlen."), systemImage: "wifi.exclamationmark")
                                .font(.inter(.caption))
                                .foregroundStyle(.secondary)
                        }
                        if dynamicTypeSize.isAccessibilitySize {
                            Picker(AppLocalized.text("shop.lane.metric.type", fallback: "Bereich"), selection: $section) {
                                ForEach(Section.allCases) { Text($0.rawValue).tag($0) }
                            }
                            .pickerStyle(.menu)
                        } else {
                            Picker(AppLocalized.text("shop.lane.metric.type", fallback: "Bereich"), selection: $section) {
                                ForEach(Section.allCases) { Text($0.rawValue).tag($0) }
                            }
                            .pickerStyle(.segmented)
                        }

                        if section != .finances, let notice = store.reorderNotice {
                            Label(notice, systemImage: "checkmark.circle")
                                .font(.inter(.caption)).foregroundStyle(.secondary)
                        }

                        if section == .products {
                            productRows
                                .disabled(!store.isCatalogReady)
                        } else if section == .categories {
                            categoryRows
                                .disabled(!store.isCatalogReady)
                        } else {
                            financeRows
                        }
                    }
                }
            }
            .navigationTitle(AppLocalized.text("shop.merch_catalog_admin.manage_shop", fallback: "Shop verwalten"))
            .scrollContentBackground(.hidden)
            .background(SkydownScreenBackground(colorScheme: colorScheme, world: .shop))
            .skydownNavigationChrome(colorScheme: colorScheme)
            .fileExporter(isPresented: $isExportPresented, document: exportDocument,
                          contentType: .commaSeparatedText, defaultFilename: "merch-kalkulationen") { result in
                if case .failure(let error) = result { store.errorMessage = error.localizedDescription }
            }
            .searchable(text: $search, prompt: section == .finances ? "Bestell-ID suchen" : "Name, Kategorie oder SKU suchen")
            .onChange(of: section) { _, _ in search = "" }
            .onChange(of: store.invalidated) { _, invalidated in
                guard invalidated else { return }
                productDraft = nil
                categoryDraft = nil
                pendingProducts = []
                exportDocument = nil
                isExportPresented = false
                isImportPresented = false
            }
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled(store.isReordering || store.isImporting)
            .disabled(store.isReordering || store.isImporting)
            .overlay {
                if store.isReordering {
                    // Schwebender Status als Glas-Kapsel (iOS 26+), darunter Material – kein Kasten mit Kante.
                    HStack(spacing: 10) {
                        ProgressView()
                        Text(AppLocalized.text("shop.merch_catalog_admin.saving_order", fallback: "Reihenfolge wird gespeichert …")).font(.inter(.subheadline).weight(.semibold)).lineLimit(1)
                    }
                    .padding(.horizontal, 18).padding(.vertical, 12)
                    .skydownGlass(in: Capsule(), interactive: false)
                    .transition(.opacity)
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { isImportPresented = true } label: {
                        Image(systemName: "square.and.arrow.down")
                    }
                    .accessibilityLabel(AppLocalized.text("shop.merch_catalog_admin.import_verified_collection", fallback: "Geprüfte Kollektion importieren"))
                    .disabled(!store.isCatalogReady || store.isReordering || store.isImporting)
                }
                ToolbarItem(placement: .bottomBar) {
                    if section != .finances { EditButton().disabled(store.isReordering || !store.isCatalogReady) }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button(AppLocalized.text("common.close", fallback: "Schließen")) { dismiss() }.disabled(store.isReordering)
                }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        if section == .products {
                            productDraft = MerchandiseItem(
                                name: "", price: 0, description: "", imageURLs: [], available: true,
                                source: "manual", isVisibleInApp: false, fulfillmentProvider: "manual"
                            )
                        } else if section == .categories {
                            categoryDraft = MerchandiseCategory(name: "", isVisibleInApp: false)
                        }
                    } label: { Image(systemName: "plus") }
                    .accessibilityLabel(section == .products ? "Neues Piece anlegen" : "Neue Kategorie anlegen")
                    .disabled(section == .finances || store.isReordering || !store.isCatalogReady)
                }
            }
            .sheet(item: $productDraft) { product in
                MerchProductEditor(product: product, categories: store.categories) { updated in
                    try await store.save(product: updated, original: product)
                }
            }
            .sheet(isPresented: $isImportPresented) {
                MerchCollectionImportView(store: store)
            }
            .sheet(item: $categoryDraft) { category in
                MerchCategoryEditor(category: category, isNew: !store.categories.contains(where: { $0.id == category.id }),
                    references: CategoryReferenceSummary(names: store.products.filter { $0.categoryId == category.id }.map(\.name), complete: store.isCatalogReady)) { updated in
                    try await store.save(category: updated)
                }
            }
            .confirmationDialog(AppLocalized.text("shop.merch_catalog_admin.archive_pieces", fallback: "Pieces archivieren?"), isPresented: Binding(
                get: { !pendingProducts.isEmpty },
                set: { if !$0 { pendingProducts = [] } }
            ), titleVisibility: .visible) {
                Button(AppLocalized.text("shop.merch_catalog_admin.archive", fallback: "Archivieren"), role: .destructive) { confirmDeletion() }
                    .accessibilityIdentifier("shop.admin.confirm_delete")
                Button(AppLocalized.text("common.cancel", fallback: "Abbrechen"), role: .cancel) { pendingProducts = [] }
            } message: {
                Text(pendingRemovalMessage)
            }
            .alert(AppLocalized.text("shop.merch_catalog_admin.catalog_could_not_be", fallback: "Katalog konnte nicht aktualisiert werden"), isPresented: Binding(
                get: { store.errorMessage != nil },
                set: { if !$0 { store.errorMessage = nil } }
            )) { Button("OK", role: .cancel) {} } message: {
                Text(store.errorMessage ?? "Unbekannter Fehler")
            }
        }
    }

    private var pendingRemovalMessage: String {
        let names = pendingProducts.map { $0.name }
        let suffix = "\nPieces werden ausgeblendet und bleiben mit ihren Bestellreferenzen erhalten."
        return names.joined(separator: ", ") + suffix
    }

    @ViewBuilder private var productRows: some View {
        Text(AppLocalized.format("shop.merch_catalog_admin.pieces_changes_are_saved", fallback: "%@ Pieces · Änderungen werden direkt gespeichert", "\(filteredProducts.count)"))
            .font(.inter(.caption)).foregroundStyle(.secondary)
        Picker(AppLocalized.text("shop.merch_catalog_admin.filter_category", fallback: "Kategorie filtern"), selection: $selectedCategory) {
            Text(AppLocalized.text("shop.merch_catalog_admin.all_categories", fallback: "Alle Kategorien")).tag("all")
            Text(AppLocalized.text("shop.merch_catalog_admin.no_category", fallback: "Ohne Kategorie")).tag("")
            ForEach(store.categories) { Text($0.name).tag($0.id) }
        }
        Picker(AppLocalized.text("shop.merch_catalog_admin.visibility", fallback: "Sichtbarkeit"), selection: $selectedStatus) {
            Text(AppLocalized.text("shop.lane.kind.all", fallback: "Alle")).tag("all")
            Text(AppLocalized.text("shop.detail.badge.visible", fallback: "Sichtbar")).tag("visible")
            Text(AppLocalized.text("shop.merch_catalog_admin.hidden", fallback: "Ausgeblendet")).tag("hidden")
        }
        SkydownToggleRow(title: "Alte Importe anzeigen", isOn: $showLegacyImports, colorScheme: colorScheme)
        SkydownToggleRow(title: "Archiv anzeigen", isOn: $showArchived, colorScheme: colorScheme)
        if showArchived {
            Text(AppLocalized.text("shop.merch_catalog_admin.archived_pieces_stay_saved", fallback: "Archivierte Pieces bleiben gespeichert, sind aber nicht im Verkauf. Per Langdruck als ausgeblendeten Entwurf wiederherstellen."))
                .font(.inter(.caption)).foregroundStyle(.secondary)
        }
        if showLegacyImports {
            Text(AppLocalized.text("shop.merch_catalog_admin.archived_import_products_no", fallback: "Archivierte Importprodukte erscheinen nicht mehr im Shop. Historische Zuordnungen bleiben erhalten. Neue Pieces bitte im eigenen Katalog anlegen."))
                .font(.inter(.caption)).foregroundStyle(.secondary)
        }
        ForEach(filteredProducts) { product in
            Button { productDraft = product } label: {
                MerchAdminProductRow(product: product)
            }
            .buttonStyle(SkydownTactileButtonStyle())
            .listRowBackground(Color.clear)
            .contextMenu {
                if product.isArchived {
                    Button(AppLocalized.text("shop.merch_catalog_admin.restore_as_draft", fallback: "Als Entwurf wiederherstellen")) {
                        Task {
                            do { try await store.archive(product: product, restore: true) }
                            catch { store.errorMessage = error.localizedDescription }
                        }
                    }
                }
                if !product.isLegacyShopifyImport {
                    Button {
                        productDraft = product.adminNewDraftCopy
                    } label: {
                        Label(AppLocalized.text("shop.merch_catalog_admin.duplicate_as_new_piece", fallback: "Als neues Piece duplizieren"), systemImage: "doc.on.doc")
                    }
                }
            }
        }
        .onDelete { offsets in deleteProducts(at: offsets) }
        .onMove { offsets, destination in moveProducts(from: offsets, to: destination) }
        .deleteDisabled(showArchived)
        .moveDisabled(!canReorderProducts)
        Text(AppLocalized.text("shop.merch_catalog_admin.sort_via_edit_using", fallback: "Über Bearbeiten an den Griffen sortieren. Dafür Suche und Filter zurücksetzen. Featured-Pieces bleiben im Kundenshop bevorzugt."))
            .font(.inter(.caption)).foregroundStyle(.secondary)
        Text(AppLocalized.text("shop.merch_catalog_admin.long_press_a_piece", fallback: "Piece länger drücken → Als neues Piece duplizieren. Bilder, Beschreibung und Varianten dienen als Vorlage. SKUs, Kosten und Bestände musst du für die Kopie neu einpflegen; sie startet ausgeblendet und nicht verkäuflich."))
            .font(.inter(.caption)).foregroundStyle(.secondary)
        if filteredProducts.isEmpty {
            Text(query.isEmpty ? "Noch keine Pieces angelegt." : "Keine passenden Pieces. Name, Kategorie oder SKU prüfen.")
                .foregroundStyle(.secondary)
        }

    }

    @ViewBuilder private var categoryRows: some View {
        ForEach(filteredCategories) { category in
            Button { categoryDraft = category } label: {
                MerchAdminCategoryRow(
                    category: category,
                    ownPieceCount: store.products.filter { $0.categoryId == category.id && !$0.isLegacyShopifyImport }.count,
                    legacyPieceCount: store.products.filter { $0.categoryId == category.id && $0.isLegacyShopifyImport }.count
                )
            }
            .buttonStyle(.plain)
            .contextMenu {
                Button {
                    selectedCategory = category.id
                    selectedStatus = "all"
                    showLegacyImports = false
                    search = ""
                    section = .products
                } label: {
                    Label(AppLocalized.text("shop.merch_catalog_admin.show_assigned_pieces", fallback: "Zugeordnete Pieces anzeigen"), systemImage: "shippingbox")
                }
            }
        }
        .onMove { offsets, destination in moveCategories(from: offsets, to: destination) }
        .moveDisabled(!query.isEmpty || store.isReordering)
        Text(AppLocalized.text("shop.merch_catalog_admin.sort_categories_via_edit", fallback: "Über Bearbeiten Kategorien an den Griffen sortieren. Änderungen werden gemeinsam gespeichert."))
            .font(.inter(.caption)).foregroundStyle(.secondary)
        Text(CategoryReferenceSummary.deletionBlocked).font(.inter(.caption)).foregroundStyle(.secondary)
        Text(AppLocalized.text("shop.merch_catalog_admin.long_press_a_category", fallback: "Kategorie länger drücken, um ihre eigenen Pieces anzuzeigen. Die Anzahl enthält auch ausgeblendete Pieces und ist keine Zahl verkäuflicher Produkte."))
            .font(.inter(.caption)).foregroundStyle(.secondary)
        if filteredCategories.isEmpty {
            Text(query.isEmpty ? "Noch keine Kategorien angelegt." : "Keine passenden Kategorien.")
                .foregroundStyle(.secondary)
        }

    }

    @ViewBuilder private var financeRows: some View {
        NavigationLink { OwnerNetReviewView() } label: {
            Label(netCopy("title", "Apple net revenue"), systemImage: "doc.text.magnifyingglass")
        }
        NavigationLink {
            ManualMerchOrdersView()
        } label: {
            Label(AppLocalized.text("shop.merch_catalog_admin.process_orders_manually", fallback: "Bestellungen manuell abwickeln"), systemImage: "shippingbox")
        }
        NavigationLink {
            SubscriptionReviewAdminView()
        } label: {
            Label(AppLocalized.text("billing.review.title", fallback: "Payment review"), systemImage: "exclamationmark.shield")
        }
        NavigationLink {
            ProjectNotificationAdminView()
        } label: {
            Label(AppLocalized.text("project.outbox.title", fallback: "Project notifications"), systemImage: "tray.full")
        }
        MerchFinancialSummaryCard(financials: store.financials)
        Button {
            exportDocument = MerchFinanceCSV(rows: filteredFinancials)
            isExportPresented = true
        } label: {
            Label(AppLocalized.text("shop.merch_catalog_admin.export_displayed_calculations_as", fallback: "Angezeigte Kalkulationen als CSV exportieren"), systemImage: "square.and.arrow.up")
        }
        .disabled(filteredFinancials.isEmpty)
        Text(AppLocalized.text("shop.merch_catalog_admin.exports_the_currently_loaded", fallback: "Exportiert die aktuell geladenen Treffer einschließlich offener Fälle. Keine Kundenadressen, kein DATEV-Export und kein Ersatz für Rechnungen oder Lieferantenbelege. Gebühren und Lieferantenversand bleiben Schätzwerte."))
            .font(.inter(.caption)).foregroundStyle(.secondary)
        ForEach(filteredFinancials) { financial in
            MerchFinancialRow(financial: financial)
        }
        if !query.isEmpty && filteredFinancials.isEmpty {
            Text(AppLocalized.text("shop.merch_catalog_admin.no_order_found_with", fallback: "Keine Bestellung mit dieser ID gefunden."))
                .foregroundStyle(.secondary)
        }
    }

    private func moveProducts(from offsets: IndexSet, to destination: Int) {
        guard canReorderProducts else { return }
        let original = filteredProducts
        guard original.allSatisfy({ $0.id != nil }) else { return }
        var ordered = original
        ordered.move(fromOffsets: offsets, toOffset: destination)
        let expected = Dictionary(uniqueKeysWithValues: original.compactMap { product in
            product.id.map { ($0, product.sortOrder) }
        })
        Task { await store.reorder(collection: "merchandise", orderedIDs: ordered.compactMap(\.id), expectedPositions: expected) }
    }

    private func moveCategories(from offsets: IndexSet, to destination: Int) {
        guard query.isEmpty, !store.isReordering else { return }
        let original = filteredCategories
        var ordered = original
        ordered.move(fromOffsets: offsets, toOffset: destination)
        let expected = Dictionary(uniqueKeysWithValues: original.map { ($0.id, $0.sortOrder) })
        Task { await store.reorder(collection: "merchCategories", orderedIDs: ordered.map(\.id), expectedPositions: expected) }
    }

    private func deleteProducts(at offsets: IndexSet) {
        let products = filteredProducts
        pendingProducts = offsets.compactMap { products.indices.contains($0) ? products[$0] : nil }
    }

    private func confirmDeletion() {
        let products = pendingProducts
        pendingProducts = []
        Task {
            for product in products {
                do { try await store.archive(product: product) }
                catch { store.errorMessage = error.localizedDescription; return }
            }
        }
    }
}
