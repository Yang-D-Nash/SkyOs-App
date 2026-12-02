import Foundation
import FirebaseFirestore

extension FirebaseMerchCatalogWriter {
    func save(product: MerchandiseItem, original: MerchandiseItem) async throws {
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
                "imageURLs": (variant.imageURLs ?? []).map(\.trimmedAdmin).filter { !$0.isEmpty },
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
        if let guide = product.sizeGuide {
            payload["sizeGuide"] = try Firestore.Encoder().encode(guide)
        } else {
            payload["sizeGuide"] = FieldValue.delete()
        }
        payload["minimumProfitAmount"] = FieldValue.delete()
        payload["costCurrency"] = FieldValue.delete()
        payload["variants"] = variants.map { variant in
            variant.filter { $0.key != "unitCost" }
        }
        payload["stockQuantity"] = product.stockQuantity.map { $0 as Any } ?? FieldValue.delete()
        if product.id == nil { payload["createdAt"] = FieldValue.serverTimestamp() }
        var costPayload: [String: Any] = [
            "unitCost": product.unitCost.map { $0 as Any } ?? FieldValue.delete(),
            "minimumProfitAmount": product.minimumProfitAmount.map { $0 as Any } ?? FieldValue.delete(),
            "costCurrency": product.costCurrency.uppercased(),
            "variantCosts": Dictionary(uniqueKeysWithValues: product.variants.compactMap { variant in
                variant.unitCost.map { (variant.id, $0) }
            }),
            "updatedAt": FieldValue.serverTimestamp(),
        ]
        if let plan = product.pricingPlan {
            costPayload["pricingPlan"] = try Firestore.Encoder().encode(plan)
        } else {
            costPayload["pricingPlan"] = FieldValue.delete()
        }
        let costsReference = firestore.collection("merchandiseCosts").document(reference.documentID)
        let expectedStock = original.stockQuantity
        let expectedVariants = Dictionary(uniqueKeysWithValues: original.variants.map {
            ($0.id, $0.stockQuantity.map { $0 as Any } ?? NSNull())
        }) as NSDictionary
        let savedPayload = payload
        let savedCostPayload = costPayload
        let categoryReference = !product.categoryId.isEmpty
            ? firestore.collection("merchCategories").document(product.categoryId) : nil
        _ = try await firestore.runTransaction { transaction, errorPointer in
            do {
                let snapshot = try transaction.getDocument(reference)
                let currentCosts = try transaction.getDocument(costsReference)
                if let categoryReference {
                    let category = try transaction.getDocument(categoryReference)
                    guard let data = category.data(), !product.isVisibleInApp || (data["isVisibleInApp"] as? Bool ?? true) else {
                        throw NSError(domain: "MerchCatalog", code: 409, userInfo: [NSLocalizedDescriptionKey: "Die Kategorie fehlt inzwischen oder ist ausgeblendet. Bitte neu laden und das Piece als Entwurf speichern."])
                    }
                }
                if original.id != nil {
                    try MerchCatalogVersion.requireUnchanged(snapshot.data(), expected: original.adminVersion)
                    if let expected = original.adminCostVersion {
                        try MerchCatalogVersion.requireUnchanged(currentCosts.data(), expected: expected)
                    } else if currentCosts.exists {
                        throw NSError(domain: "MerchCatalog", code: 409, userInfo: [NSLocalizedDescriptionKey: "Die privaten Kosten wurden inzwischen angelegt oder konnten nicht verifiziert werden. Bitte Piece neu öffnen."])
                    }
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
                } else if snapshot.exists || currentCosts.exists {
                    throw NSError(domain: "MerchCatalog", code: 409, userInfo: [NSLocalizedDescriptionKey: "Diese Produkt-ID wird bereits verwendet. Bitte Katalog neu laden."])
                }
                transaction.setData(savedPayload, forDocument: reference, merge: true)
                transaction.setData(savedCostPayload, forDocument: costsReference, merge: true)
                return nil
            } catch {
                errorPointer?.pointee = error as NSError
                return nil
            }
        }
    }
}
