/// Local viewport hint, not an unread count, receipt, or persistent synchronization marker.
struct DirectChatTimelinePosition {
    private var tailID: String?
    private(set) var hasNewMessages = false

    mutating func reachedLatest() { hasNewMessages = false }

    mutating func update(_ messages: [DirectChatMessage], followingLatest: Bool, sending: Bool, searching: Bool) -> Bool {
        guard let latest = messages.last else { tailID = nil; hasNewMessages = false; return false }
        let previous = tailID
        tailID = latest.id
        if followingLatest && !searching { hasNewMessages = false }
        guard previous != latest.id else { return false }
        let shouldScroll = previous == nil || (!searching && (followingLatest || (sending && latest.own)))
        if shouldScroll { hasNewMessages = false; return true }
        if let index = messages.firstIndex(where: { $0.id == previous }),
           messages.dropFirst(index + 1).contains(where: { !$0.own }) { hasNewMessages = true }
        return false
    }
}
