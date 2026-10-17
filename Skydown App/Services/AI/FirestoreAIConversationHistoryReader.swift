import Foundation
import FirebaseAuth
import FirebaseFirestore

/// Presentation reads only. Partial pages never authorize migration, pruning or deletion.
final class FirestoreAIConversationHistoryReader: AIConversationHistoryReading {
    private let firestore: Firestore
    private let codec = AIConversationHistoryCodec()

    init(firestore: Firestore = Firestore.firestore()) { self.firestore = firestore }

    func observeRecent(userID: String, source: AIScriptHistorySource,
                       onChange: @escaping @Sendable (Result<AIHistoryPage, Error>) -> Void) -> () -> Void {
        guard Auth.auth().currentUser?.uid == userID else {
            onChange(.failure(CancellationError()))
            return {}
        }
        let accumulator = RecentHistoryAccumulator()
        let request = AIHistoryPageRequest.recent
        let sessionListener = query(userID, source, sessions: true, slice: request.sessions!)
            .addSnapshotListener(includeMetadataChanges: true) { [weak self, accumulator] snapshot, error in
                guard let self, Auth.auth().currentUser?.uid == userID else { return }
                if let error { onChange(.failure(error)); return }
                accumulator.sessions = snapshot
                self.deliver(accumulator, userID: userID, source: source, onChange: onChange)
            }
        let entryListener = query(userID, source, sessions: false, slice: request.entries!)
            .addSnapshotListener(includeMetadataChanges: true) { [weak self, accumulator] snapshot, error in
                guard let self, Auth.auth().currentUser?.uid == userID else { return }
                if let error { onChange(.failure(error)); return }
                accumulator.entries = snapshot
                self.deliver(accumulator, userID: userID, source: source, onChange: onChange)
            }
        return { sessionListener.remove(); entryListener.remove() }
    }

    func fetchPage(userID: String, source: AIScriptHistorySource,
                   request: AIHistoryPageRequest) async throws -> AIHistoryPage {
        guard Auth.auth().currentUser?.uid == userID, !Task.isCancelled else { throw CancellationError() }
        let sessions = try await fetch(userID, source, sessions: true, slice: request.sessions, sessionID: nil)
        let entries = try await fetch(userID, source, sessions: false, slice: request.entries, sessionID: request.sessionID)
        guard Auth.auth().currentUser?.uid == userID, !Task.isCancelled else { throw CancellationError() }
        return try page(sessions: sessions, entries: entries, request: request, userID: userID, source: source)
    }

    private func fetch(_ uid: String, _ source: AIScriptHistorySource, sessions: Bool,
                       slice: AIHistorySlice?, sessionID: UUID?) async throws -> QuerySnapshot? {
        guard let slice else { return nil }
        guard Auth.auth().currentUser?.uid == uid, !Task.isCancelled else { throw CancellationError() }
        return try await query(uid, source, sessions: sessions, slice: slice, sessionID: sessionID).getDocuments(source: .server)
    }

    private func query(_ uid: String, _ source: AIScriptHistorySource, sessions: Bool, slice: AIHistorySlice,
                       sessionID: UUID? = nil) -> Query {
        let field = sessions ? "updatedAt" : "createdAt"
        var query: Query = firestore.collection("users").document(uid)
            .collection(sessions ? "aiSessions" : "aiEntries")
            .whereField("source", isEqualTo: source.rawValue)
        if let sessionID, !sessions { query = query.whereField("sessionId", isEqualTo: sessionID.uuidString) }
        query = query
            .order(by: field, descending: true)
            .order(by: FieldPath.documentID(), descending: true)
            .limit(to: max(1, min(slice.limit, sessions ? 12 : 60)))
        if let cursor = slice.after {
            query = query.start(after: [Timestamp(seconds: cursor.seconds, nanoseconds: cursor.nanoseconds), cursor.documentID])
        }
        return query
    }

    private func deliver(_ accumulator: RecentHistoryAccumulator, userID: String, source: AIScriptHistorySource,
                         onChange: @escaping @Sendable (Result<AIHistoryPage, Error>) -> Void) {
        // Firebase callbacks may be configured on a concurrent queue; snapshot both halves under a lock.
        guard let (sessions, entries) = accumulator.pair else { return }
        do { onChange(.success(try page(sessions: sessions, entries: entries, request: .recent, userID: userID, source: source))) }
        catch { onChange(.failure(error)) }
    }

    private func page(sessions: QuerySnapshot?, entries: QuerySnapshot?, request: AIHistoryPageRequest,
                      userID: String, source: AIScriptHistorySource) throws -> AIHistoryPage {
        let decodedEntries = (entries?.documents ?? []).compactMap { codec.decodeEntry($0, expectedSource: source, userID: userID) }
        let decodedSessions = (sessions?.documents ?? []).compactMap { codec.decodeSession($0, expectedSource: source, userID: userID) }
        return AIHistoryPage(snapshot: .init(sessions: decodedSessions, entries: decodedEntries),
            next: .init(sessions: try next(sessions, field: "updatedAt", slice: request.sessions),
                        entries: try next(entries, field: "createdAt", slice: request.entries), sessionID: request.sessionID),
            sessionReadCount: sessions?.documents.count ?? 0, entryReadCount: entries?.documents.count ?? 0,
            isFromCache: sessions?.metadata.isFromCache == true || entries?.metadata.isFromCache == true ||
                sessions?.metadata.hasPendingWrites == true || entries?.metadata.hasPendingWrites == true)
    }

    private func next(_ snapshot: QuerySnapshot?, field: String, slice: AIHistorySlice?) throws -> AIHistorySlice? {
        guard let slice, let snapshot, snapshot.documents.count >= slice.limit,
              let last = snapshot.documents.last else { return nil }
        guard let timestamp = last.data()[field] as? Timestamp else {
            throw NSError(domain: "AIHistoryCursor", code: 1, userInfo: [NSLocalizedDescriptionKey: "Invalid history cursor."])
        }
        return AIHistorySlice(after: .init(seconds: timestamp.seconds, nanoseconds: timestamp.nanoseconds,
                                           documentID: last.documentID), limit: slice.limit)
    }
}

private final class RecentHistoryAccumulator {
    private let lock = NSLock()
    private var sessionSnapshot: QuerySnapshot?
    private var entrySnapshot: QuerySnapshot?
    var sessions: QuerySnapshot? {
        get { lock.withLock { sessionSnapshot } }
        set { lock.withLock { sessionSnapshot = newValue } }
    }
    var entries: QuerySnapshot? {
        get { lock.withLock { entrySnapshot } }
        set { lock.withLock { entrySnapshot = newValue } }
    }
    var pair: (QuerySnapshot, QuerySnapshot)? {
        lock.withLock {
            guard let sessionSnapshot, let entrySnapshot else { return nil }
            return (sessionSnapshot, entrySnapshot)
        }
    }
}
