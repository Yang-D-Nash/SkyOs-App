import Foundation

/// Runs the production presentation policy, not a Button/gesture or live request substitute.
@main
private struct ActionPhaseChecks {
    static func main() {
        for enabled in [false, true] {
            for loading in [false, true] {
                let phase = SkydownActionPhase(isEnabled: enabled, isLoading: loading)
                precondition(phase.canActivate == (enabled && !loading))
                precondition(phase.preservesIntentAppearance == (enabled || loading))
                precondition(phase == (loading ? .busy : (enabled ? .ready : .unavailable)))
            }
        }
        let ready = SkydownActionPhase(isEnabled: true, isLoading: false)
        for phase in [ready, .busy, .busy, .unavailable, .ready] {
            precondition(phase.canActivate == (phase == .ready), "Only the current ready phase may activate")
        }
        precondition(SkydownActionTokens.minimumTarget == 48)
        precondition(SkydownActionTokens.indicatorSize == 20)
        precondition(SkydownActionTokens.labelUsesWhite(red: 0, green: 0, blue: 0))
        precondition(!SkydownActionTokens.labelUsesWhite(red: 1, green: 1, blue: 1))
        precondition(SkydownActionTokens.labelUsesWhite(red: 0, green: 0, blue: 1))
        precondition(!SkydownActionTokens.labelUsesWhite(red: 1, green: 1, blue: 0))
        var colors = 0
        for red in stride(from: 0, through: 255, by: 17) {
            for green in stride(from: 0, through: 255, by: 17) {
                for blue in stride(from: 0, through: 255, by: 17) {
                    let rgb = [red, green, blue].map { Double($0) / 255 }
                    let linear = rgb.map { $0 <= 0.04045 ? $0 / 12.92 : pow(($0 + 0.055) / 1.055, 2.4) }
                    let luminance = zip(linear, [0.2126, 0.7152, 0.0722]).reduce(0) { $0 + $1.0 * $1.1 }
                    let white = SkydownActionTokens.labelUsesWhite(red: rgb[0], green: rgb[1], blue: rgb[2])
                    let contrast = white ? 1.05 / (luminance + 0.05) : (luminance + 0.05) / 0.05
                    precondition(contrast >= 4.5, "Opaque sRGB sample must use a readable foreground")
                    colors += 1
                }
            }
        }
        print("PASS: four production action phases, busy/disabled precedence, target/slot tokens and \(colors) opaque sRGB samples. No native layout, gestures or network tested.")
    }
}
