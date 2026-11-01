import Foundation

struct ChatOperationsSnapshot {
    let revision: Int
    let enabled: Bool
    let moderationReady: Bool
    let deletionReady: Bool
    let lockdown: Bool
    let policy: [String: Int]
    let day: String
    let actions: Int?
    let sendAttempts: Int?
    let observedAt: Date
}

@MainActor
protocol ChatOperationsServing {
    func setAccessChangeHandler(_ handler: (() -> Void)?)
    func perform(action: String, revision: Int?, policy: [String: Int]?, note: String?) async throws -> ChatOperationsSnapshot
}
extension ChatOperationsServing { func setAccessChangeHandler(_ handler: (() -> Void)?) {} }
