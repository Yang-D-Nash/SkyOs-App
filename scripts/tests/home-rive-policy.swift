// Production presentation policy only: no Rive, SwiftUI, GPU, file loading or network calls.
@main struct HomeRivePolicyChecks {
    static func main() {
        var checked = 0
        for enabled in [false, true] {
            for asset in [false, true] {
                for visible in [false, true] {
                    for foreground in [false, true] {
                        for reduced in [false, true] {
                            for lowPower in [false, true] {
                                let policy = SkydownHomeRivePolicy(enabled: enabled, assetAvailable: asset,
                                    visible: visible, foreground: foreground, reduceMotion: reduced, lowPower: lowPower)
                                let allowed = enabled && asset && visible && foreground && !reduced && !lowPower
                                precondition(policy.canRun == allowed)
                                for light in [false, true] {
                                    let inputs = policy.inputs(pressed: true, lightTheme: light)
                                    precondition(inputs.active == allowed && inputs.pressed == allowed)
                                    precondition(inputs.lightTheme == light)
                                }
                                precondition(!policy.inputs(pressed: false, lightTheme: false).pressed)
                                checked += 1
                            }
                        }
                    }
                }
            }
        }
        let visible = policy()
        precondition(visible.canRun && visible.inputs(pressed: true, lightTheme: true).pressed)
        for paused in [policy(visible: false), policy(foreground: false),
                       policy(reduced: true), policy(lowPower: true), policy(asset: false)] {
            precondition(!paused.canRun)
            precondition(!paused.inputs(pressed: true, lightTheme: true).pressed)
            precondition(!paused.inputs(pressed: true, lightTheme: true).active)
        }
        // Re-entry resumes the same allowed contract; policy does not create a player or emit completion.
        precondition(policy().inputs(pressed: false, lightTheme: true)
            == SkydownHomeRiveInputs(pressed: false, lightTheme: true, active: true))
        print("Home Rive policy: \(checked) truth-table cases plus input/lifecycle sequences passed. No native renderer or performance acceptance.")
    }

    static func policy(asset: Bool = true, visible: Bool = true, foreground: Bool = true,
                       reduced: Bool = false, lowPower: Bool = false) -> SkydownHomeRivePolicy {
        SkydownHomeRivePolicy(enabled: true, assetAvailable: asset, visible: visible,
            foreground: foreground, reduceMotion: reduced, lowPower: lowPower)
    }
}
