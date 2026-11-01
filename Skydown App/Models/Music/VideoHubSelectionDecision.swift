import Foundation

/// Selection identity is independent of a player's lifetime and of loading/cache emptiness.
struct VideoHubSelectionDecision: Equatable {
    let selectedID: String?
    let isUnavailable: Bool
    let handledInitialSelection: Bool
    let shouldAutoplayInitialSelection: Bool

    static func resolve(selectedID: String?, wasUnavailable: Bool, initialID: String?,
                        handledInitialSelection: Bool, autoplayInitialSelection: Bool,
                        availableIDs: [String], defaultID: String?, isAuthoritative: Bool) -> Self {
        let requested = initialID?.trimmingCharacters(in: .whitespacesAndNewlines)
        if !handledInitialSelection, let requested, !requested.isEmpty {
            let present = availableIDs.contains(requested)
            return .init(selectedID: requested,
                isUnavailable: !present && (isAuthoritative || wasUnavailable),
                handledInitialSelection: isAuthoritative,
                shouldAutoplayInitialSelection: present && isAuthoritative && autoplayInitialSelection)
        }
        if let selectedID {
            let present = availableIDs.contains(selectedID)
            return .init(selectedID: selectedID,
                isUnavailable: isAuthoritative ? !present : wasUnavailable,
                handledInitialSelection: handledInitialSelection,
                shouldAutoplayInitialSelection: false)
        }
        let first = defaultID.flatMap { availableIDs.contains($0) ? $0 : nil } ?? availableIDs.first
        return .init(selectedID: first, isUnavailable: false,
            handledInitialSelection: handledInitialSelection, shouldAutoplayInitialSelection: false)
    }
}
