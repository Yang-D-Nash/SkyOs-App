import Foundation

@main struct YouTubePlaybackActivityChecks {
    private static var assertions = 0
    private static func expect(_ value: @autoclosure () -> Bool, _ context: String) {
        precondition(value(), context); assertions += 1
    }

    private static func fixtureChecks(_ path: String) throws {
        let root = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: path))) as! [String: Any]
        expect(root["version"] as? Int == 1, "Known fixture version")
        let scenarios = root["scenarios"] as! [[String: Any]]
        var count = 0
        for scenario in scenarios {
            var activity = YouTubePlaybackActivity()
            for action in scenario["actions"] as! [[String: Any]] {
                let context = "\(scenario["name"]!)/\(count)"
                let state = (action["state"] as? String).flatMap(YouTubePlaybackState.init(rawValue:))
                switch action["action"] as! String {
                case "pause": activity.beginPause(requestID: action["requestID"] as! String)
                case "ack":
                    let accepted = activity.acknowledge(requestID: action["requestID"] as? String, state: state!)
                    expect(accepted == action["acknowledged"] as! Bool, "\(context) correlation")
                case "observe":
                    let accepted = activity.accepts(state: state!)
                    expect(accepted == action["accepts"] as! Bool, "\(context) playback barrier")
                    let transition = accepted ? activity.observeAccepted(state: state!) : .none
                    expect(String(describing: transition).lowercased() == action["transition"] as! String,
                        "\(context) ownership edge")
                default: preconditionFailure("Unknown fixture action")
                }
                expect(activity.isActive == action["active"] as! Bool, "\(context) active")
                expect(activity.pendingRequestID == action["pending"] as? String, "\(context) pending capture")
                count += 1
            }
        }
        expect(scenarios.count == 6 && count == 36, "Every shared scenario and transition executed")
        print("PASS actual Swift YouTubePlaybackActivity: \(scenarios.count) shared scenarios /\(count) transitions")
    }

    private static func coordinatorChecks() {
        var first = YouTubePlaybackActivity(), second = YouTubePlaybackActivity()
        var firstPauses = 0, secondPauses = 0
        let coordinator = SkydownMediaPlaybackCoordinator.shared
        let a = coordinator.makeRegistration { firstPauses += 1; first.beginPause(requestID: "pause-A") }
        let b = coordinator.makeRegistration { secondPauses += 1; second.beginPause(requestID: "pause-B") }
        func play(_ activity: inout YouTubePlaybackActivity, _ registration: SkydownMediaPlaybackRegistration) {
            guard activity.accepts(state: .playing) else { return }
            if activity.observeAccepted(state: .playing) == .activate { registration.activate() }
        }
        // Activating A also pauses the mounted, inactive B. B's correlated capture settles first.
        play(&first, a)
        expect(first.isActive && !second.isActive && secondPauses == 1, "First playback disarms the other registration")
        expect(second.acknowledge(requestID: "pause-B", state: .ready), "Mounted unstarted B can settle its own capture")
        play(&first, a); play(&first, a)
        expect(secondPauses == 1, "Periodic A time probes do not reactivate and repeatedly pause inactive views")
        play(&second, b)
        expect(second.isActive && !first.isActive && firstPauses == 1, "Explicit B edge displaces A")
        play(&first, a)
        expect(second.isActive && firstPauses == 1 && secondPauses == 1, "In-flight A Playing cannot reclaim B")
        expect(!first.acknowledge(requestID: "older", state: .paused), "Wrong capture cannot unlock A")
        expect(first.acknowledge(requestID: "pause-A", state: .paused), "Only actual A capture correlation releases the native barrier")
        play(&first, a)
        expect(first.isActive && !second.isActive && secondPauses == 2, "After pause acknowledgement a later explicit Play can take over")
        coordinator.stopAll()
        expect(!first.isActive && !second.isActive, "Global stop disarms both owned policies without playing anything")
        withExtendedLifetime((a, b)) {}
        print("PASS actual Swift media coordinator + activity: takeover, periodic samples, correlated pause, explicit re-entry and stop")
    }

    static func main() throws {
        try fixtureChecks(CommandLine.arguments[1])
        coordinatorChecks()
        print("YouTube activity: \(assertions) assertions passed. No WK/player/network instances; native callback wiring not exercised.")
    }
}
