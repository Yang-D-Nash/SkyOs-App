/// Pure notice decisions; no feature requests, saved actions or billing state are changed.
struct AIRequestNoticePresentation: Equatable {
    enum Activity: Equatable { case pending, guidance, attention, staticMark }
    let activity: Activity
    let allowsDetailsCollapse: Bool

    static func resolve(loading: Bool, warning: Bool, failed: Bool, needsApproval: Bool) -> Self {
        let activity: Activity = failed ? .attention : needsApproval ? .guidance : loading ? .pending : .staticMark
        return .init(activity: activity,
                     allowsDetailsCollapse: loading && !warning && !failed && !needsApproval)
    }
}
