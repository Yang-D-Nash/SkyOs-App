import Foundation

/// Record validation shared by secure persistence and device-free contract tests.
/// Does not establish price, inventory or payment authority.
enum CheckoutResumeCodec {
    static let maximumBytes = 524_288
    static func encode(_ record: CheckoutResumeRecord) throws -> Data {
        guard record.schema == 1, !record.ownerUID.isEmpty, record.cart.count <= 100,
              (record.pending?.count ?? 0) <= 100 else { throw CheckoutResumeFailure.invalidRecord }
        try validateSelections(record)
        let data = try JSONEncoder().encode(record)
        guard data.count <= maximumBytes else { throw CheckoutResumeFailure.storage }
        return data
    }
    static func decode(_ data: Data, uid: String) throws -> CheckoutResumeRecord {
        guard data.count <= maximumBytes else { throw CheckoutResumeFailure.storage }
        let record = try JSONDecoder().decode(CheckoutResumeRecord.self, from: data)
        guard record.schema == 1, record.ownerUID == uid, record.cart.count <= 100,
              (record.pending?.count ?? 0) <= 100 else { throw CheckoutResumeFailure.invalidRecord }
        try validateSelections(record)
        return record
    }
    private static func validateSelections(_ record: CheckoutResumeRecord) throws {
        for line in record.cart + (record.pending ?? []) { _ = try line.selection() }
    }
}
