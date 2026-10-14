import Foundation

/// Validates the backend's delta contract without starting a Firebase request.
struct ServerAIStreamAccumulator {
    static let maximumUTF16Units = 64_000
    private(set) var text = ""
    private(set) var completed = false

    mutating func append(delta: String) throws -> String {
        guard !completed, text.utf16.count + delta.utf16.count <= Self.maximumUTF16Units else {
            throw AIChatServiceError.invalidResponse
        }
        text += delta
        return text
    }

    mutating func finish(reply: String) throws -> String {
        let final = reply.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !completed, !final.isEmpty, final.utf16.count <= Self.maximumUTF16Units,
              text.isEmpty || text.trimmingCharacters(in: .whitespacesAndNewlines) == final else {
            throw AIChatServiceError.invalidResponse
        }
        completed = true
        text = final
        return final
    }
}
