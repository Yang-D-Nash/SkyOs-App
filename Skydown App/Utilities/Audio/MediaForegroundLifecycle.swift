import Foundation

/// Native lifecycle notifications and scene state form one foreground grant, never a play command.
@MainActor
final class MediaForegroundLifecycle {
    private let center: NotificationCenter
    private let currentApplicationActive: () -> Bool
    private let publish: (Bool) -> Void
    private var observations: [NSObjectProtocol] = []
    private var sceneActive = false
    private var applicationActive: Bool
    private var published: Bool?

    init(center: NotificationCenter, inactiveNames: [Notification.Name], activeName: Notification.Name,
         currentApplicationActive: @escaping () -> Bool, publish: @escaping (Bool) -> Void) {
        self.center = center; self.currentApplicationActive = currentApplicationActive; self.publish = publish
        applicationActive = currentApplicationActive()
        update()
        for name in inactiveNames {
            observations.append(center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.applicationChanged(active: false) }
            })
        }
        observations.append(center.addObserver(forName: activeName, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                self.applicationChanged(active: self.currentApplicationActive())
            }
        })
    }

    func setSceneActive(_ active: Bool) { sceneActive = active; update() }

    private func applicationChanged(active: Bool) { applicationActive = active; update() }

    private func update() {
        let active = sceneActive && applicationActive && currentApplicationActive()
        guard published != active else { return }
        published = active
        publish(active)
    }

    deinit { observations.forEach { center.removeObserver($0) } }
}
