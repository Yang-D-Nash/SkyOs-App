import Foundation

// SDK-free local state checks. Compile together with the real production sources.
@main
struct BotComposerTransitionChecks {
    static func main() {
        let phases: [BotInteractionPhase] = [.idle, .typing, .sending, .streaming, .complete,
            .degraded, .blocked, .retryable, .faqAnswer, .toolPending, .ownerDiagnostic]
        for phase in phases {
            precondition(phase.presentsCompletedAnswer == (phase == .complete || phase == .faqAnswer))
            let rejected = phase == .blocked || phase == .retryable
            precondition(phase.draftAfterResponse(current: "", submitted: "submitted") == (rejected ? "submitted" : ""))
            precondition(phase.draftAfterResponse(current: " \n\t", submitted: "submitted") == (rejected ? "submitted" : " \n\t"))
            precondition(phase.draftAfterResponse(current: "newer text", submitted: "submitted") == "newer text")
        }
        // Home/media sheet routing: do not lose queued destinations or reopen duplicates.
        var routes = SkydownQueuedPresentation<String>()
        routes.request("artist")
        precondition(routes.activeItem == "artist")
        routes.request("artist")
        precondition(routes.activeItem == "artist")
        routes.request("video")
        precondition(routes.activeItem == nil)
        routes.updatePresentedItem(nil)
        precondition(routes.activeItem == "video")
        routes.updatePresentedItem(nil)
        precondition(routes.activeItem == nil)
        print("11 Bot phases, draft preservation/recovery matrix and Home/media queue transitions passed; no app, network or provider calls.")
    }
}
