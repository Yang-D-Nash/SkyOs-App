import Foundation
import FirebaseAuth
import FirebaseFunctions

@MainActor
final class FirebaseSupportRequestService: SupportRequestServing {
    private let uid: String
    init(uid: String) { self.uid = uid }

    private func call(_ action: String, _ values: [String: Any] = [:]) async throws -> [String: Any] {
        guard Auth.auth().currentUser?.uid == uid else { throw CancellationError() }
        var payload = values
        payload["action"] = action
        let response = try await Functions.functions(region: "us-central1")
            .httpsCallable("supportRequests").call(payload)
        guard Auth.auth().currentUser?.uid == uid, !Task.isCancelled else { throw CancellationError() }
        guard let result = response.data as? [String: Any] else { throw URLError(.cannotParseResponse) }
        return result
    }

    func list(queue: Bool) async throws -> [SupportRequestItem] {
        let result = try await call(queue ? "queue" : "listMine")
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
}
