import Combine
import Foundation

/// One explicit bundled-intro attempt. Visibility/focus returning is never a second play request.
final class IntroPlaybackOwnership: ObservableObject {
    @Published private(set) var interruptedAttempt: UInt64?
    private var play: () -> Void = {}
    private var pause: () -> Void = {}
    private var configureAudio: () -> Bool = { true }
    private var registration: SkydownMediaPlaybackRegistration?
    private let interruptions = NativeAudioInterruptionObservation()
    private var generation: UInt64 = 0
    private var mayStart = false
    private var active = false
    private var visible = false
    private var foreground = false
    private var retryGeneration: UInt64?
    var currentAttempt: UInt64 { generation }

    func bind(play: @escaping () -> Void, pause: @escaping () -> Void,
              configureAudio: @escaping () -> Bool) {
        stop()
        interruptedAttempt = nil
        self.play = play; self.pause = pause; self.configureAudio = configureAudio
        mayStart = true
        if registration == nil {
            registration = SkydownMediaPlaybackCoordinator.shared.makeRegistration { [weak self] in self?.interrupt() }
        }
    }

    func update(visible: Bool, foreground: Bool) {
        self.visible = visible; self.foreground = foreground
        guard visible, foreground else { interrupt(); return }
        startIfPermitted()
        if mayStart && retryGeneration != generation && !SkydownMediaPlaybackCoordinator.shared.isForeground {
            let attempt = generation
            retryGeneration = attempt
            DispatchQueue.main.async { [weak self] in
                guard let self, self.generation == attempt else { return }
                self.retryGeneration = nil
                self.startIfPermitted() // One finite retry after the app's foreground handler; no loop.
            }
        }
    }

    private func startIfPermitted() {
        guard visible, foreground, mayStart, !active, SkydownMediaPlaybackCoordinator.shared.isForeground else { return }
        mayStart = false; active = true
        let attempt = generation
        let configured = configureAudio()
        guard attempt == generation else { return }
        guard configured, active else { interrupt(); return }
        interruptions.start { [weak self] in
            guard let self, self.generation == attempt else { return }
            self.interrupt()
        }
        registration?.activate()
        guard attempt == generation else { return }
        guard active, self.visible, self.foreground,
              SkydownMediaPlaybackCoordinator.shared.isForeground else { interrupt(); return }
        play()
    }

    private func interrupt(reportInterruption: Bool = true) {
        guard active else { return }
        let attempt = generation
        active = false; mayStart = false
        interruptions.stop(); registration?.deactivate()
        pause()
        if reportInterruption && attempt == generation { interruptedAttempt = attempt }
    }

    func stop() {
        generation &+= 1; mayStart = false; retryGeneration = nil
        interrupt(reportInterruption: false)
        interruptions.stop(); registration?.deactivate()
    }

    deinit {
        interruptions.stop()
        registration?.deactivate()
        if active { pause() }
    }
}
