/// Local presentation experiment only: no remote configuration, navigation or account authority.
enum SkydownHomeRivePilot {
    #if DEBUG
    static let enabled = true
    #else
    static let enabled = false
    #endif
}

/// The authored, platform-independent Home contract. No text, logos or pointer handlers live in Rive.
struct SkydownHomeRiveInputs: Equatable {
    let pressed: Bool
    let lightTheme: Bool
    let active: Bool
}

/// Visibility and accessibility gate both initial allocation and actual native-player advancement.
/// A previously prepared player may be retained, but stays paused and hidden when motion is forbidden.
struct SkydownHomeRivePolicy: Equatable {
    let enabled: Bool
    let assetAvailable: Bool
    let visible: Bool
    let foreground: Bool
    let reduceMotion: Bool
    let lowPower: Bool

    var canRun: Bool {
        enabled && assetAvailable && visible && foreground && !reduceMotion && !lowPower
    }

    func inputs(pressed: Bool, lightTheme: Bool) -> SkydownHomeRiveInputs {
        SkydownHomeRiveInputs(pressed: pressed && canRun, lightTheme: lightTheme, active: canRun)
    }
}
