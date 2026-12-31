import Foundation
import GodaiSDK

/// nil means "ordinary guide/tool/model request". Explicit commands never return nil.
enum GodaiSDKAdapter {
    typealias Hint = GodaiDialogContext

    @concurrent
    static func reply(to question: String, hint: Hint?) async -> (reply: GodaiReply, hint: Hint?)? {
        guard !Task.isCancelled else { return (.cancelled, nil) }
        if question.trimmingCharacters(in: .whitespacesAndNewlines).hasPrefix("#") {
            guard let result = explicit(question) else { return nil }
            return (result, nil)
        }
        #if DEBUG && GODAI_ROUTER
        if let result = GodaiComparison.answer(question) { return (.local(result), nil) }
        var dialog = hint ?? GodaiDialogContext()
        switch dialog.route(question) {
        case .command, .standard: return nil
        case .fact(let answer):
            return (.local("\(answer.text)\n\n\(answer.source) · \(answer.revision)"), dialog)
        case .rule(let answer):
            return (.local(answer.text), dialog)
        case .abstain(let status, let evidence):
            if status == .conflict || evidence == .contradiction { return (.local(String(localized: "godai.sdk.conflict")), nil) }
            if status == .noMatch { return (.local(String(localized: "godai.sdk.missing")), nil) }
            if evidence == .insufficient { return (.local(String(localized: "godai.sdk.insufficient")), nil) }
            return (.local(String(localized: "godai.sdk.unavailable")), nil)
        }
        #else
        return nil
        #endif
    }

    nonisolated private static func explicit(_ question: String) -> GodaiReply? {
        guard !Task.isCancelled else { return .cancelled }
        let parts = question.split(maxSplits: 1, whereSeparator: \.isWhitespace)
        let command = parts.first?.lowercased()
        guard command == "#fact" || command == "#rule" else { return nil }
        let strict = command == "#fact"
        let input = parts.count == 2 ? String(parts[1]).trimmingCharacters(in: .whitespacesAndNewlines) : ""
        let missing = strict ? String(localized: "godai.sdk.missing") : String(localized: "godai.sdk.insufficient")
        let unavailable = String(localized: "godai.sdk.unavailable")
        guard !input.isEmpty else { return .local(missing) }
        guard question.utf8.count <= GodaiDraft.byteLimit else { return .local(unavailable) }
        if !strict, let result = GodaiComparison.answer(input) { return .local(result) }

        let answer = strict ? Godai.ground(input) :
            Godai.resolve(input, tools: [.compare, .categories, .quantity, .instructions])
        guard !Task.isCancelled else { return .cancelled }
        if answer.status == .conflict || answer.evidence == .contradiction {
            return .local(String(localized: "godai.sdk.conflict"))
        }
        if answer.status == .noMatch || answer.evidence == .insufficient { return .local(missing) }
        guard answer.status == .ok, !answer.text.isEmpty else { return .local(unavailable) }
        if strict {
            guard answer.evidence == .reference, !answer.source.isEmpty, !answer.revision.isEmpty else {
                return .local(missing)
            }
            return .local("\(answer.text)\n\n\(answer.source) · \(answer.revision)")
        }
        guard answer.evidence == .calculated || answer.evidence == .derived else { return .local(unavailable) }
        return .local(answer.text)
    }
}
