import SwiftUI

/// A separate presentation anchor avoids competing with the moderation decision dialog.
struct ChatWorkspaceDiscardConfirmation: View {
    @Binding var pending: ChatWorkspaceLeaveRequest?
    let busy: Bool
    let canDiscard: (ChatWorkspaceLeaveRequest) -> Bool
    let onDiscard: () -> Void
    var body: some View {
        Color.clear.frame(width: 0, height: 0)
            .confirmationDialog("Ungespeicherten Text verwerfen?", isPresented: Binding(
                get: { pending != nil }, set: { if !$0 { pending = nil } }), titleVisibility: .visible) {
                Button("Verwerfen und zurück", role: .destructive) {
                    let request = pending; pending = nil
                    if let request, canDiscard(request) { onDiscard() }
                }
                .disabled(busy)
                Button("Weiter bearbeiten", role: .cancel) { pending = nil }
            } message: { Text("Der Text wurde noch nicht gesendet oder gespeichert. Beim Verwerfen geht nur dieser Entwurf verloren.") }
    }
}
