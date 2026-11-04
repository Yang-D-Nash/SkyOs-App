import Foundation
import FirebaseAuth
import FirebaseFirestore

/// Background activity sync may create a header, but never blindly replace an existing title.
final class FirestoreAIConversationSessionWriter {
    private let firestore: Firestore
    init(firestore: Firestore) { self.firestore = firestore }

    func upsert(userID: String, session: AIScriptHistorySession, expectedAutoTitle: String?) async throws {
        let collection = firestore.collection("users").document(userID).collection("aiSessions")
        let references = Array(Set([session.id.uuidString, session.id.uuidString.lowercased()])).sorted().map(collection.document)
        _ = try await firestore.runTransaction { transaction, errorPointer -> Any? in
            do {
                try self.assertAccount(userID)
                let documents = try references.map { reference in
                    try self.assertAccount(userID)
                    return try transaction.getDocument(reference)
                }.filter(\.exists)
                guard documents.count <= 1 else { throw self.failure("Mehrdeutige Chat-ID. Bitte den Cloudverlauf prüfen.") }
                if let document = documents.first {
                    guard let data = document.data(), data["source"] as? String == session.source.rawValue,
                          let title = data["title"] as? String, data["createdAt"] is Timestamp,
                          let updatedAt = data["updatedAt"] as? Timestamp else {
                        throw self.failure("Die Chatmetadaten konnten nicht eindeutig bestätigt werden.")
                    }
                    var patch: [String: Any] = [:]
                    if session.updatedAt > updatedAt.dateValue() { patch["updatedAt"] = Timestamp(date: session.updatedAt) }
                    if let expectedAutoTitle, expectedAutoTitle == title,
                       session.title != expectedAutoTitle, AIConversationTitleInput.normalized(session.title) != nil {
                        patch["title"] = session.title
                    }
                    // An auto-title conflict must not abort the subsequent immutable entry sync.
                    if !patch.isEmpty {
                        try self.assertAccount(userID)
                        transaction.updateData(patch, forDocument: document.reference)
                    }
                } else {
                    guard AIConversationTitleInput.normalized(session.title) != nil else { throw self.failure("Ungültiger Chattitel.") }
                    try self.assertAccount(userID)
                    transaction.setData(AIConversationHistoryCodec().encodeSession(session),
                        forDocument: collection.document(session.id.uuidString))
                }
                return nil
            } catch { errorPointer?.pointee = error as NSError; return nil }
        }
    }

    private func assertAccount(_ uid: String) throws {
        guard Auth.auth().currentUser?.uid == uid, !Task.isCancelled else { throw CancellationError() }
    }
    private func failure(_ message: String) -> NSError {
        NSError(domain: "AIConversationSession", code: 1, userInfo: [NSLocalizedDescriptionKey: message])
    }
}
