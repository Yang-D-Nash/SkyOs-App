import Foundation

struct AppNotificationItem: Identifiable {
    let id: String
    let title: String
    let body: String
    let category: String
    let reference: String
    let createdAt: Date
    var read: Bool
}
struct AppNotificationPage {
    let items: [AppNotificationItem]
    let preferences: [String: Bool]
    let revision: Int
    let enabled: Bool
    let before: String?
}
struct AppNotificationTarget {
    let type: String
    let reference: String
    let chat: DirectChatSummary?
    var support: SupportRequestItem? = nil
}
@MainActor
protocol AppNotificationServing {
    func load(before: String?) async throws -> AppNotificationPage
    func save(preferences: [String: Bool], revision: Int) async throws -> Int
    func resolve(id: String) async throws -> AppNotificationTarget
    func markRead(id: String) async throws
}
