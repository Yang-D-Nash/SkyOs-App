import Foundation

// Test-only compile shim. No Firestore SDK behavior, snapshots or IO are simulated.
// Checkout model CodingKeys excludes id; these tests do not test Firestore decoding.
@propertyWrapper public struct DocumentID: Codable {
    public var wrappedValue: String?
    public init(wrappedValue: String? = nil) { self.wrappedValue = wrappedValue }
}
// Needed to compile the real User dictionary decoder, which these tests do not exercise.
public struct Timestamp {
    private let date: Date
    public init(date: Date) { self.date = date }
    public func dateValue() -> Date { date }
}
