import SwiftUI
import Combine
import FirebaseFirestore

@MainActor
final class MerchCatalogAdminStore: ObservableObject {
    struct OrderFinancialSummary: Identifiable {
        let id: String
        let grossRevenue: Double
        let includedTax: Double
        let productCost: Double
        let paymentFee: Double
        let fulfillmentShippingCost: Double
        let contributionMargin: Double
        let currency: String
        let status: String
        let paymentStatus: String
        let createdAt: Date
    }

    @Published private(set) var products: [MerchandiseItem] = []
    @Published private(set) var categories: [MerchandiseCategory] = []
    @Published private(set) var financials: [OrderFinancialSummary] = []
    @Published private(set) var isLoading = true
    @Published var errorMessage: String?

    private let firestore: Firestore
    private var productListener: ListenerRegistration?
    private var categoryListener: ListenerRegistration?
    private var financialListener: ListenerRegistration?
    private var costListener: ListenerRegistration?
    private var productCosts: [String: [String: Any]] = [:]
    private var catalogProducts: [MerchandiseItem] = []

    init(firestore: Firestore = Firestore.firestore()) {
        self.firestore = firestore
        observe()
    }

    func save(category: MerchandiseCategory) async throws {
        let id = category.id.trimmingCharacters(in: .whitespacesAndNewlines)
        let reference = id.isEmpty
            ? firestore.collection("merchCategories").document()
            : firestore.collection("merchCategories").document(id)
        try await reference.setData([
            "name": category.name.trimmedAdmin,
            "slug": category.slug.trimmedAdmin.isEmpty ? category.name.adminSlug : category.slug.adminSlug,
            "subtitle": category.subtitle.trimmedAdmin,
            "imageURL": category.imageURL.trimmedAdmin,
            "isVisibleInApp": category.isVisibleInApp,
            "sortOrder": category.sortOrder,
            "updatedAt": FieldValue.serverTimestamp(),
        ], merge: true)
    }

    func delete(category: MerchandiseCategory) async throws {
        guard !products.contains(where: { $0.categoryId == category.id }) else {
            throw NSError(
                domain: "MerchCatalogAdmin",
                code: 409,
                userInfo: [NSLocalizedDescriptionKey: "Die Kategorie wird noch von Pieces verwendet. Bitte diese zuerst umsortieren."]
            )
        }
        try await firestore.collection("merchCategories").document(category.id).delete()
    }

