import Foundation

struct ChatReport: Identifiable {
    let id: String
    let reason: String
    let status: String
    let createdAt: Date
    let revision: Int
    let decision: String?
    let note: String?
    let excerpt: [ChatReportExcerpt]
}

struct ChatReportExcerpt: Identifiable {
    let id: Int
    let text: String
    let sentAt: Date
    let fromReportedContact: Bool
}

@MainActor
protocol ChatModerationServing {
    func reports(cursor: String?) async throws -> DirectChatPage<ChatReport>
    func detail(id: String) async throws -> ChatReport
    func resolve(id: String, revision: Int, decision: String, note: String) async throws
}
