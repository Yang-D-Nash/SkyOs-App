import SwiftUI
import UIKit

/// Ergebnis des Co-Writers: Zeilen untereinander (Reimsilben in [Klammern] leuchten im Akzent),
/// antippen kopiert eine Zeile, oben „Alles kopieren“ und Teilen. Tags und Rückfragen darunter, ohne Kästen.
struct CoWriterResultView: View {
    let result: CoWriterResult
    let colorScheme: ColorScheme
    var librarySave: SongwritingCoWriterViewModel.LibrarySaveState = .idle
    var onSaveToLibrary: (() -> Void)? = nil
    @State private var copiedLine: Int?
    @State private var copiedAll = false

    private var shareText: String { result.lines.joined(separator: "\n") }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingLoft) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(result.mode.title.uppercased())
                        .font(.inter(.caption).weight(.semibold)).tracking(1.6)
                        .foregroundStyle(AppColors.accent(for: colorScheme))
                    if result.usedProfile {
                        Text(AppLocalized.text("ai.songwriting_co_writer_result.in_your_style", fallback: "in deinem Stil")).font(.inter(.caption)).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    }
                }
                Spacer()
                Button {
                    UIPasteboard.general.string = shareText
                    copiedAll.toggle()
                } label: {
                    Label(AppLocalized.text(copiedAll ? "a11y.copy_done" : "a11y.copy_all",
                        fallback: copiedAll ? "Copied" : "Copy all"), systemImage: copiedAll ? "checkmark" : "doc.on.doc")
                        .font(.inter(.subheadline).weight(.semibold)).lineLimit(1)
                        .frame(minHeight: SkydownLayout.minimumTouchTarget)
                }
                .buttonStyle(SkydownTactileButtonStyle())
                .sensoryFeedback(.success, trigger: copiedAll)
                ShareLink(item: shareText) {
                    Image(systemName: "square.and.arrow.up").font(.body.weight(.semibold))
                        .frame(width: SkydownLayout.minimumTouchTarget, height: SkydownLayout.minimumTouchTarget)
                }
                .accessibilityLabel(AppLocalized.text("agent.bubble.share", fallback: "Teilen"))
            }
            .foregroundStyle(AppColors.text(for: colorScheme))

            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingSnug) {
                ForEach(Array(result.lines.enumerated()), id: \.offset) { index, line in
                    if line.trimmingCharacters(in: .whitespaces) == "—" {
                        Rectangle().fill(AppColors.hairline(for: colorScheme)).frame(height: 1).padding(.vertical, 6)
                    } else {
                        Button {
                            UIPasteboard.general.string = line.replacingOccurrences(of: "[", with: "").replacingOccurrences(of: "]", with: "")
                            copiedLine = index
                        } label: {
                            HStack(alignment: .firstTextBaseline, spacing: 10) {
                                Text(highlighted(line)).font(.inter(.body)).multilineTextAlignment(.leading)
                                    .fixedSize(horizontal: false, vertical: true)
                                Spacer(minLength: 0)
                                if copiedLine == index {
                                    Image(systemName: "checkmark").font(.caption.weight(.bold))
                                        .foregroundStyle(AppColors.accent(for: colorScheme))
                                        .transition(.scale.combined(with: .opacity))
                                        .accessibilityHidden(true)
                                }
                            }
                            .frame(maxWidth: .infinity, minHeight: 32, alignment: .leading)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(SkydownTactileButtonStyle())
                        .foregroundStyle(AppColors.text(for: colorScheme))
                        .accessibilityHint(AppLocalized.text(copiedLine == index ? "a11y.copy_done" : "ai.songwriting_co_writer_result.copy_line",
                            fallback: copiedLine == index ? "Copied" : "Copy line"))
                    }
                }
            }
            .sensoryFeedback(.selection, trigger: copiedLine)
            .animation(.snappy, value: copiedLine)

            if !result.tags.isEmpty {
                Text(result.tags.map { "#\($0)" }.joined(separator: "  "))
                    .font(.inter(.footnote).weight(.semibold))
                    .foregroundStyle(AppColors.accentMystic(for: colorScheme))
            }
            if !result.notes.isEmpty {
                Label(result.notes, systemImage: "bubble.left")
                    .font(.inter(.subheadline))
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
            }
            if !result.usedLibrary.isEmpty {
                Label(AppLocalized.format("ai.songwriting_co_writer_result.from_your_library", fallback: "Aus deiner Bibliothek: %@", "\(result.usedLibrary.joined(separator: ", "))"), systemImage: "brain.head.profile")
                    .font(.inter(.footnote)).foregroundStyle(AppColors.secondaryText(for: colorScheme))
            }
            if let onSaveToLibrary, result.mode != .style {
                Button(action: onSaveToLibrary) {
                    Label(AppLocalized.text(librarySave == .saved ? "ai.cowriter.library_added" : "ai.cowriter.library_add",
                          fallback: librarySave == .saved ? "In your library" : "Add to my library"),
                          systemImage: librarySave == .saved ? "checkmark" : "tray.and.arrow.down")
                        .font(.inter(.subheadline).weight(.semibold)).lineLimit(1)
                        .frame(minHeight: SkydownLayout.minimumTouchTarget)
                }
                .buttonStyle(SkydownTactileButtonStyle())
                .foregroundStyle(AppColors.accent(for: colorScheme))
                .disabled(librarySave == .saving || librarySave == .saved)
                .sensoryFeedback(.success, trigger: librarySave == .saved)
                if case let .failed(message) = librarySave {
                    Text(message).font(.inter(.footnote)).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                }
            }
            if !result.missingMaterial.isEmpty {
                Text(AppLocalized.format("ai.songwriting_co_writer_result.not_read_the_rest", fallback: "Nicht gelesen: %@. Der Rest wurde genutzt.", "\(result.missingMaterial.joined(separator: ", "))"))
                    .font(.inter(.footnote)).foregroundStyle(AppColors.secondaryText(for: colorScheme))
            }
        }
    }

    /// Reimsilben in [eckigen Klammern] im Akzent und halbfett, Klammern selbst entfallen.
    private func highlighted(_ line: String) -> AttributedString {
        var output = AttributedString()
        var rest = Substring(line)
        while let open = rest.firstIndex(of: "["), let close = rest[open...].firstIndex(of: "]") {
            output += AttributedString(String(rest[..<open]))
            var rhyme = AttributedString(String(rest[rest.index(after: open)..<close]))
            rhyme.foregroundColor = AppColors.accent(for: colorScheme)
            rhyme.font = .body.weight(.semibold)
            output += rhyme
            rest = rest[rest.index(after: close)...]
        }
        output += AttributedString(String(rest))
        return output
    }
}
