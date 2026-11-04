// Actual presentation decisions, without SwiftUI, Lottie, accounts, requests or IO.
@main struct AIRequestNoticePresentationChecks {
    typealias Notice = AIRequestNoticePresentation

    static func main() {
        let expected: [Notice.Activity] = [.staticMark, .guidance, .attention, .attention,
            .staticMark, .guidance, .attention, .attention, .pending, .guidance, .attention, .attention,
            .pending, .guidance, .attention, .attention]
        for (flags, activity) in expected.enumerated() {
            let notice = Notice.resolve(loading: flags & 8 != 0, warning: flags & 4 != 0,
                failed: flags & 2 != 0, needsApproval: flags & 1 != 0)
            precondition(notice.activity == activity, "flags=\(flags)")
            precondition(notice.allowsDetailsCollapse == (flags == 8), "critical text hidden: flags=\(flags)")
        }
        let result = Notice.resolve(loading: false, warning: false, failed: false, needsApproval: false)
        precondition(result.activity == .staticMark && !result.allowsDetailsCollapse)
        let reconnect = Notice.resolve(loading: false, warning: true, failed: false, needsApproval: false)
        precondition(reconnect.activity == .staticMark && !reconnect.allowsDetailsCollapse)
        print("AI request notice: 16 cue/disclosure cases plus result/reconnect information passed. No native UI, phase-key remount or renderer acceptance.")
    }
}
