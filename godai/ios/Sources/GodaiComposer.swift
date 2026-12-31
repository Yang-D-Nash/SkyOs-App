import SwiftUI

/// The draft is plain text displayed inside a button, never a system text input.
struct GodaiComposer: View {
    let session: GodaiSession
    @Environment(\.colorScheme) private var scheme
    @FocusState private var keyFocus: Bool
    private var palette: GodaiPalette { GodaiPalette(scheme) }

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 8) {
                Button {
                    session.keypadVisible.toggle()
                    keyFocus = true
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: session.keypadVisible ? "keyboard.chevron.compact.down" : "keyboard")
                            .foregroundStyle(palette.brass)
                        Text(verbatim: session.draft.isEmpty ? String(localized: "godai.local.placeholder") : session.draft.text)
                            .foregroundStyle(session.draft.isEmpty ? palette.muted : palette.text)
                            .lineLimit(4)
                            .truncationMode(.head)
                            .multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.leading, 12)
                    .padding(.vertical, 7)
                    .frame(minHeight: 48)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(String(localized: "godai.local.keyboard"))
                .accessibilityValue(Text(verbatim: session.draft.text))
                .focusable()
                .focused($keyFocus)
                .onKeyPress(phases: [.down, .repeat], action: handleKey)

                Button(action: session.submit) {
                    Image(systemName: "arrow.up")
                        .font(.body.bold())
                        .frame(width: 46, height: 46)
                        .foregroundStyle(session.canSend ? palette.ink : palette.muted)
                        .background(session.canSend ? palette.brass : palette.edge, in: Circle())
                }
                .buttonStyle(.plain)
                .disabled(!session.canSend)
                .accessibilityLabel(String(localized: "godai.local.send"))
            }
            .padding(7)
            .background(palette.surface, in: RoundedRectangle(cornerRadius: 28))
            .overlay(RoundedRectangle(cornerRadius: 28).stroke(session.keypadVisible ? palette.brass : palette.edge))

            if session.draft.overflowed {
                Text(verbatim: GodaiDraft.overflowWarning)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(palette.brass)
            }
            if session.keypadVisible {
                GodaiKeypad(insert: session.insert, delete: session.delete)
            }
        }
        .disabled(session.busy)
        .onChange(of: session.keypadVisible) { _, visible in keyFocus = visible }
    }

    private func handleKey(_ event: KeyPress) -> KeyPress.Result {
        guard event.modifiers.isDisjoint(with: [.control, .command]), !session.busy else { return .ignored }
        switch event.key {
        case .delete: session.delete()
        case .return: session.submit()
        case .escape: session.keypadVisible = false
        default:
            guard event.characters.count == 1,
                  event.characters.rangeOfCharacter(from: .controlCharacters) == nil,
                  event.characters.unicodeScalars.allSatisfy({ $0.properties.generalCategory != .privateUse })
            else { return .ignored }
            session.insert(event.characters)
        }
        return .handled
    }
}
