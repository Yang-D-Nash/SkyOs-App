import Foundation
import FirebaseAuth
import FirebaseFirestore

/// An identical retry confirms the existing document rather than creating another reminder.
final class FirebaseHomeReminderWriter {
    private let database: Firestore
    init(database: Firestore) { self.database = database }

    func create(uid: String, request: HomeReminderSubmission, timezone: String) async throws {
        let ref = database.collection("users").document(uid).collection("reminders").document(request.id)
        _ = try await database.runTransaction { transaction, pointer in
            do {
                guard Auth.auth().currentUser?.uid == uid else { throw CancellationError() }
                let existing = try transaction.getDocument(ref)
                guard Auth.auth().currentUser?.uid == uid else { throw CancellationError() }
                if existing.exists {
                    guard existing.get("title") as? String == request.title,
                          existing.get("status") as? String == "scheduled",
                          (existing.get("scheduledAt") as? Timestamp)?.dateValue() == request.dueAt,
                          existing.get("timezone") as? String == timezone else {
                        throw NSError(domain: "Reminder", code: 409,
                            userInfo: [NSLocalizedDescriptionKey: "Reminder reference conflict"])
                    }
                } else {
                    transaction.setData(["title": request.title, "scheduledAt": Timestamp(date: request.dueAt),
                        "timezone": timezone, "status": "scheduled", "source": "manual",
                        "createdAt": FieldValue.serverTimestamp(), "updatedAt": FieldValue.serverTimestamp()], forDocument: ref)
                }
                return true
            } catch { pointer?.pointee = error as NSError; return nil }
        }
    }
}
