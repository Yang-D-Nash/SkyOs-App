// Production presentation policy only: no SwiftUI, Lottie player, provider calls or live data.
@main struct AIReplyActivityPresentationChecks {
    typealias Activity = AIReplyActivityPresentation
    static func main() {
        let expected: [Activity] = [.hidden, .hidden, .hidden, .hidden, .hidden, .hidden, .hidden, .hidden,
            .hidden, .recorded, .hidden, .recorded, .waiting, .waiting, .partial, .waiting]
        for (flags, value) in expected.enumerated() {
            let actual = Activity.resolve(assistant: flags & 8 != 0, streaming: flags & 4 != 0,
                hasText: flags & 2 != 0, progressRecord: flags & 1 != 0)
            precondition(actual == value, "flags=\(flags)")
            precondition(actual.animates == (value == .waiting))
            precondition(actual.isPlaceholder == (value == .waiting || value == .recorded))
        }
        let sequence: [Activity] = [
            .resolve(assistant: true, streaming: true, hasText: false, progressRecord: false),
            .resolve(assistant: true, streaming: true, hasText: true, progressRecord: false),
            .resolve(assistant: true, streaming: false, hasText: true, progressRecord: false),
        ]
        precondition(sequence == [.waiting, .partial, .hidden])
        let restored = Activity.resolve(assistant: true, streaming: false, hasText: false, progressRecord: true)
        precondition(restored == .recorded && !restored.animates)
        precondition(Activity.resolve(assistant: false, streaming: true, hasText: false, progressRecord: true) == .hidden)
        print("AI reply activity: 16 flag combinations, placeholder/activity gates, stream-to-text-to-end and restored progress passed. No native player/provider acceptance.")
    }
}
