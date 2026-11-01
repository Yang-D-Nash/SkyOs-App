import Foundation
import FirebaseFunctions

@MainActor
final class FirebaseChatOperationsService: ChatOperationsServing {
    private let access: FirebaseOwnerAccessBinding
    init(uid: String) { access = FirebaseOwnerAccessBinding(uid: uid) }
    func setAccessChangeHandler(_ handler: (() -> Void)?) { access.onChange = handler }

    func perform(action: String, revision: Int?, policy: [String: Int]?, note: String?) async throws -> ChatOperationsSnapshot {
        let captured = try access.capture()
        var data: [String: Any] = ["action": action]
        if let revision { data["revision"] = revision }
        if let policy { data["policy"] = policy }
        if let note { data["note"] = note }
        let result: HTTPSCallableResult
        do { result = try await Functions.functions(region: "us-central1").httpsCallable("directChatOperations").call(data) }
        catch { try access.rethrowFailure(error, captured: captured) }
        try access.validate(captured)
        guard let row = result.data as? [String: Any], let revision = row["revision"] as? Int,
              let enabled = row["enabled"] as? Bool, let moderation = row["moderationReady"] as? Bool,
              let deletion = row["deletionReady"] as? Bool, let lockdown = row["lockdown"] as? Bool,
              let day = row["day"] as? String, let observed = row["observedAt"] as? Double,
              let rawPolicy = row["policy"] as? [String: Any] else { throw URLError(.cannotParseResponse) }
        var policy: [String: Int] = [:]
        for key in ["dailyActions", "dailySendAttempts", "perUserDailyActions", "perUserDailySendAttempts"] {
            if let value = rawPolicy[key] as? Int, value > 0 { policy[key] = value }
        }
        return ChatOperationsSnapshot(revision: revision, enabled: enabled, moderationReady: moderation,
            deletionReady: deletion, lockdown: lockdown, policy: policy, day: day,
            actions: row["actions"] as? Int, sendAttempts: row["sendAttempts"] as? Int,
            observedAt: Date(timeIntervalSince1970: observed / 1000))
    }
}