    func save(product: MerchandiseItem, original: MerchandiseItem) async throws {
        let amounts = [product.price] + [product.unitCost, product.minimumProfitAmount].compactMap { $0 }
            + product.variants.flatMap { [$0.price] + [$0.unitCost].compactMap { $0 } }
        guard !product.name.trimmedAdmin.isEmpty,
              amounts.allSatisfy({ $0.isFinite && $0 >= 0 }),
              Set(product.variants.map(\.id)).count == product.variants.count,
              product.variants.allSatisfy({ !$0.id.isEmpty && ($0.stockQuantity ?? 0) >= 0 }),
              (product.stockQuantity ?? 0) >= 0 else {
            throw NSError(domain: "MerchCatalog", code: 400, userInfo: [
                NSLocalizedDescriptionKey: "Bitte Name, eindeutige Varianten und nichtnegative Preise, Kosten und Bestaende pruefen."
            ])
        }
        let reference = product.id?.trimmedAdmin.isEmpty == false
            ? firestore.collection("merchandise").document(product.id!)
            : firestore.collection("merchandise").document()
        let variants = product.variants.map { variant -> [String: Any] in
            var payload: [String: Any] = [
                "id": variant.id,
                "title": variant.title.trimmedAdmin,
                "size": variant.size?.trimmedAdmin ?? "",
                "color": variant.color?.trimmedAdmin ?? "",
                "shopifyVariantId": variant.shopifyVariantId?.trimmedAdmin ?? "",
                "sku": variant.sku?.trimmedAdmin ?? "",
                "price": variant.price,
                "currency": variant.currency,
                "availableForSale": variant.availableForSale,
            ]
            if let unitCost = variant.unitCost { payload["unitCost"] = unitCost }
            if let stockQuantity = variant.stockQuantity { payload["stockQuantity"] = stockQuantity }
            return payload
        }
        var payload: [String: Any] = [
            "name": product.name.trimmedAdmin,
            "description": product.description.trimmedAdmin,
            "price": product.price,
            "currency": product.currency.trimmedAdmin.uppercased(),
            "imageURLs": product.imageURLs,
            "imageUrls": product.imageURLs,
            "available": product.available,
            "availableForSale": product.availableForSale,
            "sku": product.sku?.trimmedAdmin ?? "",
            "shopifyProductId": product.shopifyProductId?.trimmedAdmin ?? "",
            "shopifyHandle": product.shopifyHandle?.trimmedAdmin ?? "",
            "shopifySyncActive": product.shopifySyncActive,
            "variants": variants,
            "source": product.source.trimmedAdmin.isEmpty ? "manual" : product.source,
            "isVisibleInApp": product.isVisibleInApp,
            "featured": product.featured,
            "sortOrder": product.sortOrder,
            "customBadge": product.customBadge.trimmedAdmin,
            "customImageOverride": product.customImageOverride.trimmedAdmin,
            "categoryId": product.categoryId.trimmedAdmin,
            "category": product.category.trimmedAdmin,
            "collabPartner": product.collabPartner.trimmedAdmin,
            "shopifyCollectionHandles": product.shopifyCollectionHandles,
            "fulfillmentProvider": product.fulfillmentProvider.trimmedAdmin,
            "costCurrency": product.costCurrency.trimmedAdmin.uppercased(),
            "trackInventory": product.trackInventory,
            "updatedAt": FieldValue.serverTimestamp(),
        ]
        payload["unitCost"] = FieldValue.delete()
        payload["minimumProfitAmount"] = FieldValue.delete()
        payload["costCurrency"] = FieldValue.delete()
        payload["variants"] = variants.map { variant in
            variant.filter { $0.key != "unitCost" }
        }
        if let stockQuantity = product.stockQuantity { payload["stockQuantity"] = stockQuantity }
        if product.id == nil { payload["createdAt"] = FieldValue.serverTimestamp() }
        let costPayload: [String: Any] = [
            "unitCost": product.unitCost.map { $0 as Any } ?? FieldValue.delete(),
            "minimumProfitAmount": product.minimumProfitAmount.map { $0 as Any } ?? FieldValue.delete(),
            "costCurrency": product.costCurrency.uppercased(),
            "variantCosts": Dictionary(uniqueKeysWithValues: product.variants.compactMap { variant in
                variant.unitCost.map { (variant.id, $0) }
            }),
            "updatedAt": FieldValue.serverTimestamp(),
        ]
        let costsReference = firestore.collection("merchandiseCosts").document(reference.documentID)
        let expectedStock = original.stockQuantity
        let expectedVariants = Dictionary(uniqueKeysWithValues: original.variants.map {
            ($0.id, $0.stockQuantity.map { $0 as Any } ?? NSNull())
        }) as NSDictionary
        let savedPayload = payload
        _ = try await firestore.runTransaction { transaction, errorPointer in
            do {
                let snapshot = try transaction.getDocument(reference)
                if original.id != nil {
                    guard let current = snapshot.data() else {
                        throw NSError(domain: "MerchCatalog", code: 409, userInfo: [
                            NSLocalizedDescriptionKey: "Dieses Piece wurde inzwischen entfernt. Bitte den Katalog neu öffnen."
                        ])
                    }
                    let currentStock = (current["stockQuantity"] as? NSNumber)?.intValue
                    let currentVariants = current["variants"] as? [[String: Any]] ?? []
                    var stockByVariant: [String: Any] = [:]
                    for variant in currentVariants {
                        guard let id = variant["id"] as? String, stockByVariant[id] == nil else {
                            throw NSError(domain: "MerchCatalog", code: 409, userInfo: [
                                NSLocalizedDescriptionKey: "Die gespeicherten Varianten sind ungültig. Bitte den Katalog neu laden."
                            ])
                        }
                        stockByVariant[id] = variant["stockQuantity"] ?? NSNull()
                    }
                    guard currentStock == expectedStock,
                          (stockByVariant as NSDictionary).isEqual(expectedVariants),
                          (current["trackInventory"] as? Bool ?? false) == original.trackInventory else {
                        throw NSError(domain: "MerchCatalog", code: 409, userInfo: [
                            NSLocalizedDescriptionKey: "Der Bestand wurde inzwischen geändert, möglicherweise durch eine Bestellung. Bitte abbrechen und das Piece neu öffnen. Deine Änderungen wurden nicht gespeichert."
                        ])
                    }
                }
                transaction.setData(savedPayload, forDocument: reference, merge: true)
                transaction.setData(costPayload, forDocument: costsReference, merge: true)
                return nil
            } catch {
                errorPointer?.pointee = error as NSError
                return nil
            }
        }
    }

