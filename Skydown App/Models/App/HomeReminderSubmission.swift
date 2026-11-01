import Foundation

struct HomeReminderSubmission: Equatable, Sendable {
    let title: String
    let dueAt: Date
    let id: String
    let timezone: String

    init(title: String, dueAt: Date, id: String, timezone: String = TimeZone.current.identifier) {
        self.title = title; self.dueAt = dueAt; self.id = id; self.timezone = timezone
    }

    static func next(title: String, dueAt: Date, previous: Self?) -> Self {
        let normalized = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if let previous, previous.title == normalized, previous.dueAt == dueAt { return previous }
        return Self(title: normalized, dueAt: dueAt, id: UUID().uuidString)
    }
}
