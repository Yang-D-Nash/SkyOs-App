import Foundation
import Combine
import RiveRuntime

/// Owns one bundled, script-free background. Failure leaves the permanent native photo/light fallback.
@MainActor
final class HomeRiveLightWorldStore: ObservableObject, RiveUIViewDelegate {
    static let assetName = "skydown_home_world"
    static var assetAvailable: Bool { Bundle.main.url(forResource: assetName, withExtension: "riv") != nil }
    @Published private(set) var rive: Rive?
    private var instance: ViewModelInstance?
    private var latest = SkydownHomeRiveInputs(pressed: false, lightTheme: false, active: false)
    private var applied: SkydownHomeRiveInputs?
    private var generation: UInt64 = 0
    private var preparing = false
    private var failed = false
    private let pressedProperty = BoolProperty(path: "pressed")
    private let lightThemeProperty = BoolProperty(path: "lightTheme")
    private let activeProperty = BoolProperty(path: "active")

    func update(_ inputs: SkydownHomeRiveInputs) {
        latest = inputs
        applyLatestInputs()
    }

    func prepareIfNeeded() async {
        guard !Task.isCancelled, latest.active, Self.assetAvailable, rive == nil, !preparing, !failed else { return }
        generation &+= 1
        let attempt = generation
        preparing = true
        defer { if generation == attempt { preparing = false } }
        do {
            let worker = try await Worker()
            try checkCurrent(attempt)
            let file = try await File(source: .local(Self.assetName, .main), worker: worker)
            try checkCurrent(attempt)
            let artboard = try await file.createArtboard("SkydownLightWorld")
            try checkCurrent(attempt)
            let candidate = try await file.createViewModelInstance(
                .name("Default", from: .name("LightWorldState")))
            try checkCurrent(attempt)
            // Typed reads validate the asset contract before anything can appear.
            _ = try await candidate.value(of: pressedProperty)
            try checkCurrent(attempt)
            _ = try await candidate.value(of: lightThemeProperty)
            try checkCurrent(attempt)
            _ = try await candidate.value(of: activeProperty)
            try checkCurrent(attempt)
            let machine = try await artboard.createStateMachine("LightWorld", binding: candidate)
            try checkCurrent(attempt)
            let prepared = try await Rive(file: file, artboard: artboard, stateMachine: machine,
                fit: .fill(alignment: .center))
            try checkCurrent(attempt)
            instance = candidate
            applied = nil
            applyLatestInputs()
            rive = prepared
        } catch is CancellationError {
            // A late worker/file result must never revive an offscreen or suppressed scene.
        } catch {
            guard generation == attempt, !Task.isCancelled else { return }
            failed = true
        }
    }

    func suspendPreparation() {
        generation &+= 1
        preparing = false
        update(SkydownHomeRiveInputs(pressed: false, lightTheme: latest.lightTheme, active: false))
    }

    func view(_ view: RiveUIView, didReceiveError error: RiveUIViewError) {
        guard let current = rive, view.rive === current else { return }
        if case .noDrawable = error { return } // A transient unavailable drawable is not a broken asset.
        view.isPaused = true
        failed = true
        rive = nil
        instance = nil
        applied = nil
    }

    private func checkCurrent(_ attempt: UInt64) throws {
        guard generation == attempt, latest.active, !Task.isCancelled else { throw CancellationError() }
    }

    private func applyLatestInputs() {
        guard let instance else { return }
        // Avoid redundant writes: each property change can unsettle the native state machine.
        if applied?.pressed != latest.pressed { instance.setValue(of: pressedProperty, to: latest.pressed) }
        if applied?.lightTheme != latest.lightTheme { instance.setValue(of: lightThemeProperty, to: latest.lightTheme) }
        if applied?.active != latest.active { instance.setValue(of: activeProperty, to: latest.active) }
        applied = latest
    }
}
