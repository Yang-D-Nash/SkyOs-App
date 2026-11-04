import Foundation

// Protocol signature mirrors Services/Order/ManualMerchFulfillmentRepository.swift.
// Only the real Store is executed; Firebase mapping/transport/error-code decoding are not tested.
@MainActor protocol ManualMerchFulfillmentRepository {
    func load(orderID: String) async throws -> ManualMerchFulfillment
    func save(orderID: String, fulfillment: ManualMerchFulfillment) async throws -> Int
    func history(orderID: String) async throws -> [ManualMerchFulfillmentHistoryEntry]
    func notificationStatus(orderID: String) async throws -> ManualMerchNotificationStatus?
}
@MainActor final class FirebaseManualMerchFulfillmentRepository: ManualMerchFulfillmentRepository {
    init() { fatalError("Default Firebase adapter forbidden in memory checks") }
    func load(orderID: String) async throws -> ManualMerchFulfillment { fatalError("Network forbidden") }
    func save(orderID: String, fulfillment: ManualMerchFulfillment) async throws -> Int { fatalError("Network forbidden") }
    func history(orderID: String) async throws -> [ManualMerchFulfillmentHistoryEntry] { fatalError("Network forbidden") }
    func notificationStatus(orderID: String) async throws -> ManualMerchNotificationStatus? { fatalError("Network forbidden") }
}
enum MerchOwnerAccessFailure {
    static func isDenied(_ error: Error) -> Bool { (error as NSError).domain == "test.owner.denied" }
}
enum AppLocalized {
    static func text(_ key: String, fallback: String) -> String { fallback }
}