    func delete(product: MerchandiseItem) async throws {
        guard let id = product.id, !id.isEmpty else { return }
        try await firestore.collection("merchandise").document(id).delete()
    }

    private func observe() {
        productListener = firestore.collection("merchandise").addSnapshotListener { [weak self] snapshot, error in
            Task { @MainActor in
                guard let self else { return }
                self.isLoading = false
                if let error { self.errorMessage = error.localizedDescription; return }
                self.catalogProducts = (snapshot?.documents.compactMap { $0.toMerchandiseItem() } ?? []).sorted {
                    if $0.sortOrder != $1.sortOrder { return $0.sortOrder < $1.sortOrder }
                    return $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
                }
                self.applyCosts()
            }
        }
        costListener = firestore.collection("merchandiseCosts").addSnapshotListener { [weak self] snapshot, error in
            Task { @MainActor in
                guard let self else { return }
                if let error { self.errorMessage = error.localizedDescription; return }
                self.productCosts = Dictionary(uniqueKeysWithValues: (snapshot?.documents ?? []).map { ($0.documentID, $0.data()) })
                self.applyCosts()
            }
        }
        categoryListener = firestore.collection("merchCategories").addSnapshotListener { [weak self] snapshot, error in
            Task { @MainActor in
                guard let self else { return }
                if let error { self.errorMessage = error.localizedDescription; return }
                self.categories = (snapshot?.documents.compactMap { document in
                    let data = document.data()
                    guard let name = data["name"] as? String else { return nil }
                    return MerchandiseCategory(
                        id: document.documentID,
                        name: name,
                        slug: data["slug"] as? String ?? "",
                        subtitle: data["subtitle"] as? String ?? "",
                        imageURL: data["imageURL"] as? String ?? "",
                        isVisibleInApp: data["isVisibleInApp"] as? Bool ?? true,
                        sortOrder: (data["sortOrder"] as? NSNumber)?.intValue ?? 0
                    )
                } ?? []).sorted {
                    if $0.sortOrder != $1.sortOrder { return $0.sortOrder < $1.sortOrder }
                    return $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
                }
            }
        }
        financialListener = firestore.collection("orderFinancials").addSnapshotListener { [weak self] snapshot, error in
            Task { @MainActor in
                guard let self else { return }
                if let error { self.errorMessage = error.localizedDescription; return }
                self.financials = (snapshot?.documents.map { document in
                    let data = document.data()
                    return OrderFinancialSummary(
                        id: document.documentID,
                        grossRevenue: (data["grossRevenueAmount"] as? NSNumber)?.doubleValue ?? 0,
                        includedTax: (data["includedTaxAmount"] as? NSNumber)?.doubleValue ?? 0,
                        productCost: (data["productCostAmount"] as? NSNumber)?.doubleValue ?? 0,
                        paymentFee: (data["paymentFeeEstimateAmount"] as? NSNumber)?.doubleValue ?? 0,
                        fulfillmentShippingCost: (data["fulfillmentShippingCostEstimateAmount"] as? NSNumber)?.doubleValue ?? 0,
                        contributionMargin: (data["contributionMarginAmount"] as? NSNumber)?.doubleValue ?? 0,
                        currency: data["currency"] as? String ?? "EUR",
                        status: data["calculationStatus"] as? String ?? "unknown",
                        paymentStatus: data["paymentStatus"] as? String ?? "pending",
                        createdAt: (data["createdAt"] as? Timestamp)?.dateValue() ?? .distantPast
                    )
                } ?? []).sorted { $0.createdAt > $1.createdAt }
            }
        }
    }

