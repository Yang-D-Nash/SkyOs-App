import Combine
import Foundation

@main @MainActor struct YouTubePlaybackResumeChecks {
    private static var assertions = 0
    private static var transitions = 0
    private static func expect(_ value: @autoclosure () -> Bool, _ message: String) {
        precondition(value(), message); assertions += 1
    }
    private static func number(_ action: [String: Any], _ key: String) -> Double? {
        if let special = action[key + "Special"] as? String {
            switch special {
            case "nan": return .nan
            case "infinity": return .infinity
            case "negative-infinity": return -.infinity
            default: preconditionFailure("Unknown test-only numeric special")
            }
        }
        return (action[key] as? NSNumber)?.doubleValue
    }
    private static func fixtureChecks(_ root: [String: Any]) {
        let scenarios = root["scenarios"] as! [[String: Any]]
        for scenario in scenarios {
            let checkpoint = YouTubePlaybackCheckpoint()
            var leases: [String: YouTubePlaybackLease] = [:]
            let name = scenario["id"] as! String
            let actions = scenario["actions"] as! [[String: Any]]
            for (index, action) in actions.enumerated() {
                let kind = action["kind"] as! String
                let context = "\(name) step \(index + 1) \(kind)"
                let alias = action["lease"] as? String
                switch kind {
                case "begin":
                    let lease = checkpoint.begin(videoID: action["videoID"] as! String, token: action["token"] as! String)
                    expect((lease != nil) == action["expectedAccepted"] as! Bool, "\(context): begin acceptance")
                    if let lease {
                        leases[alias!] = lease
                        if let start = number(action, "expectedStart") {
                            expect(lease.startSeconds == start, "\(context): expected start \(start), got \(lease.startSeconds)")
                        }
                        if let older = action["epochAfter"] as? String {
                            expect(lease.epoch > leases[older]!.epoch, "\(context): account reset must advance actual lease epoch")
                        }
                    }
                case "receive":
                    let sample = YouTubePlaybackSample(sequence: (action["sequence"] as! NSNumber).int64Value,
                        state: YouTubePlaybackState(rawValue: action["state"] as! String)!,
                        seconds: number(action, "seconds"), duration: number(action, "duration"))
                    expect(checkpoint.receive(sample, lease: leases[alias!]!) == action["expectedAccepted"] as! Bool,
                        "\(context): sample acceptance")
                case "close": checkpoint.close(leases[alias!]!)
                case "reset": checkpoint.reset()
                default: preconditionFailure("Unknown fixture action")
                }
                if let expected = action["expectedSaved"] as? [String: Any] {
                    for (id, value) in expected {
                        if value is NSNull { expect(checkpoint.savedPosition(videoID: id) == nil, "\(context): \(id) must be absent") }
                        else {
                            let wanted = (value as! NSNumber).doubleValue
                            expect(checkpoint.savedPosition(videoID: id) == wanted, "\(context): \(id) must retain \(wanted)")
                        }
                    }
                }
                if let count = action["expectedCount"] as? Int {
                    expect(checkpoint.count == count, "\(context): bounded checkpoint count")
                }
                if let expected = action["expectedCurrent"] as? [String: Bool] {
                    for (id, value) in expected {
                        expect(leases[id].map(checkpoint.isCurrent) == value, "\(context): current lease \(id)")
                    }
                }
                transitions += 1
            }
            print("PASS actual YouTubePlaybackCheckpoint: \(name) (\(actions.count) transitions)")
        }
        print("Shared YouTube fixture: \(scenarios.count) scenarios /\(transitions) transitions.")
    }
    private static func sessionChecks() {
        let checkpoint = YouTubePlaybackCheckpoint()
        let session = YouTubePlaybackSession(checkpoint: checkpoint)
        let id = "AAAAAAAAAAA"
        expect(session.begin(videoID: id, token: "unbound") == nil, "An unbound workspace cannot mint playback leases")
        let epochA = UUID(), epochB = UUID(), epochAnew = UUID()
        let accounts = CurrentValueSubject<(userID: String?, epoch: UUID), Never>(("A", epochA))
        session.bindAccounts(accounts.eraseToAnyPublisher())
        let first = session.begin(videoID: id, token: "A-load")!
        expect(session.receive(.init(sequence: 1, state: .playing, seconds: 7, duration: 120), lease: first),
            "Actual bound session forwards a valid current sample")
        let revision = session.accountRevision
        accounts.send(("A", epochA))
        expect(session.accountRevision == revision && session.isCurrent(first), "Duplicate atomic identity does not clear checkpoints")
        accounts.send(("B", epochB)); accounts.send(("A", epochAnew))
        expect(session.accountRevision == revision + 2 && checkpoint.count == 0 && !session.isCurrent(first),
            "Synchronous atomic A→B→A must clear both account lifetimes before another callback")
        expect(!session.receive(.init(sequence: 2, state: .playing, seconds: 99, duration: nil), lease: first),
            "Old-account callbacks cannot restore a previous checkpoint")
        let fresh = session.begin(videoID: id, token: "A-new-load")!
        expect(fresh.startSeconds == 0 && fresh.epoch > first.epoch, "New account lifetime starts without the old private checkpoint")
        session.close(first)
        expect(session.isCurrent(fresh), "Old-account close cannot retire a current lease")
        let replacement = CurrentValueSubject<(userID: String?, epoch: UUID), Never>(("B", UUID()))
        session.bindAccounts(replacement.eraseToAnyPublisher())
        let current = session.begin(videoID: id, token: "replacement")!
        accounts.send(("stale", UUID()))
        expect(session.isCurrent(current), "Replaced publisher is cancelled, not allowed to reset current workspace")
        replacement.send((nil, UUID()))
        expect(!session.isCurrent(current) && checkpoint.count == 0, "Sign-out clears checkpoints and rejects old leases")
        print("PASS actual YouTubePlaybackSession: atomic account publisher, A→B→A, duplicate identity, replacement and sign-out")
    }
    private static func decoderChecks() throws {
        let id = "AAAAAAAAAAA", token = "native-load"
        let valid: [String: Any] = ["version": 1, "videoID": id, "token": token, "sequence": 1,
            "state": "playing", "seconds": 7, "duration": 120, "requestID": "close-1"]
        func text(_ value: Any) throws -> String {
            String(data: try JSONSerialization.data(withJSONObject: value), encoding: .utf8)!
        }
        let decoded = YouTubeResumeMessage.decode(try text(valid), videoID: id, token: token)
        expect(decoded?.sample.seconds == 7 && decoded?.requestID == "close-1", "Actual bounded string decoder preserves valid sample/request correlation")
        expect(decoded?.tracked == true, "A legacy envelope without tracked retains the configured-content default")
        var foreign = valid; foreign["tracked"] = false; foreign["seconds"] = NSNull(); foreign["duration"] = NSNull()
        let foreignMessage = YouTubeResumeMessage.decode(try text(foreign), videoID: id, token: token)
        expect(foreignMessage?.tracked == false && foreignMessage?.sample.seconds == nil,
            "A provider-selected foreign clip is explicit coordination-only data, not a configured-content checkpoint")
        let integralJSON = "{\"version\":1.0,\"videoID\":\"AAAAAAAAAAA\",\"token\":\"native-load\",\"sequence\":1.0,\"state\":\"playing\",\"seconds\":7.0,\"duration\":120.0}"
        let integral = YouTubeResumeMessage.decode(integralJSON, videoID: id, token: token)
        expect(integral?.sample.sequence == 1 && integral?.sample.seconds == 7 && integral?.sample.duration == 120,
            "Integral JSON numeric spelling 1.0 has the same value on both platforms")
        var mutations: [[String: Any]] = []
        let invalidFields: [(String, Any)] = [("version", true), ("version", "1"), ("videoID", "BBBBBBBBBBB"),
            ("token", "old-token"), ("sequence", true), ("sequence", 1.5), ("sequence", -1),
            ("sequence", 2_147_483_648), ("seconds", true), ("seconds", "NaN"), ("seconds", -1),
            ("seconds", 86_401), ("duration", "Infinity"), ("duration", true), ("duration", -1),
            ("duration", 86_401), ("state", "buffering"), ("tracked", "false"), ("tracked", 0), ("tracked", 1),
            ("tracked", NSNull()), ("tracked", []), ("requestID", 123), ("requestID", "close-Ä"),
            ("requestID", "close\n1"), ("requestID", String(repeating: "x", count: 129))]
        for (key, value) in invalidFields {
            var changed = valid; changed[key] = value; mutations.append(changed)
        }
        for (index, value) in mutations.enumerated() {
            let payload = try text(value)
            expect(YouTubeResumeMessage.decode(payload, videoID: id, token: token) == nil,
                "Decoder mutation \(index) must be rejected")
        }
        expect(YouTubeResumeMessage.decode(valid, videoID: id, token: token) == nil, "A dictionary body must not bypass the bounded JSON-string envelope")
        expect(YouTubeResumeMessage.decode("[]", videoID: id, token: token) == nil, "Array root is not an event envelope")
        expect(YouTubeResumeMessage.decode("not JSON", videoID: id, token: token) == nil, "Malformed JSON cannot become a zero sample")
        var oversized = valid; oversized["padding"] = String(repeating: "x", count: 2_049)
        let oversizedPayload = try text(oversized)
        expect(YouTubeResumeMessage.decode(oversizedPayload, videoID: id, token: token) == nil, "Oversized envelope is rejected before parsing")
        let checkpoint = YouTubePlaybackCheckpoint()
        let lease = checkpoint.begin(videoID: id, token: token)!
        var zero = valid; zero["sequence"] = 0
        if let sample = YouTubeResumeMessage.decode(try text(zero), videoID: id, token: token)?.sample {
            expect(!checkpoint.receive(sample, lease: lease), "Sequence zero cannot become an accepted checkpoint")
        }
        var missingTime = valid; missingTime["seconds"] = nil; missingTime["duration"] = nil
        let unknownTime = YouTubeResumeMessage.decode(try text(missingTime), videoID: id, token: token)
        expect(unknownTime?.sample.seconds == nil, "Missing SDK time stays unknown, never fabricated zero")
        print("PASS actual YouTubeResumeMessage: bounded string schema, types, IDs/tokens, numbers, request correlation and unknown time")
    }
    static func main() throws {
        guard CommandLine.arguments.count == 2 else { preconditionFailure("Provide the shared JSON fixture path") }
        let data = try Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))
        fixtureChecks(try JSONSerialization.jsonObject(with: data) as! [String: Any])
        sessionChecks()
        try decoderChecks()
        print("YouTube resume memory checks: \(assertions) assertions passed. Actual checkpoint/session/decoder with local fixtures and Combine publisher only; no WK/WebView, IFrame/video, timers, providers, network, model, installation or live changes.")
    }
}
