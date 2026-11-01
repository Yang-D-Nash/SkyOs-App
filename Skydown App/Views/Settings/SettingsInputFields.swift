import SwiftUI
import UIKit

// Platform keyboard interaction stays with the feature's input adapters.
enum SettingsKeyboard {
    static func dismiss() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

// Compatibility wrappers keep feature call sites stable while sharing the actual controls.
struct SettingsFormInputField: View {
    let title: String
    @Binding var text: String
    let colorScheme: ColorScheme
    let placeholder: String
    var keyboardType: UIKeyboardType = .default
    var errorMessage: String? = nil

    var body: some View {
        SkydownTextInput(
            title: title, text: $text, colorScheme: colorScheme,
            placeholder: placeholder, keyboardType: keyboardType, errorMessage: errorMessage
        )
    }
}

struct SettingsSecureInputField: View {
    let title: String
    @Binding var text: String
    let colorScheme: ColorScheme
    let placeholder: String
    var errorMessage: String? = nil

    var body: some View {
        SkydownSecureInput(
            title: title, text: $text, colorScheme: colorScheme,
            placeholder: placeholder, errorMessage: errorMessage
        )
    }
}

struct SettingsMultilineInputField: View {
    let title: String
    @Binding var text: String
    let colorScheme: ColorScheme
    let placeholder: String
    var minHeight: CGFloat = 110
    var errorMessage: String? = nil

    var body: some View {
        SkydownTextEditor(
            title: title, text: $text, colorScheme: colorScheme,
            placeholder: placeholder, minHeight: minHeight, errorMessage: errorMessage
        )
    }
}

struct SettingsFieldTitle: View {
    let title: String
    let colorScheme: ColorScheme

    var body: some View {
        SkydownFieldLabel(title: title, colorScheme: colorScheme)
    }
}