    private func applyCosts() {
        products = catalogProducts.map { original in
            var product = original
            guard let id = product.id, let costs = productCosts[id] else { return product }
            product.unitCost = (costs["unitCost"] as? NSNumber)?.doubleValue
            product.minimumProfitAmount = (costs["minimumProfitAmount"] as? NSNumber)?.doubleValue
            product.costCurrency = costs["costCurrency"] as? String ?? product.currency
            let variants = costs["variantCosts"] as? [String: NSNumber] ?? [:]
            for index in product.variants.indices {
                product.variants[index].unitCost = variants[product.variants[index].id]?.doubleValue
            }
            return product
        }
    }

    deinit {
        productListener?.remove()
        categoryListener?.remove()
        financialListener?.remove()
        costListener?.remove()
    }
}

struct MerchCatalogAdminView: View {
    private enum Section: String, CaseIterable, Identifiable {
        case products = "Pieces"
        case categories = "Kategorien"
        case finances = "Finanzen"
        var id: String { rawValue }
    }

    @Environment(\.dismiss) private var dismiss
    @StateObject private var store = MerchCatalogAdminStore()
    @State private var section: Section = .products
    @State private var productDraft: MerchandiseItem?
    @State private var categoryDraft: MerchandiseCategory?
    @State private var search = ""
    @State private var pendingProducts: [MerchandiseItem] = []
    @State private var pendingCategories: [MerchandiseCategory] = []

