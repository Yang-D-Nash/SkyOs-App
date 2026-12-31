import Foundation
import Observation

/// One ephemeral exchange per active window. No restoration or history storage.
@MainActor
@Observable
final class GodaiSession {
    struct Question: Identifiable {
        let id = UUID()
        let display: String
        let query: String
        let fromDraft: Bool
    }

    private(set) var draft = GodaiDraft()
    private(set) var question: Question?
    private(set) var reply = GodaiReply.waiting
    private var window = GodaiTurnWindow()
    var keypadVisible = false

    var busy: Bool { question != nil && reply.pending }
    var empty: Bool { question == nil && draft.isEmpty }
    var canSend: Bool { !busy && draft.canSubmit }

    func insert(_ character: String) {
        if !busy { draft.insert(character) }
    }

    func delete() {
        if !busy { draft.delete() }
    }

    func prefill(_ example: String) {
        guard !busy else { return }
        if draft.isEmpty { draft.insert(example) }
        keypadVisible = true
    }

    func submit() {
        guard !busy, let text = draft.takeForSubmission() else { return }
        ask(text, showing: text, fromDraft: true)
    }

    func ask(_ query: String, showing display: String, fromDraft: Bool = false) {
        guard !busy else { return }
        keypadVisible = false
        if !fromDraft { window.clear() }
        reply = .waiting
        question = Question(display: display, query: query, fromDraft: fromDraft)
    }

    func respond(to request: Question) async {
        guard case .waiting = reply, question?.id == request.id, !Task.isCancelled else { return }
        let context = window.exchanges
        let result = await GodaiLocalEngine.answer(request.query, previous: context, memory: window.memory) { preview in
            guard !Task.isCancelled, self.busy, self.question?.id == request.id else { return false }
            self.reply = preview
            return true
        }
        guard !Task.isCancelled, busy, question?.id == request.id else { return }
        window.finish(result, question: request.fromDraft ? request.query : nil)
        reply = result
        if case .failed = result, request.fromDraft, draft.isEmpty { draft.insert(request.query) }
        if case .clarification = result, request.fromDraft, draft.isEmpty { draft.insert(request.query) }
    }

    func stop() {
        guard busy, let request = question else { return }
        if request.fromDraft && draft.isEmpty { draft.insert(request.query) }
        window.clear()
        reply = .cancelled
    }

    func clear() {
        window.clear()
        question = nil
        reply = .waiting
        draft.clear()
        keypadVisible = false
    }
}
