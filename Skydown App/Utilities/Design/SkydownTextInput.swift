import SwiftUI
import UIKit

struct SkydownTextInput: View {
    let title: String
    @Binding var text: String
    let colorScheme: ColorScheme
    let placeholder: String
    var keyboardType: UIKeyboardType = .default
    var errorMessage: String? = nil
    var axis: Axis = .horizontal
    var visibleLines: ClosedRange<Int> = 1...1
    var capitalization: TextInputAutocapitalization? = nil
    var showsKeyboardDone = true
    @FocusState private var isFocused: Bool

    private var isTechnicalInput: Bool {
        [.emailAddress, .asciiCapable, .URL, .phonePad, .numberPad, .decimalPad].contains(keyboardType)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            SkydownFieldLabel(title: title, colorScheme: colorScheme)
            TextField(placeholder, text: $text, axis: axis)
                .lineLimit(visibleLines)
                .keyboardType(keyboardType)
                .accessibilityLabel(title)
                .textInputAutocapitalization(capitalization ?? (isTechnicalInput ? .never : .sentences))
                .autocorrectionDisabled(isTechnicalInput)
                .submitLabel(axis == .vertical ? .return : .done)
                .onSubmit {
                    if axis == .horizontal { isFocused = false }
                }
                .focused($isFocused)
                .modifier(SkydownFieldSurface(colorScheme: colorScheme, isFocused: isFocused, errorMessage: errorMessage))
                .modifier(SkydownKeyboardDone(isFocused: isFocused && showsKeyboardDone, colorScheme: colorScheme, onDone: { isFocused = false }))
        }
    }
}

#Preview("Shared inputs") {
    SharedInputPreview()
}

private struct SharedInputPreview: View {
    @State private var title = ""
    @State private var secret = ""
    @State private var note = ""
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        ScrollView {
            VStack {
                SkydownTextInput(title: "Title", text: $title, colorScheme: scheme, placeholder: "Write a title")
                SkydownSecureInput(title: "Secret", text: $secret, colorScheme: scheme, placeholder: "Enter a key")
                SkydownTextEditor(title: "Note", text: $note, colorScheme: scheme, placeholder: "Write a note")
                SkydownTextInput(title: "Invalid", text: .constant(""), colorScheme: scheme, placeholder: "Example", errorMessage: "Check this value.")
            }
            .padding()
        }
    }
}
