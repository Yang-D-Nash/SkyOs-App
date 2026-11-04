@main
struct ArtistPageEditorDraftChecks {
    static func main() {
        var clean = ArtistPageEditorDraft(name: "Artist", editorUIDs: ["a"])
        clean.refresh(name: "Updated", editorUIDs: ["b"])
        precondition(clean.values.name == "Updated" && clean.values.editorUIDs == ["b"] && !clean.isDirty)

        var name = ArtistPageEditorDraft(name: "Artist", editorUIDs: ["a"])
        name.editName("My draft")
        name.refresh(name: "Remote name", editorUIDs: ["b"])
        precondition(name.values.name == "My draft" && name.values.editorUIDs == ["b"] && name.isDirty)

        var editors = ArtistPageEditorDraft(name: "Artist", editorUIDs: ["a"])
        editors.editEditors(["local"])
        editors.refresh(name: "Remote name", editorUIDs: ["remote"])
        precondition(editors.values.name == "Remote name" && editors.values.editorUIDs == ["local"])

        let pending = name.beginSave()!
        precondition(!name.canSave && name.beginSave() == nil)
        name.refresh(name: "Later remote", editorUIDs: ["later"])
        precondition(name.values.name == "My draft" && name.values.editorUIDs == ["b"])
        name.finish(pending, succeeded: false)
        precondition(name.pending == nil && name.saveFailed && name.values.name == "My draft")
        let retry = name.beginSave()!
        precondition(retry.token != pending.token)
        name.finish(pending, succeeded: true)
        precondition(name.pending == retry && !name.saveFailed)
        name.finish(retry, succeeded: true)
        precondition(name.pending == nil && !name.saveFailed && !name.isDirty)

        var newer = ArtistPageEditorDraft(name: "  Submitted  ", editorUIDs: [])
        let submitted = newer.beginSave()!
        newer.editName("Typed later")
        newer.editEditors(["later"])
        newer.finish(submitted, succeeded: true)
        precondition(newer.values.name == "Typed later" && newer.values.editorUIDs == ["later"] && newer.isDirty)

        var cancelled = ArtistPageEditorDraft(name: "Artist", editorUIDs: [])
        let old = cancelled.beginSave()!
        cancelled.cancel()
        let current = cancelled.beginSave()!
        cancelled.finish(old, succeeded: true)
        precondition(cancelled.pending == current)
        cancelled.finish(current, succeeded: false)
        precondition(cancelled.saveFailed && cancelled.values.name == "Artist")

        var trimmed = ArtistPageEditorDraft(name: "  Normalized  ", editorUIDs: [])
        let normalized = trimmed.beginSave()!
        trimmed.finish(normalized, succeeded: true)
        precondition(trimmed.values.name == "Normalized" && !trimmed.isDirty)
        var blank = ArtistPageEditorDraft(name: " \n ", editorUIDs: [])
        precondition(blank.beginSave() == nil)
        var limited = ArtistPageEditorDraft(name: String(repeating: "a", count: 100), editorUIDs: [])
        precondition(limited.beginSave()!.values.name.count == 64)
        print("Artist editor production draft: clean/dirty refresh, pending, failure, duplicate tap, stale retry, newer draft and cancellation checks passed. No native/server acceptance.")
    }
}
