// Actual read-only policy, fictional statuses only. No UI or SDK initialization.
@main struct FulfillmentJourneyChecks {
    static func main() {
        let stages = ["preparing", "ordered", "shipped", "completed"]
        let drafts = stages + ["", "legacy"]
        let savedValues: [String?] = [nil] + drafts.map { Optional($0) }
        var count = 0
        for saved in savedValues {
            for draft in drafts {
                for loaded in [false, true] {
                    let subject = FulfillmentJourneyPresentation(saved: saved, draft: draft, loaded: loaded)
                    for stage in drafts {
                        let expected: FulfillmentJourneyPresentation.Cue = !stages.contains(stage) ? .neutral
                            : stage == saved ? .saved : loaded && stage == draft ? .draft : .neutral
                        precondition(subject.cue(for: stage) == expected)
                        count += 1
                    }
                    let expected = !loaded ? "unavailable" : stages.contains(draft) && stages.contains(saved ?? "") ? draft : "unknown"
                    precondition(subject.guidance == expected)
                    count += 1
                }
            }
        }
        precondition(FulfillmentJourneyPresentation.stages == stages)
        count += 1
        print("Fulfillment journey: \(count) assertions passed (memory-only).")
    }
}
