import SwiftUI

/// Platzhalter in Zeilenform, solange die erste bestätigte Inbox unterwegs ist (Owner 04.12.: „Chats lädt zu lange“).
/// Statt eines Spinners steht die Struktur sofort; keine Schleifenanimation, nur ein einmaliges Einblenden.
struct DirectChatInboxSkeleton: View {
    var rows = 5
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var visible = false

    var body: some View {
        ForEach(0..<rows, id: \.self) { index in
            HStack(spacing: 12) {
                Circle().fill(fill).frame(width: 48, height: 48)
                VStack(alignment: .leading, spacing: 8) {
                    Capsule().fill(fill).frame(width: index.isMultiple(of: 2) ? 150 : 118, height: 12)
                    Capsule().fill(fill.opacity(0.7)).frame(width: index.isMultiple(of: 3) ? 96 : 132, height: 10)
                }
                Spacer(minLength: 0)
            }
            .padding(.vertical, 6)
            .opacity(visible ? 1 - Double(index) * 0.14 : 0)
            .animation(reduceMotion ? nil : SkydownMotion.contentReveal.delay(Double(index) * 0.04), value: visible)
            .listRowBackground(Color.clear).listRowSeparator(.hidden)
            .accessibilityHidden(index > 0)
            .accessibilityLabel(AppLocalized.text("chat.connection.connecting", fallback: "Connecting…"))
        }
        .onAppear { visible = true }
    }

    private var fill: Color { AppColors.accent(for: scheme).opacity(0.10) }
}
