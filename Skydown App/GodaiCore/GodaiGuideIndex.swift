import Foundation

/// A read-only index of approved, bundled material. Prompts are never part of the index.
public struct GodaiGuideIndex: Sendable {
    public struct Fact: Sendable {
        public let aliases: [String]
        public let answer: String
        public init(aliases: [String], answer: String) {
            self.aliases = aliases
            self.answer = answer
        }
    }

    private let shortcuts: [String: String]
    private let sections: [String: [String]]
    private let packages: [Fact]
    private let groups: [Fact]
    private let films: [Fact]
    private let topics: [Fact]
    private let unknown: String

    public init(shortcuts: [String: String], sections: [String: [String]], packages: [Fact],
                groups: [Fact], films: [Fact], topics: [Fact], unknown: String) {
        self.shortcuts = shortcuts
        self.sections = sections
        self.packages = packages
        self.groups = groups
        self.films = films
        self.topics = topics
        self.unknown = unknown
    }

    // Prefer a named package over a group; never match a short keyword inside an unrelated word.
    public func answer(_ question: String) -> String? {
        let input = question.trimmingCharacters(in: .whitespacesAndNewlines)
        if let result = shortcuts[input] { return result }
        let query = Self.normalized(input)
        guard !query.isEmpty else { return nil }
        func matches(_ phrase: String) -> Bool {
            let term = Self.normalized(phrase)
            guard !term.isEmpty else { return false }
            return " \(query) ".contains(" \(term) ") ||
                (term.unicodeScalars.contains { (0x3040...0x9fff).contains($0.value) } && query.contains(term))
        }
        let branded = matches("skydown") || matches("godai")
        func best(_ entries: [Fact], exactOnly: Bool = false) -> String? {
            let scored = entries.map { entry in
                let score = entry.aliases.filter { exactOnly ? Self.normalized($0) == query : matches($0) }
                    .map { Self.normalized($0).utf16.count }.max() ?? 0
                return (score, entry.answer)
            }
            guard let highest = scored.map(\.0).max(), highest > 0 else { return nil }
            return scored.filter { $0.0 == highest }.map(\.1).joined(separator: "\n\n")
        }

        if let result = best(films, exactOnly: !branded && !matches("film") && !matches("video") &&
            !matches("musikvideo") && !matches("mave040") && !matches("tangajoe007")) { return result }
        if let result = best(packages) { return result }
        if let result = best(groups) { return result }
        for key in ["films", "prices", "services"] where sections[key]?.contains(where: matches) == true {
            return shortcuts["#" + key]
        }
        if let result = best(topics, exactOnly: !branded && !matches("zweizwei") &&
            !matches("yang movies") && !matches("zwei zwei")) { return result }
        if query == "skydown" || ["was ist skydown", "what is skydown", "wer ist skydown"].contains(query) {
            return shortcuts["#skydown"]
        }
        // Do not ask a generative model to fill gaps in the public SKYDOWN record.
        return branded ? unknown : nil
    }

    private static func normalized(_ value: String) -> String {
        value.precomposedStringWithCompatibilityMapping.lowercased()
            .components(separatedBy: CharacterSet.alphanumerics.inverted).filter { !$0.isEmpty }.joined(separator: " ")
    }
}
