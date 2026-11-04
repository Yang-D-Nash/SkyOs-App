import Foundation

/// Coordinates in-app media so a preview, a native video and an embedded player
/// cannot continue playing over one another. The handle is intentionally owned by
/// the feature that owns playback; it unregisters itself when that feature leaves.
final class SkydownMediaPlaybackCoordinator {
    static let shared = SkydownMediaPlaybackCoordinator()

    private var registrations: [UUID: () -> Void] = [:]
    private var activeIdentifier: UUID?
    private(set) var isForeground = true

    private init() {}

    func makeRegistration(pause: @escaping () -> Void) -> SkydownMediaPlaybackRegistration {
        let identifier = UUID()
        registrations[identifier] = pause
        return SkydownMediaPlaybackRegistration(identifier: identifier, coordinator: self)
    }

    fileprivate func activate(_ identifier: UUID) {
        guard let pause = registrations[identifier] else { return }
        guard isForeground else { pause(); return }
        guard activeIdentifier != identifier else { return }
        activeIdentifier = identifier
        for (registeredIdentifier, pause) in registrations where registeredIdentifier != identifier {
            guard isForeground, activeIdentifier == identifier else { return }
            pause()
        }
    }

    fileprivate func deactivate(_ identifier: UUID) {
        guard activeIdentifier == identifier else { return }
        activeIdentifier = nil
    }

    fileprivate func unregister(_ identifier: UUID) {
        registrations[identifier] = nil
        deactivate(identifier)
    }

    func stopAll() {
        activeIdentifier = nil
        registrations.values.forEach { $0() }
    }

    /// Losing the foreground revokes permission before pausing; returning never activates a player.
    func setForeground(_ active: Bool) {
        guard isForeground != active else { return }
        isForeground = active
        if !active { stopAll() }
    }

    func pauseActive() {
        guard let identifier = activeIdentifier else { return }
        activeIdentifier = nil
        registrations[identifier]?()
    }
}

final class SkydownMediaPlaybackRegistration {
    fileprivate let identifier: UUID
    private weak var coordinator: SkydownMediaPlaybackCoordinator?

    fileprivate init(identifier: UUID, coordinator: SkydownMediaPlaybackCoordinator) {
        self.identifier = identifier
        self.coordinator = coordinator
    }

    func activate() {
        coordinator?.activate(identifier)
    }

    func deactivate() {
        coordinator?.deactivate(identifier)
    }

    deinit {
        coordinator?.unregister(identifier)
    }
}
