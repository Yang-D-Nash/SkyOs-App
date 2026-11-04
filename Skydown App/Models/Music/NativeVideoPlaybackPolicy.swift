/// One current native transport only. No bookmarks, media IO or automatic play decisions.
struct NativeVideoPlaybackPolicy {
    struct Identity: Equatable {
        let id: String
        let sourceURL: String
    }
    struct Ticket: Equatable {
        fileprivate let generation: UInt64
        let identity: Identity
        let restartAtBeginning: Bool
        let startPosition: Double?
    }
    enum Preparation: Equatable { case retain, replace, clear }
    private(set) var identity: Identity?
    private(set) var failed = false
    private(set) var lastKnownPosition: Double?
    private(set) var pendingStartPosition: Double?
    private var completed = false
    private var generation: UInt64 = 0

    mutating func prepare(_ next: Identity?, hasTransport: Bool, transportFailed: Bool = false,
                          explicitRetry: Bool = false) -> Preparation {
        guard let next else { clear(); return .clear }
        if identity == next {
            if transportFailed { failed = true }
            if failed && !explicitRetry { return .retain }
            if !failed && hasTransport { return .retain }
            if !hasTransport && !explicitRetry { return .retain }
        } else {
            lastKnownPosition = nil
            pendingStartPosition = nil
            completed = false
        }
        generation &+= 1
        identity = next; failed = false
        return .replace
    }

    mutating func beginPlayback(recreated: Bool = false) -> Ticket? {
        guard let identity, !failed else { return nil }
        generation &+= 1
        let restart = completed
        completed = false
        let start = restart ? 0 : (pendingStartPosition ?? (recreated ? lastKnownPosition : nil))
        pendingStartPosition = start
        return Ticket(generation: generation, identity: identity, restartAtBeginning: restart, startPosition: start)
    }

    mutating func recordPosition(_ seconds: Double?, failingTransport: Bool = false) {
        guard identity != nil, pendingStartPosition == nil, let seconds, seconds.isFinite, seconds >= 0 else { return }
        if failingTransport && seconds == 0 && (lastKnownPosition ?? 0) > 0 { return }
        lastKnownPosition = seconds
    }

    func accepts(_ ticket: Ticket) -> Bool {
        identity == ticket.identity && generation == ticket.generation && !failed
    }
    func capture() -> Ticket? {
        guard let identity, !failed else { return nil }
        return Ticket(generation: generation, identity: identity, restartAtBeginning: false, startPosition: nil)
    }
    mutating func beginSeek(to seconds: Double) -> Ticket? {
        guard let identity, !failed, seconds.isFinite, seconds >= 0 else { return nil }
        generation &+= 1; pendingStartPosition = seconds; completed = false
        return Ticket(generation: generation, identity: identity, restartAtBeginning: false, startPosition: seconds)
    }
    mutating func finishSeek(_ ticket: Ticket, finished: Bool) -> Bool {
        guard accepts(ticket), finished else { return false }
        pendingStartPosition = nil
        return true
    }
    mutating func pause() { generation &+= 1 }
    mutating func ended(_ ticket: Ticket) -> Bool {
        guard accepts(ticket), pendingStartPosition == nil else { return false }
        generation &+= 1; completed = true; lastKnownPosition = 0
        return true
    }
    mutating func fail(_ ticket: Ticket) -> Bool {
        guard accepts(ticket) else { return false }
        generation &+= 1; failed = true; completed = false
        return true
    }
    mutating func clear() {
        generation &+= 1; identity = nil; failed = false; completed = false; lastKnownPosition = nil; pendingStartPosition = nil
    }
}
