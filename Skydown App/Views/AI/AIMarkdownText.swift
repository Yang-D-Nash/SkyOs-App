import SwiftUI

/// KI-Antworten wie in ChatGPT, Claude und Gemini dargestellt (Owner 04.12.2026): Überschriften, Listen,
/// Zitate, Codeblöcke und Inline-Formatierung statt roher Sternchen und Rauten. Bleibt beim Streamen stabil:
/// ein noch offener Codeblock wird bis zum Ende als Code gezeigt, unfertige Inline-Zeichen bleiben Text.
struct AIMarkdownText: View {
    let text: String
    let colorScheme: ColorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(Array(AIMarkdownBlock.parse(text).enumerated()), id: \.offset) { _, block in
                blockView(block)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .textSelection(.enabled)
    }

    @ViewBuilder private func blockView(_ block: AIMarkdownBlock) -> some View {
        switch block {
        case .heading(let level, let content):
            Text(inline(content))
                .font(.inter(level <= 1 ? .title3 : (level == 2 ? .headline : .subheadline)).weight(.semibold))
                .foregroundStyle(AppColors.text(for: colorScheme))
                .padding(.top, 4)
        case .paragraph(let content):
            Text(inline(content))
                .font(AppTypography.body)
                .foregroundStyle(AppColors.text(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
        case .list(let items):
            VStack(alignment: .leading, spacing: 6) {
                ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(item.marker)
                            .font(AppTypography.body.monospacedDigit())
                            .foregroundStyle(AppColors.accent(for: colorScheme))
                            .frame(minWidth: item.isOrdered ? 22 : 12, alignment: .trailing)
                        Text(inline(item.content))
                            .font(AppTypography.body)
                            .foregroundStyle(AppColors.text(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.leading, CGFloat(item.indent) * 16)
                }
            }
        case .quote(let content):
            Text(inline(content))
                .font(AppTypography.body.italic())
                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                .padding(.leading, 12)
                .overlay(alignment: .leading) {
                    Capsule().fill(AppColors.accent(for: colorScheme).opacity(0.6)).frame(width: 3)
                }
        case .code(let language, let content):
            AIMarkdownCodeBlock(language: language, code: content, colorScheme: colorScheme)
        case .rule:
            Rectangle().fill(AppColors.hairline(for: colorScheme)).frame(height: 1).padding(.vertical, 4)
        }
    }

    private func inline(_ raw: String) -> AttributedString {
        let options = AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace,
                                                              failurePolicy: .returnPartiallyParsedIfPossible)
        guard var attributed = try? AttributedString(markdown: raw, options: options) else { return AttributedString(raw) }
        for run in attributed.runs where run.inlinePresentationIntent?.contains(.code) == true {
            attributed[run.range].font = .inter(.callout).monospaced()
            attributed[run.range].backgroundColor = AppColors.secondaryBackground(for: colorScheme)
        }
        // Nur https-Links sind antippbar; andere Schemata (tel:, mailto:, App-Links) bleiben reiner Text.
        for run in attributed.runs where run.link != nil {
            if run.link?.scheme?.lowercased() == "https" {
                attributed[run.range].foregroundColor = AppColors.accent(for: colorScheme)
                attributed[run.range].underlineStyle = .single
            } else {
                attributed[run.range].link = nil
            }
        }
        return attributed
    }
}

private struct AIMarkdownCodeBlock: View {
    let language: String
    let code: String
    let colorScheme: ColorScheme
    @State private var copied = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(language.isEmpty ? "Code" : language)
                    .font(.inter(.caption).weight(.medium))
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .lineLimit(1)
                Spacer()
                Button {
                    UIPasteboard.general.string = code
                    copied = true
                    Task { try? await Task.sleep(for: .seconds(1.6)); copied = false }
                } label: {
                    Image(systemName: copied ? "checkmark" : "doc.on.doc")
                        .font(.inter(.caption).weight(.semibold))
                        .frame(width: 28, height: 28)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                .accessibilityLabel(AppLocalized.text(copied ? "a11y.copy_done" : "a11y.copy_code",
                    fallback: copied ? "Copied" : "Copy code"))
                .help(AppLocalized.text("a11y.copy_code", fallback: "Copy code"))
            }
            .padding(.leading, 12).padding(.trailing, 6).padding(.vertical, 2)
            Rectangle().fill(AppColors.hairline(for: colorScheme)).frame(height: 1)
            ScrollView(.horizontal, showsIndicators: false) {
                Text(code)
                    .font(.inter(.footnote).monospaced())
                    .foregroundStyle(AppColors.text(for: colorScheme))
                    .fixedSize(horizontal: true, vertical: true)
                    .padding(12)
            }
        }
        .background(AppColors.secondaryBackground(for: colorScheme),
                    in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
            .stroke(AppColors.hairline(for: colorScheme), lineWidth: 1))
    }
}

