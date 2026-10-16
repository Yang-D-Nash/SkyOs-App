import Foundation
import FirebaseFirestore

struct MerchStoreStatus: Equatable {
    let isOpen: Bool

    static let `default` = MerchStoreStatus(isOpen: false)
}

protocol MerchStoreStatusServicing {
    func observeStatus(_ onChange: @escaping @MainActor (Result<MerchStoreStatus, Error>) -> Void) -> () -> Void
    func updateStoreOpen(_ isOpen: Bool) async throws
    func confirmLaunchCostReview() async throws
}

extension MerchStoreStatusServicing {
    func confirmLaunchCostReview() async throws {
        throw NSError(domain: "MerchStore", code: 501, userInfo: [NSLocalizedDescriptionKey: "Kostenfreigabe wird von diesem Dienst nicht unterstützt."])
    }
}

final class FirestoreMerchStoreStatusService: MerchStoreStatusServicing {
    private let firestore: Firestore
    private let collectionName = "appConfig"
    private let documentName = "merchandiseStore"

    init(firestore: Firestore = Firestore.firestore()) {
        self.firestore = firestore
    }

    func observeStatus(_ onChange: @escaping @MainActor (Result<MerchStoreStatus, Error>) -> Void) -> () -> Void {
        let listener = firestore.collection(collectionName).document(documentName).addSnapshotListener { snapshot, error in
            Task { @MainActor in
                if let error {
                    onChange(.failure(error))
                    return
                }

                let isOpen = snapshot?.data()?["isOpen"] as? Bool ?? false
                onChange(.success(MerchStoreStatus(isOpen: isOpen)))
            }
        }

        return {
            listener.remove()
        }
    }

    func updateStoreOpen(_ isOpen: Bool) async throws {
        let store = firestore.collection(collectionName).document(documentName)
        if !isOpen {
            try await store.setData(["isOpen": false, "updatedAt": FieldValue.serverTimestamp()], merge: true)
            return
        }
        let commerce = firestore.collection(collectionName).document("commerceSettings")
        let payments = firestore.collection(collectionName).document("paymentMethods")
        _ = try await firestore.runTransaction { transaction, errorPointer in
            do {
                let config = try transaction.getDocument(store).data() ?? [:]
                let costs = try transaction.getDocument(commerce).data() ?? [:]
                let payment = try transaction.getDocument(payments).data() ?? [:]
                guard config["launchCostsReviewed"] as? Bool == true else {
                    throw Self.openError("Deine Owner-Freigabe fehlt noch. Bestätige unter ‚Freigabe vor dem Öffnen‘ Kalkulation, manuelle Abwicklung und den geprüften Kaufablauf.")
                }
                guard let scope = config["launchScope"] as? String,
                      ["de-stripe-15-v1", "de-stripe-16-v1"].contains(scope) else {
                    throw Self.openError("Die serverseitige Startkonfiguration fehlt oder ist unbekannt.")
                }
                let stripe = payment["stripe"] as? [String: Any] ?? [:]
                guard stripe["enabled"] as? Bool == true, stripe["connected"] as? Bool == true else {
                    throw Self.openError("Stripe ist noch nicht als verbunden und aktiviert hinterlegt.")
                }
                let protection = costs["profitProtection"] as? [String: Any] ?? [:]
                let keys = ["paymentFeePercent", "paymentFeeFixed", "minimumOrderProfit",
                            "domesticFulfillmentShippingCost", "domesticFulfillmentAdditionalShippingCost"]
                guard protection["enabled"] as? Bool == true, protection["requireCostData"] as? Bool == true,
                      keys.allSatisfy({ key in
                          guard let number = protection[key] as? NSNumber else { return false }
                          return number.doubleValue.isFinite && number.doubleValue >= 0
                      }), ((protection["paymentFeePercent"] as? NSNumber)?.doubleValue ?? 101) < 100 else {
                    throw Self.openError("Payment-/POD-Versandansätze oder aktivierter Margenschutz fehlen.")
                }
                transaction.updateData(["isOpen": true, "updatedAt": FieldValue.serverTimestamp()], forDocument: store)
                return nil
            } catch { errorPointer?.pointee = error as NSError; return nil }
        }
    }

    func confirmLaunchCostReview() async throws {
        try await firestore.collection(collectionName).document(documentName).updateData([
            "launchCostsReviewed": true,
            "manualFulfillmentAfterPayment": true,
            "deliveryMaxWeeksAfterPayment": 6,
            "launchCostsReviewedAt": FieldValue.serverTimestamp()
        ])
    }

    private static func openError(_ message: String) -> NSError {
        NSError(domain: "MerchStore", code: 409, userInfo: [NSLocalizedDescriptionKey: message])
    }
}
