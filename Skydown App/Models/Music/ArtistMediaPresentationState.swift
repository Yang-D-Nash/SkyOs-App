/// UIKit dismissal is asynchronous. Retain its event ID until completion without retaining media IO.
struct ArtistMediaPresentationState {
    private var handoff = ArtistMediaHandoffState()
    private(set) var presentationID: String?
    var active: ArtistMediaHandoff? { handoff.active }

    mutating func open(requestID: String, sourceVideoID: String, credit: String, pageID: String,
                       pages: [ArtistPage]) -> Bool {
        guard presentationID == nil, handoff.open(requestID: requestID, sourceVideoID: sourceVideoID,
            credit: credit, pageID: pageID, pages: pages) else { return false }
        presentationID = requestID
        return true
    }

    @discardableResult
    mutating func close(requestID: String) -> Bool { handoff.close(requestID: requestID) }

    @discardableResult
    mutating func finishDismissal(requestID: String?) -> Bool {
        guard let requestID, presentationID == requestID else { return false }
        handoff.close(requestID: requestID)
        presentationID = nil
        return true
    }

    /// Context/disposal reset cannot depend on a platform dismissal callback ever arriving.
    @discardableResult
    mutating func reset() -> String? {
        let previous = presentationID
        handoff.reset()
        presentationID = nil
        return previous
    }
}
