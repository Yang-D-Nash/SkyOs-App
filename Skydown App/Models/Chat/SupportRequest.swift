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
    func list(queue: Bool) async throws -> [SupportRequestItem]
    func create(id: String, title: String, body: String, live: Bool) async throws
    func change(action: String, item: SupportRequestItem, targetUid: String?) async throws
}
