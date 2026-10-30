import SwiftUI

/// Keeps recoverable errors distinct from conversation content without hiding the full explanation.
struct DirectChatNotice: View {
    let message: String
    @State private var expanded = false
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Aktion nicht abgeschlossen", systemImage: "exclamationmark.circle")
                .font(.subheadline.weight(.semibold))
            Text(message).font(.footnote).lineLimit(3)
                .fixedSize(horizontal: false, vertical: true).textSelection(.enabled)
            Button("Details anzeigen") { expanded = true }
                .font(.caption.weight(.semibold)).frame(minHeight: 44)
        }
        .padding(12).frame(maxWidth: .infinity, alignment: .leading)
        .foregroundStyle(AppColors.error(for: scheme))
        .background(AppColors.error(for: scheme).opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
        .alert("Aktion nicht abgeschlossen", isPresented: $expanded) {
            Button("Schließen", role: .cancel) {}
        } message: { Text(message) }
        .onChange(of: message) { _, _ in expanded = false }
    }
}
