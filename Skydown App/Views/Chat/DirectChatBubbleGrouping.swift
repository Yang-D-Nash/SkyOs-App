import Foundation

/// Presentation-only grouping: consecutive messages of one sender within a short window read as one thought.
enum DirectChatBubbleGrouping {
    static let window: TimeInterval = 180

    static func joins(_ earlier: DirectChatMessage?, _ later: DirectChatMessage?) -> Bool {
        guard let earlier, let later else { return false }
        return earlier.own == later.own
            && later.sentAt.timeIntervalSince(earlier.sentAt) < window
            && Calendar.current.isDate(earlier.sentAt, inSameDayAs: later.sentAt)
    }
}
