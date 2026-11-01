import Foundation

struct SupportRequestItem: Identifiable {
    let id: String
    let title: String
    let body: String
    let status: String
    let liveRequested: Bool
    let revision: Int
    let createdAt: Date

    var statusLabel: String {
        switch status {
        case "requested": return "Eingegangen"
        case "assigned": return "Zugewiesen"
        case "in_progress": return "In Bearbeitung"
        case "closed": return "Geschlossen"
        default: return "Status unbekannt"
        }
    }
}

@MainActor
protocol SupportRequestServing {
    func setAccountChangeHandler(_ handler: (() -> Void)?)
    func list(queue: Bool, assigned: Bool) async throws -> [SupportRequestItem]
    func create(id: String, title: String, body: String, live: Bool) async throws
    func change(action: String, item: SupportRequestItem, targetUid: String?) async throws
}

struct SupportConversationPage {
    let messages: [DirectChatMessage]
    let cursor: Int?
    let status: String
    let canSend: Bool
}

@MainActor
protocol SupportConversationServing {
    func setAccountChangeHandler(_ handler: (() -> Void)?)
    func messages(id: String, cursor: Int?) async throws -> SupportConversationPage
    func send(id: String, messageID: String, text: String) async throws
}

extension SupportRequestServing { func setAccountChangeHandler(_ handler: (() -> Void)?) {} }
extension SupportConversationServing { func setAccountChangeHandler(_ handler: (() -> Void)?) {} }
