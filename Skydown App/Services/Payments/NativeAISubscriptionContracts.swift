import Foundation
import FirebaseFunctions

private extension String {
    var trimmedNonEmpty: String? { let value = trimmingCharacters(in: .whitespacesAndNewlines); return value.isEmpty ? nil : value }
}

struct NativeAISubscriptionProduct: Identifiable, Equatable {
    let plan: UserQuotaPlan
    let productID: String
    let displayName: String
    let displayPrice: String
    let description: String
    var period: MembershipBillingPeriod = .monthly

    var id: String { plan.rawValue + ":" + period.rawValue }
}

enum NativeAISubscriptionPurchaseOutcome: Equatable {
    case success(plan: UserQuotaPlan)
    case received(status: String, plan: UserQuotaPlan?)
    case pending
    case cancelled
}

struct AISubscriptionSyncResult: Equatable {
    let status: String
    let plan: UserQuotaPlan?
    let provider: String?
    let currentPeriodEndEpochSeconds: Int?
}

protocol AISubscriptionSyncServicing {
    func syncIOSSubscription(signedTransactions: [String]) async throws -> AISubscriptionSyncResult
}

enum AISubscriptionSyncError: LocalizedError {
    case invalidResponse
    case missingSignedTransaction
    case missingCurrentUser
    case missingWindowScene
    case productNotConfigured
    case operationBusy
    case accountReview
    case managedAccount

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Das KI-Abo konnte serverseitig nicht bestaetigt werden."
        case .missingSignedTransaction:
            return "StoreKit hat keine signierte Transaktion geliefert."
        case .missingCurrentUser:
            return "Bitte melde dich an, bevor du ein KI-Abo startest."
        case .missingWindowScene:
            return "Die Abo-Verwaltung konnte gerade nicht geoeffnet werden."
        case .productNotConfigured:
            return "Der gewaehlte KI-Plan ist in StoreKit noch nicht fertig konfiguriert."
        case .operationBusy:
            return "Ein Storevorgang läuft bereits. Bitte Status vor Wiederholung prüfen."
        case .accountReview:
            return "Ein Storekauf kann diesem App-Konto nicht sicher zugeordnet werden. Ursprüngliches Konto oder Support prüfen; nicht erneut kaufen. Dein bisheriger Status wird dadurch nicht auf leer gesetzt."
        case .managedAccount:
            return "Kontostatus zuerst prüfen. Owner- und Teamkontingente werden zentral verwaltet; dafür keinen zusätzlichen Kauf starten."
        }
    }
}

struct FirebaseAISubscriptionSyncService: AISubscriptionSyncServicing {
    private let functions: Functions

    init(functions: Functions = Functions.functions(region: "us-central1")) {
        self.functions = functions
    }

    func syncIOSSubscription(signedTransactions: [String]) async throws -> AISubscriptionSyncResult {
        let result = try await functions.invokeCallable(
            "syncIosAiSubscriptionStatus",
            payload: ["signedTransactions": signedTransactions]
        )

        guard let payload = result.data as? [String: Any],
              let status = (payload["status"] as? String)?.trimmedNonEmpty else {
            throw AISubscriptionSyncError.invalidResponse
        }

        return AISubscriptionSyncResult(
            status: status,
            plan: (payload["plan"] as? String)?.trimmedNonEmpty.flatMap { UserQuotaPlan(rawValue: $0) },
            provider: (payload["provider"] as? String)?.trimmedNonEmpty,
            currentPeriodEndEpochSeconds: (payload["currentPeriodEndEpochSeconds"] as? NSNumber)?.intValue
        )
    }
}
