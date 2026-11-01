import Foundation

/// Actual SDK-free selection policy; does not instantiate a player or database.
@main private struct VideoHubSelectionChecks {
    private static func resolve(_ selected: String? = "chosen", missing: Bool = false,
        request: String? = nil, handled: Bool = true, autoplay: Bool = true,
        ids: [String] = ["other"], authoritative: Bool = true) -> VideoHubSelectionDecision {
        .resolve(selectedID: selected, wasUnavailable: missing, initialID: request,
            handledInitialSelection: handled, autoplayInitialSelection: autoplay,
            availableIDs: ids, defaultID: ids.first, isAuthoritative: authoritative)
    }

    static func main() {
        let empty = resolve(nil, ids: [])
        precondition(empty.selectedID == nil && !empty.isUnavailable && !empty.shouldAutoplayInitialSelection)
        let first = resolve(nil, ids: ["first", "next"])
        precondition(first.selectedID == "first" && !first.shouldAutoplayInitialSelection)
        let reordered = resolve(ids: ["other", "chosen"])
        precondition(reordered.selectedID == "chosen" && !reordered.isUnavailable)
        for ids in [[], ["other"]] as [[String]] {
            let cached = resolve(ids: ids, authoritative: false)
            precondition(cached.selectedID == "chosen" && !cached.isUnavailable)
            let removed = resolve(ids: ids)
            precondition(removed.selectedID == "chosen" && removed.isUnavailable && !removed.shouldAutoplayInitialSelection)
        }
        let staleReappearance = resolve(missing: true, ids: ["chosen"], authoritative: false)
        precondition(staleReappearance.isUnavailable, "A stale cache cannot undo confirmed removal")
        precondition(!resolve(missing: true, ids: ["chosen"]).isUnavailable)
        let cachedRequest = resolve(nil, request: " requested ", handled: false,
                                    ids: ["other", "requested"], authoritative: false)
        precondition(cachedRequest.selectedID == "requested" && !cachedRequest.handledInitialSelection && !cachedRequest.shouldAutoplayInitialSelection)
        let confirmedRequest = resolve(cachedRequest.selectedID, request: "requested", handled: false,
                                       ids: ["other", "requested"])
        precondition(confirmedRequest.selectedID == "requested" && confirmedRequest.handledInitialSelection && confirmedRequest.shouldAutoplayInitialSelection)
        let repeatRequest = resolve(confirmedRequest.selectedID, request: "requested", ids: ["requested"])
        precondition(!repeatRequest.shouldAutoplayInitialSelection)
        let missingRequest = resolve(nil, request: "requested", handled: false)
        precondition(missingRequest.selectedID == "requested" && missingRequest.isUnavailable && missingRequest.handledInitialSelection && !missingRequest.shouldAutoplayInitialSelection)
        let laterReturn = resolve("requested", missing: true, request: "requested", ids: ["requested"])
        precondition(!laterReturn.isUnavailable && !laterReturn.shouldAutoplayInitialSelection)
        for request in [nil, "", " \n "] as [String?] {
            precondition(resolve(nil, request: request, handled: false).selectedID == "other")
        }
        let noAutoplay = resolve(nil, request: "requested", handled: false, autoplay: false, ids: ["requested"])
        precondition(!noAutoplay.shouldAutoplayInitialSelection)
        print("PASS: VideoHub production selection — default/reorder, cached uncertainty, confirmed removal, stale reappearance, deep-link autoplay once, missing/blank requests. No native gestures or SDK calls tested.")
    }
}
