import Foundation

/// Temporary bounded adapter until the chat API uses native conversation roles.
enum AITextContextBuilder {
    static let maximumUserCharacters = 10_000
    static let maximumRequestCharacters = 12_000

    enum BuildError: Error { case promptTooLong }

    static func build(userPrompt: String, historyMessages: [String]) throws -> String {
        guard userPrompt.count <= maximumUserCharacters else { throw BuildError.promptTooLong }
        let heading = "Bisheriger Verlauf (Auszug):\n"
        let current = "\n\nNutzeranfrage:\n\(userPrompt)"
        var remaining = max(0, maximumRequestCharacters - heading.count - current.count)
        var selected: [String] = []
        for message in historyMessages.suffix(12).reversed() {
            let required = message.count + (selected.isEmpty ? 0 : 1)
            guard required <= remaining else { break }
            selected.insert(message, at: 0)
            remaining -= required
        }
        return heading + selected.joined(separator: "\n") + current
    }
}
