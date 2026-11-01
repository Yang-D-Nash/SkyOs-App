import Foundation
import FirebaseAuth
import FirebaseFunctions

@MainActor
final class FirebaseSupportRequestService: SupportRequestServing, SupportConversationServing {
    private let uid: String
    private var authHandle: AuthStateDidChangeListenerHandle?
    private var accountChanged: (() -> Void)?
    private let epoch: DirectChatAccountEpoch
    func setAccountChangeHandler(_ handler: (() -> Void)?) { accountChanged = handler }
    init(uid: String) {
        self.uid = uid
        let epoch = DirectChatAccountEpoch(uid: Auth.auth().currentUser?.uid)
        self.epoch = epoch
        authHandle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            if epoch.observe(uid: user?.uid) { Task { @MainActor [weak self] in self?.accountChanged?() } }
        }
    }
    deinit { if let authHandle { Auth.auth().removeStateDidChangeListener(authHandle) } }

    private func call(_ action: String, _ values: [String: Any] = [:]) async throws -> [String: Any] {
        guard Auth.auth().currentUser?.uid == uid, let captured = epoch.capture(uid: uid) else { throw CancellationError() }
        var payload = values
        payload["action"] = action
        let response = try await Functions.functions(region: "us-central1")
            .httpsCallable("supportRequests").call(payload)
        guard Auth.auth().currentUser?.uid == uid, epoch.accepts(uid: uid, epoch: captured), !Task.isCancelled else { throw CancellationError() }
        guard let result = response.data as? [String: Any] else { throw URLError(.cannotParseResponse) }
        return result
    }

    func list(queue: Bool, assigned: Bool) async throws -> [SupportRequestItem] {
        let result = try await call(queue ? "queue" : (assigned ? "assigned" : "listMine"))
        guard let rows = result["items"] as? [[String: Any]] else { throw URLError(.cannotParseResponse) }
        return try rows.map { row in
            guard let id = row["id"] as? String, let title = row["title"] as? String,
                  let body = row["body"] as? String, let status = row["status"] as? String,
                  let revision = row["revision"] as? Int, let date = row["createdAt"] as? Double,
                  let live = row["liveRequested"] as? Bool else { throw URLError(.cannotParseResponse) }
            return SupportRequestItem(id: id, title: title, body: body, status: status,
                liveRequested: live, revision: revision, createdAt: Date(timeIntervalSince1970: date / 1000))
        }
    }

    func create(id: String, title: String, body: String, live: Bool) async throws {
        _ = try await call("create", ["id": id, "title": title, "body": body, "liveRequested": live])
    }

    func change(action: String, item: SupportRequestItem, targetUid: String?) async throws {
        var values: [String: Any] = ["id": item.id, "revision": item.revision]
        if let targetUid { values["targetUid"] = targetUid }
        _ = try await call(action, values)
    }

    func messages(id: String, cursor: Int?) async throws -> SupportConversationPage {
        var values: [String: Any] = ["id": id]
        if let cursor { values["cursor"] = cursor }
        let result = try await call("messages", values)
        guard let rows = result["items"] as? [[String: Any]], let status = result["status"] as? String,
              let canSend = result["canSend"] as? Bool else { throw URLError(.cannotParseResponse) }
        let messages = try rows.map { row -> DirectChatMessage in
            guard let id = row["id"] as? String, let text = row["text"] as? String,
                  let own = row["own"] as? Bool, let date = row["sentAt"] as? Double else { throw URLError(.cannotParseResponse) }
            return DirectChatMessage(id: id, text: text, own: own, sentAt: Date(timeIntervalSince1970: date / 1000))
        }
        return SupportConversationPage(messages: messages.reversed(), cursor: result["cursor"] as? Int,
            status: status, canSend: canSend)
    }

    func send(id: String, messageID: String, text: String) async throws {
        _ = try await call("send", ["id": id, "messageID": messageID, "text": text])
    }
}