    private var query: String { search.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var filteredProducts: [MerchandiseItem] {
        store.products.filter { product in
            query.isEmpty || [product.name, product.category, product.sku ?? ""]
                .contains { $0.localizedStandardContains(query) }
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
                    ProgressView("Katalog wird geladen …")
                } else {
                    List {
                        Picker("Bereich", selection: $section) {
                            ForEach(Section.allCases) { Text($0.rawValue).tag($0) }
                        }
                        .pickerStyle(.segmented)
                        .listRowBackground(Color.clear)

                        if section == .products {
                            ForEach(filteredProducts) { product in
                                Button { productDraft = product } label: {
                                    MerchAdminProductRow(product: product)
                                }
                                .buttonStyle(.plain)
                            }
                            .onDelete { offsets in deleteProducts(at: offsets) }
                            if filteredProducts.isEmpty {
                                Text(query.isEmpty ? "Noch keine Pieces angelegt." : "Keine passenden Pieces. Name, Kategorie oder SKU prüfen.")
                                    .foregroundStyle(.secondary)
                            }
                        } else if section == .categories {
                            ForEach(filteredCategories) { category in
                                Button { categoryDraft = category } label: {
                                    MerchAdminCategoryRow(category: category)
                                }
                                .buttonStyle(.plain)
                            }
                            .onDelete { offsets in deleteCategories(at: offsets) }
                            if filteredCategories.isEmpty {
                                Text(query.isEmpty ? "Noch keine Kategorien angelegt." : "Keine passenden Kategorien.")
                                    .foregroundStyle(.secondary)
                            }
                        } else {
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
                            ForEach(filteredFinancials) { financial in
                                MerchFinancialRow(financial: financial)
                            }
                            if !query.isEmpty && filteredFinancials.isEmpty {
                                Text("Keine Bestellung mit dieser ID gefunden.")
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Shop verwalten")
            .searchable(text: $search, prompt: section == .finances ? "Bestell-ID suchen" : "Name, Kategorie oder SKU suchen")
            .onChange(of: section) { _, _ in search = "" }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schließen") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        if section == .products {
                            productDraft = MerchandiseItem(
                                name: "", price: 0, description: "", imageURLs: [], available: true,
                                source: "manual", fulfillmentProvider: "manual"
                            )
                        } else if section == .categories {
                            categoryDraft = MerchandiseCategory(name: "")
                        }
                    } label: { Image(systemName: "plus") }
                    .disabled(section == .finances)
                }
            }
            .sheet(item: $productDraft) { product in
                MerchProductEditor(product: product, categories: store.categories) { updated in
                    try await store.save(product: updated, original: product)
                }
            }
            .sheet(item: $categoryDraft) { category in
                MerchCategoryEditor(category: category) { updated in
                    try await store.save(category: updated)
                }
            }
            .confirmationDialog("Katalogeinträge löschen?", isPresented: Binding(
                get: { !pendingProducts.isEmpty || !pendingCategories.isEmpty },
                set: { if !$0 { pendingProducts = []; pendingCategories = [] } }
            ), titleVisibility: .visible) {
                Button("Löschen", role: .destructive) { confirmDeletion() }
                    .accessibilityIdentifier("shop.admin.confirm_delete")
                Button("Abbrechen", role: .cancel) { pendingProducts = []; pendingCategories = [] }
            } message: {
                Text((pendingProducts.map(\.name) + pendingCategories.map(\.name)).joined(separator: ", "))
            }
            .alert("Katalog konnte nicht aktualisiert werden", isPresented: Binding(
                get: { store.errorMessage != nil },
                set: { if !$0 { store.errorMessage = nil } }
            )) { Button("OK", role: .cancel) {} } message: {
                Text(store.errorMessage ?? "Unbekannter Fehler")
            }
        }
    }

    private func deleteProducts(at offsets: IndexSet) {
        let products = filteredProducts
        pendingCategories = []
        pendingProducts = offsets.compactMap { products.indices.contains($0) ? products[$0] : nil }
    }

    private func deleteCategories(at offsets: IndexSet) {
        let categories = filteredCategories
        pendingProducts = []
        pendingCategories = offsets.compactMap { categories.indices.contains($0) ? categories[$0] : nil }
    }

    private func confirmDeletion() {
        let products = pendingProducts
        let categories = pendingCategories
        pendingProducts = []
        pendingCategories = []
        Task {
            for product in products {
                do { try await store.delete(product: product) }
                catch { store.errorMessage = error.localizedDescription; return }
            }
            for category in categories {
                do { try await store.delete(category: category) }
                catch { store.errorMessage = error.localizedDescription; return }
            }
        }
    }
}

private struct MerchFinancialSummaryCard: View {
    let financials: [MerchCatalogAdminStore.OrderFinancialSummary]
    private var paid: [MerchCatalogAdminStore.OrderFinancialSummary] {
        financials.filter { $0.status == "calculated" && $0.paymentStatus == "confirmed" }
    }
    private var currencies: [String] { Array(Set(paid.map(\.currency))).sorted() }

