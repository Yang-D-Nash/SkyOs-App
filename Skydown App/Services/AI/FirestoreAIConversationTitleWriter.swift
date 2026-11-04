import Foundation
import FirebaseAuth
import FirebaseFirestore

/// The existing four-field session schema is retained; only title/activity time are patched.
final class FirestoreAIConversationTitleWriter: AIConversationTitleWriting {
    private let firestore: Firestore
    init(firestore: Firestore = Firestore.firestore()) { self.firestore = firestore }

    func rename(target: AIConversationTitleTarget, expectedTitle: String,
                title: String, lease: AIConversationTitleLease) async throws -> AIConversationTitleWriteResult {
        guard ["bot", "agent"].contains(target.source), let title = AIConversationTitleInput.normalized(title) else {
            throw failure("Ungültiger Chattitel.")
        }
        try assertAccount(target.userID, lease: lease)
        let auth = Auth.auth()
        let observation = auth.addStateDidChangeListener { _, user in
            if user?.uid != target.userID { lease.invalidate() }
        }
        defer { auth.removeStateDidChangeListener(observation) }
        let references = Array(Set([target.sessionID.uuidString, target.sessionID.uuidString.lowercased()])).sorted().map {
            firestore.collection("users").document(target.userID).collection("aiSessions").document($0)
        }
        let raw = try await firestore.runTransaction { transaction, errorPointer -> Any? in
            do {
                try self.assertAccount(target.userID, lease: lease)
                let documents = try references.map { reference in
                    try self.assertAccount(target.userID, lease: lease)
                    return try transaction.getDocument(reference)
                }.filter(\.exists)
                guard !documents.isEmpty else { throw self.failure("Der Chat wurde auf dem Server nicht gefunden. Bitte lade den Verlauf erneut.") }
                guard documents.count == 1, let document = documents.first, let data = document.data(),
                      data["source"] as? String == target.source, let current = data["title"] as? String,
                      data["createdAt"] is Timestamp, let updatedAt = data["updatedAt"] as? Timestamp else {
                    return ["conflict": true]
                }
                if current != title && current != expectedTitle {
                    return ["conflict": true, "title": current, "updatedAt": updatedAt]
                }
                try self.assertAccount(target.userID, lease: lease)
                if current != title {
                    transaction.updateData(["title": title, "updatedAt": FieldValue.serverTimestamp()], forDocument: document.reference)
                }
                return ["path": document.reference.path]
            } catch { errorPointer?.pointee = error as NSError; return nil }
        }
        try assertAccount(target.userID, lease: lease)
        guard let result = raw as? [String: Any] else { throw failure("Keine eindeutige Serverbestätigung erhalten.") }
        if result["conflict"] as? Bool == true { return .conflict(receipt(result)) }
        guard let path = result["path"] as? String else { throw failure("Keine Serverbestätigung erhalten.") }
        // A commit with a failed verification remains unconfirmed, not "nothing was written".
        let snapshot: DocumentSnapshot
        do { snapshot = try await firestore.document(path).getDocument(source: .server) }
        catch { throw AIConversationTitleWriteError.verificationUnavailable }
        try assertAccount(target.userID, lease: lease)
        guard snapshot.exists, !snapshot.metadata.isFromCache, !snapshot.metadata.hasPendingWrites,
              let data = snapshot.data(), data["source"] as? String == target.source, let current = receipt(data) else {
            throw AIConversationTitleWriteError.verificationUnavailable
        }
        return current.title == title ? .confirmed(current) : .conflict(current)
    }

    private func receipt(_ data: [String: Any]) -> AIConversationTitleReceipt? {
        guard let title = data["title"] as? String, let time = data["updatedAt"] as? Timestamp else { return nil }
        return .init(title: title, updatedAt: time.dateValue())
    }
    private func assertAccount(_ uid: String, lease: AIConversationTitleLease) throws {
        guard lease.isCurrent, Auth.auth().currentUser?.uid == uid, !Task.isCancelled else { throw CancellationError() }
    }
    private func failure(_ message: String) -> NSError {
        NSError(domain: "AIConversationTitle", code: 1, userInfo: [NSLocalizedDescriptionKey: message])
    }
}
