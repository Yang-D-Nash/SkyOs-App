@main
@MainActor
enum GodaiTimingProbe {
    static func main() {
        let origin = ContinuousClock().now
        var ms = 0
        var rows: [String] = []
        func timer(streaming: Bool) -> GodaiTextDebugTiming {
            ms = 0
            return GodaiTextDebugTiming(
                streaming: streaming,
                now: { origin.advanced(by: .milliseconds(ms)) },
                record: { rows.append($0) }
            )
        }

        let stream = timer(streaming: true)
        ms = 5; stream.markFeedback()
        ms = 80; stream.markFirstText(source: .delta)
        ms = 110; stream.markFirstText(source: .delta)
        ms = 140; stream.markFirstText(source: .final)
        ms = 150; stream.finish(.completed)

        let complete = timer(streaming: false)
        ms = 5; complete.markFeedback()
        ms = 110; complete.markFirstText(source: .final)
        ms = 125; complete.finish(.completed)

        let cancelled = timer(streaming: true)
        ms = 5; cancelled.markFeedback()
        ms = 45; cancelled.finish(.cancelled)
        ms = 75
        cancelled.markFeedback()
        cancelled.markFirstText(source: .delta)
        cancelled.finish(.completed)

        let expected = [
            "scope=view_model delivery=stream feedback_ms=5 first_text_ms=80 first_source=delta total_ms=150 outcome=completed",
            "scope=view_model delivery=complete feedback_ms=5 first_text_ms=110 first_source=final total_ms=125 outcome=completed",
            "scope=view_model delivery=stream feedback_ms=5 first_text_ms=- first_source=none total_ms=45 outcome=cancelled",
        ]
        precondition(rows == expected, "Unexpected iOS Godai timing contract")
        rows.forEach { print($0) }
    }
}
