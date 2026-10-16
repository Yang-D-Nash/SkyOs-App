import Foundation
import FirebaseFirestore
import FirebaseAuth

@MainActor
final class NoteStore: ObservableObject {
    static let shared = NoteStore()

    @Published private(set) var notes: [NoteItem] = []
    @Published private(set) var lastErrorMessage: String?

    private let firestore: Firestore
    private var listener: ListenerRegistration?
    private var observedUID: String?
    private var observationGeneration = UUID()

    init(firestore: Firestore = Firestore.firestore()) {
        self.firestore = firestore
    }

    deinit {
        listener?.remove()
    }

    func observeNotes(for uid: String?) {
        let normalizedUID = uid?.trimmingCharacters(in: .whitespacesAndNewlines)
        guard normalizedUID != observedUID else { return }

        listener?.remove()
        listener = nil
        observedUID = normalizedUID
        observationGeneration = UUID()
        let generation = observationGeneration
        notes = []
        lastErrorMessage = nil

        guard let normalizedUID, !normalizedUID.isEmpty else { return }

        listener = firestore
            .collection("users")
            .document(normalizedUID)
            .collection("notes")
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self else { return }
                Task { @MainActor in
                    guard self.observedUID == normalizedUID,
                          self.observationGeneration == generation,
                          Auth.auth().currentUser?.uid == normalizedUID else { return }
                    if let error {
                        self.lastErrorMessage = error.localizedDescription
                        return
                    }
                    let mapped = (snapshot?.documents ?? []).compactMap(NoteItem.from(document:))
                    self.notes = Self.sortedNotes(mapped)
                    self.lastErrorMessage = nil
                }
            }
    }

    func refresh() async {
        guard let uid = observedUID, !uid.isEmpty, Auth.auth().currentUser?.uid == uid else { return }
        let generation = observationGeneration
        do {
            let snapshot = try await firestore
                .collection("users")
                .document(uid)
                .collection("notes")
                .getDocuments()
            guard observationGeneration == generation, observedUID == uid, Auth.auth().currentUser?.uid == uid else { return }
            notes = Self.sortedNotes(snapshot.documents.compactMap(NoteItem.from(document:)))
            lastErrorMessage = nil
        } catch {
            guard observationGeneration == generation, observedUID == uid, Auth.auth().currentUser?.uid == uid else { return }
            lastErrorMessage = error.localizedDescription
        }
    }

    func update(noteID: String, title: String, content: String, expectedUserID: String? = nil) async throws {
        let uid = try validatedUserID(expected: expectedUserID)
        let normalizedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedContent = content.trimmingCharacters(in: .whitespacesAndNewlines)
        let safeTitle = normalizedTitle.isEmpty ? "Untitled" : normalizedTitle
        try await firestore
            .collection("users")
            .document(uid)
            .collection("notes")
            .document(noteID)
            .setData([
                "title": safeTitle,
                "content": normalizedContent,
                "updatedAt": FieldValue.serverTimestamp()
            ], merge: true)
    }

    func delete(noteID: String, expectedUserID: String? = nil) async throws {
        let uid = try validatedUserID(expected: expectedUserID)
        try await firestore
            .collection("users")
            .document(uid)
            .collection("notes")
            .document(noteID)
            .delete()
    }

    func create(title: String, content: String) async throws {
        let uid = try validatedUserID(expected: nil)
        let normalizedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedContent = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedTitle.isEmpty || !normalizedContent.isEmpty else { return }
        let safeTitle = normalizedTitle.isEmpty ? "Untitled" : normalizedTitle

        try await firestore
            .collection("users")
            .document(uid)
            .collection("notes")
            .addDocument(data: [
                "title": safeTitle,
                "content": normalizedContent,
                "source": "manual",
                "createdAt": FieldValue.serverTimestamp(),
                "updatedAt": FieldValue.serverTimestamp()
            ])
    }

    private func validatedUserID(expected: String?) throws -> String {
        guard let uid = observedUID, !uid.isEmpty,
              Auth.auth().currentUser?.uid == uid,
              expected == nil || expected == uid else {
            throw NSError(domain: "SkyOS.NoteStore", code: 401, userInfo: [
                NSLocalizedDescriptionKey: AppLocalized.text("notes.context.changed", fallback: "Account context changed. Close the note and reopen it after signing in.")
            ])
        }
        return uid
    }

    private static func sortedNotes(_ notes: [NoteItem]) -> [NoteItem] {
        notes.sorted { lhs, rhs in
            let lUpdated = lhs.updatedAt ?? lhs.createdAt ?? .distantPast
            let rUpdated = rhs.updatedAt ?? rhs.createdAt ?? .distantPast
            if lUpdated != rUpdated {
                return lUpdated > rUpdated
            }
            return lhs.title.localizedCaseInsensitiveCompare(rhs.title) == .orderedAscending
        }
    }
}
