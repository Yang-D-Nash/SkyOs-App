import Foundation
import FirebaseAuth
import FirebaseFunctions

/// Account-bound transport. No document listeners, directory enumeration or message cache.
@MainActor
final class FirebaseDirectChatService: DirectChatServing {
    private let uid: String
    private let functions: Functions
    private let accountEpoch: DirectChatAccountEpoch
    private var authHandle: AuthStateDidChangeListenerHandle?
    private var accountChangeHandler: (() -> Void)?
    func setAccountChangeHandler(_ handler: (() -> Void)?) { accountChangeHandler = handler }

    private let profileCache: DirectChatProfileCache

    init(uid: String, functions: Functions = Functions.functions(region: "us-central1")) {
        self.uid = uid
        self.functions = functions
        profileCache = DirectChatProfileCache(uid: uid)
        let epoch = DirectChatAccountEpoch(uid: Auth.auth().currentUser?.uid)
        accountEpoch = epoch
        authHandle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            if epoch.observe(uid: user?.uid) {
                Task { @MainActor [weak self] in self?.accountChangeHandler?() }
            }
        }
    }

    deinit { if let authHandle { Auth.auth().removeStateDidChangeListener(authHandle) } }

    private func call(_ action: String, _ values: [String: Any] = [:]) async throws -> [String: Any] {
        guard Auth.auth().currentUser?.uid == uid, let epoch = accountEpoch.capture(uid: uid) else { throw CancellationError() }
        var payload = values
        payload["action"] = action
        let result: HTTPSCallableResult
        do {
            result = try await functions.httpsCallable("directChat").call(payload)
        } catch {
            guard Auth.auth().currentUser?.uid == uid, accountEpoch.accepts(uid: uid, epoch: epoch), !Task.isCancelled else { throw CancellationError() }
            throw presentationError(error, action: action)
        }
        guard Auth.auth().currentUser?.uid == uid, accountEpoch.accepts(uid: uid, epoch: epoch), !Task.isCancelled else { throw CancellationError() }
        guard let data = result.data as? [String: Any] else { throw URLError(.cannotParseResponse) }
        return data
    }

    /// A missing callable is not a missing conversation. Preserve that distinction.
    private func presentationError(_ error: Error, action: String) -> Error {
        let value = error as NSError
        guard value.domain == FunctionsErrorDomain,
              let code = FunctionsErrorCode(rawValue: value.code) else { return error }
        let message: String
        switch code {
        case .notFound where action == "request":
            message = "Dieser Chatname wurde nicht gefunden. Bitte prüfe die Schreibweise mit deinem Kontakt."
        case .notFound, .unimplemented:
            message = "Der Chatdienst ist noch nicht erreichbar. Bitte versuche es nach der Bereitstellung erneut."
        case .unavailable:
            message = "Chats sind momentan nicht verfügbar. Bitte versuche es später erneut."
        case .unauthenticated where Auth.auth().currentUser != nil:
            // Angemeldet und trotzdem abgewiesen: Die App-Bestätigung (App Check) fehlt, nicht die Anmeldung.
            message = "Die App konnte beim Chatdienst nicht bestätigt werden. Bitte versuche es gleich erneut. Hilft das nicht, aktualisiere die App."
        case .unauthenticated:
            message = "Bitte melde dich erneut an, um deine Chats zu öffnen."
        case .permissionDenied:
            message = "Diese Chataktion ist für dein Konto momentan nicht erlaubt."
        case .resourceExhausted:
            message = "Das Chatlimit wurde erreicht. Bitte versuche es später erneut."
        case .deadlineExceeded:
            message = "Der Chatdienst antwortet gerade nicht. Bitte versuche es erneut."
        default:
            return error
        }
        return ChatServicePresentationError(message: message)
    }

    private func profile(_ data: [String: Any]) throws -> DirectChatProfile {
        guard let handle = data["handle"] as? String, let name = data["name"] as? String else {
            throw URLError(.cannotParseResponse)
        }
        return DirectChatProfile(handle: handle, name: name, disabled: data["disabled"] as? Bool ?? false)
    }

    func cachedProfile() -> DirectChatProfile? { profileCache.load() }

    func profile() async throws -> DirectChatProfile? {
        let result = try await call("profile")
        let loaded = try (result["profile"] as? [String: Any]).map(profile)
        profileCache.save(loaded)
        return loaded
    }

    func setup(handle: String, name: String) async throws {
        _ = try await call("setup", ["handle": handle, "name": name])
    }

    func inbox(cursor: String?) async throws -> DirectChatPage<DirectChatSummary> {
        var payload: [String: Any] = [:]
        if let cursor { payload["cursor"] = cursor }
        let result = try await call("inbox", payload)
        guard let rows = result["items"] as? [[String: Any]] else { throw URLError(.cannotParseResponse) }
        let items = try rows.map { row -> DirectChatSummary in
            guard let id = row["id"] as? String, let peer = row["peer"] as? [String: Any],
                  let status = row["status"] as? String, let date = row["updatedAt"] as? Double else {
                throw URLError(.cannotParseResponse)
            }
            return DirectChatSummary(id: id, peer: try profile(peer), status: status,
                                     incoming: row["incoming"] as? Bool ?? false,
                                     updatedAt: Date(timeIntervalSince1970: date / 1000))
        }
        return DirectChatPage(items: items, cursor: result["cursor"] as? String)
    }

    func request(handle: String) async throws { _ = try await call("request", ["handle": handle]) }

    func messages(chatID: String, cursor: String?) async throws -> DirectChatPage<DirectChatMessage> {
        var payload: [String: Any] = ["chatID": chatID]
        if let cursor, let value = Int(cursor) { payload["cursor"] = value }
        let result = try await call("messages", payload)
        guard let rows = result["items"] as? [[String: Any]] else { throw URLError(.cannotParseResponse) }
        let items = try rows.map { row -> DirectChatMessage in
            guard let id = row["id"] as? String, let text = row["text"] as? String,
                  let own = row["own"] as? Bool, let date = row["sentAt"] as? Double else {
                throw URLError(.cannotParseResponse)
            }
            return DirectChatMessage(id: id, text: text, own: own, sentAt: Date(timeIntervalSince1970: date / 1000))
        }
        let next = (result["cursor"] as? NSNumber).map { $0.stringValue }
        return DirectChatPage(items: items.reversed(), cursor: next)
    }

    func send(chatID: String, text: String, messageID: String) async throws -> String {
        _ = try await call("send", ["chatID": chatID, "text": text, "messageID": messageID])
        return "\(uid)_\(messageID)"
    }

    func act(_ action: String, chatID: String, reason: String?) async throws {
        var payload: [String: Any] = ["chatID": chatID]
        if let reason { payload["reason"] = reason }
        _ = try await call(action, payload)
    }
}

private struct ChatServicePresentationError: LocalizedError {
    let message: String
    var errorDescription: String? { message }
}