    var body: some View {
        Section("Gesamtübersicht · ohne Suchfilter") {
            ForEach(currencies, id: \.self) { currency in
                let orders = paid.filter { $0.currency == currency }
                LabeledContent("Umsatz brutto (\(currency))", value: orders.reduce(0) { $0 + $1.grossRevenue }.formatted(.currency(code: currency)))
                LabeledContent("Enthaltene MwSt. (\(currency))", value: orders.reduce(0) { $0 + $1.includedTax }.formatted(.currency(code: currency)))
                LabeledContent("Deckungsbeitrag (\(currency))", value: orders.reduce(0) { $0 + $1.contributionMargin }.formatted(.currency(code: currency)))
            }
            if paid.isEmpty { Text("Noch keine kalkulierten, bezahlten Bestellungen.").foregroundStyle(.secondary) }
            if financials.contains(where: { $0.paymentStatus == "confirmed" && $0.status != "calculated" }) {
                Label("Mindestens eine Bestellung hat unvollständige Kostendaten.", systemImage: "exclamationmark.triangle.fill")
                    .font(.caption).foregroundStyle(.orange)
            }
            Text("Deckungsbeitrag ist keine Steuererklärung: Er zeigt die gespeicherte Server-Kalkulation und sollte mit Buchhaltung/Steuerberatung abgestimmt werden.")
                .font(.caption).foregroundStyle(.secondary)
        }
    }
}

private struct MerchFinancialRow: View {
    let financial: MerchCatalogAdminStore.OrderFinancialSummary
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(financial.id).font(.caption.monospaced()).lineLimit(1)
                Spacer()
                Text(financial.paymentStatus == "confirmed" ? "bezahlt" : financial.paymentStatus)
                    .font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
                Text(financial.contributionMargin.formatted(.currency(code: financial.currency)))
                    .font(.headline).foregroundStyle(financial.contributionMargin >= 0 ? .green : .red)
            }
            Text(financial.createdAt, format: .dateTime.day().month().year().hour().minute())
                .font(.caption2).foregroundStyle(.secondary)
            Text("Brutto \(financial.grossRevenue.formatted(.currency(code: financial.currency))) · MwSt. \(financial.includedTax.formatted(.currency(code: financial.currency))) · Ware \(financial.productCost.formatted(.currency(code: financial.currency))) · Payment \(financial.paymentFee.formatted(.currency(code: financial.currency))) · Versand \(financial.fulfillmentShippingCost.formatted(.currency(code: financial.currency)))")
                .font(.caption).foregroundStyle(.secondary)
        }
    }
}

private struct MerchAdminProductRow: View {
    let product: MerchandiseItem
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: product.isVisibleInApp ? "shippingbox.fill" : "shippingbox")
                .foregroundStyle(product.isVisibleInApp ? Color.purple : Color.secondary)
            VStack(alignment: .leading, spacing: 3) {
                Text(product.name.isEmpty ? "Neues Piece" : product.name).font(.headline)
                Text("\(product.category.isEmpty ? "Ohne Kategorie" : product.category) · \(product.price, format: .currency(code: product.currency))")
                    .font(.caption).foregroundStyle(.secondary)
                if product.unitCost == nil {
                    Text("Kosten fehlen").font(.caption2.weight(.semibold)).foregroundStyle(.orange)
                }
            }
            Spacer()
            Text(product.availableForSale ? "Live" : "Pause").font(.caption).foregroundStyle(product.availableForSale ? Color.green : Color.secondary)
        }
        .contentShape(Rectangle())
    }
}

private struct MerchAdminCategoryRow: View {
    let category: MerchandiseCategory
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text(category.name).font(.headline)
                Text(category.subtitle.isEmpty ? category.slug : category.subtitle).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: category.isVisibleInApp ? "eye.fill" : "eye.slash").foregroundStyle(.secondary)
        }
        .contentShape(Rectangle())
    }
}