/// Block-Struktur einer KI-Antwort. Rein und testbar; Inline-Formatierung übernimmt Foundation.
enum AIMarkdownBlock: Equatable {
    struct ListItem: Equatable {
        let marker: String
        let content: String
        let indent: Int
        let isOrdered: Bool
    }

    case heading(Int, String)
    case paragraph(String)
    case list([ListItem])
    case quote(String)
    case code(String, String)
    case rule

    static func parse(_ text: String) -> [AIMarkdownBlock] {
        var blocks: [AIMarkdownBlock] = []
        var paragraph: [String] = []
        var items: [ListItem] = []
        var quote: [String] = []
        var code: [String]?
        var codeLanguage = ""

        func flush() {
            if !paragraph.isEmpty { blocks.append(.paragraph(paragraph.joined(separator: "\n"))); paragraph = [] }
            if !items.isEmpty { blocks.append(.list(items)); items = [] }
            if !quote.isEmpty { blocks.append(.quote(quote.joined(separator: "\n"))); quote = [] }
        }

        for rawLine in text.replacingOccurrences(of: "\r\n", with: "\n").components(separatedBy: "\n") {
            let trimmed = rawLine.trimmingCharacters(in: .whitespaces)
            if var open = code {
                if trimmed.hasPrefix("```") {
                    blocks.append(.code(codeLanguage, open.joined(separator: "\n"))); code = nil
                } else {
                    open.append(rawLine); code = open
                }
                continue
            }
            if trimmed.hasPrefix("```") {
                flush()
                codeLanguage = String(trimmed.dropFirst(3)).trimmingCharacters(in: .whitespaces)
                code = []
                continue
            }
            if trimmed.isEmpty { flush(); continue }
            if trimmed.count >= 3, Set(trimmed).count == 1, let first = trimmed.first, "-*_".contains(first) {
                flush(); blocks.append(.rule); continue
            }
            if let heading = headingLevel(trimmed) {
                flush(); blocks.append(.heading(heading.level, heading.content)); continue
            }
            if trimmed.hasPrefix(">") {
                if !paragraph.isEmpty || !items.isEmpty { flush() }
                quote.append(String(trimmed.dropFirst()).trimmingCharacters(in: .whitespaces)); continue
            }
            if let item = listItem(rawLine) {
                if !paragraph.isEmpty || !quote.isEmpty { flush() }
                items.append(item); continue
            }
            if !items.isEmpty, rawLine.hasPrefix("  "), let last = items.popLast() {
                items.append(ListItem(marker: last.marker, content: last.content + "\n" + trimmed,
                                      indent: last.indent, isOrdered: last.isOrdered))
                continue
            }
            if !items.isEmpty || !quote.isEmpty { flush() }
            paragraph.append(trimmed)
        }
        if let open = code { blocks.append(.code(codeLanguage, open.joined(separator: "\n"))) }
        flush()
        return blocks
    }

    private static func headingLevel(_ line: String) -> (level: Int, content: String)? {
        let hashes = line.prefix { $0 == "#" }.count
        guard (1...6).contains(hashes), line.dropFirst(hashes).first == " " else { return nil }
        return (min(hashes, 3), String(line.dropFirst(hashes + 1)).trimmingCharacters(in: .whitespaces))
    }

    private static func listItem(_ line: String) -> ListItem? {
        let indentWidth = line.prefix { $0 == " " || $0 == "\t" }.count
        let body = line.dropFirst(indentWidth)
        let indent = min(indentWidth / 2, 3)
        for bullet in ["- ", "* ", "• ", "+ "] where body.hasPrefix(bullet) {
            return ListItem(marker: "•", content: String(body.dropFirst(2)), indent: indent, isOrdered: false)
        }
        let digits = body.prefix { $0.isNumber }
        guard !digits.isEmpty, digits.count <= 3 else { return nil }
        let rest = body.dropFirst(digits.count)
        guard let separator = rest.first, separator == "." || separator == ")", rest.dropFirst().first == " " else { return nil }
        return ListItem(marker: "\(digits).", content: String(rest.dropFirst(2)), indent: indent, isOrdered: true)
    }
}
