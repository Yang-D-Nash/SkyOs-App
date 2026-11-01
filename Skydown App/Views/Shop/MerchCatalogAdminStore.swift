import Foundation
import Combine
import FirebaseAuth

@MainActor
final class MerchCatalogAdminStore: ObservableObject {
    typealias OrderFinancialSummary = MerchOrderFinancialSummary

    @Published private(set) var products: [MerchandiseItem] = []
    @Published private(set) var categories: [MerchandiseCategory] = []
    @Published private(set) var financials: [OrderFinancialSummary] = []
    @Published private(set) var isLoading = true
    @Published var errorMessage: String?
    @Published private(set) var readErrors: [MerchCatalogSource: String] = [:]
    @Published private(set) var isReordering = false
    @Published private(set) var reorderNotice: String?
    @Published private(set) var isCatalogReady = false
    @Published private(set) var invalidated = false
    @Published private(set) var isImporting = false
    @Published private(set) var importNotice: String?

    private let writer: any MerchCatalogWriting
    private let reader: any MerchCatalogReading
    private let imageImporter: any MerchCollectionImageImporting
    private var observationTask: Task<Void, Never>?
    private var authListener: AuthStateDidChangeListenerHandle?
    private let sessionUID: String?
    private let ownerRevision = OwnerSessionContext.revision
    private var ownerObserver: NSObjectProtocol?
    private var productsReady = false
    private var costsReady = false
    private var categoriesReady = false
    private var productCosts: [String: MerchProductCosts] = [:]
    private var catalogProducts: [MerchandiseItem] = []
    var legacyImportCleanupCount: Int { legacyImportCleanupCandidates.count }
    private var legacyImportCleanupCandidates: [MerchandiseItem] {
        products.filter {
            $0.isLegacyShopifyImport && (!$0.isArchived || $0.isVisibleInApp ||
                $0.available || $0.availableForSale || $0.shopifySyncActive)
        }
    }

