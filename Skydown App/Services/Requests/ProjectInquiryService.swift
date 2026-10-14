import Foundation
import FirebaseFunctions

enum ProjectInquiryServiceKind: String, Codable, CaseIterable {
    case video, recording, mixing, mastering
    case appDevelopment = "app_development"
    case aiProject = "ai_project"
    case undecided
}

/// Retain this value and its ID for an uncertain submission; never regenerate on retry.
struct ProjectInquiryDraft: Codable, Equatable {
    var clientRequestID = UUID().uuidString.lowercased()
    var service: ProjectInquiryServiceKind = .undecided
    var name = ""
    var email = ""
    var description = ""
    var scope = ""
    var preferredTiming = ""
    var budgetNote = ""
    var acceptsContact = false

    func payload() throws -> [String: Any] {
        func text(_ value: String, max: Int, required: Bool = false) throws -> String {
            let result = value.trimmingCharacters(in: .whitespacesAndNewlines)
            guard result.utf16.count <= max, !result.contains("\0"),
                  !required || !result.isEmpty else { throw ProjectInquiryError.invalidDraft }
            return result
        }
        guard clientRequestID.range(of: "^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$",
                                    options: [.regularExpression, .caseInsensitive]) != nil,
              acceptsContact,
              !(name + email).contains(where: { $0 == "\r" || $0 == "\n" || $0 == "\0" }) else {
            throw ProjectInquiryError.invalidDraft
        }
        let contactName = try text(name, max: 120, required: true)
        let contactEmail = try text(email, max: 254, required: true).lowercased()
        guard contactEmail.range(of: "^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$", options: .regularExpression) != nil else {
            throw ProjectInquiryError.invalidDraft
        }
        return [
            "kind": "project_inquiry", "source": "ios_project_inquiry",
            "clientRequestId": clientRequestID.lowercased(),
            "contact": ["name": contactName, "email": contactEmail, "acceptsContact": acceptsContact],
            "project": [
                "service": service.rawValue,
                "description": try text(description, max: 2500, required: true),
                "scope": try text(scope, max: 500),
                "preferredTiming": try text(preferredTiming, max: 160),
                "budgetNote": try text(budgetNote, max: 160)
            ]
        ]
    }
}

enum ProjectInquiryError: Error {
    case invalidDraft
    case unconfirmedReceipt
}

struct ProjectInquiryReceipt: Codable, Equatable {
    let requestID: String
    /// `sent` means accepted by the mail transport, not delivered to an inbox.
    let notificationStatus: String
}

/// Prepared adapter only; no default construction or Home entrypoint enables submission.
struct ProjectInquiryClient {
    typealias Transport = ([String: Any]) async throws -> [String: Any]
    private let transport: Transport

    init(transport: @escaping Transport) { self.transport = transport }

    init(functions: Functions) {
        transport = { payload in
            let result: HTTPSCallableResult = try await withCheckedThrowingContinuation { continuation in
                functions.httpsCallable("submitAppRequest").call(payload) { result, error in
                    if let error { continuation.resume(throwing: error) }
                    else if let result { continuation.resume(returning: result) }
                    else { continuation.resume(throwing: ProjectInquiryError.unconfirmedReceipt) }
                }
            }
            guard let data = result.data as? [String: Any] else { throw ProjectInquiryError.unconfirmedReceipt }
            return data
        }
    }

    func submit(_ draft: ProjectInquiryDraft) async throws -> ProjectInquiryReceipt {
        try Task.checkCancellation()
        let payload = try draft.payload()
        // Exactly one outer transport call; uncertain failures do not generate another ID.
        let data = try await transport(payload)
        try Task.checkCancellation()
        guard data["status"] as? String == "received",
              let id = data["requestId"] as? String, id.hasPrefix("project_"), id.count == 72,
              id.dropFirst(8).allSatisfy({ $0.isHexDigit && !$0.isUppercase }) else {
            throw ProjectInquiryError.unconfirmedReceipt
        }
        let notification = data["notificationStatus"] as? String ?? "unknown"
        return ProjectInquiryReceipt(requestID: id, notificationStatus: notification)
    }
}
