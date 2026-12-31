import CGodai

public enum Godai {
    public static let version = "1.0.0-RC.1"
    public enum Tool: Int, Hashable { case compare = 1, categories = 2, quantity = 4, glossary = 8, instructions = 16, fields = 32 }
    public enum Status: UInt8, Sendable {
        case ok, unavailable, busy, cancelled, inputLimit, engineError, invalidInput, closed
        case toolDenied, invalidModel, noMatch, invalidCatalog, conflict, sourceUnavailable
    }
    public enum Evidence: UInt8, Sendable {
        case none, derived, insufficient, contradiction, calculated, reference, unverifiedEngine
    }
    public struct Answer: Sendable {
        public let status: Status
        public let evidence: Evidence
        public let text, source, revision: String
    }
    public static func resolve(_ text: String, tools: Set<Tool> = []) -> Answer {
        return local(text, flags: tools.reduce(Int32(0)) { $0 | Int32($1.rawValue) })
    }

    /// Explicit local reference query. No model invocation, including on a miss.
    public static func ground(_ text: String) -> Answer { local(text, flags: 64) }

    private static func local(_ text: String, flags: Int32) -> Answer {
        func failure(_ status: Status) -> Answer {
            Answer(status: status, evidence: .none, text: "", source: "", revision: "")
        }
        guard text.utf8.count <= 2048 else { return failure(.inputLimit) }
        var packet = [UInt8](repeating: 0, count: Int(GODAI_MOBILE_CAPACITY))
        let count = Array(text.utf8).withUnsafeBufferPointer { input in
            packet.withUnsafeMutableBufferPointer { output in
                godai_mobile_resolve(input.baseAddress, input.count, flags, output.baseAddress, output.count)
            }
        }
        guard count >= 4, count <= packet.count, let status = Status(rawValue: packet[0]),
              let evidence = Evidence(rawValue: packet[1]) else { return failure(.engineError) }
        let fields = packet[2..<count].split(separator: 0, omittingEmptySubsequences: false)
        guard fields.count == 3 else { return failure(.engineError) }
        return Answer(status: status, evidence: evidence, text: String(decoding: fields[0], as: UTF8.self),
                      source: String(decoding: fields[1], as: UTF8.self),
                      revision: String(decoding: fields[2], as: UTF8.self))
    }

    public enum Review: Int32 { case denied, closed, incomplete, missingRequiredSubtitles, noConflict, durationMismatch }
    public enum Requirement: Int32 { case unknown, required, optional }
    public enum Availability: Int32 { case unknown, present, missing }

    public static func subtitles(confirmed: Bool, allowed: Bool, requirement: Requirement?,
                                 availability: Availability?) -> Review {
        guard confirmed, allowed, let requirement, let availability else { return .denied }
        return Review(rawValue: godai_mobile_review(1, 15, requirement.rawValue, availability.rawValue)) ?? .denied
    }
    public static func duration(confirmed: Bool, allowed: Bool, targetSeconds: Int32?,
                                actualSeconds: Int32?) -> Review {
        guard confirmed, allowed, let targetSeconds, let actualSeconds else { return .denied }
        return Review(rawValue: godai_mobile_review(2, 15, targetSeconds, actualSeconds)) ?? .denied
    }
}