private struct MerchCategoryEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State private var draft: MerchandiseCategory
    @State private var isSaving = false
    @State private var errorMessage: String?
    let onSave: (MerchandiseCategory) async throws -> Void

    init(category: MerchandiseCategory, onSave: @escaping (MerchandiseCategory) async throws -> Void) {
        _draft = State(initialValue: category)
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Kategorie") {
                    TextField("Name", text: $draft.name)
                    TextField("Slug", text: $draft.slug).textInputAutocapitalization(.never)
                    TextField("Untertitel", text: $draft.subtitle, axis: .vertical)
                    TextField("Bild-URL", text: $draft.imageURL).keyboardType(.URL)
                    Stepper("Sortierung: \(draft.sortOrder)", value: $draft.sortOrder, in: 0...10_000)
                    Toggle("In der App sichtbar", isOn: $draft.isVisibleInApp)
                }
            }
            .navigationTitle(draft.name.isEmpty ? "Neue Kategorie" : draft.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Abbrechen") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isSaving ? "Speichert …" : "Speichern") { save() }
                        .disabled(isSaving || draft.name.trimmedAdmin.isEmpty)
                }
            }
            .alert("Speichern fehlgeschlagen", isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {
                Button("OK", role: .cancel) {}
            } message: { Text(errorMessage ?? "Unbekannter Fehler") }
        }
    }

    private func save() {
        isSaving = true
        Task {
            do { try await onSave(draft); dismiss() }
            catch { errorMessage = error.localizedDescription; isSaving = false }
        }
    }
}

