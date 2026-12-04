import Foundation
import FirebaseAuth
import FirebaseFirestore

/// Uses the app's existing Firestore cache: a non-empty same-account snapshot is released flagged `cached`
/// (instant open); only a server snapshot counts as authorized/live, and a rules denial still clears it.
/// Writes and contact actions stay behind the callable's safety and cost admission.
@MainActor
final class FirebaseDirectChatLiveService: DirectChatLiveServing {
    private let uid: String
    private let database: Firestore

    init(uid: String) {
        self.uid = uid
        // Do not mutate application-wide persistence settings from a feature service.
        database = Firestore.firestore()
    }

    func watchInbox(_ receive: @escaping (Result<DirectChatPage<DirectChatSummary>, Error>) -> Void) -> any DirectChatObservation {
        observe(database.collection("directChatInboxes").document(uid).collection("items")
            .order(by: "updatedAt", descending: true).order(by: FieldPath.documentID(), descending: true).limit(to: 30),
            receive: receive) { rows in
                let items = try rows.map { row -> DirectChatSummary in
                    let data = row.data()
                    guard let peer = data["peer"] as? [String: Any], let handle = peer["handle"] as? String,
                          let name = peer["name"] as? String, let status = data["status"] as? String,
                          let time = data["updatedAt"] as? NSNumber else { throw URLError(.cannotParseResponse) }
                    return DirectChatSummary(id: row.documentID, peer: DirectChatProfile(handle: handle, name: name),
                        status: status, incoming: data["incoming"] as? Bool ?? false,
                        updatedAt: Date(timeIntervalSince1970: time.doubleValue / 1000))
                }
                let cursor = items.count == 30 ? items.last.map { "\(Int64($0.updatedAt.timeIntervalSince1970 * 1000))_\($0.id)" } : nil
                return DirectChatPage(items: items, cursor: cursor)
            }
    }

    func watchMessages(chatID: String,
        receive: @escaping (Result<DirectChatPage<DirectChatMessage>, Error>) -> Void) -> any DirectChatObservation {
        observe(database.collection("directChats").document(chatID).collection("messages")
            .order(by: "sequence", descending: true).limit(to: 40), receive: receive) { [uid] rows in
                let items = try rows.map { row -> DirectChatMessage in
                    let data = row.data()
                    guard let text = data["text"] as? String, let sender = data["sender"] as? String,
                          let time = data["sentAt"] as? NSNumber else { throw URLError(.cannotParseResponse) }
                    return DirectChatMessage(id: row.documentID, text: text, own: sender == uid,
                        sentAt: Date(timeIntervalSince1970: time.doubleValue / 1000))
                }
                let cursor = rows.count == 40 ? (rows.last?.data()["sequence"] as? NSNumber)?.stringValue : nil
                return DirectChatPage(items: items.reversed(), cursor: cursor)
            }
    }

    private func observe<Item>(_ query: Query,
        receive: @escaping (Result<DirectChatPage<Item>, Error>) -> Void,
        decode: @escaping ([QueryDocumentSnapshot]) throws -> DirectChatPage<Item>) -> any DirectChatObservation {
        let token = FirebaseChatObservation()
        guard Auth.auth().currentUser?.uid == uid else {
            receive(.failure(CancellationError()))
            return token
        }
        token.authHandle = Auth.auth().addStateDidChangeListener { [weak token, uid] _, user in
            Task { @MainActor in
                guard let token, !token.cancelled, user?.uid != uid else { return }
                token.cancel()
                receive(.failure(CancellationError()))
            }
        }
        token.registration = query.addSnapshotListener(includeMetadataChanges: true) { [weak token, uid] snapshot, error in
            Task { @MainActor in
                guard let token, !token.cancelled, Auth.auth().currentUser?.uid == uid else { return }
                if let error { receive(.failure(error)); return }
                // An empty cache is not an empty inbox; it waits for the server.
                guard let snapshot, !(snapshot.metadata.isFromCache && snapshot.documents.isEmpty) else { return }
                receive(Result { var page = try decode(snapshot.documents); page.cached = snapshot.metadata.isFromCache; return page })
            }
        }
        return token
    }
}

@MainActor
private final class FirebaseChatObservation: DirectChatObservation {
    var registration: ListenerRegistration?
    var authHandle: AuthStateDidChangeListenerHandle?
    var cancelled = false
    func cancel() {
        cancelled = true
        registration?.remove(); registration = nil
        if let authHandle { Auth.auth().removeStateDidChangeListener(authHandle) }
        authHandle = nil
    }
    deinit {
        registration?.remove()
        if let authHandle { Auth.auth().removeStateDidChangeListener(authHandle) }
    }
}
