import Foundation
#if canImport(FirebaseAnalytics)
import FirebaseAnalytics
#endif
#if canImport(FirebaseFunctions)
import FirebaseFunctions
#endif

struct MembershipAnalyticsTracker {
    /// Only the membership funnel is mirrored to the server (owner dashboard); every event still
    /// goes to Firebase Analytics. App start, onboarding and signup events cost a function call and a
    /// Firestore write each without feeding the dashboard.
    static let serverMirroredEvents: Set<String> = [
        "membership_open", "membership_reason", "plan_selected", "annual_toggle_changed",
        "purchase_started", "purchase_success", "purchase_cancelled", "restore_success",
        "upgrade_after_warning", "upgrade_after_deny"
    ]

    func track(
        _ event: String,
        platform: String = "ios",
        reason: String? = nil,
        plan: String? = nil,
        annual: Bool? = nil,
        surface: String? = nil,
        currentPlan: String? = nil
    ) {
#if canImport(FirebaseAnalytics)
        var payload: [String: Any] = ["platform": platform]
        if let reason { payload["reason"] = reason }
        if let plan { payload["plan"] = plan }
        if let annual { payload["annual"] = annual ? "true" : "false" }
        if let surface { payload["surface"] = surface }
        if let currentPlan { payload["currentPlan"] = currentPlan }
        Analytics.logEvent(event, parameters: payload)
#endif
#if canImport(FirebaseFunctions)
        guard Self.serverMirroredEvents.contains(event) else { return }
        var mirrorPayload: [String: Any] = [
            "eventName": event,
            "platform": platform
        ]
        if let reason { mirrorPayload["reason"] = reason }
        if let plan { mirrorPayload["plan"] = plan }
        if let annual { mirrorPayload["annual"] = annual }
        if let surface { mirrorPayload["surface"] = surface }
        if let currentPlan { mirrorPayload["currentPlan"] = currentPlan }
        Task {
            do {
                _ = try await Functions.functions(region: "us-central1")
                    .httpsCallable("recordAiMembershipEvent")
                    .call(mirrorPayload)
            } catch {
                // Keep analytics fire-and-forget; failures should not impact caller flow.
            }
        }
#endif
    }
}
