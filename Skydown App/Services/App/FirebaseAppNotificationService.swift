import Foundation
import FirebaseAuth
import FirebaseFunctions

@MainActor
final class FirebaseAppNotificationService: AppNotificationServing {
    private let uid: String
    init(uid: String) { self.uid = uid }
    private func call(_ action: String, _ values: [String: Any] = [:]) async throws -> [String: Any] {
        guard Auth.auth().currentUser?.uid == uid else { throw CancellationError() }
        var payload = values; payload["action"] = action; payload["uid"] = uid
        do {
            let result = try await Functions.functions(region: "us-central1").invokeCallable("notificationsV1", payload: payload)
            guard Auth.auth().currentUser?.uid == uid else { throw CancellationError() }
            return result.data as? [String: Any] ?? [:]
        } catch is CancellationError { throw CancellationError() }
        catch {
            guard Auth.auth().currentUser?.uid == uid else { throw CancellationError() }
            let value = error as NSError
            let code = value.domain == FunctionsErrorDomain ? FunctionsErrorCode(rawValue: value.code) : nil
            let message: String
            switch code {
            case .aborted: message = "Einstellungen wurden inzwischen geändert. Bitte neu laden."
            case .resourceExhausted: message = "Das Nutzungs- oder Gerätelimit ist erreicht. Bitte später erneut versuchen."
            case .notFound where action == "resolve": message = "Dieses Ziel ist nicht mehr verfügbar oder gehört nicht zu deinem Konto."
            case .permissionDenied, .unauthenticated: message = "Diese Benachrichtigung ist für dein Konto nicht verfügbar. Bitte erneut anmelden."
            case .notFound, .unimplemented: message = "Der Benachrichtigungsdienst muss erst serverseitig bereitgestellt werden."
            default: message = "Benachrichtigungen sind momentan nicht erreichbar. Bitte später erneut versuchen."
            }
            throw NSError(domain: "Notifications", code: 1, userInfo: [NSLocalizedDescriptionKey:
                message])
        }
    }
    func load(before: String?) async throws -> AppNotificationPage {
        let data = try await call("load", before.map { ["before": $0] } ?? [:])
        let items = (data["items"] as? [[String: Any]] ?? []).compactMap { row -> AppNotificationItem? in
            guard let id = row["id"] as? String, let title = row["title"] as? String, let body = row["body"] as? String,
                  let category = row["category"] as? String, let reference = row["reference"] as? String,
                  let time = row["createdAt"] as? NSNumber else { return nil }
            return AppNotificationItem(id: id, title: title, body: body, category: category, reference: reference,
                createdAt: Date(timeIntervalSince1970: time.doubleValue / 1000), read: row["read"] as? Bool ?? false)
        }
        return AppNotificationPage(items: items, preferences: data["preferences"] as? [String: Bool] ?? [:],
            revision: (data["revision"] as? NSNumber)?.intValue ?? 0, enabled: data["enabled"] as? Bool ?? false, before: data["before"] as? String)
    }
    func save(preferences: [String: Bool], revision: Int) async throws -> Int {
        let data = try await call("save", ["preferences": preferences, "revision": revision])
        guard let value = data["revision"] as? NSNumber else { throw URLError(.cannotParseResponse) }
        return value.intValue
    }
    func resolve(id: String) async throws -> AppNotificationTarget {
        let result = try await call("resolve", ["eventId": id])
        guard let target = result["target"] as? [String: Any], let type = target["type"] as? String,
              ["chat", "order", "support"].contains(type), let ref = target["reference"] as? String else { throw URLError(.cannotParseResponse) }
        var chat: DirectChatSummary?
        if let value = target["chat"] as? [String: Any], let peer = value["peer"] as? [String: Any],
           let name = peer["name"] as? String, let handle = peer["handle"] as? String,
           let status = value["status"] as? String {
            chat = DirectChatSummary(id: ref, peer: DirectChatProfile(handle: handle, name: name), status: status,
                incoming: value["incoming"] as? Bool ?? false, updatedAt: Date(timeIntervalSince1970: ((value["updatedAt"] as? NSNumber)?.doubleValue ?? 0) / 1000))
        }
        var support: SupportRequestItem?
        if let value = target["support"] as? [String: Any], let title = value["title"] as? String,
           let body = value["body"] as? String, let status = value["status"] as? String {
            support = SupportRequestItem(id: ref, title: title, body: body, status: status,
                liveRequested: value["liveRequested"] as? Bool ?? false, revision: (value["revision"] as? NSNumber)?.intValue ?? 0,
                createdAt: Date(timeIntervalSince1970: ((value["createdAt"] as? NSNumber)?.doubleValue ?? 0) / 1000))
        }
        return AppNotificationTarget(type: type, reference: ref, chat: chat, support: support)
    }
    func markRead(id: String) async throws { _ = try await call("read", ["eventId": id]) }
}
