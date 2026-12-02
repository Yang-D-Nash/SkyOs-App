import Foundation

struct SandboxProduct: Equatable, Sendable { let id: String; let displayPrice: String }
enum SandboxPurchaseOutcome: Sendable { case captured(CapturedReceipt), pending, cancelled, unknown }

@MainActor protocol SandboxStoreServing {
    func inspect() async throws -> SandboxProduct
    func verifyEnvironment() async throws
    func assertNoExistingSubscription() async throws
    func purchase(context: CaptureContext) async throws -> SandboxPurchaseOutcome
    func unfinished(context: CaptureContext) async throws -> CapturedReceipt
    func finish(_ receipt: CapturedReceipt) async throws
}
protocol SandboxAttemptJournaling: Sendable {
    func isReserved(_ context: CaptureContext) throws -> Bool
    func reserve(_ context: CaptureContext) throws
}
protocol SandboxReceiptStoring: Sendable {
    func prepare(_ context: CaptureContext) throws
    func save(_ receipt: CapturedReceipt, context: CaptureContext) throws
}

struct CapturedReceipt: Codable, Sendable {
    var schemaVersion: Int
    var purpose: String
    var runID: UUID
    var localAccountID: String
    var appAccountToken: UUID
    var bundleID: String
    var productID: String
    var environment: String
    var transactionID: String
    var originalTransactionID: String
    var capturedAt: Date
    var signedTransaction: String

    func validate(context: CaptureContext) throws {
        func validID(_ raw: String) -> Bool {
            guard let parsed = UInt64(raw), parsed > 0 else { return false }
            return String(parsed) == raw
        }
        guard schemaVersion == 1, purpose == "owned_apple_sandbox_receipt", runID == context.runID,
              localAccountID == context.accountID, appAccountToken == context.accountToken,
              environment == "Sandbox", bundleID == SandboxPolicy.bundleID, productID == SandboxPolicy.productID,
              validID(transactionID), validID(originalTransactionID), capturedAt.timeIntervalSince1970.isFinite,
              !signedTransaction.isEmpty, signedTransaction.utf8.count <= SandboxPolicy.maximumJWSBytes,
              !signedTransaction.unicodeScalars.contains(where: { CharacterSet.whitespacesAndNewlines.contains($0) || $0.value < 32 })
        else { throw CaptureFailure.invalidReceipt }
    }
    func matches(_ other: CapturedReceipt) -> Bool {
        schemaVersion == other.schemaVersion && purpose == other.purpose && runID == other.runID &&
        localAccountID == other.localAccountID && appAccountToken == other.appAccountToken &&
        bundleID == other.bundleID && productID == other.productID && environment == other.environment &&
        transactionID == other.transactionID && originalTransactionID == other.originalTransactionID && signedTransaction == other.signedTransaction
    }
}

enum JournalLookup: Sendable { case found, missing, unavailable }
enum JournalInsert: Sendable { case inserted, duplicate, unavailable }
protocol AttemptStorage: Sendable {
    func lookup(service: String, account: String) -> JournalLookup
    func insert(service: String, account: String, data: Data) -> JournalInsert
}
protocol ReceiptFileAccess: Sendable {
    func prepare(runID: UUID) throws
    func readExisting(runID: UUID, maxBytes: Int) throws -> Data?
    func writeExclusive(_ data: Data, runID: UUID) throws
}
protocol ReceiptProtection: Sendable {
    var creationOptions: Data.WritingOptions { get }
    func apply(to url: URL, mode: Int) throws
    func verify(at url: URL, mode: Int) throws
}
