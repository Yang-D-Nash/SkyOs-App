import Foundation

@main @MainActor struct MediaForegroundCoordinatorChecks {
    private final class WeakLifecycleReference {
        weak var value: MediaForegroundLifecycle?
        init(_ value: MediaForegroundLifecycle?) { self.value = value }
    }
    private static var assertions = 0
    private static func check(_ condition: @autoclosure () -> Bool, _ message: String) {
        precondition(condition(), message); assertions += 1
    }

    private static func lifecycleChecks() {
        let center = NotificationCenter()
        let resign = Notification.Name("MemoryWillResignActive")
        let background = Notification.Name("MemoryDidEnterBackground")
        let becameActive = Notification.Name("MemoryDidBecomeActive")
        var appActive = true
        var grants: [Bool] = []
        var lifecycle: MediaForegroundLifecycle? = .init(center: center,
            inactiveNames: [resign, background], activeName: becameActive,
            currentApplicationActive: { appActive }, publish: { grants.append($0) })
        check(grants == [false], "An active application with no active scene starts without a foreground grant")
        lifecycle!.setSceneActive(true)
        check(grants == [false, true], "Only active application and active scene together grant foreground")
        lifecycle!.setSceneActive(true)
        check(grants == [false, true], "Duplicate scene state does not publish duplicate effects")

        appActive = false
        lifecycle!.setSceneActive(true)
        check(grants == [false, true, false], "An old active scene cannot grant playback while the actual application reader is inactive")
        appActive = true
        lifecycle!.setSceneActive(true)
        check(grants.last == true, "An actual active application can again satisfy the active scene grant")
        center.post(name: resign, object: nil)
        check(grants.last == false, "Native will-resign revokes synchronously even if the application reader still reports active")
        let revokedCount = grants.count
        lifecycle!.setSceneActive(true)
        center.post(name: background, object: nil)
        check(grants.count == revokedCount, "Native inactive latch prevents stale scene state or duplicate background from regranting")
        center.post(name: becameActive, object: nil)
        check(grants.count == revokedCount + 1 && grants.last == true,
            "A rapid native inactive-to-active cycle is observed even if the scene Boolean never changed")

        lifecycle!.setSceneActive(false)
        let inactiveSceneCount = grants.count
        center.post(name: becameActive, object: nil)
        check(grants.last == false && grants.count == inactiveSceneCount,
            "A native active notification cannot grant an inactive scene")
        lifecycle!.setSceneActive(true)
        check(grants.last == true, "Scene return permits playback but does not issue any play command")
        appActive = false
        center.post(name: becameActive, object: nil)
        check(grants.last == false, "A stale active notification is vetoed by the actual application reader")
        appActive = true
        let vetoedCount = grants.count
        lifecycle!.setSceneActive(true)
        check(grants.count == vetoedCount && grants.last == false,
            "A vetoed active notification cannot be released merely by replaying the same scene state")
        center.post(name: becameActive, object: nil)
        check(grants.last == true, "A fresh validated native active event can release the application latch")

        let released = WeakLifecycleReference(lifecycle)
        lifecycle = nil
        check(released.value == nil, "Notification observers do not retain the lifecycle owner")
        let releasedCount = grants.count
        center.post(name: resign, object: nil)
        center.post(name: background, object: nil)
        center.post(name: becameActive, object: nil)
        check(grants.count == releasedCount, "Deinitialization removes all notification observers")
        print("PASS actual MediaForegroundLifecycle: injected native notifications, scene/application AND, immediate revocation, rapid return, stale active and deinit")
    }

    static func main() {
        let coordinator = SkydownMediaPlaybackCoordinator.shared
        coordinator.setForeground(true)
        var aPauses = 0, bPauses = 0
        let a = coordinator.makeRegistration { aPauses += 1 }
        let b = coordinator.makeRegistration { bPauses += 1 }
        check(coordinator.isForeground, "The isolated process starts with a permitted legacy coordinator")
        a.activate()
        check(aPauses == 0 && bPauses == 1, "An explicit foreground claim pauses the other mounted registration")
        a.activate()
        check(aPauses == 0 && bPauses == 1, "The same active registration is idempotent")

        coordinator.setForeground(false)
        check(!coordinator.isForeground && aPauses == 1 && bPauses == 2,
            "Background closes the grant and synchronously pauses all registered owners")
        coordinator.setForeground(false)
        check(aPauses == 1 && bPauses == 2, "Duplicate inactive signals do not repeat global pause effects")
        a.activate()
        check(aPauses == 2 && bPauses == 2, "A late inactive activation is paused itself, not granted ownership")
        coordinator.pauseActive()
        check(aPauses == 2 && bPauses == 2, "A rejected activation cannot become an active owner")

        coordinator.setForeground(true)
        check(coordinator.isForeground && aPauses == 2 && bPauses == 2,
            "Foreground return changes permission only; it performs no registration callbacks")
        coordinator.pauseActive()
        check(aPauses == 2 && bPauses == 2, "Foreground return cannot silently restore the previous active owner")
        b.activate()
        check(aPauses == 3 && bPauses == 2, "Only a new explicit claim after return may displace another owner")
        coordinator.pauseActive()
        check(aPauses == 3 && bPauses == 3, "The actual new owner can still be explicitly interrupted")

        for _ in 0..<3 {
            let beforeA = aPauses, beforeB = bPauses
            coordinator.setForeground(false)
            check(!coordinator.isForeground && aPauses == beforeA + 1 && bPauses == beforeB + 1,
                "Every real rapid inactive edge pauses both owners exactly once")
            coordinator.setForeground(true)
            check(coordinator.isForeground && aPauses == beforeA + 1 && bPauses == beforeB + 1,
                "Rapid return never starts or reclaims a player")
        }

        var transientPauses = 0
        var transient: SkydownMediaPlaybackRegistration? = coordinator.makeRegistration { transientPauses += 1 }
        transient?.activate()
        transient = nil
        let beforeA = aPauses, beforeB = bPauses
        coordinator.pauseActive()
        check(aPauses == beforeA && bPauses == beforeB && transientPauses == 0,
            "Destroying an active registration retires its ownership before a later pause")
        coordinator.setForeground(false)
        check(transientPauses == 0, "A removed registration receives no background callbacks")
        coordinator.setForeground(true)
        withExtendedLifetime((a, b)) {}
        var latest: String?
        var latestPauses = 0
        var first: SkydownMediaPlaybackRegistration?
        var second: SkydownMediaPlaybackRegistration?
        first = coordinator.makeRegistration {
            if latest == "first" { latestPauses += 1 }
            if latest == nil { latest = "second"; second?.activate() }
        }
        second = coordinator.makeRegistration {
            if latest == "second" { latestPauses += 1 }
            if latest == nil { latest = "first"; first?.activate() }
        }
        let outer = coordinator.makeRegistration {}
        outer.activate()
        check(latest != nil && latestPauses == 0,
            "An obsolete outer activation must stop its pause loop when a callback admits a newer owner")
        coordinator.pauseActive()
        check(latestPauses == 1, "The newer reentrant owner remains the actual active registration")
        first = nil; second = nil
        withExtendedLifetime(outer) {}
        lifecycleChecks()
        print("Media foreground coordinator/lifecycle: \(assertions) assertions passed against actual production coordinator and Foundation lifecycle core; native notification names, application reader and pause callbacks injected only. No native player, UIKit, timer, network or live changes.")
    }
}
