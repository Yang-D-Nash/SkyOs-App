import Foundation
import FirebaseFunctions

enum AppRequestKind: String {
    case productionConsultation = "production_consultation"
    case support = "support"
}

struct AppRequestReceipt: Equatable {
    let requestID: String
    let notificationStatus: String
}

struct AppSupportRequest: Equatable {
    var name: String
    var email: String
    var topic: String
    var message: String
    var accountContext: [String: String] = [:]

    var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var trimmedEmail: String {
        email.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var trimmedTopic: String {
        topic.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var trimmedMessage: String {
        message.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var isEmailValid: Bool {
        let parts = trimmedEmail.split(separator: "@")
        guard parts.count == 2,
              let domain = parts.last,
              domain.contains(".") else {
            return false
        }
        return trimmedEmail.count >= 6
    }

    var canSubmit: Bool {
        isEmailValid && !trimmedMessage.isEmpty
    }
}

protocol AppRequestSubmissionServicing {
    func submitProductionConsultation(_ request: ProductionConsultationRequest) async throws -> AppRequestReceipt
    func submitSupportRequest(_ request: AppSupportRequest) async throws -> AppRequestReceipt
}

final class FirebaseAppRequestSubmissionService: AppRequestSubmissionServicing {
    private let functions: Functions

    init(functions: Functions = Functions.functions(region: "us-central1")) {
        self.functions = functions
    }

    func submitProductionConsultation(_ request: ProductionConsultationRequest) async throws -> AppRequestReceipt {
        let result = try await functions.invokeCallable(
            "submitAppRequest",
            payload: Self.productionConsultationPayload(for: request)
        )
        return try Self.receipt(from: result)
    }

    func submitSupportRequest(_ request: AppSupportRequest) async throws -> AppRequestReceipt {
        let result = try await functions.invokeCallable(
            "submitAppRequest",
            payload: Self.supportPayload(for: request)
        )
        return try Self.receipt(from: result)
    }

    func submitProductionPackage(id: String, version: String, requestID: UUID, fields: [String: String]) async throws -> AppRequestReceipt {
        let payload: [String: Any] = [
            "kind": "production_package_inquiry", "source": "ios_production_package",
            "packageId": id, "catalogVersion": version,
            "clientRequestId": requestID.uuidString, "fields": fields
        ]
        let result: HTTPSCallableResult
        if StoreVerifiedProductionSubmission.required {
            result = try await StoreVerifiedProductionSubmission(functions: functions).submit(payload)
        } else {
            result = try await functions.invokeCallable("submitAppRequest", payload: payload)
        }
        return try Self.receipt(from: result)
    }

    static func productionConsultationPayload(for request: ProductionConsultationRequest) -> [String: Any] {
        [
            "kind": AppRequestKind.productionConsultation.rawValue,
            "source": "ios_production_calculator",
            "contact": [
                "name": request.contact.trimmedName,
                "email": request.contact.trimmedEmail,
                "company": request.contact.trimmedCompany,
                "phone": request.contact.trimmedPhone,
                "message": request.contact.trimmedMessage,
                "acceptsContact": request.contact.acceptsContact
            ],
            "quote": [
                "clientSegmentId": request.quote.clientSegment.id,
                "clientSegmentTitle": request.quote.clientSegment.title,
                "projectTypeId": request.quote.projectType.id,
                "projectTypeTitle": request.quote.projectType.title,
                "basePrice": request.quote.projectType.basePrice,
                "shootDays": request.quote.shootDays,
                "dayRate": request.quote.dayRate,
                "extras": request.quote.selectedExtras.map { extra in
                    [
                        "id": extra.id,
                        "title": extra.title,
                        "price": extra.price
                    ]
                },
                "totalPrice": request.quote.totalPrice,
                "breakdown": request.quote.breakdown.map { line in
                    [
                        "id": line.id,
                        "title": line.title,
                        "detail": line.detail,
                        "amount": line.amount
                    ]
                }
            ]
        ]
    }

    static func supportPayload(for request: AppSupportRequest) -> [String: Any] {
        [
            "kind": AppRequestKind.support.rawValue,
            "source": "ios_settings_support",
            "contact": [
                "name": request.trimmedName,
                "email": request.trimmedEmail
            ],
            "support": [
                "topic": request.trimmedTopic,
                "message": request.trimmedMessage,
                "accountContext": request.accountContext
            ]
        ]
    }

    private static func receipt(from result: HTTPSCallableResult) throws -> AppRequestReceipt {
        if let data = result.data as? [String: Any],
           let requestID = data["requestId"] as? String,
           !requestID.isEmpty {
            return AppRequestReceipt(
                requestID: requestID,
                notificationStatus: data["notificationStatus"] as? String ?? "unknown"
            )
        }

        throw NSError(
            domain: "AppRequestSubmissionService",
            code: 500,
            userInfo: [NSLocalizedDescriptionKey: "Die Anfrage wurde gesendet, aber der Server hat keine Referenz-ID zurückgegeben."]
        )
    }
}
