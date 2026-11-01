import SwiftUI

/// Protects an existing local draft. Accepting changes text only; it never sends.
struct PromptStarterConfirmation: ViewModifier {
    @Binding var candidate: String?
    @Binding var draft: String
    var canReplace: Bool

    func body(content: Content) -> some View {
        content.confirmationDialog(
            AppLocalized.text("prompt.replace.title", fallback: "Replace your draft?"),
            isPresented: Binding(get: { candidate != nil }, set: { if !$0 { candidate = nil } }),
            titleVisibility: .visible, presenting: candidate
        ) { text in
            Button(AppLocalized.text("prompt.replace.confirm", fallback: "Replace text")) {
                guard canReplace else { return }
                draft = text
                candidate = nil
            }
            .disabled(!canReplace)
            Button(AppLocalized.text("common.cancel", fallback: "Cancel"), role: .cancel) { candidate = nil }
        } message: { _ in
            Text(AppLocalized.text("prompt.replace.detail", fallback: "The starter replaces your text. Nothing is sent."))
        }
    }
}
