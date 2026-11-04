import Foundation
@_exported import Combine

// Memory-only compile transport, not the Firebase SDK. Late callbacks are deliberately retained.
public final class QueryDocumentSnapshot {
    public let documentID: String
    private let fields: [String: Any]
    public init(id: String, fields: [String: Any]) { documentID = id; self.fields = fields }
    public func data() -> [String: Any] { fields }
}
public struct QuerySnapshot {
    public let documents: [QueryDocumentSnapshot]
    public init(_ documents: [QueryDocumentSnapshot]) { self.documents = documents }
}
public struct Timestamp {
    private let value: Date
    public init(date: Date) { value = date }
    public func dateValue() -> Date { value }
}
public final class ListenerRegistration { public func remove() {} }
public enum FieldValue { public static func serverTimestamp() -> Date { Date() } }
public final class Firestore {
    public static let shared = Firestore()
    public static func firestore() -> Firestore { shared }
    public var callbacks: [(QuerySnapshot?, Error?) -> Void] = []
    public var reads: [CheckedContinuation<QuerySnapshot, Error>] = []
    public var delayReads = false
    public var writes: [String] = []
    public init() {}
    public func collection(_ path: String) -> CollectionReference { .init(self, path) }
}
public final class CollectionReference {
    private let store: Firestore
    private let path: String
    init(_ store: Firestore, _ path: String) { self.store = store; self.path = path }
    public func document(_ id: String) -> DocumentReference { .init(store, path + "/" + id) }
    public func addSnapshotListener(_ callback: @escaping (QuerySnapshot?, Error?) -> Void) -> ListenerRegistration {
        store.callbacks.append(callback); return ListenerRegistration()
    }
    public func getDocuments() async throws -> QuerySnapshot {
        if store.delayReads { return try await withCheckedThrowingContinuation { store.reads.append($0) } }
        return QuerySnapshot([])
    }
    @discardableResult public func addDocument(data: [String: Any]) async throws -> DocumentReference {
        store.writes.append(path); return document("new")
    }
}
public final class DocumentReference {
    private let store: Firestore
    private let path: String
    init(_ store: Firestore, _ path: String) { self.store = store; self.path = path }
    public func collection(_ name: String) -> CollectionReference { .init(store, path + "/" + name) }
    public func setData(_ data: [String: Any], merge: Bool) async throws { store.writes.append(path) }
    public func delete() async throws { store.writes.append(path) }
}
