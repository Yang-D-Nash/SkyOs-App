import Foundation

struct AIScriptHistoryRemoteSnapshot {
    let sessions: [AIScriptHistorySession]
    let entries: [AIScriptHistoryEntry]

    var isEmpty: Bool {
        sessions.isEmpty && entries.isEmpty
    }
}

protocol AIConversationSyncServicing {
    func migrateLocalHistoryIfRemoteEmpty(
        userID: String,
        source: AIScriptHistorySource,
        localSessions: [AIScriptHistorySession],
        localEntries: [AIScriptHistoryEntry]
    ) async throws
    func upsertSession(userID: String, session: AIScriptHistorySession, expectedAutoTitle: String?) async throws
    func upsertEntry(userID: String, entry: AIScriptHistoryEntry) async throws
    func deleteSession(userID: String, sessionID: UUID) async throws
    func deleteAllSessions(userID: String, source: AIScriptHistorySource) async throws
    func pruneHistory(userID: String, source: AIScriptHistorySource, retentionDays: Int) async throws
}

extension AIConversationSyncServicing {
    func upsertSession(userID: String, session: AIScriptHistorySession) async throws {
        try await upsertSession(userID: userID, session: session, expectedAutoTitle: nil)
    }
}


/// SDK-free cursor. Preserve Firestore nanoseconds rather than rounding through Date.
struct AIHistoryCursor {
    let seconds: Int64
    let nanoseconds: Int32
    let documentID: String
}

struct AIHistorySlice {
    var after: AIHistoryCursor?
    var limit: Int
}

struct AIHistoryPageRequest {
    var sessions: AIHistorySlice?
    var entries: AIHistorySlice?
    var sessionID: UUID? = nil
    var isEmpty: Bool { sessions == nil && entries == nil }
    static var recent: Self { .init(sessions: .init(limit: 12), entries: .init(limit: 60)) }
}

struct AIHistoryPage {
    let snapshot: AIScriptHistoryRemoteSnapshot
    let next: AIHistoryPageRequest
    let sessionReadCount: Int
    let entryReadCount: Int
    let isFromCache: Bool
}

protocol AIConversationHistoryReading {
    func observeRecent(userID: String, source: AIScriptHistorySource,
                       onChange: @escaping @Sendable (Result<AIHistoryPage, Error>) -> Void) -> () -> Void
    func fetchPage(userID: String, source: AIScriptHistorySource,
                   request: AIHistoryPageRequest) async throws -> AIHistoryPage
}

enum AIHistoryMessageID {
    /// Persisted entry UUIDs are v4; a disjoint version bit gives the assistant a stable row ID.
    static func assistant(for entryID: UUID) -> UUID {
        var bytes = entryID.uuid
        bytes.6 ^= 0x80
        return UUID(uuid: bytes)
    }
}
