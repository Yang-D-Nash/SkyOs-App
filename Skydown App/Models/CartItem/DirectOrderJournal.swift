import Foundation

struct DirectOrderIntent: Codable, Equatable {
    let owner: String
    let requestID: UUID
    let payload: Data
}

/// The adapter must durably accept save before a caller may start transport.
protocol DirectOrderJournalPersisting {
    func load(owner: String) throws -> DirectOrderIntent?
    func save(_ intent: DirectOrderIntent) throws
    func remove(owner: String) throws
}

enum DirectOrderJournalFailure: LocalizedError {
    case conflictingIntent, invalidOwner
    var errorDescription: String? {
        switch self {
        case .conflictingIntent: return "Eine gesicherte Bestellanfrage benötigt zuerst eine Prüfung. Bitte Bestellungen oder Support öffnen; nicht erneut bestellen."
        case .invalidOwner: return "Die Anmeldung hat sich geändert. Bitte im ursprünglichen Konto die Bestellungen prüfen."
        }
    }
}

/// Does not clear on timeout, cancellation or server reply. Explicit acknowledgement is separate.
struct DirectOrderJournal {
    let persistence: any DirectOrderJournalPersisting
    func validateReceipt(intent: DirectOrderIntent, orderID: String, expectedOrderID: String) throws {
        guard !expectedOrderID.isEmpty, orderID == expectedOrderID,
              try persistence.load(owner: intent.owner) == intent else {
            throw DirectOrderJournalFailure.conflictingIntent
        }
    }
    func release(owner: String, requestID: UUID, persistCartCompletion: () throws -> Void) throws {
        guard let existing = try persistence.load(owner: owner), existing.owner == owner,
              existing.requestID == requestID else { throw DirectOrderJournalFailure.conflictingIntent }
        try persistCartCompletion()
        guard try persistence.load(owner: owner) == existing else { throw DirectOrderJournalFailure.conflictingIntent }
        try persistence.remove(owner: owner)
    }
    func reserve(owner: String, payload: Data) throws -> DirectOrderIntent {
        guard !owner.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw DirectOrderJournalFailure.invalidOwner
        }
        if let existing = try persistence.load(owner: owner) {
            guard existing.owner == owner, existing.payload == payload else {
                throw DirectOrderJournalFailure.conflictingIntent
            }
            return existing
        }
        let intent = DirectOrderIntent(owner: owner, requestID: UUID(), payload: payload)
        try persistence.save(intent)
        return intent
    }
}
