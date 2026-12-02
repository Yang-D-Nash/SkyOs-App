/// Read-only orientation, never permission to advance or proof of external production.
struct FulfillmentJourneyPresentation {
    enum Cue: String { case saved, draft, neutral }
    static let stages = ["preparing", "ordered", "shipped", "completed"]
    let saved: String?
    let draft: String
    let loaded: Bool

    func cue(for stage: String) -> Cue {
        guard Self.stages.contains(stage) else { return .neutral }
        if stage == saved { return .saved }
        if loaded && stage == draft { return .draft }
        return .neutral
    }

    var guidance: String {
        guard loaded else { return "unavailable" }
        guard Self.stages.contains(draft), let saved, Self.stages.contains(saved) else { return "unknown" }
        return draft
    }
}
