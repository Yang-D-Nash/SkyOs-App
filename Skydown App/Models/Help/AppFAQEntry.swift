import Foundation

struct AppFAQEntry: Identifiable {
    let id: String
    let category: String
    let question: String
    let answer: String
    let keywords: [String]

    func matches(_ query: String) -> Bool {
        let words = query.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "de"))
            .split { !$0.isLetter && !$0.isNumber }.filter { $0.count > 2 }
        guard !words.isEmpty else { return query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        let haystack = ([question, category] + keywords).joined(separator: " ")
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "de"))
        return words.contains { haystack.contains($0) }
    }
}
