/// SDK-free permission for one decorative entrance, never navigation or feature state.
struct SkydownSceneEntranceSequence<Trigger: Equatable> {
    struct Ticket: Equatable {
        fileprivate let revision: UInt64
        let initial: Bool
    }
    private var revision: UInt64 = 0
    private var seen = false
    private var lastTrigger: Trigger?
    private var allowed = false

    mutating func begin(trigger: Trigger, active: Bool, reduceMotion: Bool) -> Ticket? {
        revision &+= 1
        let initial = !seen
        let changed = initial || lastTrigger != trigger
        seen = true
        lastTrigger = trigger
        allowed = active && !reduceMotion && changed
        return allowed ? Ticket(revision: revision, initial: initial) : nil
    }

    func accepts(_ ticket: Ticket) -> Bool { allowed && ticket.revision == revision }
    mutating func cancel() { revision &+= 1; allowed = false }
}
