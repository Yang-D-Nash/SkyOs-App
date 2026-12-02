@main struct YouTubePlayerPresentationChecks {
    static func main() {
        var assertions = 0
        for loading in [false, true] {
            for slow in [false, true] {
                for failed in [false, true] {
                    let state = YouTubePlayerLoadPresentation.resolve(loading: loading, slow: slow, failed: failed)
                    let expected: YouTubePlayerLoadPresentation = failed ? .failed : (!loading ? .ready : (slow ? .slow : .loading))
                    precondition(state == expected)
                    precondition(state.showsRecovery == (failed || (loading && slow)))
                    assertions += 2
                }
            }
        }
        precondition(YouTubePlayerLoadPresentation.resolve(loading: true, slow: false, failed: false) == .loading)
        precondition(YouTubePlayerLoadPresentation.resolve(loading: false, slow: true, failed: false) == .ready)
        print("YouTube load presentation: 8 flag combinations / \(assertions + 2) assertions passed. No player, clock or network.")
    }
}
