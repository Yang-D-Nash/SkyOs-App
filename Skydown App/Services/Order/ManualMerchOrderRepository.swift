import Foundation
import FirebaseFirestore

@MainActor
protocol ManualMerchOrderListing {
    func fetchPage(after cursor: ManualMerchOrderCursor?) async throws -> ManualMerchOrderPage
}

@MainActor
final class FirebaseManualMerchOrderRepository: ManualMerchOrderListing {
    private let firestore: Firestore
    init(firestore: Firestore = .firestore()) { self.firestore = firestore }

    func fetchPage(after cursor: ManualMerchOrderCursor?) async throws -> ManualMerchOrderPage {
        var query: Query = firestore.collection("orders")
            .order(by: "timestamp", descending: true)
            .order(by: FieldPath.documentID(), descending: true).limit(to: 50)
        if let cursor {
            query = query.start(after: [Timestamp(seconds: cursor.seconds, nanoseconds: cursor.nanoseconds), cursor.documentID])
        }
        let snapshot = try await query.getDocuments(source: .server)
        let entries = snapshot.documents.map { document in
            let data = document.data()
            let items = (data["items"] as? [[String: Any]] ?? []).map { item in
                let quantity = (item["quantity"] as? NSNumber)?.intValue ?? 0
                return "\(quantity) × \(item["name"] as? String ?? "Unbekanntes Piece") · \(item["size"] as? String ?? "–") · \(item["color"] as? String ?? "–") · SKU: \(item["sku"] as? String ?? "fehlt")"
            }
            let address = data["shippingAddressData"] as? [String: Any] ?? [:]
            let addressParts: [Any?] = [address["address1"], address["address2"],
                [address["zip"] as? String ?? "", address["city"] as? String ?? ""].filter { !$0.isEmpty }.joined(separator: " "),
                address["countryName"] ?? address["countryCode"]]
            let structured = addressParts.compactMap { $0 as? String }
                .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.joined(separator: "\n")
            return ManualMerchOrderEntry(id: document.documentID, customer: data["customerName"] as? String ?? "",
                         address: structured.isEmpty ? (data["shippingAddress"] as? String ?? "") : structured, items: items,
                         payment: data["paymentStatus"] as? String ?? "unknown",
                         provider: data["fulfillmentProvider"] as? String ?? "unknown",
                         fulfillment: data["fulfillmentStatus"] as? String ?? "unknown")
        }
        let nextCursor: ManualMerchOrderCursor?
        if let last = snapshot.documents.last {
            guard let timestamp = last.data()["timestamp"] as? Timestamp else {
                throw NSError(domain: "ManualMerchOrders", code: 422, userInfo: [NSLocalizedDescriptionKey: "Bestelldatum ungültig. Datenqualität vor dem Nachladen prüfen."])
            }
            nextCursor = ManualMerchOrderCursor(seconds: timestamp.seconds, nanoseconds: timestamp.nanoseconds, documentID: last.documentID)
        } else { nextCursor = nil }
        return ManualMerchOrderPage(entries: entries, nextCursor: nextCursor, hasMore: snapshot.documents.count == 50)
    }
}
