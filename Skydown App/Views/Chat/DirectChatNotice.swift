import SwiftUI

/// Keeps recoverable errors distinct from conversation content without hiding the full explanation.
struct DirectChatNotice: View {
    let message: String
    @State private var expanded = false
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                SkydownLottieAccent(kind: .attention, tint: AppColors.error(for: scheme))
                    .frame(width: 20, height: 20).id(message)
                    .transition(.identity).transaction { $0.animation = nil }
                Text("Aktion nicht bestätigt").font(.subheadline.weight(.semibold))
                    .accessibilityAddTraits(.isHeader)
            }
            Text(message).font(.footnote)
                .fixedSize(horizontal: false, vertical: true).textSelection(.enabled)
            Text("Prüfe die Erklärung, bevor du erneut sendest oder eine Aktion wiederholst.")
                .font(.footnote).fixedSize(horizontal: false, vertical: true)
            Button { expanded = true } label: {
                Text("Details anzeigen").font(.caption.weight(.semibold))
                    .frame(minHeight: 48).contentShape(Rectangle())
            }.buttonStyle(SkydownTactileButtonStyle())
        }
        .padding(12).frame(maxWidth: .infinity, alignment: .leading)
        .foregroundStyle(AppColors.error(for: scheme))
        .background {
            ZStack {
                RoundedRectangle(cornerRadius: 14).fill(AppColors.cardBackground(for: scheme))
                RoundedRectangle(cornerRadius: 14).fill(AppColors.error(for: scheme).opacity(0.08))
            }
        }
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(AppColors.error(for: scheme).opacity(0.35), lineWidth: 1).allowsHitTesting(false))
        .alert("Aktion nicht bestätigt", isPresented: $expanded) {
            Button("Schließen", role: .cancel) {}
        } message: { Text(message) }
        .onChange(of: message) { _, _ in expanded = false }
    }
}
