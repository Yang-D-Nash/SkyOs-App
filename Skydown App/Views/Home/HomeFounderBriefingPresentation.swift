import Foundation

// Shared presentation-text normalization is SDK/UI independent.
func cleanFounderBriefingInline(_ raw: String) -> String {
    raw
        .replacingOccurrences(of: "**", with: "")
        .replacingOccurrences(of: "*", with: "")
        .replacingOccurrences(of: "`", with: "")
        .trimmingCharacters(in: .whitespacesAndNewlines)
}

enum FounderBriefingMode: String {
    case privateBriefing = "private"
    case group = "group"
}

struct FounderBriefingPresentation: Identifiable {
    let id = UUID()
    let mode: FounderBriefingMode
    let title: String
    let body: String
    var metaLine: String? = nil
    var isShareable: Bool = true

    var shareText: String {
        let content = body.components(separatedBy: .newlines).map { line in
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            return cleanFounderBriefingInline(trimmed.replacingOccurrences(
                of: "^#{1,6}\\s+", with: "", options: .regularExpression
            ))
        }.joined(separator: "\n")
        let snapshotNotice = AppLocalized.text("home.owner.founder.snapshot_notice",
            fallback: "Snapshot, not a live report. Source data may be older; changes after creation are not included.")
        return [title, metaLine, content, snapshotNotice].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: "\n\n")
    }
}

enum FounderBriefingFeedbackStyle {
    case success
    case error
}
