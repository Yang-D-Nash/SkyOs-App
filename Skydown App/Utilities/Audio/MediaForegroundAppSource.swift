import UIKit

extension MediaForegroundLifecycle {
    static func application(publish: @escaping (Bool) -> Void) -> MediaForegroundLifecycle {
        .init(center: .default,
              inactiveNames: [UIApplication.willResignActiveNotification, UIApplication.didEnterBackgroundNotification],
              activeName: UIApplication.didBecomeActiveNotification,
              currentApplicationActive: { UIApplication.shared.applicationState == .active }, publish: publish)
    }
}
