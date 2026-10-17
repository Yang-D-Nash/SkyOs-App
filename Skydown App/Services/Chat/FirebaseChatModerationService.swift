import Foundation
import FirebaseAuth
import FirebaseFunctions

@MainActor
final class FirebaseChatModerationService: ChatModerationServing {
    private let uid: String
    private let functions: Functions

    init(uid: String, functions: Functions = Functions.functions(region: "us-central1")) {
        self.uid = uid
        self.functions = functions
    }

    private func call(_ action: String, _ values: [String: Any]) async throws -> [String: Any] {
        guard Auth.auth().currentUser?.uid == uid else { throw CancellationError() }
        var payload = values
        payload["action"] = action
        let result = try await functions.httpsCallable("directChatModeration").call(payload)
        guard Auth.auth().currentUser?.uid == uid, !Task.isCancelled else { throw CancellationError() }
        guard let data = result.data as? [String: Any] else { throw URLError(.cannotParseResponse) }
        return data
    }

    private func decode(_ row: [String: Any]) throws -> ChatReport {
        guard let id = row["id"] as? String, let reason = row["reason"] as? String,
              let status = row["status"] as? String, let date = row["createdAt"] as? Double,
              let revision = row["revision"] as? Int else { throw URLError(.cannotParseResponse) }
        let excerpt = try (row["excerpt"] as? [[String: Any]] ?? []).enumerated().map { index, item in
            guard let text = item["text"] as? String, let time = item["sentAt"] as? Double,
                  let speaker = item["speaker"] as? String else { throw URLError(.cannotParseResponse) }
            return ChatReportExcerpt(id: index, text: text, sentAt: Date(timeIntervalSince1970: time / 1000),
                                     fromReportedContact: speaker == "reported")
        }
        return ChatReport(id: id, reason: reason, status: status, createdAt: Date(timeIntervalSince1970: date / 1000),
                          revision: revision, decision: row["decision"] as? String, note: row["note"] as? String,
                          excerpt: excerpt)
    }

    func reports(cursor: String?) async throws -> DirectChatPage<ChatReport> {
        var payload: [String: Any] = [:]
        if let cursor { payload["cursor"] = cursor }
        let response = try await call("list", payload)
        guard let items = response["items"] as? [[String: Any]] else { throw URLError(.cannotParseResponse) }
        return DirectChatPage(items: try items.map(decode), cursor: response["cursor"] as? String)
    }

    func detail(id: String) async throws -> ChatReport { try decode(await call("detail", ["reportID": id])) }

    func resolve(id: String, revision: Int, decision: String, note: String) async throws {
        _ = try await call("resolve", ["reportID": id, "revision": revision, "decision": decision, "note": note])
    }
}
