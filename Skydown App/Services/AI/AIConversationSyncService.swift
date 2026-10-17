import Foundation
import FirebaseAuth
import FirebaseFirestore

final class FirestoreAIConversationSyncService: AIConversationSyncServicing {
    private let firestore: Firestore
    private let codec = AIConversationHistoryCodec()
    private let maintenanceGate = AIHistoryMaintenanceGate()
    private let maximumEntriesPerSource = 360
    private let maximumSessionsPerSource = 40

    init(firestore: Firestore = Firestore.firestore()) {
        self.firestore = firestore
    }

    /// Complete maintenance view, deliberately separate from the partial presentation contract.
    private func fetchMaintenanceSnapshot(userID: String, source: AIScriptHistorySource) async throws -> AIScriptHistoryRemoteSnapshot {
        try assertAccount(userID)
        let sessionDocuments = try await sessionsCollection(for: userID)
            .whereField("source", isEqualTo: source.rawValue)
            .order(by: "updatedAt", descending: true)
            .getDocuments(source: .server)
        try assertAccount(userID)
        let entryDocuments = try await entriesCollection(for: userID)
            .whereField("source", isEqualTo: source.rawValue)
            .order(by: "createdAt", descending: true)
            .getDocuments(source: .server)
        try assertAccount(userID)

        let entries = entryDocuments.documents.compactMap { document in
            codec.decodeEntry(document, expectedSource: source, userID: userID)
        }
        let sessions = codec.normalizedSessions(
            from: sessionDocuments.documents.compactMap { document in
                codec.decodeSession(document, expectedSource: source, userID: userID)
            },
            entries: entries,
            userID: userID,
            source: source
        )

        return AIScriptHistoryRemoteSnapshot(
            sessions: sessions.sorted { $0.updatedAt > $1.updatedAt },
            entries: entries.sorted { $0.createdAt > $1.createdAt }
        )
    }

    func migrateLocalHistoryIfRemoteEmpty(
        userID: String,
        source: AIScriptHistorySource,
        localSessions: [AIScriptHistorySession],
        localEntries: [AIScriptHistoryEntry]
    ) async throws {
        guard !localSessions.isEmpty || !localEntries.isEmpty else { return }
        try assertAccount(userID)
        let sessions = try await sessionsCollection(for: userID).whereField("source", isEqualTo: source.rawValue)
            .limit(to: 1).getDocuments(source: .server)
        try assertAccount(userID)
        let entries = try await entriesCollection(for: userID).whereField("source", isEqualTo: source.rawValue)
            .limit(to: 1).getDocuments(source: .server)
        try assertAccount(userID)
        guard sessions.isEmpty && entries.isEmpty else { return }

        let batch = firestore.batch()
        localSessions
            .filter { $0.source == source }
            .forEach { session in
                batch.setData(
                    codec.encodeSession(session),
                    forDocument: sessionsCollection(for: userID).document(session.id.uuidString),
                    merge: true
                )
            }
        localEntries
            .filter { $0.source == source }
            .forEach { entry in
                batch.setData(
                    codec.encodeEntry(entry),
                    forDocument: entriesCollection(for: userID).document(entry.id.uuidString),
                    merge: true
                )
            }
        try await batch.commit()
    }

    func upsertSession(userID: String, session: AIScriptHistorySession) async throws {
        try assertAccount(userID)
        try await sessionsCollection(for: userID)
            .document(session.id.uuidString)
            .setData(codec.encodeSession(session), merge: true)
    }

    func upsertEntry(userID: String, entry: AIScriptHistoryEntry) async throws {
        try assertAccount(userID)
        try await entriesCollection(for: userID)
            .document(entry.id.uuidString)
            .setData(codec.encodeEntry(entry), merge: true)
    }

    func deleteSession(userID: String, sessionID: UUID) async throws {
        try assertAccount(userID)
        let entryDocuments = try await entriesCollection(for: userID)
            .whereField("sessionId", isEqualTo: sessionID.uuidString)
            .getDocuments(source: .server)
        try assertAccount(userID)

        let batch = firestore.batch()
        batch.deleteDocument(sessionsCollection(for: userID).document(sessionID.uuidString))
        entryDocuments.documents.forEach { document in
            batch.deleteDocument(document.reference)
        }
        try await batch.commit()
    }

    func pruneHistory(userID: String, source: AIScriptHistorySource, retentionDays: Int) async throws {
        try assertAccount(userID)
        guard maintenanceGate.begin(uid: userID, source: source, retentionDays: retentionDays) else { return }
        var succeeded = false
        defer { maintenanceGate.finish(uid: userID, source: source, retentionDays: retentionDays, succeeded: succeeded) }
        let snapshot = try await fetchMaintenanceSnapshot(userID: userID, source: source)
        guard !snapshot.isEmpty else { succeeded = true; return }

        let cutoff = Calendar.current.date(byAdding: .day, value: -retentionDays, to: .now) ?? .distantPast
        let keptSessions = Array(
            snapshot.sessions
                .sorted { $0.updatedAt > $1.updatedAt }
                .prefix(maximumSessionsPerSource)
        )
        let keptSessionIDs = Set(keptSessions.map(\.id))

        let keptEntries = Array(
            snapshot.entries
                .sorted { $0.createdAt > $1.createdAt }
                .filter { entry in
                    guard let sessionID = entry.sessionID else { return false }
                    return entry.createdAt >= cutoff && keptSessionIDs.contains(sessionID)
                }
                .prefix(maximumEntriesPerSource)
        )
        let keptEntryIDs = Set(keptEntries.map(\.id))
        let keptSessionIDsWithEntries = Set(keptEntries.compactMap(\.sessionID))
        let finalKeptSessionIDs = Set(
            keptSessions
                .filter { keptSessionIDsWithEntries.contains($0.id) || $0.updatedAt >= cutoff }
                .map(\.id)
        )

        let batch = firestore.batch()
        var hasChanges = false

        snapshot.entries
            .filter { keptEntryIDs.contains($0.id) == false }
            .forEach { entry in
                batch.deleteDocument(entriesCollection(for: userID).document(entry.id.uuidString))
                hasChanges = true
            }

        snapshot.sessions
            .filter { finalKeptSessionIDs.contains($0.id) == false }
            .forEach { session in
                batch.deleteDocument(sessionsCollection(for: userID).document(session.id.uuidString))
                hasChanges = true
            }

        if hasChanges {
            try assertAccount(userID)
            try await batch.commit()
        }
        succeeded = true
    }

    private func sessionsCollection(for userID: String) -> CollectionReference {
        firestore.collection("users").document(userID).collection("aiSessions")
    }

    private func entriesCollection(for userID: String) -> CollectionReference {
        firestore.collection("users").document(userID).collection("aiEntries")
    }

    private func assertAccount(_ uid: String) throws {
        guard Auth.auth().currentUser?.uid == uid, !Task.isCancelled else { throw CancellationError() }
    }

}
