import Foundation
import FirebaseFirestore

@MainActor
protocol MerchCatalogReading {
    func events() -> AsyncStream<MerchCatalogEvent>
}

@MainActor
final class FirebaseMerchCatalogReader: MerchCatalogReading {
    private let firestore: Firestore

    init(firestore: Firestore = .firestore()) { self.firestore = firestore }

    private static func readError(_ error: Error) -> String {
        let value = error as NSError
        if value.domain == FirestoreErrorDomain,
           value.code == FirestoreErrorCode.permissionDenied.rawValue {
            return "Firebase verweigert diesen Serverzugriff. Owner-Berechtigung, veröffentlichte Firestore-Regeln und App Check prüfen. Die App-Installation aktualisiert die Serverregeln nicht. Es wurden keine Zugriffsrechte automatisch erweitert."
        }
        return error.localizedDescription
    }

    func events() -> AsyncStream<MerchCatalogEvent> {
        AsyncStream { continuation in
            let products = firestore.collection("merchandise").addSnapshotListener(includeMetadataChanges: true) { snapshot, error in
                Task { @MainActor in
                    if let error { continuation.yield(.failure(.products, Self.readError(error))); return }
                    guard let snapshot else { return }
                    guard !snapshot.metadata.isFromCache, !snapshot.metadata.hasPendingWrites else {
                        continuation.yield(.waitingForServer(.products))
                        return
                    }
                    continuation.yield(.products((snapshot.documents.compactMap { document in
                        guard var product = document.toMerchandiseItem() else { return nil as MerchandiseItem? }
                        product.adminVersion = MerchCatalogVersion.token(document.data())
                        return product
                    }).sorted {
                        if $0.sortOrder != $1.sortOrder { return $0.sortOrder < $1.sortOrder }
                        return $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
                    }))
                }
            }
            let costs = firestore.collection("merchandiseCosts").addSnapshotListener(includeMetadataChanges: true) { snapshot, error in
                Task { @MainActor in
                    if let error { continuation.yield(.failure(.costs, Self.readError(error))); return }
                    guard let snapshot else { return }
                    guard !snapshot.metadata.isFromCache, !snapshot.metadata.hasPendingWrites else {
                        continuation.yield(.waitingForServer(.costs))
                        return
                    }
                    let values = Dictionary(uniqueKeysWithValues: (snapshot.documents).map { document in
                        let data = document.data()
                        return (document.documentID, MerchProductCosts(
                            version: MerchCatalogVersion.token(data),
                            unitCost: (data["unitCost"] as? NSNumber)?.doubleValue,
                            minimumProfitAmount: (data["minimumProfitAmount"] as? NSNumber)?.doubleValue,
                            currency: data["costCurrency"] as? String,
                            variants: (data["variantCosts"] as? [String: NSNumber] ?? [:]).mapValues { $0.doubleValue },
                            pricingPlan: (data["pricingPlan"] as? [String: Any]).flatMap {
                                try? Firestore.Decoder().decode(MerchPricingPlan.self, from: $0)
                            }, reference: data["costReference"] as? String))
                    })
                    continuation.yield(.costs(values))
                }
            }
            let categories = firestore.collection("merchCategories").addSnapshotListener(includeMetadataChanges: true) { snapshot, error in
                Task { @MainActor in
                    if let error { continuation.yield(.failure(.categories, Self.readError(error))); return }
                    guard let snapshot else { return }
                    guard !snapshot.metadata.isFromCache, !snapshot.metadata.hasPendingWrites else {
                        continuation.yield(.waitingForServer(.categories))
                        return
                    }
                    continuation.yield(.categories((snapshot.documents.compactMap { document in
                        let data = document.data()
                        guard let name = data["name"] as? String else { return nil }
                        return MerchandiseCategory(
                            adminVersion: MerchCatalogVersion.token(data),
                            id: document.documentID,
                            name: name,
                            slug: data["slug"] as? String ?? "",
                            subtitle: data["subtitle"] as? String ?? "",
                            imageURL: data["imageURL"] as? String ?? "",
                            isVisibleInApp: data["isVisibleInApp"] as? Bool ?? true,
                            sortOrder: (data["sortOrder"] as? NSNumber)?.intValue ?? 0
                        )
                    }).sorted {
                        if $0.sortOrder != $1.sortOrder { return $0.sortOrder < $1.sortOrder }
                        return $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
                    }))
                }
            }
            let financials = firestore.collection("orderFinancials").addSnapshotListener(includeMetadataChanges: true) { snapshot, error in
                Task { @MainActor in
                    if let error { continuation.yield(.failure(.financials, Self.readError(error))); return }
                    guard let snapshot else { return }
                    guard !snapshot.metadata.isFromCache, !snapshot.metadata.hasPendingWrites else {
                        continuation.yield(.waitingForServer(.financials))
                        return
                    }
                    continuation.yield(.financials((snapshot.documents.map { document in
                        let data = document.data()
                        let requiredAmounts = ["grossRevenueAmount", "includedTaxAmount", "productCostAmount", "paymentFeeEstimateAmount", "fulfillmentShippingCostEstimateAmount", "contributionMarginAmount"]
                        let complete = requiredAmounts.allSatisfy { key in
                            (data[key] as? NSNumber)?.doubleValue.isFinite == true
                        } && !(data["currency"] as? String ?? "").isEmpty
                        return MerchOrderFinancialSummary(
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
                    }).sorted { $0.createdAt > $1.createdAt }))
                }
            }
            continuation.onTermination = { _ in
                products.remove()
                costs.remove()
                categories.remove()
                financials.remove()
            }
        }
    }
}
