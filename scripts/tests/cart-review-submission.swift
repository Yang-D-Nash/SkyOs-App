import Foundation

@main struct ReviewSubmissionChecks {
    static var assertions = 0
    static func check(_ value: Bool, _ message: String) { precondition(value, message); assertions += 1 }

    static func main() throws {
        let fixture = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) as! [String: Any]
        check(fixture["schemaVersion"] as? Int == 1, "Fixture schema")
        let scenarios = fixture["scenarios"] as! [[String: Any]]
        var transitions = 0
        for scenario in scenarios {
            var state = CartReviewSubmissionState(contextID: scenario["context"] as! String)
            for action in scenario["actions"] as! [[String: Any]] {
                let accepted: Bool
                switch action["kind"] as! String {
                case "start": accepted = state.start(attemptID: action["attempt"] as! String)
                case "finish": accepted = state.finish(contextID: action["context"] as! String,
                    attemptID: action["attempt"] as! String, completed: action["completed"] as! Bool)
                case "invalidate": state.invalidate(); accepted = true
                case "fresh": state = CartReviewSubmissionState(contextID: action["context"] as! String); accepted = true
                default: preconditionFailure("Unknown action")
                }
                let expected = action["expected"] as! [String: Any]
                let label = "\(scenario["id"]!) step \(transitions)"
                check(accepted == action["accepted"] as! Bool, label + " admission")
                check(String(describing: state.phase) == expected["phase"] as! String, label + " phase")
                check(state.canConfirm == expected["canConfirm"] as! Bool, label + " confirm")
                check(state.isSubmitting == expected["isSubmitting"] as! Bool, label + " busy")
                check(state.requiresReview == expected["requiresReview"] as! Bool, label + " review")
                check(state.canDismiss == expected["canDismiss"] as! Bool, label + " dismiss")
                transitions += 1
            }
        }

        // Fake effects count admission/settlement only, not SwiftUI or real orders.
        var state = CartReviewSubmissionState(contextID: "A/one")
        var requests = 0, handoffs = 0
        func submit(_ id: String) { if state.start(attemptID: id) { requests += 1 } }
        func settle(_ context: String, _ id: String, _ success: Bool) {
            if state.finish(contextID: context, attemptID: id, completed: success), success { handoffs += 1 }
        }
        submit("one"); submit("two")
        check(requests == 1 && handoffs == 0 && !state.canDismiss, "Double tap reserves before fake IO")
        settle("A/one", "one", false); submit("three")
        check(requests == 1 && handoffs == 0 && state.requiresReview && state.canDismiss, "Failure never retries or claims payment")
        state = CartReviewSubmissionState(contextID: "A/two")
        submit("two"); settle("A/one", "one", true)
        check(requests == 2 && handoffs == 0 && state.isSubmitting, "Late old success cannot hand off new review")
        settle("A/two", "two", true); settle("A/two", "two", true)
        check(handoffs == 1 && state.phase == .completed, "Only one fake handoff")
        state = CartReviewSubmissionState(contextID: "A/three")
        state.invalidate(); submit("four")
        check(requests == 2, "Dismiss before confirmation starts nothing")
        let source = CartReviewSourceSnapshot(selection: Data("synthetic-line".utf8), form: ["buyer", "address", "message"],
            commerce: "shipping-v1", payments: "payment-v1", flags: [true, false])
        check(source.matches(source), "Identical review source is admitted")
        check(!source.matches(nil), "Unavailable current source is blocked")
        let changed = [
            CartReviewSourceSnapshot(selection: Data("changed-line".utf8), form: source.form, commerce: source.commerce, payments: source.payments, flags: source.flags),
            CartReviewSourceSnapshot(selection: source.selection, form: ["other buyer", "address", "message"], commerce: source.commerce, payments: source.payments, flags: source.flags),
            CartReviewSourceSnapshot(selection: source.selection, form: ["buyer", "other address", "message"], commerce: source.commerce, payments: source.payments, flags: source.flags),
            CartReviewSourceSnapshot(selection: source.selection, form: ["buyer", "address", "other message"], commerce: source.commerce, payments: source.payments, flags: source.flags),
            CartReviewSourceSnapshot(selection: source.selection, form: source.form, commerce: "shipping-v2", payments: source.payments, flags: source.flags),
            CartReviewSourceSnapshot(selection: source.selection, form: source.form, commerce: source.commerce, payments: "payment-v2", flags: source.flags),
            CartReviewSourceSnapshot(selection: source.selection, form: source.form, commerce: source.commerce, payments: source.payments, flags: [false, false]),
        ]
        for (index, current) in changed.enumerated() { check(!source.matches(current), "Changed source \(index) cannot be submitted from an old review") }
        state = CartReviewSubmissionState(contextID: "A/changed")
        check(state.start(attemptID: "not-dispatched"), "UI can reserve before source validation")
        if !source.matches(changed[0]) { state.finish(contextID: "A/changed", attemptID: "not-dispatched", completed: false) }
        check(state.requiresReview && requests == 2, "Changed source stops before fake transport and requires review")
        print("CartReviewSubmissionState: \(scenarios.count) shared scenarios / \(transitions) transitions / \(assertions) assertions passed. Pure state and fake effects only.")
    }
}
