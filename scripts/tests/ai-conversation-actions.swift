// Actual production local context/draft policy. No native dialogs, storage, Firebase or model calls.
@main struct AIConversationActionChecks {
    typealias Context = AIConversationActionContext
    typealias Draft = AIConversationRenameDraft

    static func main() {
        let a1 = Context(epoch: "A:1", sessionID: "same-id")
        precondition(a1.allows(current: a1, busy: false))
        precondition(!a1.allows(current: a1, busy: true))
        for invalid in [Context(epoch: "", sessionID: "id"), Context(epoch: " ", sessionID: "id"),
                        Context(epoch: "A:1", sessionID: nil), Context(epoch: "A:1", sessionID: " ")] {
            precondition(!invalid.allows(current: invalid, busy: false))
        }
        let b2 = Context(epoch: "B:2", sessionID: "same-id")
        let a3 = Context(epoch: "A:3", sessionID: "same-id")
        let other = Context(epoch: "A:1", sessionID: "other-id")
        for changed in [b2, a3, other] { precondition(!a1.allows(current: changed, busy: false)) }
        let initial = Draft().synchronizing(context: a1, title: "Original")
        precondition(initial.synchronizing(context: a1, title: "Remote").text == "Remote")
        let edited = initial.editing("My unfinished title").synchronizing(context: a1, title: "Remote")
        precondition(edited.text == "My unfinished title" && edited.sourceTitle == "Original")
        precondition(edited.synchronizing(context: a1, title: "New remote").text == "My unfinished title")
        let submitted = initial.editing(" New ")
        let applied = submitted.acceptingLocalTitle("New", submitted: " New ", context: a1)
        precondition(applied.text == "New" && applied.sourceTitle == "New")
        let newer = submitted.editing("Keep this newer input")
        precondition(newer.acceptingLocalTitle("New", submitted: " New ", context: a1) == newer)
        precondition(submitted.acceptingLocalTitle("New", submitted: " New ", context: a3) == submitted)
        let privateDraft = Draft().synchronizing(context: a1, title: "Same").editing("Private")
        precondition(privateDraft.synchronizing(context: b2, title: "Same").text == "Same")
        precondition(privateDraft.synchronizing(context: other, title: "Same").text == "Same")
        precondition(privateDraft.synchronizing(context: b2, title: "Same").editing("B private")
            .synchronizing(context: a3, title: "Same").text == "Same")
        let dirty = initial.editing("New")
        let echo = dirty.synchronizing(context: a1, title: "New").synchronizing(context: a1, title: "Original")
        precondition(echo == dirty && echo.sourceTitle == "Original")
        let reedited = dirty.editing("Newer").editing("New")
        precondition(reedited.text == dirty.text && reedited.editRevision != dirty.editRevision)
        precondition(reedited.acceptingLocalTitle("New", submitted: "New", context: a1,
            submittedRevision: dirty.editRevision) == reedited)
        let acknowledged = dirty.acceptingLocalTitle("New", submitted: "New", context: a1,
            submittedRevision: dirty.editRevision)
        precondition(acknowledged.sourceTitle == "New" && acknowledged.editRevision == dirty.editRevision)
        precondition(dirty.editing("New").editRevision == dirty.editRevision)
        let rebased = dirty.rebasing(sourceTitle: "Other device title", context: a1)
        precondition(rebased.text == dirty.text && rebased.editRevision == dirty.editRevision)
        precondition(rebased.sourceTitle == "Other device title")
        precondition(dirty.rebasing(sourceTitle: "Other device title", context: a3) == dirty)
        print("AI conversation actions: context/busy, A→B→A, metadata/draft preservation, dirty echo and edit-revision guards passed. No native dialog, persistence or remote-sync acceptance.")
    }
}