    init(reader: (any MerchCatalogReading)? = nil, writer: (any MerchCatalogWriting)? = nil,
         imageImporter: (any MerchCollectionImageImporting)? = nil) {
        self.reader = reader ?? FirebaseMerchCatalogReader()
        self.writer = writer ?? FirebaseMerchCatalogWriter()
        self.imageImporter = imageImporter ?? FirebaseMerchCollectionImageImporter()
        sessionUID = Auth.auth().currentUser?.uid
        ownerObserver = OwnerSessionContext.observe { [weak self] in self?.invalidateSession() }
        authListener = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            let uid = user?.uid
            Task { @MainActor [weak self] in
                guard let self, uid != self.sessionUID else { return }
                self.invalidateSession()
            }
        }
        if sessionUID != nil { observe() } else { invalidateSession() }
    }

    private func requireSession() throws {
        guard !invalidated, ownerRevision == OwnerSessionContext.revision,
              let sessionUID, Auth.auth().currentUser?.uid == sessionUID else {
            invalidateSession()
            throw NSError(domain: "MerchCatalog", code: 401,
                userInfo: [NSLocalizedDescriptionKey: "Konto geändert. Shopverwaltung schließen und neu öffnen."])
        }
    }

    private func ownerWrite<T>(_ action: () async throws -> T) async throws -> T {
        try requireSession()
        do {
            let result = try await action()
            try requireSession()
            return result
        } catch {
            if !invalidated, ownerRevision == OwnerSessionContext.revision,
               MerchOwnerAccessFailure.isDenied(error) { OwnerSessionContext.invalidate() }
            throw error
        }
    }

    func importReviewedCollectionDrafts() async {
        guard !isImporting, !isReordering else { return }
        errorMessage = nil
        do {
            try requireSession()
            try requireCatalogData()
            // Avoid duplicating manually created equivalents with different IDs.
            let conflicts = products.contains { product in
                !product.isLegacyShopifyImport && MerchCollectionSeed.pieces.contains { piece in
                    product.id != piece.id && (product.sku?.uppercased() == piece.sku ||
                        product.name.localizedStandardCompare(piece.title) == .orderedSame)
                }
            }
            guard !conflicts else {
                throw NSError(domain: "MerchImport", code: 409, userInfo: [NSLocalizedDescriptionKey: "Ein gleichnamiges Piece oder eine Import-SKU existiert bereits unter anderer ID. Bitte zuerst zuordnen; nichts wurde importiert."])
            }
            isImporting = true
            importNotice = nil
            defer { isImporting = false }
            let missing = MerchCollectionSeed.pieces.filter { piece in
                !products.contains(where: { $0.id == piece.id })
            }
            let legacyProducts = legacyImportCleanupCandidates
            let images = try await imageImporter.uploadPreviews(for: missing)
            try requireSession()
            let result = try await ownerWrite { try await writer.importReviewedCollectionDrafts(imagesByID: images, legacyProducts: legacyProducts) }
            try requireSession()
            importNotice = "\(result.createdCount) neue Entwürfe gespeichert, \(result.archivedCount) alte Shopify-Testimporte archiviert und deaktiviert. Bestehende neue Pieces bleiben unverändert. Bestand und Kalkulation bleiben zu prüfen."
        } catch { if !invalidated { errorMessage = error.localizedDescription } }
    }

    private func invalidateSession() {
        invalidated = true
        observationTask?.cancel()
        observationTask = nil
        products = []; catalogProducts = []; productCosts = [:]
        categories = []; financials = []
        readErrors = [:]
        productsReady = false; costsReady = false; categoriesReady = false
        isCatalogReady = false
        isLoading = false
        isReordering = false; isImporting = false
        reorderNotice = nil
        importNotice = nil
        errorMessage = "Konto oder Serverberechtigung geändert. Shopverwaltung neu öffnen und Zugriff prüfen. Eine laufende Speicherung kann bereits übernommen sein; vor Wiederholung Serverstand prüfen."
    }

    func reorder(collection: String, orderedIDs: [String], expectedPositions: [String: Int]) async {
        do { try requireSession() } catch { errorMessage = error.localizedDescription; return }
        guard !isReordering else { return }
        guard ["merchandise", "merchCategories"].contains(collection),
              !orderedIDs.isEmpty, orderedIDs.count <= 400,
              Set(orderedIDs).count == orderedIDs.count,
              Set(orderedIDs) == Set(expectedPositions.keys) else {
            errorMessage = "Die Reihenfolge kann hier nicht gespeichert werden. Bitte höchstens 400 vollständige Einträge ohne Filter sortieren."
            return
        }
        isReordering = true
        reorderNotice = nil
        defer { isReordering = false }
        do {
            try await ownerWrite { try await writer.reorder(collection: collection, orderedIDs: orderedIDs, expectedPositions: expectedPositions) }
            try requireSession()
            reorderNotice = "Reihenfolge gespeichert. Featured-Pieces bleiben im Kundenshop bevorzugt."
        } catch { if !invalidated { errorMessage = error.localizedDescription } }
    }

    func save(category: MerchandiseCategory) async throws {
        try requireSession()
        guard !category.name.trimmedAdmin.isEmpty, (0...10_000).contains(category.sortOrder) else {
            throw NSError(domain: "MerchCatalog", code: 400, userInfo: [NSLocalizedDescriptionKey: "Bitte Kategoriename und Position zwischen 0 und 10000 angeben."])
        }
        try await ownerWrite { try await writer.save(category: category) }
        try requireSession()
    }

    func delete(category: MerchandiseCategory) async throws {
        try requireSession()
        try requireCatalogData()
        guard !products.contains(where: { $0.categoryId == category.id }) else {
            throw NSError(
                domain: "MerchCatalogAdmin",
                code: 409,
                userInfo: [NSLocalizedDescriptionKey: "Die Kategorie wird noch von Pieces verwendet. Bitte diese zuerst umsortieren."]
            )
        }
        try await ownerWrite { try await writer.deleteCategory(category: category) }
        try requireSession()
    }

    func save(product: MerchandiseItem, original: MerchandiseItem) async throws {
        try requireSession()
        try requireCatalogData()
        guard product.pricingPlan?.isSafeToStore != false else {
            throw NSError(domain: "MerchCatalog", code: 400, userInfo: [NSLocalizedDescriptionKey: "Die private Preisplanung ist ungültig oder zu groß."])
        }
        guard product.sizeGuide?.isValid != false else {
            throw NSError(domain: "MerchCatalog", code: 400, userInfo: [NSLocalizedDescriptionKey: "Die Größentabelle ist unvollständig oder enthält ungültige Zentimeterwerte."])
        }
        guard !product.isArchived || (!product.isVisibleInApp && !product.availableForSale) else {
            throw NSError(domain: "MerchCatalog", code: 400, userInfo: [NSLocalizedDescriptionKey: "Archivierte Pieces zuerst als Entwurf wiederherstellen."])
        }
        if product.isVisibleInApp && !product.categoryId.isEmpty {
            guard let category = categories.first(where: { $0.id == product.categoryId }), category.isVisibleInApp else {
                throw NSError(domain: "MerchCatalog", code: 400, userInfo: [NSLocalizedDescriptionKey: "Die Kategorie fehlt oder ist ausgeblendet. Bitte zuerst die Kategorie sichtbar machen oder das Piece ausgeblendet speichern."])
            }
        }
        if product.isVisibleInApp && product.availableForSale && !product.isLegacyShopifyImport,
           let issue = product.adminPublicationIssues.first {
            throw NSError(domain: "MerchCatalog", code: 400, userInfo: [NSLocalizedDescriptionKey: issue])
        }
        if product.isVisibleInApp && product.availableForSale && !product.isLegacyShopifyImport {
            guard product.fulfillmentProvider == "manual", product.price > 0,
                  product.unitCost.map({ $0.isFinite && $0 >= 0 }) == true,
                  !product.imageURLs.isEmpty || !product.customImageOverride.trimmedAdmin.isEmpty else {
                throw NSError(domain: "MerchCatalog", code: 400, userInfo: [NSLocalizedDescriptionKey: "Zum Veröffentlichen werden ein Bild, ein positiver Preis, Stückkosten und eine manuell gesicherte Abwicklung benötigt. POD ist noch nicht freigegeben. Ausgeblendet kannst du das Piece als Entwurf speichern."])
            }
        }
        let amounts = [product.price] + [product.unitCost, product.minimumProfitAmount].compactMap { $0 }
            + product.variants.flatMap { [$0.price] + [$0.unitCost].compactMap { $0 } }
        guard product.variants.allSatisfy({ variant in
            let images = (variant.imageURLs ?? []).filter { !$0.trimmedAdmin.isEmpty }
            return images.count <= 8 && images.allSatisfy { value in
                guard let url = URL(string: value.trimmedAdmin) else { return false }
                return url.scheme?.lowercased() == "https" && url.host != nil
                    && url.user == nil && url.password == nil
            }
        }) else {
            throw NSError(domain: "MerchCatalog", code: 400, userInfo: [NSLocalizedDescriptionKey: "Pro Variante sind höchstens acht gültige HTTPS-Bildadressen ohne Zugangsdaten erlaubt."])
        }
        let variantSKUs = product.variants.compactMap { $0.sku?.trimmedAdmin.uppercased() }.filter { !$0.isEmpty }
        guard Set(variantSKUs).count == variantSKUs.count else {
            throw NSError(domain: "MerchCatalog", code: 400, userInfo: [NSLocalizedDescriptionKey: "Varianten dürfen innerhalb eines Pieces keine doppelte SKU haben."])
        }
        guard product.variants.allSatisfy({ variant in
            !variant.availableForSale || (!variant.title.trimmedAdmin.isEmpty && !(variant.sku?.trimmedAdmin ?? "").isEmpty && variant.price > 0)
        }) else {
            throw NSError(domain: "MerchCatalog", code: 400, userInfo: [NSLocalizedDescriptionKey: "Verkäufliche Varianten brauchen einen Titel, eine eigene SKU und einen positiven Bruttopreis."])
        }
        guard !product.trackInventory || (product.variants.isEmpty
            ? product.stockQuantity != nil
            : product.variants.allSatisfy { $0.stockQuantity != nil }) else {
            throw NSError(domain: "MerchCatalog", code: 400, userInfo: [NSLocalizedDescriptionKey: "Bei Bestandsüberwachung bitte alle benötigten Bestände ausdrücklich angeben."])
        }
        guard !product.name.trimmedAdmin.isEmpty,
              amounts.allSatisfy({ $0.isFinite && $0 >= 0 }),
              Set(product.variants.map(\.id)).count == product.variants.count,
              product.variants.allSatisfy({ !$0.id.isEmpty && ($0.stockQuantity ?? 0) >= 0 }),
              (product.stockQuantity ?? 0) >= 0 else {
            throw NSError(domain: "MerchCatalog", code: 400, userInfo: [
                NSLocalizedDescriptionKey: "Bitte Name, eindeutige Varianten und nichtnegative Preise, Kosten und Bestaende pruefen."
            ])
        }
        try await ownerWrite { try await writer.save(product: product, original: original) }
        try requireSession()
    }

    func archive(product: MerchandiseItem, restore: Bool = false) async throws {
        try requireSession()
        try await ownerWrite { try await writer.archive(product: product, restore: restore) }
        try requireSession()
    }

    private func requireCatalogData() throws {
        guard isCatalogReady else {
            throw NSError(domain: "MerchCatalog", code: 409,
                userInfo: [NSLocalizedDescriptionKey: "Katalog, Kategorien und private Kosten sind noch nicht vollständig vom Server geladen. Bitte Verbindung prüfen und Shopverwaltung gegebenenfalls neu öffnen."])
        }
    }

    func reloadCatalog() {
        guard !invalidated, !isReordering else { return }
        do { try requireSession() } catch { return }
        observationTask?.cancel()
        productsReady = false; costsReady = false; categoriesReady = false
        isCatalogReady = false
        readErrors = [:]
        observe()
    }

    private func observe() {
        let events = reader.events()
        observationTask = Task { @MainActor [weak self] in
            for await event in events {
                guard !Task.isCancelled, let self else { return }
                guard !self.invalidated, self.ownerRevision == OwnerSessionContext.revision,
                      Auth.auth().currentUser?.uid == self.sessionUID else {
                    self.invalidateSession()
                    return
                }
                switch event {
                case .accessRevoked:
                    OwnerSessionContext.invalidate()
                    return
                case .products(let values):
                    self.readErrors[.products] = nil
                    self.productsReady = true
                    self.catalogProducts = values
                    self.isLoading = false
                    self.applyCosts()
                case .costs(let values):
                    self.readErrors[.costs] = nil
                    self.costsReady = true
                    self.productCosts = values
                    self.applyCosts()
                case .categories(let values): self.readErrors[.categories] = nil; self.categoriesReady = true; self.categories = values
                case .financials(let values): self.readErrors[.financials] = nil; self.financials = values
                case .waitingForServer(let source):
                    switch source {
                    case .products: self.productsReady = false
                    case .costs: self.costsReady = false
                    case .categories: self.categoriesReady = false
                    case .financials: self.financials = []
                    }
                case .failure(let source, let message):
                    self.readErrors[source] = message
                    self.isLoading = false
                    switch source {
                    case .products: self.productsReady = false; self.catalogProducts = []; self.products = []; self.isLoading = false
                    case .costs: self.costsReady = false; self.productCosts = [:]; self.applyCosts()
                    case .categories: self.categoriesReady = false; self.categories = []
                    case .financials: self.financials = []
                    }
                }
                self.isCatalogReady = self.productsReady && self.costsReady && self.categoriesReady
            }
        }
    }

    private func applyCosts() {
        products = catalogProducts.map { original in
            var product = original
            // Never fall back to obsolete public cost fields while private costs are unknown.
            product.unitCost = nil
            product.minimumProfitAmount = nil
            product.adminCostVersion = nil
            product.pricingPlan = nil
            product.costReference = nil
            for index in product.variants.indices { product.variants[index].unitCost = nil }
            guard let id = product.id, let costs = productCosts[id] else { return product }
            product.unitCost = costs.unitCost
            product.pricingPlan = costs.pricingPlan
            product.costReference = costs.reference
            product.adminCostVersion = costs.version
            product.minimumProfitAmount = costs.minimumProfitAmount
            product.costCurrency = costs.currency ?? product.currency
            for index in product.variants.indices {
                product.variants[index].unitCost = costs.variants[product.variants[index].id]
            }
            return product
        }
    }

    deinit {
        observationTask?.cancel()
        if let authListener { Auth.auth().removeStateDidChangeListener(authListener) }
        if let ownerObserver { NotificationCenter.default.removeObserver(ownerObserver) }
    }
}
