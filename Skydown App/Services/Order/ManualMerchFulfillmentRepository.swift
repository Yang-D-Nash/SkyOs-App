import Foundation
import FirebaseFirestore
import FirebaseFunctions

@MainActor
protocol ManualMerchFulfillmentRepository {
    func load(orderID: String) async throws -> ManualMerchFulfillment
    func save(orderID: String, fulfillment: ManualMerchFulfillment) async throws -> Int
    func history(orderID: String) async throws -> [ManualMerchFulfillmentHistoryEntry]
    func notificationStatus(orderID: String) async throws -> ManualMerchNotificationStatus?
}

@MainActor
final class FirebaseManualMerchFulfillmentRepository: ManualMerchFulfillmentRepository {
    private let firestore: Firestore
    private let functions: Functions

    init(firestore: Firestore = .firestore(), functions: Functions = .functions(region: "us-central1")) {
        self.firestore = firestore
        self.functions = functions
    }

    func load(orderID: String) async throws -> ManualMerchFulfillment {
        let document = try await firestore.collection("manualMerchFulfillment").document(orderID).getDocument(source: .server)
        let data = document.data() ?? [:]
        return ManualMerchFulfillment(
            revision: (data["revision"] as? NSNumber)?.intValue ?? 0,
            status: data["status"] as? String ?? "preparing",
            supplierReference: data["supplierReference"] as? String ?? "",
            trackingNumber: data["trackingNumber"] as? String ?? "",
            trackingURL: data["trackingURL"] as? String ?? "",
            shippingCarrier: data["shippingCarrier"] as? String ?? "",
            currency: data["currency"] as? String ?? "EUR",
            productionMinor: (data["productionMinor"] as? NSNumber)?.intValue,
            shippingMinor: (data["shippingMinor"] as? NSNumber)?.intValue,
            otherMinor: (data["otherMinor"] as? NSNumber)?.intValue)
    }

    func save(orderID: String, fulfillment: ManualMerchFulfillment) async throws -> Int {
        let payload: [String: Any] = [
            "orderId": orderID, "expectedRevision": fulfillment.revision, "status": fulfillment.status,
            "supplierReference": fulfillment.supplierReference, "trackingNumber": fulfillment.trackingNumber,
            "trackingURL": fulfillment.trackingURL, "currency": fulfillment.currency,
            "shippingCarrier": fulfillment.shippingCarrier,
            "productionMinor": fulfillment.productionMinor.map { $0 as Any } ?? NSNull(),
            "shippingMinor": fulfillment.shippingMinor.map { $0 as Any } ?? NSNull(),
            "otherMinor": fulfillment.otherMinor.map { $0 as Any } ?? NSNull(),
        ]
        let result = try await functions.httpsCallable("saveManualMerchFulfillment").call(payload)
        guard let data = result.data as? [String: Any], data["saved"] as? Bool == true,
              let revision = (data["revision"] as? NSNumber)?.intValue,
              revision == fulfillment.revision + 1 else {
            throw NSError(domain: "ManualMerchFulfillment", code: 1,
                userInfo: [NSLocalizedDescriptionKey: "Antwort unklar. Vor erneutem Speichern neu laden."])
        }
        return revision
    }

    func history(orderID: String) async throws -> [ManualMerchFulfillmentHistoryEntry] {
        let snapshot = try await firestore.collection("manualMerchFulfillment").document(orderID)
            .collection("history").order(by: "revision", descending: true).limit(to: 25).getDocuments(source: .server)
        return snapshot.documents.map { document in
            let data = document.data()
            return ManualMerchFulfillmentHistoryEntry(id: document.documentID,
                revision: (data["revision"] as? NSNumber)?.intValue ?? 0,
                status: data["status"] as? String ?? "unknown",
                actor: data["updatedBy"] as? String ?? "Unbekannt",
                date: (data["updatedAt"] as? Timestamp)?.dateValue(),
                reference: data["supplierReference"] as? String ?? "",
                tracking: data["trackingNumber"] as? String ?? "")
        }
    }

    func notificationStatus(orderID: String) async throws -> ManualMerchNotificationStatus? {
        let document = try await firestore.collection("orderAdminNotifications").document(orderID).getDocument(source: .server)
        guard let data = document.data() else { return nil }
        return ManualMerchNotificationStatus(status: data["status"] as? String ?? "unknown",
            email: data["adminEmailNotificationStatus"] as? String ?? "unknown",
            push: data["adminPushNotificationStatus"] as? String ?? "unknown")
    }
}
