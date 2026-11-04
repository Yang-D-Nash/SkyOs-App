import Foundation

/// Local form recovery only; it does not arbitrate concurrent server writes.
struct ArtistPageEditorDraft: Equatable {
    struct Values: Equatable {
        var name: String
        var editorUIDs: Set<String>
    }
    struct Attempt: Equatable {
        let token: UInt64
        let revision: UInt64
        let values: Values
    }

    private(set) var values: Values
    private var source: Values
    private var revision: UInt64 = 0
    private var generation: UInt64 = 0
    private(set) var pending: Attempt?
    private(set) var saveFailed = false

    init(name: String, editorUIDs: Set<String>) {
        values = Values(name: name, editorUIDs: editorUIDs)
        source = values
    }

    var canSave: Bool { pending == nil && !values.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    var isDirty: Bool { values != source }

    mutating func editName(_ name: String) {
        let limited = String(name.prefix(64))
        guard values.name != limited else { return }
        values.name = limited
        revision &+= 1
        saveFailed = false
    }

    mutating func editEditors(_ editors: Set<String>) {
        guard values.editorUIDs != editors else { return }
        values.editorUIDs = editors
        revision &+= 1
        saveFailed = false
    }

    mutating func refresh(name: String, editorUIDs: Set<String>) {
        let incoming = Values(name: name, editorUIDs: editorUIDs)
        var refreshed = values
        if pending == nil {
            if values.name == source.name { refreshed.name = incoming.name }
            if values.editorUIDs == source.editorUIDs { refreshed.editorUIDs = incoming.editorUIDs }
        }
        if refreshed != values { revision &+= 1; values = refreshed }
        source = incoming
    }

    mutating func beginSave() -> Attempt? {
        guard canSave else { return nil }
        let normalized = String(values.name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(64))
            .trimmingCharacters(in: .whitespacesAndNewlines)
        generation &+= 1
        let attempt = Attempt(token: generation, revision: revision,
                              values: Values(name: normalized, editorUIDs: values.editorUIDs))
        pending = attempt
        saveFailed = false
        return attempt
    }

    mutating func finish(_ attempt: Attempt, succeeded: Bool) {
        guard pending == attempt else { return }
        pending = nil
        saveFailed = !succeeded
        guard succeeded else { return }
        source = attempt.values
        if revision == attempt.revision { values = attempt.values }
    }

    mutating func cancel() {
        generation &+= 1
        pending = nil
    }
}