private struct MerchProductEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State private var draft: MerchandiseItem
    @State private var imageURLsText: String
    @State private var priceText: String
    @State private var costText: String
    @State private var minimumProfitText: String
    @State private var stockText: String
    @State private var isSaving = false
    @State private var errorMessage: String?
    let categories: [MerchandiseCategory]
    let onSave: (MerchandiseItem) async throws -> Void

    init(product: MerchandiseItem, categories: [MerchandiseCategory], onSave: @escaping (MerchandiseItem) async throws -> Void) {
        _draft = State(initialValue: product)
        _imageURLsText = State(initialValue: product.imageURLs.joined(separator: "\n"))
        _priceText = State(initialValue: product.price.adminDecimal)
        _costText = State(initialValue: product.unitCost?.adminDecimal ?? "")
        _minimumProfitText = State(initialValue: product.minimumProfitAmount?.adminDecimal ?? "")
        _stockText = State(initialValue: product.stockQuantity.map(String.init) ?? "")
        self.categories = categories
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Piece") {
                    TextField("Name", text: $draft.name)
                    TextField("Beschreibung", text: $draft.description, axis: .vertical).lineLimit(3...8)
                    TextField("Verkaufspreis", text: $priceText).keyboardType(.decimalPad)
                    TextField("Währung", text: $draft.currency).textInputAutocapitalization(.characters)
                    TextField("SKU", text: Binding(get: { draft.sku ?? "" }, set: { draft.sku = $0 }))
                    TextField("Badge", text: $draft.customBadge)
                    Stepper("Sortierung: \(draft.sortOrder)", value: $draft.sortOrder, in: 0...10_000)
                }

                Section("Kategorie") {
                    Picker("Kategorie", selection: $draft.categoryId) {
                        Text("Ohne Kategorie").tag("")
                        ForEach(categories) { Text($0.name).tag($0.id) }
                    }
                    TextField("Anzeigename / Legacy", text: $draft.category)
                    TextField("Collab-Partner", text: $draft.collabPartner)
                }

                Section("Bilder") {
                    TextField("Eine URL pro Zeile", text: $imageURLsText, axis: .vertical).lineLimit(3...10)
                }

                Section("Veröffentlichung") {
                    Toggle("In der App sichtbar", isOn: $draft.isVisibleInApp)
                    Toggle("Verkäuflich", isOn: $draft.availableForSale)
                    Toggle("Verfügbar", isOn: $draft.available)
                    Toggle("Featured", isOn: $draft.featured)
                }

                Section("Fulfillment & Kalkulation") {
                    Picker("Abwicklung", selection: $draft.fulfillmentProvider) {
                        Text("Manuell").tag("manual")
                        Text("POD über Shopify").tag("podpartner")
                    }
                    TextField("Stückkosten (netto)", text: $costText).keyboardType(.decimalPad)
                    TextField("Mindestgewinn pro Bestellung", text: $minimumProfitText).keyboardType(.decimalPad)
                    TextField("Kostenwährung", text: $draft.costCurrency).textInputAutocapitalization(.characters)
                    Toggle("Bestand überwachen", isOn: $draft.trackInventory)
                    if draft.trackInventory {
                        TextField("Bestand", text: $stockText).keyboardType(.numberPad)
                    }
                    if parsedCost == nil {
                        Label("Ohne Stückkosten kann der Margenschutz nicht sicher rechnen.", systemImage: "exclamationmark.triangle.fill")
                            .font(.caption).foregroundStyle(.orange)
                    }
                }

                Section("Varianten") {
                    ForEach($draft.variants) { $variant in
                        VStack(alignment: .leading, spacing: 8) {
                            TextField("Titel", text: $variant.title)
                            HStack {
                                TextField("Größe", text: Binding(get: { variant.size ?? "" }, set: { variant.size = $0 }))
                                TextField("Farbe", text: Binding(get: { variant.color ?? "" }, set: { variant.color = $0 }))
                            }
                            HStack {
                                TextField("Preis", value: $variant.price, format: .number).keyboardType(.decimalPad)
                                TextField("Kosten", value: $variant.unitCost, format: .number).keyboardType(.decimalPad)
                            }
                            TextField("SKU", text: Binding(get: { variant.sku ?? "" }, set: { variant.sku = $0 }))
                            Toggle("Verkäuflich", isOn: $variant.availableForSale)
                            Button("Variante entfernen", role: .destructive) {
                                draft.variants.removeAll { $0.id == variant.id }
                            }
                        }
                    }
                    Button("Variante hinzufügen") {
                        draft.variants.append(MerchandiseVariant(title: "", price: draft.price, currency: draft.currency))
                    }
                }
            }
            .navigationTitle(draft.name.isEmpty ? "Neues Piece" : draft.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Abbrechen") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isSaving ? "Speichert …" : "Speichern") { save() }
                        .disabled(isSaving || draft.name.trimmedAdmin.isEmpty || parsedPrice == nil)
                }
            }
            .alert("Speichern fehlgeschlagen", isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {
                Button("OK", role: .cancel) {}
            } message: { Text(errorMessage ?? "Unbekannter Fehler") }
        }
    }

    private var parsedPrice: Double? { priceText.adminDouble.flatMap { $0 >= 0 ? $0 : nil } }
    private var parsedCost: Double? { costText.adminDouble.flatMap { $0 >= 0 ? $0 : nil } }

    private func save() {
        guard let price = parsedPrice else { return }
        isSaving = true
        Task {
            var product = draft
            product.price = price
            product.unitCost = parsedCost
            product.minimumProfitAmount = minimumProfitText.adminDouble
            product.stockQuantity = Int(stockText)
            product.imageURLs = imageURLsText.components(separatedBy: .newlines).map(\.trimmedAdmin).filter { !$0.isEmpty }
            if let category = categories.first(where: { $0.id == product.categoryId }) {
                product.category = category.name
            }
            do { try await onSave(product); dismiss() }
            catch { errorMessage = error.localizedDescription; isSaving = false }
        }
    }
}

private extension String {
    var trimmedAdmin: String { trimmingCharacters(in: .whitespacesAndNewlines) }
    var adminSlug: String {
        folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
            .lowercased()
            .replacingOccurrences(of: "[^a-z0-9]+", with: "-", options: .regularExpression)
            .trimmingCharacters(in: CharacterSet(charactersIn: "-"))
    }
    var adminDouble: Double? { Double(replacingOccurrences(of: ",", with: ".").trimmedAdmin) }
}

private extension Double {
    var adminDecimal: String { String(format: "%.2f", self) }
}
