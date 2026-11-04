// Production presentation/recipient policy only; no UI, accounts, listeners or network requests.
@main struct DirectChatInboxPresentationChecks {
    typealias Mode = DirectChatInboxPresentation
    static func main() {
        let expected: [Mode] = [.empty, .noResults, .unavailable, .unavailable, .working, .working, .working, .working]
        for (flags, expectedMode) in expected.enumerated() {
            let mode = Mode.resolve(busy: flags & 4 != 0, failed: flags & 2 != 0, searching: flags & 1 != 0)
            precondition(mode == expectedMode)
            precondition(mode.canClearSearch == (expectedMode == .noResults))
            precondition(mode.canCompose(allowed: true) == (expectedMode == .empty))
            precondition(!mode.canCompose(allowed: false))
        }
        let retry = [Mode.resolve(busy: false, failed: true, searching: true),
                     Mode.resolve(busy: true, failed: true, searching: true),
                     Mode.resolve(busy: false, failed: false, searching: true)]
        precondition(retry == [.unavailable, .working, .noResults])
        let draft = " \n@Test_User\t"
        precondition(DirectChatRecipient.normalized(draft) == "test_user")
        precondition(DirectChatRecipient.issue(draft, ownHandle: "owner_22") == nil)
        precondition(draft == " \n@Test_User\t")
        for handle in ["", "abc", "_abcd", "@@abcd", "ab cd", "café", "ab😀cd", String(repeating: "a", count: 25)] {
            precondition(DirectChatRecipient.issue(handle, ownHandle: nil) != nil)
        }
        for handle in ["a123", String(repeating: "a", count: 24)] {
            precondition(DirectChatRecipient.issue(handle, ownHandle: nil) == nil)
        }
        let ownIssue = DirectChatRecipient.issue(" @OWNER_22 ", ownHandle: "owner_22")
        precondition(ownIssue != nil && ownIssue == DirectChatRecipient.issue("owner_22", ownHandle: " @Owner_22 "))
        print("Chat inbox: 8 mode combinations, action eligibility and retry sequence passed; recipient normalization, 10 validation examples and own-handle rejection passed. Loaded-window gating and native layout remain separate.")
    }
}
