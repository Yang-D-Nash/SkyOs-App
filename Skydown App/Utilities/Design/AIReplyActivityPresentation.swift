/// Message-local presentation only. A persisted progress record is not evidence of a live run.
enum AIReplyActivityPresentation: Equatable {
    case hidden, waiting, partial, recorded

    static func resolve(assistant: Bool, streaming: Bool, hasText: Bool, progressRecord: Bool) -> Self {
        guard assistant else { return .hidden }
        if progressRecord { return streaming ? .waiting : .recorded }
        guard streaming else { return .hidden }
        return hasText ? .partial : .waiting
    }

    var isPlaceholder: Bool { self == .waiting || self == .recorded }
    var animates: Bool { self == .waiting }
}
