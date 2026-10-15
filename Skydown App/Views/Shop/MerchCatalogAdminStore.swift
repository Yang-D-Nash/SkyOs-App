import Foundation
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
    @Published private(set) var isReordering = false
    @Published private(set) var reorderNotice: String?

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

    func reorder(collection: String, orderedIDs: [String], expectedPositions: [String: Int]) async {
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
        let references = orderedIDs.map { firestore.collection(collection).document($0) }
        do {
            _ = try await firestore.runTransaction { transaction, errorPointer in
                do {
                    // All reads precede writes. A changed position aborts rather than overwriting another edit.
                    for reference in references {
                        let snapshot = try transaction.getDocument(reference)
                        guard let data = snapshot.data(),
                              ((data["sortOrder"] as? NSNumber)?.intValue ?? 0) == expectedPositions[reference.documentID] else {
                            throw NSError(domain: "MerchCatalog", code: 409, userInfo: [NSLocalizedDescriptionKey: "Die Reihenfolge wurde inzwischen geändert oder ein Eintrag entfernt. Bitte die Liste aktualisieren und erneut sortieren."])
                        }
                    }
                    for (index, reference) in references.enumerated() {
                        transaction.updateData(["sortOrder": (index + 1) * 10, "updatedAt": FieldValue.serverTimestamp()], forDocument: reference)
                    }
                    return nil
                } catch {
                    errorPointer?.pointee = error as NSError
                    return nil
                }
            }
            reorderNotice = "Reihenfolge gespeichert. Featured-Pieces bleiben im Kundenshop bevorzugt."
        } catch { errorMessage = error.localizedDescription }
    }

    func save(category: MerchandiseCategory) async throws {
        guard !category.name.trimmedAdmin.isEmpty, (0...10_000).contains(category.sortOrder) else {
            throw NSError(domain: "MerchCatalog", code: 400, userInfo: [NSLocalizedDescriptionKey: "Bitte Kategoriename und Position zwischen 0 und 10000 angeben."])
        }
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
            "isArchived": product.isArchived,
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
        payload["stockQuantity"] = product.stockQuantity.map { $0 as Any } ?? FieldValue.delete()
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
                    guard (current["isArchived"] as? Bool ?? false) == original.isArchived else {
                        throw NSError(domain: "MerchCatalog", code: 409, userInfo: [NSLocalizedDescriptionKey: "Der Archivstatus wurde inzwischen geändert. Bitte Editor schließen und Piece neu öffnen."])
                    }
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

    func archive(product: MerchandiseItem, restore: Bool = false) async throws {
        guard let id = product.id, !id.isEmpty else { return }
        try await firestore.collection("merchandise").document(id).updateData([
            "isArchived": !restore, "isVisibleInApp": false, "availableForSale": false,
            "updatedAt": FieldValue.serverTimestamp(),
        ])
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
                    let requiredAmounts = ["grossRevenueAmount", "includedTaxAmount", "productCostAmount", "paymentFeeEstimateAmount", "fulfillmentShippingCostEstimateAmount", "contributionMarginAmount"]
                    let complete = requiredAmounts.allSatisfy { key in
                        (data[key] as? NSNumber)?.doubleValue.isFinite == true
                    } && !(data["currency"] as? String ?? "").isEmpty
                    return OrderFinancialSummary(
                        id: document.documentID,
                        grossRevenue: (data["grossRevenueAmount"] as? NSNumber)?.doubleValue ?? 0,
                        includedTax: (data["includedTaxAmount"] as? NSNumber)?.doubleValue ?? 0,
                        productCost: (data["productCostAmount"] as? NSNumber)?.doubleValue ?? 0,
                        paymentFee: (data["paymentFeeEstimateAmount"] as? NSNumber)?.doubleValue ?? 0,
                        fulfillmentShippingCost: (data["fulfillmentShippingCostEstimateAmount"] as? NSNumber)?.doubleValue ?? 0,
                        contributionMargin: (data["contributionMarginAmount"] as? NSNumber)?.doubleValue ?? 0,
                        currency: data["currency"] as? String ?? "EUR",
                        status: complete ? (data["calculationStatus"] as? String ?? "unknown") : "cost_data_missing",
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
