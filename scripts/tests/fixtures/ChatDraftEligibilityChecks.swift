import Foundation

@main struct ChatDraftEligibilityChecks {
    static func main() {
        precondition(ChatDraftEligibility.support(title: String(repeating: "a", count: 120), details: String(repeating: "b", count: 2000), busy: false))
        precondition(!ChatDraftEligibility.support(title: String(repeating: "a", count: 121), details: "b", busy: false))
        precondition(!ChatDraftEligibility.support(title: "a", details: String(repeating: "b", count: 2001), busy: false))
        precondition(ChatDraftEligibility.support(title: String(repeating: "😀", count: 60), details: String(repeating: "😀", count: 1000), busy: false))
        precondition(!ChatDraftEligibility.support(title: String(repeating: "😀", count: 61), details: "b", busy: false))
        precondition(!ChatDraftEligibility.support(title: "a", details: String(repeating: "😀", count: 1001), busy: false))
        precondition(ChatDraftEligibility.operationReason(String(repeating: "😀", count: 150), busy: false))
        precondition(!ChatDraftEligibility.operationReason(String(repeating: "😀", count: 151), busy: false))
        for blank in ["", " \n\t", "\u{00a0}"] {
            precondition(!ChatDraftEligibility.support(title: blank, details: "b", busy: false))
            precondition(!ChatDraftEligibility.support(title: "a", details: blank, busy: false))
            precondition(!ChatDraftEligibility.operationReason(blank, busy: false))
        }
        precondition(!ChatDraftEligibility.support(title: "a", details: "b", busy: true))
        precondition(!ChatDraftEligibility.operationReason("Reason", busy: true))
        precondition(ChatDraftEligibility.support(title: "a", details: "b", busy: false))
        precondition(ChatDraftEligibility.operationReason("Reason", busy: false))
        precondition(ChatDraftEligibility.operationReason(String(repeating: "x", count: 300), busy: false))
        precondition(!ChatDraftEligibility.operationReason(String(repeating: "x", count: 301), busy: false))
        print("Chat draft memory checks passed: boundaries, UTF-16, whitespace and busy-state eligibility. Not UI or service tests.")
    }
}
